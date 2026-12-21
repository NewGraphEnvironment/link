# Progress — Backlog move 45: The kokanee spawning step that stops a provincial default run (#644)

## Session 2026-12-19

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `644-backlog-move-45-the-kokanee-spawning-ste` off origin/main
- Scaffolded PWF baseline from issue #644 with the drafted phases
- Next: parked 2026-12-19; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#644 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `644-backlog-move-45-the-kokanee-spawning-ste`,
parked 2026-12-19 by `/planning-init link#644 park review`, branched from origin/main at 2ad1384.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[644-backlog-move-45-the-kokanee-spawning-ste]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-644 644-backlog-move-45-the-kokanee-spawning-ste and cd there
git checkout 644-backlog-move-45-the-kokanee-spawning-ste   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 2ad13844dd83afd69717a3d3319744058bfad523 origin/main -- DESCRIPTION NEWS.md RUNBOOK.md CLAUDE.md planning/backlog.md R/lnk_preflight_fresh.R R/lnk_pipeline_run.R   # plan files that moved on main since the park
git diff --name-only 2ad13844dd83afd69717a3d3319744058bfad523 origin/main -- R/lnk_pipeline_connect.R tests/testthat/test-lnk_preflight_fresh.R tests/testthat/test-dictionaries.R   # plan files that moved on main since the park
git diff --name-only 2ad13844dd83afd69717a3d3319744058bfad523 origin/main -- tests/testthat/test-pretest.R inst/extdata/configs/dictionary_parameters_fresh.csv inst/extdata/configs/README.md   # plan files that moved on main since the park
git diff --name-only 2ad13844dd83afd69717a3d3319744058bfad523 origin/main -- inst/extdata/configs/default/rules.yaml inst/extdata/configs/default/dimensions.csv   # plan files that moved on main since the park
git diff --name-only 2ad13844dd83afd69717a3d3319744058bfad523 origin/main -- inst/extdata/configs/default/parameters_fresh.csv inst/extdata/configs/bcfishpass/rules.yaml   # plan files that moved on main since the park
git diff --name-only 2ad13844dd83afd69717a3d3319744058bfad523 origin/main -- inst/extdata/configs/bcfishpass/parameters_fresh.csv data-raw/wsg_run_one.R data-raw/dictionary_readme_build.R   # plan files that moved on main since the park
git diff --name-only 2ad13844dd83afd69717a3d3319744058bfad523 origin/main -- data-raw/pretest_inputs.csv data-raw/pretest.R data-raw/pretest_pick.R data-raw/logs/kokanee_return_516/README.md   # plan files that moved on main since the park
git diff --name-only 2ad13844dd83afd69717a3d3319744058bfad523 origin/main -- data-raw/logs/fresh_pin_564/run.sh data-raw/logs/fresh_pin_564/digest.R data-raw/logs/fresh_pin_564/compare.R   # plan files that moved on main since the park
git diff --name-only 2ad13844dd83afd69717a3d3319744058bfad523 origin/main -- data-raw/logs/grayling_default_580/variant_timing.csv   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-644.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/644 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #644 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:644-backlog-move-45-the-kokanee-spawning-ste&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2026-12-20 (m4): Phase 1 measured, fresh fix written; state at the compaction

**Cause (Phase 1):** not a part. The planner estimates `spawn_upstream` at 1 row (three-key join) and re-runs the inlined `valid_clusters` once per row of `clustered`. Parts take seconds; the statement 22 to 91 min (and BABL kokanee still running past 2 h at 07:55 UTC). Fix: `valid_clusters AS MATERIALIZED` (findings.md; Phase 2 revised in task_plan.md).

