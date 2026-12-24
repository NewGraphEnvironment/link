## Checklist read

- code-check-python.md: in full.
- code-check-r.md: read "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `function(...)` mock hides arguments the real callee no longer accepts", "`load_all()` refuses an installed dependency below the `Imports:` floor...", "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames...", "`deparse(body(f))` excludes formal defaults...", "Two repos pinning the same remote at different tags is an unsolvable install". The other headings in the file were not read.
- code-check-shell.md: no section read (the diff changes no shell script).
- code-check-spatial.md: no section read (the diff changes no spatial code).
- code-check.md: the prose of every H3 under `## Mechanisms`, table rows skipped. The other headings were not read.

index, diff and changed files read from file

## Clean

No issues found.

What was checked:

- **fresh v0.61.3 to v0.62.0:** under `R/`, three new exports and one roxygen comment. Each export passes its arguments unchanged to the internal link took before. The added input checks (a model other than `cw` or `mad`; a value that is not one non-missing number, or a 64-bit integer) refuse nothing link's callers pass. The remote tag exists at the commit the plan names.
- **Pin conflicts:** wet at its pinned tag, and crate and gq as checked out locally, declare no `fresh` entry in `Remotes:`.
- **Preflight with an empty internals list:** `lnk_preflight_fresh()` passes against fresh 0.62.0. The argument checks and the fresh-absent branch accept the empty list.
- **Widened walker:** every symbol it finds in link's namespace is in the required set. The pre-run gate's reader (`pretest_ns_calls()`) already reads a `fresh::` value passed as an argument.
- **`consumed_by` references:** `.lnk_wsg_model()` keeps its line count, and no file-and-line reference points into the other edited files.
- **Tests run:** `test-lnk_preflight_fresh.R` against fresh 0.62.0, 0 failed, 0 errors, 0 skipped. No database test was run.
- **Written claims:** the RUNBOOK, research file, roxygen and comment changes agree with the code and with fresh's diff.
- **Private text** (home paths, host names, private repository names): the private-reference gate reports no added reference, and no home path or host name was found in the added lines.
