# Progress — Backlog move 46: Tests that need the source checkout run in CI (#645)

## Session 2026-12-19

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `645-backlog-move-46-tests-that-need-the-sour` off origin/main
- Scaffolded PWF baseline from issue #645 with the drafted phases
- Next: parked 2026-12-19; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#645 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `645-backlog-move-46-tests-that-need-the-sour`,
parked 2026-12-19 by `/planning-init link#645 park review`, branched from origin/main at 2ad1384.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[645-backlog-move-46-tests-that-need-the-sour]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-645 645-backlog-move-46-tests-that-need-the-sour and cd there
git checkout 645-backlog-move-46-tests-that-need-the-sour   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 2ad13844dd83afd69717a3d3319744058bfad523 origin/main -- .github/workflows/R-CMD-check.yaml CLAUDE.md NEWS.md tests/testthat/test-driver_config.R   # plan files that moved on main since the park
git diff --name-only 2ad13844dd83afd69717a3d3319744058bfad523 origin/main -- tests/testthat/test-lnk_vocabulary.R tests/testthat/test-dictionaries.R tests/testthat/helper-fwapg.R   # plan files that moved on main since the park
git diff --name-only 2ad13844dd83afd69717a3d3319744058bfad523 origin/main -- tests/testthat/setup.R inst/extdata/configs/dictionary_presence_groups.csv R/lnk_presence.R   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-645.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/645 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #645 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:645-backlog-move-46-tests-that-need-the-sour&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Phase 3, 2026-12-20: proof
- Red commit 1 (`8ae7fb43`): only `dictionary_presence_groups.csv` changed to `:163`. Run 50586350690: `source-tests` red (`test-dictionaries.R:295` and `:341`), and the shared `R-CMD-check` red too, for `:341` alone: `configs/README.md` is rendered from the dictionaries and embeds the line number, and that test runs against the installed package. So the plan's premise (shared job stays green) held only for the `:295` reference test.
- Red commit 2: the README rendered to match, so only `:295` can fail.
- Red commit 2 run 50587799141: `source-tests` red on one failure, `test-dictionaries.R:295` ("species_pooling / species_groups consumed_by refs land on their column"); the shared `R-CMD-check` green. The wrong line number fails CI on the pull request.
- Revert commit: the CSV and README restored to `4ad78f36`; its run is recorded below.
- Revert run 50588921808: `source-tests` green (14.8 min), the shared `R-CMD-check` green. The proof is complete: a wrong `R/` line number fails `source-tests` alone (run 50587799141) and passes when taken out.

## Phase 2/4 and /code-check, 2026-12-20
- Rounds 1 (Clean), 2 (four fragile findings: the skip-reason regex missed four real source-tree skip reasons, so the guard was rebuilt as an allowlist; CLAUDE.md overstated it; concurrency noted and kept as decided), 3 (Clean: all 483 skip calls in `tests/testthat/` enumerated against the allowlist).
- Allowlist run 50589395367: `source-tests` green in 15.9 min, 1784 tests, 278 skips all on the list; the shared check green.
- Header comment carries the minutes (13.0 to 15.9 over four runs).
