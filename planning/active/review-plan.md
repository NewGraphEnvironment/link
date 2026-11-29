# Plan review for #534 (backlog move 22), 2026-11-29

Blockers raised: 2
Owner forks: 4

A Plan agent read the draft against #534, #523, #516, #515 and the code at `origin/main` (67e164ae, link 0.95.1). Each finding below was probed before it was folded in or declined.

## Blockers

- **B1. Unpausing KO breaks tests the draft did not list** (`test-lnk_vocabulary.R:373-379` adds `cfg$species_paused` back, which adds nothing once KO is unpaused; `test-lnk_config.R:620-640`; `test-lnk_pipeline_species.R:121-133`; `test-lnk_log.R:745`; `test-lnk_vocabulary.R:94-107`; `test-lnk_csv_sync.R:66-78`). Probed: `:373-379` and `:745` read as stated. Folded into Phase 4.
- **B2. Under (a), `/gh-pr-merge` step 8 stages only `NEWS.md DESCRIPTION`**, so a hand-run fill would be left out of the release commit and the tag would say `next`. Probed: soul `skills/gh-pr-merge/SKILL.md:2258-2266`. Folded into "Decided at the gate" (the mechanics of (a)) and into the owed items; the soul issue links the open soul issue "Parallel builds in one repo bump the same version".

## Gaps

- **G1.** `data-raw/` is build-ignored (`.Rbuildignore:7`), so the fill's test must drive an internal function in `R/`. Folded.
- **G2.** `next` is safe for the weekly sync (compares specs only) and for knowledge (reads token and axis); the reader does not check `retired`, so a typo would retire a token; the test invariants, the append-only check, RUNBOOK `:1118`, `sync_bcfishpass_csvs.R:368-369`, the roxygen and `CLAUDE.md:393`, `:414` state the old rule. Folded into Phase 1.
- **G3.** Provenance checksums in `default/config.yaml`. Folded into Phases 2 and 3.
- **G4.** Docs that say KO is paused. Folded into Phase 4.
- **G5.** The presence check needs `--evidence=data-raw/logs/presence_check_402/evidence` and `--seed-tracker`. Folded.
- **G6.** The middle build state needs a temporary `acc` row and `LNK_GUARD_DOWNSTREAM=warn`; build a group with no salmon cell. Folded.
- **G7.** NEWS has no development heading. Folded into Phase 5.

## Assumptions

- **A1.** The re-run sees #479's barriers only if `fresh_default` was rebuilt at 0.93.0 or later. Folded as a check.
- **A2.** Only `acc` moves under decision 2 (a). Probed: `R/lnk_observation_records.R:262-273` sets every presence column to `t` before hashing. Folded as a decision, not a check.
- **A3.** `next` does not prevent two `acc-v9` names; the backlog order does. Folded.
- **A4.** The provincial range layer is not independent of the records; zotero MCP failed this session. Folded.

## Open decisions

- Decision 1's mechanics are mechanism, decided in the plan; the choice of (a), (b) or (c) stays the owner's.
- Decision 2 gains the fork on `KO` records in known sockeye lakes (37 groups, 10 with no record above a barrier).
- Decision 3 rewritten with its real result. Probed on `presence_check_501/measures.csv`: the proposed rule adds 132 of 137, leaving DRIR, MCGR, OSPK, PARA, STUR; alternatives and the native-against-introduced question added.
- Decision 4 unchanged.

## Ordering

- O1 (KO to `t` before the re-run), O2 (clear `reason` and `date`), O3 (CARP's removal deletes its overlay row). Folded.

## Scope

- **S1, declined:** land batch 30 as its own PR. Moves land as one PR each, and under (a) this PR's release is the first fill, which exercises it.
- S2 (keep #515 and #516 together): agreed.

## Acceptance

- Reworded what batch 30's tests go red against; added the batch 31 acceptance list. Folded into Validation.

## Files the plan names

inst/extdata/vocabulary.csv
R/lnk_vocabulary.R
man/lnk_vocabulary_read.Rd
tests/testthat/test-lnk_vocabulary.R
tests/testthat/test-lnk_config.R
tests/testthat/test-lnk_pipeline_species.R
tests/testthat/test-lnk_log.R
tests/testthat/test-lnk_csv_sync.R
tests/testthat/test-dictionaries.R
data-raw/vocabulary_version_fill.R
data-raw/sync_bcfishpass_csvs.R
data-raw/wsg_species_presence_check.R
data-raw/logs/presence_check_501/measures.csv
data-raw/logs/rb_return_501/build.sh
inst/extdata/configs/default/species_modelled.csv
inst/extdata/configs/default/species_pooling.csv
inst/extdata/configs/default/wsg_species_presence_review.csv
inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv
inst/extdata/configs/default/overrides/wsg_species_presence.csv
inst/extdata/configs/default/config.yaml
R/lnk_pipeline_species.R
man/lnk_pipeline_species.Rd
R/lnk_observation_records.R
R/lnk_presence_measures.R
R/lnk_presence_check.R
CLAUDE.md
RUNBOOK.md
NEWS.md
research/species_presence.md
research/species_paused.md
research/output_vocabulary.md
