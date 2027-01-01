# digest.R — digest every persisted table of a scratch schema, for #730's
# before/after comparison. Sourced by compare.R; adapted from
# data-raw/logs/fresh_pin_564/digest.R.
#
# digest_tables(): one row per base table but log and log_input, and per group in
# it: the row count, the column count and an md5 over the sorted md5s of the
# rows, each row the text of its columns in name order (doubles print at full
# precision and geometry as hex EWKB, so the digest is exact). An empty table
# is a row with n = 0. The bundle's own tables (log_dimensions,
# log_parameters_*) are keyed by config_hash and digested under it. Any other
# table with no watershed_group_code stops it. `shape` is an md5 over the
# columns' order, names, full types (length and geometry subtype) and NOT NULL. Left to compare.R: `log` and `log_input`,
# column by column; log_recompute and log_downstream_load have to be empty.
digest_tables <- function(conn, schema) {
  q <- function(sql) DBI::dbGetQuery(conn, sql)
  cols <- q(sprintf(
    "SELECT c.relname::text AS table_name, a.attname::text AS column_name,
            format_type(a.atttypid, a.atttypmod) || CASE WHEN a.attnotnull
              THEN ' NOT NULL' ELSE '' END AS type, a.attnum::int AS pos
       FROM pg_class c JOIN pg_attribute a ON a.attrelid = c.oid
      WHERE c.relnamespace = '%s'::regnamespace AND c.relkind IN ('r', 'p')
        AND a.attnum > 0 AND NOT a.attisdropped
        AND c.relname NOT IN ('log', 'log_input')
      ORDER BY 1, a.attnum", schema))
  tables <- sort(unique(cols$table_name), method = "radix")
  if (!length(tables)) stop(schema, " holds no table", call. = FALSE)
  do.call(rbind, lapply(tables, function(tb) {
    cn <- sort(cols$column_name[cols$table_name == tb], method = "radix")
    key <- intersect(c("watershed_group_code",
                       if (grepl("^log_(dimensions|parameters_)", tb)) "config_hash"), cn)[1]
    if (is.na(key)) stop(schema, ".", tb, " has no watershed_group_code", call. = FALSE)
    this <- cols[cols$table_name == tb, ]
    shape <- digest::digest(paste(this$pos, this$column_name, this$type, collapse = ";"),
                            algo = "md5", serialize = FALSE)
    d <- q(sprintf(
      "SELECT %1$s AS grp, count(*)::int AS n,
              md5(string_agg(h, '' ORDER BY h COLLATE \"C\")) AS md5
         FROM (SELECT %1$s, md5(row(%2$s)::text) AS h FROM %3$s.%4$s t) x
        GROUP BY 1 ORDER BY 1", key, paste0("t.", cn, collapse = ", "), schema, tb))
    if (tb %in% c("log_recompute", "log_downstream_load") && nrow(d)) {
      stop(schema, ".", tb, " holds rows: nothing here should have written it", call. = FALSE)
    }
    if (!nrow(d)) d <- data.frame(grp = "(none)", n = 0L, md5 = "")
    data.frame(table = tb, grp = d$grp, n = d$n, md5 = d$md5, cols = length(cn), shape = shape)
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
