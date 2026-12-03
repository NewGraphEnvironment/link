#!/usr/bin/env Rscript
# standin_diff.R — one group built from the branch under default against the
# same group under the scratch bundle holding stand-in rows (never part of the
# package; its files are in standin_bundle/): which rows of each persisted table differ, keyed
# by line and measure rather than id_segment, which a new cut renumbers. Prints
# per table the rows only on either side with their lines and measure ranges,
# so each difference can be traced to a stand-in row.
#
# Usage: Rscript standin_diff.R <WSG> <out csv>
args <- commandArgs(trailingOnly = TRUE)
w <- args[[1]]; out <- args[[2]]
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L, user = "postgres",
                       password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, sql)
sa <- "zz552_default_branch"; sb <- "zz552_default_standin"
tables <- q(sprintf(
  "SELECT table_name FROM information_schema.tables
    WHERE table_schema = '%s' AND table_type = 'BASE TABLE'
      AND table_name NOT LIKE 'log%%' ORDER BY 1", sa))$table_name
rows_of <- function(s, t) {
  cols <- q(sprintf(
    "SELECT column_name FROM information_schema.columns
      WHERE table_schema = '%s' AND table_name = '%s'
        AND column_name NOT IN ('id_segment', 'geom') ORDER BY ordinal_position",
    s, t))$column_name
  if (!"watershed_group_code" %in% cols) return(NULL)
  has_seg <- t != "streams" && "id_segment" %in% q(sprintf(
    "SELECT column_name FROM information_schema.columns
      WHERE table_schema = '%s' AND table_name = '%s'", s, t))$column_name
  pos <- if (t == "streams" || has_seg) "k.blue_line_key AS k_blk,
    round(k.downstream_route_measure::numeric, 3) AS k_drm," else ""
  join <- if (has_seg) sprintf("JOIN %s.streams k ON k.id_segment = x.id_segment
    AND k.watershed_group_code = x.watershed_group_code", s) else
    if (t == "streams") "JOIN (SELECT 1) j ON true" else ""
  from <- if (t == "streams") sprintf("%s.streams x CROSS JOIN LATERAL (SELECT x.blue_line_key, x.downstream_route_measure) k", s) else
    sprintf("%s.%s x %s", s, t, join)
  q(sprintf("SELECT %s ROW(%s)::text AS r FROM %s WHERE x.watershed_group_code = '%s'",
            pos, paste0("x.", cols, collapse = ", "), from, w))
}
res <- list()
for (t in tables) {
  a <- rows_of(sa, t); if (is.null(a)) next
  b <- rows_of(sb, t)
  key <- function(d) if ("k_blk" %in% names(d)) paste(d$k_blk, d$k_drm, d$r) else d$r
  only_a <- a[!key(a) %in% key(b), , drop = FALSE]
  only_b <- b[!key(b) %in% key(a), , drop = FALSE]
  if (nrow(only_a) + nrow(only_b) == 0L) next
  for (side in c("branch", "standin")) {
    d <- if (side == "branch") only_a else only_b
    if (nrow(d) == 0L) next
    if ("k_blk" %in% names(d)) {
      g <- stats::aggregate(k_drm ~ k_blk, d, function(x) c(min(x), max(x), length(x)))
      for (i in seq_len(nrow(g))) res[[length(res) + 1L]] <- data.frame(
        table = t, side = side, blue_line_key = g$k_blk[i],
        drm_min = g$k_drm[i, 1], drm_max = g$k_drm[i, 2], n = g$k_drm[i, 3],
        rows = NA_character_)
    } else {
      res[[length(res) + 1L]] <- data.frame(
        table = t, side = side, blue_line_key = NA, drm_min = NA, drm_max = NA,
        n = nrow(d), rows = paste(d$r, collapse = " | "))
    }
  }
}
res <- do.call(rbind, res)
if (is.null(res)) res <- data.frame(table = character(0))
write.csv(res, out, row.names = FALSE)
print(res[, setdiff(names(res), "rows")], row.names = FALSE)
DBI::dbDisconnect(conn)
