# Findings — Backlog move 37: A minimal-network bundle on wet's discharge with the fill (#601)

## Issue context

**If we do it:** a minimal-network build reads wet's discharge with the main-stem fill, the flows `default_tuned` classifies on, so the knowledge repository can retune its published flow thresholds on the discharge they are used with. **If we never do:** every minimal-network run reads fwapg's discharge unfilled (`q-fwapg`), and the retune has no link build to start from.

Backlog move 37 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 37.

## Batch 50: A minimal-network bundle on wet's discharge with the fill

**Why here:** one bundle and one build give the knowledge repository's flow retune the discharge it is to be tuned on.
**Touches:** `inst/extdata/configs/default_minimal/config.yaml`, a new `inst/extdata/configs/default_minimal_wet/config.yaml` (the plan names it), `inst/extdata/vocabulary.csv`, `tests/testthat/test-lnk_config.R`, `tests/testthat/test-lnk_vocabulary.R`, `RUNBOOK.md`, a new `data-raw/logs/minimal_wet_598/`
**Decided at the gate:** a new child of `default_minimal` or the two keys on `default_minimal` itself; which method table the bundle reads, since the fill reaches only groups whose classification reads discharge and `default`'s table puts every group on `cw` (the knowledge repository's retune is to name it); the provincial run's decisions, on the operator's word.

It waits on moves 34 and 29, which edit its test and vocabulary files.

| issue | title |
|---|---|
| #598 | A minimal-network bundle that reads wet's discharge with the main-stem fill |

## Member #598

**If we do it:** a run on the minimal network reads wet's discharge with the main-stem fill, the flows `default_tuned` classifies on, so the knowledge repository's flow-retune issue can retune its published flow thresholds on the discharge they are used with. **If we never do:** every minimal-network run reads fwapg's discharge unfilled (`q-fwapg`), and the retune has no link build to start from.

## Problem

`default_minimal` sets neither `discharge_source` nor `discharge_fill`, so it inherits `default`'s: fwapg's `fwa_stream_networks_discharge`, unfilled. The two bundles that read wet's annual pick with the fill (`q-wet-fill`: `discharge_source: wet`, `discharge_fill: true`) are `default_tuned` and `default_mad`, both on the full network. the knowledge flow-retune issue's first task is a link run on wet's discharge on the minimal network with link's main-stem fill.

wet documents the join this rests on (a wet issue): fresh's breaks carry each parent's `linear_feature_id`, so every segment of a network cut from the FWA takes its FWA line's annual pick by that key, exactly where wet has a row.

## Proposed

- [ ] A minimal-network bundle (a new `default_minimal` child, or keys on `default_minimal` itself) that sets `discharge_source: wet` and `discharge_fill: true`, on the current cut token.
- [ ] Say which groups the fill reaches, and pick the method table to match. `.lnk_discharge_fill_applied()` fills only groups whose classification reads discharge: the method table puts them on `mad`, or the rules read discharge there. `default`'s `parameters_habitat_method.csv` puts all 188 of its rows on `cw`, and its `rules.yaml` carries no `mad:`, so a child of `default_minimal` that changes only the two keys fills a group only where a near-river pair is measured by discharge. `default_tuned`'s table puts all 246 groups on `mad`. Whether the retune reads the minimal network under `default`'s table or `default_tuned`'s is for the knowledge flow-retune issue to say.
- [ ] A provincial run of it, named in the knowledge flow-retune issue.

## Exploration (2026-12-13, at `81f790bb`, fresh 0.60.1 from a scratch library)

- Tokens: `default` `cut-full-top-5 acc-v10 grad-seg q-fwapg`; `default_minimal` `cut-min-2 acc-v10 grad-seg q-fwapg`; `default_tuned` and `default_mad` `cut-full-top-5 acc-v10 grad-seg q-wet-fill`. So a `default_minimal` child with the two keys resolves `cut-min-2 acc-v10 grad-seg q-wet-fill` from existing rows.
- `.lnk_discharge_read_rules()`: FALSE for `default`, `default_minimal`, `default_mad`; TRUE for `default_tuned` (its own dimensions put CH's near-river pair on every rear rule, measured by discharge).
- `.lnk_discharge_fill_applied(cfg, aoi)` is the knob and `.lnk_discharge_read()` (a `mad` group, a rule-level `mad:`, or a near-river pair measured by discharge). Under `default`'s all-`cw` table and rules it is FALSE in every group, so the fill never runs; prepare still joins discharge from the bundle's source.
- The export (`R/lnk_scenario_export.R`) takes `fill` from the run's logged `discharge_fill`, so an all-`cw` wet build exports wet's discharge unfilled.
- The knowledge repository's flow-retune issue asks for "wet's discharge on the minimal network (the network the published run used), with the main-stem fill link applies"; its evidence build reads each visit's flow from wet's table itself, and the published thresholds were tuned on `default_minimal`'s run of 2026-11-02 (`q-fwapg`). Its owner comment (2026-12-11) leaves the method table to that issue.
- Places that enumerate bundles: `test-lnk_config.R` (provenance over every directory; the paused-species loop lists names), `test-lnk_vocabulary.R` (resolve test lists names), `test-lnk_log.R` (column union over every directory), `data-raw/audit_configs.R`. `default_parent`, `streams_parent_build.R` and `pretest_run.sh` name `default_minimal` by name, none any child of it.
- The pre-run gate maps bundle files by `inst/extdata/configs/{config}/...` patterns (`data-raw/pretest_inputs.csv` rows 105 to 114).
