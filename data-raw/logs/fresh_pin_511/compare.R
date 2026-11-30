#!/usr/bin/env Rscript
# compare.R — #511's verdict: the fresh pin (0.56.0 to 0.57.0) moves only
# `lake_rearing`, and only onto reservoirs.
#
# Checks the expected set, not "all identical", and stops on anything else:
#   1. every build ended with exit 0, and each digest holds exactly its groups;
#   2. every persisted table's digest with `lake_rearing` left out, its row
#      and column counts, and the output tokens are identical before and after;
#   3. row by row in the database, every `lake_rearing` that differs goes from
#      not TRUE to TRUE on a segment whose `waterbody_key` is a reservoir
#      (`fwa_manmade_waterbodies_poly`), never the other way;
#   4. reported, allowed to move: each group's `log.habitat_gate_n` / `_km`
#      (lnk_habitat_gate() counts `lake_rearing`), and lake hectares per
#      species as lnk_compare_rollup() computes them (lakes and reservoirs).
# Writes compare.csv, lake_rearing_changes.csv, gate.csv, lake_ha.csv and
# builds.csv beside it.
#
# Usage (from the repo root):
#   Rscript data-raw/logs/fresh_pin_511/compare.R
dir <- "data-raw/logs/fresh_pin_511"
read <- function(f) utils::read.csv(file.path(dir, f), stringsAsFactors = FALSE)
schemas <- list(default = c("fresh_pin511_before", "fresh_pin511_after"),
                bcfishpass = c("fresh_pin511_bcfp_before", "fresh_pin511_bcfp_after"))
pairs <- list(default = c("digest_before.csv", "digest_after.csv"),
              bcfishpass = c("digest_bcfp_before.csv", "digest_bcfp_after.csv"))
builds <- list(default = c("NARC", "CHWK"), bcfishpass = "NARC")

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

# 2. Digests without lake_rearing.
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
    stop(cfg, ": ", sum(!m$same), " table-group digests moved outside lake_rearing",
         call. = FALSE)
  }
  tb <- read(sub("\\.csv$", "_tokens.csv", pairs[[cfg]][1]))
  ta <- read(sub("\\.csv$", "_tokens.csv", pairs[[cfg]][2]))
  if (!identical(tb, ta)) stop(cfg, ": output tokens differ", call. = FALSE)
  lb <- m$md5_lake_rearing_before
  la <- m$md5_lake_rearing_after
  m$lake_rearing_same <- (is.na(lb) & is.na(la)) |
    (!is.na(lb) & !is.na(la) & lb == la)
  m[, c("config", "table", "wsg", "n_before", "n_after", "cols_before",
        "cols_after", "md5_before", "md5_after", "same",
        "n_lake_rearing_before", "n_lake_rearing_after", "lake_rearing_same")]
}))
utils::write.csv(out, file.path(dir, "compare.csv"), row.names = FALSE)

# 3. Row by row, in the database.
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L,
                       user = "postgres", password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, sql)
