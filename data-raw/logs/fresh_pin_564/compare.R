#!/usr/bin/env Rscript
# compare.R — #564's verdict: at fresh 0.58.0 nothing persisted moves, and
# leaving each point's segment to frs_aggregate() moves no per-crossing row.
#
# Checks the expected set and stops on anything else:
#   1. every build ended with exit 0, and each digest holds exactly its groups;
#   2. every persisted table's digest, row and column counts, and the output
#      tokens are identical before and after the pin;
#   3. arms A and B (aggregate.R) give identical per-point rows, every column,
#      exact, in every case;
#   4. arm C (the restriction removed on fresh 0.57.0) differs from A in the
#      habitat totals (the `*_km` columns but the below-barrier ones) only at
#      points inside two FWA segments, is never below A there (it adds what
#      lies upstream by the second segment's codes), and moves at one point at
#      least. Reported, not a stop: overlap points with habitat upstream that
#      do not move (the second segment's codes reach none of that species'
#      habitat), overlap points that move with an arm-A total of zero, and
#      below-barrier totals that move.
# Writes compare.csv, arms.csv, overlap_summary.csv (per species, every point
# inside two segments), overlap_points.csv (the real crossings there, and any
# unmoved point with habitat upstream) and builds.csv beside it.
#
# Usage (from the repo root):
#   Rscript data-raw/logs/fresh_pin_564/compare.R
dir <- "data-raw/logs/fresh_pin_564"
read <- function(f) utils::read.csv(file.path(dir, f), stringsAsFactors = FALSE)
pairs <- list(default = c("digest_before.csv", "digest_after.csv"),
              bcfishpass = c("digest_bcfp_before.csv", "digest_bcfp_after.csv"))
builds <- list(default = c("ADMS", "BBAR", "BULK"), bcfishpass = "ADMS")

# 1. Every build ended with an exit-0 row.
st0 <- do.call(rbind, lapply(c("status_before.tsv", "status_after.tsv"), function(f) {
  utils::read.delim(file.path(dir, f), stringsAsFactors = FALSE)
}))
for (step in c("before", "after")) for (cfg in names(builds)) for (w in builds[[cfg]]) {
  r <- st0[st0$step == step & st0$config == cfg & st0$wsg == w, ]
  if (!nrow(r) || r$exit[nrow(r)] != 0L) {
    stop(step, " ", cfg, " ", w, ": no successful build", call. = FALSE)
  }
}

# 2. Digests and tokens.
out <- do.call(rbind, lapply(names(pairs), function(cfg) {
  b <- read(pairs[[cfg]][1])
  a <- read(pairs[[cfg]][2])
  for (d in list(b, a)) {
    if (!setequal(unique(d$wsg), builds[[cfg]])) {
      stop(cfg, ": digest groups are ", paste(sort(unique(d$wsg)), collapse = ", "),
           ", not ", paste(builds[[cfg]], collapse = ", "), call. = FALSE)
    }
  }
  key <- function(d) paste(d$table, d$wsg)
  if (!setequal(key(b), key(a))) {
    stop(cfg, ": tables or groups differ: before only ",
         paste(setdiff(key(b), key(a)), collapse = "; "), " / after only ",
         paste(setdiff(key(a), key(b)), collapse = "; "), call. = FALSE)
  }
  m <- merge(b, a, by = c("table", "wsg"), suffixes = c("_before", "_after"))
  m$config <- cfg
  m$same <- m$n_before == m$n_after & m$cols_before == m$cols_after &
    m$md5_before == m$md5_after
  if (!all(m$same)) {
    print(m[!m$same, c("config", "table", "wsg", "n_before", "n_after",
                       "cols_before", "cols_after")])
    stop(cfg, ": ", sum(!m$same), " table-group digests moved", call. = FALSE)
  }
  tb <- read(sub("\\.csv$", "_tokens.csv", pairs[[cfg]][1]))
  ta <- read(sub("\\.csv$", "_tokens.csv", pairs[[cfg]][2]))
  if (!setequal(tb$wsg, builds[[cfg]])) stop(cfg, ": token rows miss a group", call. = FALSE)
  if (!identical(tb, ta)) stop(cfg, ": output tokens differ", call. = FALSE)
  m[, c("config", "table", "wsg", "n_before", "n_after", "cols_before",
        "cols_after", "md5_before", "md5_after", "same")]
}))
utils::write.csv(out, file.path(dir, "compare.csv"), row.names = FALSE)

