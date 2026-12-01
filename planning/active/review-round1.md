# Code-check round 1 — link#335 (habitat tiles)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped); no other heading read in full.
- code-check-r.md: "Read-back shape must match write-back shape"; "Postgres row order is never fixed unless the query fixes it, …"; "`system2(stdout = TRUE)` warns on a non-zero exit …" (3 read; the rest not read).
- code-check-shell.md: "An S3 multipart ETag depends on the uploader's part size, …" (1 read; the rest not read).
- code-check-spatial.md: "FWA `upstream_route_measure` misses the next segment's start"; "An ogr2ogr load's column order depends on whether it was the database's first" (2 read; the rest not read).

Ran in a detached worktree (fresh 0.57.0 library, local fwapg, tippecanoe on PATH): `test-lnk_tiles_build.R` 10/0/0, `test-lnk_segment_lines.R` 4/0/0, `test-lnk_publish.R` 16/0/0 (tests/failed/errors), nothing skipped.

## What each token covers

Two tokens stand in for the tiles.

**(a) PUBLISH's skip: S3 ETag == the tiles entry's `md5`.** The `md5` is the md5 of the file itself (checked against the bytes on disk by `verify_tree()` in step 1), and the file is what the put sends (single `put-object`, under 5 GB, so on SSE-S3 the ETag is the body's md5). So the token covers exactly what the guarded code puts. No gap. A KMS bucket would only make it re-put every time. The comment above `tl_same` justifies the skip by tippecanoe's determinism, but the skip does not depend on that.

**(b) `sources`: the md5s of the config's parts.** `.lnk_manifest_tiles_stale()` treats it as "these tiles are current", and three places act on that: `.lnk_manifest_previous_tiles()` (a re-export carries an unnamed config's tiles forward), `.lnk_manifest_tiles_set()`, and `.lnk_publish_refusals()`. What `lnk_tiles_build()` actually reads:

| input the tiles bytes depend on | in `sources`? | recorded in `build`? | compared anywhere? |
|---|---|---|---|
| the config's part bytes (rows, columns, species) | yes (sorted md5 set) | — | stale check, carry-forward, PUBLISH refusal |
| the tiling database's FWA (`whse_basemapping.fwa_stream_networks_sp` geometry and its M measures, by `linear_feature_id`) | **no** | **no** | only a *missing* id is refused (`no_feature`); a changed geometry for the same id passes |
| PostGIS/GEOS/PROJ behaviour (`ST_LocateBetween`, `ST_Transform` to 4326, `ST_AsGeoJSON(…, 7)`) | no | no | no |
| the tiles contract YAML (columns, layer, bands → per-feature minzoom, zooms) | no | `contract_version`, `contract_md5` | the key carries the version; `contract_md5` is never compared |
| tippecanoe version and arguments | no | `tippecanoe`, `tippecanoe_args` | never compared |
| link code on the tiles path (`.lnk_tiles_pivot_sql`, `.lnk_segment_lines_sql`, `.lnk_tippecanoe_args`) | no | `link_version`, `link_sha`, `link_dirty` | only `link_dirty` refuses; the sha is never compared |

## Findings

- **[severity: fragile]** R/lnk_tiles_build.R:356 (`.lnk_manifest_tiles_stale`), R/lnk_scenario_export.R:1515 (`.lnk_manifest_previous_tiles`), R/lnk_publish.R:56-62 — the "tiles are current" guard keys only on the parts' md5s, so it under-keys everything else the tiles read (table above). Concretely: after a change to the contract YAML inside v1 (a band's minzoom, a column), to the line-cut or pivot SQL, or to tippecanoe, a re-export of config A plus `--tiles` rebuilds A's tiles while `.lnk_manifest_previous_tiles()` carries config B's old tiles forward under the same `tiles/v1/` key with no refusal and no report, and PUBLISH clears them; the two configs' tiles then follow different contracts/code in one manifest. The parts' own carry-forward two functions up (`.lnk_manifest_previous`, the column-contract check) refuses exactly this across a contract change; the tiles' carry-forward has no counterpart, although `build$contract_md5` is recorded for it. The FWA input is worse: it is neither covered nor recorded, so a tiles file built on a host whose FWA load differs from the build hosts' (the CLAUDE.md status notes "whether the hosts hold the same FWA rows is not measured", and `lnk_tiles_build()` is exported to run against any database, its example on a local fwapg) cuts different lines from the same parts and is indistinguishable in the manifest. The roxygen claim in `lnk_tiles_build()` ("the tiles entry names those parts' md5s, so a reader can tell whether tiles and parts come from the same build") and NEWS ("which writes the same bytes from the same parts") state the proxy as the property. Remedy direction: refuse carry-forward (and flag in `.lnk_publish_refusals`) when a kept entry's `contract_md5` differs from the current contract's or from the other configs' entries, and record an FWA identity in `build` (e.g. the `provenance.source_artifact` row or a content digest of the stream network table) so the comparison is at least possible.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** data-raw/habitat_publish.R:325 (stale delete now covers `tiles/`) with R/lnk_scenario_export.R:1181-1182 and R/lnk_tiles_build.R:40 and :375 — the contract says a change "is a new contract version and a new key (tiles/v2/), never a change to v1's file", i.e. a versioned key so a map pinned to v1 keeps working. But the export unlinks `tiles/v*/config=<cf>.pmtiles` for every named config, BUILD `--tiles` writes only the current version, `.lnk_manifest_tiles_lost()` compares by config (so `tiles/v1/config=A` replaced by `tiles/v2/config=A` is not "lost"), and PUBLISH's stale delete then removes `tiles/v1/config=A.pmtiles` from the bucket (a delete marker: a reader of the key gets a 404). The first v2 publish silently ends v1 for every rebuilt config while unrebuilt configs keep only v1 — the opposite of what the versioned key promises. No v2 exists yet, so nothing breaks today; the guard (`tiles_lost` by config) is coarser than the property (a published key stays readable).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
