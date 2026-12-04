# Progress — Backlog move 31: fresh 0.58.0, and lnk_aggregate() without its own segment pick (#571)

## Session 2026-12-03

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `571-backlog-move-31-fresh-0-58-0-and-lnk-agg` off origin/main
- Scaffolded PWF baseline from issue #571 with the drafted phases
- Next: parked 2026-12-03; paste the block under ### Resume into a fresh session

## Session 2026-12-03 (resume, headless)

- Resumed from the park; nothing moved on main; `members_check` FREE #564; no answers subsection, no open decisions.
- Phase 1: overlap test red on fresh 0.57.0 with the restriction dropped (0.100 against 0.050 km), green on 0.58.0; pin, restriction drop, comments; floor proof; suite 1723 tests, 0 failing on both sides; lints unchanged. Commit `59028b91`.
- Phase 2: before/after builds of ADMS, BBAR, BULK (`default`) and ADMS (`bcfishpass`); three aggregate arms; compare passed. Scratch schemas dropped.
- Phase 3: NEWS, RUNBOOK §8d, CLAUDE.md status block; #564's body needed no edit.
- Next: /code-check branch, `--pick-only`, re-run `test-pretest.R` on a clean tree, archive, PR.

### Resume

```
Continue link#571 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `571-backlog-move-31-fresh-0-58-0-and-lnk-agg`,
parked 2026-12-03 by `/planning-init link#571 park review`, branched from origin/main at 5c714fe.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[571-backlog-move-31-fresh-0-58-0-and-lnk-agg]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-571 571-backlog-move-31-fresh-0-58-0-and-lnk-agg and cd there
git checkout 571-backlog-move-31-fresh-0-58-0-and-lnk-agg   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 5c714fef4e5749064d45098c9d02171e9ceb5475 origin/main -- planning/active/task_plan.md planning/active/findings.md planning/active/progress.md planning/backlog.md DESCRIPTION   # plan files that moved on main since the park
git diff --name-only 5c714fef4e5749064d45098c9d02171e9ceb5475 origin/main -- R/lnk_aggregate.R tests/testthat/test-lnk_aggregate.R R/lnk_preflight_fresh.R tests/testthat/test-lnk_preflight_fresh.R   # plan files that moved on main since the park
git diff --name-only 5c714fef4e5749064d45098c9d02171e9ceb5475 origin/main -- R/lnk_points_snap.R R/lnk_pipeline_prepare.R R/lnk_pipeline_load.R R/lnk_barriers_emit.R R/lnk_working_schemas.R   # plan files that moved on main since the park
git diff --name-only 5c714fef4e5749064d45098c9d02171e9ceb5475 origin/main -- data-raw/pretest_inputs.csv data-raw/pretest.R data-raw/pretest_run.sh tests/testthat/test-pretest.R data-raw/wsg_run_one.R   # plan files that moved on main since the park
git diff --name-only 5c714fef4e5749064d45098c9d02171e9ceb5475 origin/main -- data-raw/logs/fresh_pin_511/run.sh data-raw/logs/fresh_pin_511/digest.R data-raw/logs/fresh_pin_511/compare.R   # plan files that moved on main since the park
git diff --name-only 5c714fef4e5749064d45098c9d02171e9ceb5475 origin/main -- data-raw/logs/fresh_pin_511/README.md data-raw/logs/field_assessments_557/aggregate.R   # plan files that moved on main since the park
git diff --name-only 5c714fef4e5749064d45098c9d02171e9ceb5475 origin/main -- data-raw/logs/crossings_upstream_478/parity.R data-raw/logs/fresh_pin_564/run.sh data-raw/logs/fresh_pin_564/digest.R   # plan files that moved on main since the park
git diff --name-only 5c714fef4e5749064d45098c9d02171e9ceb5475 origin/main -- data-raw/logs/fresh_pin_564/compare.R data-raw/logs/fresh_pin_564/aggregate.R data-raw/logs/fresh_pin_564/README.md   # plan files that moved on main since the park
git diff --name-only 5c714fef4e5749064d45098c9d02171e9ceb5475 origin/main -- research/barrier_rules.md NEWS.md RUNBOOK.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/571 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-03 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words and
my option. Record each under the decisions, move it out of "## Open decisions" (when the
last item moves out, delete the heading) and do not ask it. One whose words do not match
its numbered decision is not an answer: ask that one. No such subsection: nothing answered.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless and ends when a
turn ends: never end a turn to wait on a subagent, a background Bash or a Monitor. Spawn
each review (a Plan review, each /code-check round) with run_in_background: false, and go
on in the same turn once it returns. A headless run that must stop short (a fork it may
not decide) writes the fork under that heading, commits, and pushes the branch before it
ends: the coordinator reads origin, never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```
