# The review map's tiles: what they hold, and how they were checked (link#694)

**Verified:** 2026-12-28 · **Issues:** #694 (from #332) · **Produced by:** `run.sh`, `proof.R`, `altered.R`, `screens.R` and `page.html` (this directory), over `lnk_review_tiles_build()` and `data-raw/habitat_review_tiles_publish.R`

One PMTiles file a map draws the habitat review set from: a line per segment, with access per species, and per species and stage whether `default_tuned_parent` and `default` draw it. Where the review set has a grade, or a reason for having none, the tiles have it too. What each rule is stands in a small file beside it. Published privately at `s3://fresh-bc/habitat/review_tiles/` as `review.pmtiles`, `keys.json` and `receipt.json`. Contract: `inst/extdata/review_tiles_v1.yaml`. Mechanics: RUNBOOK §6d, "The review tiles".

## Measurement

| | |
|---|---:|
| segments, each one feature | 199,189 |
| columns | 58 |
| species and stages with columns | 12 |
| keys in `keys.json` | 14 |
| `review.pmtiles` | 65.8 MB |
| zooms | 5 to 14 |
| time to build | under a minute |
| furthest a sampled point in the tiles sits from the set's line, at zoom 14 | 0.58 Web Mercator m |
| furthest a vertex of the set's line sits from the tiles', at zoom 14 | 0.95 Web Mercator m |

The two distances are over 1,000 sampled segments. A tile unit at zoom 14 is 0.60 Web Mercator m. On the ground at these latitudes (50 to 56 degrees north) a Web Mercator metre is 0.56 to 0.64 m, so a unit is 0.33 to 0.38 m.

**Built from `04795ae8` and uploaded on 2026-12-28 UTC.** Each file read back as it was sent, and an unsigned request for each is refused (`publish.log`, which gives their S3 versions).

### Why one layer with a column per species and stage

Three layouts were tried on the published set while planning, with a length column and unrounded grades, which the contract does not have:

| layout | features | file | result |
|---|---:|---:|---|
| one layer, a column per species and stage | 199,189 | 74.9 MB | complete; largest tile 194 KB |
| 12 layers in one file | 1,711,228 | none | tiles pass 500 KB from zoom 7, and tippecanoe stops |
| a file per species and stage (chinook rearing) | 152,412 | 45.7 MB | complete; largest tile 160 KB |

A view of 1440 by 900 pixels near Houston at zoom 9 fetches 468 KB from the first and 351 KB from the third, which would need twelve files. The published file is the first layout. With the contract's own columns the 12 layers do build, to 160 MB, but a map fetches every layer of a tile and tiles at zooms 8 to 10 leave out more short lines (measured in `/code-check` round 5).

## How it was checked

- **`proof.R` decodes the tiles at zoom 14 and compares every segment and column with the review set,** in each watershed group, using none of the builder's code: 18 checks, all passing (`verdict.csv`; `groups.csv` has the counts by group). Flags, access, classes and reasons are equal exactly. Grades are written to four decimals and compared to that. A column is absent exactly where the set is blank.
- **`altered.R` shows it can fail.** The same tiles held to a copy of the set with one flag, one grade and one reason changed fail those three checks and no others (`altered.log`).
- **`page.html` draws the published file,** one species and stage at a time, and `screens.R` reads the values back from it. On four screens each segment read equals the set (`screens.csv`):

| screen | segments read | equal to the set |
|---|---:|---:|
| chinook rearing near Houston, graded | 3,658 | 3,658 |
| coho rearing near Houston, grades withheld | 3,658 | 3,658 |
| steelhead spawning near Lillooet, no grades made | 8,666 | 8,666 |
| grayling rearing near Chetwynd | 4,139 | 4,139 |

The screenshots show private grades, so they are not in this repository. `page.html` is for checking the file; it is not the review map.

## Reading them

- **Look a segment up at zoom 14.** A line too short to draw at a lower zoom is left out of it.
- **Compare numbers with duckdb or a JSON parser, not R's `as.numeric()`,** which is off in the last bit for about one `upstream_route_measure` in eight.
- **The page pins maplibre-gl 5.24.2,** the last major version with a build a plain script tag can load, and pmtiles 4.5.0.

## Evidence

- Build and upload: `build.log`, `receipt.json`, `publish.log`.
- Results: `proof.log`, `verdict.csv`, `groups.csv`, `altered.log`, `screens.csv`.
