#!/usr/bin/env Rscript
# check_export.R — #690: the exported default_tuned_parent parts equal what the
# database holds, and nothing the live root held for any other config changed.
#
#   R_LIBS=<lib> Rscript check_export.R --root=<export root> --seeded=<live manifest>
#     --deps=<the live dependency map's file> --proof=<dir> --out=<dir>
#
# --proof holds proof.R's folder for each of the two bundles. Both must have
# passed, unaltered, on the build and the recompute that wrote each group's rows
# last, by run_id and recompute_id, in the database now and (for the config
# exported) in the manifest: the tokens and the run_uid cannot tell a build from
# one it replaces. The verdict names the manifest it is of, which publish.sh
# compares before it uploads.
#
# A part is compared without its version_id: an export clears it on every part
# and on the dependency map, and PUBLISH writes the new one. A species is compared in the groups the
# build's log says it modelled, and those pairs must be the exported ones.
#
# Loads the four groups' parts into a scratch table (lnk_db_load(), which checks
# each part's md5) and compares them both ways with the persisted tables, and
# discharge with default_tuned's kept working streams (no persisted table
# holds it, and both builds read one value per FWA segment). Compared: 21 of the
# 28 columns, all but the seven ratios, which the export computes from them and
# the logged thresholds. The barriers and barrier_overrides parts are compared
# row for row on every column. Writes export_check.csv, export_barriers.csv and
# export_verdict.txt; exit 1 on any difference.
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
opt <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE))
root <- opt("root"); seeded <- opt("seeded"); out <- opt("out"); deps <- opt("deps"); proof <- opt("proof")
stopifnot(length(root) == 1L, length(seeded) == 1L, length(out) == 1L,
          length(deps) == 1L, file.exists(deps), length(proof) == 1L)
C <- "default_tuned_parent"
S <- "fresh_default_tuned_parent"
wsgs <- c("BULK", "MORR", "PINE", "SETN")
fail <- character()
bad <- function(cond, msg) if (!isFALSE(cond)) fail <<- c(fail, msg)
verdict <- file.path(out, "export_verdict.txt")
unlink(verdict)

# --- every other config, entry for entry --------------------------------------
rd <- function(f) jsonlite::fromJSON(f, simplifyVector = FALSE)
new <- rd(file.path(root, "manifest.json"))
old <- rd(seeded)
bare <- function(l) lapply(l, function(e) e[setdiff(names(e), "version_id")])
of <- function(m, what) bare(Filter(function(e) !identical(e$config, C), m[[what]]))
by_key <- function(l) l[order(vapply(l, `[[`, "", "key"), method = "radix")]
for (what in c("parts", "group_parts")) {
  a <- by_key(of(old, what)); b <- by_key(of(new, what))
  bad(length(a) == 0L || !identical(a, b), paste("another config's", what, "changed"))
}
nm <- function(l) l[order(vapply(l, `[[`, "", "config"), method = "radix")]
bad(!identical(nm(of(old, "configs")), nm(of(new, "configs"))), "another config's entry changed")
md5s <- function(m) stats::setNames(vapply(m$files, `[[`, "", "md5"), vapply(m$files, `[[`, "", "key"))
bad(length(old$files) == 0L || !identical(unname(md5s(new)[names(md5s(old))]), unname(md5s(old))),
    "a provenance or config file left the manifest or changed")
bad(!all(old$dependencies$groups %in% new$dependencies$groups), "the dependency map covers fewer groups")
bad(old$dependencies$rows != new$dependencies$rows, "the dependency map has another number of pairs")
bad(unname(tools::md5sum(deps)) != old$dependencies$md5, "--deps is not the live dependency map")
dep <- lapply(c(deps, file.path(root, new$dependencies$key)), function(p) {
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  d <- DBI::dbGetQuery(con, sprintf("SELECT * FROM read_parquet('%s')", p))
  d <- d[do.call(order, c(unname(as.list(d)), method = "radix")), , drop = FALSE]
  rownames(d) <- NULL
  d
})
bad(nrow(dep[[1]]) == 0L || !identical(dep[[1]], dep[[2]]), "the dependency map has other pairs")
for (what in c("tiles", "tiles_diff", "rollup")) {
  bad(!identical(old[[what]], new[[what]]), paste(what, "changed"))
}
cfg <- Filter(function(e) identical(e$config, C), new$configs)
bad(length(cfg) != 1L, "the manifest does not list the config once")
bad(!setequal(unlist(cfg[[1]]$wsgs), wsgs), "the config's groups are not the four")
bad(!identical(unlist(cfg[[1]]$tokens[c("cut", "acc", "grad", "flow")], use.names = FALSE),
               unname(lnk_vocabulary_resolve(lnk_config(C))[c("cut", "acc", "grad", "flow")])),
    "the config's tokens are not the bundle's")

