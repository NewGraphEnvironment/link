# Code-check round 10: the merge of origin/main into the #551 branch (d4fb144e)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (table rows skipped); the one bearing on a merge is "A fix lands in one of two callers that share a harness" (its merge paragraph).
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" and "Git plumbing calls whose default answers a different question"; the other headings name no tool or shape this merge uses, not read.
- `code-check-r.md`, `code-check-spatial.md`: no heading names a tool or shape this merge uses (Markdown and CSV conflicts; the R and test files each come whole from one parent); 0 headings read.

index, diff and changed files read from file

## Method

Merge base `7e254fd8`; parents ^1 = `5da0335e` (branch), ^2 = `f0b02ad7` (main). The union of `git diff --name-only d4fb144e^1 d4fb144e` and `git diff --name-only d4fb144e^2 d4fb144e` is 89 files. For each, blob ids of the merged tree, both parents and the base were compared (two-dot against each parent is the right question for a merge result, not a branch diff). 85 files were changed on one side only and the merged blob equals that side's blob. 4 were changed on both sides; for those, `git merge-file` of ^1 / base / ^2 was compared with the merged file.

## Enumeration

| file | changed on | merged equals |
|---|---|---|
| `CITATION.cff` | main only (^2) | ^2 byte for byte |
| `CLAUDE.md` | both | neither: union, see below |
| `data-raw/habitat_variants_build.R` | branch only (^1) | ^1 byte for byte |
| `data-raw/host_speeds_calibrate.R` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/bcfp_baselines.csv` | both | neither: union, see below |
| `data-raw/logs/closure_line_546/branch_preflight_decisions.txt` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/closure_line_546/branch_preflight.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/closure_line_546/control_preflight_main.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/closure_line_546/log_recompute.tsv` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/closure_line_546/mutations.txt` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/closure_line_546/pick.csv` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/closure_line_546/pick.R` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/closure_line_546/README.md` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/closure_line_546/run.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/closure_line_546/verify.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_531/README.md` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_compare.csv` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_compare.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_coverage.tsv` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_decisions.txt` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_line_added.tsv` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_outside_readers.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_outside_readers.tsv` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_persist_init.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_phases.tsv` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_recompute_audit.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_recompute_audit.tsv` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_recompute_deps.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_recompute_deps.tsv` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_recompute_final` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_recompute_launched.tsv` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_recompute_logtables.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_recompute_scheduler.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_recompute_views.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_recompute.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_recompute.tsv` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_run_local.log` | branch only (^1) | ^1 byte for byte |
| `data-raw/logs/study_area_run/20261201_235559_run_wsgs.tsv` | branch only (^1) | ^1 byte for byte |
| `data-raw/study_area_finish.sh` | branch only (^1) | ^1 byte for byte |
| `data-raw/study_area_hosts.sh` | branch only (^1) | ^1 byte for byte |
| `data-raw/study_area_lines_check.R` | branch only (^1) | ^1 byte for byte |
| `data-raw/study_area_lines.sh` | branch only (^1) | ^1 byte for byte |
| `data-raw/study_area_run.sh` | branch only (^1) | ^1 byte for byte |
| `data-raw/study_area_verify.sql` | branch only (^1) | ^1 byte for byte |
| `data-raw/study_area_wsgs.R` | branch only (^1) | ^1 byte for byte |
| `data-raw/vocabulary_version_fill.R` | main only (^2) | ^2 byte for byte |
| `data-raw/wsg_recompute_one.R` | branch only (^1) | ^1 byte for byte |
| `DESCRIPTION` | main only (^2) | ^2 byte for byte |
| `inst/extdata/configs/bcfishpass/config.yaml` | main only (^2) | ^2 byte for byte |
| `inst/extdata/configs/bcfishpass/overrides/cabd_additions.csv` | main only (^2) | ^2 byte for byte |
| `inst/extdata/configs/bcfishpass/overrides/user_modelled_crossing_fixes.csv` | main only (^2) | ^2 byte for byte |
| `inst/extdata/configs/default/config.yaml` | main only (^2) | ^2 byte for byte |
| `inst/extdata/configs/default/overrides/cabd_additions.csv` | main only (^2) | ^2 byte for byte |
| `inst/extdata/configs/default/overrides/user_modelled_crossing_fixes.csv` | main only (^2) | ^2 byte for byte |
| `NEWS.md` | both | neither: union, see below |
| `planning/archive/2026-12-issue-550-vocabulary-fill-sources-one-file/findings.md` | main only (^2) | ^2 byte for byte |
| `planning/archive/2026-12-issue-550-vocabulary-fill-sources-one-file/progress.md` | main only (^2) | ^2 byte for byte |
| `planning/archive/2026-12-issue-550-vocabulary-fill-sources-one-file/README.md` | main only (^2) | ^2 byte for byte |
| `planning/archive/2026-12-issue-550-vocabulary-fill-sources-one-file/review-plan.md` | main only (^2) | ^2 byte for byte |
| `planning/archive/2026-12-issue-550-vocabulary-fill-sources-one-file/review-round1.md` | main only (^2) | ^2 byte for byte |
| `planning/archive/2026-12-issue-550-vocabulary-fill-sources-one-file/review-round2.md` | main only (^2) | ^2 byte for byte |
| `planning/archive/2026-12-issue-550-vocabulary-fill-sources-one-file/review-round3.md` | main only (^2) | ^2 byte for byte |
| `planning/archive/2026-12-issue-550-vocabulary-fill-sources-one-file/review-verdict.md` | main only (^2) | ^2 byte for byte |
| `planning/archive/2026-12-issue-550-vocabulary-fill-sources-one-file/task_plan.md` | main only (^2) | ^2 byte for byte |
| `planning/archive/2026-12-issue-551-closure-line-rule/findings.md` | branch only (^1) | ^1 byte for byte |
| `planning/archive/2026-12-issue-551-closure-line-rule/progress.md` | branch only (^1) | ^1 byte for byte |
| `planning/archive/2026-12-issue-551-closure-line-rule/README.md` | branch only (^1) | ^1 byte for byte |
| `planning/archive/2026-12-issue-551-closure-line-rule/review-plan.md` | branch only (^1) | ^1 byte for byte |
| `planning/archive/2026-12-issue-551-closure-line-rule/review-round1.md` | branch only (^1) | ^1 byte for byte |
| `planning/archive/2026-12-issue-551-closure-line-rule/review-round2.md` | branch only (^1) | ^1 byte for byte |
| `planning/archive/2026-12-issue-551-closure-line-rule/review-round3.md` | branch only (^1) | ^1 byte for byte |
| `planning/archive/2026-12-issue-551-closure-line-rule/review-round4.md` | branch only (^1) | ^1 byte for byte |
| `planning/archive/2026-12-issue-551-closure-line-rule/review-round5.md` | branch only (^1) | ^1 byte for byte |
| `planning/archive/2026-12-issue-551-closure-line-rule/review-round6.md` | branch only (^1) | ^1 byte for byte |
| `planning/archive/2026-12-issue-551-closure-line-rule/review-round7.md` | branch only (^1) | ^1 byte for byte |
| `planning/archive/2026-12-issue-551-closure-line-rule/review-verdict.md` | branch only (^1) | ^1 byte for byte |
| `planning/archive/2026-12-issue-551-closure-line-rule/task_plan.md` | branch only (^1) | ^1 byte for byte |
| `planning/backlog.md` | main only (^2) | ^2 byte for byte |
| `R/lnk_log.R` | branch only (^1) | ^1 byte for byte |
| `R/lnk_wsg_downstream_check.R` | branch only (^1) | ^1 byte for byte |
| `research/study_area_run.md` | branch only (^1) | ^1 byte for byte |
| `RUNBOOK.md` | both | neither: union, see below |
| `tests/testthat/test-host_speeds_calibrate.R` | branch only (^1) | ^1 byte for byte |
| `tests/testthat/test-lnk_log.R` | branch only (^1) | ^1 byte for byte |
| `tests/testthat/test-lnk_vocabulary.R` | main only (^2) | ^2 byte for byte |
| `tests/testthat/test-lnk_wsg_downstream_check.R` | branch only (^1) | ^1 byte for byte |
| `tests/testthat/test-study_area_finish.R` | branch only (^1) | ^1 byte for byte |
| `tests/testthat/test-study_area_hosts.R` | branch only (^1) | ^1 byte for byte |
| `tests/testthat/test-study_area_lines.R` | branch only (^1) | ^1 byte for byte |

Summary: 65 files equal ^1 byte for byte (changed on the branch only), 20 equal ^2 byte for byte (changed on main only), 4 equal neither:

- `CLAUDE.md`: `git merge-file` is clean (rc 0) and its output equals the merged file byte for byte: main's #550 status section and its vocabulary-convention line, plus the branch's own edits.
- `RUNBOOK.md`: same; clean three-way merge equals the merged file (main's one-line `vocabulary_version_fill.R` wording).
- `NEWS.md` (conflicted): merged = ^1 lines 1-9 (the branch's development section and its trailing blank line) followed by ^2 whole. ^1 below line 9 equals the base, and ^2 differs from the base only by its new `# link 0.101.1` section, so every hunk of both sides is present once. The released sections (from `# link 0.101.1` down) equal main's NEWS.md byte for byte; one `# link (development version)` heading, at the top. DESCRIPTION is main's `0.101.1`.
- `data-raw/logs/bcfp_baselines.csv` (conflicted): merged = the conflict resolved as ^1's row then ^2's row (the 2026-12-01 snapshot row, then the 2026-12-02 csv-sync row), otherwise identical to both; chronological, every row 8 fields, newline-terminated.

Conflict markers: `git grep -E '^(<<<<<<<|>>>>>>>)( |$)|^=======$' d4fb144e` finds nothing (exit 1); a looser grep for `<<<<<<<` / `>>>>>>>` anywhere also finds nothing.

Cross-side check (the merge paragraph of "A fix lands in one of two callers that share a harness"): main's added lines (base..^2) reference none of the interfaces the branch changed (`R/lnk_log.R`, `R/lnk_wsg_downstream_check.R`, the study-area drivers, `LNK_LINE_ADDED`, `LNK_RUN_WSGS`); main's `data-raw/vocabulary_version_fill.R` sources only `R/lnk_vocabulary.R`, which the branch did not touch; the branch touched no bundle config or override file that main's csv-sync moved.

## Clean
No issues found.
