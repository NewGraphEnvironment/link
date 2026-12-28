# Code review, round 5: the CI fix and the archive README (#332)

## Checklist read

The index's headings. No checklist section was read in full: the diff is one line of test helper and planning text.

## Findings

- **[severity: fragile]** `tests/testthat/helper-review.R:165` and `progress.md:112` (this directory), and the message of commit `3c53e963` (not pushed when read) — all three say the CI failure comes from the devtools version ("a helper cannot see under devtools 2.5"; "devtools 2.5.2 does not show to helper files (2.4.6 did)"). It does not. The helper as it stood at `b9552847` fails the same way under both versions: `devtools::test()` gives 69 failures and 10 errors with 2.4.6 and with 2.5.2, the CI job's own counts. Under both, `load_all()` followed by `testthat::test_file()` passes all 219. What differs is the way the tests are started. `devtools::test()` calls testthat with `load_package = "source"`, and testthat 3.3.2 then does not source the helper files itself (`test_files_serial()` sets `load_helpers <- FALSE`). They come from `load_all()`, whose environment never holds `setup.R`'s functions. `test_file()` sources both into one environment. The fix is right. The stated cause would have the next reader trust an older devtools, or a local `test_file()` run, to show this, and neither does (2.4.6 shows it only through `devtools::test()`). Ran: the review-build tests from an export of `b9552847` under both library sets, each both ways, and a trace of the environments `devtools::test()` uses.
  - **Rule:** none

## Checked, nothing found

- **Other helpers.** Every call in all seven helper files was read from the parsed source and resolved against the helpers, the package's namespace, testthat and base R. None is defined only in `setup.R` or a test file, `helper-publish.R` and `helper-export.R` included. The three that do not resolve (`f`, `entry`, `stub`) are arguments or locals.
- **The fix, under both devtools versions** (2.5.2 with duckdb 2.0.1; 2.4.6 with duckdb 1.5.6), by `devtools::test()`, with no failure or error in either: review build 219 passed and 1 skipped, publish 189, segment lines 24, scenario rollup 121, scenario export 263. `progress.md`'s "all 219 expectations pass on both sets of versions" holds.
- **Files CI never reached.** It stopped at testthat's failure limit in the review-build file. The other `lnk_` files from `s` on, and the config, vocabulary, dictionary, pre-run gate and schema-name files, were run under the CI versions: no failure or error.
- **The CI record.** The job's log counts 69 failures and 10 errors, all in the review-build file, so "79 failures" is right, as is "then testthat quit" and the vocabulary check reading as not run.
- **The archive README.** Rows, segments, keys, 61 MB, 13 s (build log, first line to "built"), both line gaps, 1,107 of 65,617 km, 45 and 25 mutants, 13 of 267 claims, four rounds, no defect in the builder, and the two behind library versions each match the evidence directory, the round files or the machine. No log holds the 442 MB; the README says it came from a draft.
- Private text in the new lines: none found.
