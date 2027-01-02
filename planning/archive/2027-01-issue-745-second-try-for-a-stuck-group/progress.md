# Progress — Try a watershed group once more when a stuck statement is cancelled at the bound (#745)

## Session 2027-01-02

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `745-try-a-watershed-group-once-more-when-a-s` off origin/main
- Scaffolded PWF baseline from issue #745 with the drafted phases
- Next: parked 2027-01-02; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#745 from its parked PWF baseline. In your checkout of link (its origin names link), branch `745-try-a-watershed-group-once-more-when-a-s`,
parked 2027-01-02 by `/planning-init link#745 park review`, branched from origin/main at b9bcb58.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[745-try-a-watershed-group-once-more-when-a-s]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-745 745-try-a-watershed-group-once-more-when-a-s and cd there
git checkout 745-try-a-watershed-group-once-more-when-a-s   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only b9bcb58b65776bc05d8ef1a40c1619ada6bb855f origin/main -- data-raw/wsg_run_one.R data-raw/study_area_run.sh data-raw/study_area_remote.sh data-raw/study_area_finish.sh   # plan files that moved on main since the park
git diff --name-only b9bcb58b65776bc05d8ef1a40c1619ada6bb855f origin/main -- data-raw/study_area_hosts.sh data-raw/study_area_recompute.sh data-raw/study_area_lines.sh data-raw/study_area_verify.sql   # plan files that moved on main since the park
git diff --name-only b9bcb58b65776bc05d8ef1a40c1619ada6bb855f origin/main -- data-raw/state_clean.sh data-raw/pretest.R data-raw/pretest_inputs.csv data-raw/pretest_run.sh data-raw/wsg_stall_sample.R   # plan files that moved on main since the park
git diff --name-only b9bcb58b65776bc05d8ef1a40c1619ada6bb855f origin/main -- data-raw/host_speeds_calibrate.R data-raw/streams_parent.R data-raw/README.md R/lnk_persist_write.R R/lnk_pipeline_run.R   # plan files that moved on main since the park
git diff --name-only b9bcb58b65776bc05d8ef1a40c1619ada6bb855f origin/main -- R/utils.R RUNBOOK.md NEWS.md tests/testthat/test-lnk_pipeline_prepare.R tests/testthat/test-study_area_finish.R   # plan files that moved on main since the park
git diff --name-only b9bcb58b65776bc05d8ef1a40c1619ada6bb855f origin/main -- tests/testthat/test-study_area_remote.R tests/testthat/test-study_area_recompute.R tests/testthat/test-pretest.R   # plan files that moved on main since the park
git diff --name-only b9bcb58b65776bc05d8ef1a40c1619ada6bb855f origin/main -- tests/testthat/test-state_clean.R tests/testthat/setup.R   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-745.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/745 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2027-01-02 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2027-01-02 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #745 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:745-try-a-watershed-group-once-more-when-a-s&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:745-try-a-watershed-group-once-more-when-a-s&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:745-try-a-watershed-group-once-more-when-a-s&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2027-01-02, resumed

- Resume checks passed: nothing the plan names moved on origin/main, no open decision, no answer subsection in the issue
- Another build is running on the local database, so every test run in Phases 1 to 3 goes through a sandbox that refuses
  all outbound connections (checked: a connection to the local database is refused, on both addresses). Tests that need the database skip there
  and wait for Phase 4's window
- Phase 1 done. All ten tests in `test-wsg_run_try.R` failed before the code, and two in `test-study_area_remote.R`.
  They caught one slip on the way: the try number was read lazily, so a bad one passed when no hook was set
- Phase 2 done: one loop, `data-raw/wsg_run_bucket.sh`, sourced by the dispatcher's leg and run by remote legs. Its
  tests run under bash 5 and macOS's 3.2. Defects put back and seen to fail: a retry with no limit, a retry for any
  failure, an empty `--head=` read as no guard, a non-zero end, 75 for every error, the end marker after a failed
  script; the loop as a process of its own is a standing arm of the kill test
