# Progress — Backlog sweep 2026-12-25 (#673)

## Session 2026-12-25

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `673-backlog-sweep-2026-12-25` off origin/main
- Scaffolded PWF baseline from issue #673 with the drafted phases
- Next: parked 2026-12-25; paste the block under ### Resume into a fresh session

## Phase 1, 2026-12-25

- Resumed at e1ba81b6: `origin/main` had not moved, no open decisions, no answers owed. Re-list at the go: 25 open against 25 frozen, none closed or new; PR #672 still open, crate's and fwapg's waits still open.
- Wrote the pass into `planning/backlog.md`; filed the umbrella, #674 (move 51); edited the bodies of #502, #510 and #540.
- Checks: coverage 25/25 placed; tick clean for moves 15, 17, 25 and 51; `lanes` prints only the ordered 17 and 51 clash on `CLAUDE.md`; scan clean on the file and the four bodies.
- Review round 1: one finding, fixed (the presence check's `--out`). Round 2: clean.
- PR #672 merged on 2026-12-25 (0.115.3) and closed #671 while round 2 ran: merged `origin/main`, and moved #671 from `## Singles` to `## Closed and transferred`, as the plan's step 5 says. The report and the append above are as drafted, before that.
- Round 3: clean. The review ended after three rounds, one finding in all, none inside a fix.
- Next: archive, PR

### Resume

```
Continue link#673 from its parked PWF baseline. In your checkout of link (its origin names link), branch `673-backlog-sweep-2026-12-25`,
parked 2026-12-25 by `/planning-init link#673 park review`, branched from origin/main at e1ba81b.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[673-backlog-sweep-2026-12-25]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-673 673-backlog-sweep-2026-12-25 and cd there
git checkout 673-backlog-sweep-2026-12-25   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only e1ba81b6e1c817ca62fbb2b843d82dec3a6f6996 origin/main -- planning/backlog.md inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv   # plan files that moved on main since the park
git diff --name-only e1ba81b6e1c817ca62fbb2b843d82dec3a6f6996 origin/main -- inst/extdata/configs/default/overrides/wsg_species_presence.csv   # plan files that moved on main since the park
git diff --name-only e1ba81b6e1c817ca62fbb2b843d82dec3a6f6996 origin/main -- inst/extdata/configs/default/wsg_species_presence_review.csv inst/extdata/configs/default/config.yaml   # plan files that moved on main since the park
git diff --name-only e1ba81b6e1c817ca62fbb2b843d82dec3a6f6996 origin/main -- inst/extdata/vocabulary.csv inst/extdata/configs/default_mad/README.md inst/extdata/configs/default_minimal_mad/README.md   # plan files that moved on main since the park
git diff --name-only e1ba81b6e1c817ca62fbb2b843d82dec3a6f6996 origin/main -- inst/extdata/configs/default_tuned_xing/README.md tests/testthat/test-lnk_vocabulary.R tests/testthat/test-lnk_log.R   # plan files that moved on main since the park
git diff --name-only e1ba81b6e1c817ca62fbb2b843d82dec3a6f6996 origin/main -- tests/testthat/test-lnk_csv_sync.R data-raw/wsg_species_presence_check.R data-raw/logs/provincial_246/verify_extra.sql   # plan files that moved on main since the park
git diff --name-only e1ba81b6e1c817ca62fbb2b843d82dec3a6f6996 origin/main -- research/species_presence.md research/habitat_thresholds.md .github/workflows/sync-bcfishpass-csvs.yml CLAUDE.md   # plan files that moved on main since the park
git diff --name-only e1ba81b6e1c817ca62fbb2b843d82dec3a6f6996 origin/main -- DESCRIPTION   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-673.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in the shared
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/673 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-25 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-25 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #673 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:673-backlog-sweep-2026-12-25&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:673-backlog-sweep-2026-12-25&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:673-backlog-sweep-2026-12-25&state=open' --jq '.[0].number')" --jq .mergeable_state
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
