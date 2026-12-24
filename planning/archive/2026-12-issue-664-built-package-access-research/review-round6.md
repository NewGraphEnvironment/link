## Checklist read

- `ck1/index`: read (every heading and first sentence).
- `ck1/code-check.md`: the section "Documentation Staleness".
- Commit reviewed: `e19b00af`. No test suite run, no database touched.

## Checked and true

Both corrected sentences hold.

- `RUNBOOK.md` §5, the second lift rule is "inherited by every bundle that extends `default`, directly or through a parent; `bcfishpass` declares none". Only `default/config.yaml` declares `parameters_barrier_lifts`. `default_mad`, `default_minimal`, `default_minimal_mad`, `default_parent`, `default_tuned` and `default_tuned_xing` reach `default` through `extends:` and declare no entry of their own, and `.lnk_config_merge()` keeps a parent's `files:` entries the child does not name. `bcfishpass`, `default_extrabreaks` and `default_rearbreaks` are `extends: ~` and declare none.
- `research/output_vocabulary.md:34`, "BT, and DV where it is pooled into BT, any date; also two salmon records since 1990 (#535)": BT's `parameters_fresh.csv` row lists `observation_species` = `BT` with an empty date floor, and `species_pooling.csv` pools DV into BT only in the scopes marked `yes`. The lift rule file's one row is BT `salmon`, CH;CM;CO;PK;SK, 2, 1990-01-01.

## Findings

1. **[fragile] `research/output_vocabulary.md:124-125`** (not a line this commit changed; same file, same fact). "Species pooling. `species_pooling.csv` is read by the validator only, never by the pipeline", listed under "What stays out of tokens". Both parts are false, and the first contradicts the corrected cell at line 34.
   - The pipeline reads it: `.lnk_observation_species_map()` (`R/lnk_observation_records.R:54-56`) resolves pooling for the record rule, which is how DV records come to lift BT.
   - It enters the tokens: that map is hashed into the `cut` spec (`.lnk_record_rule_digest()`, `R/lnk_vocabulary.R:223`, where the break order holds `observations`) and read into the `acc` spec (`R/lnk_vocabulary.R:293`).
   - Rule: `code-check.md`, "Documentation Staleness".
