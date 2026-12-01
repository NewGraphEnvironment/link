# Habitat tiles: feasibility and verdict (link#335)

Measured on m1, 2026-12-01 UTC, from the published root
`s3://fresh-bc/habitat/fwa/v1/` (config `default`, exported 2026-11-14,
108 parts, 9 species, built before `access` was added, so every `access`
reads NULL), tippecanoe v2.79.0 (Homebrew), link at this branch with fresh
v0.57.0 from a scratch library.

## Files

- `load_scratch.R` / `.log`: the root's `default` into `zz335.fwa_v1_segment`
  on the local fwapg: 20,619,892 rows, 108 parts, 12.6 min.
- `lines_check.R` / `.log`: Phase 1. Every BULK and MORR row (470,492, per
  species) cuts from its FWA feature (`linear_feature_id`) to one 2D line
  within 2.6e-10 m of `length_metre`; 9,195 rows sit past their feature's
  upstream measure by at most 9.1e-13 m and still cut.
- `spike.R`: GeoJSONSeq from the scratch table (species wide, one feature per
  segment, `tippecanoe.minzoom` by stream order), then tippecanoe.
  `spike_bulk_morr.log`, `spike_province.log` hold its timing lines. The
  province run passed `-N` unquoted, so tippecanoe read two of its words as
  missing input files, warned and carried on with the real one (its
  description reads `link`); fixed (`shQuote()`) before the BULK+MORR rerun.
  tippecanoe skips a missing input with only a warning.
- `stats.py`: per zoom, segments expected (minzoom at or below it), distinct
  `(blue_line_key, downstream_route_measure)` read back with GDAL's PMTiles
  driver (Homebrew GDAL 3.13), segments shorter than one tile unit there, and
  tile count, largest tile, largest line count (`tippecanoe-decode --stats`).
  `stats_bulk_morr.txt` (ends with two md5s of one input tiled twice),
  `stats_province.txt`.

## Measurement

| | BULK + MORR | province |
|---|---:|---:|
| segments (features) | 71,339 | 5,457,601 |
| GeoJSONSeq written | 0.1 min, 97 MB | 5.0 min, 6.6 GB |
| tippecanoe | 0.1 min | 12.6 min |
| PMTiles | 19.5 MB | 1,460 MB |
| at z14: read back / missing / under one unit | 71,339 / 0 / 2 | 5,457,541 / 60 / 131 |
| largest tile | 59 KB (z8) | 304 KB (z6) |

At every zoom the segments missing from the tiles are fewer than those
shorter than one tile unit there (about 0.35 m at z14 near 54°N), so the loss
is sub-unit segments, which collapse to a point. The largest tile is under
tippecanoe's 500 KB limit at every zoom, so it thinned nothing, and its log
names no dropped tile. The file is under `put-object`'s 5 GB single-put limit
more than three times over, so a single PUT keeps its ETag the md5 PUBLISH compares.

Same input, same bytes: one GeoJSONSeq tiled twice gives one md5, with and
without `--read-parallel`, as long as the output name is the same.
tippecanoe writes its command line into the metadata (`generator_options`),
so the builder runs it in its own directory with relative names.

## Verdict

The contract as drafted: one layer `habitat`, zooms 5 to 14, a segment first
appearing at z5 (stream order 8 and up) through z12 (order 1), tippecanoe's
defaults otherwise (no dropping options). A province build from the parts is
about 30 min on m1 (12.6 load, 5.0 write, 12.6 tile), with 7 GB of scratch
disk for the GeoJSONSeq.
