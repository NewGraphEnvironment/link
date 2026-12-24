# link#658: which persisted schemas in the local fwapg are settled, i.e. had
# their habitat flags made to follow `streams_access` by lnk_habitat_gate()
# at the newest write of each group. SELECT only.
#
#   Rscript data-raw/logs/access_columns_658/settled.R
#
# Writes settled_groups.csv (one row per schema and group), settled_species.csv
# (one row per schema, group and species) and settled.txt (the summary).
#
# A group is
#   unknown    where it has no finished `log` row, or no `streams_access` row
#              (a zero count over no rows is not evidence);
#   settled    where its newest write was gated: the newest finished `log` row
#              has `habitat_gate_n`, or a finished recompute started after that
#              row ended;
#   unsettled  otherwise.
# The check beside it is the invariant study_area_verify.sql asserts: no row
# `accessible` TRUE where `access_<sp>` = 0.
#
# Two more facts per group, of its newest finished `log` row: `near_river_logged`
# (`near_river` is not null) and `thresholds_logged` (the row's `config_hash`
# has rows in `log_parameters_habitat_thresholds`, FALSE where there is no such
# table).

suppressPackageStartupMessages(library(DBI))

out <- "data-raw/logs/access_columns_658"
stopifnot(dir.exists(out))
schemas <- c("fresh_default", "fresh", "fresh_default_mad",
             "fresh_default_minimal", "fresh_default_parent")

conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L,
                       user = "postgres", password = "postgres")
q <- function(sql, ...) DBI::dbGetQuery(conn, sprintf(sql, ...))
num <- function(x) as.numeric(x) # bigint counts arrive as integer64

