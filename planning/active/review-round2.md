## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: by heading. Read "A `data-raw/` script must load the source tree", "`lintr` also resolves against the installed package", "testthat counts an uncaught error", "A `skip_if_not()` skips only its own block", "pak Behavior", "Reproducibility", "`paste()` with a zero-length argument", "Under `R CMD check`", "Two repos pinning the same remote" (to its pin-policy end), "`vapply(..., USE.NAMES = FALSE)`", "`deparse(body(f))` excludes formal defaults", "A `pkg::` call in a test", "A `function(...)` mock hides arguments", "`load_all()` refuses an installed dependency". The other 123 of 137 not read.
- `code-check-shell.md`: by heading. Read "`git diff a..b` compares TIPS" and "`gh api` prints an HTTP error's body". The other 75 of 77 not read.
- `code-check-spatial.md`: by heading. None read (the diff uses no spatial tool); 103 not read.
- `code-check.md`: by heading. Read all 14 H3s under `## Mechanisms` (prose), "Do not edit files a long test run is reading", "Documentation Staleness" and "An assertion that matches an interpolated value". The other 22 of 39 not read.

index, diff and changed files read from file (the changed files in parts, as needed).

## Clean

No issues found.

What was checked, none of it against a database:

- fresh `v0.61.3..v0.62.0` under `R/`: the three exports wrap the internals, plus one roxygen comment. The added input checks refuse nothing link passes (`.lnk_near_river_pairs()` callers pass `cw` / `mad`, possibly empty; `frs_sql_num()` gets one number per `vapply()` element).
- Outside `R/`: `data-raw/`, the workflows and the tests hold no use of the three internals that still runs. Host prep (`cypher_prep.sh`, `worker_prep.sh`) and `study_area_run.sh` call `lnk_preflight_fresh()`, which takes no list from them. The internals `tests/` still reads exist at `v0.62.0`.
- Pre-run gate: every changed file in link and in fresh has a row in `data-raw/pretest_inputs.csv`, and `pretest_ns_calls()` reads a `fresh::` function passed as a value, so `frs_sql_num` stays in the reach.
- Run against fresh 0.62.0 from a detached worktree (since removed): the preflight returns ok with no internals; the namespace walk finds no unlisted `fresh::` symbol and no `getFromNamespace()` call on fresh; the near-river pair helpers run for all ten bundles.
- Tests with database skips forced: `lnk_preflight_fresh` (65 passed, 0 skipped), `pretest` (184 passed, 3 skipped, no failures), `lnk_config`, `lnk_rules_build` and `lnk_discharge` (no failures).
- Private text in the added `planning/` files (home paths, host names, private repository names with links or issue numbers): none found.
