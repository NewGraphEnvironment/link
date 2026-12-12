# Plan review for #600 (backlog move 36), 2026-12-11

Blockers raised: 0
Owner forks: 0

A read-only Plan agent reviewed `task_plan.md` against #600, #591, #596 and the code. Each finding below was probed or read before its verdict. The two code changes were judged correct as designed; every finding concerns the steps around them.

## Findings

1. **Ordering: `R_LIBS` is needed from Phase 1, not only Phase 3.** Confirmed: the default library's `fresh` is below `DESCRIPTION`'s floor. Folded into "Before running anything".
2. **Assumption: the local database may not answer, and nothing sets a connect timeout.** Confirmed by a probe that timed out. Folded: `PGCONNECT_TIMEOUT=10`, a probe first, and a no-database path for each live step.
3. **Acceptance: the refusal test can skip silently, and the neighbouring patterns run the script from the repo root or from `tests/testthat`.** Confirmed by reading `driver_path()` and `run_r_driver()`. Folded: the test's shape is written out in Phase 2.
4. **Acceptance: the refusal test would pass a script that always refuses.** Folded: the `--out=x` case.
5. **Gap: a naive walker crashes on the builder's empty arguments.** Confirmed: it stops with `argument "a" is missing, with no default`; the guarded walker finds one call, with no `port`. Folded into Phase 1's test.
6. **Acceptance: "the old code fails" is satisfied by any failure.** The reviewer ran both `makeCluster` calls against a loopback listener: the old one failed with `workers failed to connect`, the new one started two workers. Folded: the old run must give that error; the listener, the old definition's source and a no-database path are named.
7. **Gap: the `members_check.sh` step does not say how to get `T`.** Folded: one command that sources and sets it.
8. **Ordering: Phase 3 never commits, and its diff check runs before the last edit.** Folded: NEWS, commit, then the check.
9. **Assumption: the test runs write scratch schemas, and a failed local connection falls back to `PG*`.** Confirmed, and worse than reported: the reviewer saw no `PG*` in its shell, but R reads them from the user `.Renviron`. `R_ENVIRON_USER=/dev/null` was checked to remove them. Folded.

Checked by the reviewer with no change needed: the parse test is red now and green after; moving `opt()` above `load_all()` is safe and nothing calls the script without `--out`; line 1110 is the only cluster start in a top-level `data-raw/*.R`; `DESCRIPTION` maps to `none` in `data-raw/pretest_inputs.csv`, so the release bump voids no gate record.

## Owner questions the reviewer named

Neither is a decision the build waits on, so neither is under an open-decisions heading.

- Restarting the shared database container. The plan does not do it; each live step has a no-database path.
- Filing the drafted follow-up issue. Already under "Owed at the end", on the owner's word.

## Files the plan names

tests/testthat/test-driver_config.R
tests/testthat/test-lnk_publish.R
tests/testthat/test-lnk_presence.R
tests/testthat/test-lnk_wsg_downstream_check.R
tests/testthat/setup.R
data-raw/habitat_variants_build.R
data-raw/query_width_mad_equivalent.R
data-raw/pretest.R
data-raw/logs/habitat_thresholds_307
R/lnk_publish.R
DESCRIPTION
NEWS.md
