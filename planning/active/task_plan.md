# Task: Backlog move 48: A roll-up table beside the tiles (#656)

link publishes habitat tiles per config but no table of what they add up to. A page that shows two configs or two barrier definitions needs, beside each map, kilometres of spawning and rearing per species, split by what blocks access below. This move writes that table once per published root, from the root's own parts (batch 63, #631).

## Decided at the gate

By the owner, 2026-12-19 (#631's body):

- The table is CSV.
- It splits km by stream, lake and wetland, with lake connection lines in rows of their own.
- It is a pull request of its own.

By this plan, 2026-12-23 (mechanism):

- **Computed in duckdb from the md5-checked parts, not from a scratch table in PostgreSQL.** The database is asked only which waterbody each FWA line lies in and whether it is a lake connection line, through the SQL `lnk_rollup_wsg()` uses, so there is one definition. A prototype did the trial's three configs in about 2 s; the tiles builder's load took 12.6 min for a province.
- **One file per root, `rollup/v1/habitat_km.csv`, covering every config in it.** Any export into the root therefore drops it, file and entry: a config exported again changes its rows, and a new config is missing from it. Nothing is carried forward, which narrows #631's "carry it forward, or drop it".
- **Columns, one row per combination that holds km:** `config`, `barrier_scenario`, `watershed_group_code`, `species`, `habitat` (`spawning`, `rearing`), `access`, `mapping_code_barrier`, `waterbody` (`stream`, `lake`, `wetland`, `lake_connection`), `km`. Lake connection lines are a `waterbody` value, so `rearing_km` is the rearing rows without it and `spawning_km` is every spawning row.
- **A group and species the build modelled with none of a habitat gets one row, `km` 0**, its access, token and waterbody blank. Without it a reader cannot tell "none" from "not modelled" (CM is in BULK's parts and not in MORR's). It changes no sum.
- **`km` is written to six decimals (1 mm).** Rounding moves a sum by at most half a millimetre a row; the largest difference in the prototype was 0.000003 km.
- **`barrier_scenario` per group: the unique rule ids of its build's rules file, in `radix` order, joined with `;`.** The file is found in the manifest's `files[]`: the key under `config/sha256-<hex of the run's config_hash>/` whose file name is `parameters_barrier_rules.csv` (an inherited one sits under `extends/<bundle>/`), its md5 checked from that entry. Not in `bundles[].files` (review: an export lists files there only for the hash equal to today's bundle, so an older build's copy, still in the root, would be refused). A bundle copy with no rules file ran link's built-in rule and reads `status` (`default_extrabreaks`, `default_rearbreaks`), recorded as built in. No key at all under the prefix, or two matches, is refused.
- **`--rollup` works on a built root without `--configs`.** BUILD exports first otherwise, which would rewrite the trial's parts under another link. With `--configs` it runs after the export and tiles.
- **A contract version and a pinned fingerprint**, as the tiles have: the YAML, the lookup SQL and the sums SQL. A change to what the key holds is `rollup/v2/`.

## Open decisions

1. **Publish the finished table to the trial's storage address at the end of the build?** The address is `s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1`, private, where the three trial maps of the Bulkley and Morice already are.
   - (a) Recommended: publish it there once every check passes. The map page can then read the table beside the maps. It adds one small file and replaces the trial's index file; the 27 data files and one small lookup file are uploaded again with the same contents, and the maps stay as they are. It can be undone: put back the earlier index, which the bucket keeps, and delete the file.
   - (b) build and check it on this machine only, and publish later on your word. Nothing changes online, and the move's last check (reading it back from the trial address) stays owed.
   If not answered: nothing is published, as (b), and the publish is listed as owed.

## Phase 1: The table (batch 63, #631)

- [ ] Before building: the backlog's members re-check for batch 63, as /planning-init step 4 gives it
- [ ] Setup: `load_all()` refuses fresh below 0.61.3. Where the library holds an older one, install the released v0.61.3 with `pak` if no other R session is running, and report it; otherwise run with a scratch library that holds it
- [ ] Extend `tests/testthat/helper-export.R` first (review): `local_export_tree()` writes no runs, bundles or files, one config, and nonsense tokens and access. The tests need given rows, several configs, runs with a `config_hash`, and rules files listed in `files[]`
- [ ] Tests first, `tests/testthat/test-lnk_scenario_rollup.R`, on such a tree with the line lookup mocked: the grouping, known habitat with access 0 in its own rows, the lake connection value, the zero row, two configs, two builds of one config at two hashes, a bundle entry with a null prefix whose copy is in `files[]`, a bundle with no rules file, the same bytes from two runs
- [ ] `inst/extdata/rollup_habitat_v1.yaml`: key, columns with types and meanings, the waterbody values, the precision, how to get `spawning_km`, `rearing_km` and `rearing_lake_connection_km` back; that accessible km cannot be had from it, because it holds habitat only; that a blank `access` is only ever a zero row while a blank token is also known habitat above a barrier (`access` 0); and that a group whose only rearing is lake connection lines has no zero row
- [ ] `lnk_scenario_rollup(conn, catalog, root, cache_dir, link_state)` in `R/lnk_scenario_rollup.R`: parts through `.lnk_part_fetch()`, the lookup from `.lnk_sql_waterbody_class()`, `.lnk_sql_lake_connection()` and `.lnk_sql_waterbody_join()`, sums on one duckdb thread, rows in `radix` order, written as LF text and renamed into place. It returns the manifest entry: `key`, `bytes`, `md5`, `rows`, `sources` (every part's key and md5), `barrier_rules` (config, `config_hash`, scenario, the rules file's key and md5) and `build` (link version, sha, dirty, contract version and fingerprint)
- [ ] It refuses, naming the cause and each config: a tree with no `mapping_code_barrier` column; an accessible segment with no token, or a NULL access (the rule in `.lnk_tiles_barrier_check()`, `R/lnk_tiles_build.R`, which reads a PostgreSQL table; share the rule and leave the tiles' message as it is); a line the database's FWA lacks; an `edge_type` that differs from FWA's; a build whose bundle the root holds no copy of, or whose copy's md5 differs; and, because reading in duckdb skips what `lnk_db_load()` checks (review), columns that are not the manifest's, a part whose rows are not the manifest's count, a repeated segment key within a config and species, a config of the manifest with no parts in the catalog, and a group with no run in its config; a checkout that moved during the build
- [ ] "Modelled", for the zero row, is a group with rows in the species' part, not the run's species list: an export can name fewer species
- [ ] `NAMESPACE`, `man/` (the `export` family's cross-links move seven other pages), and `none` rows in `data-raw/pretest_inputs.csv` for the R file and the YAML

## Phase 2: The manifest and the catalog (batch 63, #631)

- [ ] Before building: the backlog's members re-check for batch 63, as /planning-init step 4 gives it
- [ ] Tests first, in `test-lnk_scenario_export.R` and `test-lnk_catalog.R`: an export of any config drops the entry and the file; an entry whose sources are not all of the manifest's parts is stale; a manifest from before this reads an empty list
- [ ] `.lnk_manifest_write()` writes `rollup` (a list, empty by default); the export removes `rollup/v*/` files once its parts are swapped in
- [ ] `.lnk_manifest_rollup_set()`, `_stale()` (sources against every part, by key and md5), `_contract_stale()` and `_lost()` (dropped, redefined, a later version), on the change tiles' pattern
- [ ] `lnk_catalog()` returns it as the `rollup` attribute, documented; `lnk_scenario_export()`'s documentation gains the tree line and says an export drops it

## Phase 3: The driver (batch 63, #631)

- [ ] Before building: the backlog's members re-check for batch 63, as /planning-init step 4 gives it
- [ ] Tests first, in `test-lnk_publish.R` on the stub `aws`: put as `text/csv` before the manifest, its `version_id` recorded, skipped when unchanged, kept from the stale delete, a stale key deleted, a drop refused without `LNK_PUBLISH_REPLACE=1`, a dirty or stale one refused, a root with none unchanged from today
- [ ] `habitat_publish.R` BUILD: `--rollup`, alone on a built root or after `--configs`. Alone, the `--configs` stop, the stamp, the export and the tiles step are skipped, and `--tiles`, `--tiles-diff`, `--wsgs`, `--species` or `--replace` beside it stops the run rather than being ignored. The root must pass `verify_tree()` first with the roll-up entry left out (review: a lost or half-written table would otherwise block its own rebuild), and whole after. `link_state` is read before anything is written
- [ ] `habitat_publish.R` PUBLISH, at each place it handles tiles: `verify_tree()`, the lost check, the unchanged check, the put, the versions listing, `version_id`, the `named` list, the stale-delete prefixes, the read-back and the summary lines; also BUILD's closing "built ..." line and the script's header
- [ ] The refusal for a dropped live table names its remedy, `BUILD --rollup`, since `study_area_finish.sh`'s printed republish commands do not pass it
- [ ] `.lnk_publish_refusals()`: a dirty build, stale sources, another contract; its documentation lists them

## Phase 4: The trial (batch 63, #631)

- [ ] Before building: the backlog's members re-check for batch 63, as /planning-init step 4 gives it
- [ ] Commit, then build from a clean detached worktree at that commit, on a copy of the trial root that `data-raw/logs/crossing_rule_630/README.md` describes, so the original stays as published. The published prefix holds the same files, if the root is not on the host. Its schemas are `zz638_default`, `zz638_default_tuned` and `zz638_default_tuned_xing`
- [ ] `data-raw/logs/tiles_rollup_631/check.R`: for each config, group and species, the file's sums against `lnk_rollup_wsg()` on the config's own schema with unrounded `metrics`: the three totals, and the same split by `access`, `waterbody` and `connection` (review: the totals alone see none of these). NA from `lnk_rollup_wsg()` reads 0; a group or species missing on either side fails; the largest difference is held to half a millimetre a row plus 1e-9 km
- [ ] `check.R` also compares each token's km, at `access` 1 or 2, with `data-raw/logs/crossing_rule_630/measure/tokens_km.csv` (by group, config and token, three decimals), and the literal scenario string per config. That file holds `default_tuned` and the scenario only, and shares link's lake rule, so it is independent for the token and not for the lakes; for `default`, count the tokens from `zz638_default.streams_mapping_code`
- [ ] `check.R` fails on a hand-edited copy for each of km, access, token, waterbody, and `default_tuned` swapped with `default_tuned_xing`
- [ ] Publish and read back, only as the owner answers above: the downloaded file's md5 equals the manifest's, and `lnk_catalog()` on the published manifest lists it
- [ ] `RUNBOOK.md` §6d: the tree listing, a paragraph beside the tiles', the `--rollup` mode, and what drops it; `CLAUDE.md` status; the evidence directory's README

## Owed at the end (reported, done after merge)

- [ ] Tell the Wedzin Kwa webmap the table's key and columns
- [ ] Ask the owner whether the three trial schemas and the trial root can be dropped: they were kept for this table's check
- [ ] Say in the PR that the new `data-raw/pretest_inputs.csv` rows void the pre-run gate's record, so this merges before move 17's gate or after its runs
- [ ] The published province root has no barrier token in its parts, so it gets a table only after its next export

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the numbers by `check.R` against the schemas the parts came from; the refusals by tests that hand each one a tree with that defect; the driver by the stub `aws` tests; "nothing else moved" by the existing export, tiles and publish tests passing unedited except where a summary line gains a clause. The PR body carries `Bump: minor` (a new exported function). `lintr` is compared per file against `origin/main`.
