# Plan review for #736 (2027-01-01)

Blockers raised: 0
Owner forks: 0

A read-only reviewer checked the plan against #736, its members and the code it names. Each finding was probed or read at its source before it was folded. All were folded.

| # | label | finding | verdict |
|---|---|---|---|
| 1 | Gap | the limit on a whole run had no mechanism, and `system2(timeout =)` does not bound it | confirmed by a probe (a 2 s limit returned after 7 s); a watchdog in `run.sh`, with a test |
| 2 | Assumption | no `job end` line does not show the job was stopped: a job left behind has not written it yet | confirmed by reading `proc_tree` and `pool_stop`; the stub's process id is asserted gone, and a broken copy added |
| 3 | Acceptance | the broken copy "the exit handler does not ignore a second signal" would pass every test, since the trap's body ignores signals first | confirmed by reading both lines; split in two, with a new test case |
| 4 | Acceptance | "none hangs" needs numbers, since the deadlines add up | folded: 60, 90 and 240 s, shortened for the broken copies |
| 5 | Gap | the release must stay and follow the signal, and a wait that gives up must send nothing | confirmed by reading the `slow_drop` stub, which never removes its flag; folded |
| 6 | Ordering | the load proof and the quiet-machine timing sat in Phase 2 but need a free machine | moved to Phase 5 |
| 7 | Acceptance | the old file failing under load is chance | a proof with planted delays added; the load run confirms |
| 8 | Gap | more value forms must be refused than an empty string and a heredoc | two forms confirmed against `tofu` (two assignments, a block comment); all folded as test rows |
| 9 | Gap | a token in an `*.auto.tfvars` with no `terraform.tfvars` passes the check, and the script that makes the machines then stops | confirmed in that script, and that `tofu` passes over a link with no target; folded, and in the owed item |
| 10 | Gap | note (5) of batch 78 was not named as left out | folded |
| 11 | Gap | what the pull request closes, and what an unanswered decision does to #725's box, were not said | folded |
| 12 | Gap | adding `.claude/release_hook` makes the merge the owner's | confirmed in the merge rules; folded in Phase 5 |
| 13 | Assumption | a link version alone does not tell two builds apart | confirmed for #396 (both 0.69.1); version and commit per table group |

The reviewer also found that the overlay refusal covers every route by which a bundle is loaded, that the four files are all the by-path reads in `R/`, and that the open decision is written for the owner.

## Files the plan names

```
data-raw/study_area_run.sh
data-raw/study_area_hosts.sh
data-raw/recompute_parity.sh
tests/testthat/test-study_area_hosts.R
tests/testthat/helper-study_area_hosts.R
tests/testthat/test-recompute_parity.R
research/observation_breaks.md
research/known_suspected_km.md
research/README.md
research/habitat_scoring.md
R/lnk_pipeline_break.R
R/lnk_observation_records.R
R/lnk_pipeline_access.R
R/lnk_rollup_wsg.R
R/lnk_config.R
R/lnk_mapping_code_rules.R
tests/testthat/test-lnk_config.R
man/lnk_config.Rd
.claude/release_hook
data-raw/vocabulary_version_fill.R
inst/extdata/vocabulary.csv
data-raw/habitat_variants_score.R
data-raw/build_species_views.R
data-raw/maps/_lnk_map_compare.R
data-raw/source_tests_run.R
RUNBOOK.md
CLAUDE.md
NEWS.md
R/lnk_export_groups.R
R/lnk_downstream.R
data-raw/habitat_publish.R
R/lnk_scenario_export.R
tests/testthat/test-lnk_export_groups.R
tests/testthat/test-lnk_downstream.R
tests/testthat/helper-export.R
man/lnk_scenario_export.Rd
man/lnk_downstream_files.Rd
man/lnk_downstream_load.Rd
```
