# Progress — Backlog sweep 2026-12-15 (#625)

## Session 2026-12-15

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `625-backlog-sweep-2026-12-15` off origin/main
- Scaffolded PWF baseline from issue #625 with the drafted phases
- Ran `/backlog-sweep` steps 0 to 4: 30 open issues frozen, one unplaced (#623), drafted move 42 / batch 56
- Next: parked 2026-12-15; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#625 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `625-backlog-sweep-2026-12-15`,
parked 2026-12-15 by `/planning-init link#625 park review`, branched from origin/main at 98975d2.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[625-backlog-sweep-2026-12-15]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-625 625-backlog-sweep-2026-12-15 and cd there
git checkout 625-backlog-sweep-2026-12-15   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- planning/backlog.md research/upstream_input_provenance.md research/README.md R/lnk_stamp.R R/lnk_log.R R/lnk_artifact.R   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- R/lnk_preflight_vintage.R data-raw/snapshot_bcfp.sh data-raw/snapshot_bcfp_lib.sh data-raw/artifact_record.R   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- data-raw/fwapg_load_capture.sh   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/625 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-15 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-15 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #625 outside a code span (add it with
gh pr edit if not), wait for the PR's checks in one foreground Bash call with a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-12-15 (build)
- Resumed in worktree link-625; nothing on the plan's files moved on main since the park; #625 holds no answered decisions, and the plan had none open
- Step 5 re-list: no frozen issue closed; #626 (filed after the report) left for the next pass, named on the `**Verified:**` line
- Wrote the four edits; coverage 30/30 (#625 exempt); scan clean on `planning/backlog.md` and the umbrella draft
- Filed move 42's umbrella, #627; tick check clean; lanes: move 42 `FREE` with every open move, no new `CLASH`; models in the rubric; no PR-waits
- Commits: the pass (`Backlog pass: 1 move, 1 batch, 0 closures`)
- Next: `/code-check branch`, archive, PR

## Code-check, 2026-12-15
- `/code-check branch`, six rounds: 1 and 2 clean; 3 found batch 56's (g) comparing only each fork's default branch; 4 found the fix's "branch the builds check out" true for fwapg only (inside a fix); 5, an enumeration of 50 claims, found the cut's `fwapg_sha` sentence true for the driver's route only; 6, an enumeration of 74 claims, found none false and one plan row recording an owed step as done (reworded)
- (g) cut to the measured fork compares; same text in #627's body
- Commits: 2f86887b, 925a0e19, 112789cb, and this round's
