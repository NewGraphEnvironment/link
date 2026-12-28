# Review map tiles: PMTiles of the habitat review set (#694)

## Outcome

`lnk_review_tiles_build()` makes one PMTiles file and a `keys.json` from the habitat review set (#332), with no database, and `data-raw/habitat_review_tiles_publish.R` publishes them privately at `s3://fresh-bc/habitat/review_tiles/`. One layer, a feature per segment, and a column per species and stage. The code settled early; most of the review went on sentences. Their shared fault was a result measured on one case written as true of a wider set, or in another unit, and it ended only when a script listed every sentence the branch had written and each got a verdict.

## Measurement

- **One layer with a column per species and stage: 199,189 features, 65.8 MB, complete.** In the planning trial, 12 layers in one file passed tippecanoe's 500 KB tile limit and stopped, which settled the layout. That was the trial's columns (a length, and unrounded grades): with the contract's the 12 layers do build, at 160 MB, and the choice stands on size and on a map fetching every layer of a tile.
- **The tiles hold the set exactly:** 18 of 18 checks at zoom 14, and three failures on a copy with three values changed. A sampled point sits at most 0.58 Web Mercator m from the set's line, inside the 0.60 m a tile unit is there (0.33 to 0.38 m on the ground).
- **A first proof said the tiles had lost 25,471 upstream measures.** They had not: R's `as.numeric()` on an arm64 Mac is off in the last bit at 17 digits. Parsed by duckdb all are equal, and the proof fell from about 2 minutes to 29 s.
- **A line's zoom band is a lower bound.** At zoom 5, 1,395 of the 1,806 segments whose band has started are present; only zoom 14 holds all. The contract's wording changed because of it.
- **Review:** seven rounds, fifteen findings, one of them a bug (a log filter the system `grep` refuses, which would have stopped the build script), one inside an earlier fix.

## Evidence

`data-raw/logs/review_tiles_694/` (its README indexes it). Rounds: `review-round*.md` here; the plan's own review: `review-plan.md`.

## Owed

- Tell the knowledge repository the tiles' path, the layer, the column names and `keys.json`, for its review map
- Tell the infrastructure repository that a public read grant on `habitat/` must leave out `review_tiles/` as well

Closed by: the pull request for branch 694-review-map-tiles-pmtiles-of-the-habitat
