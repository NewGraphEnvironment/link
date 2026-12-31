# Plan review of #712, 2026-12-30

Blockers raised: 0
Owner forks: 0

A fresh reader checked the plan against the issue, its member and the code. 19 findings; the ones that
change a command were probed before folding. All 19 folded, none declined. No finding was a new choice
for the owner; three reworded the one already open.

| # | kind | finding | verdict |
|---|---|---|---|
| 1 | Gap | the review bundle's fill needs `--underpowered=WCT_rear` | confirmed in its README; both commands written out |
| 2 | Gap | the reused config check names 8 bundles of 13 | confirmed; lists the directory |
| 3 | Gap | the score stops without `--wsgs` | confirmed (`data-raw/habitat_variants_score.R`, "was not built for"); flags given |
| 4 | Acceptance | mapping codes would count as 0 | confirmed (`mapping_code = FALSE`); item dropped, with the reason |
| 5 | Acceptance | many changed segments lie outside the band | confirmed (`research/habitat_scoring.md`, 101 of 422 km); explained by class |
| 6 | Acceptance | one band cannot sit beside #284's steps | folded: a third setting at 0.1349; only unadjusted ratios compared |
| 7 | Assumption | the held-out groups are #284's own | folded: called a second look, not new evidence |
| 8 | Assumption | gq's pin is 0.25.2 | confirmed in `DESCRIPTION`; pin used |
| 9 | Gap | workers would load the shared fresh | confirmed (`makeCluster`, no library path); `R_LIBS` on every command |
| 10 | Gap | output directories and their copy back not named | folded |
| 11 | Gap | the re-classify lacks its variants file and bundle name | confirmed at `3eda2d94`; both named |
| 12 | Acceptance | the 1 % check compares two definitions of km | folded: `lnk_rollup_wsg()` on both sides |
| 13 | Ordering | the re-classify can raise a question, so it goes first | folded: now Phase 2 |
| 14 | Gap | its stop branch left the vignette unable to build | folded |
| 15 | Gap | the vignette cache's source would not be in git | folded: inputs and logs committed |
| 16 | Gap | the #480 km table holds PARS at the old value | confirmed; its note is extended |
| 17 | Gap | the options hid what an undo costs and the runs' own wait | folded; (c) split into (c) and (d) |
| 18 | Gap | the evidence was not put with the question | folded: pointed to by name, two facts added |
| 19 | Gap | parts of the question written for the builder | folded: plain words |

Checked and found fine: six bundles read the file and ten change `config_hash`; no other test pins the
value; the two builds share no schema; the old build's digest route works by the code and leaves
`score480_default` and `score480_default_tuned` as they are; dropping the "wait" answer.

## Files the plan names

```
inst/extdata/configs/default/parameters_habitat_thresholds.csv
inst/extdata/configs/default/config.yaml
inst/extdata/configs/default/README.md
inst/extdata/configs/default_tuned/README.md
inst/extdata/configs/default_tuned/config.yaml
inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv
inst/extdata/configs/default_tuned_review/parameters_habitat_thresholds.csv
tests/testthat/test-lnk_config.R
data-raw/thresholds_knowledge_fill.R
data-raw/habitat_variants_build.R
data-raw/habitat_variants_score.R
data-raw/habitat_score/README.md
data-raw/wsg_vignette_data.R
data-raw/readme_figure.R
data-raw/logs/grayling_default_580/config_check.R
data-raw/logs/default_tuned_480/base_habitat_digest.csv
vignettes/pars-habitat-connectivity.Rmd
inst/vignette-data/pars_tuned.rds
inst/vignette-data/pars_tuned.gpkg
man/figures/readme-pars.png
README.md
RUNBOOK.md
NEWS.md
CLAUDE.md
research/habitat_baselines.md
research/habitat_thresholds.md
research/habitat_scoring.md
research/README.md
planning/backlog.md
DESCRIPTION
```
