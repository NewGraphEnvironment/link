# Findings — Backlog move 48: A roll-up table beside the tiles (#656)

## Issue context

**If we do it:** a map page or report reads kilometres of spawning and rearing per species, by access, barrier token, config and barrier scenario, from one published file beside the tiles. **If we never do:** every page recomputes or copies them from a session, and two pages can disagree.

The batch and its order are in `planning/backlog.md`, move 48. Run `/planning-init <this issue>` to plan it: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 48, and places it nowhere in `planning/backlog.md`.

## Batch 63: A roll-up table beside the tiles

**Why here:** move 44's plan gate made #631 a pull request of its own, and what it waited on (`mapping_code_barrier` in the published parts) shipped in 0.114.0.

**Touches:** a new `R/lnk_scenario_rollup.R`, a new `tests/testthat/test-lnk_scenario_rollup.R`, a new `man/lnk_scenario_rollup.Rd`, a new `inst/extdata/rollup_habitat_v1.yaml`, `NAMESPACE`, `R/lnk_scenario_export.R`, `R/lnk_publish.R`, `R/lnk_catalog.R`, `man/lnk_catalog.Rd`, `man/lnk_db_load.Rd`, `man/lnk_downstream_files.Rd`, `man/lnk_downstream_load.Rd`, `man/lnk_scenario_export.Rd`, `man/lnk_tiles_build.Rd`, `man/lnk_tiles_diff_build.Rd`, `tests/testthat/test-lnk_scenario_export.R`, `tests/testthat/test-lnk_publish.R`, `tests/testthat/test-lnk_catalog.R`, `tests/testthat/helper-export.R`, `data-raw/habitat_publish.R`, `data-raw/pretest_inputs.csv`, `RUNBOOK.md`, a new `data-raw/logs/tiles_rollup_631/`

**Decided at the gate:** the owner's three answers of 2026-12-19 are in #631's body (CSV; stream, lake and wetland km split, lake connection lines in rows of their own; a pull request of its own), with its plan. Left for this plan's gate: the publish to the trial prefix, on the owner's word.

**Before it:** the three schemas #630's trial was built in and the root it was published from are what the table is checked against (`data-raw/logs/crossing_rule_630/README.md` names the schemas and the published prefix, which holds the same files as that root), so none is dropped until this merges. Its `data-raw/pretest_inputs.csv` rows void the pre-run gate's record, so it merges before move 17's gate or after its runs; it is not a wait.

**Done when:** the file's sums equal `lnk_rollup_wsg()`'s unrounded `spawning_km`, `rearing_km` and `rearing_lake_connection_km` on each of the trial's three configs, its precision stated; the manifest lists it with its source parts' md5s, and `lnk_catalog()` lists it; an export of a config it covers drops it; PUBLISH refuses a stale or dirty one; it is read back from the trial prefix.

| issue | title |
|---|---|
| #631 | Publish a roll-up table beside the tiles: km of spawning and rearing per species, by access class, config and barrier scenario |


## #631, the member's body

**If we do it:** a map page or report reads its numbers from a published file beside the tiles, the same numbers for every reader. **If we never do:** `lnk_rollup_wsg()` and `lnk_compare_rollup()` compute them in a session, and every page recomputes or copies them.

## Problem

