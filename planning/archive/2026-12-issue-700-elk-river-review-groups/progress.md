# Progress — Add the Elk River to the habitat review groups, so westslope cutthroat's tuned rule can be seen beside default (#700)

## Session 2026-12-28

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- The issue gained the tuned rule while this was being drafted; the phases were redrafted from the new body
- Created branch `700-add-the-elk-river-to-the-habitat-review` off origin/main
- Scaffolded PWF baseline from issue #700 with the drafted phases

## Session 2026-12-29 (UTC)

- Resumed from the park; main had moved in `CLAUDE.md`'s synced conventions alone, merged. Decision 1 answered (a) in the issue and recorded
- Phase 1: the review bundle, the fill script's `--underpowered`, both contracts, the defaults, and the build, proof and export scripts. The knowledge repository's large-river count has merged (its `research/large_rivers.md`), so the limit says what it found
- `cuts.R` was run against the live export: it finds run `20261225_090537-5117538f` and 38,402 ELKR segments, and stops because nothing is built yet. `proof.R` was tried on standing builds with BULK in ELKR's place: the parent comparison passes its 12 checks, and the review comparison, given bull trout's rearing as a stand-in gain, fails the checks it should

- Tests: 111 files run one process each, six at once: 9,459 expectations, 0 failed, 11 skipped. No other bundle's hash moves
- **The knowledge half (Phase 4's code) is written** on that repository's branch `review-grades-elk-river`: an underpowered key may draw its published rule, `STAGE=published` passes a group with nothing accessible in either set, 0326's defaults. Its own `/code-check` runs beside this one; its round files are in that branch's `planning/archive/2026-12-issue-301-review-grades-elk-river/`
- `review_set_proof.R` (Phase 5) is written and parses, not run. The tiles need no new proof: #694's reads everything from the set. The last published set is saved outside the checkout
- Code-check round 1, two findings, both fixed:
  - `proof.R --compare=parent` could not fail on a habitat flag in ELKR (some changed segment lies within 10 km of every segment). Now it stops on any accessible flag, and on spawning that differs on an unchanged gradient (sockeye and kokanee aside), and counts rearing by kind without judging it. Tried on BULK and SETN's standing builds: 13 of 13 pass; `--alter=spawn` fails its check. A test on touching segments was measured and dropped: it refuses correct builds (96 coho segments in BULK)
  - the limit on cutthroat spawning named 11 km and left out about 290 km of small streams. **Check the 290 and 11 against `wct_spawning.csv` after the build**
  - and from the other repository's review: cutthroat rearing has no grade because its curve predicts no better than no rule, not because six groups are few
- Code-check round 2, one finding, fixed: the bundle's README said it could go once the rule is `fitted`, but the 40 m³/s maximum would come back unless `WCT` is also opened in the fill script. Not inside a round 1 fix. The reviewer measured the spawning split again: 287 km of small streams and 10.8 km of the Elk River on the 2026-11-03 build
- The other repository's branch: rounds 2 and 3 clean, so its review is done (`a6166ceb`)
- Code-check round 3, one finding, inside round 1's fix: the sentence on cutthroat spawning was wrong again. The known-habitat list draws the Elk River's largest stretch on both sides, and its small streams are about 265 km, not 290. The figures are cut from both contracts, not reworded a third time; `wct_spawning.csv` gives them after the build. The "85 km" beside it is cut for the same reason
- So only an enumeration ends the review: every sentence the branch wrote or changed that states a cause, a quantity or a consequence, each read from what the build draws or the code does
- Code-check round 4, the enumeration: 46 sentences, 26 copies elsewhere and 39 checks, none wrong and none that a correct build would fail. Its one finding is copies Phase 6 did not name, added there. The review ends on it
- Build chain started 2026-12-29 05:10 UTC, from a detached worktree at `ca2a9ba1`, all steps in order. The inputs were read again first: the live export is unmoved, and the observations, modelled crossings, dams, PSCIS and flow table are the versions noted in `findings.md`. A first start at 05:05 stopped in its pre-flight, before any group: fresh had been installed without its commit; the library #690's builds used has it
- `tiles.sh` and `tiles_screens.R` (Phase 5) written while it runs; they and what follows need a review round before the pull request
- Next: the proofs, once the chain ends. `STAGE=known` waits too: another load on the database has stalled builds before

- Build, 05:10 to 06:22 UTC: `tuned` finished its 15 groups in 73 min (run `20261229_051003-66232425`), and `cuts` passed: ELKR's 38,402 segments are the published `default`'s, with the same access for all five species
- `minimal` was refused at 06:23 by the input check: the fish observations have a newer version at their source. The plan's answer is `--preflight-note`, never a reload. The live export's manifest was read again and is unchanged, and the loaded observations are the version `tuned` read. Restarted 06:23:41 at the same commit, `ca2a9ba1`, for `minimal parents seed parent review keep verify`
- Next, once that chain ends: the proofs and their altered copies, then the export

- Chain done 07:34 UTC; all four runs pass `study_area_verify.sql`. Proofs: 18 of 18 and 13 of 13 after one check was corrected (`findings.md`, "Measured on the builds"), each altered copy failing its own
- Published, each read back: the export (07:48), the grades (07:50), the review set (07:52), the tiles (07:54). The five screens were looked at: both sides of cutthroat rearing are told apart, spawning is drawn along the lower Elk River, grayling is empty
- Phase 6 written. Next: review round 5 over everything since `ec5020db`, the suite, the knowledge repository's write-up and pull request, then the archive and this pull request

- Review round 5 (enumeration, 137 members): six findings, all `fragile`, in `review-round5.md`. F1 (the gain check does not read line types, and known habitat is a third source of rearing) is being rebuilt in `proof.R` from every rearing rule fresh compiles for `mad`, plus the known-habitat table, with a new `--alter=edge`. All six are fixed; the proof passes 18 of 18 and its altered copies fail (gain and edge on the gain check and on mapping, elkr and pine on habitat). Next: round 6 over the fix, an enumeration, since F1 is a defect inside an earlier fix; then the verdict (`ROUNDS=6`), archive and pull request
- The knowledge repository's write-up is committed on its branch (`819c643d`); its suite passes; its review round 4 is running

- Review round 6 (enumeration, 66 members): the gain check covers every source of rearing; two findings, both fixed: `--alter=gain` and `--alter=edge` picked one segment, and three sentences were stale. Next: round 7 over that fix, then the verdict

- Review round 7 (enumeration, 38 members): one stale sentence in the plan and in the issue's body, both corrected; no code finding. The review ends there. The grades' pull request is NewGraphEnvironment/knowledge#556. Next: `/planning-archive`, then this pull request

### Resume

```
Continue link#700 from its parked PWF baseline. In your checkout of link (its origin names link), branch `700-add-the-elk-river-to-the-habitat-review`,
parked 2026-12-29 by `/planning-init link#700 park review`, branched from origin/main at 282578b.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[700-add-the-elk-river-to-the-habitat-review]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-700 700-add-the-elk-river-to-the-habitat-review and cd there
git checkout 700-add-the-elk-river-to-the-habitat-review   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 282578b9e4df9b32b9828888445d001252207cab origin/main -- inst/extdata/configs/default_tuned/README.md inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv   # plan files that moved on main since the park
git diff --name-only 282578b9e4df9b32b9828888445d001252207cab origin/main -- inst/extdata/configs/default_tuned_parent/config.yaml inst/extdata/review_segment_v1.yaml inst/extdata/review_tiles_v1.yaml   # plan files that moved on main since the park
git diff --name-only 282578b9e4df9b32b9828888445d001252207cab origin/main -- R/lnk_review_build.R R/lnk_review_tiles.R R/lnk_gradient_parent.R R/lnk_downstream.R data-raw/habitat_review_publish.R   # plan files that moved on main since the park
git diff --name-only 282578b9e4df9b32b9828888445d001252207cab origin/main -- data-raw/habitat_review_tiles_publish.R data-raw/habitat_publish.R data-raw/thresholds_knowledge_fill.R   # plan files that moved on main since the park
git diff --name-only 282578b9e4df9b32b9828888445d001252207cab origin/main -- data-raw/barriers_seed.R data-raw/streams_parent_build.R data-raw/study_area_run.sh data-raw/study_area_verify.sql   # plan files that moved on main since the park
git diff --name-only 282578b9e4df9b32b9828888445d001252207cab origin/main -- data-raw/logs/rearing_limits_690 data-raw/logs/tuned_parent_540 data-raw/logs/review_tiles_694   # plan files that moved on main since the park
git diff --name-only 282578b9e4df9b32b9828888445d001252207cab origin/main -- tests/testthat/test-lnk_config.R tests/testthat/test-lnk_vocabulary.R tests/testthat/test-lnk_gradient_parent.R   # plan files that moved on main since the park
git diff --name-only 282578b9e4df9b32b9828888445d001252207cab origin/main -- tests/testthat/test-lnk_review_tiles.R tests/testthat/test-thresholds_knowledge_fill.R research/minimal_network.md   # plan files that moved on main since the park
git diff --name-only 282578b9e4df9b32b9828888445d001252207cab origin/main -- research/habitat_thresholds.md RUNBOOK.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-700.md if present.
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
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/700 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-29 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-29 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #700 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:700-add-the-elk-river-to-the-habitat-review&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:700-add-the-elk-river-to-the-habitat-review&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:700-add-the-elk-river-to-the-habitat-review&state=open' --jq '.[0].number')" --jq .mergeable_state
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