# 3 and 4. The arms, in the database.
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L,
                       user = "postgres", password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, sql)
cases <- data.frame(config = c("default", "default", "default", "bcfishpass"),
                    wsg = c("ADMS", "BBAR", "BULK", "ADMS"))
arms <- NULL
ov_rows <- NULL
for (i in seq_len(nrow(cases))) {
  cfg <- cases$config[i]
  w <- tolower(cases$wsg[i])
  tb <- function(a) sprintf("zz564_out.%s_%s_%s", a, cfg, w)
  pts <- sprintf("zz564_in.%s_%s_pts", cfg, w)
  n <- vapply(c("a", "b", "c"), function(a)
    q(sprintf("SELECT count(*)::int AS n FROM %s", tb(a)))$n, integer(1))
  # counts cast to int in SQL: a bigint arrives as integer64, which base R
  # reads as its raw bits without bit64
  ab <- q(sprintf(
    "SELECT ((SELECT count(*) FROM (SELECT * FROM %1$s EXCEPT ALL SELECT * FROM %2$s) x) +
             (SELECT count(*) FROM (SELECT * FROM %2$s EXCEPT ALL SELECT * FROM %1$s) y))::int AS n",
    tb("a"), tb("b")))$n
  if (n["a"] != n["b"] || ab != 0 || n["a"] == 0) {
    stop(cfg, " ", cases$wsg[i], ": arms A and B differ (rows ", n["a"], " / ",
         n["b"], ", rows in one only ", ab, ")", call. = FALSE)
  }
  km <- q(sprintf(
    "SELECT column_name FROM information_schema.columns
      WHERE table_schema = 'zz564_out' AND table_name = '%s'
        AND column_name LIKE '%%\\_km' ORDER BY ordinal_position",
    sub("^zz564_out\\.", "", tb("a"))))$column_name
  tot <- km[!grepl("belowupstrbarriers", km)]
  bel <- km[grepl("belowupstrbarriers", km)]
  differ <- function(cols) paste(sprintf("a.%1$s IS DISTINCT FROM c.%1$s", cols),
                                 collapse = " OR ")
  d <- q(sprintf(
    "WITH ov AS (
       SELECT p.pt_id, p.real, count(s.linear_feature_id) > 1 AS overlap
         FROM %1$s p
         LEFT JOIN whse_basemapping.fwa_stream_networks_sp s
           ON s.blue_line_key = p.blue_line_key
          AND p.downstream_route_measure >= s.downstream_route_measure
          AND p.downstream_route_measure < s.upstream_route_measure
        GROUP BY 1, 2)
     SELECT a.pt_id, a.species_code, ov.real, ov.overlap,
            (%4$s) AS tot_moved, (%5$s) AS bel_moved,
            (%6$s) > 0 AS a_tot_pos, (%7$s) AS c_below_a,
            a.spawning_km::float8 AS a_spawning_km, c.spawning_km::float8 AS c_spawning_km,
            a.rearing_km::float8 AS a_rearing_km, c.rearing_km::float8 AS c_rearing_km
       FROM %2$s a
       JOIN %3$s c ON c.pt_id = a.pt_id AND c.species_code = a.species_code
       JOIN ov ON ov.pt_id = a.pt_id",
    pts, tb("a"), tb("c"), differ(tot), differ(bel),
    paste(sprintf("COALESCE(a.%s, 0)", tot), collapse = " + "),
    paste(sprintf("c.%1$s < a.%1$s", tot), collapse = " OR ")))
  if (nrow(d) != n["a"] || n["c"] != n["a"]) {
    stop(cfg, " ", cases$wsg[i], ": arms A and C do not pair row for row", call. = FALSE)
  }
  bad <- d[d$tot_moved & !d$overlap, ]
  if (nrow(bad)) {
    print(utils::head(bad, 20))
    stop(cfg, " ", cases$wsg[i], ": arm C moves ", nrow(bad),
         " totals at points inside one segment", call. = FALSE)
  }
  low <- d[d$c_below_a %in% TRUE, ]
  if (nrow(low)) {
    print(utils::head(low, 20))
    stop(cfg, " ", cases$wsg[i], ": arm C is below arm A in ", nrow(low),
         " rows", call. = FALSE)
  }
  arms <- rbind(arms, data.frame(
    config = cfg, wsg = cases$wsg[i], rows = n[["a"]],
    points = length(unique(d$pt_id)),
    real_points = length(unique(d$pt_id[d$real])),
    overlap_real = length(unique(d$pt_id[d$overlap & d$real])),
    overlap_synthetic = length(unique(d$pt_id[d$overlap & !d$real])),
    ab_rows_differ = ab,
    c_moved_rows = sum(d$tot_moved),
    c_moved_real_points = length(unique(d$pt_id[d$tot_moved & d$real])),
    c_moved_zero_total = sum(d$tot_moved & !d$a_tot_pos),
    c_unmoved_overlap_habitat = sum(d$overlap & d$a_tot_pos & !d$tot_moved),
    c_below_moved_rows = sum(d$bel_moved),
    c_below_moved_one_segment = sum(d$bel_moved & !d$overlap)))
  if (any(d$overlap)) {
    o <- d[d$overlap, ]
    o$config <- cfg
    o$wsg <- cases$wsg[i]
    ov_rows <- rbind(ov_rows, o)
  }
}
DBI::dbDisconnect(conn)
if (sum(arms$c_moved_rows) == 0) {
  stop("arm C moved no row: the comparison cannot see the double count", call. = FALSE)
}
utils::write.csv(arms, file.path(dir, "arms.csv"), row.names = FALSE)
ov_sum <- stats::aggregate(
  cbind(points = 1L, moved = tot_moved, moved_zero_total = tot_moved & !a_tot_pos,
        unmoved_with_habitat = a_tot_pos & !tot_moved) ~ config + wsg + real + species_code,
  ov_rows, sum)
