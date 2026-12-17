## Checklist read

- code-check-python.md: in full.
- code-check-r.md: 16 of 136 headings read: "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "`expect_gt()` and friends take no `info` argument", "Base name shadowing in formal args", "Cross-function consistency for label/string normalization", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "Inserting a helper between a roxygen block and its function rebinds `@export`", "`nzchar(NA)` is TRUE", "`paste()` with a zero-length argument returns length ONE, not zero", "`identical()` on two reader results tests the reader, not the file", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`sort()` and `order()` collate by `LC_COLLATE`", "`match()` treats NA as a matchable VALUE", "`expect_false(identical(x, y))` cannot fail when the two are different types", "`[[` on a named ATOMIC vector with an absent key is an error", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check`". 120 not read.
- code-check-shell.md: none of 77 read (the diff changes no script).
- code-check-spatial.md: none of 101 read (the diff touches no spatial code).
- code-check.md: the prose of the 14 H3s under "## Mechanisms"; the other 25 not read.
- index, diff and changed files read from file.

## Findings

- **[severity: fragile]** planning/active/task_plan.md (Phase 2, first ticked box) and planning/active/progress.md ("Phase 1", the "four test files 338 pass" bullet): the ticked box says `devtools::test(filter = "lnk_presence|lnk_pipeline_mapping_code|lnk_pipeline_access|lnk_mapping_code")` passes, but that filter selects seven test files, not four. `testthat::find_test_scripts()` returns `test-lnk_mapping_code_rules.R`, `test-lnk_mapping_code.R`, `test-lnk_pipeline_access.R`, `test-lnk_pipeline_mapping_code.R`, `test-lnk_presence_check.R`, `test-lnk_presence_measures.R` and `test-lnk_presence.R`. The recorded result covers four files, so the box does not match the run recorded for it, and three files the command names (including `lnk_presence_check`, which calls `lnk_presence()`) have no recorded result. Either run the command as written and record its counts, or reword the box to the files that were run. I did not run the three (outside this review's allowed set).
  - **Rule:** none

## What was checked and holds

- `test-lnk_presence.R` (157 expectations) and `test-lnk_pipeline_mapping_code.R` (21) pass with 0 failures, errors or skips on the branch.
- `is_present()` keeps its earlier answers for `NULL`, `character(0)`, `NA`, factor and numeric input (by reading the code; the first three are also pinned by tests).
- The package's own callers reach `is_present()` with lower-case codes (`lnk_pipeline_run()` and `lnk_access()` both `tolower()` the species set).
- The measured claim in `findings.md` for an upper-case `species_resident` reproduces: `ACCESS;...` on a blocked segment, both with `presence = NULL` and with an `lnk_presence` object.
- The three `.Rd` files carry the roxygen text of the diff.