link publishes habitat tiles per config (#593) but no table of what they add up to. A page that shows two configs or two barrier definitions needs, beside each map, kilometres of spawning and rearing per species, split by what blocks access below.

## Proposed

- [ ] An exported function that writes one roll-up table from the published parts: one row per group, config, barrier scenario, species, habitat (spawning or rearing) and access class, with its km. Access class is `<sp>_access` and the mapping code's second token, as #630 publishes them.
- [ ] Written beside the tiles with a manifest entry, read back against `lnk_rollup_wsg()` on the same schema.
- [ ] The `default` against `default_tuned` rows first; #630's rows once that scenario is built.

## Decisions

Answered by the owner at #638's plan gate, 2026-12-19:

- The table is CSV.
- It splits km by stream, lake and wetland, with lake connection lines (edge type 1450 in a lake polygon) in rows of their own, as `lnk_rollup_wsg()` keeps them out of `rearing_km`.
- It is a pull request of its own, after the one that lands #630.

## Plan

Written with #638's plan and not built there.

- [ ] Tests first, then `lnk_scenario_rollup()` in `R/lnk_scenario_rollup.R` (with its test file, man page, `NAMESPACE` and a `data-raw/pretest_inputs.csv` row). It reads the export's parts, not the tiles, and writes one file per root at `rollup/v1/` covering every config in the root, so it is always rebuilt whole: km by group, config, barrier scenario, species, habitat, access, barrier token (`mapping_code_barrier`) and waterbody.
- [ ] `barrier_scenario` is the sorted rule ids of the config's `parameters_barrier_rules.csv`, joined with `;`, read from the root's own `config/sha256-<hash>/` copy for the build's `config_hash`, never from `lnk_config()`, which is today's bundle. Refuse where the manifest holds no such copy. A rule id does not hold its threshold, so the manifest entry also records each config's rules file key and md5.
- [ ] The published parts do not say which lines are in lakes, so it joins `linear_feature_id` to the Freshwater Atlas and needs a database, as the tiles builder does.
- [ ] A written column contract for the table, in `inst/extdata/`, with its own `pretest_inputs.csv` row.
- [ ] Keep known habitat above a barrier (access 0) as its own rows, so totals match.
- [ ] Check against `lnk_rollup_wsg()` on the same schema with unrounded `metrics`: spawning rows, connection lines included, equal `spawning_km`; rearing rows without them equal `rearing_km`; rearing rows on them equal `rearing_lake_connection_km`. `accessible_km` cannot be checked, because the table holds habitat only. State the file's precision.
- [ ] Manifest: an entry with the source parts' md5s; `.lnk_manifest_write()` and `.lnk_manifest_previous()` carry it forward, or drop it and its file when any config it covers is exported again.
- [ ] `habitat_publish.R --rollup`: `verify_tree()`, the upload list with its content type, `version_id`, the check for what a publish would lose, the stale-delete prefixes, and `.lnk_publish_refusals()` for a stale or dirty table; `lnk_catalog()` lists it.
- [ ] Build it on the root #630's trial was published from, publish it there, and read it back.

Relates to #593, #630



## The prototype, 2026-12-23

The trial root's 27 parts read in duckdb, joined to a line lookup from the local FWA, against `lnk_rollup_wsg()` with unrounded metrics on the three schemas the parts were exported from (BULK and MORR, link at 750690a8, fresh 0.61.3).

| | |
|---|---:|
| part rows read | 1,754,646 |
| lines with no FWA match; with another `edge_type` than FWA's | 0; 0 |
| rows with NULL access; accessible rows with no token | 0; 0 |
| blocked rows that hold habitat (known habitat above a barrier) | 3 |
| roll-up rows, three configs | 1,069 |
| config, group and species pairs compared | 48 |
| largest difference, unrounded; at six decimals | 5.9e-12 km; 2.7e-6 km |
| line lookup; the roll-up | about 1.3 s; 0.2 s |

- Persisted `waterbody_key` and `edge_type` equal the FWA's on all 71,402 segments of `default`, so the lookup by `linear_feature_id` classes a line as `lnk_rollup_wsg()` does.
- The local trial root's `manifest.json` has the md5 of the published one, so a table built there describes what is published.
- The province root (built 2026-12-09, `default` alone, 126 parts) has no `mapping_code_barrier` column. The table is refused there until its next export.
- BUILD always exports first, so today nothing can be added to a built root without rewriting its parts.
- `load_all()` refuses fresh below 0.61.3, so the prototype ran with a library holding that release.

## Mechanism decisions made in the build (2026-12-24)

- The groups are read from the parts' rows, not the manifest's `wsgs`, and each must have one run in its config's entry
- A NULL habitat flag or length is refused too, beside the causes the plan lists
- A cell holding a comma, a quote or a line end is refused, so the CSV never needs quoting
- The tiles' check and the roll-up share the SQL predicates (`.lnk_sql_access_missing()`, `.lnk_sql_token_missing()`), not the function: one runs in PostgreSQL over a staging table, the other in duckdb over the parts
- A live roll-up a publish would drop has its own refusal text, and a later contract version's has its own stop that `LNK_PUBLISH_REPLACE=1` does not pass
- `--report` stays allowed beside `--rollup` alone: it reads the manifest and writes outside the root