utils::write.csv(ov_sum[order(ov_sum$config, ov_sum$wsg, -ov_sum$real, ov_sum$species_code), ],
                 file.path(dir, "overlap_summary.csv"), row.names = FALSE)
# Row by row: the real crossings at an overlap, and any overlap point with
# habitat upstream that did not move (the synthetic points are summarised).
ov_rows <- ov_rows[ov_rows$real | (ov_rows$a_tot_pos & !ov_rows$tot_moved), ]
num <- vapply(ov_rows, is.numeric, logical(1))
ov_rows[num] <- lapply(ov_rows[num], round, 3)
utils::write.csv(ov_rows[, c("config", "wsg", "pt_id", "real", "species_code",
                             "a_tot_pos", "tot_moved", "bel_moved",
                             "a_spawning_km", "c_spawning_km",
                             "a_rearing_km", "c_rearing_km")],
                 file.path(dir, "overlap_points.csv"), row.names = FALSE)

st <- st0[st0$exit == 0L, ]
st$minutes <- round(as.numeric(difftime(as.POSIXct(st$end_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
                                        as.POSIXct(st$start_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
                                        units = "mins")), 2)
utils::write.csv(st[, c("step", "config", "wsg", "start_utc", "end_utc",
                        "minutes", "load_start", "load_end")],
                 file.path(dir, "builds.csv"), row.names = FALSE)
message(sprintf(
  "[compare] %d table-group digests and the tokens identical; arms A and B identical in %d rows; arm C moved %d rows, all at overlap points",
  nrow(out), sum(arms$rows), sum(arms$c_moved_rows)))
print(arms)
