## Checklist read
code-check.md, code-check-r.md, code-check-shell.md, code-check-python.md, code-check-spatial.md: the index (headings and first sentences).

Range: `f32bb910..HEAD` (`002d5806`), review files excluded: one line in the workflow, one in `progress.md`.

What was run:
- The workflow parses as YAML and the step's R parses (10 expressions).
- The failing run's skip table (306 skips) replayed through the step's own code: passes with the new list. A control skip with another reason ("data-raw/x absent") still stops it. The run itself had 1,874 tests, 0 failed, 0 errors, and its only unlisted skip was this one.
- All 755 skip calls in `tests/testthat` walked from the parse (174 distinct): only `test-lnk_review_build.R:134` matches the new pattern.
- In that test the six expectations on the `geo` metadata (version, encoding, type, CRS, covering, box) come before the skip and run on CI. Only the read back through sf comes after it.
- The progress line agrees with the CI log. On the host this review ran on, sf's GDAL has no Parquet driver and the command-line GDAL that `proof.R` calls has one. That this host is the build machine was not checked.

## Findings

## Clean
No issues found.
