# Progress — Backlog move 19: Study-area runs at 0.95.0: the recompute, the closure, the working schemas (#531)

## Session 2026-11-29

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `531-backlog-move-19-study-area-runs-at-0-95` off origin/main
- Scaffolded PWF baseline from issue #531 with the drafted phases
- Next: parked 2026-11-29; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#531 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `531-backlog-move-19-study-area-runs-at-0-95`,
parked 2026-11-29 by `/planning-init link#531 park review`, branched from origin/main at 67e164a.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[531-backlog-move-19-study-area-runs-at-0-95]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-531 531-backlog-move-19-study-area-runs-at-0-95 and cd there
git checkout 531-backlog-move-19-study-area-runs-at-0-95   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- planning/active/task_plan.md planning/active/findings.md RUNBOOK.md NEWS.md CLAUDE.md data-raw/wsg_recompute_one.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/study_area_run.sh data-raw/study_area_finish.sh data-raw/study_area_remote.sh data-raw/study_area_compare.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/study_area_wsgs.R data-raw/study_area_buckets.R data-raw/study_area_recompute.sh data-raw/recompute_deps.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/wsg_run_one.R data-raw/wsg_compare.R data-raw/habitat_variants_build.R data-raw/pretest_inputs.csv   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/breaks_diff.R data-raw/crossings_parity.R data-raw/exp_gradient_extra_breaks.R data-raw/wsg_vignette_data.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/logs/study_area_531/ R/lnk_pipeline_run.R R/lnk_pipeline_setup.R R/lnk_compare_mapping_code.R R/lnk_compare_run.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- R/lnk_wsg_downstream_check.R R/lnk_wsg_deps.R R/lnk_wsg_resolve.R R/lnk_working_schemas.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- tests/testthat/test-driver_config.R tests/testthat/test-study_area_finish.R tests/testthat/test-study_area_remote.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- tests/testthat/test-pretest.R   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/531 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-11-29 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words and
my option. Record each under the decisions, move it out of "## Open decisions" (when the
last item moves out, delete the heading) and do not ask it. One whose words do not match
its numbered decision is not an answer: ask that one. No such subsection: nothing answered.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-11-29 (resumed)
- Nothing moved on main since the park; the plan stands. Restored the `## Open decisions` heading, which was folded into a paragraph at the park. The issue body has no answers, so decisions 1 and 2 stay open.
- All 14 failed groups read line-rule groups outside the run. Commented on #527 with the reading, the interim override and the compare answer, and asked for the job logs.
- Commits: (this one)
- Next: Phases 2 and 3

## Phase 2, 2026-11-29
- `wsg_recompute_one.R` writes `[wsg_recompute_one] <WSG> FAILED (<post-condition|recompute>): <first line>` then the full message (helpers `.lnk_recompute_failure_lines()`, `.lnk_recompute_postcondition()` in `R/lnk_log.R`); the downstream check is wrapped so its failure is named apart. `study_area_finish.sh` prints each failed group's line under the failed-recompute summary (`recompute_failure_lines`).
- Tests: helper and live script test in `test-driver_config.R`, summary test in `test-study_area_finish.R`. With the old handler and summary restored in a mutant `data-raw/` copy, the live script test and the summary test fail (2 expectations each).

## Phase 3, 2026-11-29
- `.lnk_mc_compare_species()` (`R/lnk_compare_mapping_code.R`) raises `lnk_compare_no_shared_species` (inherits `error`, carries `link_species`) only for a non-empty link side with no `species =` narrowing; `study_area_compare.R` skips such groups with a NOTE, and exits 0 when every group was skipped that way.
- Live, read-only on a local `fresh_default`: SAHD (GR) skipped with the NOTE; LNRS stays a plain error there because that build predates RB's unpause (empty link side).

## Phase 4, 2026-11-30 (resumed, interactive)
- Merged origin/main (0.97.0) cleanly. Asked decisions 1 and 2: owner chose split and drop-by-default; recorded in #531's body and the plan. Filed #546 for closure mode's half.
- The pre-spend check: `.lnk_wsg_run_unread()`, `study_area_lines_check.R`, `study_area_lines.sh`, wired in both bucket modes and `--preflight-only`; RUNBOOK §8c and the driver comment say the closure now decides whether the post-condition passes.

## Phase 5, 2026-11-30
- `lnk_working_schemas()` (exported) lists link-made schemas with size and maker; `lnk_pipeline_run()` stamps its working schema; `wsg_run_one.R` drops `working_<wsg>` after the run unless `LNK_KEEP_WORKING=1`; `study_area_run.sh --keep-working` on both legs and in the decisions block. Tests: `test-lnk_working_schemas.R` (24, one live), `test-study_area_remote.R`.

## Phase 6, 2026-11-30
- The vintage gate refused the proof (loads 28 days old, two sources changed upstream); the owner approved reloading the primitives, done with `snapshot_bcfp.sh --with-bcfp-views --force`. Merged origin/main (0.98.0).
- Negative: `--preflight-only` on #527's 14 refuses, naming 37 groups. Run: KITL,TSAY,SAHD exact into `fresh_531_proof`: KITL and TSAY pass the post-condition with no override, SAHD under the reason; compare skips SAHD with its NOTE; exit 0; no working schema left. Logs: `data-raw/logs/study_area_531/proof_20261130/`. Scratch schema dropped.

## Review, 2026-11-30
- `/code-check branch`: round 1 four findings (the pre-spend check stood held rows in for the post-condition; a compare skip on an empty reference; an env var checked after the model), all fixed; round 2 one finding inside round 1's fix (a run group with no FWA streams here), fixed; round 3 clean, ending on an enumeration of the check's refusal branches against run membership (22 cells).
