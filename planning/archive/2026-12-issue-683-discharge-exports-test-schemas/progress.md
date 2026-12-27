# Progress — Backlog move 52: Filled-discharge exports, test schemas named per run, and remote drops that report failure (#683)

## Session 2026-12-26

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `683-backlog-move-52-filled-discharge-exports` off origin/main
- Scaffolded PWF baseline from issue #683 with the drafted phases
- Next: the plan gate passed; the build goes on in this session

### Resume

```
Continue link#683 from its parked PWF baseline. In your checkout of link (its origin names link), branch `683-backlog-move-52-filled-discharge-exports`,
parked 2026-12-27 by `/planning-init link#683 park review`, branched from origin/main at c12c373.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[683-backlog-move-52-filled-discharge-exports]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-683 683-backlog-move-52-filled-discharge-exports and cd there
git checkout 683-backlog-move-52-filled-discharge-exports   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only c12c37325294cc514ed024756cb44909b12dd751 origin/main -- CLAUDE.md NEWS.md RUNBOOK.md R/lnk_scenario_export.R R/lnk_discharge.R R/lnk_artifact.R data-raw/pretest_inputs.csv   # plan files that moved on main since the park
git diff --name-only c12c37325294cc514ed024756cb44909b12dd751 origin/main -- data-raw/state_clean.sh data-raw/study_area_remote.sh data-raw/snapshot_bcfp.sh tests/testthat/setup.R   # plan files that moved on main since the park
git diff --name-only c12c37325294cc514ed024756cb44909b12dd751 origin/main -- tests/testthat/helper-export.R tests/testthat/helper-fwapg.R tests/testthat/test-lnk_access.R   # plan files that moved on main since the park
git diff --name-only c12c37325294cc514ed024756cb44909b12dd751 origin/main -- tests/testthat/test-lnk_aggregate.R tests/testthat/test-lnk_barrier_overrides.R tests/testthat/test-lnk_discharge.R   # plan files that moved on main since the park
git diff --name-only c12c37325294cc514ed024756cb44909b12dd751 origin/main -- tests/testthat/test-lnk_habitat_gate.R tests/testthat/test-lnk_habitat_validate.R   # plan files that moved on main since the park
git diff --name-only c12c37325294cc514ed024756cb44909b12dd751 origin/main -- tests/testthat/test-lnk_habitat_validate_band.R tests/testthat/test-lnk_load.R tests/testthat/test-lnk_persist_init.R   # plan files that moved on main since the park
git diff --name-only c12c37325294cc514ed024756cb44909b12dd751 origin/main -- tests/testthat/test-lnk_pipeline_break.R tests/testthat/test-lnk_pipeline_prepare.R   # plan files that moved on main since the park
git diff --name-only c12c37325294cc514ed024756cb44909b12dd751 origin/main -- tests/testthat/test-lnk_pipeline_pscis_build.R tests/testthat/test-lnk_points_snap.R   # plan files that moved on main since the park
git diff --name-only c12c37325294cc514ed024756cb44909b12dd751 origin/main -- tests/testthat/test-lnk_scenario_export.R tests/testthat/test-lnk_tiles_build.R tests/testthat/test-lnk_tiles_diff.R   # plan files that moved on main since the park
git diff --name-only c12c37325294cc514ed024756cb44909b12dd751 origin/main -- tests/testthat/test-lnk_working_schemas.R tests/testthat/test-lnk_wsg_downstream_check.R tests/testthat/test-state_clean.R   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-683.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/683 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-27 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-27 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #683 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:683-backlog-move-52-filled-discharge-exports&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:683-backlog-move-52-filled-discharge-exports&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:683-backlog-move-52-filled-discharge-exports&state=open' --jq '.[0].number')" --jq .mergeable_state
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

built on 2026-12-27 by the plan session: PLAN-GATE pass 683-backlog-move-52-filled-discharge-exports base=main sha=c12c37325294cc514ed024756cb44909b12dd751 n=683

## Phase 1 (batch 69, #681)

- Member re-check: #681 free
- A group's filled discharge is staged once per source for all its species; the filled query runs without nested loops
- 36 of 36 species and group rows identical; CHWK 1.3 to 3.0 s a species; ZYMO with statistics that lack it 1.4 to 1.6 s,
  where the old SQL passed 60 s

## Phase 2 (batch 70, #676)

- Member re-check: #676 free
- Baseline at `c12c3732`: 108 files, 8,592 expectations, 0 failures, 10 skips (3 for a database migration, 6 for an
  installed fresh with no recorded commit, 1 for a worktree)
- `local_test_schema()` in the 17 listed files; `skip_if_no_db()` creates nothing
- The refusing test passes on the tree, flags 87 places in those 17 files and `setup.R` as they were, and catches the
  band, validate, `working` and tiles names put back
- Two live suites at once on one database, three workers each: 57 files, 5,242 expectations, 0 failures and 4 skips on
  each side, the baseline's own 4
