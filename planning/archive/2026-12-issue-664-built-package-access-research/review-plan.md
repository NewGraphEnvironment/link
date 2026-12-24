# Plan review for #664

Blockers raised: 2
Owner forks: 0

A `Plan` agent reviewed the drafted plan against the issue, its members, the code and the local database,
2026-12-23. Each finding was probed before it was folded.

1. **Blocker: the settled-schema measurement could report "settled" where nothing was checked.** Folded.
   Confirmed: `fresh_default.streams_habitat_rb` and `_ko` are empty, and 146 of the 158 groups in
   `fresh.streams_habitat_bt` have no `streams_access` row. The measurement now reports row counts and NULL
   access beside the disagreements, and defines settled and unknown.
2. **Blocker: the grayling re-read missed that BULL no longer marks grayling.** Folded. Confirmed in the
   presence overlay (BULL `gr`, #402) and in `fresh_default.streams_access` (no `access_gr` in BULL). So the
   three KOTL barriers have no counting record, and the measurement counts records itself, since evidence
   rows exist only for lifted barriers.
3. **Gap: kokanee statements the plan did not name** (the rule-17 count, "most records sit in groups without
   KO", CARP). Folded. Confirmed: PCEA, FINA and FINL mark KO, CARP does not.
4. **Gap: the lift measurement left a builder to guess, and one guess writes an index on a persisted
   table.** Folded: the steps, the scratch schemas, the rules argument and the KO rows are named. Confirmed
   that `.lnk_pipeline_prep_overrides()` passes `.lnk_lift_rules()` over `<schema>.natural_barriers`, and that
   `overrides_scope_time_349.R` passes `parameters_fresh`. The run itself is untried.
5. **Acceptance: stale `CLAUDE.md` lines outside the plan's list** (`fresh_default` cannot be validated;
   logged thresholds in DUNC alone). Folded. Confirmed: `fresh_default` has `streams_near_river`, and all 241
   groups' newest config hashes have logged thresholds. The sweep is now over every `fresh_default` line.
6. **Gap: which schemas to measure.** Folded: five named, the scratch ones left out, and `score284_*` noted
   as gone.
7. **Gap: the R library was not named.** Folded as the fresh version and how to supply it. The reviewer's
   absolute path is left out: this repo is public.

## Files the plan names

```
link_0.48.0.tar.gz
.gitignore
.Rbuildignore
DESCRIPTION
RUNBOOK.md
CLAUDE.md
planning/backlog.md
research/access_columns.md
research/README.md
research/bcfp_segmentation_parity.md
R/lnk_barrier_overrides.R
R/lnk_habitat_gate.R
R/lnk_lift_rules.R
R/lnk_pipeline_access.R
R/lnk_pipeline_classify.R
R/lnk_pipeline_prepare.R
R/lnk_pipeline_setup.R
data-raw/overrides_scope_time_349.R
data-raw/logs/access_disagree_349/groups_blocked.csv
inst/extdata/configs/default/parameters_fresh.csv
inst/extdata/configs/default/parameters_barrier_lifts.csv
inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv
inst/extdata/configs/default/overrides/user_barriers_definite_control.csv
```
