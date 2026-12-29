# data-raw/fwapg_load_capture.sh: the trace it keeps names every object load.sh
# fetched and never the password. The script runs from a copy in a temporary
# tree, over a made-up checkout whose load.sh is traced as fwapg's is, with every
# tool a stub on PATH. data-raw/ is .Rbuildignore'd: absent under R CMD check,
# these skip.
#
# LNK_TEST_SNAPSHOT_DIR points the tests at an altered copy of data-raw/
# (proving they fail).

fc_run <- function(load, env = character(), args = character()) {
  src <- Sys.getenv("LNK_TEST_SNAPSHOT_DIR", testthat::test_path("..", "..", "data-raw"))
  testthat::skip_if_not(file.exists(file.path(src, "fwapg_load_capture.sh")),
                        "data-raw/fwapg_load_capture.sh absent")
  d <- normalizePath(withr::local_tempdir())
  for (x in c("bin", "fwapg", "repo/data-raw")) dir.create(file.path(d, x), recursive = TRUE)
  file.copy(file.path(src, c("fwapg_load_capture.sh", "snapshot_bcfp_lib.sh")),
            file.path(d, "repo", "data-raw"))
  exe <- function(path, ...) {
    writeLines(c("#!/bin/bash", ...), path)
    Sys.chmod(path, "755")
  }
  exe(file.path(d, "fwapg", "load.sh"), "set -euxo pipefail", load)
  for (n in c("psql", "ogr2ogr")) {
    exe(file.path(d, "bin", n), sprintf('echo "%s $* | $PGPASSWORD" >> %s', n, shQuote(file.path(d, "tools"))))
  }
  exe(file.path(d, "bin", "Rscript"),
      sprintf('echo "$2 | $DATABASE_URL | $ARTIFACT_PGPASSWORD" > %s', shQuote(file.path(d, "record"))),
      sprintf('cp "$3" %s', shQuote(file.path(d, "read"))))
  out <- withr::with_envvar(
    c(PATH = paste(file.path(d, "bin"), Sys.getenv("PATH"), sep = ":"), PGPASSWORD = NA, env),
    suppressWarnings(system2("/bin/bash", c(
      shQuote(file.path(d, "repo", "data-raw", "fwapg_load_capture.sh")), args,
      shQuote(file.path(d, "fwapg"))), stdout = TRUE, stderr = TRUE)))
  lines <- function(f) if (length(f) && file.exists(f)) readLines(f) else character()
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L,
       trace = lines(list.files(file.path(d, "repo", "data-raw", "logs", "fwapg_load"), full.names = TRUE)),
       read = lines(file.path(d, "read")), record = lines(file.path(d, "record")),
       tools = lines(file.path(d, "tools")))
}
fc_objects <- paste0("https://nrs.objectstore.gov.bc.ca/bchamp/fwapg/",
                     c("fwa_lakes_poly.parquet", "fwa_stream_networks_sp/ADMS.parquet",
                       "fwa_stream_networks_sp/BULK.parquet?versionId=a:b@c"))

test_that("the trace holds every object fetched and no password", {
  r <- fc_run(env = c(DATABASE_URL = "postgresql://u:hid%40den@127.0.0.1:1/d"), load = c(   # gitleaks:allow
    'PSQL="psql $DATABASE_URL -v ON_ERROR_STOP=1"',
    '$PSQL -c "select 1"',
    sprintf('for u in %s; do ogr2ogr -f PostgreSQL "PG:$DATABASE_URL" -append "/vsicurl/$u"; done',
            paste(shQuote(fc_objects), collapse = " ")),
    # whatever names one all the same
    "psql postgresql://u:hid/den@h/d -c x",   # gitleaks:allow
    "PGPASSWORD=hiddenenv psql -c x",
    "PGPASSWORD='hidden quoted' psql -c x",
    "ogr2ogr PG:'host=h password=hiddenkw dbname=d' y",
    "ogr2ogr \"PG:host=h password='hidden kw' dbname=d\" y"))
  expect_identical(r$status, 0L, info = r$out)
  expect_false(any(grepl("hid|den|quoted|kw", c(r$trace, r$out))))
  for (o in fc_objects) expect_true(any(grepl(o, r$trace, fixed = TRUE)), label = o)
  # what is recorded is read from that trace
  expect_identical(r$read, r$trace)
  # load.sh reached its database, and the record its own, with the password
  expect_match(r$tools[1], "^psql postgresql://u@127.0.0.1:1/d .*\\| hid@den$")
  expect_match(r$tools[2], "^ogr2ogr .*PG:postgresql://u@127.0.0.1:1/d .*\\| hid@den$")
  expect_identical(r$record, "--fwa-trace | postgresql://u@127.0.0.1:1/d | hid@den")
})

test_that("a load.sh that fails records nothing and keeps its trace", {
  r <- fc_run(env = c(DATABASE_URL = "postgresql://u:hidden@h/d"),
              load = c(paste("ogr2ogr", fc_objects[1]), "exit 7"))
  expect_identical(r$status, 7L)
  expect_match(r$out, "FATAL: load.sh exited 7; nothing recorded")
  expect_true(any(grepl(fc_objects[1], r$trace, fixed = TRUE)))
  expect_length(r$record, 0L)
  r <- fc_run(env = c(DATABASE_URL = "postgresql://u:hid/den@h/d"), load = "true")   # gitleaks:allow
  expect_identical(r$status, 2L)
  expect_no_match(r$out, "den")
})