# --- the rows proof.R passed are the rows there now, and the rows exported -----
ids_of <- function(b) {
  v <- file.path(proof, b, c("verdict.csv", "ids.csv"))
  if (!all(file.exists(v))) return(NULL)
  x <- utils::read.csv(v[1], colClasses = "character")
  ok <- nrow(x) == 1L && x$bundle == b && x$altered == "none" && x$verdict == "pass"
  if (isTRUE(ok)) utils::read.csv(v[2], colClasses = "character") else NULL
}
ids_now <- function(conn, b) {
  one <- function(tb, id) DBI::dbGetQuery(conn, sprintf(
    "SELECT DISTINCT ON (watershed_group_code) watershed_group_code::text AS wsg, %2$s FROM fresh_%3$s.%1$s
      WHERE watershed_group_code IN ('BULK', 'MORR', 'PINE', 'SETN') ORDER BY watershed_group_code, date_start DESC",
    tb, id, b))
  merge(one("log", "run_id"), one("log_recompute", "recompute_id"), by = "wsg")
}
# --- the parts against the database --------------------------------------------
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L, user = "postgres", password = "postgres")
DBI::dbExecute(conn, "SET client_min_messages = warning")
for (b in c("default_tuned", C)) {
  p <- ids_of(b)
  bad(is.null(p), paste("proof.R has not passed for", b))
  bad(!identical(p, ids_now(conn, b)) || !identical(p$wsg, wsgs), paste("the rows proof.R read for", b, "are not the newest now"))
}
p <- ids_of(C)
runs <- cfg[[1]]$runs
runs <- runs[order(vapply(runs, `[[`, "", "watershed_group_code"), method = "radix")]
bad(!identical(vapply(runs, `[[`, "", "watershed_group_code"), wsgs) ||
      !identical(vapply(runs, `[[`, "", "run_id"), p$run_id) ||
      !all(mapply(function(r, id) paste0("provenance/recompute_id=", id) %in% unlist(r$recompute_keys), runs, p$recompute_id)),
    "the exported builds and recomputes are not the ones proof.R read")
