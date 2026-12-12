# Progress — Backlog move 36: Two data-raw scripts made safe to re-run (#600)

## Session 2026-12-11

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `600-backlog-move-36-two-data-raw-scripts-mad` off origin/main
- Scaffolded PWF baseline from issue #600 with the drafted phases
- Next: parked 2026-12-11; paste the block under ### Resume into a fresh session

## Phase 1, 2026-12-11

- Resumed in `link-600`; nothing had moved on main since the park, the issue holds no gate answers, no open decisions
- `members_check.sh --batch 47`: `FREE #591`
- Parse test red (one `makeCluster` hit, no `port`), then green with `port = .lnk_free_port()`
- Live run against a held loopback port: old fails `2 of 2 workers failed to connect`, new starts two workers. Database did not answer, so `start_cluster()` itself was not run on the new side (`findings.md`)
- Commit: "Variants pool starts on a port nothing else holds (#591)"
- Next: Phase 2 (#596)

## Phase 2, 2026-12-11

- `members_check.sh --batch 48`: `FREE #596`
- Refusal test red (no `--out=<dir> is required`; failures, not skips), then green with `--out` read before `load_all()`; header's usage and the "by default it writes into #307's directory" parenthetical updated
- Real run into a scratch directory not done: database did not answer; retry at Phase 3
- Commit: "width-to-MAD script requires --out (#596)"
- Next: Phase 3

## Phase 3, 2026-12-11

- Four test files: 0 failed, 0 errors; skips are all database skips (findings.md)
- NEWS bullet under `# link (development version)`
- Real run of the width-to-MAD script still not done: database down at 17:28 UTC

## Code check, 2026-12-11

- `/code-check branch`, three rounds, no `review-round*` round found a defect inside a previous fix: round 1 Clean (22 s); round 2 Clean (15 mutants of the two guards killed, callers checked); round 3 one fragile finding, NEWS said "the new call starts both workers" where only the `makeCluster()` call ran, not the branch's `start_cluster()`: reworded, with the "Not run" line naming it
- No fourth round: the one finding sat in the original NEWS text, not in a fix; every NEWS sentence was checked by hand against `findings.md` afterwards

### Resume

```
Continue link#600 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `600-backlog-move-36-two-data-raw-scripts-mad`,
parked 2026-12-11 by `/planning-init link#600 park review`, branched from origin/main at 7887c42.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[600-backlog-move-36-two-data-raw-scripts-mad]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-600 600-backlog-move-36-two-data-raw-scripts-mad and cd there
git checkout 600-backlog-move-36-two-data-raw-scripts-mad   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 7887c42911fbfb728ccaff80a5aec416fcefac49 origin/main -- tests/testthat/test-driver_config.R tests/testthat/test-lnk_publish.R tests/testthat/test-lnk_presence.R   # plan files that moved on main since the park
git diff --name-only 7887c42911fbfb728ccaff80a5aec416fcefac49 origin/main -- tests/testthat/test-lnk_wsg_downstream_check.R tests/testthat/setup.R data-raw/habitat_variants_build.R   # plan files that moved on main since the park
git diff --name-only 7887c42911fbfb728ccaff80a5aec416fcefac49 origin/main -- data-raw/query_width_mad_equivalent.R data-raw/pretest.R data-raw/logs/habitat_thresholds_307 R/lnk_publish.R DESCRIPTION   # plan files that moved on main since the park
git diff --name-only 7887c42911fbfb728ccaff80a5aec416fcefac49 origin/main -- NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/600 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-11 or later (UTC) holds my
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
