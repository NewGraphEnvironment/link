# Code check, round 3 — review map tiles (#694)

## Checklist read

This round's folder held the brief, the diff and `code-check-python.md` only: no index, no changed-files copy, and none of the other four checklist files. I read round 2's copies of the index and those four files, after checking that each checklist file equals the current source below its front matter. The changed files were read from the branch HEAD (`7f0e92f1`), not from a prepared copy.

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of all 14 mechanisms, table rows skipped; and "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Percent-encode a URL at construction, not at consumption", "\"Public bucket\" ≠ listable: GetObject vs ListBucket", "A preview flag is only safe if it previews", "Process Visibility", "Secrets in Committed Files", "Credentials", "Test the cold/create path of idempotent code, not just the warm no-op". The other headings by index line only.
- `code-check-r.md`: "A database driver's value is not a base R type — and it fails twice", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete", "A `data-raw/` script must load the source tree, not the installed package", "`normalizePath()` renames through a symlink and returns a missing path as it was", "R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector", "`utils::URLencode()` returns its input unchanged once it holds any `%xx`", "A `function(...)` mock hides arguments the real callee no longer accepts", "Tests that silently do not run": 12 read. The rest by index line only.
- `code-check-shell.md`: "BSD vs GNU sed/grep portability (macOS hits this constantly)", "`aws s3 cp` cannot tell a missing key from a missing bucket", "A second `trap … EXIT` replaces the first", "macOS `sed` dies on an invalid byte, and GNU sed misparses it", "`mktemp` template needs enough X's, and a failed `mktemp` leaves an empty var", "`grep -c` prints the count AND exits 1 when it is zero", "Quoting", "Paths", "A variable in a sed replacement is parsed, so its `\` and `&` are not literal", "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE": 10 read. The rest by index line only.
- `code-check-spatial.md`: "tippecanoe stamps its command line into the file and tiles past an input it cannot open", "Headless Chrome's `--screenshot` captures a MapLibre map before it draws", "Test HTTP range support by a 206, not by `Accept-Ranges`", "GeoJSON in a projected CRS is silently non-portable", "`sf::st_as_binary()` returns a LIST of raw vectors, so `is.raw()` on it is FALSE", "`st_union()` fails after `st_transform()` of a source mixing XY and XYZ rings", "FWA `upstream_route_measure` misses the next segment's start": 7 read. The rest by index line only.

Index and diff read from file; the changed files read from HEAD, as said above.

## What the publish guard's token covers

`.lnk_review_tiles_publish()` compares two sha256s and the review set's `recipe_id` in the tiles' receipt with those in `<set>/receipt.json`.

| what the build reads | covered? |
|---|---|
| `segments.parquet`, `keys.parquet` | yes, by sha256 |
| the set's `recipe_id`, and its `settings` (groups, the two configs' names) | yes: the id is compared, and the settings are inside the recipe it names |
| which address is the published one | in part: any `s3://` address is taken; the default is the published path |
| the objects beside the live receipt | no; the documented "run PUBLISH again" state |
| `review_tiles_v1.yaml` | no; its sha256 is in the tiles' receipt and is not compared |
| `review_segment_v1.yaml` (types, CRS), link's code | no; link's commit is recorded, and a tree that was not clean is refused |
| tippecanoe, duckdb, PROJ | recorded, not compared (accepted) |

Same as round 2's table. No input left out lets tiles of one set pass as another published set's.

## The mechanism behind the earlier findings

Something at hand stood for the property: the address the caller gave for "the published set", an expected directory for "a place that is free", the band table for "where a segment appears", the author's `grep` for the one a script gets, one measure's rate for both. Each place in this diff where that could happen again:

| place | stand-in | checked by |
|---|---|---|
| publish guard, `set` | any address for the published one | `S3://`, `s3:/`, `https://`, an empty string and a local directory are each refused before any call to the bucket; the real tiles pass against the real set |
| receipt guard, both builds and the publish | the receipt's name for whose directory it is | read in all three; the tests that reach each pass |
| contract and roxygen, bands | order band for first zoom | zooms 5, 7, 9, 12 and 13 decoded: no segment below its band; 199,159 at zoom 12, 199,188 at 13, all 199,189 at 14 |
| `run.sh`, `tidy()` | one `grep` for another | the pattern run on a real duckdb start-up notice with the system `grep` and with GNU `grep`: same output, notice gone, other lines kept |
| the sentence on R's parser | one measure for two | counted by segment: 25,455 of 199,189 upstream measures misread (one in 7.8), 19 of the key's |
| read-back | top zoom's count for the whole file | the contract promises every segment at the top zoom only, which is what is counted |
| the contract's limits | a sentence for a measurement | bull trout spawning's mean grade is 0.654 off the lines the tuned config draws and 0.576 on them, and the same way round for `default`; the length with no segment agrees with the review set's contract and evidence |

## Clean

No issues found.

What was run, at `7f0e92f1` in a throwaway clone:

- **`run.sh build` and `run.sh prove` as committed:** both exit 0. The build, from the published set, records a clean tree and gives the trial's bytes for both files. `proof.R` passes 18 of 18; the altered set fails the three checks it should and no other. The three logs hold no home or temporary path.
- **`screens.R`** on those tiles from a local range server that sends a CORS header: 4 screens, 20,121 segments read, all equal to the set. Without that header the page stops with its fixed error sentence, as it should from a `file://` address.
- **Not run:** `run.sh publish`, and `run.sh screens` on the published file, since neither may be done before the upload. The publish path was covered by the stub tests and the offline guard check only.
- **Tests:** `test-lnk_review_tiles.R` 140, `test-lnk_review_build.R` 220, `test-lnk_tiles_build.R` 117, `test-pretest.R` 199, `test-dictionaries.R` 500 expectations; no failure or error, one skip each in the review build's and the gate's.
- **Generated files:** `devtools::document()` changes nothing under `man/` or in `NAMESPACE`.
- **Contract claims on the real set:** every blank grade has a reason or a key with no grades; none has both; `grade_class` is blank exactly where `grade` is; every row has both habitat flags and all segment columns.
- **Private text** in the branch's added lines: none found, searching for home paths, host names, local connection details, signed-address markers and the names of the account's private repositories.
