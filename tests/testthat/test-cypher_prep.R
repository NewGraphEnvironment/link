# data-raw/cypher_prep.sh: what it makes of the loader's exit status. The script
# installs packages and resets a checkout, so only the block that runs the loader
# is run, cut from the script by its own first and last lines, beside a stub
# loader. data-raw/ is .Rbuildignore'd: absent under R CMD check, these skip.

test_that("the prep goes on past an unwritten ledger row, and stops on any other failure", {
  p <- file.path(Sys.getenv("LNK_TEST_SNAPSHOT_DIR", testthat::test_path("..", "..", "data-raw")),
                 "cypher_prep.sh")
  skip_if_not(file.exists(p), "data-raw/cypher_prep.sh absent")
  sh <- readLines(p)
  from <- grep("^TMP_SNAP_LOG=\\$\\(mktemp\\)$", sh)
  to <- grep('^rm -f "\\$TMP_SNAP_LOG"$', sh)
  expect_length(from, 1L)
  expect_length(to, 1L)
  run <- function(rc) {
    d <- withr::local_tempdir()
    writeLines(c("echo the loader ran", sprintf("exit %d", rc)), file.path(d, "snapshot_bcfp.sh"))
    writeLines(c("set -euo pipefail", sprintf("cd %s", shQuote(d)), sh[from:to], "echo went on"),
               file.path(d, "block.sh"))
    out <- suppressWarnings(system2("bash", shQuote(file.path(d, "block.sh")),
                                    stdout = TRUE, stderr = TRUE))
    list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
  }
  r <- run(0L)
  expect_identical(r, list(out = "the loader ran\nwent on", status = 0L))
  r <- run(110L)
  expect_identical(r$status, 0L)
  expect_match(r$out, "WARN: .*ledger row could not be written")
  expect_match(r$out, "went on$")
  # 111: nothing loaded, which a host that needs the tables cannot go on from
  for (rc in c(1L, 3L, 111L)) {
    r <- run(rc)
    expect_identical(r$status, 1L)
    expect_match(r$out, sprintf("FATAL: snapshot_bcfp.sh failed \\(exit %d\\)", rc))
    expect_no_match(r$out, "went on")
  }
})
