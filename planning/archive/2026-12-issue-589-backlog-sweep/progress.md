# Progress — Backlog sweep 2026-12-06 (#589)

## Session 2026-12-06

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `589-backlog-sweep-2026-12-06` off origin/main
- Scaffolded PWF baseline from issue #589 with the drafted phases
- Next: parked 2026-12-06; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#589 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `589-backlog-sweep-2026-12-06`,
parked 2026-12-06 by `/planning-init link#589 park review`, branched from origin/main at ea11aec.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[589-backlog-sweep-2026-12-06]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-589 589-backlog-sweep-2026-12-06 and cd there
git checkout 589-backlog-sweep-2026-12-06   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only ea11aec8002493729d8a32c28a8e7e5e0fe1fceb origin/main -- planning/backlog.md inst/extdata/configs/default/parameters_habitat_thresholds.csv   # plan files that moved on main since the park
git diff --name-only ea11aec8002493729d8a32c28a8e7e5e0fe1fceb origin/main -- inst/extdata/configs/default_mad/README.md research/habitat_thresholds.md tests/testthat/test-lnk_config.R   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/589 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-06 or later (UTC) holds my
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

## Build, 2026-12-06 (resumed in the `link-589` worktree)

- Nothing moved on main since the park (ea11aec8); the owner's two answers read from #589's body and recorded
- Step 5: re-list 46 open against 46 frozen, no `GO-CLOSED`, `GO-NEW` or `GO-MERGED`; the seven edits applied; `COVERAGE: all 46 frozen issues placed`
- Step 6: `umbrella_583.md` (keeping #583's `## Decisions` section, which already held the owner's move 33 answers, one for #588) and `umbrella_553.md`; `SCAN: clean`
- Step 7: commented the fold on #583 (flagging that answer 3 there says spawning, #588 changes the rearing floor); edited #583 and #553 bodies and titles; `TICK: every open move ticks cleanly on a copy`; lanes print only the pairs the report named; `members_check.sh` lists #580 and #588 under batch 43; `next` names #583
- `/code-check branch` round 1: three findings, all confirmed and fixed (the KO pending rows are 138, 137 `absent_recorded` plus CARP `present_unsupported`, so CARP is now named beside the 11 undecided groups, in `planning/backlog.md`, #553's gate line and the plan; `default_mad`'s README line is stale, not false, under #583's answer 2; #590, filed at 10:38 UTC after step 5's re-list, is outside the frozen set and left for the next sweep, `GO-NEW`, named here and in the PR body)
- `/code-check branch` rounds 2 and 3: Clean. Round 3 named the mechanism behind round 1 (sentences written from a description of an artifact, at an earlier moment than the sentence) and checked 31 claims against their sources, all holding. Its two notes are left as they are: the **Verified:** line's two knowledge searches do not themselves return the full-network tune (a `full network` search does; the claim is true), and #591, filed after the build commit, touches only `data-raw/habitat_variants_build.R` and waits for the next sweep with #590
