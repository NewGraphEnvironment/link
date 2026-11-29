# Findings — Backlog move 21: fresh 0.57.0 (#533)

## Issue context

Move 21 of link's backlog. Waits on nothing; lands before move 17, so the provincial builds run at the pinned fresh. One batch (29), one member (#511).

**Touches:** `DESCRIPTION`, `R/lnk_discharge.R`, `R/lnk_config.R`, `R/lnk_rollup_wsg.R`, `data-raw/pretest_inputs.csv`.

**Decided at the gate:** whether reservoirs in `lake_rearing` move a token.

#511 lists four changes fresh 0.57.0 brings: `lake_rearing` counts reservoirs; `frs_col_join()` types subquery columns from the source; the rules read under `LC_CTYPE=C` returns nothing; stale roxygen in `lnk_rollup_wsg.R`.

## Measured while planning (2026-11-29)

- Under `LC_ALL=C`, `yaml::read_yaml("inst/extdata/configs/default/rules.yaml")` returns NULL (warning "invalid input found on input connection"); `yaml::yaml.load(readLines(path, encoding = "UTF-8", warn = FALSE))` returns BT CH CM CO PK SK ST WCT KO RB GR.
- Non-ASCII bytes sit in 4 `rules.yaml`, 5 `config.yaml`, `inst/extdata/parameters_habitat_rules.yaml` and `research/bcfp_divergence_taxonomy.yml` (13 YAML files scanned).
- `R/` reads YAML at lnk_config.R:126 (rules), :195 (manifest), lnk_scenario_export.R:36, lnk_parity_annotate.R:77.
- `.lnk_discharge_join()` does not call `frs_col_join()`: ALTER ADD COLUMN, a per-group NULL reset, then UPDATE. fresh 0.57.0's `frs_col_join()` adds and UPDATEs matched rows only, with no reset.
- fwapg's `fwa_stream_networks_discharge.mad_m3s` and wet's `q_m3s` are `double precision` in the local database.
- fresh v0.56.0..v0.57.0 changed R/frs_col_join.R, frs_feature_find.R, frs_habitat.R, frs_habitat_predicates.R, frs_near_river.R, frs_params.R, utils.R; all have rows in `data-raw/pretest_inputs.csv` (frs_feature_find.R `none`).
- This Mac's installed fresh is 0.57.0 (`RemoteSha a6ef2e89`).
- `research/output_vocabulary.md`, "What stays out of tokens": results (habitat rules change flags, not segments) take no token.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## From the Plan review (2026-11-29), probed

- The installed fresh is `a6ef2e89` (fresh main), three commits past `v0.57.0` (`cc56d676`) with no `R/`, `inst/` or `DESCRIPTION` change: confirmed with `git log v0.57.0..a6ef2e89`.
- Under `LC_ALL=C`, `lnk_config("default_rearbreaks")` returns with 0 species and no error: confirmed. The other bundles fail loudly (review's measurement).
- Under C, `yaml::as.yaml` escapes non-ASCII values as `<U+00E9>` (review's measurement), so `lnk_rules_build()` under C would write other bytes for a non-ASCII value; not changed by this move.
- Largest reservoir on a stream line: NARC 236 ha, OKAN 231 ha; CHWK's largest 40 ha (review's measurement).
- `fresh_default`'s newest build per group: link 0.78.2, fresh 0.52.0, all 241 groups, so the gate's fresh range is v0.52.0..v0.57.0 (12 changed `R/` files, all mapped).

## Phase 1 (2026-11-29)

- The owner answered the token question at the plan gate (#533 body, "Answered at the plan gate, 2026-11-29": 1, option a): no token moves.
- `members_check.sh ... --batch 29`: `FREE #511`, exit 0.
- Locale tests failed at HEAD for all 7 bundled configs (`default_parent` too, not only the six the plan named); after `.lnk_yaml_read()` every config loads identically under `LC_CTYPE=C`, and the 5 bundles the vocabulary resolves give the same tokens. Planting a bare `yaml::read_yaml()` back in `R/lnk_parity_annotate.R` fails the source scan (1 failure), restored.
- fresh 0.57.0's `frs_params()` loads all 29 rules files in the repo (inst configs and their sample, `tests/testthat/fixtures/rules_build_0667/*`, `data-raw/logs/**/rules.yaml`), 0 refused. It validates every species in a file, not only those in its thresholds table: a `gradient:` with no value is refused for `BT` and for an unknown `ZZ` alike.
- fresh#251 (no 200 ha fallback for waterbody-connected spawning) moves nothing link ships: the floor is the first rear L/W rule's own key, and across 28 rules files every SK (28) and KO (25) species with spawn `requires_connected: rearing` declares `lake_ha_min: 200` on that rule.
- `load_all()` with `R_LIBS` on a scratch library holding fresh v0.56.0 alone: `The package "fresh" (>= 0.57.0) is required.` `lnk_preflight_fresh()` (R/ sourced) on the same library: `[preflight] fresh 0.56.0 (floor 0.57.0) - FAILED / version below the floor declared in link's DESCRIPTION`, `ok: FALSE`.
- fresh 0.57.0's NEWS states its `lake_rearing` change: lakes and reservoirs, each under the rule's `lake_ha_min`; on CHWK, CO +24 lines on 4 reservoirs, BT +20 on 2; `accessible`, `spawning`, `rearing`, `wetland_rearing` unchanged.
