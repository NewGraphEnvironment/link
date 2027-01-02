# Progress — Backlog sweep 2027-01-02 (#746)

## Session 2027-01-02

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `746-backlog-sweep-2027-01-02` off origin/main
- Scaffolded PWF baseline from issue #746 with the drafted phases
- Next: parked 2027-01-02; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#746 from its parked PWF baseline. In your checkout of link (its origin names link), branch `746-backlog-sweep-2027-01-02`,
parked 2027-01-02 by `/planning-init link#746 park review`, branched from origin/main at b9bcb58.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[746-backlog-sweep-2027-01-02]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-746 746-backlog-sweep-2027-01-02 and cd there
git checkout 746-backlog-sweep-2027-01-02   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only b9bcb58b65776bc05d8ef1a40c1619ada6bb855f origin/main -- planning/backlog.md DESCRIPTION RUNBOOK.md R/lnk_preflight_fresh.R R/lnk_pipeline_prepare.R R/lnk_gradient_parent.R   # plan files that moved on main since the park
git diff --name-only b9bcb58b65776bc05d8ef1a40c1619ada6bb855f origin/main -- inst/extdata/vocabulary.csv inst/extdata/configs/dictionary_parameters_fresh.csv   # plan files that moved on main since the park
git diff --name-only b9bcb58b65776bc05d8ef1a40c1619ada6bb855f origin/main -- inst/extdata/configs/default_parent/README.md tests/testthat/test-lnk_pipeline_prepare.R   # plan files that moved on main since the park
git diff --name-only b9bcb58b65776bc05d8ef1a40c1619ada6bb855f origin/main -- tests/testthat/test-lnk_vocabulary.R data-raw/barriers_seed.R data-raw/study_area_run.sh data-raw/study_area_hosts.sh   # plan files that moved on main since the park
git diff --name-only b9bcb58b65776bc05d8ef1a40c1619ada6bb855f origin/main -- data-raw/schema_consolidate.R data-raw/snapshot_bcfp.sh data-raw/pretest.R data-raw/pretest_inputs.csv   # plan files that moved on main since the park
git diff --name-only b9bcb58b65776bc05d8ef1a40c1619ada6bb855f origin/main -- research/species_paused.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-746.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/746 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #746 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:746-backlog-sweep-2027-01-02&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:746-backlog-sweep-2027-01-02&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:746-backlog-sweep-2027-01-02&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Build, 2027-01-02

- Resumed at 16:26 UTC: none of the plan's files moved on `main` since the park, the issue holds no answers, and the plan has no open decisions.
- The go's re-read found nothing closed, new, edited, claimed or merged; the 26 frozen issues are all placed.
- Filed: #747 (move 57), #748 (move 58), #749 (the research issue, for the next pass to place).
- Bodies of #744 and #743 edited as `findings.md` lists. #744 also says that a fresh release holding either open fault goes to the owner first, as batch 81 does.
- Two headings and one paragraph of the file said what those two bodies lacked. They were reworded once the bodies were edited, and the umbrella bodies written again from the file.
- Review: three rounds, one or two findings each. Round 1: a count of stale dictionary rows that was too narrow, and a research file missing from batch 83's list. Round 2, inside round 1's fix: two `config.yaml` files missing from the same list, whose correction moves a hash. Round 3, an enumeration: a line reference batch 81 repairs and batch 82 would move again.
- The review ended on an enumeration: round 3's 126 files (60, 20 and 46 for batches 81, 82 and 83) and 118 claims, then the 5 kept line references into files the three batches edit, read after round 3. One of the 5 is right today and could be broken, and batch 81 now says when to read it; the other 4 already point elsewhere, in passages that record a past state.
