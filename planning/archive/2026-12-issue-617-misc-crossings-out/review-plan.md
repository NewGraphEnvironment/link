# Plan review: backlog move 40 (#617)

Blockers raised: 1
Owner forks: 2

One read-only review of the plan against #617, #611 and the code, 2026-12-16. Each finding was checked before it was folded.

| # | tag | finding | verdict |
|---|---|---|---|
| 1 | Blocker | The sync merges byte drift with no checks, so the planned subtype test guards nothing, and a bad upstream row would fail every run | Confirmed (`sync-bcfishpass-csvs.yml`, PR 563: merged in 6 s, no checks; `.lnk_vocabulary_spec_acc()` calls `.lnk_barrier_rules()`). Folded: the reader runs from `.lnk_barrier_rules()`, holds the subtype list, and is tested through `.lnk_sync_trial()` |
| 2 | Gap | A new barrier also changes which barrier is next below, so dam and remediation marks can move | Confirmed and measured: 0.5 km above culverts, 17.6 above natural rows, 326.9 above the weir; no remediation mark. Folded into the decisions and Phase 3 |
| 3 | Scope | The collapsed Burrell Creek weir is counted without asking | Confirmed, and the largest single change. Owner decision 3; KETL joins the proof |
| 4 | Gap | 2a leaves only a cut in the stored tables; 2c omits kokanee and rainbow trout | Confirmed. Both stated in the options; KO and RB are not measured (paused in the build read) |
| 5 | Scope | The id range is stored and exported, so it is the owner's | Agreed. Owner decision 4 |
| 6 | Ordering | The reused build script drops the working schema the checks read | Confirmed (`known_habitat_603/build.sh`). Folded |
| 7 | Acceptance | `compare.R` and `moved.R` join on the segment start and miss the upper half of a cut | Agreed. Folded: the measure-overlap script of `observation_breaks_396/` |
| 8 | Acceptance | "Access unchanged on every piece" is stricter than the walk: a code depends on the segment's start | Agreed (RUNBOOK §2c). Folded, with the allowed cases listed |
| 9 | Assumption | The per-crossing check may have no case in USKE; use QUES, where crossing 3's total falls by crossing 4's | Half right. QUES is used, but two modelled crossings sit between 3 and 4, so the check is on the crossing just below 4 |
| 10 | Gap | Groups upstream of a misc crossing are not listed or built | Confirmed for one pair: crossing 24 (USKE) reaches SPAT. SPAT joins the proof |
| 11 | Acceptance | The parity step has no pass condition and names no seed for `bcfishpass` | Agreed. Folded |
| 12 | Gap | `default_mad/README.md`, `test-lnk_barriers_views.R` and the load test's stub are not named | Confirmed. Folded |

## Files the plan names

```
R/lnk_crossings_union.R
R/lnk_pipeline_crossings.R
R/lnk_pipeline_load.R
R/lnk_barrier_rules.R
R/lnk_barriers_views.R
R/lnk_barriers_unify.R
R/lnk_vocabulary.R
R/lnk_csv_sync.R
R/lnk_wsg_downstream_check.R
R/lnk_pipeline_access.R
R/lnk_aggregate.R
inst/extdata/vocabulary.csv
inst/extdata/configs/README.md
inst/extdata/configs/dictionary_parameters_barrier_rules.csv
inst/extdata/configs/default/parameters_barrier_rules.csv
inst/extdata/configs/default/config.yaml
inst/extdata/configs/default/overrides/user_crossings_misc.csv
inst/extdata/configs/default_mad/README.md
inst/extdata/configs/bcfishpass/config.yaml
inst/extdata/configs/bcfishpass/overrides/user_crossings_misc.csv
inst/extdata/configs/default_extrabreaks/config.yaml
inst/extdata/configs/default_rearbreaks/config.yaml
data-raw/pretest_inputs.csv
data-raw/crossings_parity.R
data-raw/dictionary_readme_build.R
data-raw/vocabulary_version_fill.R
data-raw/logs/known_habitat_603
data-raw/logs/observation_breaks_396/pre_post_diff.R
tests/testthat/test-lnk_pipeline_load.R
tests/testthat/test-lnk_crossings_union.R
tests/testthat/test-lnk_barrier_rules.R
tests/testthat/test-lnk_barriers_views.R
tests/testthat/test-lnk_csv_sync.R
tests/testthat/test-lnk_vocabulary.R
tests/testthat/test-lnk_log.R
tests/testthat/test-pretest.R
RUNBOOK.md
NOTICE.md
NEWS.md
CLAUDE.md
research/bcfp_table_map.md
research/barrier_rules.md
research/output_vocabulary.md
```
