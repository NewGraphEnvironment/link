# Progress — Review map tiles: PMTiles of the habitat review set, with each segment's grade and what its rule is (#694)

## Session 2026-12-28

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `694-review-map-tiles-pmtiles-of-the-habitat` off origin/main
- Scaffolded PWF baseline from issue #694 with the drafted phases
- Next: parked 2026-12-28; paste the block under ## Session 2026-12-28, the build

- Resumed: nothing had moved on main since the park, and no decision was open.
- Phases 1 to 3 written and tested: contract, features, build, read-back, publish and its driver. A trial build of the published set: 199,189 features, 65.8 MB, 34 s.
- `proof.R` and `altered.R` drafted against the trial tiles: 18 of 18 checks pass, and the altered copy fails the three it should.
- Full suite in four shards: 1,890 tests, none failing. Lint: nothing in the new R file or driver. `check_pkgdown()` clean.

- `/code-check branch` round 1 (`review-round1.md`): four fragile findings, none a bug. Fixed: PUBLISH takes only an `s3://` set and compares its `recipe_id` too; neither output is built or published over the other's receipt; the contract says a segment *can* first appear at its band's zoom, and only the top zoom holds all. `tiles_habitat_v2.yaml` has the older sentence and is fingerprinted, so it is left.
- `page.html`, `screens.R` and `run.sh` written and tried on the trial tiles through a local range server: 4 screens, every segment read equal to the set. RUNBOOK section drafted in place. None reviewed yet: they go into round 2's diff.
- Then: rounds 2 and 3 at least, build from a clean commit, prove, publish, screens on the published file, evidence README, CLAUDE.md block, one more round over those, verdict, archive, PR.

- Round 2 (`review-round2.md`): round 1's fixes hold. One bug, in `run.sh`'s log filter (an empty alternative the system grep refuses), and one overstated sentence; both fixed. No finding so far was inside a fix. Round 3 next, then the build.

- Round 3 (`review-round3.md`): clean, with `run.sh build` and `prove` run as committed from a throwaway clone. Phases 1 to 3 are done. Next: the build the receipt records, the proof, PUBLISH, the screens.

- Phase 4: built from `04795ae8` with a clean tree, proved (18 of 18; the altered set fails its three), published, read back, 403 unsigned. Phase 5: four screens on the published file, 20,121 segments read, all equal; screenshots sent to the owner. Phase 6: README, RUNBOOK, CLAUDE.md. Next: round 4 over those, the verdict, the full suite, archive, PR.

- Round 4 (`review-round4.md`), over the docs: two wrong sentences, neither inside an earlier fix. The proof's distances are Web Mercator metres, not ground metres, and not every species and stage has grade columns. Fixed in the README, CLAUDE.md, findings and the proof's own messages, and the proof run again on the published build's files. Round 5 over these.

- Round 5 (`review-round5.md`): three wrong sentences, one of them inside round 4's fix (coho rearing has no grade column). The count is cut rather than worded a third time, the layout's reason is what holds for the contract's columns, and the help page says what the README does. Only an enumeration can end the loop now: round 6 gives a verdict on every sentence the branch wrote outside `planning/`, listed by script.

- Round 6 (`review-round6.md`), an enumeration: 299 sentences, 251 hold, 42 are not claims, 6 are false in four findings, none inside a round 5 fix. The sentence on R's parser is cut to what was measured; the contract's example column, a usage line and a test comment are corrected. The contract's bytes are in the receipt, so the tiles are built, proved and published again.

- Built, proved and published again from `ecd40276`: the tiles and `keys.json` have the bytes of the first publish, the receipt is new, 403 unsigned, and the four screens are the same pictures.

- Round 7 (`review-round7.md`), over what changed since round 6: clean. Full suite at `d101d3ff`: 1,891 tests in 111 files, 0 failed, 12 skipped; the review files' tests again at `ecd40276`. Next: archive, PR.

### Resume into a fresh session

### Resume

```
Continue link#694 from its parked PWF baseline. In your checkout of link (its origin names link), branch `694-review-map-tiles-pmtiles-of-the-habitat`,
parked 2026-12-28 by `/planning-init link#694 park review`, branched from origin/main at 9739112.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[694-review-map-tiles-pmtiles-of-the-habitat]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-694 694-review-map-tiles-pmtiles-of-the-habitat and cd there
git checkout 694-review-map-tiles-pmtiles-of-the-habitat   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 9739112a65bc217fd6670909366ab4e1334cc56c origin/main -- inst/extdata/review_tiles_v1.yaml inst/extdata/review_segment_v1.yaml inst/extdata/tiles_habitat_v2.yaml   # plan files that moved on main since the park
git diff --name-only 9739112a65bc217fd6670909366ab4e1334cc56c origin/main -- inst/extdata/tiles_habitat_diff_v1.yaml R/lnk_review_tiles.R R/lnk_review_build.R R/lnk_tiles_build.R R/lnk_publish.R   # plan files that moved on main since the park
git diff --name-only 9739112a65bc217fd6670909366ab4e1334cc56c origin/main -- R/lnk_catalog.R R/lnk_stamp.R tests/testthat/test-lnk_review_tiles.R tests/testthat/helper-review.R   # plan files that moved on main since the park
git diff --name-only 9739112a65bc217fd6670909366ab4e1334cc56c origin/main -- tests/testthat/helper-publish.R tests/testthat/test-lnk_review_build.R tests/testthat/test-lnk_tiles_build.R   # plan files that moved on main since the park
git diff --name-only 9739112a65bc217fd6670909366ab4e1334cc56c origin/main -- tests/testthat/test-pretest.R data-raw/pretest_inputs.csv data-raw/habitat_review_tiles_publish.R   # plan files that moved on main since the park
git diff --name-only 9739112a65bc217fd6670909366ab4e1334cc56c origin/main -- data-raw/habitat_review_publish.R data-raw/habitat_publish.R data-raw/logs/review_segment_332   # plan files that moved on main since the park
git diff --name-only 9739112a65bc217fd6670909366ab4e1334cc56c origin/main -- data-raw/logs/review_tiles_694 .github/workflows/R-CMD-check.yaml DESCRIPTION NAMESPACE RUNBOOK.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-694.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/694 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-28 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-28 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #694 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:694-review-map-tiles-pmtiles-of-the-habitat&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:694-review-map-tiles-pmtiles-of-the-habitat&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:694-review-map-tiles-pmtiles-of-the-habitat&state=open' --jq '.[0].number')" --jq .mergeable_state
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
