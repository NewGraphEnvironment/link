# Progress — Backlog move 48: A roll-up table beside the tiles (#656)

## Session 2026-12-23

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `656-backlog-move-48-a-roll-up-table-beside-t` off origin/main
- Scaffolded PWF baseline from issue #656 with the drafted phases
- Next: parked 2026-12-23; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#656 from its parked PWF baseline. In your checkout of link (its origin names link), branch `656-backlog-move-48-a-roll-up-table-beside-t`,
parked 2026-12-23 by `/planning-init link#656 park review`, branched from origin/main at 750690a.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[656-backlog-move-48-a-roll-up-table-beside-t]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-656 656-backlog-move-48-a-roll-up-table-beside-t and cd there
git checkout 656-backlog-move-48-a-roll-up-table-beside-t   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 750690a8fb75285bfd24ebb04ab6ef834d9573ca origin/main -- R/lnk_scenario_rollup.R R/lnk_scenario_export.R R/lnk_publish.R R/lnk_catalog.R R/lnk_db_load.R R/lnk_rollup_wsg.R   # plan files that moved on main since the park
git diff --name-only 750690a8fb75285bfd24ebb04ab6ef834d9573ca origin/main -- R/lnk_tiles_build.R R/lnk_tiles_diff.R R/lnk_barrier_rules.R inst/extdata/rollup_habitat_v1.yaml NAMESPACE   # plan files that moved on main since the park
git diff --name-only 750690a8fb75285bfd24ebb04ab6ef834d9573ca origin/main -- man/lnk_scenario_rollup.Rd man/lnk_catalog.Rd man/lnk_db_load.Rd man/lnk_downstream_files.Rd man/lnk_downstream_load.Rd   # plan files that moved on main since the park
git diff --name-only 750690a8fb75285bfd24ebb04ab6ef834d9573ca origin/main -- man/lnk_scenario_export.Rd man/lnk_tiles_build.Rd man/lnk_tiles_diff_build.Rd tests/testthat/helper-export.R   # plan files that moved on main since the park
git diff --name-only 750690a8fb75285bfd24ebb04ab6ef834d9573ca origin/main -- tests/testthat/test-lnk_scenario_rollup.R tests/testthat/test-lnk_scenario_export.R tests/testthat/test-lnk_catalog.R   # plan files that moved on main since the park
git diff --name-only 750690a8fb75285bfd24ebb04ab6ef834d9573ca origin/main -- tests/testthat/test-lnk_publish.R data-raw/habitat_publish.R data-raw/pretest_inputs.csv data-raw/study_area_finish.sh   # plan files that moved on main since the park
git diff --name-only 750690a8fb75285bfd24ebb04ab6ef834d9573ca origin/main -- data-raw/logs/tiles_rollup_631/check.R data-raw/logs/crossing_rule_630/README.md   # plan files that moved on main since the park
git diff --name-only 750690a8fb75285bfd24ebb04ab6ef834d9573ca origin/main -- data-raw/logs/crossing_rule_630/measure/tokens_km.csv RUNBOOK.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-656.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in the shared
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/656 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-23 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-23 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #656 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:656-backlog-move-48-a-roll-up-table-beside-t&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/link/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/link/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/link/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: say in your last message that no check had
started by then, and do not wait; the merge reads the checks again. Otherwise wait for
the checks in foreground Bash calls whose timeout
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

## Session 2026-12-24 (UTC), the build

