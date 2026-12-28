# Code check, round 5 — review map tiles (#694)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of the 14 mechanisms, table rows skipped; and "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it": 2 of the 25 headings outside the mechanisms. The rest by index line only.
- `code-check-r.md`: "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "Regenerated binaries churn git even when nothing changed", "A test from n random resamples cannot report a p below 1/n, so a 0 is not \"< 0.001\"": 3 read, long lines in their first part. The rest (136) by index line only.
- `code-check-shell.md`: "BSD vs GNU sed/grep portability (macOS hits this constantly)": 1 read, long lines in their first part. The rest (77) by index line only.
- `code-check-spatial.md`: "tippecanoe stamps its command line into the file and tiles past an input it cannot open", "A shift measured on one grid is wrong when applied on another", "GeoJSON in a projected CRS is silently non-portable": 3 read. The rest (100) by index line only.

The headings were chosen for the round 4 commit, which changes prose and two `sprintf` messages. The code sections earlier rounds read were not read again.

index, diff and changed files read from file. Of the changed files, the builder, the contract, the publish code, the proof, `screens.R`, `page.html`, `run.sh`, the README, the RUNBOOK section, the CLAUDE.md block, `findings.md` and the help page were read; the builder's test file was run, not read again.

## What the publish guard's token covers

`.lnk_review_tiles_publish()` compares two sha256s and the review set's `recipe_id`, from the tiles' receipt, with those in `<set>/receipt.json`. The code is unchanged since round 3.

| what the build or the guard reads | covered? |
|---|---|
| `segments.parquet`, `keys.parquet` | yes, by sha256 |
| the set's `recipe_id`, configs and groups, which `keys.json` carries | yes: the id is compared, and the settings are inside the recipe it names |
| `review.pmtiles` and `keys.json` as built | yes, against the tiles' own receipt |
| which address is the published set | in part: any `s3://` address is taken; the default is the published path |
| `review_tiles_v1.yaml` | no; its sha256 is recorded, not compared with this checkout's |
| `review_segment_v1.yaml` (types, CRS) and link's code | no; link's commit is recorded, and an unclean tree is refused |
| tippecanoe, duckdb, PROJ | recorded, not compared |

Nothing left out lets tiles of one set pass as another published set's.

## Findings

