# Plan review of #674 (backlog move 51), 2026-12-25

Blockers raised: 0
Owner forks: 0

A Plan agent read the draft plan against the issue, #669, #668 and the code. Each finding was checked against the code or a read-only run against the local fwapg before it was folded.

## Findings

- **Gap: the installed link is far behind the repo (0.78.1), so `library(link)` or `link::` reads old configs; and the plan did not say how to get the `acc-v11` digest.** Verified (installed version read). Folded: `load_all(".")` in every R command, and the spec call.
- **Gap: the tracker row's format was open, and the seeded run rewrites the file with `write.csv`.** Verified: the file round-trips byte for byte; the rule and evidence sentences are as given. Folded: the nine fields, their quoting and place. The separate drafting run is dropped, since its one sentence is now in the plan.
- **Gap: more statements in `research/species_presence.md` go false than the plan named** (status line, overlay and tracker counts, the flagged-cells sentence, the rule section). Verified by reading them. Folded.
- **Ordering: the one commit was in the preamble and not in the checklist.** Folded: a commit step before the check run, with the tests and lint before it.
- **Acceptance: "report every row no longer flagged" would send the builder through 261 rows.** Verified in memory: 0 added, 0 refreshed, 261 not flagged, 357 rows, 96 flagged (the `presence_check_516/after` set plus NAZR `co`). Folded as the expected output.
- **Acceptance: the `config_hash` move was claimed and never proved.** `.lnk_config_hash()` exists (`R/lnk_log.R`). Folded into the snapshot and the proof.
- **Scope: nothing to add or cut.** `default_parent`'s README and `research/output_vocabulary.md` still say `acc-v5`, from before this move; left alone.

No findings under Blocker or Assumption.

## Files the plan names

```
inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv
inst/extdata/configs/default/config.yaml
inst/extdata/configs/default/wsg_species_presence_review.csv
inst/extdata/vocabulary.csv
tests/testthat/test-lnk_vocabulary.R
tests/testthat/test-lnk_log.R
tests/testthat/test-lnk_csv_sync.R
inst/extdata/configs/default_mad/README.md
inst/extdata/configs/default_minimal_mad/README.md
inst/extdata/configs/default_tuned_xing/README.md
inst/extdata/configs/default_parent/README.md
research/output_vocabulary.md
data-raw/wsg_species_presence_check.R
data-raw/logs/presence_check_402/evidence
data-raw/logs/presence_check_516/after/disagreements.csv
data-raw/logs/presence_check_669
R/lnk_vocabulary.R
R/lnk_presence_check.R
R/lnk_log.R
DESCRIPTION
research/species_presence.md
research/habitat_thresholds.md
CLAUDE.md
.github/workflows/sync-bcfishpass-csvs.yml
```
