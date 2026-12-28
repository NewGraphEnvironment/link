# Findings — Habitat GeoParquet for the review map's groups (#332)

## Issue context

The body as read 2026-12-27 is on #332; in short:

- One row per segment × species × stage for MORR, BULK, PINE and SETN, as GeoParquet, to a private working path under `habitat/` that each build overwrites. Each row: position, geometry, the tuned and `default` flags, the grade, and the key's status with what link draws of its rule.
- Tuned flags from config `default_tuned_parent`, the others from `default`, both in `habitat/fwa/v1`.
- Geometry: the row's atlas feature by `linear_feature_id`, cut with `ST_LocateBetween()`, 2D, one part, refused otherwise.
- Grades at `habitat/review_grade/`: `manifest.json` first, then the files it lists. A key's status comes from `keys.parquet`, never through a grade's row, since eight keys have no grade rows.
- Open for link: the `scenarios` layer, the writer, the desktop GeoPackage.
- Only comment: this session's claim.

## Measured while planning (2026-12-27, read-only)

| question | answer |
|---|---|
| Do the two configs hold the same segments in the four groups? | Yes: 199,189 (BULK 42,534; MORR 28,868; PINE 46,777; SETN 81,010), none under one config only, for all ten species. `upstream_route_measure`, `linear_feature_id`, `access` and `accessible` never differ |
| `length_metre` between the configs | differs on 13,397 bull trout rows, by at most 9.1e-13 m |
| `gradient` between the configs | differs on 36,557 bull trout rows, as expected (the parent's) |
| Does every grade row join one segment? | 902,391 of 902,391, exact on `(blue_line_key, downstream_route_measure)` within a species and stage; no position or `accessible` difference |
| `length_metre`, grades against parts | differs on 843,744 rows by at most 5.2e-12 m, so an exact comparison would refuse the real files |
| Rows | 1,711,228 = 2 × (BT 199,189 + GR 46,777 + CH, CO, SK, ST 152,412 each) |
| Lines | 199,189 cuts, one part each, all LineString, none without a feature, at most 3.3e-10 m off `length_metre`, 4,452,149 vertices, 4.5 s |
| File | 61 MB ordered by segment (geometry 44 MB), 442 MB ordered by species and stage; about 1 s to write; GDAL 3.13.3 opens it as Line String in NAD83 / BC Albers with 1,711,228 features |
| Drawn km, tuned | BT rearing 5,148.2, CH rearing 3,464.6, CO rearing 4,370.3, GR rearing 1,039.5, SK rearing 842.0, ST rearing 3,646.1: the figures in `data-raw/logs/tuned_parent_540/README.md` |
| Grades off the drawn lines | many: 32,607 of 50,445 graded bull trout spawning segments are not drawn |

Keys with grade rows: bull trout rearing and spawning, chinook, grayling and steelhead rearing (`graded`), coho rearing (`withheld`). The other six with groups have none. The two westslope cutthroat keys have blank `groups`.

## Code to reuse

- `.lnk_segment_lines_sql()`, `.lnk_segment_lines_refuse()` (`R/lnk_segment_lines.R`): takes any relation, so a temporary table works
- `lnk_catalog()`, `.lnk_part_fetch()`, `.lnk_fetch_file()`, `.lnk_catalog_cols()`
- `R/lnk_scenario_rollup.R`: the nearest pattern (parts read in duckdb, database for one lookup, refusals named with counts, one thread for stable bytes)
- `R/lnk_tiles_diff.R`: the causes two configs' segments are refused on
- `R/lnk_publish.R`: `.lnk_publish_run()`, `.lnk_publish_put_call()`, `.lnk_publish_put_version()`

## Watch for

- `.lnk_part_parse()` gives a part's config and species; the parts themselves have neither column.
- A key's rearing flag is `rearing` and its spawning flag `spawning`; the stage words are `rear` and `spawn`.
- `default` was exported at `acc-v10` and the tuned build at `acc-v11`; they differ only in coho in one group outside the four. A later export of `default` with other cuts would be refused, which is right.
- duckdb needs a bytea column as a list of raw vectors: registering what RPostgres returns works after dropping its class.
- `crt_receipt_write()` is in the installed crate 0.26.0. It returns the receipt's SHA-256, not the receipt.
- Group lists come in three orders (the grades' manifest, the export's entry, the keys): compare as sets.

The plan was reviewed before the baseline: `review-plan.md`.

## While building (2026-12-28)

- `altered.R` first wrote its copies without the `geo` metadata, so `proof.R`'s "GDAL opens it" failed on all four whatever had been altered. The copies now carry it, and each fails only the checks for its own change.
- **`accessible` false with `access` 1 (64 rows):** side channels and connections with the watershed codes of a main-stem reach that holds a barrier. The habitat step compares other streams by code alone and blocks them; `access` reads measures and does not. No barrier was lifted (code-check round 2).
- Trial build, uncommitted tree, cached inputs: 10.4 s, 1,711,228 rows, 199,189 segments, 60,906,880 bytes. Lines at most 3.3e-10 m off `length_metre`; ends at most 1.6e-10 m off their atlas feature.
- **`default` draws more rearing than the tuned config** in the four groups (km): BT 9,372.0 against 5,148.2, CH 4,718.3 / 3,464.6, CO 5,323.2 / 4,370.3, GR 1,210.5 / 1,039.5, SK 859.3 / 842.0, ST 5,813.7 / 3,646.1.
- **duckdb 1.5.6 reads a BLOB column named by a file's `geo` metadata as `GEOMETRY(...)`,** with no spatial extension loaded; `SET enable_geoparquet_conversion = false` gives the stored bytes, which a check of the written column types needs.
- `Rscript -e "<code>"` unescapes backslashes, so code with regexes must be run from a file (`mutants.py` measured nothing until it was).
- crate exports no way to recompute a receipt's `recipe_id` without its validator, which needs a package link does not use. Raise with crate if a second reader needs it.
- link has no `.gitattributes`; crate advises pinning line endings for files whose bytes enter a `recipe_id` (the contract and the CRS text do). Every host that builds is macOS or Linux, so not done.
- Issue #548 (public read) no longer exists; `RUNBOOK.md` now names the change without the number.
- Two `test-pretest.R` tests skip on this machine; the reasons were not read.
