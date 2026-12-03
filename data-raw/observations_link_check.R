# data-raw/observations_link_check.R
#
# Checks a bundle's own fish records (overrides/observations_link.csv, link#542)
# against the database a run will read, and writes nothing:
#
# 1. The checks that need no database (.lnk_observations_link(), the same ones
#    every run makes before it opens).
# 2. The checks that need the Freshwater Atlas and the provincial records
#    (.lnk_observation_source()): a row on no segment, a row whose group is
#    not its segment's, a link key the provincial table holds, and a row naming
#    an observation_key_province the provincial table does not hold. A run
#    makes these in prepare, in every group; run this before a provincial run
#    so a bad row stops nothing there.
# 3. The link rows the provincial records now appear to hold: a provincial
#    record of a code counting as the same species in the group, on the same
#    date and line, within 100 m. A person reads each and, where it is the same
#    record, sets the row's observation_key_province.
#
# Usage: Rscript data-raw/observations_link_check.R --config=default
# Connects with lnk_db_conn() (PG*, else PG_*_SHARE): point it at the database
# the run reads.

suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))

args <- commandArgs(trailingOnly = TRUE)
config <- sub("^--config=", "", grep("^--config=", args, value = TRUE))
if (length(config) != 1L || !nzchar(config)) {
  stop("usage: Rscript data-raw/observations_link_check.R --config=<bundle>",
       call. = FALSE)
}
within_m <- 100

cfg <- lnk_config(config)
loaded <- lnk_load_overrides(cfg)
rows <- .lnk_observations_link(loaded)
cat(sprintf("[observations_link] %s: %d row(s), %d naming a provincial record\n",
            config, nrow(rows), sum(!is.na(rows$observation_key_province))))
if (nrow(rows) == 0L) {
  cat("[observations_link] nothing to check\n")
  quit(save = "no", status = 0L)
}

conn <- lnk_db_conn()
src <- .lnk_observation_source(conn, "pg_temp", "bcfishobs.observations",
                               loaded)
cat("[observations_link] every row is placed on its segment and group;",
    "every provincial key named is held\n")
if (identical(src, "bcfishobs.observations")) {
  cat("[observations_link] every row names a provincial record: no candidates\n")
  quit(save = "no", status = 0L)
}

near <- DBI::dbGetQuery(conn, sprintf(
  "SELECT l.observation_key, l.watershed_group_code,
          l.species_code AS species_link, o.observation_key AS key_province,
          o.species_code AS species_province, o.observation_date,
          round(abs(o.downstream_route_measure
                    - l.downstream_route_measure)::numeric, 1) AS apart_m,
          o.source
     FROM pg_temp.observations_link l
     JOIN bcfishobs.observations o
       ON o.blue_line_key = l.blue_line_key
      AND o.observation_date = l.observation_date
      AND abs(o.downstream_route_measure - l.downstream_route_measure) <= %d
    ORDER BY 1, 7", within_m))
# The same species as counted: a code pair sharing a model species in the
# record's group under the record rule.
map <- .lnk_observation_species_map(cfg, loaded,
                                    unique(rows$watershed_group_code))
as_sp <- function(w, code) {
  unique(c(map$species_code[map$watershed_group_code == w &
                              map$species_obs == code], code))
}
same <- vapply(seq_len(nrow(near)), function(i) {
  length(intersect(as_sp(near$watershed_group_code[i], near$species_link[i]),
                   as_sp(near$watershed_group_code[i],
                         near$species_province[i]))) > 0L
}, logical(1))
near <- near[same, , drop = FALSE]
if (nrow(near) == 0L) {
  cat(sprintf("[observations_link] no provincial record matches a link row (same species, date and line, within %d m)\n",
              within_m))
} else {
  cat(sprintf("[observations_link] %d candidate(s): read each, and set observation_key_province where it is the same record\n",
              nrow(near)))
  print(near, row.names = FALSE)
}
DBI::dbDisconnect(conn)
