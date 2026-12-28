# Code check, round 1 — review map tiles (#694)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of all 14 mechanisms, evidence rows skipped; "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "\"Public bucket\" ≠ listable: GetObject vs ListBucket", "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "Percent-encode a URL at construction, not at consumption", "Secrets in Committed Files". The other headings by index line only.
- `code-check-r.md`: "Regenerated binaries churn git even when nothing changed", "A database driver's value is not a base R type — and it fails twice", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "Verify a float-formatting fix in its consumer, not through `as.numeric()`", and the headings on `system2(stdout = TRUE)`, `tempfile()` in the session tempdir, jsonlite's empty names, duckdb and `icu`, `function(...)` mocks, `nzchar(NA)`, `$` partial matching, `paste()` with a zero-length argument and `as.integer("NaN")`: 13 read. The rest (over 100) by index line only.
- `code-check-shell.md`: "`aws s3 cp` cannot tell a missing key from a missing bucket", "Assert capabilities, not versions — a tool upgrade can remove one silently". The rest by index line only.
- `code-check-spatial.md`: "tippecanoe stamps its command line into the file and tiles past an input it cannot open", "`sf::st_as_binary()` returns a LIST of raw vectors, so `is.raw()` on it is FALSE", "GeoJSON in a projected CRS is silently non-portable". The rest by index line only.

index, diff and changed files read from file

## What the publish guard's token covers

`.lnk_review_tiles_publish()` compares the two sha256s in the tiles' `context$inputs$review_segment` with the two in `<set>/receipt.json`.

| what the build reads | reaches | covered? |
|---|---|---|
| `segments.parquet` | tiles | yes, by its sha256 |
| `keys.parquet` | tiles' columns, `keys.json` | yes, by its sha256 |
| the set's `receipt.json`: `recipe$recipe_id` | `keys.json` `review_segment_recipe_id`, the tiles' own recipe | **no** (finding 2) |
| the set's `receipt.json`: `settings$groups`, `$tuned$config`, `$default$config` | `keys.json` `groups`, `config_tuned`, `config_default` | **no** (finding 2) |
| whether `set` is the published address at all | what "live" means | **no** (finding 1) |
| the objects beside the live receipt | nothing directly: the guard, and a build with a warm cache, trust the receipt's sha256s | **no**: with the published `segments.parquet` altered under its old receipt, a build from cache and the publish both went through. The state is the one a review-set upload that stopped before its receipt leaves, and is documented as "run PUBLISH again" |
| `review_tiles_v1.yaml` | everything | not compared; its sha256 is in the tiles' recipe, but hashed when the receipt is written, not when the file was read |
| `review_segment_v1.yaml` (files, columns, CRS) | the reading, the reprojection | not compared, and not in the recipe's `config$files`; only link's commit stands for it |
| tippecanoe, duckdb, PROJ | the bytes | not compared; recorded in `context$toolchain` |

## Findings

- **[severity: fragile]** `R/lnk_review_tiles.R:579-592`, `data-raw/habitat_review_tiles_publish.R:18-20` — The guard that is meant to refuse tiles "made from another set than the published one" takes whatever `--set` it is given as the published one. BUILD accepts a local directory as `--set`, so running PUBLISH with the options BUILD was run with compares the tiles with the unpublished set they came from and passes. Reproduced on the stub bucket: tiles of a local set, `set` that same directory, no review set in the bucket at all: 3 puts, "made from the review set in <local dir>", published. The plan says this case is refused ("or was never published"). The map would then draw a set that is not the one beside it. PUBLISH should refuse a `set` that is not an `s3://` address (and ideally one not in the target's bucket).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `R/lnk_review_tiles.R:583-591` — The guard compares only the two Parquet sha256s, but `keys.json` also carries the set's `recipe_id`, config names and groups, which come from the set's receipt. The set's `recipe_id` includes link's commit, so rebuilding and republishing the review set from another commit with the same data gives the same two files under a new `recipe_id`. The old tiles then still pass, and the published `keys.json` and tiles receipt name a review-set recipe that is not the published one. Reproduced on the stub: live receipt edited to another `recipe_id` and another tuned config name, files unchanged: published, with `keys.json` holding the old id and the old name. Compare `recipe$inputs$review_segment$recipe_id` with the live `recipe_id` too; that covers the settings, which are part of the recipe.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `R/lnk_review_tiles.R:518-522` and `:593` — Both the build and the publish write a `receipt.json` into a place without looking at whose receipt is there, and the review set's has the same name. `lnk_review_tiles_build(set = d, dir = d)` deletes the review set's receipt and leaves the tiles' in its place: reproduced, `d` then holds all five files with `output$name` `review_tiles`, and can no longer be read, tiled or published as a review set. Publishing with `target` equal to `set` does the same to the bucket: reproduced on the stub, the review set's published receipt became `review_tiles`. In the bucket the old version can be restored; a local set must be built again from the database. Refuse when a receipt already there names another output, before `file.remove()` and before the first put.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `inst/extdata/review_tiles_v1.yaml:104-105` — "The zoom a segment first appears at, by its stream order" is not true of the built file. tippecanoe leaves out a line too short to draw at a zoom, so a segment can first appear later than its band says. Counted in the trial tiles, segments present against segments whose band has started: zoom 5, 1,395 of 1,806; zoom 6, 2,601 of 2,916; zoom 8, 11,596 of 11,898; zoom 10, 46,067 of 46,328; zoom 12, 199,159 of 199,189; zoom 13, 199,188; zoom 14, all 199,189. This is the contract a map is written against, so a reader that counts or looks up segments below zoom 14 will miss some with no sign of it. Say "can first appear", and that only the top zoom holds every segment. The function's roxygen ("the zoom a segment first appears at") and the plan's "A line of order 1 first shows at zoom 12" repeat it; `tiles_habitat_v2.yaml` has the same sentence, which this branch copied.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and sound

- A second build of the real set gave the same bytes as the trial for both files (30.9 s).
- `proof.R` passes 18 of 18 on the trial tiles; against `altered.R`'s copy it fails exactly the three checks it should and exits 1.
- Contract claims held on the real set: which keys have no grade columns; `no_grade` present wherever a graded or withheld key has no grade; `access` in 0, 1, 2; 15,053 grades round to 0, all under 0.00005, none exactly 0; `grade_class` and the rounded grade disagree on 26 rows, as the "colour by `grade_class`" note warns; the listed `status`, `drawn` and `grades` values; every `reference` reads back equal.
- Coordinates are longitude first with sf's authority axis order on or off. The top zoom decodes to 443 MB, as the comment on reading in chunks says.
- `test-lnk_review_tiles.R` passes with tippecanoe (130) and without it under a C locale (4 skips, the reason CI accepts). `test-lnk_review_build.R`, `test-lnk_tiles_build.R`, `test-dictionaries.R` and `test-pretest.R` pass.
- Private text in the added lines: none found, searching for home paths, host names, local connection details and private repository names.
