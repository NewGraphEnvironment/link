# Code-check round 5 (commit 4a2e8d84, lint restructure of test-lnk_catalog.R)

## Checklist read

- code-check-r.md: read in full "testthat counts an uncaught error under `error`, not `failed`", "A fetcher's test helper must make the network fail, not just mock the reader", "A `function(...)` mock hides arguments the real callee no longer accepts", "Tests that silently do not run"; the remaining testthat/expect_* headings in the index were not read in full (they concern expect_message/expect_gt/tolerance/snapshots, not used by this change); other headings not read.
- code-check.md: no heading read in full (none names a tool or pattern this commit uses beyond the R file's testthat sections).
- index and diff read from file.

## Clean

- The fixture's href built by `paste0("https://fresh-bc.s3.amazonaws.com/habitat/fwa/v1/", key)` is `identical()` to the literal "https://fresh-bc.s3.amazonaws.com/habitat/fwa/v1/segment/config=cfgx/species=BT/part-100.parquet" (checked in R).
- `key`, `bytes`, `md5`, `version_id` and `stringsAsFactors` are unchanged; `src` is still written before `file.size()` / `md5sum()` read it; the returned list has the same names (`src`, `part`).
- `local_mocked_bindings(..., .package = "httr", .env = env)` binds the same three functions with the same `.env`; only the closing parenthesis moved.
- The `expect_error(..., "does not match")` assertion and every other expectation are unchanged.
- `testthat::test_file("tests/testthat/test-lnk_catalog.R")` under `load_all()`: 7 blocks, 23 expectations, 0 failed, 0 errors, 0 skipped; the two https blocks ran 4 and 3 expectations.
