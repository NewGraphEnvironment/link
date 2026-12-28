# The habitat review set (#332)

## Outcome

`lnk_review_build()` joins the habitat that `default_tuned_parent` and `default` draw in MORR, BULK, PINE and SETN to the knowledge repository's grades, cuts each segment's line from the Freshwater Atlas, and writes one GeoParquet with the grades' key table and a receipt. `data-raw/habitat_review_publish.R` builds and uploads it; the set is at `s3://fresh-bc/habitat/review_segment/`, private. The desktop GeoPackage first asked for is not built: a GDAL or QGIS with the Parquet driver reads the file, and one command converts it. How it works: RUNBOOK §6d, "The review set".

What was learned: ordering the rows by segment, not by species, makes the file seven times smaller, because each line repeats once per key. duckdb writes GeoParquet with no GDAL, and reads its geometry back as a type of its own unless told not to. Some atlas lines hold no segment in any build, so a gap on a map of segments is not "no habitat".

The review took four rounds and found no defect in the builder. What it found were statements: 13 of the branch's 267 were false when round 3 read each one back from the code or the data, one of them (`accessible`) reworded wrongly twice before its explanation was cut. It also found a test whose fixture could not tell the two habitat flags apart; the test now holds every column.

## Measurement

| | |
|---|---:|
| rows / segments / keys | 1,711,228 / 199,189 / 12 |
| `segments.parquet`, by segment / by species and stage | 61 MB / 442 MB |
| build, inputs cached | 13 s |
| line length against `length_metre`, at most | 3.3e-10 m |
| line ends against their atlas feature, at most | 1.6e-10 m |
| atlas lines with no segment, four groups | 1,107 of 65,617 km |
| refusals removed / columns written wrong, each caught by a test | 45 / 25 |

The 442 MB is from a draft of the columns, so it is a ratio and not an expected size.

## Evidence

`data-raw/logs/review_segment_332/` (its README).

## Owed

- The knowledge repository's review-map umbrella is told the path, the columns, the row count and the four species left out, and the review-map tiles issue it plans is filed with this file as its source
- The infrastructure repository is told that a public read grant on `habitat/` must leave out the two review sets
- The shared R library's crate (0.26.0) and fresh (0.61.2) are behind; fresh goes to link's pin, 0.62.0

Closed by: the pull request for branch 332-habitat-geoparquet-for-the-review-map-s
