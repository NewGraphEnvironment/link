# Progress — Backlog move 24: The research files (#536)

## Session 2026-11-29

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `536-backlog-move-24-the-research-files` off origin/main
- Scaffolded PWF baseline from issue #536 with the drafted phases
- Next: parked 2026-11-29; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#536 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `536-backlog-move-24-the-research-files`,
parked 2026-11-29 by `/planning-init link#536 park review`, branched from origin/main at 67e164a.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[536-backlog-move-24-the-research-files]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-536 536-backlog-move-24-the-research-files and cd there
git checkout 536-backlog-move-24-the-research-files   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- research/README.md research/habitat_thresholds.md research/habitat_scoring.md research/habitat_discharge.md   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- research/habitat_discharge_scoring.md research/habitat_discharge_models.md research/habitat_rearing_rules.md   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- research/habitat_rearing_km.md research/habitat_validation.md research/species_pooling.md research/species_presence.md   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- research/bcfishpass_parity.md research/bcfp_segmentation_parity.md research/bcfishpass_comparison.md   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- research/bcfp_compare_mapping_code.md research/bcfishpass_methodology.md research/bcfp_table_map.md   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- research/bcfp_view_column_coding.md research/default_vs_bcfishpass.md research/accessible_km_divergence.md   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- research/dimensions_audit.md research/study_area_run.md research/provincial_run_runbook.md   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- research/study_area_scope_and_funders.md research/study_areas.md research/rule_flexibility.md   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- research/rule_flexibility_data.rds research/post_compact_provincial_handoff.md   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- research/run_record_2026_08_31_cypher_pilots.md research/provincial_parity_2026_05_11.md   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- research/upstream_input_provenance.md research/access_columns.md research/recompute_cost.md   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- research/bcfp_divergence_taxonomy.yml data-raw/study_area_buckets.R data-raw/study_area_packing.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/rule_flexibility_demo.R data-raw/rule_flexibility_render.R data-raw/habitat_score/README.md   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/habitat_variants_score.R data-raw/query_habitat_thresholds_obs.R data-raw/wsg_pipeline_run.R data-raw/_targets.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/parity_crosssection.R data-raw/study_area_run.sh data-raw/logs/ data-raw/README.md R/lnk_habitat_validate.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- R/lnk_species_pooling.R R/lnk_compare_rollup.R R/lnk_compare_run.R R/lnk_compare_mapping_code.R R/lnk_crossings_union.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- R/lnk_pipeline_prepare.R R/lnk_pipeline_break.R R/lnk_rules_build.R inst/extdata/configs/ tests/testthat/test-lnk_config.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- tests/testthat/test-dictionaries.R tests/testthat/test-lnk_parity_annotate.R tests/testthat/test-study_area_packing.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- CLAUDE.md RUNBOOK.md NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/536 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-11-29 or later (UTC) holds my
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

## Phases 2 to 5, 2026-11-29

- Phase 2 to 4 files written by three subagents (habitat, parity, method) and by the parent (runs and scope); ledgers `planning/active/ledger_*.md`. Phase 5: README index, citations updated in CLAUDE.md, RUNBOOK, `data-raw/habitat_score/README.md`, research files; saved citation scan compared (every heading citation resolves).
- Branch review: one round of two reviewers (`review-round1.md`, `review-round1b.md`), their real findings fixed. Not run: the three-round floor and the full inlined checklist, so no `review-verdict.md`; reported in the PR.
- Left as found (pre-existing or unresolved): BT 2.0 m link-only spawning appears as 4.54/5.27 and 4.58/5.49 km in `bcfp_segmentation_parity.md`; deleted-but-true minor statements listed in `review-round1.md` finding 3.
