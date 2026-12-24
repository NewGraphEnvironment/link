# Progress — Backlog sweep 2026-12-23 (#662)

## Session 2026-12-23

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `662-backlog-sweep-2026-12-23` off origin/main
- Scaffolded PWF baseline from issue #662 with the drafted phases
- Next: parked 2026-12-23; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#662 from its parked PWF baseline. In your checkout of link (its origin names link), branch `662-backlog-sweep-2026-12-23`,
parked 2026-12-23 by `/planning-init link#662 park review`, branched from origin/main at 750690a.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[662-backlog-sweep-2026-12-23]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-662 662-backlog-sweep-2026-12-23 and cd there
git checkout 662-backlog-sweep-2026-12-23   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 750690a8fb75285bfd24ebb04ab6ef834d9573ca origin/main -- planning/backlog.md data-raw/snapshot_bcfp_lib.sh tests/testthat/test-snapshot_bcfp_lib.R R/lnk_artifact.R   # plan files that moved on main since the park
git diff --name-only 750690a8fb75285bfd24ebb04ab6ef834d9573ca origin/main -- R/lnk_export_inputs.R R/lnk_downstream.R RUNBOOK.md CLAUDE.md .gitignore link_0.48.0.tar.gz   # plan files that moved on main since the park
git diff --name-only 750690a8fb75285bfd24ebb04ab6ef834d9573ca origin/main -- research/upstream_input_provenance.md research/access_columns.md research/README.md   # plan files that moved on main since the park
git diff --name-only 750690a8fb75285bfd24ebb04ab6ef834d9573ca origin/main -- inst/extdata/configs/default/parameters_fresh.csv   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-662.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in the shared
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/662 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-23 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-23 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #662 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:662-backlog-sweep-2026-12-23&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Phase 1, 2026-12-23 (resume)

- main had not moved; the open issues still equalled the frozen 29. fresh had released v0.62.0 and v0.63.0, so move 49 is open.
- PR #663 found open for #661; asked the owner, who chose one umbrella. Filed #664 and edited #502, #510 and #657.
- Checks on the written file: 29 of 29 placed (#662 exempt), every open move ticks on a copy, three `UNORDERED` clashes on `RUNBOOK.md` (48, 49 and 50), scan clean.
- Next: `/code-check branch`, archive, PR
- `/code-check branch` round 1 (one finding, fixed): `CLAUDE.md` repeats two of batch 66's stale statements, so it joined batch 66's Touches and Done when, and #664's body. Reworded: batch 66's Touches, its sentence on `CLAUDE.md`, its Done when.
- Noted and not changed, for the PR body: batch 25 says knowledge#220 waits on move 17, and that issue was closed as not planned on 2026-11-29.
- Next: rounds 2 and 3 at least (findings to `planning/active/review-round<N>.md`, reviewers unnamed), the verdict by `/code-check` step 4b's block, `/planning-archive`, `/gh-pr-push` with `Closes #662`, then the PR's checks. The merge is the owner's.
- Round 2 (one finding, inside round 1's fix, fixed): `CLAUDE.md` states all four stale statements, not two. A search of the tracked files for each statement replaced the hand-picked pair. Reworded a second time: batch 66's sentence on `CLAUDE.md` and its Done when, and #664's. With `CLAUDE.md` in batch 66's Touches, moves 17 and 50 are a fourth `UNORDERED` clash. The loop ends by enumeration now: round 3 walks every sentence the branch adds to `planning/backlog.md` and #664.
- Round 3 (an enumeration of 65 members, two findings, fixed): each fix had kept a hand-written list of where the stale copies are, and the next round found it short. Batch 66 now gives the rule and no list; the two "why here" lines are resized. Round 4 checks those changes alone.
- Round 4 (the round 3 fixes alone, 18 members): clean. Verdict written by `/code-check` step 4b's block.
