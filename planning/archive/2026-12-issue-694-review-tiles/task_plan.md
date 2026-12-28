# Task: Review map tiles: PMTiles of the habitat review set, with each segment's grade and what its rule is (#694)

The review map for the Morice, Bulkley, Pine and Seton needs one private PMTiles file to draw from, where each segment shows, per species and stage, whether the tuned rule and `default` draw it, its grade and what its rule is. The review set (#332) is a 61 MB GeoParquet a browser cannot page through.

One command makes the tiles from whatever review set is published, so when a new set replaces it (#690 may cause one) the tiles are made again the same way.

## Decided at the gate

No plan gate in this pane: parked for the coordinator's plan gate. Each of these is a mechanism, decided while planning on 2026-12-28; the measurements are in `findings.md`.

- **One layer, one feature per segment, a column per species and stage.** The 12 species and stages as 12 layers of one file failed in the trial, which carried a length column and unrounded grades: tippecanoe stopped at zoom 9 on its 500 KB tile limit. A map fetches whole tiles, so layers in one file would not have let it fetch one key alone either; only a file per key does, at about 46 MB each for the large ones, against 75 MB for the one wide file. A view of the wide file costs 13 to 604 KB, at most about 1.5 times one key's file from zoom 8 up where that key has lines, and changing species then fetches nothing.
- **A contract of its own, `review_tiles_v1.yaml`,** as the change tiles have. `tiles_habitat_v2.yaml` cannot gain columns in place.
- **Column names are the review set's own,** as `<species>_<stage>_<column>` in lower case (`bt_rear_habitat_tuned`, `bt_rear_grade_class`), and `<species>_access` once per species. `accessible` is left out: where the two disagree, `access` is right.
- **A key's words live in `keys.json` beside the tiles,** all 14 keys, so westslope cutthroat's status is there with no lines. tippecanoe takes no metadata of ours beyond a name and a description, and a browser cannot read `keys.parquet`. The three limits the map says beside the grades are in the contract, and `keys.json` carries them.
- **`grade` is rounded to 4 decimals** and `grade_class` is copied from the set, so colour by the class. It keeps the strings tippecanoe pools small.
- **Every segment is a feature,** drawn or not, first shown at the zoom its stream order has in the other tiles. A line of order 1 first shows at zoom 12.
- **Path: `s3://fresh-bc/habitat/review_tiles/`,** beside `review_grade/` and `review_segment/`, private and replaced by each build: `review.pmtiles`, `keys.json`, `receipt.json`. A directory of its own because the review set's receipt names exactly the files beside it.
- **No database.** The lines come from the review set, reprojected with sf, which gives the coordinates the database gives (within 1e-13 degrees on 400 points).

Every R command, in every phase, runs with `R_LIBS` naming a library that holds link's pinned fresh (0.62.0): `load_all()` refuses an older one, which the shared library can hold. The library's path is in the machine's own notes, and stays out of every committed file and log.

## Phase 1: the contract and the features

Changed by the review: the columns, layer, coordinate digits and `keys.json` layout are written out; the fixtures gain `reference`; a fetch route is named.

- [x] `inst/extdata/review_tiles_v1.yaml`:
  - files `review.pmtiles` and `keys.json`; layer `habitat_review`; bands and zooms as `tiles_habitat_v2.yaml`
  - segment columns `blue_line_key`, `downstream_route_measure`, `upstream_route_measure`, `watershed_group_code`, `stream_order`, `edge_type`
  - per species and stage, `<species>_<stage>_` and each of `habitat_tuned`, `habitat_default`, `grade`, `grade_class`, `no_grade`, `stream_branch`; per species, `<species>_access`
  - flags (`stream_branch` included) are 0 or 1; any value blank in the set is absent. `stream_branch` is blank where the key's `grades` is `none`
  - `grade` at 4 decimals, so 0 is a grade under 0.00005 (15,053 rows of the published set) and never "no grade", which is an absent value
  - the fields of `keys.json` (Phase 2), and the three limits as sentences. The one on lines with no segment names its four groups beside its figure (1,107 of 65,617 km in the Bulkley, Morice, Pine and Seton), so it stays true if the set's groups change
- [x] `helper-review.R`: `review_keys()` gains `reference` (double), and `local_review_grades()` writes it to the key table and its manifest schema. `.lnk_review_grade_cols` is left alone
- [x] Tests first, `tests/testthat/test-lnk_review_tiles.R`, on the sets that helper builds: one feature per segment; every column's value written out; a species not modelled in a segment's group has no property; a withheld grade has `no_grade` and no `grade`; a FALSE flag is 0; a grade that rounds to 0 is 0; the measures round-trip exactly
- [x] `R/lnk_review_tiles.R`, reading: the contract; then a set from a directory or an `s3://` address. The receipt's `output$name` must be `review_segment`, each file must match the size and sha256 the receipt names, `segments.parquet` must have the columns of `review_segment_v1.yaml`, and `keys.parquet` every key column `keys.json` needs. `.lnk_review_fetch()` gains its cache folder and its wording as arguments, today's values by default, and the set is cached under `review_segment/`
- [x] Writing: newline-delimited GeoJSON in `blue_line_key`, `downstream_route_measure` order, coordinates in WGS84 at 7 decimals as the other tiles. The text is assembled in duckdb SQL without its `json` extension, which is not in the R package and would be downloaded. The measures go through duckdb's own cast to text, which round-trips; jsonlite writes 15 digits and would move them
- [x] Refuse, with a count: a segment whose rows disagree on a segment column, its line or its access; two rows for one segment, species and stage; a string value that would need escaping
- [x] Rows in `data-raw/pretest_inputs.csv` for the new R file and contract (`none`), so the pre-run gate does not refuse them as unmapped

## Phase 2: the build

Changed by the review: the receipt's fields are named (crate refuses a field of our own in `context`), and the read-back's method is given.

- [x] `lnk_review_tiles_build(set, dir, cache_dir)`, exported: features, tippecanoe through `.lnk_tippecanoe_args()` in a directory of its own with `name = "link habitat review"`, then `keys.json`, then the receipt. That helper is not edited: its output is part of the released tiles' pinned fingerprint. The old receipt is removed first, so a failed build leaves none
- [x] `keys.json`: `contract_version`, `layer`, `review_segment_recipe_id`, `config_tuned` and `config_default` (from the set's receipt), `groups`, `limits`, and `keys`, one per row of the key table: `rule_id`, `species_code`, `stage`, `column_prefix`, `status`, `drawn`, `rule_published`, `rule_drawn`, `difference`, `grades`, `reference`, `groups`. `groups` is always an array, empty for a key with none, whose `column_prefix` is null. A missing value is null, never left out or "NA"; numbers keep their full digits
- [x] Read back before the receipt is written: tippecanoe exited 0; the PMTiles header's top zoom (byte 101, counted from 0) is the contract's; and `tippecanoe-decode -c` at that zoom, streamed in chunks with the two key columns read by pattern, gives as many distinct segments as features written. Its exit status is checked, and both programs are looked for before anything is built. tippecanoe can stop part way and leave a file: it did, at zoom 8, in the 12-layer trial
- [x] The receipt, by crate:
  - `output$name` `review_tiles`; `lockfile = NULL`, `publish = TRUE`
  - `recipe$code$link` (commit, version, dirty), read before anything is written, and the commit checked again at the end, as `lnk_review_build()` does; `recipe$config$files` the new contract; `recipe$inputs$review_segment` the set's `recipe_id`
  - `context$inputs$review_segment` the sha256 of each of the set's files, with no `href`; `context$toolchain$tippecanoe`; `context$run$features_md5`
  - `result$parts` the two files; the summary holds features, and rows per key
- [x] Tests: the same set gives the same bytes twice; a fixture tiled and decoded holds its values; a tippecanoe that fails, or stops at a lower zoom, is an error and leaves no receipt. `.lnk_pkg_git_state` is mocked for the tiles build too, since `review_build()`'s mock ends when it returns. Those needing tippecanoe skip with "tippecanoe not installed", which the CI job accepts

## Phase 3: publishing

Changed by the review: PUBLISH is told where the live set is, and the code clean-up moves here from Phase 6.

- [x] `.lnk_review_publish()` and `.lnk_review_publish_check()` take what they send (the output's name, its files, their content types and the words of the progress line) as an argument, the review set's by default, so its tests pass unedited. Types: `application/vnd.pmtiles` and `application/json`
- [x] `data-raw/habitat_review_tiles_publish.R`: BUILD by default, `--dir=` and `--set=`; PUBLISH with `LNK_PUBLISH=1`, `--dir=`, `--set=` and `--target=`. `--set` defaults to `s3://fresh-bc/habitat/review_segment` and `--target` to `s3://fresh-bc/habitat/review_tiles`. An option the mode does not take is refused
- [x] PUBLISH reads `<set>/receipt.json` before any put, and refuses tiles whose `context$inputs` sha256s are not the ones it names: the set was replaced since, or was never published
- [x] Tests through the `aws` stub, with a review set put in its store first: receipt last, each file read back, 403 for an unsigned request, stale tiles refused before any put
- [x] `devtools::document()`, lintr on the changed files, `pkgdown::check_pkgdown()`, `devtools::test()` in full
- [x] `/code-check branch` over Phases 1 to 3 before Phase 4, since the receipt records the commit the tiles are built from. If R code or the contract changes after Phase 4, build, prove and publish again

## Phase 4: build, prove, publish

Changed by the review: the proof's tolerance, how the altered copy is used, and what must be committed first.

- [x] Commit everything first, `planning/active/` included: an untracked file anywhere but `data-raw/logs/` marks the tree dirty, and PUBLISH refuses the build. Build into a directory outside the checkout
- [x] `data-raw/logs/review_tiles_694/proof.R`, which uses none of the builder's code: decode the top zoom and compare every segment and column with `segments.parquet`, in each group. Flags, access, classes and reasons exactly; grades within 5e-5 plus 1e-9 (1,209 correctly rounded grades differ by a hair over 5e-5); absent exactly where the set is blank. Hold a sample of lines to the set's within a tile unit. About a minute
- [x] Show the proof can fail: compare the same tiles, not tiled again, with a copy of the set in which one flag, one grade and one `no_grade` are changed; those checks fail and no others
- [x] PUBLISH to the private path; the log says each file read back as sent and refused unsigned (403). If the harness refuses the upload, report it and hand over the one command

## Phase 5: the file opens on a map

Changed by the review: the screenshots stay out of this public repository.

- [x] `data-raw/logs/review_tiles_694/page.html`: MapLibre and the pmtiles reader at pinned versions, one species and stage at a time from a list, coloured by grade class, with drawn by tuned, by `default` or by both told apart, the key's status, what is drawn, the difference and the three limits beside it, over a basemap that names towns. A page to check the file, not the review map, whose hosting is outside this issue
- [x] Open it on the published file through signed addresses passed at run time, never written to a file, a log or a commit; capture after a real wait. Screens: a graded key, a withheld one (coho rearing), a key with no grades, and grayling in the Pine. Commit the page and a table saying, per screen, how many segments were read from it and how many equalled the set, with no grade in it
- [x] Read each screenshot against the cartography checks, keep them outside the checkout, and send them to the owner from the session (SendUserFile)

## Phase 6: docs

- [x] RUNBOOK §6d, "The review tiles", and the paragraph on what stays private under `habitat/` names `review_tiles/` too
- [x] `data-raw/logs/review_tiles_694/README.md`: what was measured, the three layouts' figures, the proof
- [x] CLAUDE.md status block
- [x] PR body: `Bump: minor`, and each of the issue's "Done when" lines with its evidence

## Owed at the end (reported, done after merge)

- [ ] Tell the knowledge repository the tiles' path, the layer, the column names and `keys.json`, for its review map
- [ ] Tell the infrastructure repository that a public read grant on `habitat/` must leave out `review_tiles/` as well

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

- The tiles are at their path with their sources' sha256s in the receipt, and an unsigned request answers 403: `publish.log`.
- Flags and grades match the review set in each group: `proof.R`, and the altered copy that fails it.
- One species and stage at a time in a MapLibre page: the values read from the page, and the screenshots sent to the owner.
- `devtools::test()` in full, with the review set's own publish tests unedited.