**Measured (data-raw/logs/kokanee_connect_636/, uncommitted):**
- Pre-connect builds `zz644w_{babl,kotl,shul}_default`, `zz644w_{babl,shul}_bcfishpass` (build_pre_connect.csv; BABL default's classified copy made by psql after a multi-statement error).
- capture_entry.csv: spawn_insert KOTL KO 28.5, SHUL KO 25.9, BABL bcfp SK 90.6, SHUL bcfp SK 33.0 min; BABL default KO running (capture started 05:30 UTC, log scratchpad cap_babl_default.log). SQL kept in sql/.
- time_parts.csv: every part seconds (BABL KO parts measured by hand: 4 s + 8.6 s; the time_parts run waits on its captured SQL).
- equivalence.csv: KOTL KO 379/379, SHUL KO 284/284, SHUL bcfp SK 276/276 identical; BABL bcfp SK old arm running (eq_babl_bcfp_old.log); BABL default KO old arm not run (hours).
- final_check.csv: KOTL, SHUL default, BABL bcfp, SHUL bcfp habitat identical after a whole connect under the fix (connect 2.8/1.3/0.55/0.17 min against 31.2/27.4/91.5/33.1). BABL default to run after its capture. KOTL and SHUL default rows stamp fresh 14b34d6d, an unpushed commit amended into fc5c1fde (same tree 6ff427e0).
- link_suite_fresh_{main,fix}.csv: 1,784 tests, identical, 0 failed, 11 skipped.
- gate_pick.R / gate_pick.csv: `data-raw/pretest/lake_vertices.sql` picks UNRS, CLRH (1.1 s).

**fresh:** worktree ~/Projects/repo/fresh-644, branch `382-lake-adjacent-materialize` (local only, not pushed), issue fresh#382 filed. Commits fc5c1fde (fix + tests), b4b6cb8d (NEWS), then review fixes to 914d3af1. Scratch libraries: ~/Projects/repo/.rlib-644-v0601 (v0.60.1, sha 6e016767), .rlib-644-fix (fix; FRESH_GIT_SHA fc5c1fde, tree unchanged since), .rlib-644-main (fresh main 56b8f9b7). Worktrees ~/Projects/repo/fresh-644-v0601, fresh-644-main.

**fresh /code-check branch:** 5 rounds (fresh_review/), round 1 clean, 2 to 5 prose only; round 4 found a copy the round-2 fix missed, so it ends by enumeration (fresh_review/fresh-review-enumeration.md). Round 5's open items: NEWS "22 to 91 min" must be re-checked when BABL kokanee's time lands; fresh#382's title and body need the measured wording (title says "once per spawning segment"; body "tens of minutes to hours", "on linear_feature_id and id_segment", "real polygons" (they are rectangles), connect figures not yet in a CSV). Then a round 6 over the enumeration rewritten.

**link uncommitted:** RUNBOOK gate-input line, data-raw/pretest/lake_vertices.sql, pretest_inputs.csv rows (3), the log dir, findings and task_plan edits.

**Next:** BABL default capture done -> time_parts BABL default KO, final_check BABL default, BABL bcfp compare; KOTL in-place build through wsg_run_one.R alone (R_PROFILE_USER=data-raw/logs/kokanee_connect_636/trace_profile.R, KC_TRACE_OUT, LNK_LOAD=loadall, LNK_SCHEMA=zz644_before); README; Phase 1 commit; fresh round 6 and PR; Phase 3 docs; Phase 4 (build_whole.R for TAKL: working_takl and working_shul on m4 are not ours).

## Phase 4, 2026-12-20
- Completed: 14 whole builds by `phase4_run.sh` (fresh at the fix `9c47113c` into `zz644_after`; BABL at v0.60.1 into `zz644_before`, KOTL's from Phase 3). BABL 135.94 → 6.99 min, KOTL 27.07 → 6.05; the kokanee statement 126.69 and 21.05 min → 6.5 and 1.6 s. The 11 other lost groups 2.76 to 8.77 min, statement 1.6 to 10.2 s. Digests of BABL and KOTL equal (27 pairs). `log_minutes.csv` now holds T = 27.07 (round 3's owed source). "21 to 146" holds: BABL's in-build statement here is 126.7. Gate tests: 37, 0 failed, 2 skipped.
- Move 45 marked waiting on fresh's release (`planning/backlog.md`).
- Commits: 2d5e7bbf (evidence), this one (plan).
- Next: a /code-check round over Phase 4's additions, the verdict, /planning-archive decision, /gh-pr-push.


## Phase 5, 2026-12-21
- Completed: members FREE (#636, #616); fresh v0.61.3 (`50b4ba7c`) equals the tested `9c47113c` in `R/` and `inst/extdata/`, so Phase 4 was not re-run; pin `fresh (>= 0.61.3)` and `Remotes: @v0.61.3`; internals' formals unchanged; dictionary references n + 1 and `lnk_pipeline_connect.R:133`, configs README rebuilt; origin/main (v0.112.4) merged, move 45's backlog row back to `open`; present tense in NEWS, RUNBOOK §7 and §8d, CLAUDE.md, the evidence README.
- Sweep against `.rlib-644-v0613`: tests 1,784, 0 failed, 10 skipped; lint adds nothing outside the evidence scripts; check 0 / 0 / 3 notes (main's).
- `/code-check` round 6 over the pin: one finding (the README's `git diff` lacked its pathspec), fixed in `be7704c8`.
- Commits: ac1b8d7b (pin), fb13a2c8 (merge), 3df07c44 (prose), be7704c8 (round 6).
- Next: verdict, archive, push; PR body's "Blocked by" out.
