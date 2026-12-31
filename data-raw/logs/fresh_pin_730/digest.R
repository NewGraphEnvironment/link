# digest.R — digest every persisted table of a scratch schema, for #730's
# before/after comparison. Sourced by compare.R; adapted from
# data-raw/logs/fresh_pin_564/digest.R.
#
# digest_tables(): one row per base table but the log tables, and per group in
# it: the row count, the column count and an md5 over the sorted md5s of the
# rows, each row the text of its columns in name order (doubles print at full
# precision and geometry as hex EWKB, so the digest is exact). An empty table
# is a row with n = 0. A table with no watershed_group_code stops it.
digest_tables <- function(conn, schema, only = NULL) {
  q <- function(sql) DBI::dbGetQuery(conn, sql)
  cols <- q(sprintf(
    "SELECT c.table_name, c.column_name
       FROM information_schema.columns c
       JOIN information_schema.tables t USING (table_schema, table_name)
      WHERE c.table_schema = '%s' AND t.table_type = 'BASE TABLE'
        AND c.table_name !~ '^log(_|$)'", schema))
  tables <- sort(unique(cols$table_name), method = "radix")
  if (!length(tables)) stop(schema, " holds no table", call. = FALSE)
  if (!is.null(only)) tables <- intersect(tables, only)
  do.call(rbind, lapply(tables, function(tb) {
    cn <- sort(cols$column_name[cols$table_name == tb], method = "radix")
    if (!"watershed_group_code" %in% cn) {
      stop(schema, ".", tb, " has no watershed_group_code", call. = FALSE)
    }
    d <- q(sprintf(
      "SELECT watershed_group_code AS grp, count(*)::int AS n,
              md5(string_agg(h, '' ORDER BY h COLLATE \"C\")) AS md5
         FROM (SELECT watershed_group_code, md5(row(%s)::text) AS h
                 FROM %s.%s t) x
        GROUP BY 1 ORDER BY 1", paste0("t.", cn, collapse = ", "), schema, tb))
    if (!nrow(d)) d <- data.frame(grp = "(none)", n = 0L, md5 = "")
    data.frame(table = tb, grp = d$grp, n = d$n, md5 = d$md5, cols = length(cn))
  }))
}

# log_facts(): the newest finished log row as column/value text, without the
# columns that name the run, the moment or the code (compare.R reads those
# apart). A column added to `log` later is compared unless it is listed here.
log_stamps <- c("run_id", "date_start", "date_end", "run_uid", "run_label",
                "host", "link_version", "link_sha", "link_dirty",
                "fresh_version", "fresh_sha", "fresh_dirty",
                "fresh_sha_source", "schema_persist")
log_facts <- function(conn, schema) {
  d <- DBI::dbGetQuery(conn, sprintf(
    "SELECT e.key, e.value
       FROM (SELECT * FROM %s.log WHERE date_end IS NOT NULL
              ORDER BY date_start DESC LIMIT 1) l,
            LATERAL jsonb_each_text(to_jsonb(l)) e ORDER BY e.key COLLATE \"C\"",
    schema))
  if (!nrow(d)) stop(schema, ".log has no finished row", call. = FALSE)
  gone <- setdiff(log_stamps, d$key)
  if (length(gone)) stop("log has no column ", paste(gone, collapse = ", "), call. = FALSE)
  d <- d[!d$key %in% log_stamps, ]
  rownames(d) <- NULL
  d
}
