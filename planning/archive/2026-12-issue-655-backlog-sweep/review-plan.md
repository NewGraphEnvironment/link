# Plan review of #655's sweep, 2026-12-22

Blockers raised: 0
Owner forks: 0

One Plan review (read-only), run before the baseline; each finding probed against `origin/main` (c5acfc0f) and fresh's open pull request before folding.

1. **Gap, folded.** Batch 64 said the release moves lines `dictionary_parameters_fresh.csv` cites. Probed: false; the pull request's one hunk in fresh's `R/frs_habitat.R` starts at line 1560, replaces lines one for one, and the citations sit at 1443 to 1522. The dictionary and the sentence are out. `inst/extdata/configs/README.md` stays: it renders `dictionary_species_modelled.csv`'s line numbers.
2. **Ordering, folded.** Batch 63 edits `data-raw/pretest_inputs.csv`, which voids the pre-run gate's record. Probed: `PRETEST_RULES` in `data-raw/pretest.R` covers `data-raw/pretest*`. Both batches now say to merge before move 17's gate or after its runs.
3. **Assumption, folded.** "No output moves" holds for the exports, not for whatever else that fresh release carries: the plan reads the release first.
4. **Gap, folded.** The evidence README names the schemas and the published prefix, not the local root. Reworded, and the hold on dropping them is repeated in the PR body.
5. **Gap, folded.** Where fresh has released by the build, the umbrella's title and body and the `**Verified:**` clause change too, not only the row's state. Nothing opens move 49 by itself later.
6. **Acceptance, folded.** Batch 63's Done when gains the catalogue listing, PUBLISH's refusal of a stale or dirty table, and the stated precision, all in #631's body.
7. **Scope, folded.** The research issue's threshold claim stands, and its grayling conclusion needs a re-read at 2.
8. Batch 63's Touches, the 0 closures, all 24 placements, #540's and move 17's claims, the waits, the lanes and the public text: checked by the review, no change.

## Files the plan names

planning/backlog.md
R/lnk_scenario_export.R
R/lnk_publish.R
R/lnk_catalog.R
data-raw/habitat_publish.R
data-raw/pretest_inputs.csv
data-raw/logs/crossing_rule_630/README.md
R/lnk_config.R
R/lnk_discharge.R
R/lnk_persist_write.R
R/lnk_preflight_fresh.R
inst/extdata/configs/dictionary_species_modelled.csv
inst/extdata/configs/README.md
research/access_columns.md
research/habitat_validation.md
RUNBOOK.md
DESCRIPTION