- **[severity: fragile]** `data-raw/logs/review_tiles_694/README.md:5`, `CLAUDE.md:22`, `planning/active/progress.md:25` — **Inside a round 4 fix (the README's first paragraph and CLAUDE.md's first sentences).** They say six of the twelve species and stages have columns for the grade and for why there is none, and the README names coho rearing among the six. Coho rearing has no grade column. The built file's own metadata holds `co_rear_no_grade` and `co_rear_stream_branch`, and no `co_rear_grade` or `co_rear_grade_class`: its grades are withheld, so all 152,412 rows are blank, and `groups.csv` gives 0 values for both columns in every group. Five species and stages have a grade and its class (rearing of bull trout, chinook, grayling and steelhead, and bull trout spawning); six have a reason. The 58 columns confirm it: 6 for the segment, 6 for access, 24 for the two habitats, 12 for reasons and `stream_branch` on six, and 10 for grade and class on five. The block still owes the knowledge repository "the column names", so a map told that coho rearing has a grade column would ask for one that is not in the file. Say that five have the grade and its class, and that those five and coho rearing, whose grades are withheld, have the reason.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `RUNBOOK.md:2058-2060`, `data-raw/logs/review_tiles_694/README.md:27,32` — "A layer per species and stage in one file fails: tippecanoe stops at zoom 9 on its 500 KB tile limit" is false for the columns the contract has. Built from the real set with the contract's columns, twelve layers and the builder's zooms, tippecanoe 2.79.0 exits 0 and writes a complete file of 160 MB, zooms 5 to 14, with all 199,189 segments of `bt_rear` at zoom 14. The failure comes back exactly as `findings.md` records it (exit 100, complete only through zoom 8) when `length_metre` is added and grades are not rounded, which is what the trial's columns were like. The RUNBOOK gives the trial's result with no condition. The README's table says only that the trial had "shorter column names than the contract's", which is not the difference that decides it, and which would make the published file larger than the trial's when it is smaller (65.8 against 74.9 MB). The choice of layout still holds: twelve layers take 2.4 times the space, a view fetches every layer, and tiles at zooms 8 to 10 are cut to a coarser grid that drops short lines (`bt_rear` at zoom 9 holds 20,748 segments, the wide file 24,018). Give those reasons, and say the stop was the trial's, with a length column and unrounded grades. `planning/active/task_plan.md:11` has the same sentence.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `R/lnk_review_tiles.R:430-432` and `man/lnk_review_tiles_build.Rd:29-31` — The help page still says what round 4 found false in the README and CLAUDE.md: "a column per species and stage for the habitat each config draws, the segment's grade and its class or why it has none". Six of the twelve have neither a grade nor a reason (808,837 of the set's 1,711,228 rows), and coho rearing has a reason only. Round 4's fix changed two copies of the sentence and not this one, which is the copy the package ships. Say that a grade and a reason are there only where the species and stage has them, as the contract does.
  - **Rule:** code-check.md "Documentation Staleness"

## The mechanism, and every sentence held to it

Round 2's finding on the documentation, both of round 4's, and all three here are one shape: **a result measured on one case is written as true of a wider set, or in another unit, with the condition dropped.** One measure of two (round 2), the equator's metre for the ground's, six keys' columns for twelve's (round 4), the withheld key counted with the graded ones, and a trial's columns for the contract's (this round). The remedy each time is to name the case that was measured.

Each remaining sentence that states a figure, a unit or a set:

| where | statement | held to | result |
|---|---|---|---|
| README | 199,189 segments, 58 columns, 12 with columns, 14 keys, zooms 5 to 14, 65.8 MB | the file, its metadata, `keys.json` | holds |
| README | under a minute to build | `build.log` 0.8 min; 30 s here, same bytes | holds |
| README | 0.58 and 0.95 Web Mercator m over 1,000 segments; a unit is 0.60 | `proof.R` run again: 18 of 18, `verdict.csv` and `groups.csv` byte for byte | holds |
| README, `findings.md` | 50 to 56 degrees north; a metre is 0.56 to 0.64 m, a unit 0.33 to 0.38 m | the file spans 50.09 to 56.16 degrees, the sample 50.13 to 56.11: 0.557 to 0.642, and 0.333 to 0.383 | holds |
| README | the same offsets on the ground (not stated) | measured in BC Albers: 0.34 and 0.58 m | consistent |
| README | six of the twelve have grade and reason columns | file metadata | **false**, first finding |
| README | the three layouts | wide and single-key rows from `findings.md`, not built again; twelve layers built twice | **incomplete**, second finding |
| README | 468 and 351 KB near Houston | `findings.md`; not measured again | labelled as a trial |
| README | 18 checks; three fail on the altered set and no others | `proof.log`, `altered.log` | holds |
| README | four screens, all equal; "grades withheld", "no grades made" | `screens.csv`, `keys.json` | holds |
| README, RUNBOOK, `proof.R` | about one `upstream_route_measure` in eight, a few of the key's | 25,471 of 199,189, and 19 keys, from `findings.md` and round 2 | holds |
| README, CLAUDE.md, contract | only zoom 14 holds every segment | decoded: 199,159 at 12, 199,188 at 13, 199,189 at 14 | holds |
| README | maplibre-gl 5.24.2 the last of its major version, pmtiles 4.5.0 | the npm registry | holds |
| CLAUDE.md | access per species; habitat per species and stage | file metadata | holds |
| CLAUDE.md | grade and reason columns on six of the twelve | file metadata | **false**, first finding |
| RUNBOOK | twelve layers fail at zoom 9 | built here | **false as written**, second finding |
| RUNBOOK | about half a minute | 30 s here, 47 s for the published build | holds, loosely |
| RUNBOOK, contract | 4 decimals; a 0 is under 0.00005 | round 2's count on the same bytes | holds |
| RUNBOOK, contract | blank is absent, never 0 | `proof.R`, every key and group | holds |
| contract | a key with grades none has no grade, class, reason or branch | the set: 0 values in the six | holds |
| contract | a segment with no grade has a reason where the key has a grade file | the set: 0 without one in the six | holds |
| contract | the values of `status`, `drawn`, `grades`, `access` | `keys.parquet`, `segments.parquet` | holds |
| contract | bull trout spawning's grades run higher off the lines drawn than on them | mean 0.65 off and 0.58 on, under either config | holds |
| contract | 1,107 of 65,617 km have no segment | the review set's own record (#332); not measured again | not checked |
| contract | the bands, "can appear at" | rounds 1 and 2 | holds |
| help page | a grade or a reason per species and stage | file metadata | **false**, third finding |
| help page | three files; the receipt names the set by recipe and sha256; what stops a build | the code and the receipt | holds |
| `findings.md` | 38,463 segments drawn by either config; 4,452,149 vertices | the set | holds |

## Checked and sound

- **The proof's two messages** give the unit the code measures in. `proof.log` and `verdict.csv` carry them, and no other line of either changed.
- **The tiles.** The files beside the receipt match it, and a build here from the copied set, at this commit, gave the same `review.pmtiles`.
- **The tests.** `test-lnk_review_tiles.R`: 140 passes, no failure, no skip.
- **Private text** in the branch's added lines: none found, searching for home and temporary paths, network addresses, signed-address markers and access key shapes.

Not run: the full suite, `run.sh publish`, `run.sh screens`. The bucket was not contacted.
