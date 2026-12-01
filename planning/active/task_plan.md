# Task: Webmap of published habitat: PMTiles per build (#335)

**If done:** a browser map shows link's published habitat per config, from PMTiles regenerated per build at a fixed key. **If never:** viewing habitat needs QGIS and a database.

The webmap from #308, "later, not the first cut". Build from the published rows and FWA lines cut at the measures (the same join as #332). Publication and a CORS rule for browser readers are bucket-side work, outside this repo. A browser reads `habitat/` only once it is public: #548 (the owner's word, after the account's budget and anomaly alerts).

## Decided at the gate

No plan gate in this pane: `/backlog-dispatch` started this session under a running coordinator, so the plan parks for the coordinator's plan gate (the owner's decision of 2026-11-18). The decisions below are mechanism, decided here and reported; the owner's forks are under `## Open decisions`. A Plan review ran before the baseline (`review-plan.md`); what it changed is marked *(review)*.

- **Who reads the tiles.** The consumer is the whole-Wedzin Kwa webmap (a QWC2 map served by QGIS Server from the infrastructure repository), which takes link's habitat last, inside a measured response budget; the infrastructure repository's own issue publishes PMTiles for QWC to read over HTTP range requests. So this issue makes the tiles and puts them at a fixed key on every PUBLISH; drawing them is the map's work.
- **Source: the published root, loaded by the builder itself** *(review)*. The builder takes a root's catalog, loads one config's parts with `lnk_db_load()` into a scratch table it owns (never the user's `habitat.fwa_v1_segment`), and records that catalog's part md5s as the tiles' sources. The local `habitat.fwa_v1_segment` is stale (loaded 2026-10-14 from a scratch manifest: `default` 5 groups, no `access` column), and `lnk_db_load()` records no md5s, so no table can vouch for what it holds.
- **Geometry: one SQL helper shared with #332.** Each segment's line is cut from its FWA feature, joined by `linear_feature_id`, with `ST_LocateBetween(geom, downstream_route_measure, upstream_route_measure)`, forced 2D, taking the single part and refusing a result with several. Measured by the review on BULK: every row has its feature on its own blue line, M equals the route measures at each feature's ends, the cut lengths equal `length_metre` within 2.6e-10 m, and `ST_LocateBetween` returns MULTILINESTRING with one part in all 146,252 BULK+MORR cuts. 855 BULK rows exceed their feature's upstream measure by at most 9.1e-13: the gap case the tests name. #332's body and `lnk_db_load()`'s roxygen (which say "by `blue_line_key` and measure") are corrected to this join *(review)*.
- **GDAL reads Postgres on a connection of its own** *(review)*: the builder takes a DSN (or relies on `PG*`, a service file or pgpass), the pivot and the cut are committed objects or one SQL text, and live tests commit a fixture to a scratch schema and drop it after, since GDAL cannot see a rolled-back fixture.
- **The tiles' contract is link's**, like the per-group parts' (RUNBOOK §6d): a YAML in `inst/extdata/` naming each layer, its per-species column pattern (`<sp>_access`, ...), the segment columns and the zoom ranges; each tiles entry lists its species *(review)*. A species not modelled in a group reads NULL there, never FALSE; `access` NULL in an older tree.
- **The manifest lists the tiles** as `tiles` entries beside `parts` and `group_parts`: config, key, bytes, md5, species, the source parts' md5s, how it was built (link version, sha, dirty, GDAL version, zoom and layer settings, contract md5) *(review)*, and `version_id` after PUBLISH. The export carries them forward for a config it does not name while the file exists and its sources match that config's parts, and drops them for a config it names *(review: the export rebuilds the manifest from scratch, so this lives in `R/lnk_scenario_export.R`, not the driver)*.
- **A NULL line refuses** *(review)*: the MVT writer skips features with no geometry, and a NULL means the tile host's FWA lacks a feature the build had.

## Open decisions

1. **Tileset layout and key (the issue's open question; a published key).** Recommended: **one tileset per config, species as columns** (each segment's line once, with each species' attributes beside it), at `habitat/fwa/v1/tiles/v1/config=<config>.pmtiles`, inside `habitat/` so #548's public-read prefix covers it, the tiles' own contract version in the key so a change to attributes or zoom bands moves to `tiles/v2/` rather than changing a public key's contents *(review)*. The alternatives: one per config and species (`.../config=<c>/species=<sp>.pmtiles`: each line written once per species, about eight times the geometry; simpler styling per file); or the infrastructure repository's proposed `pmtiles/` prefix (`fresh-bc/pmtiles/habitat_<config>.pmtiles`), outside `habitat/`'s versioning, lifecycle and public-read rule.
2. **Attributes per species in the tiles.** Recommended: per species `access` (0, 1, 2), `spawning`, `rearing`, `lake_rearing`, `wetland_rearing` as small integers, and per segment `blue_line_key`, `downstream_route_measure`, `upstream_route_measure`, `watershed_group_code`, `stream_order`, `edge_type`, so a click finds the row in the parquet. Ratios, widths, discharge and `has_barriers_dnstr` stay in the parquet. The alternative: one coded habitat class per species (inaccessible, accessible, rearing, spawning, both), smaller tiles, styling fixed by link.
3. **Scope: tiles only, or a viewer page too.** Recommended: tiles only; the Wedzin Kwa map is where they are drawn, and the PR proves them by reading them back through GDAL. The alternative: link also ships a small MapLibre page (`pmtiles://`) to view any config's tiles, which opens only after #548.
4. **Standard-IA on the tiles.** fresh-bc's bucket-wide rule moves current objects of 128 KB and up to Standard-IA after 30 days (RUNBOOK §6d), which bills a retrieval fee per read, and a map reads a tileset by many range requests. Recommended: build and publish now, and ask the infrastructure repository for a lifecycle exclusion on the tiles' key before #548 opens them to browsers. The alternative: accept the fee.
5. **GDAL's writer or tippecanoe** *(review: the issue names tippecanoe)*. Recommended: GDAL's PMTiles driver through sf (GDAL 3.8.5 here), with no new system dependency, if Phase 2's province spike shows it meets the limits; GDAL thins by tile size and feature count, not by density as tippecanoe does, so low zooms may draw worse. The alternative: install tippecanoe on the hosts that build (a machine change), which coalesces and drops by density at low zooms. Phase 2 decides only whether GDAL is feasible; if it is not, the build stops here.

## Phase 1: Segment lines from the published root (shared with #332)

- [ ] `.lnk_segment_lines_sql(table, config, where)` in `R/lnk_segment_lines.R`: each row with its line, `ST_Force2D` of the single part of `ST_LocateBetween(...)` on the FWA feature joined by `linear_feature_id`; a row with no feature, or a cut with several parts, is counted and refused
- [ ] A loader for the builder: one config's parts from a root's catalog into a scratch table (`lnk_db_load(table = )`), returning that catalog's part md5s
- [ ] Load the published root's `default` into a scratch table on the local fwapg (a DB write, into a table this work owns; the user's `habitat.fwa_v1_segment` is left as it is)
- [ ] Live test on BULK and MORR from that scratch table: every row yields one line; the cut length equals `length_metre` within 1e-6 m per row; a row whose upstream measure exceeds its feature's by under 1e-9 still yields a line
- [ ] DB-free tests of the SQL text (join on `linear_feature_id`, the 2D force, the single-part refusal, no join on measure equality)
- [ ] Correct #332's body and `lnk_db_load()`'s roxygen to the `linear_feature_id` join

## Phase 2: Province feasibility spike, before any API

- [ ] Ad hoc (a script under `data-raw/logs/tiles_335/`, nothing wired): `default`'s tiles for BULK and MORR, then the province, written by GDAL from the scratch table through an OGR VRT with one `SrcSQL` layer per stream-order band (per-layer `minzoom` is a layer setting; one `-sql` gives one layer), species pivoted wide
- [ ] Record minutes, file size (against `put-object`'s 5 GB single-put limit), the largest tile per zoom, and whether GDAL reduced or discarded features at `MAX_SIZE` / `MAX_FEATURES`, detected by counting, not by warnings
- [ ] Read back at max zoom: distinct `(blue_line_key, downstream_route_measure)` pairs equal the rows, less the segments shorter than one tile unit at that zoom (about 0.35 m at z14 near 54°N), counted and reported
- [ ] Whether GDAL writes the same bytes from the same input twice (decides whether PUBLISH can skip unchanged tiles by ETag)
- [ ] Verdict in the log's README: the zoom range, the bands, EXTENT. If GDAL cannot hold the limits at the zooms the consumer needs, stop: open decision 5's alternative is a machine change, written under `## Open decisions`

## Phase 3: The tile builder

- [ ] Contract `inst/extdata/tiles_habitat_v1.yaml` from Phase 2's verdict (layers, column pattern, zoom ranges), with a DB-free test holding the builder's columns to it
- [ ] `lnk_tiles_build(catalog, config, to, dsn, conn, ...)` in `R/lnk_tiles_build.R`, exported, `@examples` in `\dontrun` as `lnk_db_load()`'s are: loads the config (Phase 1), writes the VRT and PMTiles, returns the tiles entry with its sources and build record; refuses without sf, without the PMTiles driver, on an empty config, on a segment key whose segment columns differ between species (measured 0 such keys today), on any NULL line
- [ ] DB-free tests: the VRT and `CONF` text; a small GPKG fixture written to PMTiles and read back through GDAL (attributes of three named segments equal their rows), skipped where the PMTiles driver is absent; each refusal fires (restore the bug and watch it go red)
- [ ] A live test on a committed scratch-schema fixture, dropped after

## Phase 4: Regenerated per build, at a fixed key

- [ ] `R/lnk_scenario_export.R`: `.lnk_manifest_write()` takes `tiles`; `.lnk_manifest_previous()` keeps a config's tiles when the export does not name it, the file is present and its sources match the config's parts, and drops them for a config it names; `.lnk_manifest_regressions()` refuses a manifest that drops a config's live tiles, and tiles whose sources do not match their config's parts
- [ ] BUILD (`data-raw/habitat_publish.R`), behind `--tiles` so a parts-only BUILD keeps its header true: after the export, build each exported config's tiles at the decided key and write them into the manifest
- [ ] PUBLISH: tiles in `verify_tree`, the put calls (pool, `--content-md5`, a content type for PMTiles), the version loop and the read-back; skip an unchanged tile by ETag as `gp_same` does for group parts, if Phase 2 found GDAL's output reproducible; the tiles directory in the stale delete only with the tiles keys in `named`; refusals for stale sources and for tiles built from a dirty tree, past `LNK_PUBLISH_ALLOW` as the others are
- [ ] `lnk_catalog()` returns the tiles entries (an attribute, as it reads only segments), so a consumer finds the key and version from the manifest
- [ ] Tests: in `test-lnk_scenario_export.R`, a carried-forward config keeps its tiles, a named config drops them, mismatched sources refuse; on the stub `aws`, the manifest put starts after the tiles put ends, stale delete leaves the tiles just put, mismatched sources refuse

## Phase 5: Documentation

- [ ] RUNBOOK §6d: the tiles (key, contract, source, build record, how they are rebuilt and carried forward, what a reader needs: #548 for a browser, credentials until then); the tree diagram; "Not yet" loses the webmap
- [ ] NEWS bullet under the development heading; `CLAUDE.md` status block; Phase 2's numbers in a research file revised in place, if they settle something lasting

## Owed at the end (reported, done after merge)

- [ ] PUBLISH of the tiles (the operator's word)
- [ ] Browser read waits on #548; until then the map reads with credentials
- [ ] The lifecycle exclusion (open decision 4), asked of the infrastructure repository
- [ ] The Wedzin Kwa map's habitat layer, its own work in the infrastructure repository, told the key and contract
- [ ] Drop the scratch table loaded in Phase 1

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: Phase 1's per-row length reconciliation; Phase 2's province read-back by distinct segment keys, with the expected loss of sub-unit segments counted, and its numbers committed; Phase 3's fixture read-back through GDAL with attributes compared row by row; Phase 4's carry-forward and regression tests in the export suite and the order and stale-delete tests on the stub `aws`. CI has no Postgres (`local_fwapg()` skips on CI), so every guard has a DB-free test where it can. `devtools::test()`, `devtools::check()` and `lintr` per file against `origin/main` before the PR. Bump: minor (a new export).
