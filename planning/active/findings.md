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

## Handover (2026-12-07)

The build session stopped on an API error after committing 1b-1d's code and the `bcfishpass` before-build; a second session took the branch over, pushed it as it stood, and ran the rest.

## The pin: fresh v0.60.1 (1a)

- **Code read.** Every link call of `fresh::frs_habitat_classify()` (`R/lnk_pipeline_classify.R`, the only one; `habitat_variants_build.R` re-classifies through it) leaves `overwrite` at its default `TRUE`, which deletes the job's rows before writing, and `lnk_pipeline_classify()` drops `<schema>.streams_habitat_near_river` before the call. So no link path writes onto ground a fresh-written table already holds, and none can raise under 0.60.0's keys. `data-raw/compare_adms.R` calls `fresh::frs_habitat()` and is off the run path: named, not fixed.
- **Persist keys.** link's persist tables carry primary keys on `(id_segment, watershed_group_code)` (`streams_near_river` adds `measure, threshold, distance_max`) and are filled by plain INSERTs from the working tables, so every group already persisted had no duplicate on a key at least as strict as fresh's within a group.
- **Counts.** `dupkeys.csv`: the count query failed for the `bcfishpass` before-builds (they make no near-river table) and for the `default` before-builds (the query grouped near-river by `species_code`, which fresh's near-river key does not hold: it is `linear_feature_id, id_segment, measure, threshold, distance_max`). Both were fixed in `build.sh`; the 0.60.1 builds carry counts, and a duplicate there would have stopped the build itself, since fresh 0.60.0 refuses one.
- **Chosen: v0.60.1**, by the move's rule.

## Measured before (1a)

- **MORR steelhead rearing under `bcfishpass` against bcfishpass** (reference `v0.7.15-59-g7bafb952`, `model_run_id` 151): link 1,169.4 km, bcfishpass 1,176.0 km, gap −6.6 km (`morr_st_bcfp_before.csv`). The ~50 km of 2026-04-30 is gone. The reference's 33 MORR steelhead known rows equal link's copy (`known_rows_morr_st.txt`).
- **BABL sockeye known spawning**: 100.5 km (union of ranges) on BABL's lines.

## Test suite on fresh 0.60.1 (2026-12-07)

7,907 pass, 11 skip, 1 failure: `test-lnk_wsg_deps.R:33` counts every session's `lnk_deps_%` temp tables, and this move's build streams were seeding (`.lnk_wsg_deps_line()`) at the time. Alone it passes (4 of 4).

## Measured (1d, 1e), 2026-12-07

- **Keys absent:** MORR and BABL at main on 0.58.0 and at `b81c98c4` on 0.60.1 identical under both bundles (22 and 28 table-groups). No build at 0.60.1 holds a duplicate on fresh's keys (`dupkeys.csv`).
- **`bcfishpass` after:** rearing only, BABL CH +15.48, CO +2.58, ST +18.03; MORR ST +5.87; ELKR WCT +1.44; BULK CO +0.15; ADMS none. All the trigger (BULK and ELKR rebuilt with the trigger on `contain` equal the after-build; BABL and MORR have no rounding-only match for a listed species). MORR ST gap to bcfishpass −6.6 → −0.8 km.
- **`default` arms (spawning only):** BABL SK credited 96.64 (contain) → 97.73 (contain_round) → 97.76 (overlap) of 97.76 km on BABL's segments (2.7 km of the 100.47 km union lies in BABR). The trigger arm equals `default`.
- **Stall:** two concurrent `default` builds sat in `frs_near_river_walk` for hours; serially 4 to 5 min each. Builds re-run one at a time (`run_serial.sh`).

## Release checks (2026-12-07)

- `devtools::test()` on fresh 0.60.1: 7,907 pass, 11 skip, 1 failure explained above (passes alone).
- `devtools::check()`: 0 errors, 0 warnings, 3 notes, all on code and docs this branch does not touch (`setNames` in the access and mapping-code functions, `lnk_rollup_wsg.Rd` line widths, top-level files).
- `lintr` per file, line and linter against main: added lints are style in the evidence scripts, indentation in R/ and tests, one name over 30 characters (`.lnk_known_spawning_connect_check`), and "no visible function" for helpers this branch adds (lintr reads the installed link).
- `/code-check branch`: five rounds, ended on an enumeration of the 92 factual claims among the 388 prose and comment lines the branch added (`review-verdict.md`). Rounds 1 to 4 found claims written from what a driver printed or a plan said rather than from the file cited; round 4 found one inside round 3's fix (the stall account), which was cut back to observations. No code defect in any round.
 (owed after merge, on the owner's word): `default`'s range rule for known habitat

`default` matches a segment to a known-habitat range by exact containment (#584 kept it, owner at the plan gate). Measured on BABL and MORR (`data-raw/logs/known_habitat_573/`), `contain_round` credits BABL sockeye known spawning 97.73 of 97.76 km (96.64 today) and adds spawning in BABL PK 1.08, MORR CO 2.47, SK 0.47 km; `overlap` credits all of it and adds BABL SK 1.98, PK 1.97, CH/CO/ST 0.89 each, MORR CO 3.07, SK 1.59, PK 0.62 km. Neither moves accessible or rearing km. The decision: whether `default` sets `habitat_range_mode`, and to which value. The trigger (`known_spawning_connect`) changes nothing under `default`, since its overlay writes known spawning before connect.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `default_before` MORR: `LNK_RUN_LABEL accepts only A-Z a-z 0-9 . _ -` (a space in the label, from an invocation that left no header) | Re-run through `run_streams.sh` / `build.sh`, which label `link584-<label>` |
| Duplicate-key query: `streams_habitat_near_river` absent under `bcfishpass`; `species_code` not a near-river column | `build.sh` checks the table exists and groups near-river on fresh's own key |
| `measure.R`: `n_segments` read as `integer64` bits | Cast `count(...)::int` |
| Two concurrent `default` builds stalled in fresh's near-river walk (hours, CPU-bound) | Stopped, backends terminated; the rest built one at a time with a 30 min statement bound (`run_serial.sh`) |
| `test-lnk_wsg_deps.R:33` failed during the builds (another session's `lnk_deps_%` temp tables) | Passes alone; not a defect of this branch |
