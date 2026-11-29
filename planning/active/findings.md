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
