# Task: Backlog move 46: Tests that need the source checkout run in CI (#645)

**If we do it:** a test that reads the source checkout fails in CI when it breaks, so `main` cannot be red without anyone seeing it. **If we never do:** those tests run only when someone runs the suite from a checkout, and a merge that breaks one reads green until then, as #622's did.

This is move 46 of `planning/backlog.md` (#640's pass), one batch, one PR.

## Batch 61: Tests that need the source checkout run in CI

**Why here:** #635 (a test that reads `R/`, `data-raw/` or the git history skips under `R CMD check`, which tests the built package, so #622's merge left `test-dictionaries.R` failing on `main` while CI read green). On `main`'s run of 2026-12-18, 380 of the 618 skips were for a source file or the git checkout, which the built package does not hold. The change adds a job that runs the suite from the checkout (`devtools::test()`), with the live database tests still skipping, beside the shared check job in link's own workflow. The checkout needs the whole git history, because the vocabulary's append-only test reads `origin/main`. The plan measures how long the job takes, and whether any of the 380 fails or still skips on the runner. A test that fails there is fixed or given a skip that says why, and its file is added to the Touches line. Done when: a wrong `R/` line number in `dictionary_presence_groups.csv`, put in and taken out again, fails CI on the pull request; the job's log shows no skip for a file this repository holds, and every other skip not for a database is listed with its reason; and the job's minutes are in the workflow's header comment.

**Touches:** `.github/workflows/R-CMD-check.yaml` (plus the test files Phase 2 finds failing on the runner, `CLAUDE.md`, `NEWS.md` and `tests/testthat/test-driver_config.R`'s header)

| issue | title |
|---|---|
| #635 | Tests that need the source checkout never run in CI, so main can fail them unseen |

## Decided at the gate

Nobody was at the pane (a parked plan, dispatched by a coordinator); each is a mechanism, decided here with its reason. The Plan review (`review-plan.md`) changed the ones marked *(review)*.

- **The job lives in link's own `R-CMD-check.yaml`, beside the shared call, not as an input of `NewGraphEnvironment/flows`' `r-cmd-check.yaml`.** The shared workflow's header says a package needing more than its inputs keeps its own workflow; an input would put a source-tree job in every package that calls it. A flows input stays a follow-up if the owner wants it. The shared `R-CMD-check` job is untouched.
- **The checkout is `fetch-depth: 0`,** which gives a remote-tracking `origin/main` on a pull request and a push alike *(review: the plan's earlier explicit fetch was redundant)*. A preflight step, `git rev-parse --verify origin/main:inst/extdata/vocabulary.csv`, fails the job when the ref is missing, because `test-lnk_vocabulary.R:263` skips quietly on a missing ref, which is the failure this move removes.
- **One test run fails the job and lists the skips** *(review, Blocker)*: `devtools::test()` does not stop on a failure, so the step runs `res <- devtools::test(stop_on_failure = FALSE)` once, converts it with `as.data.frame()`, prints every skip with its reason, and `stop()`s naming the files when any test failed or errored. It also stops on any skip whose reason says a source file, `data-raw/` script, git checkout or `origin/main` is absent (patterns from Phase 1), so a future shallow checkout fails the job instead of passing with a skip. The suite is never run twice.
- **The job copies the shared job's env** *(review, Blocker)*: `GITHUB_PAT: ${{ github.token }}` (the `Remotes:` are four GitHub packages) and `R_KEEP_PKG_SOURCE: yes`. Dependencies come from `setup-r-dependencies` (`dependencies: all` by default) with `extra-packages: any::devtools, any::pkgload`; `needs: check` adds nothing (no `Config/Needs/check`), and the plan says so rather than "the same set".
- **A child `Rscript` loads link by `R CMD INSTALL --no-docs .` before the tests** *(review)*: the `data-raw/` scripts run `library(link)` in production, so testing the installed code is the honest test and works for every script; `LNK_LOAD=loadall` is not set unless Phase 1 finds a test that needs it. Phase 1 records which scripts need which.
- **The job's `concurrency` group is spelled out and differs from the shared job's** *(review)*: `source-tests-${{ github.repository }}-${{ github.event_name != 'pull_request' || github.run_id }}`, with `cancel-in-progress: ${{ github.event_name == 'pull_request' }}`, so a push to `main` is never cancelled into a grey gap and the two jobs never cancel each other.
- **The job's env sets no `PG*` variable and no secret,** so `skip_if_no_db()` (which has no `skip_on_ci()`) and `local_fwapg()` both skip for want of a database.
- **The job is advisory, not a required status check, in this PR** (branch protection is a repository setting, and it is the owner's: see `## Open decisions`).
- **Failing tests on the runner:** fix in code, skip with a reason that names the missing tool, or install the tool in the job (`apt-get`), in that order of preference. If more than 5 test files fail for reasons other than a missing tool, this move fixes the 5 largest-risk and files each other as an issue naming move 46, placing it nowhere in `planning/backlog.md` (as #645 says).
- **The job's `timeout-minutes` is set from the first runner measurement** (twice the measured minutes, to the next 5), not from a local run; until then 45.
- **The proof commits follow a fixed order:** the PR is green on `source-tests` first, then the red commit is pushed (wrong number: `R/lnk_presence.R:163` for `group_code`, the closing `}` of a block, so no token can match), both runs are read and recorded, and only then the fix is pushed. Nothing watching the PR (`/steward`, `/ship`) is started before the proof is recorded.
- **NEWS:** a new `# link (development version)` heading with one bullet; no version change; the PR body states `Bump: patch` (`/gh-pr-merge` decides).

## Phase 1: Write the job and measure it on a runner

The real measure (failures, skips, minutes) needs a runner; a local run is a pre-screen only (the Mac has fresh, gq, wet, bash 5, psql and a live database that `CI=true` hides).

- [ ] Before building: bash "$T/skills/_shared/members_check.sh" origin 645 645-backlog-move-46-tests-that-need-the-sour --batch 61 (T from `soul_published_tree`); on any line but `FREE #635`, build nothing and write the line under `## Open decisions`
- [ ] Pre-screen locally: `CI=true Rscript -e 'devtools::test(stop_on_failure = FALSE)'` after `R CMD INSTALL --no-docs .` into a scratch library; list failures and skips by file in `findings.md`, with the skips split into source-file skips and `skip_on_cran()` skips (`devtools::test()` sets `NOT_CRAN`, so the delta against the shared job is not only source files)
- [ ] Add job `source-tests` to `.github/workflows/R-CMD-check.yaml` with the steps above (checkout `fetch-depth: 0`; `setup-pandoc`; `setup-r` with `use-public-rspm: true`; `setup-r-dependencies`; `R CMD INSTALL --no-docs .`; the `origin/main` preflight; the single test-and-report step), `timeout-minutes: 45`
- [ ] Push; read the first runner run: every failure, every skip with its reason, the minutes, the bash version and which tools are absent; record them in `findings.md` and the skip reasons (patterns for the closing step's source-absent test) in the plan
- [ ] Of the Rscript-launching tests (47 call sites in 17 files), record which need the installed link and whether any needs `LNK_LOAD=loadall`

## Phase 2: Make the job green

- [ ] Fix, skip with a reason, or install a tool for each test Phase 1 found failing on the runner; add each file to the PR body's Touches line; the limit above applies
- [ ] Set `timeout-minutes` from the measure
- [ ] The job is green on the PR, and its log shows the vocabulary append-only test (`the vocabulary only grows against the default branch`) as run, not skipped
- [ ] Fix the sentences the job makes stale: `CLAUDE.md` ("CI's shallow clone and `R CMD check` skip it", "`data-raw/` skips in CI") and the header of `tests/testthat/test-driver_config.R` (lines 3 to 5)

## Phase 3: Prove it fails when it should

- [ ] Push a commit that changes `R/lnk_presence.R:164` to `:163` in `inst/extdata/configs/dictionary_presence_groups.csv` (the `group_code` row): `source-tests` goes red naming `test-dictionaries.R` ("species_pooling / species_groups consumed_by refs land on their column"), and the shared `R-CMD-check` job stays green; record both run ids in `progress.md`
- [ ] Push the revert: `source-tests` goes green; record the run id
- [ ] Both commits stay in the branch history (merge commit, no squash), so the proof is readable

## Phase 4: Header comment, docs, bookkeeping

- [ ] The workflow's header comment says why the job is its own and carries its minutes, from the final green run (a comment-only commit, which re-triggers the workflow)
- [ ] `CLAUDE.md` working conventions gain two lines: tests that read the source tree run in the `source-tests` job, and a new one needs no workflow change; `NEWS.md` bullet under a new development heading; `RUNBOOK.md` untouched (editing it is a release)
- [ ] The PR body lists the job's non-database skips with their reasons, the proof run ids, and `CLAUDE.md` and the test files among what changed

## Owed at the end (reported, done after merge)

- [ ] Mark #635 done by hand once the PR has merged, if `/gh-pr-merge` has not closed it
- [ ] Tick move 46 in `planning/backlog.md` (`/gh-pr-merge` does this)

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
- [ ] Done when (the issue's): a wrong `R/` line number in `dictionary_presence_groups.csv` fails CI on the pull request and passes when taken out; the `source-tests` log shows no skip for a file this repository holds (the vocabulary append-only test among them, run) and lists every other non-database skip with its reason; the job's minutes are in the workflow's header comment

## Open decisions

1. **Make `source-tests` a required status check on `main`, or leave it advisory?** The "Protect main" ruleset requires no check today, so a red `source-tests` would show on the pull request and not block the merge.
   - (a) Recommended: leave it advisory in this PR. Nothing changes in the repository's settings; a red job is visible on the PR and on `main`, as the shared check is today.
   - (b) add it to the ruleset's required checks once it has run green on a few pull requests. A merge that breaks a source-tree test is then blocked; a pull request opened before the job existed needs a rebase to get the check, and a flaky runner failure blocks a merge until re-run. The ruleset change is a setting on the repository and can be undone by editing the ruleset.
   If not answered: it stays advisory, as (a).
