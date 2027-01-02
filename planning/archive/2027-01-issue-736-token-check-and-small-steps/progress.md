# Progress — Backlog move 56 (#736)

## Session 2027-01-01

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `736-backlog-move-56-the-driver-s-token-check` off origin/main
- Scaffolded PWF baseline from issue #736 with the drafted phases
- Next: parked 2027-01-01; paste the block under ### Resume into a fresh session

- 2027-01-01 18:45 UTC, resumed on the same machine. `main` moved by two description pull requests (#738, #739): in the plan's files only words changed (`RUNBOOK.md`, one comment in `data-raw/study_area_hosts.sh`, `CLAUDE.md`'s synced part), so the plan stands. Owner's answer to the one open decision recorded: (b)

- Phases 1 to 4 built, 2027-01-01: `7c2cda2c` (token), `6d11ae60` (research), `eef6167d` (small steps, export table, view join, hook), `38f3e23a` (parity test), `89121d80` (NEWS, view proof). Left: tick #725's boxes; `/code-check branch` (round 1 spawned 19:34 UTC, findings in `review-round1.md`); Phase 5
- Phase 5 so far, on another machine, a detached worktree and a scratch library of its own: the export, downstream, scenario and load tests pass against a database (73 tests, 458 expectations, none skipped); the view proof is in `data-raw/logs/build_species_views_725/`; the load proof is running there. Not yet: the full suite at the final commit, then the pull request
- Move 17's `default` run is using this machine's database, so nothing here may open it

- Code review: round 1 (6 findings, fixed in `6df9e92e`); round 2 (4 findings, `review-round2.md`), some inside round 1's fixes, so the loop ends only by an enumeration. Next: fix round 2, round 3, then enumerate; then tick #725's boxes, the full suite elsewhere at the final commit, archive, pull request

- 2027-01-01, later: the review ran five rounds (`6df9e92e`, `59d7951c`, `32d61b51`, `a0fc3b78`, `f443a9fa`, `64de8f28`) and ended by enumeration; the full suite ran elsewhere and found four moved line references, fixed in `64de8f28`. Left: archive, pull request, its checks

### Resume

```
Continue link#736 from its parked PWF baseline. In your checkout of link (its origin names link), branch `736-backlog-move-56-the-driver-s-token-check`,
parked 2027-01-01 by `/planning-init link#736 park review`, branched from origin/main at 60736a3.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[736-backlog-move-56-the-driver-s-token-check]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-736 736-backlog-move-56-the-driver-s-token-check and cd there
git checkout 736-backlog-move-56-the-driver-s-token-check   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 60736a3a697ed55418be5a7707926bc3a891e2aa origin/main -- data-raw/study_area_run.sh data-raw/study_area_hosts.sh data-raw/recompute_parity.sh tests/testthat/test-study_area_hosts.R   # plan files that moved on main since the park
git diff --name-only 60736a3a697ed55418be5a7707926bc3a891e2aa origin/main -- tests/testthat/helper-study_area_hosts.R tests/testthat/test-recompute_parity.R research/observation_breaks.md   # plan files that moved on main since the park
git diff --name-only 60736a3a697ed55418be5a7707926bc3a891e2aa origin/main -- research/known_suspected_km.md research/README.md research/habitat_scoring.md R/lnk_pipeline_break.R   # plan files that moved on main since the park
git diff --name-only 60736a3a697ed55418be5a7707926bc3a891e2aa origin/main -- R/lnk_observation_records.R R/lnk_pipeline_access.R R/lnk_rollup_wsg.R R/lnk_config.R R/lnk_mapping_code_rules.R   # plan files that moved on main since the park
git diff --name-only 60736a3a697ed55418be5a7707926bc3a891e2aa origin/main -- tests/testthat/test-lnk_config.R man/lnk_config.Rd .claude/release_hook data-raw/vocabulary_version_fill.R   # plan files that moved on main since the park
git diff --name-only 60736a3a697ed55418be5a7707926bc3a891e2aa origin/main -- inst/extdata/vocabulary.csv data-raw/habitat_variants_score.R data-raw/build_species_views.R   # plan files that moved on main since the park
git diff --name-only 60736a3a697ed55418be5a7707926bc3a891e2aa origin/main -- data-raw/maps/_lnk_map_compare.R data-raw/source_tests_run.R RUNBOOK.md CLAUDE.md NEWS.md R/lnk_export_groups.R   # plan files that moved on main since the park
git diff --name-only 60736a3a697ed55418be5a7707926bc3a891e2aa origin/main -- R/lnk_downstream.R data-raw/habitat_publish.R R/lnk_scenario_export.R tests/testthat/test-lnk_export_groups.R   # plan files that moved on main since the park
git diff --name-only 60736a3a697ed55418be5a7707926bc3a891e2aa origin/main -- tests/testthat/test-lnk_downstream.R tests/testthat/helper-export.R man/lnk_scenario_export.Rd man/lnk_downstream_files.Rd   # plan files that moved on main since the park
git diff --name-only 60736a3a697ed55418be5a7707926bc3a891e2aa origin/main -- man/lnk_downstream_load.Rd   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-736.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Where findings.md holds a "## Frozen set" the plan is a backlog sweep: its waits rest on
other moves' branches and pull requests, so the re-read at the sweep's step 5 decides
whether they stand, not the diff lines above.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/736 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2027-01-01 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2027-01-01 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
The lines of an "### Open at park, " subsection that repeat the plan's open decisions,
or say none was left open, are the questions as I was asked them, never an answer.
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
hand. After /gh-pr-push, check the PR body says Closes #736 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:736-backlog-move-56-the-driver-s-token-check&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:736-backlog-move-56-the-driver-s-token-check&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:736-backlog-move-56-the-driver-s-token-check&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/link/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/link/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/link/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: read why. Look in the workflow files at the PR's
head for a pull_request trigger whose branches: and paths: filters reach this PR, and in the
head commit's message for a tag that skips CI. No such trigger, or such a tag: say so in your
last message and do not wait. A trigger that reaches it and no tag: the checks are late, so
wait for them. Where you cannot tell: say in your last
message that no check had started by then, and do not wait; the merge reads the checks
again. With any count above 0, or checks that are late, wait in foreground Bash calls whose timeout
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
