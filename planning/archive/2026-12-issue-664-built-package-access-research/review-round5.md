## Checklist read

- `ck1/index`: read (every heading and first sentence).
- `ck1/code-check.md`: the section "Documentation Staleness".
- Commit reviewed: `bdfeaf6f`. No test suite run, no database touched.

## Checked and true

- `RUNBOOK.md` §8c, "one group holds each gradient position, its owner or, where the owner would never hold it, another that scans the line (§5)": matches `.lnk_sql_gradient_held()` (`R/lnk_barriers_unify.R`). "One holder per position" is inside §5, so the reference points at the passage.
- `research/species_presence.md`, "BT has a second rule in `parameters_barrier_lifts.csv`: two salmon records since 1990 (#535)": matches the file's one row (BT, `salmon`, CH;CM;CO;PK;SK, 2, 1990-01-01).
- `research/output_vocabulary.md`, "also two salmon records since 1990 (#535)": matches the same row.
- Inheritance (none of the three sentences states it): only `default/config.yaml` declares `parameters_barrier_lifts`, and no bundle that extends `default`, directly or through a parent, declares it or `parameters_fresh`. So `default_tuned`, `default_tuned_xing`, `default_parent`, `default_minimal`, `default_minimal_mad` and `default_mad` get the second rule. `bcfishpass`, `default_extrabreaks` and `default_rearbreaks` (`extends: ~`) do not.

## Outside this commit (not a finding against it)

- `RUNBOOK.md` §5, the lines just above "One holder per position", lists the second rule as inherited by `default_tuned`, `default_parent` and `default_minimal`. It leaves out `default_mad`, `default_minimal_mad` and `default_tuned_xing`. The branch does not touch that sentence. Rule: `code-check.md`, "Documentation Staleness".

## Findings

1. **[fragile] `research/output_vocabulary.md:34`.** The corrected cell still reads "BT and DV, any date" for `default`'s BT lifts. DV records do not lift BT everywhere. `default/parameters_fresh.csv` gives BT `observation_species` = `BT` alone. DV counts as BT only where `default/species_pooling.csv` pools it: Fraser, Mackenzie, Columbia, Kootenay and Skeena above Hazelton are `yes`; the rest of the Skeena is `no`; unlisted regions are not pooled. `research/species_presence.md:131` says so itself: "BT lifts count DV records only where the tracker pools DV into BT". Round 4's finding 2 named this half of the cell too, and only the salmon half was fixed.
   - Rule: `code-check.md`, "Documentation Staleness".
