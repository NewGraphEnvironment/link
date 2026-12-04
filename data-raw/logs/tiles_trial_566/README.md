# Habitat tiles trial: BULK and MORR (link#566)

Run on m4, 2026-12-04 UTC, from a clean worktree of link at `9950ec6e`
(0.103.0), fresh 0.57.1, tippecanoe v2.79.0 (Homebrew), GDAL 3.13.3. Source:
`fresh_default` on the local fwapg, run `20261103_163715-269b585a` (link
0.78.2, `acc-v5`) for both groups. The owner narrowed #566 to this trial at
its plan gate (2026-12-03): two groups, built locally, then published to a
prefix outside the published root, so the map can read tiles over HTTP before
any province publish.

## Files

- `build.log`: `habitat_publish.R --root=<root> --configs=default:fresh_default
  --wsgs=BULK,MORR --tiles --report=report` into an empty root.
- `report/parts.csv`, `report/runs.csv`: the driver's report of the export.
- `check.R` / `check.txt`: the tiles read at zoom 14 with GDAL's PMTiles
  driver, one feature per `(blue_line_key, downstream_route_measure)`, every
  species column compared with `fresh_default.streams_access` and
  `streams_habitat_<sp>`, segment by segment.
- `stats.txt`: tiles and largest tile per zoom (`tippecanoe-decode --stats`).
- `publish.log`: `LNK_PUBLISH=1 habitat_publish.R --root=<root>
  --target=s3://fresh-bc/habitat-trial/fwa/v1`.
- `readback.txt`: the published manifest's tiles entry, the downloaded file's
  md5, a read through a presigned URL, and an unsigned read.

## Measurement

| | |
|---|---:|
| export (7 parts, 9 provenance and bundle files) and tiles | 2.8 min |
| the tiles step (parts into a scratch table, GeoJSONSeq, tippecanoe) | 0.3 min |
| segments (features) | 71,339 (BULK 42,458, MORR 28,881) |
| PMTiles | 20.1 MB (20,123,118 bytes) |
| read back at z14 / missing | 71,339 / 0 |
| species columns differing from the database | 0 (7 species, 5 columns each) |
| largest tile | 62 KB (z8); 6,148 tiles at z14 |
| PUBLISH (empty prefix) | 0.2 min |
| downloaded md5 against the manifest | equal (`6945f78f…`) |

These tiles carry `<sp>_access` (0, 1, 2): the export reads
`streams_access`, which m4's 2026-11-03 builds hold, unlike the root
published 2026-11-14, exported before the column existed. CM is modelled in
BULK only, so MORR's `cm_*` have no value (absent, never 0). Matching the
database shows that the export's pivot and tippecanoe kept the values the
export read. It does not test the model.

The trial root is a two-group export. Its dependency map and its list of
groups that hold barriers cover the province, while its per-group parts hold
BULK and MORR only. So `lnk_downstream_load()` against this manifest would
come up short, and the manifest's `id` still reads `habitat/fwa/v1`. Neither
matters for the tiles.

The prefix is private: a presigned URL reads the file with GDAL's
`/vsicurl/`, and an unsigned range read gets HTTP 403. The bucket's CORS rule
already allows GET and HEAD from any origin, so a browser map can read the
file through a presigned URL, which expires (seven days at most). #548's
public read will cover `habitat/` only, never this prefix, so a map that
reads the trial for longer needs a new URL each time.

## Not done here

- The province publish into `habitat/fwa/v1`: link#577.
- Deleting the trial: every object version under `habitat-trial/` (no
  noncurrent-expiry rule covers that prefix, so `aws s3 rm --recursive`
  leaves the versions), when the owner ends the trial.
