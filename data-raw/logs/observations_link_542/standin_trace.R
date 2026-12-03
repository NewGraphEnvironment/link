#!/usr/bin/env Rscript
# standin_trace.R — the values the README quotes for link#552's stand-in builds,
# read from the branch build (zz552_default_branch) and the stand-in build
# (zz552_default_standin), segments matched on line and start:
#   standin_trace_DUNC.csv  provincial records on the stand-in's line, the
#                           segments around its measure on both sides, and
#                           DUNC's cutthroat-coded provincial records;
#   standin_trace_ADMS.csv  the barriers at the two lift positions, and every
#                           streams_access column that moved, as before -> after
#                           with the segments and lines it moved on.
#
# Usage: Rscript data-raw/logs/observations_link_542/standin_trace.R <out dir>
dir <- commandArgs(trailingOnly = TRUE)[[1]]
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L, user = "postgres",
                       password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, sql)
txt <- function(d) { d[] <- lapply(d, as.character); d }

dunc <- rbind(
  txt(q("SELECT 'provincial records on line 356554215' AS what,
                count(*)::text AS value, NULL AS detail
           FROM bcfishobs.observations WHERE blue_line_key = 356554215")),
  txt(q("SELECT 'segment, ' || side AS what,
                round(downstream_route_measure::numeric, 1)::text AS value,
                round((downstream_route_measure + length_metre)::numeric, 1)::text
                  AS detail
           FROM (SELECT 'branch' AS side, * FROM zz552_default_branch.streams
                 UNION ALL
                 SELECT 'standin', * FROM zz552_default_standin.streams) s
          WHERE watershed_group_code = 'DUNC' AND blue_line_key = 356554215
            AND downstream_route_measure < 3600
            AND downstream_route_measure + length_metre > 3200
          ORDER BY side, downstream_route_measure")),
  txt(q("SELECT 'cutthroat-coded provincial record' AS what,
                observation_key AS value,
                species_code || ' ' || observation_date || ' ' || source AS detail
           FROM bcfishobs.observations
          WHERE watershed_group_code = 'DUNC'
            AND species_code IN ('CT', 'CCT', 'ACT', 'CT/RB')")))
write.csv(dunc, file.path(dir, "standin_trace_DUNC.csv"), row.names = FALSE)

bar <- txt(q("SELECT 'barrier at a lift position' AS what, id_barrier AS value,
                     blue_line_key || ' ' ||
                       round(downstream_route_measure::numeric, 1) || ' ' ||
                       array_to_string(blocks_species, ';') AS detail
                FROM zz552_default_standin.barriers
               WHERE watershed_group_code = 'ADMS' AND barrier_source = 'GRADIENT'
                 AND ((blue_line_key = 356246598
                       AND abs(downstream_route_measure - 120) < 2)
                   OR (blue_line_key = 356333292
                       AND abs(downstream_route_measure - 1355) < 2))
               ORDER BY 2"))
cols <- q("SELECT column_name FROM information_schema.columns
            WHERE table_schema = 'zz552_default_branch'
              AND table_name = 'streams_access'
              AND column_name NOT IN ('id_segment', 'watershed_group_code')
            ORDER BY ordinal_position")$column_name
pair <- "SELECT s.blue_line_key AS blk,
                round(s.downstream_route_measure::numeric, 3) AS drm, x.*
           FROM %1$s.streams s
           JOIN %1$s.streams_access x USING (id_segment, watershed_group_code)
          WHERE s.watershed_group_code = 'ADMS'"
moved <- do.call(rbind, lapply(cols, function(cl) txt(q(sprintf(
  "SELECT '%3$s' AS what, a.%3$s::text || ' -> ' || b.%3$s::text AS value,
          count(*) || ' segments on ' || count(DISTINCT a.blk) || ' lines' AS detail
     FROM (%1$s) a JOIN (%2$s) b USING (blk, drm)
    WHERE a.%3$s IS DISTINCT FROM b.%3$s
    GROUP BY a.%3$s, b.%3$s ORDER BY 2",
  sprintf(pair, "zz552_default_branch"), sprintf(pair, "zz552_default_standin"),
  cl)))))
write.csv(rbind(bar, moved), file.path(dir, "standin_trace_ADMS.csv"),
          row.names = FALSE)
DBI::dbDisconnect(conn)
