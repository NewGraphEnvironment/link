## Checklist read

- Index of applicable headings: read.
- `code-check.md`: the prose of the H3s under `## Mechanisms` (table rows skipped), and "Documentation Staleness".
- `code-check-python.md`: read in full. `HEAD` holds no Python.
- Other headings: none opened. `HEAD` changes only Markdown.

## (1) The last commit, `a6fe3a52`

Every sentence it wrote or changed in `CLAUDE.md` (two places), `RUNBOOK.md`, `research/minimal_network.md` and `research/access_columns.md` holds. Checked:

- The lift values at 0.78.0 (BT 1; salmon and steelhead 5 since 1990; KO and RB paused), from `git show v0.78.0:inst/extdata/configs/default/`.
- The current values in `parameters_fresh.csv`, `parameters_barrier_lifts.csv` and `species_modelled.csv`.
- The fallback holder, from `.lnk_sql_gradient_held()`.
- The UTC dates, from the run stamps under `data-raw/logs/access_disagree_349/`.

## (2) Further present-tense copies

- F2, F4, F5, F6: none found.
- F1 and F3: the three below. None was touched by `HEAD`.

## Findings

1. **[fragile] `RUNBOOK.md:2704-2705` (F3).** "Since 0.93.0 a group holds only the gradient positions it owns". This is the same overstatement round 3 reported at line 3793 (its F4), in another copy. `.lnk_sql_gradient_held()` (`R/lnk_barriers_unify.R`) also gives a group a position it does not own, where the owner would never hold it and this group is the lowest-coded modelled scanner. `RUNBOOK.md` §5 (lines 839-843) and the sentence `HEAD` wrote at line 3793 both say so.
   - Rule: `code-check.md`, "Documentation Staleness".

2. **[fragile] `research/output_vocabulary.md:34` (F1).** The table of what differs "between the shipped configs" gives `default`'s BT lifts as "BT and DV, any date". Since #535, `default` also lifts BT on two salmon records since 1990 (`parameters_barrier_lifts.csv`). The row's `parameters_fresh.csv` species list is now `BT` alone, and DV counts only where `species_pooling.csv` pools it into BT. The file is headed "Verified: 2026-11-23", before #535, but the table is written in the present tense.
   - Rule: `code-check.md`, "Documentation Staleness".

3. **[fragile, low] `research/species_presence.md:131` (F1).** "whether a record seen above a natural barrier lifts it is `parameters_fresh.csv`'s `observation_threshold`", followed by "1 for BT, RB and WCT". The numbers match that file, but it is no longer the only place a lift is decided: BT also lifts on two salmon records since 1990, from `parameters_barrier_lifts.csv` (#535). The paragraph never mentions that rule.
   - Rule: `code-check.md`, "Documentation Staleness".