- The no-limit defect at first looped for ever instead of failing. The stub now stops being stuck after six calls
- `test-wsg_run_bucket.R` runs outside the sandbox: it reads `ps`, which the sandbox refuses, and uses no database
- Phase 3 done but for one pin. The report's tests read logs the real loop wrote, and the `--skip` test runs the
  calibrator's own two lines. The `run_stalls` pin is shown to fail on a copy that forgets the first try's rows. The
  `recompute_landed` pin is written and needs the database: its box stays open until Phase 4's window

### State at 2027-01-02 18:00 UTC

- Commits: Phase 1 `4b0fe938`, Phase 2 `0b6a1601`, Phase 3 `4372b0b5` and `bdb52353`; review fixes `c3d09bc4`, `f26b7690`, `79a5a900`
- `/code-check branch`: three rounds run (`review-round1.md` to `review-round3.md`). Rounds 2 and 3 found defects inside
  earlier fixes, so the loop ends by enumeration. Round 3 listed 97 claims (11 false, fixed since) and 22 log readers (all
  sound). **Still to run: round 4**, after Phase 4 is committed, over round 3's fixes and the evidence. Then the verdict
  block (ENDED=enumeration, INSIDE=yes)
- Whole suite with no database, three files at a time: 93 of 119 files ended before the 25 minute limit. No failure; the 5
  errors are parallel's own local sockets, which the sandbox refuses too. The other 26 files wait for Phase 4, where
  the suite runs without the sandbox
- **Phase 4 waits for a comment on #502** saying the database is free. Asked for there on 2027-01-02; that session gives
  the gap after the parent build's checks and proof, and holds its publish until a comment says this proof is done. Do
  not start without that comment

Phase 4, in order, from this checkout, after a comment on #502 that it has started:

1. `bash data-raw/logs/statement_retry_745/driver_proof.sh NBNK:1 data-raw/logs/statement_retry_745/driver_first_try.out`
   (wants `exit 0`), then the same with `NBNK` and `driver_both_tries.out` (wants `exit 1`)
2. `Rscript data-raw/logs/statement_retry_745/persist_proof.R | tee data-raw/logs/statement_retry_745/persist_proof.out`
   (wants `PERSIST PROOF PASSED`), then `study_area_verify.sql` with `-v schema=fresh_745` and the run_uid it wrote
3. The whole suite, files in parallel, and the `recompute_landed` pin broken once on a copy
4. Copy the two runs' small files from `data-raw/logs/study_area_run/` into the evidence folder, redact home paths and
   host names, write its README; drop `fresh_745`, `working_nbnk` and `working_euch`; comment on #502 that it is free

### Phase 4, 2027-01-02, 19:31 to 20:15 UTC

- All three proofs passed on real groups; what each showed and its files are in
  `data-raw/logs/statement_retry_745/README.md`
- The driver proof failed once before it ran: `--pretest-note` is recorded in the schema, so the scratch schema has to
  exist first. `driver_proof.sh` creates it now. The persist proof refused once: its check for another build matched a
  process whose command line only named these scripts. Both scripts leave such a process out now
- `study_area_verify.sql` refused both runs at first, rightly: the persist proof had rebuilt EUCH without recomputing
  it. After `wsg_recompute_one.R` on EUCH, which settled the 24 segments it had named, both runs pass
- The whole suite against the database, six files at a time, 8 minutes: 120 files, 2,060 tests, 0 failed, 0 errors,
  5 skipped, 11,832 passed
- The `recompute_landed` pin failed when an open row counted, and passed when any older closed row counted, so it did
  not test "newest". A third row, open again, was added; the pin now fails on both breaks and passes on the code as is.
  That was run in a throwaway worktree at the same commit, because the suite was reading this one
- `fresh_745` dropped; #502 told the database is free
- Review round 4, the enumeration over what changed since round 3: 85 sentences, numbers, boxes and code lines walked,
  and every added file for private text. Four findings, all in prose, three of them in round 3's own fixes; fixed
