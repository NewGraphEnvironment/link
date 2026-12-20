# Plan review for #645 (2026-12-19, Plan agent, read-only)

Blockers raised: 2
Owner forks: 1

Reviewed: the plan against #645 and #635, link's `R-CMD-check.yaml`, the shared `r-cmd-check.yaml@v1`, `helper-fwapg.R`, `setup.R`, `test-dictionaries.R`, `test-lnk_vocabulary.R`, `test-driver_config.R` and `dictionary_presence_groups.csv`. Verdicts are mine, after probing.

## Blockers

- **B1: nothing failed the job on a test failure.** `devtools::test()` returns results and does not stop. Verdict: accepted. Folded: one `devtools::test(stop_on_failure = FALSE)` run, `as.data.frame()`, print skips with reasons, `stop()` on any failure or error (Decided at the gate, "One test run").
- **B2: `GITHUB_PAT` and `R_KEEP_PKG_SOURCE` missing from the job.** `DESCRIPTION` has four GitHub `Remotes:`; the shared job sets both. Verdict: accepted (read both files). Folded.

## Gaps

- **G1 "same dependency set" overstated** (no `Config/Needs/check`, so `needs: check` adds nothing). Accepted; stated in the plan; `any::devtools, any::pkgload` added.
- **G2 the silent-skip class closes only by a human reading logs.** Accepted: a closing check fails on a skip whose reason says a source file, `data-raw/` script, git checkout or `origin/main` is absent; patterns taken from the first runner run.
- **G3 cost of the job on every PR.** `timeout-minutes` set from the runner's measure; trigger narrowing (`paths-ignore`) left out: a change under `inst/` needs the job, and docs-only runs are cheap to ignore. Declined for now, decided after the minutes are known.
- **G4 a local run cannot measure the runner.** Accepted: Phase 1 now writes the job first and measures on the runner; the local run is a pre-screen.
- **G5 stale text elsewhere** (`CLAUDE.md`'s "shallow clone ... skip it" and "`data-raw/` skips in CI"; the `test-driver_config.R` header). Accepted; Phase 2 fixes them, Touches widened.
- **G6 `NEWS.md` has no development heading** (probed: top entry is the released `# link 0.112.3`). Accepted: a new development heading.
- **G7 a watcher may "fix" the deliberately red proof commit.** Accepted: fixed order in the plan, nothing watches the PR before the proof is recorded.
- **Owner decisions the review raised:** (1) required check or advisory: the one owner fork, written under `## Open decisions`; (2) child `Rscript` loading: decided (`R CMD INSTALL`); (3) failing tests and the file limit: decided (5 files, then file the rest); (4) silent skips: decided (closing check plus `origin/main` preflight); (5) cancel on `main`: decided (`cancel-in-progress` only on a pull request); (6) job trigger: decided (today's triggers, revisited with the minutes); (7) flows input instead: kept as a follow-up the owner may ask for; (8) NEWS and version: decided.

## Ordering

- **O1 Phase 1 before the job.** Accepted: the job is written in Phase 1 and the measure is taken from its first run.
- **O2 fix tests before the proof commit.** Accepted: Phase 3 starts from a PR green on `source-tests`.
- **O3 the minutes in the header come from the final green run.** Accepted (Phase 4).

## Assumptions and scope

- **`origin/main` on a pull request:** `fetch-depth: 0` gives a remote-tracking `origin/main`; the plan's earlier explicit fetch was redundant and is removed. Accepted.
- **Child `Rscript`s run `library(link)`, and `setup-r-dependencies` does not install the package.** Accepted: `R CMD INSTALL --no-docs .` in the job.
- **`skip_if_no_db()` has no `skip_on_ci()`** (probed in `setup.R`): live database tests skip on the runner only for want of a database, so the job sets no `PG*` variable. Accepted.
- **`NOT_CRAN`:** `devtools::test()` sets it, so the skip delta against the shared job includes `skip_on_cran()` tests; Phase 1 splits them. Accepted.
- **Tests that skip on macOS for bash below 5.1 will run on the runner** (bash 5.2), so Phase 1 expects failures as well as skips. Accepted.
- **The proof:** `test-dictionaries.R` ("species_pooling / species_groups consumed_by refs land on their column") fails on a wrong `presence_groups` line; probed: `R/lnk_presence.R:164` is `grp <- ...group_code`, `:163` is a closing `}`, so `:163` is the unambiguous wrong number. Accepted and written into Phase 3. The shared job stays green because `test_path("..","..","R")` does not exist in `link.Rcheck`.
- **Scope:** naming dictionary lines by function stays out (the issue's own exclusion).

## Acceptance

- Added a fourth clause to "Done when": the vocabulary append-only test run, not skipped. Run ids for red and green recorded in `progress.md`; skip reasons copied into the PR body. Accepted.

## Files the plan names

.github/workflows/R-CMD-check.yaml
CLAUDE.md
NEWS.md
tests/testthat/test-driver_config.R
tests/testthat/test-lnk_vocabulary.R
tests/testthat/test-dictionaries.R
tests/testthat/helper-fwapg.R
tests/testthat/setup.R
inst/extdata/configs/dictionary_presence_groups.csv
R/lnk_presence.R
