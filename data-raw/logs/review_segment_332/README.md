# The habitat review set: what it holds, and how it was checked (link#332)

**Verified:** 2026-12-28 · **Issues:** #332 · **Produced by:** `run.sh`, `proof.R`, `altered.R` and `mutants.py` (this directory), over `lnk_review_build()` and `data-raw/habitat_review_publish.R`

One GeoParquet of what `default_tuned_parent` and `default` draw in MORR, BULK, PINE and SETN, with the knowledge repository's grade for each segment and the status of its rule. Published privately at `s3://fresh-bc/habitat/review_segment/` as `segments.parquet`, `keys.parquet` and `receipt.json`. Contract: `inst/extdata/review_segment_v1.yaml`. Mechanics: RUNBOOK §6d, "The review set".

## Measurement

| | |
|---|---:|
| rows | 1,711,228 |
| segments | 199,189 |
| keys (species and stage) | 12 |
| rows with a grade row | 902,391 |
| `segments.parquet` | 60.9 MB |
| time to build, inputs cached | about 10 s |
| largest gap between a line's length and `length_metre` | 3.3e-10 m |
| largest gap between a line's end and its place on its atlas feature | 1.6e-10 m |

Rearing by config, km over the four groups, connection lines (edge type 1450) included, as the flag has them:

| species | tuned | `default` |
|---|---:|---:|
| bull trout | 5,148.2 | 9,372.0 |
| chinook | 3,464.6 | 4,718.3 |
| coho | 4,370.3 | 5,323.2 |
| grayling | 1,039.5 | 1,210.5 |
| sockeye | 842.0 | 859.3 |
| steelhead | 3,646.1 | 5,813.7 |

The tuned km equal the table in `data-raw/logs/tuned_parent_540/README.md` at its one decimal, which other code made. Spawning, and the rows per grade class, are in `km.csv` and `grade_counts.csv`.

**64 rows have `access` 1 and `accessible` false.** `access` is right (RUNBOOK §3). None of them draws habitat or holds a grade.

**Some atlas lines have no row:** 1,107 of 65,617 km in the four groups have no local watershed code, mostly side channels, and link models no segment on them.

**Built from `98640e6f` and uploaded on 2026-12-28 UTC.** Each file read back as it was sent, and an unsigned request for each is refused (`publish.log`, which gives their S3 versions).

## How it was checked

- **`proof.R` reads the written file against its inputs,** never the builder's numbers or its receipt: 19 checks, in `verdict.csv`. It needs a GDAL with the Parquet driver.
- **`altered.R` shows it can fail.** Four copies with one column changed on one stream (`habitat_default`, `grade`, `status`, the line) each fail the checks for that thing and no others (`altered.csv`).
- **`mutants.py` breaks the builder one place at a time** and runs the test that covers it: 45 refusals removed and 25 columns written with a wrong value, all 70 caught, and the 12 tests pass on the unbroken source (`mutants.csv`). The refusals written in SQL are switched off inside the tests themselves.
- `lines.png`: a few segments of each group beside their atlas features. An illustration, not a check.

## Evidence

- Build and upload: `build.log`, `receipt.json`, `proof.log`, `publish.log`.
- Results: `verdict.csv`, `km.csv`, `grade_counts.csv`, `lines.png`, `altered.csv`, `mutants.csv`.