hab_tables <- function(s) {
  q(sprintf("SELECT table_name FROM information_schema.columns
             WHERE table_schema = '%s' AND column_name = 'lake_rearing'
               AND table_name LIKE 'streams_habitat\\_%%'
             ORDER BY 1", s))$table_name
}
chg <- do.call(rbind, lapply(names(schemas), function(cfg) {
  sb <- schemas[[cfg]][1]; sa <- schemas[[cfg]][2]
  tbs <- hab_tables(sa)
  if (!identical(tbs, hab_tables(sb))) stop(cfg, ": habitat tables differ", call. = FALSE)
  do.call(rbind, lapply(tbs, function(tb) {
    d <- q(sprintf(
      "SELECT h_a.watershed_group_code AS wsg, h_a.id_segment,
              h_b.lake_rearing AS before, h_a.lake_rearing AS after,
              s.waterbody_key, s.length_metre,
              (m.waterbody_key IS NOT NULL) AS reservoir,
              (l.waterbody_key IS NOT NULL) AS lake,
              m.area_ha AS reservoir_ha
         FROM %1$s.%3$s h_a
         JOIN %2$s.%3$s h_b
           ON h_b.id_segment = h_a.id_segment
          AND h_b.watershed_group_code = h_a.watershed_group_code
         JOIN %1$s.streams s
           ON s.id_segment = h_a.id_segment
          AND s.watershed_group_code = h_a.watershed_group_code
         LEFT JOIN (SELECT DISTINCT waterbody_key, area_ha
                      FROM whse_basemapping.fwa_manmade_waterbodies_poly) m
           ON m.waterbody_key = s.waterbody_key
         LEFT JOIN (SELECT DISTINCT waterbody_key
                      FROM whse_basemapping.fwa_lakes_poly) l
           ON l.waterbody_key = s.waterbody_key
        WHERE h_a.lake_rearing IS DISTINCT FROM h_b.lake_rearing",
      sa, sb, tb))
    if (!nrow(d)) return(NULL)
    d$config <- cfg
    d$species <- toupper(sub("^streams_habitat_", "", tb))
    d
  }))
}))
if (is.null(chg)) chg <- data.frame()
bad <- if (nrow(chg)) chg[!(chg$after %in% TRUE) | chg$before %in% TRUE |
                            !chg$reservoir | chg$lake, ] else chg
if (nrow(bad)) {
  print(utils::head(bad, 20))
  stop(nrow(bad), " lake_rearing changes are not FALSE to TRUE on a reservoir",
       call. = FALSE)
}
# The digest's per-group lake_rearing verdict must agree with the row compare.
moved <- if (nrow(chg)) {
  unique(paste(chg$config, paste0("streams_habitat_", tolower(chg$species)), chg$wsg))
} else {
  character(0)
}
dig_moved <- with(out[!out$lake_rearing_same, ], paste(config, table, wsg))
if (!setequal(moved, dig_moved)) {
  stop("lake_rearing digests and row compare disagree: rows ",
       paste(setdiff(moved, dig_moved), collapse = "; "), " / digests ",
       paste(setdiff(dig_moved, moved), collapse = "; "), call. = FALSE)
}
utils::write.csv(chg[, intersect(c("config", "wsg", "species", "id_segment",
                                   "waterbody_key", "reservoir_ha",
                                   "length_metre", "before", "after"),
                                 names(chg))],
                 file.path(dir, "lake_rearing_changes.csv"), row.names = FALSE)

# 4. Reported: the gate's counts and lake hectares.
gate <- do.call(rbind, lapply(names(schemas), function(cfg) {
  do.call(rbind, lapply(seq_along(schemas[[cfg]]), function(i) {
    d <- q(sprintf(
      "SELECT DISTINCT ON (watershed_group_code) watershed_group_code AS wsg,
              habitat_gate_n, habitat_gate_km, fresh_version, fresh_sha
         FROM %s.log WHERE date_end IS NOT NULL
        ORDER BY watershed_group_code, date_end DESC", schemas[[cfg]][i]))
    if (!nrow(d)) return(NULL)
    d$config <- cfg
    d$step <- c("before", "after")[i]
    d
  }))
}))
utils::write.csv(gate, file.path(dir, "gate.csv"), row.names = FALSE)

lake_ha <- do.call(rbind, lapply(names(schemas), function(cfg) {
  do.call(rbind, lapply(seq_along(schemas[[cfg]]), function(i) {
    s <- schemas[[cfg]][i]
    un <- paste(sprintf(
      "SELECT '%2$s' AS species, s.watershed_group_code AS wsg, s.waterbody_key
         FROM %1$s.streams s
         JOIN %1$s.%3$s h ON s.id_segment = h.id_segment
          AND s.watershed_group_code = h.watershed_group_code
        WHERE h.lake_rearing = TRUE",
      s, toupper(sub("^streams_habitat_", "", hab_tables(s))), hab_tables(s)),
      collapse = "\nUNION ALL\n")
    d <- q(sprintf(
      "SELECT species, wsg,
              round(SUM(area_ha)::numeric, 2)::float8 AS lake_rearing_ha,
              round(SUM(area_ha) FILTER (WHERE reservoir)::numeric, 2)::float8
                AS reservoir_ha
         FROM (SELECT DISTINCT u.species, u.wsg, p.waterbody_key, p.area_ha,
                      p.reservoir
                 FROM (%s) u
                 JOIN (SELECT waterbody_key, area_ha, FALSE AS reservoir
                         FROM whse_basemapping.fwa_lakes_poly
                       UNION ALL
                       SELECT waterbody_key, area_ha, TRUE
                         FROM whse_basemapping.fwa_manmade_waterbodies_poly) p
                   ON p.waterbody_key = u.waterbody_key) j
        GROUP BY 1, 2 ORDER BY 2, 1", un))
    if (!nrow(d)) return(NULL)
    d$config <- cfg
    d$step <- c("before", "after")[i]
    d
  }))
}))
utils::write.csv(lake_ha, file.path(dir, "lake_ha.csv"), row.names = FALSE)
DBI::dbDisconnect(conn)

st <- st0[st0$exit == 0L, ]
st$minutes <- round(as.numeric(difftime(as.POSIXct(st$end_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
                                        as.POSIXct(st$start_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
                                        units = "mins")), 2)
utils::write.csv(st[, c("step", "config", "wsg", "start_utc", "end_utc",
                        "minutes", "load_start", "load_end")],
                 file.path(dir, "builds.csv"), row.names = FALSE)

agg <- if (nrow(chg)) {
  stats::aggregate(length_metre ~ config + wsg + species, chg,
                   function(x) c(n = length(x), km = round(sum(x) / 1000, 2)))
} else NULL
message(sprintf(
  "[compare] %d table-group digests identical outside lake_rearing; %d lake_rearing rows moved, all FALSE to TRUE on reservoirs (%d reservoirs)",
  nrow(out), nrow(chg), length(unique(chg$waterbody_key))))
if (!is.null(agg)) print(agg)
