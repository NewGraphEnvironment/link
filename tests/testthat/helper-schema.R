# Schemas for live tests, named for the run that makes them (link#676).
#
# Two runs of the suite can share a database. A schema under a fixed name is
# then dropped by one run while the other reads it, so a new live test takes its
# name from here; test-schema_names.R refuses a fixed one. Older tests build
# theirs from the process id, which keeps two runs on one machine apart.

# `zz_lnk_t_<tag>_<pid>_<random>`. The process id alone is not enough: two hosts
# or containers on one database can share it. The random part comes from
# tempfile(), so a test that sets a seed does not fix it and R's own random
# stream does not move. `zz_` keeps it in lnk_working_schemas()'s pattern.
test_schema_name <- function(tag) {
  stopifnot(is.character(tag), length(tag) == 1L,
            grepl("^[a-z0-9_]{1,30}$", tag))
  r <- basename(tempfile(""))
  sprintf("zz_lnk_t_%s_%d_%s", tag, Sys.getpid(),
          substr(r, nchar(r) - 7L, nchar(r)))
}

# Make the schema, and drop it when `env` (the test) ends. Call it after the
# connection's own disconnect is deferred, so the drop runs first.
# An on.exit() later in the same test needs `add = TRUE`: without it, it
# replaces the drop and the schema stays. test-schema_names.R refuses that.
local_test_schema <- function(conn, tag, env = parent.frame()) {
  s <- test_schema_name(tag)
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", s))
  withr::defer(
    try(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s)),
        silent = TRUE),
    envir = env)
  s
}
