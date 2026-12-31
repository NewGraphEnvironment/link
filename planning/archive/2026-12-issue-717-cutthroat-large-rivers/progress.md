# Progress — Say what fish records show for westslope cutthroat and bull trout on the review map's large rivers, and decide cutthroat's 40 m³/s (#717)

## Session 2026-12-30

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `717-say-what-fish-records-show-for-westslope` off origin/main
- Scaffolded PWF baseline from issue #717 with the drafted phases
- Next: parked 2026-12-30; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#717 from its parked PWF baseline. In your checkout of link (its origin names link), branch `717-say-what-fish-records-show-for-westslope`,
parked 2026-12-30 by `/planning-init link#717 park review`, branched from origin/main at d77b295.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[717-say-what-fish-records-show-for-westslope]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-717 717-say-what-fish-records-show-for-westslope and cd there
git checkout 717-say-what-fish-records-show-for-westslope   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only d77b29577d8355f666deaab588008327df1a000a origin/main -- inst/extdata/review_tiles_v1.yaml inst/extdata/review_segment_v1.yaml tests/testthat/test-lnk_review_tiles.R   # plan files that moved on main since the park
git diff --name-only d77b29577d8355f666deaab588008327df1a000a origin/main -- tests/testthat/test-lnk_review_build.R tests/testthat/test-lnk_config.R tests/testthat/test-thresholds_knowledge_fill.R   # plan files that moved on main since the park
git diff --name-only d77b29577d8355f666deaab588008327df1a000a origin/main -- data-raw/thresholds_knowledge_fill.R inst/extdata/configs/default/parameters_habitat_thresholds.csv   # plan files that moved on main since the park
git diff --name-only d77b29577d8355f666deaab588008327df1a000a origin/main -- inst/extdata/configs/default/config.yaml inst/extdata/configs/default/README.md inst/extdata/configs/default_mad/README.md   # plan files that moved on main since the park
git diff --name-only d77b29577d8355f666deaab588008327df1a000a origin/main -- inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv inst/extdata/configs/default_tuned/config.yaml   # plan files that moved on main since the park
git diff --name-only d77b29577d8355f666deaab588008327df1a000a origin/main -- inst/extdata/configs/default_tuned/README.md inst/extdata/configs/default_tuned_review/parameters_habitat_thresholds.csv   # plan files that moved on main since the park
git diff --name-only d77b29577d8355f666deaab588008327df1a000a origin/main -- inst/extdata/configs/default_tuned_review/config.yaml inst/extdata/configs/default_tuned_review/README.md   # plan files that moved on main since the park
git diff --name-only d77b29577d8355f666deaab588008327df1a000a origin/main -- research/habitat_thresholds.md research/habitat_discharge_models.md RUNBOOK.md NEWS.md R/lnk_review_tiles.R   # plan files that moved on main since the park
git diff --name-only d77b29577d8355f666deaab588008327df1a000a origin/main -- data-raw/habitat_review_tiles_publish.R   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-717.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/717 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-30 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-30 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #717 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:717-say-what-fish-records-show-for-westslope&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:717-say-what-fish-records-show-for-westslope&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:717-say-what-fish-records-show-for-westslope&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2026-12-31 (UTC): resumed

- Merged origin/main (0.128.0, #712 in). Moved since the park: `default`'s thresholds, manifest and README, `test-lnk_config.R`, `research/habitat_thresholds.md`, `RUNBOOK.md`, `NEWS.md`, all #712's; no phase changes. `habitat_thresholds.md` is now 1 word under its limit, not 13
- Decision 1 answered (c) on the issue; recorded
- Phase 1: both contracts say what the records show; the new assertions failed on the old words (3 in each file) and pass on the new. Every fact in the issue's sentences read against the merged write-up
- Phase 2, option (c): the cell opened in `default`, the fill script and its tests changed, both tuned files written again, the record in `research/habitat_baselines.md`. The new test failed on the old script (the blocker the Plan review named). `research/habitat_validation.md` and `habitat_discharge.md` also stated the caps, which the plan had not listed
- A wrong turn: the first draft said the 896.2 km was the most the change can add. It is the most *large river* it can add; a new reach can connect a smaller stream to spawning
- Phase 3: `NEWS.md` and the issue's body
- Whole test suite, 118 files, six at a time: 11,186 passed, 1 failed, 5 skipped. The failure is `test-study_area_legs.R`'s timing bound (0.37 s late under load; no file of this branch); alone it passes, 76 of 76
- `/code-check branch` round 1: 3 findings, all in prose (the Elk is unregulated in the write-up's sense, not undammed; the 14 groups are one build of 2026-12-29; the km counts lines with a flow of their own), all fixed
- `/code-check branch` round 2: 1 finding (`research/default_vs_bcfishpass.md` lists `default`'s departures and lacked this one), fixed; it touched nothing round 1 changed. Its checklist folder was incomplete, because the prep script was cut off by a pipe into `head`; it read the index from round 1's copy
- `/code-check branch` round 3: 3 findings in prose (a test comment's false reason; two lists of `default`'s changed cells that lacked chinook's near-river pair, older than this branch; "WCT's row equalled the CO row"), fixed. None sat inside an earlier round's fix. It listed every passage the branch wrote, with a verdict each; the rest hold
- `/code-check branch` round 4: 1 finding, "no fish record set" cutthroat's limit in six places, where the write-up says only that its basis is not known. One of the six was in text round 2's fix added, so the review now ends by enumeration. Fixed in the six and in the issue's body
- `/code-check branch` round 5, the enumeration: 323 new or changed sentences and code lines, each checked against its source; 314 hold, 8 carry no claim, 1 failed (a test comment, fixed). The review ends there
- Verdict written. Next: `/planning-archive`, `/gh-pr-push` (`Bump: minor`, `Closes #717`), then the checks
