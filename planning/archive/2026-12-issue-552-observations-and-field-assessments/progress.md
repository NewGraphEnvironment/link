# Progress — Backlog move 28: A link-owned table of fish observations, and a barrier rule that reads our own field assessments (#552)

## Session 2026-12-02

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `552-backlog-move-28-a-link-owned-table-of-fi` off origin/main
- Scaffolded PWF baseline from issue #552 with the drafted phases
- Next: parked 2026-12-02; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#552 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `552-backlog-move-28-a-link-owned-table-of-fi`,
parked 2026-12-02 by `/planning-init link#552 park review`, branched from origin/main at db12089.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[552-backlog-move-28-a-link-owned-table-of-fi]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-552 552-backlog-move-28-a-link-owned-table-of-fi and cd there
git checkout 552-backlog-move-28-a-link-owned-table-of-fi   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- planning/backlog.md R/lnk_observation_records.R R/lnk_pipeline_prepare.R R/lnk_pipeline_break.R R/lnk_pipeline_access.R   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- R/lnk_pipeline_run.R R/lnk_vocabulary.R R/lnk_barrier_overrides.R R/lnk_barriers_unify.R R/lnk_presence_check.R   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- R/lnk_presence_measures.R R/lnk_pipeline_load.R R/lnk_barrier_rules.R R/lnk_pipeline_crossings.R   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- R/lnk_pipeline_pscis_build.R R/lnk_crossings_union.R R/lnk_barriers_emit.R tests/testthat/test-lnk_observation_records.R   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- tests/testthat/test-lnk_presence_check.R tests/testthat/test-lnk_presence_measures.R   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- tests/testthat/test-lnk_barrier_rules.R tests/testthat/test-lnk_pipeline_load.R tests/testthat/test-dictionaries.R   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- inst/extdata/configs/default/config.yaml inst/extdata/configs/default/README.md   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- inst/extdata/configs/default/overrides/README.md inst/extdata/configs/default/overrides/observations_link.csv   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- inst/extdata/configs/default/overrides/crossing_assessments_link.csv   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- inst/extdata/configs/default/parameters_barrier_rules.csv inst/extdata/configs/bcfishpass/parameters_barrier_rules.csv   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- inst/extdata/configs/dictionary_observations_link.csv inst/extdata/configs/dictionary_crossing_assessments_link.csv   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- inst/extdata/configs/dictionary_parameters_barrier_rules.csv inst/extdata/configs/README.md   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- data-raw/dictionary_readme_build.R data-raw/regen_provenance.R data-raw/pretest_inputs.csv   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- data-raw/wsg_species_presence_check.R data-raw/wsg_run_one.R data-raw/observations_link_check.R   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- data-raw/crossing_assessments_link_check.R data-raw/logs/observations_link_542/README.md   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- data-raw/logs/field_assessments_557/README.md RUNBOOK.md research/species_presence.md research/barrier_rules.md   # plan files that moved on main since the park
git diff --name-only db1208917beb52575ea0f2028f98c8bd439bfe90 origin/main -- research/README.md NEWS.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/552 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-02 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words and
my option. Record each under the decisions, move it out of "## Open decisions" (when the
last item moves out, delete the heading) and do not ask it. One whose words do not match
its numbered decision is not an answer: ask that one. No such subsection: nothing answered.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless and ends when a
turn ends: never end a turn to wait on a subagent, a background Bash or a Monitor. Spawn
each review (a Plan review, each /code-check round) with run_in_background: false, and go
on in the same turn once it returns. A headless run that must stop short (a fork it may
not decide) writes the fork under that heading, commits, and pushes the branch before it
ends: the coordinator reads origin, never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Session 2026-12-02 (resume, headless)

- Phase 0: owner's six answers read from the issue (decision 6: b); backlog Touches rewritten, `lanes` re-run (moves 12 and 15 no longer wait). Commit 77f3fd68.
- Phase 1 (#542): reader, source relation, presence check and measures, check script, registrations, tests. Commits 218f0a83, c0e72fd7.
- Phase 2 (#557): field-assessment reader, stage, join, registry as functions, default's three rules, tests. Commit 8c51bddd.
- Proof: DUNC and ADMS digests equal to main under both configs; DUNC and ADMS stand-ins built (`data-raw/logs/observations_link_542/README.md`).
- Stopped short on budget; what is owed is under `## Open decisions` in task_plan.md.

## Resume and Phase 3, 2026-12-03
- Completed: BULK's empty-table builds (finished by the headless run) committed with `equal.R` over DUNC, ADMS and BULK, all equal; ADMS's and BULK's stand-ins traced (`standin_trace.R`, `aggregate.R`); NEWS and the CLAUDE.md status; origin/main merged (docs only); full test suite, lint against main, `devtools::check()`, `pkgdown::check_pkgdown()`; `/code-check branch` in seven rounds, ended by enumeration; empty-table builds rerun after the fixes touched `R/`.
- Code fixes from review: one field row joining two crossings refused (1c27be54); a link record in FWA's millimetre gap placed (cd0346eb); a ten-digit crossing id refused (2b280605); the check script's unknown-id listing (2b280605, b080c5dd).
- Commits: d53e2604, f7fb947d, dcd0bbdc, 72266af9, 1c27be54, cd0346eb, cb619924, 1deda99c, 03897073, 9545ecb8, bf8cd601, 2b280605, b080c5dd.
- Next: `/planning-archive`, `/gh-pr-push` with `Bump: minor`.

## Note moved from Open decisions at the archive
- **Stopped short on budget (2026-12-02, headless run), resumed 2026-12-03:** BULK's empty-table builds had finished (all digests equal); the resumed session committed them, traced ADMS's and BULK's stand-ins, and works Phase 3. None open.