- Resumed at the merge of origin/main (0.114.2). Of the files the plan names only `RUNBOOK.md` and `CLAUDE.md` had moved, on `cabd.dams` numbering (#661), nothing the plan touches: the plan stands
- Decision 1 read from the issue body: (a), publish to the trial address
- The shared library holds fresh 0.61.2 and other R sessions were running, so everything here runs with a scratch library holding 0.61.3

### Phase 1, the table

- `lnk_scenario_rollup()`, its contract, helper tree and tests. On the trial root's own files: 1,078 rows, the prototype's 1,069 and 9 zero rows, the known habitat above a barrier (MORR SK, 0.037 km a config) in rows of its own
- Next: Phase 2, the manifest and the catalog

### Phase 2, the manifest and the catalog

- `rollup` in the manifest, dropped with its file by an export of any config; the stale, contract and lost judgements; `lnk_catalog()`'s `rollup` attribute
- Next: Phase 3, the driver

### Phase 3, the driver

- `habitat_publish.R --rollup` (alone on a built root, or after `--configs`) and PUBLISH's handling of the table; `.lnk_publish_refusals()` refuses a dirty, stale or other-contract table. `test-lnk_publish.R`: 187 expectations, none failing
- The members re-check for batch 63 answered `FREE #631` at the resume and again before this commit. Phase 2's was not run before Phase 2: its box was ticked without it, and this one stands for both
- Commits: Phase 1 `e16e07c4`, Phase 2 `fae58b46`
- Next: Phase 4, the trial, built from a clean detached worktree at Phase 3's commit

### Phase 4, the trial (in progress)

- Built from a clean detached worktree at `cab9460b` on a copy of the trial root: 1,078 rows, 1.3 s. `check.R`: 2,373 comparisons, 0 differ, largest difference 2.7 mm, every edited copy fails
- `RUNBOOK.md` §6d, `NEWS.md` and the `CLAUDE.md` status are written (`c90d492e`); the evidence README waits on the publish
- **Order changed:** the publish follows `/code-check branch`, so the published entry names the reviewed code. Then rebuild on the copy of the trial root from a clean worktree, run `check.R`, `LNK_PUBLISH=1 ... --target=s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1`, download and compare the md5, `lnk_catalog()` on the published manifest, README, tick the boxes
- `/code-check branch` round 1 (`review-round1.md`): four findings, all fragile. What to do about each:
  1. `--rollup` alone accepts a misspelled flag: allow only `--root`, `--rollup` and `--report`, refuse every other
  2. A database lacking lake or wetland polygons classes their lines `stream`, silently: refuse lines whose `waterbody_key` matches no polygon table, once it is measured that a full atlas has none
  3. `CLAUDE.md` says "Published there": true once the publish above has run, before the PR
  4. The fingerprint leaves out how `barrier_scenario` is made: factor that into one pure function and fingerprint its result
  Fixing 2 and 4 moves the fingerprint; nothing is published under v1 yet, so the pin moves with them
- Then rounds 2 and 3, the verdict block, `/planning-archive`, `/gh-pr-push`
- Suite in five parallel parts at `c90d492e`: four done, 4,454 expectations, 0 failed; the database part was still running when this was written
- The whole suite at `c90d492e`, in five parallel parts: 8,516 expectations, 0 failed, 10 skipped
- Round 1's fixes: `221b2a97`. The fingerprint is now `0c42597c5a1e07e0e238592527d1452a`; `check.R` passes again on a table built at that commit (1,078 rows, 2,373 comparisons, 0 differ)
- `lintr` per file against `origin/main`: only hanging-indent notes in tests, the style `main`'s tests already carry
- Round 2 reviews `221b2a97`
- Round 2 (`review-round2.md`) found a defect inside round 1's fix: the atlas has no polygon for 12 keys on 19 lines, so the new refusal would have stopped any province root. Rebuilt from the whole population: the class is `lnk_rollup_wsg()`'s again, and only a key outside those 12 is refused (`e84fab87`). Fingerprint now `583a16b624f8327ab736a123072a0ea9`
- Because of that the loop ends on an enumeration, not a quiet round. Counted over the province-wide `default` build, no refusal fires on any of its 5,546,370 segments (`refusals_province.txt`). Round 3 enumerates every refusal and every claim
- The whole suite at `82f1d996`, in five parallel parts: 8,527 expectations, 0 failed, 11 skipped
- The live trial manifest equals the local copy of the trial root in every part, tiles file and bundle file, and has no roll-up yet: the publish adds one file and replaces the manifest
- Left to do: round 3's findings, `/code-check` step 4b's verdict block, publish, `build.log` / `publish.log` / `check.txt` / `readback.txt`, `/planning-archive`, `/gh-pr-push`
- Round 3 (`review-round3.md`), the enumeration: 35 refusals, no wrong stop on real data; every claim checked, one sentence of the reference page behind round 2's fix. Fixed in `fe648e06`
- **Published** to `s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1` from a clean worktree at `fe648e06`: the table is new, the parts and the dependency map were put again with the same bytes, and the manifest names the new versions; read back equal (`data-raw/logs/tiles_rollup_631/`)
- Round 4 reviews what came after round 3 (`82f1d996..HEAD`): that sentence and the evidence files
- Round 4 (`review-round4.md`), over `82f1d996..5e1014fa`: three sentences of the evidence README said more than was measured; cut back