DBI::dbExecute(conn, "DROP TABLE IF EXISTS zz690_kept.export")
cat <- lnk_catalog(file.path(root, "manifest.json"))
lnk_db_load(conn, cat, configs = C, table = "zz690_kept.export", cache_dir = tempfile("parts"))
sp <- DBI::dbGetQuery(conn, "SELECT DISTINCT species FROM zz690_kept.export ORDER BY 1")$species
bad(!setequal(sp, unlist(cfg[[1]]$species)), "species loaded are not the manifest's")
log <- DBI::dbGetQuery(conn, sprintf(
  "SELECT l.watershed_group_code::text AS wsg, unnest(l.species)::text AS sp FROM %s.log l
    WHERE l.date_end IS NOT NULL AND l.watershed_group_code IN ('BULK', 'MORR', 'PINE', 'SETN')", S))
got <- DBI::dbGetQuery(conn, "SELECT DISTINCT watershed_group_code::text AS wsg, species::text AS sp FROM zz690_kept.export")
bad(nrow(log) == 0L || !setequal(paste(log$wsg, log$sp), paste(got$wsg, got$sp)),
    "the exported groups and species are not the ones the build modelled")
DBI::dbExecute(conn, paste("CREATE TEMP TABLE zz690_q AS", paste(sprintf(
  "SELECT DISTINCT '%s'::text AS wsg, linear_feature_id::bigint AS lf, mad_m3s, mad_m3s_source FROM zz690_kept.%s",
  wsgs, tolower(wsgs)), collapse = " UNION ALL ")))
DBI::dbExecute(conn, "CREATE UNIQUE INDEX ON zz690_q (wsg, lf)")
DBI::dbExecute(conn, "ANALYZE zz690_q")
cols <- c("accessible", "spawning", "rearing", "lake_rearing", "wetland_rearing")
res <- do.call(rbind, lapply(sp, function(x) {
  l <- tolower(x)
  db <- sprintf(
    "SELECT s.watershed_group_code::text AS wsg, s.blue_line_key, s.downstream_route_measure AS dm,
            s.upstream_route_measure AS um, s.length_metre AS len, s.gradient::double precision AS g, %1$s,
            a.access_%2$s::integer AS access, s.linear_feature_id::bigint AS lf, s.stream_order::integer AS o,
            s.edge_type::integer AS e, s.channel_width::double precision AS cw, s.channel_width_source::text AS cws,
            a.has_barriers_%2$s_dnstr AS hb, nullif(split_part(m.mapping_code_%2$s, ';', 2), '') AS mb,
            q.mad_m3s AS q, q.mad_m3s_source AS qs
       FROM %3$s.streams s
       LEFT JOIN %3$s.streams_habitat_%2$s h USING (id_segment, watershed_group_code)
       LEFT JOIN %3$s.streams_access a USING (id_segment, watershed_group_code)
       LEFT JOIN %3$s.streams_mapping_code m USING (id_segment, watershed_group_code)
       LEFT JOIN zz690_q q ON q.wsg = s.watershed_group_code AND q.lf = s.linear_feature_id
      WHERE s.watershed_group_code IN (%4$s)",
    paste(sprintf("coalesce(h.%1$s, false) AS %1$s", cols), collapse = ", "), l, S,
    paste(sprintf("'%s'", unique(log$wsg[log$sp == x])), collapse = ", "))
  ex <- sprintf(
    "SELECT watershed_group_code::text AS wsg, blue_line_key, downstream_route_measure AS dm,
            upstream_route_measure AS um, length_metre AS len, gradient AS g, %s, access,
            linear_feature_id::bigint, stream_order, edge_type, channel_width, channel_width_source::text,
            has_barriers_dnstr, mapping_code_barrier::text, mad_m3s, mad_m3s_source::text
       FROM zz690_kept.export WHERE species = '%s'", paste(cols, collapse = ", "), x)
  d <- DBI::dbGetQuery(conn, sprintf(
    "SELECT (SELECT count(*) FROM (%1$s) a)::integer AS n_db, (SELECT count(*) FROM (%2$s) b)::integer AS n_export,
            (SELECT count(*) FROM ((%1$s) EXCEPT ALL (%2$s)) c)::integer AS db_only,
            (SELECT count(*) FROM ((%2$s) EXCEPT ALL (%1$s)) d)::integer AS export_only", db, ex))
  cbind(species = x, d)
}))
utils::write.csv(res, file.path(out, "export_check.csv"), row.names = FALSE)
print(res)
bad(nrow(res) == 0L || any(res$n_db == 0L), "a species has no rows to compare")
bad(any(res$db_only != 0L | res$export_only != 0L), "the parts differ from the database")
DBI::dbExecute(conn, "DROP TABLE zz690_kept.export")

# --- the barrier parts, every column ------------------------------------------
con <- DBI::dbConnect(duckdb::duckdb())
gp <- Filter(function(e) identical(e$config, C), new$group_parts)
bar <- do.call(rbind, lapply(gp, function(e) {
  tb <- basename(e$dataset)
  ex <- DBI::dbGetQuery(con, sprintf("SELECT * EXCLUDE (config) FROM read_parquet('%s')", file.path(root, e$key)))
  num <- c("blue_line_key", "watershed_key", "downstream_route_measure")
  sel <- vapply(names(ex), function(n) {
    if (n %in% num) return(n)
    if (n == "geom") return("encode(ST_AsBinary(geom), 'hex') AS geom")
    sprintf("%1$s::text AS %1$s", n)
  }, "")
  db <- DBI::dbGetQuery(conn, sprintf("SELECT %s FROM %s.%s WHERE watershed_group_code = '%s'",
                                      paste(sel, collapse = ", "), S, tb, e$wsg))
  if (!is.null(ex$geom)) ex$geom <- tolower(ex$geom)
  key <- function(d) sort(do.call(paste, c(lapply(d, function(v) if (is.numeric(v)) sprintf("%.17g", v) else v), sep = "|")), method = "radix")
  data.frame(dataset = tb, wsg = e$wsg, n_db = nrow(db), n_export = nrow(ex), same = identical(key(db), key(ex)))
}))
DBI::dbDisconnect(con, shutdown = TRUE)
DBI::dbDisconnect(conn)
utils::write.csv(bar, file.path(out, "export_barriers.csv"), row.names = FALSE)
print(bar)
bad(nrow(bar) != 2L * length(wsgs) || !all(bar$same) || any(bar$n_db[bar$dataset == "barriers"] == 0L),
    "a barrier part differs from the database")
if (length(fail)) {
  writeLines(c("fail", fail), verdict)
  stop(paste(fail, collapse = "; "), call. = FALSE)
}
writeLines(paste("pass", unname(tools::md5sum(file.path(root, "manifest.json")))), verdict)
message("check_export: pass")