one_schema <- function(s) {
  thresholds <- nrow(q(
    "SELECT 1 FROM pg_tables WHERE schemaname = '%s'
        AND tablename = 'log_parameters_habitat_thresholds'", s)) > 0
  log <- q(
    "SELECT DISTINCT ON (watershed_group_code) watershed_group_code AS wsg,
            near_river IS NOT NULL AS near_river_logged,
            %s AS thresholds_logged,
            date_start AS log_start, date_end AS log_end,
            link_version AS log_link_version, fresh_version AS log_fresh_version,
            run_uid AS log_run_uid, habitat_gate_n AS log_gate_n
       FROM %s.log l WHERE date_end IS NOT NULL
      ORDER BY watershed_group_code, date_start DESC, run_id DESC",
    if (thresholds) sprintf(
      "EXISTS (SELECT 1 FROM %s.log_parameters_habitat_thresholds t
                WHERE t.config_hash = l.config_hash)", s) else "FALSE", s)
  open <- q(
    "SELECT watershed_group_code AS wsg, max(date_start) AS open_start
       FROM %s.log WHERE date_end IS NULL GROUP BY 1", s)
  rc <- q(
    "SELECT DISTINCT ON (watershed_group_code) watershed_group_code AS wsg,
            date_start AS rc_start, date_end AS rc_end,
            link_version AS rc_link_version, run_uid AS rc_run_uid,
            habitat_gate_n AS rc_gate_n, habitat_gate_lifted AS rc_gate_lifted
       FROM %s.log_recompute WHERE date_end IS NOT NULL
      ORDER BY watershed_group_code, date_start DESC, recompute_id DESC", s)
  acc <- q(
    "SELECT watershed_group_code AS wsg, count(*) AS n_access_rows
       FROM %s.streams_access GROUP BY 1", s)

  access_cols <- q(
    "SELECT column_name FROM information_schema.columns
      WHERE table_schema = '%s' AND table_name = 'streams_access'", s)$column_name
  tables <- q(
    "SELECT tablename FROM pg_tables
      WHERE schemaname = '%s' AND tablename ~ '^streams_habitat_[a-z]+$'
      ORDER BY 1", s)$tablename
  species <- do.call(rbind, lapply(tables, function(t) {
    sp <- sub("^streams_habitat_", "", t)
    col <- paste0("access_", sp)
    access <- if (col %in% access_cols) paste0("a.", col) else "NULL::int"
    d <- q(
      "SELECT h.watershed_group_code AS wsg, count(*) AS n_rows,
              count(*) FILTER (WHERE h.accessible) AS n_accessible,
              count(*) FILTER (WHERE a.id_segment IS NULL) AS n_no_access_row,
              count(*) FILTER (WHERE a.id_segment IS NOT NULL AND %s IS NULL)
                AS n_access_null,
              count(*) FILTER (WHERE h.accessible AND %s = 0)
                AS n_accessible_blocked
         FROM %s.%s h
         LEFT JOIN %s.streams_access a USING (id_segment, watershed_group_code)
        GROUP BY 1", access, access, s, t, s)
    if (nrow(d) == 0) {
      return(data.frame(schema = s, wsg = NA, species = toupper(sp), n_rows = 0,
                        n_accessible = 0, n_no_access_row = 0,
                        n_access_null = 0, n_accessible_blocked = 0))
    }
    data.frame(schema = s, wsg = d$wsg, species = toupper(sp),
               lapply(d[-1], num))
  }))

  wsgs <- sort(unique(c(log$wsg, open$wsg, acc$wsg,
                        species$wsg[!is.na(species$wsg)])))
  g <- data.frame(schema = s, wsg = wsgs)
  for (d in list(log, open, rc, acc)) {
    g <- merge(g, d, by = "wsg", all.x = TRUE, sort = TRUE)
  }
  g$n_access_rows <- ifelse(is.na(g$n_access_rows), 0, num(g$n_access_rows))
  recomputed <- !is.na(g$rc_start) & !is.na(g$log_end) & g$rc_start > g$log_end
  g$newest_write <- ifelse(is.na(g$log_end), NA,
                           ifelse(recomputed, "recompute", "model"))
  g$status <- ifelse(
    is.na(g$log_end) | g$n_access_rows == 0, "unknown",
    ifelse(recomputed | !is.na(g$log_gate_n), "settled", "unsettled"))
  list(groups = g[c("schema", "wsg", setdiff(names(g), c("schema", "wsg")))],
       species = species)
}

near_river_schemas <- q(
  "SELECT schemaname FROM pg_tables WHERE tablename = 'streams_near_river'"
)$schemaname
res <- lapply(schemas, one_schema)
groups <- do.call(rbind, lapply(res, `[[`, "groups"))
species <- do.call(rbind, lapply(res, `[[`, "species"))
species <- species[order(match(species$schema, schemas), species$species,
                         species$wsg, method = "radix"), ]
stamp <- q("SELECT (now() AT TIME ZONE 'UTC')::timestamp(0)::text AS t")$t
DBI::dbDisconnect(conn)

write.csv(groups, file.path(out, "settled_groups.csv"), row.names = FALSE,
          na = "")
write.csv(species, file.path(out, "settled_species.csv"), row.names = FALSE,
          na = "")

lines <- paste0("read ", stamp, " UTC, the local fwapg; SELECT only")
for (s in schemas) {
  g <- groups[groups$schema == s, ]
  p <- species[species$schema == s, ]
  st <- table(factor(g$status, c("settled", "unsettled", "unknown")))
  settled <- g$wsg[g$status == "settled"]
  sums <- function(d) paste(
    sprintf("%s %s", c("rows", "accessible", "no access row", "access NULL",
                       "accessible where access = 0"),
            format(colSums(d[c("n_rows", "n_accessible", "n_no_access_row",
                               "n_access_null", "n_accessible_blocked")]),
                   big.mark = ",", trim = TRUE)), collapse = "; ")
  by_sp <- vapply(split(p$n_rows, p$species), sum, numeric(1))
  lines <- c(
    lines, "", s,
    sprintf("  groups: %d (settled %d, unsettled %d, unknown %d)", nrow(g),
            st[["settled"]], st[["unsettled"]], st[["unknown"]]),
    sprintf("  finished model rows from link %s",
            paste(sort(unique(na.omit(g$log_link_version))), collapse = ", ")),
    sprintf("  finished recompute rows from link %s",
            paste(sort(unique(na.omit(g$rc_link_version))), collapse = ", ")),
    sprintf("  newest write: recompute %d, model %d; newest writes %s to %s",
            sum(g$newest_write == "recompute", na.rm = TRUE),
            sum(g$newest_write == "model", na.rm = TRUE),
            format(min(c(g$log_end, g$rc_end), na.rm = TRUE), "%Y-%m-%d"),
            format(max(c(g$log_end, g$rc_end), na.rm = TRUE), "%Y-%m-%d")),
    sprintf("  groups with an open log row newer than the finished one: %s",
            paste(g$wsg[!is.na(g$open_start) &
                          (is.na(g$log_start) | g$open_start > g$log_start)],
                  collapse = " ")),
    sprintf("  newest finished builds with near_river logged: %d; with thresholds logged: %d",
            sum(g$near_river_logged %in% TRUE),
            sum(g$thresholds_logged %in% TRUE)),
    paste0("  streams_near_river table: ",
           s %in% near_river_schemas),
    paste0("  all groups: ", sums(p)),
    paste0("  settled groups: ", sums(p[p$wsg %in% settled, ])),
    sprintf("  species with no habitat row: %s",
            paste(names(by_sp)[by_sp == 0], collapse = " ")))
}
writeLines(lines, file.path(out, "settled.txt"))
writeLines(lines)
