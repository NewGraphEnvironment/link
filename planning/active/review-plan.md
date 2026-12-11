# Plan review for #553 (move 29), 2026-12-11, before the baseline

Blockers raised: 2
Owner forks: 2

A Plan-type review read the drafted plan against #553, #516, #590, the knowledge repository's `research/kokanee_sockeye.md` and the code. Each finding was probed before it was folded or declined.

## Blockers

- **B1. m4 cannot `load_all()` link here:** fresh 0.57.1 in the shared library against DESCRIPTION's 0.60.1 floor (probed: `packageVersion("fresh")` 0.57.1). Folded: Phase 1, and R runs from `~/Projects/repo/.rlib-584-v0601` (fresh 0.60.1 alone); the build stops and asks if that library is gone.
- **B2. m4's fwapg reads unhealthy and the disk is at 16 GB free** (probed: `docker ps` shows `fresh-db` and `fresh-db-rebuild` "unhealthy"; `df` 16 GB). Folded: Phase 1's database gate, re-checked before each build, and scratch schemas dropped as soon as the comparison is written.

## Scope and owner forks

- **S1. Adopting knowledge's rule is the owner's** (#516's question 3), not mechanism. Folded: open decision 1.
- **S2. Question 1a was both decided and open.** Folded: it is decision 2 only.
- **S3. A yes to 1b does not fit this PR.** Folded: this PR stays `KO` only, a yes files its own issue.
- **S4. Decision 6 (now 7) forced a stop mid-build.** Folded as option (b): the owner accepts a rule for the eleven calls at the gate, with the one-question alternative named.

## Assumptions

- **A1. The re-run cannot move the answer:** the rule gives 126 / 11 from both the 0.89.0 and the 2026-12-04 measures. Folded: the gate decides the final eleven; the re-run confirms and refreshes stories.
- **A2. The 501 measures were taken at 0.89.0, not 0.95.1** (probed: `stamp.txt` 2026-11-23; md5 `234bf7d848428d2fde292946b9cac88d`). Folded: md5 check.
- **A3. Explicit `PG*` does nothing** (connections hard-coded). Folded.
- **A4. `species_presence.md` is 2,820 prose words, not 3,594.** Folded: the reason for the new file restated (about 180 words of headroom).
- **A5. Two proof states, for a different reason.** Folded.

## Tokens

Only `acc` moves (cut spec reads the record-rule digest, which never reads `cfg$species`); five `default`-family bundles move; `default_minimal` re-models before `default_parent`. Folded into Decided and Owed.

## Gaps

- **G1.** `test-lnk_pipeline_species.R:121-133` and `test-lnk_vocabulary.R:546-552` fail once KO is modelled (probed: both read). Folded, with `devtools::document()`.
- **G2.** Retire `acc-v9`. Folded.
- **G3.** Checksums sit under `provenance:` (probed: `config.yaml:269,310`); `NEWS.md` has no development heading (probed). Folded.
- **G4.** Stale lines in `research/species_presence.md`, `RUNBOOK.md:2011`, `default_mad/README.md:23`, `research/habitat_thresholds.md:11`. Folded.
- **G5.** No province-wide scale. Folded into Phase 2.
- **G6.** No instruction when the gate was never held. Folded into Phase 1.

## Ordering and acceptance

- **O1.** Seed the tracker once, before any decision. Folded.
- **O2.** `acc-v10` committed before a ship build. Folded.
- **X1.** `after/` without a seed cannot read the tracker. Folded: acceptance restated on `summary.csv`, `disagreements.csv` and the tracker CSV.
- **X2.** Assert `cut`, `grad`, `flow` unchanged. Folded.
- **X3.** Segments are expected to move; add a group where KO's gradient cuts alone. Folded.

## Files the plan names

inst/extdata/configs/default/species_modelled.csv
inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv
inst/extdata/configs/default/wsg_species_presence_review.csv
inst/extdata/configs/default/config.yaml
inst/extdata/configs/default_mad/README.md
inst/extdata/vocabulary.csv
R/lnk_pipeline_species.R
R/lnk_presence_measures.R
R/lnk_vocabulary.R
R/lnk_observation_records.R
man/lnk_pipeline_species.Rd
data-raw/wsg_species_presence_check.R
data-raw/logs/presence_check_501/measures.csv
data-raw/logs/presence_check_542/measures.csv
tests/testthat/test-lnk_config.R
tests/testthat/test-lnk_pipeline_species.R
tests/testthat/test-lnk_vocabulary.R
tests/testthat/test-lnk_log.R
RUNBOOK.md
research/species_presence.md
research/habitat_thresholds.md
research/README.md
NEWS.md
CLAUDE.md
