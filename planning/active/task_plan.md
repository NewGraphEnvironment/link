# Task: Habitat GeoParquet for the review map's groups: segments cut from FWA at their measures, with grades and rule status (#332)

**If done:** the review map's four watershed groups (MORR, BULK, PINE, SETN) have one habitat GeoParquet that carries, for every segment, species and stage, the Freshwater Atlas line cut at the segment's measures, the habitat flags, the grade the knowledge repository gave it and what its rule is. **If never:** the grades and the lines link draws stay in separate files with no geometry, and the review map has nothing to draw.

## Decided at the gate

No owner fork was found: the issue leaves its open points "for link to decide", and the set is private and replaced by each build. All are this session's mechanism calls (2026-12-27), measured in `findings.md`.

- **The set is three files at `s3://fresh-bc/habitat/review_segment/`,** beside the grades' `habitat/review_grade/`: `segments.parquet` (the GeoParquet), `keys.parquet` (the grades' key table, its bytes unchanged) and `receipt.json`. It is not in the export's root: that manifest covers the province, and its PUBLISH deletes and carries forward by its own rules.
- **The keys drive the rows:** one row per segment × each of the 12 keys whose `groups` is not blank (six species × rearing and spawning), 1,711,228 rows today. CM, KO, PK and RB, which the build also models, have no key and no rows; #332's corrected body says so. Westslope cutthroat has two keys and no rows, which is why `keys.parquet` ships beside the file.
- **The grades' column names stay as the knowledge repository wrote them** (`species_code`, `stage`, `stream_branch`, `grade`, `grade_class`, `no_grade`, `rule_id`, `status`, `drawn`, `rule_published`, `rule_drawn`, `difference`, `grades`): they are a contract between the two. link adds the segment's columns, `habitat_tuned`, `habitat_default`, `access`, `accessible`, `bbox` and `geometry`.
- **The `scenarios` layer becomes the receipt.** Each config's run ids, config hash, tokens, discharge source and link version go in `receipt.json`'s settings, not in a table.
- **Writer: duckdb,** with the GeoParquet 1.1 `geo` metadata written by link (`KV_METADATA`). It is already how link writes parts, it needs no GDAL build with a Parquet driver (sf's has none here), and GDAL 3.13 opens the result. The database supplies only the lines; every join runs in duckdb on checked files, as the roll-up table does.
- **CRS: EPSG:3005,** the atlas's own, so the cut is not resampled and lengths are metres. The tiles reproject.
- **Row order: by segment, then species and stage.** About 61 MB, against 442 MB ordered by species and stage, because each line repeats once per key (measured on a draft of the columns, so a ratio and not an expected size).
- **`receipt.json` through crate's writer is the set's only index,** with no `manifest.json` (a new output takes the receipt; moving the export itself is #466, not this).
- **No desktop GeoPackage.** GDAL and QGIS builds with a Parquet driver read the GeoParquet, and `ogr2ogr -f GPKG` makes one from it. Asked for again, it is one command and no code.
- **The upload is part of this work,** as the issue says ("written to a private working path"), from a clean commit after the checks pass. If it is refused as a production write, the bare command goes to the owner and into "Owed".

## The columns, in order

| column | type | from |
|---|---|---|
| `blue_line_key`, `downstream_route_measure`, `upstream_route_measure` | integer, double, double | tuned part |
| `watershed_group_code`, `linear_feature_id`, `stream_order`, `edge_type` | string, integer, integer, integer | tuned part |
| `length_metre` | double | tuned part |
| `species_code`, `stage` | string | key |
| `accessible`, `access` | logical, integer | tuned part (refused where `default` differs) |
| `habitat_tuned`, `habitat_default` | logical | each config's `rearing` where the stage is `rear`, `spawning` where it is `spawn` |
| `stream_branch`, `grade`, `grade_class`, `no_grade` | logical, double, string, string | grade row |
| `rule_id`, `status`, `drawn`, `rule_published`, `rule_drawn`, `difference`, `grades` | string | key |
| `bbox` | struct of four doubles | the line |
| `geometry` | WKB LineString, EPSG:3005 | the atlas |

The six keys with groups and no grade file have `stream_branch`, `grade`, `grade_class` and `no_grade` all NULL, and `grades` says `none`. `gradient`, `channel_width` and `mad_m3s` stay out: `gradient` differs between the configs, and each is one join away in the export.

## Phase 1: the contract and the inputs, checked before any join

- [x] A library of its own holding fresh 0.62.0 (link's pin; the shared one holds 0.61.2, and `load_all()` refuses it), set with `R_LIBS` for every test, build and check command. Check with `packageVersion("fresh")` first
- [x] `inst/extdata/review_segment_v1.yaml`: file names, the columns above with type and notes, sort order, CRS. The notes carry the issue's two limits (bull trout spawning's grades run higher off the drawn lines; near-river distances are each segment's own), and that a grade is expected use per visit and not habitat quality
- [x] `inst/extdata/epsg_3005.projjson`: the CRS as shipped text, so bytes do not move with the PROJ version; a test compares it with `sf::st_crs(3005)` as a CRS, not as text
- [x] `R/lnk_review_build.R`, internals: read the grades' `manifest.json`, then only the files it lists, from a local directory or `s3://` with `.lnk_fetch_file()` (`.lnk_part_fetch()` needs an md5 and a `key`, which these entries lack). Two entry shapes: the grades' files are `files[].parts[]` (`path`, `rows`, `bytes`, `sha256`, `keys`) with `schema` on the parent; the key table is a flat entry. Each file is held to its sha256, bytes, rows, and the names and types in `schema`
- [x] The grades' `receipt.json`, which their manifest does not list, is read as a named exception for its `recipe_id`, and refused unless every part's sha256 in it is the manifest's
- [x] Refuse, comparing sets and never order: `link_config`, `link_run_uid`, `link_config_hash` or `groups` that are not the tuned config's in the habitat catalog; a key's `groups` that are not the target groups in the catalog's `wsgs` for its species (a key with `groups` NA or empty draws no rows: `nzchar(NA)` is TRUE); a key that says `graded` or `withheld`, has groups, and has no grade file, or the reverse
- [x] Refuse in the grade files, with a count per cause: a repeated key; `species_code`, `stage` or `rule_id` that is not the path's or the key's; both or neither of `grade` and `no_grade`; a grade under a `withheld` key
- [x] Tests on fixture files, one per refusal, each shown to fail with its check removed
- [x] `data-raw/pretest_inputs.csv`: a `none` row for each new `R/` and `inst/extdata/` file; `test-pretest.R` passes

## Phase 2: the join, the lines and the file

- [x] Fetch both configs' parts with `.lnk_part_fetch()` (md5-checked), only for the key species, keep the four groups, and confirm each key's groups against the rows
- [x] Refuse, with a count per cause, comparing with `IS DISTINCT FROM`: a repeated segment key in a part; one segment key with two positions across species; a segment under one config only; `upstream_route_measure`, `linear_feature_id`, `watershed_group_code`, `access` or `accessible` that differs between the configs; a grade row with no segment, or a segment with no grade row where the key has a grade file; a grade row whose position or `accessible` differs. `length_metre` is compared within 1 mm, never exactly: it differs by up to 5e-12 m between the grades and the parts
- [x] Lines: the distinct segments go to a temporary table, `.lnk_segment_lines_sql()` cuts them (its `geom` wrapped for `ST_AsBinary()` and the bbox), `.lnk_segment_lines_refuse()` refuses any with no single line, and a cut more than 1 mm off `length_metre` is refused (this database's atlas is not the build's)
- [x] Write with one thread, ZSTD, the contract's order, `geo` metadata with the `bbox` covering; write to a temporary name and rename
- [x] Read back before returning: row count, columns and types against the contract, the `geo` key, and no NULL geometry
- [x] `receipt.json` by `crate::crt_receipt_write(publish = TRUE)`, in the shapes crate accepts:
  - `code$link`: the full commit, version, and `dirty`; an NA `dirty` (link could not read its tree) is refused first with link's own message
  - `config$files`: the contract and the projjson, each named, since an absolute path unnamed is refused
  - `config$settings`: groups, keys, and per config the `run_uid`, config hash, tokens, discharge source and exporting link version, read from the manifest's `runs[]` for the four groups only (`default`'s entry covers 241). `run_uid`, never `run_id`, which starts with a machine name
  - `inputs`: the grades by `recipe_id`; each config by `version_id`, its parts' md5s joined by `;` in key order (an `md5` field is refused, and an md5 under `sha256` too); the atlas as `none`, with why
  - `result$summary`: single numbers under flat names (`rows`, `rows_BT_rear`, `km_tuned_BT_rear`, `km_default_BT_rear`, ...)
- [x] crate 0.26.0 or later is asked for when the function runs, as the export does. `Imports:` keeps its low floor, so a host with an older crate can still model (RUNBOOK §6d)
- [x] Export `lnk_review_build(conn, catalog, grades, dir, config = "default_tuned_parent", config_default = "default", cache_dir =)`; roxygen with a `\dontrun{}` example
- [x] Tests: a fixture tree for each refusal; two builds give the same bytes for the two parquet files and the same `recipe_id` (the receipt holds its write time); a live test cuts real lines (`local_fwapg()`, `local_test_schema()` where a schema is needed)

## Phase 3: the driver and the real build

- [x] `data-raw/habitat_review_publish.R`: BUILD by default; `LNK_PUBLISH=1` uploads a built directory and rebuilds nothing. PUBLISH: the directory matches its receipt, link's tree was clean, the bucket's versioning is Enabled; the parquet files in one `.lnk_publish_run()` and the receipt in a second, since a run makes every call it is given before it stops on a failure; then read all three back by sha256, and require an unsigned request to answer HTTP 403 exactly
- [x] A stub-`aws` test holds the order (receipt last) and that a failed parquet put leaves the receipt unsent
- [x] Commit everything, the planning files included (an untracked file reads as a dirty tree), then BUILD from that commit into a directory outside the checkout; log to `data-raw/logs/review_segment_332/`
- [x] Prove the build in `proof.R`, reading the written file and never the builder's numbers or its receipt:
  - 1,711,228 rows; 902,391 of them with a grade row; rows per `no_grade` and `grade_class` equal the grade files'
  - tuned km per key equal `data-raw/logs/tuned_parent_540/README.md` at its one decimal, which other code made; both configs' km equal sums over the parts within 1e-6 km
  - every line's length, computed from the file's geometry, is within 1 mm of `length_metre`, and its two ends within 1 mm of its atlas feature's points at the two measures, on the feature's own `blue_line_key`
  - GDAL opens the file: 1,711,228 features, Line String, EPSG:3005. Required here, not skipped
  - a map of a few segments per group beside their atlas features, as an illustration and not a check
- [x] PUBLISH, then read back; keep both logs, with a README in the evidence directory

## Phase 4: what readers and later work need

- [x] RUNBOOK §6d: "The review set", with the path, the refusals, why the order is by segment, and how to rebuild; correct the "Not yet" line that lists a desktop GeoPackage
- [x] RUNBOOK §6d: a new dated sentence that the review sets under `habitat/` are private, so a public read grant leaves them out. The owner's dated sentence there keeps its words. The issue that section cites for public read, in three places, no longer resolves: say so, or drop the number
- [x] `NEWS.md` bullet under a development heading, and a short CLAUDE.md status block with what is owed
- [x] Correct #332's body: the open points as decided, the path, the columns, and the four modelled species left out

## Owed at the end (reported, done after merge)

- [ ] The knowledge repository's review-map umbrella is told the path, the columns, the row count and the four species left out, and the review-map tiles issue it plans is filed with this file as its source
- [ ] The infrastructure repository is told that a public read grant on `habitat/` must leave out the two review sets
- [ ] The shared R library's crate (0.26.0) and fresh (0.61.2) are behind; fresh goes to link's pin, 0.62.0

## Validation

- [x] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: every refusal by a fixture that fails when its check is removed; the file by `proof.R` against the parts and grade files themselves; the upload by reading it back. The test files run in independent groups at the same time, and `R CMD check` and `lintr` beside them, so no check is dropped to save time. Before measuring anything, check that no other session is using the database.
