# Findings — Backlog move 34: Known habitat in classify and connect, at a new fresh pin (#584)

## Issue context

**If we do it:** link passes the bundle's known habitat to fresh as fresh v0.59.0 now allows, in the overlay's range rule and in the connectivity step, so we learn what the Babine sockeye known spawning and the Morice steelhead rearing against bcfishpass recover, and the provincial runs read the fresh it pins. **If we never do:** both keep exact containment and fresh's internal connectivity call, and segments a fraction of a metre off a known range, or known spawning that bcfishpass reads as a rearing trigger, are never credited.

Backlog move 34 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 34.

### Batch 44: Known habitat in classify and connect, at a new fresh pin

**Why here:** one fresh pin and one pre-run gate pay for both, and both hand the bundle's `user_habitat_classification` to fresh. fresh v0.59.0 shipped the overlay's `range_mode` and the exported `frs_habitat_connect(known =)`; v0.60.0 gives the tables fresh writes a unique key, and v0.60.1, the latest at this pass, adds a fresh test pinning the four internals link calls.
**Touches:** `DESCRIPTION`, `R/lnk_pipeline_classify.R`, `R/lnk_pipeline_connect.R`, `R/lnk_habitat_gate.R`, `R/lnk_preflight_fresh.R`, `R/lnk_config.R`, `tests/testthat/test-lnk_config.R`, `inst/extdata/configs/dictionary_parameters_fresh.csv`, `inst/extdata/configs/README.md`, `data-raw/pretest_inputs.csv`, `tests/testthat/test-lnk_pipeline_classify.R`, `tests/testthat/test-lnk_pipeline_connect.R`, `tests/testthat/test-lnk_habitat_gate.R`, `tests/testthat/test-lnk_preflight_fresh.R`, `inst/extdata/configs/bcfishpass/config.yaml`, `inst/extdata/configs/default/config.yaml`, `RUNBOOK.md`, a new `data-raw/logs/known_habitat_573/`
**Decided at the gate (to decide):** the pin (0.60.1 once link's working tables are shown to hold no duplicate key, else 0.59.0); each bundle's `range_mode`, `"contain"` when absent; which bundles pass known spawning to connect (`bcfishpass` for parity; `default` the owner's call, since it moves output). The range rule reaches the habitat gate through `.lnk_habitat_gate_overlay(cfg, loaded)`, so no caller of `lnk_habitat_gate()` changes. MORR ST rearing is measured first as it stands today. Waits on move 33 (merged, v0.107.0); move 17 waits on this move.

| issue | title |
|---|---|
| #573 | Opt the known-habitat overlay and habitat gate into fresh's range rules |
| #132 | Thread known_habitat through lnk_pipeline_classify once fresh ships it |

(fresh issue numbers in the body are written here in words: this file names no other repo's issue.)

## Exploration (2026-12-06)

- fresh tags on origin: v0.60.1 is the latest; link pins v0.58.0 (`DESCRIPTION` floor and `Remotes:`).
- fresh v0.59.0: `frs_habitat_overlay(range_mode = c("contain", "contain_round", "overlap"))`, bridged joins only; the predicate is `.frs_range_pred()` in fresh's `R/utils.R` (contain: exact `>=`/`<=`; contain_round: both sides `round(x::numeric)`; overlap: `s.urm > k.drm + 0.01 AND s.drm < k.urm - 0.01`).
- fresh v0.59.0: exported `frs_habitat_connect(conn, table, habitat, species, params, params_fresh, known = NULL, known_col = "spawning", known_species = NULL, known_upstream = NULL, range_mode = "contain", verbose = TRUE)`. `.frs_run_connectivity()` is now a seven-formal wrapper calling it with no `known`. `known` needs `blue_line_key`, both measures, `species_code` and `known_col`; the streams table needs `blue_line_key` and both measures. Known spawning counts only for species with `cluster_rearing` (and in `known_species`); it never sets `spawning`.
- fresh v0.59.0's bundled `parameters_fresh.csv` changes do not reach link: link passes its own `params_fresh`.
- fresh v0.60.0: unique keys on the tables fresh writes (`frs_habitat_classify()`'s long table on `(linear_feature_id, id_segment, species_code)`, near-river on that plus `measure, threshold, distance_max`); a table already holding duplicates is refused before anything is deleted; `overwrite = FALSE` over held ground raises. Persist tables with their own unique key keep it.
- fresh v0.60.1: a fresh contract test of the four internals link calls; no exported change.
- fresh `R/` files changed v0.58.0 → v0.60.1: `frs_break`, `frs_channel_width`, `frs_cluster`, `frs_db_conn`, `frs_feature_index`, `frs_habitat`, `frs_habitat_classify`, `frs_habitat_overlay`, `frs_near_river`, `frs_network_segment`, `frs_order_child`, `utils`.
- link today: `lnk_pipeline_classify()` calls `frs_habitat_overlay()` with no `range_mode`, gated on `apply_habitat_overlay` (default TRUE; `bcfishpass` sets `no`, so the overlay never runs there). `lnk_habitat_gate()` writes the overlay to a temp table and keeps a flag by exact containment (its own SQL, line ~107). `.lnk_habitat_gate_overlay(cfg, loaded)` is what `lnk_pipeline_run()`, `wsg_recompute_one.R` (through `getFromNamespace`) and `habitat_variants_build.R` pass. `lnk_pipeline_connect()` calls `.frs_run_connectivity` through `getFromNamespace`. `lnk_pipeline_prepare()` writes `<schema>.user_habitat_classification` whenever the bundle declares it (an empty typed stub when header-only).
- `dictionary_parameters_fresh.csv`'s `cluster_*` rows cite `fresh/R/frs_habitat.R:<line>` and `R/lnk_pipeline_connect.R:107`, which move with this change.
- `data-raw/pretest_inputs.csv` maps fresh's `frs_habitat.R`, `frs_habitat_overlay.R`, `frs_cluster.R` to `segments`, `utils.R` to `any`; `frs_network_segment.R`, `frs_channel_width.R`, `frs_feature_index.R` are `none`, cited at v0.44.0/v0.46.0.
- `research/dimensions_audit.md` and `research/bcfishpass_comparison.md` cite a ~50 km MORR ST gap from 2026-04-30, not re-measured.

## Errors Encountered

| Error | Resolution |
|-------|------------|
