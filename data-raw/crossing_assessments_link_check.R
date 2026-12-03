# data-raw/crossing_assessments_link_check.R
#
# Reads a bundle's own field assessments (overrides/crossing_assessments_link.csv,
# link#557) against a persist schema's PSCIS placements and the province's
# assessments, and writes nothing:
#
# 1. The checks that need no database (.lnk_crossing_assessments_link(), the
#    same ones every run makes before it opens).
# 2. Rows whose crossing the province has since assessed: a PSCIS assessment
#    of the row's stream_crossing_id, or of the PSCIS crossing the build matched
#    to the row's modelled_crossing_id (<schema>.pscis), dated on or after
#    ours. A person decides whether our row still says something the
#    province's does not.
# 3. Rows whose key this database does not hold: a stream_crossing_id with no
#    PSCIS assessment (whse_fish.pscis_assessment_svw), or a
#    modelled_crossing_id that is neither a modelled crossing
#    (fresh.modelled_stream_crossings) nor matched to a PSCIS crossing in
#    <schema>.pscis. A typo, or a host loaded before the crossing; such a row
#    rules nothing.
# 4. Rows keyed by a modelled crossing that is in the database and that no
#    PSCIS crossing is matched to in <schema>.pscis: our row rules the
#    modelled crossing. Where the
#    province has published that crossing and the build left the two
#    unmatched, both crossings exist and the PSCIS one is ruled by the
#    province's assessment.
#
# A schema's pscis table holds the groups its builds ran at 0.96.0 or later.
#
# Usage: Rscript data-raw/crossing_assessments_link_check.R --config=default --schema=fresh_default
# Connects with lnk_db_conn() (PG*, else PG_*_SHARE).

suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))

args <- commandArgs(trailingOnly = TRUE)
arg <- function(k) sub(paste0("^--", k, "="), "",
                       grep(paste0("^--", k, "="), args, value = TRUE))
config <- arg("config")
schema <- arg("schema")
if (length(config) != 1L || length(schema) != 1L) {
  stop("usage: Rscript data-raw/crossing_assessments_link_check.R ",
       "--config=<bundle> --schema=<persist schema>", call. = FALSE)
}
.lnk_validate_identifier(schema, "schema")

cfg <- lnk_config(config)
rows <- .lnk_crossing_assessments_link(lnk_load_overrides(cfg))
if (is.null(rows)) {
  cat(sprintf("[crossing_assessments_link] %s declares no file\n", config))
  quit(save = "no", status = 0L)
}
cat(sprintf("[crossing_assessments_link] %s: %d row(s)\n", config, nrow(rows)))
if (nrow(rows) == 0L) quit(save = "no", status = 0L)

conn <- lnk_db_conn()
DBI::dbWriteTable(conn, "cal_rows", rows, temporary = TRUE, overwrite = TRUE)
later <- DBI::dbGetQuery(conn, sprintf(
  "WITH r AS (
     SELECT c.stream_crossing_id AS row_scid, c.modelled_crossing_id AS row_mcid,
            c.assessment_date AS ours, c.barrier_result_code AS ours_result,
            coalesce(c.stream_crossing_id, p.stream_crossing_id) AS scid
       FROM pg_temp.cal_rows c
       LEFT JOIN %s.pscis p
         ON c.stream_crossing_id IS NULL
        AND p.modelled_crossing_id = c.modelled_crossing_id)
   SELECT r.row_scid, r.row_mcid, r.ours, r.ours_result, r.scid,
          a.assessment_date AS province, a.barrier_result_code AS province_result
     FROM r
     JOIN whse_fish.pscis_assessment_svw a ON a.stream_crossing_id = r.scid
    WHERE a.assessment_date >= r.ours
    ORDER BY 1, 2", schema))
if (nrow(later) == 0L) {
  cat("[crossing_assessments_link] no row's crossing has a provincial assessment dated on or after ours\n")
} else {
  cat(sprintf("[crossing_assessments_link] %d row(s) the province has since assessed:\n",
              nrow(later)))
  print(later, row.names = FALSE)
}
unknown <- DBI::dbGetQuery(conn, sprintf(
  "SELECT c.stream_crossing_id, c.modelled_crossing_id
     FROM pg_temp.cal_rows c
    WHERE CASE WHEN c.stream_crossing_id IS NOT NULL
               THEN NOT EXISTS (SELECT 1 FROM whse_fish.pscis_assessment_svw a
                                 WHERE a.stream_crossing_id = c.stream_crossing_id)
               ELSE NOT EXISTS (SELECT 1 FROM fresh.modelled_stream_crossings m
                                 WHERE m.modelled_crossing_id = c.modelled_crossing_id)
                AND NOT EXISTS (SELECT 1 FROM %s.pscis p
                                 WHERE p.modelled_crossing_id = c.modelled_crossing_id)
          END
    ORDER BY 1, 2", schema))
if (nrow(unknown) > 0L) {
  cat(sprintf("[crossing_assessments_link] %d row(s) naming a crossing this database does not hold (a typo, or a host loaded before it): such a row rules nothing\n",
              nrow(unknown)))
  print(unknown, row.names = FALSE)
}
unmatched <- DBI::dbGetQuery(conn, sprintf(
  "SELECT c.modelled_crossing_id
     FROM pg_temp.cal_rows c
    WHERE c.stream_crossing_id IS NULL
      AND EXISTS (SELECT 1 FROM fresh.modelled_stream_crossings m
                   WHERE m.modelled_crossing_id = c.modelled_crossing_id)
      AND NOT EXISTS (SELECT 1 FROM %s.pscis p
                       WHERE p.modelled_crossing_id = c.modelled_crossing_id)
    ORDER BY 1", schema))
if (nrow(unmatched) > 0L) {
  cat(sprintf("[crossing_assessments_link] %d row(s) on a modelled crossing no PSCIS crossing is matched to in %s: our row rules the modelled crossing; a PSCIS crossing published there and left unmatched would be ruled by the province's\n",
              nrow(unmatched), schema))
  print(unmatched, row.names = FALSE)
}
DBI::dbDisconnect(conn)
