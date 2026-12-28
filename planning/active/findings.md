# Findings — Review map tiles: PMTiles of the habitat review set, with each segment's grade and what its rule is (#694)

## Measured while planning (2026-12-28)

From the published set (`segments.parquet` sha256 `f8bbed72…`, `keys.parquet` `148afb14…`, both equal to its receipt), tippecanoe v2.79.0, zooms 5 to 14, a line first shown by stream order as in `tiles_habitat_v2.yaml`, no dropping options, 4 threads each.

| layout | features | file | tippecanoe | result |
|---|---:|---:|---:|---|
| one layer, a column per species and stage | 199,189 | 74.9 MB | 13 s | complete; largest tile 194 KB (zoom 9) |
| 12 layers in one file | 1,711,228 | - | 27 s | fails: tiles over 500 KB from zoom 7, complete only through zoom 8, exit 100 |
| a file per key (chinook rearing) | 152,412 | 45.7 MB | 8 s | complete; largest tile 160 KB |

Compressed KB a 1440 x 900 view fetches, wide file against chinook rearing's own:

| centred on | zoom 7 | 8 | 9 | 10 | 11 | 12 | 14 |
|---|---|---|---|---|---|---|---|
| Houston | 199 / 88 | 246 / 185 | 468 / 351 | 438 / 326 | 233 / 171 | 171 / 129 | 21 / 14 |
| Lillooet | 138 / 106 | 294 / 228 | 502 / 405 | 604 / 507 | 365 / 313 | 145 / 125 | 34 / 26 |
| the Morice | 185 / 88 | 207 / 156 | 365 / 274 | 397 / 290 | 268 / 194 | 136 / 104 | 22 / 15 |

- **Every one of the 199,189 segments is in the wide file at zoom 14** (271,569 features, a line being cut at tile edges).
- Only 38,463 of the 199,189 segments are drawn by either config for any key.
- Reading the set, reprojecting 4,452,149 vertices and writing the wide features took about 12 s. sf and the database give the same coordinates: at most 8.5e-14 degrees apart on 400 points.
- duckdb's R package does not carry the `json` extension: `json_object()` stops with an autoload error until it is installed from the network.
- The trial's columns had short names, `length_metre` and unrounded grades; the contract's differ, so the final size does too, and with the contract's columns the 12 layers do build, to 160 MB (round 5).
- The bucket's CORS rule allows GET and HEAD from any origin and exposes `ETag`. Its 30-day rule for replaced copies is by prefix.

## Read in the code

- `.lnk_tippecanoe_args()` (`R/lnk_tiles_build.R`) takes any contract with `layer`, `minzoom`, `maxzoom` and a name.
- `.lnk_review_publish()` and `.lnk_review_publish_check()` (`R/lnk_review_build.R`) are fixed to the review set's name, files and Parquet content type.
- crate's receipt takes one identity per input in the recipe, and each input's own result in `context$inputs`.
- `helper-review.R` builds whole small sets with no database, so the tiles' tests need none. Its key table lacks `reference`, which the published one has.
- link's checkout needs fresh 0.62.0 or later to load; crate 0.26.0 is enough for the receipt.

## Found while building (2026-12-28)

- **R's `as.numeric()` is not correctly rounded at 17 digits on an arm64 Mac,** where it has no long double (the same steps in C on x86-64 misread none; round 6). It misread the last bit of 12,460 of 100,000 upstream measures printed by `tippecanoe-decode`, so a first proof read the tiles as having lost 25,471 upstream measures and 19 keys. duckdb parses all 199,189 as the set's own values. Parse with duckdb or jsonlite when comparing doubles written as text.
- **At zoom 14 a point sits up to 0.58 m from the set's line, and a vertex up to 0.95 m from the drawn one** (1,000 segments, in Web Mercator metres, where a tile unit is 0.60; on the ground here a unit is 0.33 to 0.38 m): rounding to the unit, and tippecanoe dropping vertices within a unit of the line.

## Issue context

**If we do it:** the review map for the Morice, Bulkley, Pine and Seton has one private PMTiles file to draw from, where each segment shows, per species and stage, whether the tuned rule and `default` draw it, its grade and what its rule is. **If we never do:** the review set (#332) stays a 61 MB GeoParquet a browser cannot page through, and the tuned definitions are not looked at on a map.

Member of the knowledge repository's umbrella for reviewing the tuned habitat definitions on a map, whose "To file when reached" asked for it.

## What it reads

`s3://fresh-bc/habitat/review_segment/` (private), published 2026-12-28 by `data-raw/habitat_review_publish.R`: `segments.parquet`, `keys.parquet` and `receipt.json`. Contract: `inst/extdata/review_segment_v1.yaml`. 1,711,228 rows on 199,189 segments in MORR, BULK, PINE and SETN, one row per segment, species and stage, so a line repeats 4 times in PINE and 10 times in the other three groups.

## What the tiles carry

Per segment, for each species and stage a key names in its group:

- habitat under the tuned config and under `default` (`habitat_tuned`, `habitat_default`)
- the grade and its class, or why there is none (`grade`, `grade_class`, `no_grade`), and `stream_branch`
- access (`access`; where it and `accessible` disagree, `access` is right)

Per key, once: its status (tuned, underpowered, no response, no stream rule), what is drawn of its rule (the published rule, part of it, or `default`) and the difference in words. The status of a key with no lines (westslope cutthroat) is in `keys.parquet` alone, and the map shows it.

Leave a value absent, never 0, where a species is not modelled in a segment's group or a grade is withheld.

## To settle in the plan

- **A contract of its own, or a new version of the habitat tiles'.** `tiles_habitat_v2.yaml` has no column for these and cannot gain one in place. The change tiles are a contract of their own (`tiles_habitat_diff_v1.yaml`), and this set has its own root and only four groups, which points the same way.
- **One feature per segment with a column per species and stage, or one layer per species and stage.** Measure both: the first draws each line once, the second lets a map fetch one key's lines alone.
- **Where the key's words live:** in the tiles' metadata, or read from a small file beside them.
- **The path,** private, under `habitat/`, replaced by each build as the review set is.

## Limits the map says beside the grades

- A grade is expected use per standard electrofishing visit, not habitat quality, and bull trout spawning's does not compare with rearing's.
- Bull trout spawning's grades run higher off the lines drawn than on them.
- Atlas lines with no local watershed code have no segment, so a gap is not "no habitat" (1,107 of 65,617 km).

These are in the review set's contract and in the knowledge repository's `research/review_grades.md`.

## Beside it

#690 asks whether the untuned upper flow limits that leave the Bulkley and Morice main stems out of chinook, coho and steelhead rearing are removed before the first review. If they are, the build, the grades and the review set are made again and these tiles from them, so one command makes the tiles from whatever review set is published, and the tiles record the review set's receipt.

## Done when

- [ ] the tiles are at their private path with their sources' sha256s, and an unsigned request for them answers 403
- [ ] a tile's flags and grades match the review set's rows for the same segments, in each group
- [ ] the file opens in a MapLibre page with one species and stage shown at a time

Relates to #332, #335, #577, #593, #690

