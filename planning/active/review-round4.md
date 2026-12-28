# Code check, round 4 — review map tiles (#694)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of the 14 mechanisms, table rows skipped (the last paragraphs of the later ones partly by skimming); and "Documentation Staleness", "Gitleaks pre-commit hook", "Secrets in Committed Files", "Process Visibility", "\"Public bucket\" ≠ listable: GetObject vs ListBucket", "An assertion that matches an interpolated value cannot see the claim around it": 6 of the 24 headings outside the mechanisms. The rest by index line only.
- `code-check-r.md`: "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "A `data-raw/` script must load the source tree, not the installed package", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "`.Rbuildignore` has no comment syntax — every line is a live regex", "Regenerated binaries churn git even when nothing changed", "`utils::URLencode()` returns its input unchanged once it holds any `%xx`", "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete", "A database driver's value is not a base R type — and it fails twice", "A test from n random resamples cannot report a p below 1/n, so a 0 is not \"< 0.001\"": 9 read, long sections in their first part. The rest (over 120) by index line only.
- `code-check-shell.md`: "BSD vs GNU sed/grep portability (macOS hits this constantly)", "A variable in a sed replacement is parsed, so its `\` and `&` are not literal", "`mktemp` template needs enough X's, and a failed `mktemp` leaves an empty var", "A second `trap … EXIT` replaces the first", "Paths", "Quoting": 6 read, long sections in their first part. The rest (over 70) by index line only.
- `code-check-spatial.md`: "tippecanoe stamps its command line into the file and tiles past an input it cannot open", "Headless Chrome's `--screenshot` captures a MapLibre map before it draws", "Test HTTP range support by a 206, not by `Accept-Ranges`", "A shift measured on one grid is wrong when applied on another", "GeoJSON in a projected CRS is silently non-portable", "FWA `upstream_route_measure` misses the next segment's start", "A relation between FWA watershed codes is not a place": 7 read. The rest (over 90) by index line only, a few of those not reached.

## What the publish guard's token covers

The code is unchanged since round 3. `.lnk_review_tiles_publish()` compares two sha256s and the review set's `recipe_id` in the tiles' receipt with those in `<set>/receipt.json`.

| what the build or the guard reads | covered? |
|---|---|
| `segments.parquet`, `keys.parquet` | yes, by sha256 |
| the set's `recipe_id`, and its settings (groups, the two configs' names), which `keys.json` carries | yes: the id is compared, and the settings are inside the recipe it names |
| which address is the published one | in part: any `s3://` address is taken; the default is the published path |
| the objects beside the live receipt | no; the documented "run PUBLISH again" state |
| `review_tiles_v1.yaml` | no; its sha256 is recorded, not compared |
| `review_segment_v1.yaml` (types, CRS), link's code | no; link's commit is recorded, and a tree that was not clean is refused |
| tippecanoe, duckdb, PROJ | recorded, not compared |

Same as round 3's table: nothing left out lets tiles of one set pass as another published set's.

## Findings

- **[severity: fragile]** `data-raw/logs/review_tiles_694/README.md:21` (and the two distances at `:18-19`; `planning/active/findings.md:39`) — "A tile unit at zoom 14 is 0.60 m on the ground in the sample" is false. `proof.R` measures in EPSG:3857 (its own comment says "in a web map's metres") and its `unit` is the equator's, `2 * pi * 6378137 / 2^14 / 4096` = 0.597. In the sample, which runs from 50.1 to 56.1 degrees north, a unit is 0.33 to 0.38 m on the ground. The two distances are Web Mercator metres as well. The same 1,000 segments measured in BC Albers give 0.34 m where the README has 0.58, and 0.58 m where it has 0.95. The README therefore overstates the tiles' error by about 1.7 times, and it contradicts the repository's own figure for a unit at zoom 14 (about 0.35 m, in `data-raw/logs/tiles_335/README.md:43` and in CLAUDE.md's block for #335). The checks themselves hold: both sides are in the same units. Give the ground figures (0.34 m, 0.58 m, a unit of 0.33 to 0.38 m), or say the figures are in Web Mercator metres and drop "on the ground".
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `data-raw/logs/review_tiles_694/README.md:5` and the CLAUDE.md block for #694, first paragraph — both say the tiles hold, per species and stage, the grade "or why it has none" ("or why there is none"), and access. Neither holds for every species and stage. Six of the 12 (chinook, coho, grayling, sockeye and steelhead spawning, and sockeye rearing) have no grade column and no reason column at all: 808,837 of the set's 1,711,228 rows have neither. For those the only explanation is `grades: none` in `keys.json`, as the contract says. Access is one column per species (`bt_access`), not per species and stage, so a map that builds `bt_rear_access` from this sentence reads null on every segment. The block also owes the knowledge repository "the column names", which is where this wording would be copied from. Say that access is once per species, and that a reason is given only where the species and stage has grades made.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and sound

Every other sentence and number of the README and the CLAUDE.md block was held to its source:

- **The build.** The built files' sha256s and sizes equal the committed receipt, which is byte for byte the one beside the tiles. The commit, the clean tree, 65.8 MB, 0.8 min and 199,189 features agree across `build.log` and the receipt. The review set's two sha256s and its `recipe_id` in the receipt are the set's own. The tiles' bytes equal the trial build's, which round 3 opened in the page.
- **The proof.** `proof.R`, run again on the built files, passes 18 of 18 and writes the committed `verdict.csv` and `groups.csv` byte for byte. `groups.csv` has 336 rows (12 species and stages, 7 columns, 4 groups), none differing, and implies 58 columns with the six segment columns. `altered.log` shows the three named checks failing and 15 of 18 passing.
- **Counts.** 12 species and stages with columns, 14 keys, zooms 5 to 14 in the file's header.
- **The layouts' table and the Houston view** equal `findings.md`, and are labelled as trials from planning.
- **The screens.** The README's table equals `screens.csv`; the four add to 20,121, round 3's count on the same bytes. The three kinds named (graded, withheld, none made) equal `keys.json`. The page reads the key's six columns, not access; `proof.R` covers access.
- **"Only zoom 14 holds every segment."** Decoded: 199,159 at zoom 12, 199,188 at 13, 199,189 at 14.
- **maplibre-gl 5.24.2** is the newest 5.x, and the current 6.x ships only module builds; both pinned scripts are served.
- **The publish log.** Its sources, order, three versions and the 403 line are as the README says. The bucket was not contacted.
- **The clause cut from the block for #332** was the filing of this issue, which is done; the rest of that sentence is unchanged and still owed.
- **`.gitleaksignore`.** Without it gitleaks 8.30.1 reports one finding in the evidence folder and in the commit that added it, on line 5 of the receipt; with it, none. A made-up key on another line of the receipt, and the same line in another file, are both still reported. The value on line 5 is the sha256 of the set's `keys.parquet`. The new `.Rbuildignore` line matches that file.
- **Private text** in the branch's added lines: none found, searching for home and temporary paths, signed-address markers, access key shapes, host names, network addresses, and the names of the account's private repositories. No log, csv or receipt holds a grade value; `altered.log` and `proof.log` give only differences and counts.

Not run: the full suite, `run.sh publish`, and `run.sh screens` on the published file.

The changed files were read from the branch HEAD in the checkout, by path. The builder's tests, `man/`, and the earlier rounds' code hunks, all unchanged since round 3, were not read again line by line.

index, diff and changed files read from file
