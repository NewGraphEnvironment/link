# Task: Webmap of published habitat: PMTiles per build (#335)

**If done:** a browser map shows link's published habitat per config, from PMTiles regenerated per build at a fixed key. **If never:** viewing habitat needs QGIS and a database.

The webmap from #308, "later, not the first cut". Build from the published rows and FWA lines cut at the measures (the same join as #332). Publication and a CORS rule for browser readers are bucket-side work, outside this repo. A browser reads `habitat/` only once it is public: #548 (the owner's word, after the account's budget and anomaly alerts).

## Decided at the gate

No plan gate in this pane: `/backlog-dispatch` started this session under a running coordinator, so the plan parks for the coordinator's plan gate (the owner's decision of 2026-11-18). The decisions below are mechanism, decided here and reported; the owner answered its forks in the issue body, recorded below. A Plan review ran before the baseline (`review-plan.md`); what it changed is marked *(review)*.

- **Who reads the tiles.** The consumer is the whole-Wedzin Kwa webmap (a QWC2 map served by QGIS Server from the infrastructure repository), which takes link's habitat last, inside a measured response budget; the infrastructure repository's own issue publishes PMTiles for QWC to read over HTTP range requests. So this issue makes the tiles and puts them at a fixed key on every PUBLISH; drawing them is the map's work.
- **Source: the published root, loaded by the builder itself** *(review)*. The builder takes a root's catalog, loads one config's parts with `lnk_db_load()` into a scratch table it owns (never the user's `habitat.fwa_v1_segment`), and records that catalog's part md5s as the tiles' sources. The local `habitat.fwa_v1_segment` is stale (loaded 2026-10-14 from a scratch manifest: `default` 5 groups, no `access` column), and `lnk_db_load()` records no md5s, so no table can vouch for what it holds.
- **Geometry: one SQL helper shared with #332.** Each segment's line is cut from its FWA feature, joined by `linear_feature_id`, with `ST_LocateBetween(geom, downstream_route_measure, upstream_route_measure)`, forced 2D, taking the single part and refusing a result with several. Measured by the review on BULK: every row has its feature on its own blue line, M equals the route measures at each feature's ends, the cut lengths equal `length_metre` within 2.6e-10 m, and `ST_LocateBetween` returns MULTILINESTRING with one part in all 146,252 BULK+MORR cuts. 855 BULK rows exceed their feature's upstream measure by at most 9.1e-13: the gap case the tests name. #332's body and `lnk_db_load()`'s roxygen (which say "by `blue_line_key` and measure") are corrected to this join *(review)*.
- ~~**GDAL reads Postgres on a connection of its own** *(review)*~~: superseded by answer 5 (tippecanoe); features are built in SQL on the caller's connection, see below.
- **The tiles' contract is link's**, like the per-group parts' (RUNBOOK §6d): a YAML in `inst/extdata/` naming each layer, its per-species column pattern (`<sp>_access`, ...), the segment columns and the zoom ranges; each tiles entry lists its species *(review)*. A species not modelled in a group reads NULL there, never FALSE; `access` NULL in an older tree.
- **The manifest lists the tiles** as `tiles` entries beside `parts` and `group_parts`: config, key, bytes, md5, species, the source parts' md5s, how it was built (link version, sha, dirty, tippecanoe version and options, contract md5) *(review)*, and `version_id` after PUBLISH. The export carries them forward for a config it does not name while the file exists and its sources match that config's parts, and drops them for a config it names *(review: the export rebuilds the manifest from scratch, so this lives in `R/lnk_scenario_export.R`, not the driver)*.
- **A NULL line refuses** *(review)*: the MVT writer skips features with no geometry, and a NULL means the tile host's FWA lacks a feature the build had.

## Answered at the plan gate, 2026-12-01 (issue body, the owner)

1. **Tileset layout and key:** a. One tileset per config, species as columns, at `habitat/fwa/v1/tiles/v1/config=<config>.pmtiles`; the tiles' contract version is in the key.
2. **Attributes per species:** a. Per species `access`, `spawning`, `rearing`, `lake_rearing`, `wetland_rearing` as small integers; per segment `blue_line_key`, `downstream_route_measure`, `upstream_route_measure`, `watershed_group_code`, `stream_order`, `edge_type`. Ratios, widths, discharge and `has_barriers_dnstr` stay in the parquet.
3. **Scope:** a. Tiles only; proved by reading them back.
4. **Standard-IA:** a. Build and publish now; ask the infrastructure repository for a lifecycle exclusion on the tiles' key before #548.
5. **Writer:** b. tippecanoe, installed on the hosts that build, cypher included (owner, 2026-12-01). Installed on m1 2026-12-01 (Homebrew, v2.79.0); the cloud image is the infrastructure repository's, owed below.

Mechanism that follows from 5, decided here: features go to tippecanoe as newline-delimited GeoJSON, built in SQL on the caller's DBI connection (one `json_build_object` per segment, its `tippecanoe.minzoom` set from its stream order band), written to a temp file and read with `--read-parallel`. GDAL takes no part in the build, so the review's blocker 3 (GDAL's own connection) no longer applies: no DSN argument, and live tests can use fixtures in the caller's connection. Read-back uses `tippecanoe-decode`, which ships with tippecanoe.

## Phase 1: Segment lines from the published root (shared with #332)

- [x] `.lnk_segment_lines_sql(table, config, where)` in `R/lnk_segment_lines.R`: each row with its line, `ST_Force2D` of the single part of `ST_LocateBetween(...)` on the FWA feature joined by `linear_feature_id`; a row with no feature, or a cut with several parts, is counted and refused
- [x] A loader for the builder: one config's parts from a root's catalog into a scratch table (`lnk_db_load(table = )`), returning that catalog's part md5s
- [x] Load the published root's `default` into a scratch table on the local fwapg (a DB write, into a table this work owns; the user's `habitat.fwa_v1_segment` is left as it is)
- [x] Live test on BULK and MORR from that scratch table: every row yields one line; the cut length equals `length_metre` within 1e-6 m per row; a row whose upstream measure exceeds its feature's by under 1e-9 still yields a line
- [x] DB-free tests of the SQL text (join on `linear_feature_id`, the 2D force, the single-part refusal, no join on measure equality)
- [x] Correct #332's body and `lnk_db_load()`'s roxygen to the `linear_feature_id` join

## Phase 2: Province feasibility spike, before any API

- [x] Ad hoc (a script under `data-raw/logs/tiles_335/`, nothing wired): `default`'s tiles for BULK and MORR, then the province, from the scratch table: GeoJSONSeq built in SQL (species pivoted wide, `tippecanoe.minzoom` per feature by stream order band), then `tippecanoe --read-parallel -o <f>.pmtiles`
- [x] Record minutes, file size (against `put-object`'s 5 GB single-put limit), the largest tile per zoom, and whether tippecanoe dropped features to stay under its tile limits, detected by counting, not by its messages
- [x] Read back at max zoom with `tippecanoe-decode`: distinct `(blue_line_key, downstream_route_measure)` pairs equal the rows, less the segments shorter than one tile unit at that zoom, counted and reported
- [x] Whether tippecanoe writes the same bytes from the same input twice (decides whether PUBLISH can skip unchanged tiles by ETag)
- [x] Verdict in the log's README: the zoom range, the bands, the tippecanoe options

## Phase 3: The tile builder

- [x] Contract `inst/extdata/tiles_habitat_v1.yaml` from Phase 2's verdict (layer, column pattern, zoom bands, tippecanoe options), with a DB-free test holding the builder's columns to it
- [x] `lnk_tiles_build(conn, catalog, config, to, ...)` in `R/lnk_tiles_build.R`, exported, `@examples` in `\dontrun` as `lnk_db_load()`'s are: loads the config (Phase 1), writes the GeoJSONSeq and runs tippecanoe, returns the tiles entry with its sources and build record (link version, sha, dirty, tippecanoe version, options, contract md5); refuses without tippecanoe on PATH, on an empty config, on a segment key whose segment columns differ between species (measured 0 such keys today), on any NULL line
- [x] DB-free tests: the SQL text and the tippecanoe arguments; a small GeoJSONSeq fixture written to PMTiles and read back with `tippecanoe-decode` (attributes of named segments equal their rows), skipped where tippecanoe is absent; each refusal fires (restore the bug and watch it go red)
- [x] A live test on a fixture in the caller's connection

## Phase 4: Regenerated per build, at a fixed key

- [x] `R/lnk_scenario_export.R`: `.lnk_manifest_write()` takes `tiles`; `.lnk_manifest_previous()` keeps a config's tiles when the export does not name it, the file is present and its sources match the config's parts, and drops them for a config it names; `.lnk_manifest_regressions()` refuses a manifest that drops a config's live tiles, and tiles whose sources do not match their config's parts
- [x] BUILD (`data-raw/habitat_publish.R`), behind `--tiles` so a parts-only BUILD keeps its header true: after the export, build each exported config's tiles at the decided key and write them into the manifest
- [x] PUBLISH: tiles in `verify_tree`, the put calls (pool, `--content-md5`, a content type for PMTiles), the version loop and the read-back; skip an unchanged tile by ETag as `gp_same` does for group parts, if Phase 2 found tippecanoe's output reproducible; the tiles directory in the stale delete only with the tiles keys in `named`; refusals for stale sources and for tiles built from a dirty tree, past `LNK_PUBLISH_ALLOW` as the others are
- [x] `lnk_catalog()` returns the tiles entries (an attribute, as it reads only segments), so a consumer finds the key and version from the manifest
- [x] Tests: in `test-lnk_scenario_export.R`, a carried-forward config keeps its tiles, a named config drops them, mismatched sources refuse; on the stub `aws`, the manifest put starts after the tiles put ends, stale delete leaves the tiles just put, mismatched sources refuse

## Phase 5: Documentation

- [x] RUNBOOK §6d: the tiles (key, contract, source, build record, how they are rebuilt and carried forward, what a reader needs: #548 for a browser, credentials until then); the tree diagram; "Not yet" loses the webmap
- [x] NEWS bullet under the development heading; `CLAUDE.md` status block; Phase 2's numbers in a research file revised in place, if they settle something lasting: not needed, they are mechanics, kept in `data-raw/logs/tiles_335/README.md` and RUNBOOK §6d

## Owed at the end (reported, done after merge)

- [ ] PUBLISH of the tiles (the operator's word)
- [ ] Browser read waits on #548; until then the map reads with credentials
- [ ] The lifecycle exclusion (answer 4), asked of the infrastructure repository
- [ ] tippecanoe in the cloud image the cyphers build from (answer 5), asked of the infrastructure repository
- [ ] The Wedzin Kwa map's habitat layer, its own work in the infrastructure repository, told the key and contract
- [ ] Drop the scratch table loaded in Phase 1

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: Phase 1's per-row length reconciliation; Phase 2's province read-back by distinct segment keys, with the expected loss of sub-unit segments counted, and its numbers committed; Phase 3's fixture read-back through `tippecanoe-decode` with attributes compared row by row; Phase 4's carry-forward and regression tests in the export suite and the order and stale-delete tests on the stub `aws`. CI has no Postgres (`local_fwapg()` skips on CI), so every guard has a DB-free test where it can. `devtools::test()`, `devtools::check()` and `lintr` per file against `origin/main` before the PR. Bump: minor (a new export).
