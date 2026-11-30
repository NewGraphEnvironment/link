#' List the working and scratch schemas link leaves in a database
#'
#' A model run builds each group in a working schema (`working_<wsg>`), and
#' proofs and tests build scratch schemas beside the persist schemas.
#' `data-raw/wsg_run_one.R` drops its working schema once the group's log row
#' is closed, but a kept, failed or killed run, a scoring build or a proof
#' leaves them, and they can fill a disk (link#525). This lists them,
#' largest first, with what is known of who made each, so an operator can
#' decide what to drop; it drops nothing.
#'
#' A schema [lnk_pipeline_run()] built carries a comment naming the link
#' version, the UTC time and the run (`run_uid`, else the run label). A
#' scratch persist schema carries its own `log` table, whose newest row gives
#' the run and its start. A schema with neither reads `NA`.
#'
#' Never listed: a persist schema any shipped config names, whatever
#' `pattern` says.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param pattern A POSIX regular expression for the schema names to list.
#'   The default matches `working` and `working_*` (model runs and the
#'   threshold variants' `--working-prefix`), `zz*`, `lnk_test*` and
#'   `test<n>*` (proofs and tests), `score<n>_*` (threshold scoring) and
#'   `fresh_<n>_*` (scratch persist schemas named for an issue).
#' @return A data frame, one row per schema, largest first: `schema`,
#'   `size_bytes`, `size` (formatted), `link_version`, `created` (POSIXct,
#'   UTC), `run`, and `source` (`"comment"`, `"log"` or `NA`).
#' @family pipeline
#' @examples
#' \dontrun{
#' conn <- lnk_db_conn()
#' ws <- lnk_working_schemas(conn)
#' head(ws[, c("schema", "size", "created", "run")])
#' DBI::dbDisconnect(conn)
#' }
#' @export
lnk_working_schemas <- function(
    conn,
    pattern = "^(working(_.*)?|zz.*|lnk_test.*|test[0-9].*|score[0-9]+_.*|fresh_[0-9]+_.*)$") {
  stopifnot(inherits(conn, "DBIConnection"),
            is.character(pattern), length(pattern) == 1L, nzchar(pattern))
  s <- DBI::dbGetQuery(conn, sprintf(
    "SELECT n.nspname AS schema,
            COALESCE((SELECT sum(pg_total_relation_size(c.oid))
                        FROM pg_class c
                       WHERE c.relnamespace = n.oid
                         AND c.relkind IN ('r', 'm', 'p')), 0)::float8 AS size_bytes,
            obj_description(n.oid, 'pg_namespace') AS comment,
            to_regclass(quote_ident(n.nspname) || '.log') IS NOT NULL AS has_log
       FROM pg_namespace n
      WHERE n.nspname ~ %s
      ORDER BY 2 DESC, 1", DBI::dbQuoteString(conn, pattern)))
  s <- s[!s$schema %in% .lnk_config_schemas(), , drop = FALSE]
  stamp <- .lnk_working_stamp_parse(s$comment)
  out <- data.frame(schema = s$schema, size_bytes = s$size_bytes,
                    size = .lnk_bytes_format(s$size_bytes),
                    link_version = stamp$link_version, created = stamp$created,
                    run = stamp$run,
                    source = ifelse(is.na(stamp$created), NA_character_, "comment"),
                    stringsAsFactors = FALSE)
  for (i in which(is.na(out$source) & s$has_log)) {
    lg <- tryCatch(.lnk_working_log_newest(conn, out$schema[i]),
                   error = function(e) NULL)
    if (!is.null(lg) && nrow(lg) == 1L) {
      out$created[i] <- lg$date_start
      out$run[i] <- lg$run
      out$source[i] <- "log"
    }
  }
  rownames(out) <- NULL
  out
}


#' The comment `lnk_pipeline_run()` writes on its working schema
#' @noRd
.lnk_working_stamp <- function(run_uid, run_label, time = Sys.time()) {
  run <- if (!is.na(run_uid) && nzchar(run_uid)) run_uid else
    if (!is.na(run_label) && nzchar(run_label)) run_label else NA_character_
  sprintf("link %s; created %s; run %s",
          as.character(utils::packageVersion("link")),
          format(time, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
          if (is.na(run)) "none" else gsub(";", ",", run, fixed = TRUE))
}


#' Read stamps back; anything else reads NA in every field
#' @noRd
.lnk_working_stamp_parse <- function(comment) {
  re <- "^link ([0-9.]+); created ([0-9TZ:-]+); run (.*)$"
  ok <- !is.na(comment) & grepl(re, comment)
  pick <- function(i) ifelse(ok, sub(re, i, comment), NA_character_)
  created <- as.POSIXct(pick("\\2"), format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  run <- pick("\\3")
  run[!is.na(run) & run == "none"] <- NA_character_
  data.frame(link_version = pick("\\1"), created = created, run = run,
             stringsAsFactors = FALSE)
}


#' The newest row of a scratch persist schema's own log
#' @noRd
.lnk_working_log_newest <- function(conn, schema) {
  r <- DBI::dbGetQuery(conn, sprintf(
    "SELECT COALESCE(run_uid, run_label) AS run, date_start
       FROM %s.log ORDER BY date_start DESC NULLS LAST LIMIT 1",
    DBI::dbQuoteIdentifier(conn, schema)))
  r$date_start <- as.POSIXct(r$date_start, tz = "UTC")
  attr(r$date_start, "tzone") <- "UTC"
  r
}


#' Every persist schema a shipped config names
#' @noRd
.lnk_config_schemas <- function() {
  root <- system.file("extdata", "configs", package = "link")
  names <- basename(list.dirs(root, recursive = FALSE))
  names <- names[file.exists(file.path(root, names, "config.yaml"))]
  unique(vapply(names, function(n) {
    s <- tryCatch(lnk_config(n)$pipeline$schema, error = function(e) NA_character_)
    if (is.character(s) && length(s) == 1L) s else NA_character_
  }, character(1)))
}


#' Bytes as a short human size
#' @noRd
.lnk_bytes_format <- function(x) {
  u <- c("B", "kB", "MB", "GB", "TB")
  vapply(x, function(b) {
    if (is.na(b)) return(NA_character_)
    k <- if (b < 1) 1L else min(length(u), floor(log(b, 1024)) + 1L)
    sprintf(if (k == 1L) "%.0f %s" else "%.1f %s", b / 1024^(k - 1L), u[k])
  }, character(1), USE.NAMES = FALSE)
}
