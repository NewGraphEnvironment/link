# Progress — Backlog move 27: Closure runs model the groups the line rule reads (#551)

## Session 2026-12-01

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `551-backlog-move-27-closure-runs-model-the-g` off origin/main
- Scaffolded PWF baseline from issue #551 with the drafted phases
- Moved #549's leftover planning files from `planning/active/` into its archive
- Next: parked 2026-12-01; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#551 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `551-backlog-move-27-closure-runs-model-the-g`,
parked 2026-12-01 by `/planning-init link#551 park review`, branched from origin/main at d1972cf.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[551-backlog-move-27-closure-runs-model-the-g]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-551 551-backlog-move-27-closure-runs-model-the-g and cd there
git checkout 551-backlog-move-27-closure-runs-model-the-g   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only d1972cf9046dd8b1a00d80df2be5a6f3434ae280 origin/main -- R/lnk_wsg_downstream_check.R R/lnk_wsg_deps.R R/lnk_wsg_resolve.R R/lnk_log.R R/lnk_downstream.R data-raw/study_area_wsgs.R   # plan files that moved on main since the park
git diff --name-only d1972cf9046dd8b1a00d80df2be5a6f3434ae280 origin/main -- data-raw/study_area_run.sh data-raw/study_area_finish.sh data-raw/study_area_recompute.sh data-raw/study_area_lines.sh   # plan files that moved on main since the park
git diff --name-only d1972cf9046dd8b1a00d80df2be5a6f3434ae280 origin/main -- data-raw/study_area_lines_check.R data-raw/study_area_verify.sql data-raw/wsg_recompute_one.R data-raw/wsg_run_one.R   # plan files that moved on main since the park
git diff --name-only d1972cf9046dd8b1a00d80df2be5a6f3434ae280 origin/main -- data-raw/recompute_parity.sh data-raw/recompute_sweep.sh data-raw/recompute_readers.R data-raw/habitat_variants_build.R   # plan files that moved on main since the park
git diff --name-only d1972cf9046dd8b1a00d80df2be5a6f3434ae280 origin/main -- data-raw/logs/study_area_531/closure_line_rule.csv data-raw/logs/study_area_531/README.md   # plan files that moved on main since the park
git diff --name-only d1972cf9046dd8b1a00d80df2be5a6f3434ae280 origin/main -- data-raw/logs/closure_line_546/README.md tests/testthat/test-lnk_wsg_downstream_check.R   # plan files that moved on main since the park
git diff --name-only d1972cf9046dd8b1a00d80df2be5a6f3434ae280 origin/main -- tests/testthat/test-study_area_lines.R tests/testthat/test-study_area_recompute.R tests/testthat/test-study_area_finish.R   # plan files that moved on main since the park
git diff --name-only d1972cf9046dd8b1a00d80df2be5a6f3434ae280 origin/main -- RUNBOOK.md research/study_area_run.md NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/551 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-01 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words and
my option. Record each under the decisions, move it out of "## Open decisions" (when the
last item moves out, delete the heading) and do not ask it. One whose words do not match
its numbered decision is not an answer: ask that one. No such subsection: nothing answered.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-12-01 to 2026-12-02 (resumed from the park)
- Merged main (0.101.0); the merge dropped this branch's planning files (main had deleted #549's at the same paths), restored in `566f2341`.
- Owner's answers read from #551's body (1a, 2a) and recorded; member check FREE #546.
- Built the helper, the narrow check, `lines_check` with added groups, `--line-added`, the driver, finish and verify changes, the variants base (`4a3c2740`, `5f876d36`). Full suite 7,463 pass, 0 fail.
- Proof (`data-raw/logs/closure_line_546/`): primitives reloaded (ETags moved); control at main refuses BELA; branch passes; run `20261201_235559-7ba053a8` (NECL + BELA) exit 0, NECL pass, BELA override with its note on a closed row, verify PASS with the NOTE naming BELA. The run's summary missed BELA (it read the deleted per-job directory); fixed to read `<TS>_recompute.log`.
- Guards: 8 of 8 mutations go red.
- Next: docs, then validation and the PR.

