# wsg_run_try.R: how one try at a watershed group ends (link#745).
#
# A run builds a group once more, in a new R process and session, when its
# first try ended on a statement the bound cancelled, and only then. The loop
# that decides (data-raw/wsg_run_bucket.sh) reads the exit status, never the
# log's text:
#
#   0    the group is done, or was skipped (no modelled species)
#   75   the group failed on a statement the statement bound cancelled
#   1    any other error
#   2    refused before anything ran (a missing or malformed setting)
#
# A cancelled statement the script catches for itself is no failure: the drop
# of the working schema after the group is done, and the run-log writes that
# only warn (R/lnk_log.R). The group is done and the status is 0.
#
# 75 and not 124: the pre-run gate reads 124 as its own kill at the wall-clock
# bound (pretest_verdict()).
#
# Sourced by wsg_run_one.R; needs no database.

WSG_EXIT_TIMEOUT <- 75L # nolint: object_name_linter. A constant.

# Was this error the statement bound's cancel? The same text
# .lnk_timeout_statement() (R/utils.R) names the statement by; a lock timeout
# and a cancel on request say something else.
wsg_timed_out <- function(e) {
  grepl("statement timeout", conditionMessage(e), fixed = TRUE)
}

# Evaluate `expr`, and end the process with the status above when it fails.
# `name` is called with the error first, while the stack still holds the
# cancelled statement. The jump out runs every on.exit between (the log row's
# among them), which quit() from the handler would not. Any error but a
# timeout is left to R, which prints it with its call and exits 1;
# `message_only` prints the message alone instead, and whole, where stop()
# would cut a long one.
wsg_try <- function(expr, name, message_only = FALSE) {
  out <- withRestarts(
    withCallingHandlers(expr, error = function(e) {
      try(name(e), silent = TRUE)
      if (wsg_timed_out(e)) {
        invokeRestart("wsg_try_end", e, WSG_EXIT_TIMEOUT)
      }
      if (message_only) invokeRestart("wsg_try_end", e, 1L)
    }),
    wsg_try_end = function(e, status) {
      structure(list(error = e, status = status), class = "wsg_try_failed")
    })
  if (inherits(out, "wsg_try_failed")) {
    message(if (!message_only) "Error: ", conditionMessage(out$error))
    quit(status = out$status)
  }
  out
}

# The third argument of wsg_run_one.R: which try this is, 1 when not given.
wsg_try_number <- function(args) {
  if (length(args) < 3L) return(1L)
  if (!args[3] %in% c("1", "2")) {
    stop("the try number (third argument) must be 1 or 2 (got '", args[3], "')", call. = FALSE)
  }
  as.integer(args[3])
}

# Does LNK_TEST_STALL_WSG stall this try at this group? `NBNK` stalls every
# try, `NBNK:1` the first alone. Anything else is an error, whichever group is
# being built: a typo must not read as "no hook".
wsg_stall_hook <- function(value, wsg, try_n) {
  if (!nzchar(value)) return(FALSE)
  # perl = FALSE: there `$` is the end of the text, not of its first line.
  if (!grepl("^[A-Z]{4}(:1)?$", value)) {
    stop("LNK_TEST_STALL_WSG must be one four-letter group code, with :1 after it to stall ",
         "the first try alone (got '", value, "')", call. = FALSE)
  }
  identical(substr(value, 1L, 4L), wsg) && (nchar(value) == 4L || try_n == 1L)
}
