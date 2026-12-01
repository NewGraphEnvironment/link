# Findings — Webmap of published habitat: PMTiles per build (#335)

## Issue context

**If done:** a browser map shows link's published habitat per config, from PMTiles regenerated per build at a fixed key. **If never:** viewing habitat needs QGIS and a database.

The webmap from #308, "later, not the first cut".

- Build from the published rows and FWA lines cut at the measures (the same join as #332), with tippecanoe.
- Open question: one tileset per config, or one per config × species.
- Publication and a CORS rule for browser readers are bucket-side work, outside this repo.
- Needs `habitat/` public (or signed URLs) first: #334.

Relates to #308.


## Exploration, 2026-11-30

- The published root `s3://fresh-bc/habitat/fwa/v1/` holds one config, `default` (exported 2026-11-14), in 108 segment parts (one per drainage and species). The local fwapg's `habitat.fwa_v1_segment` is a stale copy: loaded 2026-10-14 from a scratch manifest, `default` 5 groups (1,409,380 rows) and `bcfishpass` 39, no `access` column (checked 2026-12-01).
- FWA stream geometry on the local fwapg is `LINESTRING` with 4 dimensions and M (`ST_HasM` true), so `ST_LocateBetween` on M cuts a segment.
- sf here links GDAL 3.8.5; its driver list has `PMTiles` and `MVT` with write. Homebrew's `ogr2ogr` is GDAL 3.13.0. `tippecanoe` is not on PATH.
- sf is in link's `Suggests`, not `Imports`.
- The consumer is the whole-Wedzin Kwa webmap (QWC2 on QGIS Server, in the infrastructure repository), held to a measured response budget; its whole-view render of one theme is over budget, routed to the infrastructure repository's PMTiles publication issue. Tuned chinook habitat goes on that map last.
- fresh-bc's bucket-wide `transition-to-standard-ia` rule moves current objects of 128 KB and up to Standard-IA after 30 days (RUNBOOK §6d), which bills a retrieval fee per read.

## Resume, 2026-12-01

- The owner answered the five forks in the issue body (1a, 2a, 3a, 4a, 5b: tippecanoe). tippecanoe v2.79.0 installed on m1 by Homebrew (it ships `tile-join` and `tippecanoe-decode`).
- m1's shared R library holds fresh 0.56.0 and main's floor is 0.57.0, so `load_all()` refuses there. This work runs with fresh v0.57.0 (`cc56d676`) installed alone into a scratch library (`R_LIBS=~/Projects/repo/.rlib-fresh057`); the shared library is left for other sessions.
- Since the park, main moved only `CLAUDE.md`, `DESCRIPTION`, `NEWS.md` and `RUNBOOK.md` among the plan's files (#531, 0.99.0); all are Phase 5's, merged without conflict.
