# Progress — Backlog sweep 2026-12-01 (#549)

## Session 2026-12-01

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Ran `/backlog-sweep` steps 0 to 4: six unplaced issues read, frozen set of 48, draft checked by the lane checker and the coverage check
- Created branch `549-backlog-sweep-2026-12-01` off origin/main
- Scaffolded PWF baseline from issue #549 with the drafted phases
- Next: parked 2026-12-01; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#549 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `549-backlog-sweep-2026-12-01`,
parked 2026-12-01 by `/planning-init link#549 park review`, branched from origin/main at 153f615.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[549-backlog-sweep-2026-12-01]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-549 549-backlog-sweep-2026-12-01 and cd there
git checkout 549-backlog-sweep-2026-12-01   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 153f61543aab1d627cae7cb58b04c0c24aa0072c origin/main -- planning/backlog.md planning/active/task_plan.md planning/active/findings.md planning/active/progress.md   # plan files that moved on main since the park
git diff --name-only 153f61543aab1d627cae7cb58b04c0c24aa0072c origin/main -- research/study_area_run.md research/accessible_km_divergence.md research/provincial_parity_2026_05_11.md   # plan files that moved on main since the park
git diff --name-only 153f61543aab1d627cae7cb58b04c0c24aa0072c origin/main -- research/species_presence.md inst/extdata/vocabulary.csv data-raw/vocabulary_version_fill.R R/lnk_vocabulary.R   # plan files that moved on main since the park
git diff --name-only 153f61543aab1d627cae7cb58b04c0c24aa0072c origin/main -- tests/testthat/test-lnk_vocabulary.R CLAUDE.md R/lnk_wsg_resolve.R R/lnk_wsg_downstream_check.R R/lnk_downstream.R   # plan files that moved on main since the park
git diff --name-only 153f61543aab1d627cae7cb58b04c0c24aa0072c origin/main -- data-raw/study_area_wsgs.R data-raw/study_area_run.sh data-raw/study_area_lines.sh data-raw/study_area_lines_check.R   # plan files that moved on main since the park
git diff --name-only 153f61543aab1d627cae7cb58b04c0c24aa0072c origin/main -- data-raw/wsg_recompute_one.R data-raw/habitat_variants_build.R data-raw/logs/study_area_531/closure_line_rule.csv   # plan files that moved on main since the park
git diff --name-only 153f61543aab1d627cae7cb58b04c0c24aa0072c origin/main -- inst/extdata/configs/default/overrides/observation_exclusions_link.csv inst/extdata/configs/default/overrides/README.md   # plan files that moved on main since the park
git diff --name-only 153f61543aab1d627cae7cb58b04c0c24aa0072c origin/main -- inst/extdata/configs/default/config.yaml R/lnk_observation_records.R R/lnk_presence_check.R R/lnk_pipeline_prepare.R   # plan files that moved on main since the park
git diff --name-only 153f61543aab1d627cae7cb58b04c0c24aa0072c origin/main -- R/lnk_pipeline_access.R R/lnk_pipeline_break.R R/lnk_pipeline_species.R R/lnk_presence_measures.R RUNBOOK.md   # plan files that moved on main since the park
git diff --name-only 153f61543aab1d627cae7cb58b04c0c24aa0072c origin/main -- tests/testthat/test-lnk_observation_records.R tests/testthat/test-lnk_config.R   # plan files that moved on main since the park
git diff --name-only 153f61543aab1d627cae7cb58b04c0c24aa0072c origin/main -- inst/extdata/configs/default/species_modelled.csv inst/extdata/configs/default/species_pooling.csv   # plan files that moved on main since the park
git diff --name-only 153f61543aab1d627cae7cb58b04c0c24aa0072c origin/main -- inst/extdata/configs/dictionary_species_pooling.csv inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv   # plan files that moved on main since the park
git diff --name-only 153f61543aab1d627cae7cb58b04c0c24aa0072c origin/main -- inst/extdata/configs/default/wsg_species_presence_review.csv   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/549 --jq '.author_association, .body'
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

## Session 2026-12-01 (build)

- Read the owner's answers on #549 (decision 1: file the consolidate issue for `research/accessible_km_divergence.md`; D2: the research file's header lines stay as they are (b), no issue); recorded under the decisions
- Phase 1: step 0 (`public`); the frozen set already in the git dir, matching `findings.md`
- Phase 2: step 5's re-list: 48 open against 48 frozen, no `GO-CLOSED`, `GO-NEW` or `GO-MERGED`; wrote `planning/backlog.md` from the checked draft (the 2026-05-11 parity record named in words); coverage: all 48 placed; step 6: 4 umbrella drafts, the file, the drafts and both research bodies scanned clean
- Phase 3: filed umbrellas #550 to #553 (moves 26 to 29) and research issues #554, #555; numbers written in; every open move ticks cleanly on a copy; lanes print the report's nine new pairs, each ordered; every model cell in the rubric; `free` offers moves 26 and 27
- Phase 4: `prwaits` lists nothing
- `/code-check branch`: four rounds (review-round1.md to review-round4.md), 16 findings, all fixed; ended on round 4's enumeration (`review-verdict.md`). Issue bodies edited after filing: #500, #502, #535, #550 to #554
- Owed, reported to the owner: #540's body still says it waits on move 19 (#531), merged in PR #547
