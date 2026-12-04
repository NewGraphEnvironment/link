# Findings — Backlog move 12: Thresholds from knowledge's published table, MAD everywhere, and the PARS vignette (#480)

## Issue context

**If we do it:** `default_tuned` reads knowledge's versioned thresholds, a MAD-everywhere bundle is proven on five groups, and the vignette shows the difference. **If we never do:** link keeps a second calibration harness beside the evidence it reads.

**No longer waiting** (2026-12-03): the owner decided in knowledge's baselines review that knowledge's tuning sets link's flow numbers, link reading `data/thresholds.csv`; link's size-matched use rate is reported beside it as a check. The owner also asked for batch 18 (#387, #389) to go ahead now on today's minima. Chinook's literature baselines are knowledge's own issue.

Move 12 of link's backlog, [`planning/backlog.md`](../blob/main/planning/backlog.md). Run `/planning-init <this issue>`: one phase per batch, one PR. `/gh-pr-merge` ticks the move on merge.

## Batch 17: Thresholds from knowledge's published table

**Why here:** `default_tuned`'s thresholds file, read from one published table.

#346 (`default_tuned` takes its thresholds from knowledge's published, versioned table and link retires its per-threshold ladders), #343 (GR, RB and KO MAD minima on wet's discharge) and #322 (WCT thresholds from observations). knowledge's `data/thresholds.csv` is published (run 20261104) with rows for all four. Touches `inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv`, `data-raw/habitat_variants_*.R`, `data-raw/habitat_validate.R`, `research/habitat_thresholds.md`. Gate: which method sets link's flow numbers; the table version pinned.

knowledge waits on it, and it waits on knowledge: knowledge's baselines track decides with link which method sets link's flow numbers before #346 reads `data/thresholds.csv`, and knowledge's grayling evidence issue files grayling's proposed `default` beside #343.

| issue | title |
|---|---|
| #346 | Threshold calibration read from published evidence, on the province-wide default run |
| #343 | Re-tune default_tuned's GR, RB and KO MAD minima on wet's discharge |
| #322 | Calibrate WCT habitat thresholds from observations, scored on held-out groups |

## Batch 18: MAD everywhere on wet's flows

**Why here:** one five-group build.

#387 (report the stream lines whose model reads a flow the bundle's discharge source does not have) and #389 (a `default_mad` bundle: MAD in every group on wet's flows, proven on five groups). Touches `R/lnk_preflight_discharge.R`, `R/lnk_log.R` (a log column), a new `inst/extdata/configs/default_mad/`, `inst/extdata/vocabulary.csv`. Gate: the same flow decision as batch 17. One five-group build on the dispatcher.

| issue | title |
|---|---|
| #387 | Report the stream lines whose model reads a flow the bundle's discharge source does not have |
| #389 | default_mad: MAD in every group on wet's flows, proven on five groups |

## Batch 19: The PARS vignette

**Why here:** #342 shows batch 17's values.

#390 (the vignette's data cannot be rebuilt once the two configs segment differently: take geometry from one schema and join the other by measure overlap) and #342 (`default` against `default_tuned` for bull trout in the Parsnip, side by side). Touches `data-raw/wsg_vignette_data.R`, `vignettes/`, `inst/vignette-data/`, `data-raw/readme_figure.R`. No gate; #342 shows batch 17's values.

| issue | title |
|---|---|
| #390 | The PARS vignette data cannot be rebuilt once the two configs segment differently |
| #342 | Vignette: default against default_tuned for bull trout in the Parsnip, side by side |

## Measured while planning (2026-12-03)

- knowledge's `data/thresholds.csv` at tag `v0.7.0` (main `8bb4b42a`): 43 rows, columns `rule_id`,
  `species_code`, `stage`, `status`, `component` (`size`, `gradient`, `exception_q`, `exception_d`),
  `link_parameter`, `river_measure` (`discharge` on the 14 near-river rows, blank elsewhere), `model`, `value`,
  `holds_196`, `rule_196`, `rule_flow`, `near_river_scope` (`both` on BT spawning, CH, CO and ST rearing, blank
  elsewhere; the planning pass misread both columns as blank, the plan review caught it), `evidence_version` (`knowledge/fdis/v3`),
  `link_run_uid` (`20261102_203300-60ab009d`), `config` (`default`), `link_tokens`
  (`cut-min acc-v5 grad-seg q-fwapg`). knowledge's 0.6.0 NEWS: `config` is the bundle whose parameter names
  the values are given in; the run was tuned on the minimal network.
- The bucket holds no thresholds set: `aws s3 ls s3://fresh-bc/knowledge/` lists `fdis/` and `nuseds/` only.
  knowledge's `scripts/0325-publish.R` would upload `knowledge/thresholds/v1` with a manifest on the owner's word.
- link chooses `cw` or `mad` per watershed group (`parameters_habitat_method.csv`, 188 rows in `default`, all
  `cw`; an unlisted group is `cw`). fresh applies a rule-level `mad:` on a `cw` group
  (`R/lnk_discharge.R`, `.lnk_discharge_read_rules()`), but `lnk_rules_build()` emits none today.
- The vocabulary's flow spec is `discharge_source` and `discharge_fill` (`.lnk_vocabulary_spec_flow()`), and its
  header excludes threshold tuning and width against flow from every token.
- `default_tuned` departs from `default` today in BT (spawn and rear MAD 0.043, rear gradient 0.1349), GR (MAD
  0.96 / 0.97), KO (spawn MAD 0.57) and RB (MAD 0.011 / 0.019); the other rows equal `default`'s.
- `data-raw/habitat_validate.R`, `habitat_validate_inputs.R`, `habitat_variants_score.R` and
  `query_habitat_thresholds_fiss.R` read absences through `LNK_KNOWLEDGE_DIR` (a local clone).
- `data-raw/wsg_vignette_data.R:84-103` holds the segmentation guard #390 removes.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Read `river_measure` and `near_river_scope` as blank from a summary that did not print them | Counted them with `collections.Counter`; plan review's finding |
