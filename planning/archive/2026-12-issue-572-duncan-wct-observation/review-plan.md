Plan review for #572 (Plan agent, read-only)

Blockers raised: 0
Owner forks: 2

Findings and verdicts (each probed against the code by the reviewer, reasoned from the files it read):
- Gap, folded: code 2 marks segments downstream of a record, not above; WCT has observation parameters, so the row moves WCT code 2 and may cut a segment. Phase 3 and the gate decision now say so; "moves nothing but config_hash" was dropped.
- Gap, folded: the CT stand-in trace is no baseline for WCT. Phase 3 is a main-versus-branch DUNC build in its own log directory.
- Gap, folded: `shape_checksum` hashes the header line only, so it does not change; only `checksum` is rewritten, after the final CSV edit.
- Gap, folded: quote `notes` and `source_ref`; keep the trailing newline; utm and province key stay empty.
- Assumption, verified: key, header, date, source and species WCT pass the readers; WCT counts in DUNC and folds into no CT; no WCT lift rule; WCT date floor is empty.
- Acceptance, folded: no test pins the shipped file empty; add a pinning test, a `lnk_config_verify` check, a WCT no-token test, the DB-tagged tests once, and the `hist_zones.csv` check.
- Owner forks kept under `## Open decisions` in task_plan.md: the species code, and the place.

## Files the plan names
inst/extdata/configs/default/overrides/observations_link.csv
inst/extdata/configs/default/config.yaml
inst/extdata/configs/default/wsg_species_presence_review.csv
inst/extdata/configs/default/parameters_fresh.csv
R/lnk_observation_records.R
data-raw/observations_link_check.R
data-raw/wsg_species_presence_check.R
data-raw/regen_provenance.R
research/species_presence.md
RUNBOOK.md
CLAUDE.md
NEWS.md
tests/testthat/test-lnk_observation_records.R
tests/testthat/test-lnk_config.R