## Review, 2026-12-02 (stopped on budget)
- `/code-check branch` round 1 (diff without logs and planning): Clean, with a partial checklist read (the reviewer read one mechanism in full and the rest by index line).
- Rounds 2 and 3 were not run: the session's USD budget would not cover them. No `review-verdict.md`, so the PR is not opened. Next session: rounds 2 and 3, the verdict, `/planning-archive`, `/gh-pr-push`; the last lint diff showed only continuation-indentation lints in the house style and lints that predate the branch.

## Review resumed, 2026-12-02 (finishing session)
- Lint against `origin/main` (`7e254fd8`): only the classes main carries (17 continuation-indentation, 4 object-usage on `load_all()` internals and testthat helpers); validation box ticked.
- `/code-check branch` round 2 (`review-round2.md`): 3 findings, all fixed. The variants base's line-rule groups skipped its resume test (a held group from another commit was read stale, and `line_added.txt` was overwritten empty): `.lnk_wsg_line_added(keep_held =)`, which the base sets; a test and a mutation that goes red. The `.lnk_wsg_check_added()` roxygen claimed `.lnk_wsg_run_unread()`'s rule, which differs on run-group dams: reworded. CLAUDE.md cited `pick.csv` for BELA's override: re-pointed to `log_recompute.tsv`.
- Round 3 (`review-round3.md`): round 2's fix sound; mechanism named (#546 widens "the run's groups" from the closure to closure plus added, and each consumer of the set must take the wider one). 2 findings where it reached and the diff did not, both fixed with tests that go red on mutation: the kept-host recovery banner (`study_area_hosts.sh`) now sends an added group to `--recompute-only`, as the finish's hint does (and RUNBOOK); the calibrator refuses a run that added groups, and the summary says so instead of printing the command. Neither is inside round 2's fix.
- Full suite at `3bfe04e0`: 7,455 pass, 0 fail, 5 skip (one `test-pretest.R` skip from the round-3 file landing mid-run; re-run on a clean tree below).
- Round 4 (`review-round4.md`): round 3's fix holds on every path (LINE_ADDED set on each, the calibrator reads the driver's file, a header-only or absent file still calibrates); every consumer of the run's group set takes the wider set or is excluded by design. One finding, inside round 3's fix (its banner copied the claim): "by construction" for an added group's check reading outside groups is false (KITL, added to a TSAY run, reads only TSAY). Enumeration: every sentence the branch adds about an added group's check (the diff's `+` lines matching "by construction", "outside the run", "unchecked", "driver's reason"), 15 places in NEWS, RUNBOOK (2), roxygen (2), `study_area_lines.sh`, `study_area_run.sh` (header, decisions block), `study_area_hosts.sh` (comment, banner), `study_area_finish.sh` (2 comments), `study_area_lines_check.R` (comment, printed line), `wsg_recompute_one.R`, `study_area_verify.sql`; all reworded to "can read", and to say a group is recorded unchecked only where its check refuses on outside groups. The KITL example is stated as its line rule (`pick.csv`), not as a passing check, which was never run.
- Round 5 (`review-round5.md`), the enumeration: 72 prose and comment claims the branch adds, each checked against code or evidence; 64 hold, 4 findings (8 rows) fixed. Three restatements round 4 missed (roxygen, `research/study_area_run.md` twice) said every added group is recorded unchecked: now "takes a narrow check, recording an override where its check refuses only on groups outside the run". The banner, RUNBOOK, finish and verify reason ("refuses it wherever it reads a group outside the run") was short again after one rewording, so its reason was cut to what `--recompute-only` does (gives the group its narrow check). The NEWS sub-bullet was cut back to the verified rule. "One level is enough" and "an empty schema passes here" now carry their condition (a database holding every modelled group's FWA).
- Round 6 (`review-round6.md`), narrow: 27 locations of the four facts round 5 corrected; 22 hold. The condition round 5 gave "one level is enough" (every modelled group's FWA) is short under `bcfishpass`, where 14 modelled groups drain through an unmodelled one whose FWA the check also needs. That claim was found short twice, so it is cut, not reworded a third time (roxygen, RUNBOOK §8c, `study_area_lines.sh`, research): the docs now say what closure mode does, not when one level suffices. Two comments still carrying round 4's overstatement fixed (`line_added_write`, the `--recompute-only` refusal).
- Round 7 (`review-round7.md`), over round 6's commit: the cuts read correctly, no corrected claim remains (the old banner wording survives only in the proof's captured logs, as evidence), no `man/` change. One finding, a dangling pronoun in `research/study_area_run.md`, fixed.
