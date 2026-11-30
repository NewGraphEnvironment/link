# Progress — Backlog move 20: The PSCIS placement in the persist schema (#532)

## Session 2026-11-29

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `532-backlog-move-20-the-pscis-placement-in-t` off origin/main
- Scaffolded PWF baseline from issue #532 with the drafted phases
- Next: parked 2026-11-29; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#532 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `532-backlog-move-20-the-pscis-placement-in-t`,
parked 2026-11-29 by `/planning-init link#532 park review`, branched from origin/main at 67e164a.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[532-backlog-move-20-the-pscis-placement-in-t]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-532 532-backlog-move-20-the-pscis-placement-in-t and cd there
git checkout 532-backlog-move-20-the-pscis-placement-in-t   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- R/lnk_pipeline_pscis_build.R R/lnk_persist_init.R R/lnk_persist_write.R R/lnk_crossings_union.R R/lnk_barriers_unify.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- R/lnk_crossings_apply_overrides.R R/lnk_pipeline_run.R R/lnk_downstream.R man/lnk_persist_init.Rd man/lnk_persist_write.Rd   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/schema_consolidate.R data-raw/study_area_hosts.sh data-raw/study_area_verify.sql   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/study_area_verify_negative.sh data-raw/habitat_variants_build.R data-raw/wsg_run_one.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/wsg_recompute_one.R data-raw/study_area_run.sh data-raw/pretest_inputs.csv   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/logs/snap_tie_478/compare_builds.R inst/extdata/configs/default/overrides/pscis_modelledcrossings_streams_xref.csv   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- tests/testthat/test-lnk_pipeline_pscis_build.R tests/testthat/test-lnk_persist_init.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- tests/testthat/test-lnk_persist_write.R tests/testthat/test-schema_consolidate.R tests/testthat/test-study_area_hosts.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- RUNBOOK.md NEWS.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/532 --jq '.author_association, .body'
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

## Session 2026-11-29 (resume)

- Resumed: nothing on the plan's files moved on main; the owner answered all three open decisions "a" in #532's body (recorded under the decisions). Members check: `FREE #529`.
- Phase 1, 2026-11-29: `match_source` on the working table, live test (`3a061e49`).
- Phase 2, 2026-11-29: `<schema>.pscis` persisted, core lists (`a3233829`, `8972cf25`).
- Phase 3, 2026-11-29: verify checks and negative cases 6q-6t (`0fcfaeba`).
- Phase 4, 2026-11-29: ATNA, ADMS, BULK at main and branch on fresh 0.56.0 from a scratch library; 42/42 digests identical, persisted equals working, verify judges 3 groups, each new check proved by its own mutant. `data-raw/logs/pscis_persist_529/`.
- Phase 5, 2026-11-29: RUNBOOK, NEWS, CLAUDE.md.
- Next: full suite, check, `/code-check branch`, archive, PR.
