# Code-check round 1, #533 (fresh 0.57.0 pin, `.lnk_yaml_read()`), 2026-11-29

## Checklist read

- **code-check-r.md** (11 read, 123 not read): "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`expect_gt()` and friends take no `info` argument"; "A `skip_if_not()` skips only its own `test_that()` block"; "Tests that silently do not run"; "A library call that dispatches on a global option is not a pure function"; "`identical()` on two reader results tests the reader, not the file"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file"; "R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector"; "A `data-raw/` script must load the source tree, not the installed package".
- **code-check-shell.md** (4 read, 71 not read): "A failed `cd` lets every later command run in the directory you were already in"; "Quoting"; "Paths"; "`a && b || c` runs `c` when any step before the `||` fails".
- **code-check-spatial.md** (0 read, 99 not read): the diff uses no spatial tool; one read-only SQL probe was run against FWA tables to check a prose claim.
- **code-check.md** (14 read, 24 not read): the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped).

## Findings

- **[severity: fragile]** CLAUDE.md:13 (new status block, "Owed") and data-raw/logs/fresh_pin_511/README.md:3 ("Produced by") — both say `pretest_run.sh --pick-only` ran at this branch with its evidence in `data-raw/logs/fresh_pin_511/pick_*/`. No `pick_*` file or directory exists on the branch (`ls data-raw/logs/fresh_pin_511`), and `planning/active/task_plan.md` still has that Phase 2 box unticked. As committed, the status block and the evidence README cite a run and an evidence path that do not exist; if the PR merges before the pick-only run lands its files there, the record is false.
  - **Rule:** none

- **[severity: fragile]** NEWS.md:86 and CLAUDE.md:20 — "all 29 rules files in the repo load". The repo tracks 28 rules files: 4 `inst/extdata/configs/*/rules.yaml`, `inst/extdata/parameters_habitat_rules.yaml`, 4 `tests/testthat/fixtures/rules_build_0667/*.yaml`, 19 `data-raw/logs/**/rules.yaml` (`git ls-files | grep -iE 'rule.*\.ya?ml$'` = 28; every tracked YAML with `spawn:`/`rear:` keys = 28; no untracked or ignored rules YAML). `planning/active/findings.md` itself says "across 28 rules files" for the SK/KO floor check two lines below its "29". The published count is off by one.
  - **Rule:** none

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:1020-1051 — the source scan that "refuses a bare `read_yaml()`" (roxygen of `.lnk_yaml_read()`, NEWS.md:85, CLAUDE.md:11) only matches a call whose head is `read_yaml`/`yaml.load_file`. A function-value use escapes it: probed with the test's own `walk`, `lapply(ps, yaml::read_yaml)`, `do.call(yaml::read_yaml, list(p))` and a formal default `function(p = yaml::read_yaml("x"))` all return no hit (the `::` call's head is `::`, and the walk never visits a `function`'s formals pairlist). No current R/ code does this, but the guard and the prose claim cover only the call spelling, so a future `lapply(files, yaml::read_yaml)` would reintroduce the C-locale NULL read with the test green. Matching any `read_yaml`/`yaml.load_file` symbol in the parse tree (including as the third element of a `::`/`:::` call, and walking formals) would close it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** data-raw/logs/fresh_pin_511/compare.R:453-459 — when no `lake_rearing` row moves, `chg` is `data.frame()` and `moved <- unique(paste(chg$config, paste0("streams_habitat_", tolower(chg$species)), chg$wsg))` is `" streams_habitat_ "` (one phantom key; confirmed in R), so `setequal(moved, dig_moved)` is FALSE and the script stops with "lake_rearing digests and row compare disagree" even though both sides agree nothing moved. Does not affect the committed evidence (132 rows moved), but a re-run of the README's command on inputs where nothing moves fails with a misleading message instead of reporting zero changes. Guard the empty case (`moved <- if (nrow(chg)) ... else character(0)`).
  - **Rule:** code-check-r.md "`paste()` with a zero-length argument returns length ONE, not zero" ; code-check.md "Zero-length, empty, and unset are three different things"

## Checked and holding

- `.lnk_yaml_read()` is equivalent to `read_yaml()` apart from encoding: yaml 2.3.12's `yaml.load()` does `enc2utf8(paste(string, collapse = "\n"))`, so a multi-line `readLines()` vector parses as one document; `error.label = path` keeps the file in parse errors. All four former `read_yaml()` calls in `R/` are replaced; no other YAML parse exists in `R/`.
- `missing(a)` on the for-loop variable in the scan works on R 4.5.2 (probed with `x[, 1]`).
- The scan test skips under `R CMD check` (`../..` from the check's `tests/testthat` holds no `R/`), as its comment says.
- `withr` and `testthat` are in Suggests; no undeclared `pkg::` in the new test.
- Evidence CSVs support NEWS/README/CLAUDE numbers: 36 digests all `same`; tokens identical; gate n/km unchanged; 132 changed rows, all FALSE→TRUE, no duplicate (config, wsg, species, id_segment), 5 distinct reservoir `waterbody_key`s; per-species segments and km match the README table; lake-ha deltas (NARC BT/RB +235.65, CO +2.86; CHWK BT/RB +57.01, CO +62.01) match `lake_ha.csv`; build minutes 1.68–2.82; waits 17 and 11 min (`run_*.out`). `lake_ha` in compare.R mirrors `lnk_compare_rollup()`'s query and `.lnk_sql_lake_polys()`.
- A read-only query against the local FWA tables confirms the largest reservoir on a stream line is NARC's (235.6 ha), OKAN's next (231.0).
- Every SK and KO rear rule in all 28 rules files carries `lake_ha_min: 200`.
- `.lnk_discharge_join()` roxygen and RUNBOOK text match the code (ALTER ADD, per-`aoi` NULL reset, then UPDATE) and fresh v0.57.0's `frs_col_join()` (source types, UPDATE of matched rows only).
- No `R/`, `inst/` or test change between the measured commit (`4fd70c74`) and HEAD besides the DESCRIPTION version.

index, diff and changed files read from file
