# Progress — Backlog move 44: A crossing-rule scenario drawn on the tiles, and a roll-up table beside them (#638)

## Session 2026-12-19

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `638-backlog-move-44-a-crossing-rule-scenario` off origin/main
- Scaffolded PWF baseline from issue #638 with the drafted phases
- Next: parked 2026-12-19; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#638 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `638-backlog-move-44-a-crossing-rule-scenario`,
parked 2026-12-19 by `/planning-init link#638 park review`, branched from origin/main at 60fd67d.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[638-backlog-move-44-a-crossing-rule-scenario]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-638 638-backlog-move-44-a-crossing-rule-scenario and cd there
git checkout 638-backlog-move-44-a-crossing-rule-scenario   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- inst/extdata/configs/default_tuned_outlet_drop inst/extdata/configs/default/parameters_barrier_rules.csv   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- inst/extdata/configs/default/overrides/user_pscis_barrier_status.csv   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- inst/extdata/configs/default/overrides/crossing_assessments_link.csv inst/extdata/configs/default_tuned/config.yaml   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- inst/extdata/configs/dictionary_parameters_barrier_rules.csv inst/extdata/configs/README.md   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- inst/extdata/tiles_habitat_v1.yaml inst/extdata/tiles_habitat_v2.yaml inst/extdata/tiles_habitat_diff_v1.yaml   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- inst/extdata/vocabulary.csv R/lnk_barrier_rules.R R/lnk_crossings_apply_overrides.R R/lnk_pipeline_load.R   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- R/lnk_pipeline_mapping_code.R R/lnk_scenario_export.R R/lnk_export_groups.R R/lnk_tiles_build.R R/lnk_tiles_diff.R   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- R/lnk_publish.R R/lnk_catalog.R R/lnk_db_load.R R/lnk_rollup_wsg.R R/lnk_scenario_rollup.R man/lnk_scenario_export.Rd   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- man/lnk_tiles_build.Rd man/lnk_tiles_diff_build.Rd man/lnk_catalog.Rd man/lnk_db_load.Rd man/lnk_downstream_files.Rd   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- man/lnk_downstream_load.Rd man/lnk_scenario_rollup.Rd NAMESPACE DESCRIPTION data-raw/pretest_inputs.csv   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- data-raw/study_area_run.sh data-raw/barriers_seed.R data-raw/habitat_publish.R data-raw/logs/tiles_tuned_593/check.R   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- data-raw/logs/crossing_rule_630 data-raw/logs/tiles_rollup_631 tests/testthat/helper-export.R   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- tests/testthat/test-lnk_barrier_rules.R tests/testthat/test-lnk_config.R tests/testthat/test-lnk_vocabulary.R   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- tests/testthat/test-lnk_scenario_export.R tests/testthat/test-lnk_tiles_build.R tests/testthat/test-lnk_tiles_diff.R   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- tests/testthat/test-lnk_publish.R tests/testthat/test-lnk_scenario_rollup.R tests/testthat/test-pretest.R RUNBOOK.md   # plan files that moved on main since the park
git diff --name-only 60fd67d5f6b3410b263abfd9c71aa7b9c3e814aa origin/main -- research/barrier_rules.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-638.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/638 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-19 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-19 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless: it ends when a
turn ends with no background work pending, and stops background work 10 minutes after a
turn ends. Spawn each review (a Plan review, each /code-check round) with
run_in_background: false where the Agent tool takes it, and go on in the same turn once it
returns; where it does not, end the turn only to wait for the review's completion
notification, which starts your next turn. Never end a turn to wait on a background Bash
or a Monitor. The review verdict is written only by /code-check step 4b's block, never by
hand. After /gh-pr-push, check the PR body says Closes #638 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:638-backlog-move-44-a-crossing-rule-scenario&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/link/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/link/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/link/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: say in your last message that no check had
started by then, and do not wait; the merge reads the checks again. Otherwise wait for
the checks in foreground Bash calls whose timeout
parameter is 600000 and whose own wait is at most 540 s, repeated to a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-12-19

- Resumed; no plan file had moved on main; merged origin/main (`f5be0603`). Batch 58 member check: `FREE #630`.
- Scratch library holding fresh v0.60.1 (`6e016767`); `load_all()` succeeds.
- `status_correction` rule source, `default_tuned_xing` bundle, dictionary, RUNBOOK §2a, tests.
- Proof: tokens and `config_hash` of the nine existing bundles equal main's; `barrier_rule_id` under `default` and `default_tuned` equal under main's code and this branch's on real BULK and MORR crossings (14,366 rows; #480's working tables). Each of the 14 rule rows dropped, and 3 values changed, turns a test red.
- On that copy the scenario takes 871 PSCIS crossings out of the barrier set (792 BULK, 79 MORR) and adds none; the plan expected 870, counted from persisted `barriers`. Phase 3 explains the one.
- Next: Phase 2, crate's release first.

