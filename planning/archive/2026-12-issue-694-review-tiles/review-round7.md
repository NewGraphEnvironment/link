# Code check, round 7 — review map tiles (#694), what changed since round 6's head

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of the 14 mechanisms, table rows skipped; and "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Gitleaks pre-commit hook" and "“Public bucket” ≠ listable: GetObject vs ListBucket": 4 of the 25 headings outside the mechanisms. The other 21 by heading only.
- `code-check-r.md`: "Verify a float-formatting fix in its consumer, not through `as.numeric()`"; the first part of "Regenerated binaries churn git even when nothing changed" and of "A `data-raw/` script must load the source tree, not the installed package": 3 read. The other 136 by heading only.
- `code-check-shell.md`: "`grep -c` prints the count AND exits 1 when it is zero": 1 read. The other 77 by heading only.
- `code-check-spatial.md`: "Test HTTP range support by a 206, not by `Accept-Ranges`", "Headless Chrome's `--screenshot` captures a MapLibre map before it draws", "tippecanoe stamps its command line into the file and tiles past an input it cannot open": 3 read. The other 100 by heading only.

The headings were chosen for the changed lines, which are prose, comments and logs. As the brief asks, only `git diff b352d0cd HEAD` was reviewed, with the files it touches; the rest of the branch diff was not read again. The index was read as the list of its headings.

index, diff and changed files read from file

## What the publish guard's token covers

No code changed since round 6, so its table stands. The token is the sha256 of the review set's two files and its `recipe_id`, with the tiles' own files held to their receipt.

| what the build or the guard reads | covered? |
|---|---|
| `segments.parquet`, `keys.parquet` | yes, by sha256 |
| the set's `recipe_id`, and the configs and groups `keys.json` carries | yes, by the id |
| `review.pmtiles`, `keys.json` as built | yes, by the tiles' own receipt |
| which address is the published set | in part: any `s3://` address is taken |
| `review_tiles_v1.yaml` | recorded, not compared; at this head the recorded sha256 is the checkout's |
| `review_segment_v1.yaml`, link's code | the commit is recorded, and an unclean tree refused |
| tippecanoe, duckdb, PROJ | recorded, not compared |

## Clean
No issues found.

## Enumeration

### The 11 sentences

11 sentences: 10 hold, 1 is not a claim. None is false, so no sentence reworded once was found false again.

| sentence | where | verdict | held to |
|---|---|---|---|
| 1 | `CLAUDE.md:28` | holds | this machine has no long double (`capabilities("long.double")` is FALSE). From the new file's own text, `as.numeric()` misread 25,455 of 199,189 upstream measures and 19 downstream ones, each by exactly one unit in the last place; duckdb is the reference |
| 2 | `RUNBOOK.md:2077` | holds | as 1. The "JSON parser" of the line before it: jsonlite read 2,000 of the misread values, none differently from duckdb |
| 3 | evidence `README.md:23` | holds | commit, date and read-back against `receipt.json` and `publish.log`. The bucket was not asked, as briefed |
| 4 | evidence `README.md:55` | holds | as 1 and 2 |
| 5 | `proof.R:12` | holds | the script casts in duckdb |
| 6 | `proof.R:12-13` | holds | as 1 |
| 7 | `screens.R:10-11` | holds | run against two local servers that answer ranges. With `Access-Control-Allow-Origin: *`: exit 0, and `screens.csv` byte for byte. Without it: the page stopped at `keys.json`, "the page met an error", exit 1. So the two conditions named are both needed and are enough |
| 8 | `screens.R:11-12` | holds | the fragment is built from `address()`; nothing prints or writes it |
| 9 | `review_tiles_v1.yaml:16` | holds | all three names are in the built file's own list of 58 columns; `ch_spawn_grade_class`, the old example, is not |
| 10 | `review_tiles_v1.yaml:16-17` | holds | wording unchanged; only its line moved with 9 |
| 11 | `test-lnk_review_tiles.R:93` | not a claim about the product; true of the test | the assertion under it is the key columns read plus `column_prefix`, which is one |

### The changed lines outside them

| line | verdict | held to |
|---|---|---|
| `findings.md:38`, "on an arm64 Mac, where it has no long double" | holds | measured here, as 1 |
| the same, "the same steps in C on x86-64 misread none; round 6" | holds as a citation | `review-round6.md`, first finding, says that and that R itself was not run there; not run again |
| the same, 12,460 of 100,000 and 25,471 | not changed | the first proof's own figures; 25,455 on the shipped file is the same effect |
| `progress.md`, round 6's line | holds | 299, 251, 42, 6 false in four findings, none inside a round 5 fix, all as `review-round6.md` says; its four corrections are the ones in this diff; the receipt does hold the contract's sha256 |
| `progress.md`, "Built, proved and published again from `ecd40276`" | holds | both files have the same sha256 as the first publish's, whose receipt is the one the branch held at `b352d0cd`; the receipt differs; the four screens have the same md5 as the earlier ones and as four drawn in this round. 403 is `publish.log`'s word |
| `review-round6.md`, added | not reviewed | a review's own record. Searched for home paths and scratch paths: none |
| `build.log` | holds | 199,189 features; 65,813,577 bytes is 65.8 MB; 15:50:11 to 15:50:47 is 0.6 min; both recipe ids are the receipt's; it started after the commit was made (15:48:57Z) |
| `publish.log` | holds as far as it can be checked here | started after the build ended; three files, three versions, all new. The versions and the 403 were not checked against the bucket |
| `proof.log`, `altered.log`, `verdict.csv`, `groups.csv`, `screens.csv` | unchanged by the diff, and right for the new build | `proof.R` run on the new files: 18 of 18, both csv byte for byte, the log's lines the same. The altered set fails the same three checks with the same words |

### The receipt

| field | verdict |
|---|---|
| the committed copy | byte for byte the one built |
| `code.link.commit` | `ecd40276820c3be9af3bff621a4274ccf87230c3`, the full id of the commit named; its `DESCRIPTION` says 0.118.0 |
| `dirty` | false. Only logs, the evidence README and `planning/` changed after that commit, so its code and contract are the head's |
| contract sha256 | `111eda2d…`, equal to the file at that commit and in the checkout |
| `recipe_id` | recomputed with crate: `84b5ea9c…`, equal; crate's validation passes |
| inputs | the two sha256s and the `recipe_id` are the set's own |
| `keys.json` | 7,847 bytes, `3dcbe3db…`, equal to the built file |
| `review.pmtiles` | 65,813,577 bytes, `018489f7…`, equal to the built file |

### What else could still say the old thing

- The first build's commit, recipe id, contract hash and three S3 versions: outside the review files, one place, `progress.md`'s line on Phase 4, which records the first build and is right as history.
- "One in eight" and the rate for R's parser: nowhere outside the review files.
- `ch_spawn_grade_class`: nowhere outside the review files. The RUNBOOK's column examples are all in the file.
- "The two it makes": nowhere outside the review files.
- "A server that answers range requests" also stands in `page.html:7-8`. It is right there: that sentence is for a page served beside its two files, one origin, which needs no CORS header.
- The evidence README's "under a minute" and the RUNBOOK's "about half a minute" fit the new build's 36 s.

### `.gitleaksignore`

It still points at the right line. The scan of a copy of the receipt away from the ignore file finds one thing, at line 5, with exactly the fingerprint the file lists. In the checkout, the directory and the branch's 10 commits both scan with no leak.

### Tests

The one test file: 140 pass, none fail, none skipped. No tracked file was changed by this review.
