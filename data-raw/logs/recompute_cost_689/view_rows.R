# Rows each species' access view holds province-wide, from the published `default` barriers (link#689).
#
#   aws s3 sync s3://fresh-bc/habitat/fwa/v1/barriers/config=default/ <dir>/barriers/
#   aws s3 sync s3://fresh-bc/habitat/fwa/v1/barrier_overrides/config=default/ <dir>/overrides/
#   Rscript data-raw/logs/recompute_cost_689/view_rows.R <dir>
#
# The filter is the view's own (R/lnk_barriers_views.R): natural and user-definite sources that block
# the species, less those with an override within 1 m, user-definite ones exempt. The parts hold no run
# id of their own; the manifest live when they were read named run 20261230_131328-1dc82bc1.
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1]))
dir <- commandArgs(TRUE)[1]
species <- c("BT", "CH", "CM", "CO", "GR", "KO", "PK", "RB", "SK", "ST", "WCT")
conn <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
part <- function(what) sprintf("read_parquet('%s/%s/part-*.parquet')", dir, what)
n_groups <- DBI::dbGetQuery(conn, sprintf(
  "SELECT count(DISTINCT watershed_group_code)::INT AS n FROM %s", part("barriers")))$n
if (n_groups != 241L) stop("want the barriers of 241 groups, got ", n_groups, call. = FALSE)

# `blocks_species` is exported as Postgres array text: {BT,CH}.
rows <- do.call(rbind, lapply(species, function(sp) {
  DBI::dbGetQuery(conn, sprintf(
    "WITH b AS (
       SELECT barrier_source, blue_line_key AS blk, downstream_route_measure AS m
       FROM %s
       WHERE list_contains(string_split(trim(blocks_species, '{}'), ','), '%s')
         AND barrier_source IN ('GRADIENT', 'FALLS', 'SUBSURFACE_FLOW', 'USER_DEFINITE')),
     o AS (SELECT DISTINCT blue_line_key AS blk, downstream_route_measure AS m FROM %s WHERE species_code = '%s')
     SELECT '%s' AS species, count(*)::INT AS rows_before_overrides,
            (count(*) FILTER (WHERE barrier_source = 'USER_DEFINITE' OR NOT EXISTS (
               SELECT 1 FROM o WHERE o.blk = b.blk AND abs(o.m - b.m) < 1)))::INT AS rows_in_view
     FROM b", part("barriers"), sp, part("overrides"), sp, sp))
}))
DBI::dbDisconnect(conn, shutdown = TRUE)
utils::write.csv(rows, file.path(here, "view_rows.csv"), row.names = FALSE, quote = FALSE)
print(rows)
