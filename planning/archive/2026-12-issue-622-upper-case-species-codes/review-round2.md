## Checklist read

- code-check-python.md: in full.
- code-check-r.md: 15 headings read: "Moving prose into a code chunk hides it from tools that scan the document", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "`expect_gt()` and friends take no `info` argument", "Cross-function consistency for label/string normalization", "Inserting a helper between a roxygen block and its function rebinds `@export`", "`nzchar(NA)` is TRUE", "`paste()` with a zero-length argument returns length ONE, not zero", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`sort()` and `order()` collate by `LC_COLLATE`", "`match()` treats NA as a matchable VALUE", "`expect_false(identical(x, y))` cannot fail when the two are different types", "Rscript reads a script as it runs", "A `pkg::` call in a test passes `devtools::test()`", "`load_all()` refuses an installed dependency below the `Imports:` floor". The other headings not read.
- code-check-shell.md: none read (the diff changes no script).
- code-check-spatial.md: none read (the diff touches no spatial code).
- code-check.md: the prose of the 14 H3s under "## Mechanisms"; the other headings not read.
- index, diff and changed files read from file.

## Findings

- **[severity: fragile]** planning/active/findings.md:28 (last sentence of "Measured at Phase 1") — "`lnk_pipeline_access()` has no analogue: its output columns take the caller's names and its observation match upper-cases, so upper-case names behave as with `presence = NULL`." The code does not bear out the last clause. With a presence object, the fold makes upper-case names behave as lower-case names do **with the object**, which differs from `presence = NULL`. Probed with mocked `dbGetQuery` / `frs_network_features` (no database), object `bt = "t", st = ""`, `barriers_per_sp` named `BT`, `ST`, walks returning no rows:

  | call | `has_barriers_BT_dnstr` | `access_BT` | `access_ST` |
  |---|---|---|---|
  | upper names, presence object | `FALSE` | 1 | **-9** |
  | upper names, `presence = NULL` | `NA` | 1 | **1** |
  | lower names, presence object | `FALSE` (`_bt_`) | 1 | -9 |

  An absent species reads -9 (not walked) with the object and is walked and coded with `NULL`. A present species with no barrier in the group reads `FALSE` with the object and `NA` with `NULL` (`R/lnk_pipeline_access.R`, the `isTRUE(wsg_presence[[sp]])` branch). The sentence should say upper-case names behave as lower-case names do. The code itself is right; only the recorded claim is wrong.
  - **Rule:** none

## What was checked and holds

- With the old line `sp %in% present` restored in a detached worktree (since removed): 4 failures in `test-lnk_presence.R` and 2 in `test-lnk_pipeline_mapping_code.R`, 6 in all as `progress.md` records, in the new upper-case and mixed assertions only. On the branch: 157 and 21 pass, 0 failures, errors or skips.
- Lint of the five changed R files, `lintr::lint()` per file, is the same set on the branch and on `origin/main` (31 each by this method; `progress.md` records 38 by its own, not reproduced; the equality holds).
- link#626 exists, is open, and describes the `groups` gap as `findings.md` says.
- The `is_present` roxygen and the `.lnk_presence_fn()` comment match the code; the package's own callers pass lower-case codes; bundled presence tables have lower-case species columns.