- Running: the live suite once with its DDL logged, from a detached worktree at `git rev-parse HEAD` of the conversion commit

## Phase 3 (batch 71, #677)

- Member re-check: #677 free
- Script and tests written and passing (69); the original script fails 23 of them, a drop judged by `ssh` 11, and a bare
  `wait` for the reloads 11
- Next: read the logged DDL (last open box of Phase 2), `/code-check branch`, archive, PR

## Code check, round 1 (2026-12-26)

- The whole suite at the tip before it: 109 files, 8,715 expectations, 0 failures, the baseline's 10 skips
- 7 findings, all real, all fixed. The refusing test is rebuilt around one question, whether a value is the same in every
  run, asked wherever a name reaches the database, in place of patterns for `sprintf()` and `DBI::Id()`; it now flags 120
  places in 21 files of the tree as it was before the branch
- `stats_copy.R` measures the temp table with nested loops left on (36.4 and 35.3 s), so the reason for the setting has a file
- `state_clean.sh` refuses a cloud host named by hand whose address cannot be read

## Code check, round 2 (2026-12-26)

- 1 finding, inside round 1's fix: the refusing test passed an output table held in a variable and SQL put together inside
  `sprintf()`. So the loop ends by an enumeration, not by a quiet round
- The enumeration is a test: every name the live tests build for the run is made fixed in turn and must be refused. It
  found three more shapes (an output table by position, names made by `vapply()`, a schema handed to a link function that
  writes), so link's writers are now read from the package and arguments are matched by its own signatures. What it does not
  refuse is listed in the test with the reason: a session's name, a schema that must not exist, one only looked for

## Where the build stands (2026-12-26, 2:35 UTC on the 27th)

- Phases 1 to 3 and review rounds 1 and 2 are done and pushed (`da40ded7`). Round 3, the enumeration round, is running; its
  file is `review-round3.md`
- Next: fix what it finds (and another round if it lands inside a fix), the whole suite at the tip (split over four
  workers; about 8 min), the verdict through `/code-check` step 4b (`ENDED=enumeration`, `INSIDE=yes`),
  `/planning-archive`, `/gh-pr-push` (`Closes #683`, `Bump: patch`), the PR's checks to the end

## Code check, round 3 (2026-12-27 UTC)

- 2 findings, both on lines earlier rounds changed. `state_clean.sh` took a warning printed with exit 0 for a cloud host's
  address: the answer is now read, not the status, and the stub gives the real one. The enumeration test knew only the
  process id and the helper as the run's own sources: random draws, `tempfile()` and the time count too
- The terminal check, made by the reviewer from the server's log of all 57 live test files and from the parsed code: 80
  schema names, 77 in the test's population and refused once fixed, 1 a written exception, 1 the gap above (closed), 1 the
  test's own; no live test writes to any other schema under a fixed name. Every remote step of `state_clean.sh` is in a
  table with what the run says when it fails
- The whole suite at the tip (`719d18a0`): 109 files, 8,827 expectations, 0 failures, the baseline's 10 skips

## Code check, round 4 (2026-12-27 UTC)

- 2 findings, both on lines earlier rounds changed. A schema named by `sample()` alone repeats between runs once any test
  sets a seed, and one does: two runs of those two files side by side failed. The fixture takes its name from the helper,
  and the check counts a random draw as fixed. An empty `--hosts=` or `--cy-workspaces=` is refused
- Enumerations: 13 values `state_clean.sh` takes from an option or a command and uses as a host, schema, table or status,
  the two empty options the only gaps; 108 sources of a per-run name in the live tests, the random draw the only wrong one

## Code check, round 5 (2026-12-27 UTC)

- 1 finding, on a line round 4 changed: a host list spread over lines, or given twice, still left hosts out with exit 0. The
  separate guards are gone; one check judges the whole value of all four list options before anything splits it, and
  refuses a second copy. The test takes the options from the script itself, so a new one is not missed
- Enumerations: 158 calls in 43 files make a schema in live test code, none named by a draw, a clock or a constant alone;
  the 59 files that name a database, each run twice at once with a seed set first: 0 failures, 164 schemas a side, none
  made by both. 6 options, 42 stubbed runs
- The whole suite at `27ca1ec1`: 109 files, 8,945 expectations, 0 failures, the baseline's 10 skips; no schema of the tests'
  left behind

## Code check, round 6 (2026-12-27 UTC)

- 1 finding, inside round 5's fix: the refusing test turned away a fixture that names its schema for the run when it was
  handed a clock or a random draw. It failed loudly and no test has the shape. The rule now follows a draw through base R's
  functions only
- The loop ends on the enumeration, not on a quiet round: the 4 list options of `state_clean.sh` by 12 states (48, all
  right), and the 11 calls in the tests that draw or read a clock (5 in live code, the verdict right on each), run again
  after this last fix. The fix itself had no reviewer after it: its cases and the enumeration test are what check it
