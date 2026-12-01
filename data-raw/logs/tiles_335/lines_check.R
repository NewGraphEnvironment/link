# Phase 1 measurement: cut every BULK and MORR segment row of the scratch
# table (the published root's `default`) from its FWA feature and reconcile
# each line's length with its row's length_metre. Run from the repo root
# after load_scratch.R.
pkgload::load_all(quiet = TRUE)
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
rel <- "(SELECT * FROM zz335.fwa_v1_segment
          WHERE config = 'default' AND watershed_group_code IN ('BULK', 'MORR'))"
sql <- link:::.lnk_segment_lines_sql(
  rel, "s.species, s.watershed_group_code, s.length_metre,
        s.upstream_route_measure, f.upstream_route_measure AS f_um")
r <- DBI::dbGetQuery(conn, paste0("
  SELECT watershed_group_code, line_status, count(*) AS n,
         max(abs(ST_Length(geom) - length_metre)) AS max_len_diff,
         sum((upstream_route_measure > f_um)::int) AS past_feature,
         max(upstream_route_measure - f_um) AS max_past
    FROM (", sql, ") q GROUP BY 1, 2 ORDER BY 1, 2"))
r$n <- as.numeric(r$n); r$past_feature <- as.numeric(r$past_feature)
print(r)
n_rows <- DBI::dbGetQuery(conn, paste("SELECT count(*) AS n FROM", rel, "x"))$n |> as.numeric()
cat("rows in BULK+MORR:", n_rows, " cut:", sum(r$n), "\n")
stopifnot(sum(r$n) == n_rows, all(r$line_status == "ok"),
          all(r$max_len_diff < 1e-6))
DBI::dbDisconnect(conn)
