# Findings — Backlog move 46: Tests that need the source checkout run in CI (#645)

## Issue context

#645 carries batch 61 (member #635): see `task_plan.md`.

#635: #622's merge (0.112.1) moved four lines in `R/lnk_presence.R`; `dictionary_presence_groups.csv` names two of them, so `test-dictionaries.R` failed twice on `main` while both workflows passed. `R CMD check` tests the installed package, which holds no `R/` source and no `data-raw/` (`.Rbuildignore`), so a test guarded by `skip_if_not(dir.exists(src))` skips. About 39 test files reach for the source tree (a grep). Not measured when the issue was filed: the job's duration without a database, and which of those tests skip today for another reason.

## Read at planning (2026-12-19)

- `.github/workflows/R-CMD-check.yaml` is one `uses:` of the shared `r-cmd-check.yaml@v1`; the shared workflow's header allows a package to keep its own workflow for more than its inputs.
- The shared workflow already prints every skip block (`Report skipped tests`), reading `check/*/tests/*.Rout`; a `devtools::test()` job has no such file, so it prints skips itself.
- `helper-fwapg.R` `local_fwapg()` calls `skip_on_ci()` first, so live database tests skip on any runner with `CI` set; two other tests call `skip_on_ci()` (`test-lnk_presence_measures.R:102`, `test-lnk_preflight_vintage.R:322`).
- `test-lnk_vocabulary.R:161` reads `origin/main:inst/extdata/vocabulary.csv` and returns NULL (the test skips) when git cannot show it: a shallow or ref-less checkout silently skips it.
- `data-raw/` scripts load `library(link)` unless `LNK_LOAD=loadall`; the tests that start `Rscript` on one (e.g. `test-driver_config.R`) therefore need either the installed link or that variable.
- Plan not yet run against the runner: every claim about what fails or skips there is Phase 1's to measure.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Plan review (2026-12-19)

See `review-plan.md`. Probed and confirmed: `R/lnk_presence.R:164` and `:165` are the `group_code` / `species_code` reads the dictionary names, `:163` is a closing brace; `NEWS.md` has no development heading (top entry `# link 0.112.3`, equal to `DESCRIPTION`); `test-lnk_vocabulary.R:263` skips quietly when `origin/main` cannot be read. Taken from the reviewer, not probed here: `devtools::test()` defaults to `stop_on_failure = FALSE`; `skip_if_no_db()` in `setup.R` has no `skip_on_ci()`; the "Protect main" ruleset requires no status check.

## First runner run (2026-12-20, run 50583773810, head d57b81bb)

Job `source-tests`: 13.0 min in all (setup-r-dependencies 1.0 min, install 7 s, tests 11.1 min). 1784 tests, 0 failed, 0 errors, 278 skipped, 6 warnings, 6849 passes. Bash on the runner is 5.2; no test failed for it.

The shared `R-CMD-check` job passed in the same run.

Skips, by reason (none is for a file this repository holds; the vocabulary append-only test ran):
- `No database connection available`: 258 tests in 47 files (`skip_if_no_db()`; the job sets no `PG*`).
- `On CI` (`skip_on_ci()`): 7 tests, in `test-lnk_fwapg_gate.R` (2), `test-lnk_observation_records.R`, `test-lnk_preflight_vintage.R`, `test-lnk_presence_measures.R`, `test-lnk_segment_lines.R`, `test-lnk_tiles_build.R` (one each besides the first); each reads a live database.
- `tippecanoe not installed`: 7 tests (`test-lnk_tiles_build.R` 5, `test-lnk_tiles_diff.R` 2). Not installed here: the tool is not a file this repository holds, and the tiles builder is exercised against a database anyway.
- `no local fwapg on localhost:5432`: 3 (`test-snapshot_bcfp_lib.R`).
- `LNK_FWAPG_CURRENT is not set`: 1 (`test-lnk_fwapg_gate.R`).
- `no fresh checkout beside link`: 1 (`test-pretest.R`); it reads the sibling fresh repository.
- `cs_CZ.UTF-8 collation not installed`: 1 (`test-lnk_vocabulary.R`).

Rscript tests: 22 test files start `Rscript`; `test-driver_config.R` and `test-lnk_fanout_judge.R` set `LNK_LOAD=loadall` themselves; none failed with `link` installed by `R CMD INSTALL --no-docs .` and `LNK_LOAD` unset elsewhere, so the install step stays (7 s). Whether each would fail without it was not probed.

The delta against the shared job (618 skips on `main`'s 2026-12-18 run, 380 for a source file or the checkout) is 278 skips, all above; the `skip_on_cran()` tests also run here, since `devtools::test()` sets `NOT_CRAN`.
