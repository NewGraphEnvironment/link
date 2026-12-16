## Outcome

Move 41 of `planning/backlog.md` (batch 55, #615). `lnk_presence()`'s `is_present(sp)` compared the code as given with the presence table's lower-case columns, so `is_present("BT")` returned `FALSE` with no warning. It now folds the case of both sides (folding was chosen over refusing). The residence-set arguments of `lnk_pipeline_mapping_code()` and `lnk_mapping_code()` still take lower-case codes, and their `@param` text now says so. The owner gave the same gap in `lnk_presence(groups =)` its own issue at the plan gate (#626).

The fold has one consequence worth knowing. An upper-case species set passed to the mapping-code functions with an `lnk_presence` object used to read `""`; it now gives the same wrong codes, `ACCESS` on a blocked segment among them, that it already gave with `presence = NULL`.

Code-check ran four rounds. It found no bug in the diff; rounds 1 to 3 each corrected planning-record sentences that had been carried over instead of read off the code or the run. Round 4 also noted a gap already on `main`: `lnk_pipeline_mapping_code()` keeps the barrier token on the first segment only when `access` has no `has_barriers_<sp>_dnstr` column. It is drafted in `findings.md` and not filed.

## Measurement

- The new tests fail on the old line with 6 failures, in the upper-case and mixed-case assertions only, and pass with the fold.
- `devtools::test(filter = "lnk_presence|lnk_pipeline_mapping_code|lnk_pipeline_access|lnk_mapping_code")`: seven files, 496 pass, 0 fail, 0 skip, 5 tibble deprecation warnings from `test-lnk_pipeline_access.R`.
- Lint on the five changed R files: the same 37 on this branch and on `main`, by file, linter and line.

Closed by: the pull request for branch 622-backlog-move-41-upper-case-species-codes
