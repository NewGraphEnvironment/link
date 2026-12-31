# How much accessible line above 40 m3/s default_tuned leaves out of westslope
# cutthroat (WCT) rearing (link#717). Read-only. From the repository root:
#   Rscript data-raw/logs/cutthroat_limit_717/above_limit.R [out.csv]
# Writes one row per group and river. Flow is wet's annual pick, a line's own
# value: main stems filled along the network are not counted.
args <- commandArgs(trailingOnly = TRUE)
out <- if (length(args) > 0L) args[1] else "data-raw/logs/cutthroat_limit_717/above_limit.csv"
limit <- 40
conn <- fresh::frs_db_conn()
q <- function(...) DBI::dbGetQuery(conn, sprintf(...))
invisible(DBI::dbExecute(conn, "SET statement_timeout = '3min'"))
invisible(DBI::dbExecute(conn, "BEGIN"))

# One row per segment WCT can reach on a line above the limit.
invisible(DBI::dbExecute(conn, sprintf(
  "CREATE TEMP TABLE above_limit_flow ON COMMIT DROP AS
   SELECT linear_feature_id, q_m3s FROM discharge.fwa_v1_segment_monthly
   WHERE scenario = 'historical' AND month = 0 AND pick AND q_m3s > %s", limit)))
invisible(DBI::dbExecute(conn, "ANALYZE above_limit_flow"))
# Nothing but that temporary table is written.
invisible(DBI::dbExecute(conn, "SET TRANSACTION READ ONLY"))

read_build <- function(schema, where) {
  q("SELECT s.watershed_group_code, s.blue_line_key, s.gnis_name,
            s.length_metre::float8 AS m, h.rearing,
            EXISTS (SELECT 1 FROM whse_basemapping.fwa_lakes_poly l
                    WHERE l.waterbody_key = s.waterbody_key)
            OR EXISTS (SELECT 1 FROM whse_basemapping.fwa_manmade_waterbodies_poly r
                       WHERE r.waterbody_key = s.waterbody_key) AS in_lake
     FROM %1$s.streams s
     JOIN above_limit_flow f USING (linear_feature_id)
     JOIN %1$s.streams_access a USING (id_segment, watershed_group_code)
     JOIN %1$s.streams_habitat_wct h USING (id_segment, watershed_group_code)
     WHERE a.access_wct > 0 AND %2$s", schema, where)
}
tuned_groups <- q("SELECT DISTINCT watershed_group_code g FROM fresh_default_tuned.streams_habitat_wct")$g
tuned <- read_build("fresh_default_tuned", "true")
other <- read_build("fresh_default", sprintf(
  "s.watershed_group_code NOT IN (%s)", paste0("'", tuned_groups, "'", collapse = ", ")))
flow <- q("SELECT obj_description('discharge.fwa_v1_segment_monthly'::regclass) x")$x
invisible(DBI::dbExecute(conn, "ROLLBACK"))
DBI::dbDisconnect(conn)

# Where no default_tuned build holds the group, the line outside lakes and
# reservoirs is the most it could leave out: their lines rear at any flow.
roll <- function(x, build, not_drawn) {
  if (nrow(x) == 0L) return(NULL)
  x$not_drawn <- not_drawn(x)
  x$gnis_name[is.na(x$gnis_name)] <- ""
  key <- interaction(x$watershed_group_code, x$gnis_name, drop = TRUE, sep = "|")
  km <- function(v) as.numeric(tapply(v, key, sum)) / 1000
  id <- strsplit(levels(key), "|", fixed = TRUE)
  data.frame(watershed_group_code = vapply(id, `[`, "", 1L),
             river = vapply(id, function(i) if (length(i) > 1L) i[2] else "", ""),
             build = build, accessible_km = km(x$m),
             not_drawn_km = km(x$m * x$not_drawn))
}
res <- rbind(
  roll(tuned, "fresh_default_tuned", function(x) !x$rearing),
  roll(other, "fresh_default (upper bound)", function(x) !x$in_lake))
res$drawn_km <- res$accessible_km - res$not_drawn_km
res <- res[order(res$build != "fresh_default_tuned", res$watershed_group_code, res$river,
                 method = "radix"), ]
num <- c("accessible_km", "drawn_km", "not_drawn_km")
res <- res[c("watershed_group_code", "river", "build", num)]
show <- function(by) {
  a <- stats::aggregate(res[num], res[by], sum)
  a[num] <- round(a[num], 1)
  print(a[order(-a$not_drawn_km), ], row.names = FALSE)
}
res_out <- res
res_out[num] <- lapply(res[num], round, 3)
utils::write.csv(res_out, out, row.names = FALSE)
cat("flow:", flow, "\n")
show("build")
show(c("build", "watershed_group_code"))
show(c("build", "river"))