## Phase 2, 2026-12-19

- Code `a4c93132`; docs and wording follow it. Written against a development copy of crate, so the gate box stays open: crate PR NewGraphEnvironment/crate#97 adds the column, and the export box is ticked once link runs on its release.
- crate review round 1 found three wrong sentences, fixed in both repos: the mapping code is not empty where access is 0 (known habitat still reads `SPAWN` or `REAR`); `REMEDIATED` is a fixed, passable crossing, not a barrier; and user-definite barriers, some of them human-made, do block access, so only crossings and dams are said not to.
- The v2 contract's comment changed with them, so its fingerprint was pinned again before any tiles were built on it.
- Phase 3 builds run from a detached worktree at this branch's commit, one config at a time, after a reload of the primitives the pre-flight refused as stale.
- crate 0.26.0 released (tag at `04e8296a`), after three review rounds, each of the last two finding a defect in the wording the round before had changed; the note was cut back to the token names and a pointer to the rules file, and the loop ended on a claim-by-claim check. The scratch library holds the release; the export, load, publish and tiles tests pass on it.
- Builds launched from `62271aba` (`default`, then the scenario); `default_tuned` follows `default`'s seed.
- #631's body holds Phase 5's plan and decisions 8 and 9.

## Phase 3, 2026-12-19 (under way)

- `/code-check branch` rounds 1 and 2 run while the builds model (`review-round1.md`, `review-round2.md`); round 2 found defects inside round 1's fixes to `measure.R`, so the loop ends by enumeration, with round 3 covering the evidence, `research/barrier_rules.md` and the `CLAUDE.md` block.
- `measure.R` works out the expected PSCIS barriers and the PSCIS marks itself. On #593's `default_tuned` build both equal what the build holds: 1,322 crossings in the five closure groups and the mark on 71,399 BULK and MORR segments, none different.
- The builds run at `62271aba`. Nothing under `R/` that a build reads, and nothing in the scenario bundle, has changed since; if either does, the scenario is rebuilt.
- Next, in order: seed `default_tuned`'s eight line-rule groups from `default`'s build and build it; run `measure.R`; commit the run logs' evidence; write the measured change into `research/barrier_rules.md`; then Phase 4's export, `check_tiles.R` and publish.
- `default` built: 13 of 13 groups, 73.2 min (run `20261219_194124-448f1a86`); the scenario follows, then `default_tuned`. Findings from the review are in `findings.md`.
- All three builds finished clean at `62271aba`: `default` 73.2 min, the scenario 98.9, `default_tuned` 43.8 with eight groups seeded. `measure.R` passes: 870 PSCIS barriers leave on BULK and MORR and none joins, as planned; segments, access and habitat equal.

## Phase 4, 2026-12-19

- Member check for batch 58: `FREE #630`. Exported the three configs at `6921a152`, built their version 2 tiles, and read them back at z14: 0 cells differ.
- Published to `s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1` (decision 7); 169 of 169 downloaded files equal the manifest's md5.
- Evidence in `data-raw/logs/crossing_rule_630/` (its README), the finding in `research/barrier_rules.md`, the status block in `CLAUDE.md`.
- Phase 5 builds nothing here (decision 11): #631 stays open with its plan.
- Next: full test suite, `/code-check branch` round 3, the enumeration and verdict, archive, PR.
- `/code-check branch` round 3 (`review-round3.md`): four findings, none inside an earlier fix. Fixed: rearing km now leave lake connection lines out; the user-definite count says which crossings it counts; a re-model without mapping codes clears the group's old ones (`.lnk_persist_clear_unmodelled()`), which the export would have read; the rule proof's output and the script behind the bundle tables are committed. The builds ran with codes into new schemas, so the third changes nothing in them.
- Round 4 (`review-round4.md`): four findings, three inside round 3's fixes. Fixed: the user-definite count no longer names a rule-dependent number; `proof_compare.R` refuses a main file that lacks `default` or `default_tuned` (an empty one shown refused, the committed result reproduced byte for byte); the help, RUNBOOK §7 and NEWS say what the cleared mapping codes mean. The author's own enumeration (`review-enumeration.md`) had passed two of these sentences, so round 5 repeats it.
- Owed to the PR: round 5, the full test suite at the final commit, the verdict, the archive, the PR.
- Round 5 (`review-round5.md`): three findings, two inside earlier fixes, and the enumeration that ends the review: 172 sentences, 161 hold, 7 make no claim, 4 wrong and corrected. Fixed: what `ASSESSED` and `DAM` say (not the next barrier down), where the BT km leaving `ASSESSED` goes, and `measure.R` now fails on a moved dam mark; rerun, all ten tables equal the committed ones byte for byte.
- Full suite at `206a73c3`, the last commit to change code: 1,795 tests, 8,330 expectations, 0 failed, 5 skipped. Verdict recorded; archived; the pull request follows.
