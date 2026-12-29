#!/usr/bin/env Rscript
# cuts.R — #700: is the Elk River group (ELKR) cut alike under default_tuned and
# in the published `default` export?
#
#   R_LIBS=<lib with the pinned fresh> Rscript cuts.R --out=<dir>
#
# The review map sets the two side by side, and lnk_review_build() refuses a
# segment one side lacks or an access code that differs. `default`'s part was
# built on another machine type, so this asks right after the first build
# rather than hours later. It also checks what the plan rests on: that the live
# export's `default` is still the run named below.
#
# Copies ELKR's `default` rows to zz700_kept.default_elkr, which proof.R reads.
# Writes cuts.csv; exit 1 on any difference.
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
out <- sub("^--out=", "", grep("^--out=", commandArgs(TRUE), value = TRUE))
stopifnot(length(out) == 1L)
RUN <- "20261225_090537-5117538f"
SEGMENTS <- 38402

cat_h <- lnk_catalog("s3://fresh-bc/habitat/fwa/v1/manifest.json")
m <- jsonlite::fromJSON(.lnk_fetch_text("s3://fresh-bc/habitat/fwa/v1/manifest.json"),
                        simplifyVector = FALSE)
cfg <- Filter(function(e) identical(e$config, "default"), m$configs)[[1]]
uid <- vapply(Filter(function(r) identical(r$watershed_group_code, "ELKR"), cfg$runs),
              `[[`, "", "run_uid")
if (!identical(uid, RUN)) {
  stop("the live export's `default` holds ELKR from run ", uid, ", not ", RUN,
       ": it was made from other inputs than these builds read", call. = FALSE)
}
p <- cat_h[cat_h$config == "default" &
             vapply(strsplit(cat_h$wsgs, ","), function(w) "ELKR" %in% w, NA), ]
files <- vapply(seq_len(nrow(p)), function(i) {
  .lnk_part_fetch(p[i, ], tools::R_user_dir("link", "cache"))
}, "")
duck <- DBI::dbConnect(duckdb::duckdb())
d <- DBI::dbGetQuery(duck, sprintf(
  "SELECT species, blue_line_key, downstream_route_measure, upstream_route_measure, length_metre, gradient,
          edge_type, accessible, spawning, rearing, lake_rearing, wetland_rearing, access
     FROM read_parquet([%s], hive_partitioning = true) WHERE watershed_group_code = 'ELKR'",
  paste(sprintf("'%s'", files), collapse = ", ")))
DBI::dbDisconnect(duck, shutdown = TRUE)

conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L, user = "postgres",
                    password = "postgres")
invisible(DBI::dbExecute(conn, "SET client_min_messages = warning"))
invisible(DBI::dbExecute(conn, "CREATE SCHEMA IF NOT EXISTS zz700_kept"))
invisible(DBI::dbExecute(conn, "DROP TABLE IF EXISTS zz700_kept.default_elkr"))
DBI::dbWriteTable(conn, DBI::Id("zz700_kept", "default_elkr"), d)
invisible(DBI::dbExecute(conn, "ANALYZE zz700_kept.default_elkr"))
res <- do.call(rbind, lapply(sort(unique(d$species)), function(sp) {
  cbind(species = sp, DBI::dbGetQuery(conn, sprintf(
    "WITH a AS (SELECT blue_line_key AS b, round(downstream_route_measure::numeric, 3) AS dm,
                       round(upstream_route_measure::numeric, 3) AS um, access::integer AS access
                  FROM zz700_kept.default_elkr WHERE species = '%1$s'),
          t AS (SELECT s.blue_line_key AS b, round(s.downstream_route_measure::numeric, 3) AS dm,
                       round(s.upstream_route_measure::numeric, 3) AS um, x.access_%2$s::integer AS access
                  FROM fresh_default_tuned.streams s
                  JOIN fresh_default_tuned.streams_access x USING (id_segment, watershed_group_code)
                 WHERE s.watershed_group_code = 'ELKR')
     SELECT (SELECT count(*) FROM a)::integer AS n_default, (SELECT count(*) FROM t)::integer AS n_tuned,
            count(*) FILTER (WHERE a.b IS NOT NULL AND t.b IS NOT NULL)::integer AS n_both,
            count(*) FILTER (WHERE a.access IS DISTINCT FROM t.access)::integer AS n_access_differs
       FROM a FULL JOIN t USING (b, dm, um)", sp, tolower(sp))))
}))
DBI::dbDisconnect(conn)
utils::write.csv(res, file.path(out, "cuts.csv"), row.names = FALSE)
print(res)
ok <- nrow(res) > 0L && "WCT" %in% res$species && all(res$n_default == SEGMENTS) &&
  all(res$n_tuned == SEGMENTS) && all(res$n_both == SEGMENTS) && all(res$n_access_differs == 0L)
if (!ok) stop("ELKR is not cut alike under `default` and default_tuned", call. = FALSE)
message("cuts: pass")
