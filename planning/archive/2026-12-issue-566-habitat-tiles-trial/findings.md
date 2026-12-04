# Findings — Habitat map tiles (#566)

## Issue context

**If we do it:** the published habitat root holds one PMTiles file per config under `tiles/v1/`, each listed in the manifest with its sources' md5s and build, so a map reads the published habitat as tiles. **If we never do:** `lnk_tiles_build()` exists and nothing published uses it, so a map has no tiles to read.

## What is owed

PR #559 (#335, 0.101.0) added `lnk_tiles_build()` and the `--tiles` handling in `data-raw/habitat_publish.R`'s BUILD and PUBLISH, and left the publish itself to the operator's word. The steps (RUNBOOK §6d, "The tiles"): BUILD `--tiles` into a root seeded from the bucket's current tree, then PUBLISH.

## Before it

- The published root (exported 2026-11-14) predates the `access` column, so tiles built from it carry no `<sp>_access`. Tiles from a later PUBLISH of a build that has `access` carry it; whether to publish the tiles now or with that build is the operator's call.
- tippecanoe on the publishing host. A province-wide tiles build took about 30 min and about 7 GB of temporary disk.
- The lifecycle exclusion for `tiles/` is asked of the infrastructure repository separately (#335's answer 4).

## Done when

- [ ] the bucket's manifest lists a tiles entry for each published config, with its sources' md5s and build
- [ ] one tiles file read back from the bucket matches the md5 its manifest entry gives

**Waits on:** the operator's word for the PUBLISH.

Relates to #335



## Exploration (2026-12-03, m4)

- The published root `s3://fresh-bc/habitat/fwa/v1/` holds only `default`: 241 runs of a scheduled cloud run (`cyphersched202611141703-…`), 108 parts, 482 per-group parts, exported 2026-11-14 by link 0.82.0 (`e5acee31`), no `tiles`, no version ids; 1,345 objects, 947 MB.
- m4 `fresh_default` latest rows: 241 groups, all run `20261103_163715-269b585a` at link 0.78.2 (`4dfbfa49`), clean, `acc-v5`. So `BUILD --tiles` from m4 into a root seeded from the bucket would put the 2026-11-03 builds in place of the 2026-11-14 ones, which the regression judgement refuses.
- A tiles entry must name every part of its config as its sources (`.lnk_manifest_tiles_stale()`), so a subset of groups can only be tiled into a root of its own.
- `.lnk_export_streams_digest()` reports "no digest" for a build logged before `streams_md5` (0.85.0), it does not refuse.
- m4: tippecanoe 2.79.0 (Homebrew), GDAL 3.13.3 with PMTiles, 103 GB free, fresh 0.57.1 in the shared library (main floor 0.57.0), bucket versioning Enabled.

## Errors Encountered

| Error | Resolution |
|-------|------------|
