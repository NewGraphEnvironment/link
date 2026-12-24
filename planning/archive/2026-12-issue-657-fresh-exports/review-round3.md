## Checklist read

- code-check-python.md: in full.
- code-check.md: prose of every H3 under `## Mechanisms` (table rows skipped); "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it". The other headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" not read (39 `###` headings in the file).
- code-check-r.md: "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `skip_if_not()` skips only its own `test_that()` block", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A `function(...)` mock hides arguments the real callee no longer accepts", "`load_all()` refuses an installed dependency below the `Imports:` floor", "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames", "`deparse(body(f))` excludes formal defaults", "A `data-raw/` script must load the source tree", "A `pkg::` call in a test", "Two repos pinning the same remote at different tags", "Inserting a helper between a roxygen block and its function", "`paste()` with a zero-length argument". 13 of 137 read, 124 not.
- code-check-shell.md: none of 77 headings (the diff touches no shell).
- code-check-spatial.md: none of 103 headings (the diff touches no spatial code).

index, diff and changed files read from file.

## Clean

No issues found.

What was checked:

- fresh v0.61.3 to v0.62.0: `R/` adds the three exports and changes one roxygen comment; `DESCRIPTION` changes version and date; `inst/` is unchanged. The RUNBOOK sentences on the pin agree with that. Each export returns the internal's value; the extra refusals do not reach any input link passes.
- With `load_all()` and fresh 0.62.0 (no database): `lnk_preflight_fresh()` passes, the set of `fresh::` references equals `.lnk_fresh_required()`, no `getFromNamespace()` call on fresh is found, and the near-river pairs and persist SQL for `default` are built.
- Changed and new prose in RUNBOOK.md, roxygen, `man/`, code comments and test comments against link's and fresh's code.
- Added lines searched for private text by kind (home paths, addresses, host names, private repository names, local env files): nothing found.

Not run: the test suite (database tests were out of bounds), and the measurements reported in `planning/` were not repeated.
