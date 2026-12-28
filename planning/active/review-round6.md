# Code check, round 6 — review map tiles (#694), the enumeration

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of the 14 mechanisms, table rows skipped; and "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it": 2 of the 25 headings outside the mechanisms. The rest by index line only.
- `code-check-r.md`: "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "Regenerated binaries churn git even when nothing changed" (first part), "A `data-raw/` script must load the source tree, not the installed package" (first part), "`utils::URLencode()` returns its input unchanged once it holds any `%xx`", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "A database driver's value is not a base R type — and it fails twice" (first part): 6 read. The rest (133) by index line only.
- `code-check-shell.md`: "BSD vs GNU sed/grep portability (macOS hits this constantly)" (first part): 1 read. The rest (77) by index line only.
- `code-check-spatial.md`: "tippecanoe stamps its command line into the file and tiles past an input it cannot open", "Test HTTP range support by a 206, not by `Accept-Ranges`", "GeoJSON in a projected CRS is silently non-portable", "Headless Chrome's `--screenshot` captures a MapLibre map before it draws": 4 read. The rest (99) by index line only.

The headings were chosen for prose and comments, which is what this round is over. The sections earlier rounds read for the code were not read again.

The changed files were read from the branch HEAD, which the prepared copy was made from; of the long ones (CLAUDE.md, the RUNBOOK, `R/lnk_review_build.R`, `R/lnk_tiles_build.R`) the changed parts and what they call. For the first 66 headings of the index the heading was read and not its first sentence.

index, diff and changed files read from file

## What the publish guard's token covers

The code is unchanged since round 3. The guard compares two sha256s and the review set's `recipe_id` in the tiles' receipt with those in `<set>/receipt.json`.

| what the build or the guard reads | covered? |
|---|---|
| `segments.parquet`, `keys.parquet` | yes, by sha256 |
| the set's `recipe_id`, configs and groups, which `keys.json` carries | yes: the id is compared, and the settings are inside the recipe it names |
| `review.pmtiles`, `keys.json` as built | yes, against the tiles' own receipt |
| which address is the published set | in part: any `s3://` address is taken |
| `review_tiles_v1.yaml` | no; its sha256 is recorded, not compared |
| `review_segment_v1.yaml`, link's code | no; the commit is recorded, and an unclean tree is refused |
| tippecanoe, duckdb, PROJ | recorded, not compared |

Nothing left out lets tiles of one set pass as another published set's.

## Findings

All four are in prose or comments. None is inside a round 5 fix, and no code is wrong.

- **[severity: fragile]** `RUNBOOK.md:2076-2078`, `data-raw/logs/review_tiles_694/README.md:55`, `CLAUDE.md:28` (sentences 112, 183, 18; also `planning/active/findings.md:38`) — "R's own parser is off in the last bit for about one `upstream_route_measure` in eight" is true of the machine it was measured on, not of R. R parses with the platform's long double. On an arm64 Mac that is a plain double (`capabilities("long.double")` is FALSE), and the figures hold: 25,455 of 199,189 upstream measures and 19 of the key's, from the tiles' own text. The same steps compiled for x86-64, where a long double has 80 bits, misread none of either. Those steps, written in C, gave exactly R's own counts on arm64 (24,858 and 5,715 on the same values printed at 17 digits), so they stand for R's parser; R itself was not run on x86-64. The package also runs on x86-64 Linux, CI included, where a reader who tests the advice sees no misread and may drop it, and a comparison that passes there fails on a Mac. The advice is right everywhere. Say "on an arm64 Mac", and that x86-64 shows none. `proof.R:12` says "here" and would be clearer with the machine named.
  - **Rule:** code-check-r.md "Verify a float-formatting fix in its consumer, not through `as.numeric()`" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `inst/extdata/review_tiles_v1.yaml:16` (sentence 233) — The contract's example of a column name, `ch_spawn_grade_class`, is a column the file does not have. Chinook spawning's `grades` is `none`, and by the contract's own line 22 such a key has no `grade_class` anywhere. The file's list of columns holds only `ch_spawn_habitat_tuned` and `ch_spawn_habitat_default` for it. This is the file a map is written against, and MapLibre reads a column that is not there as null, so the example copied draws every line as ungraded with no error. The RUNBOOK's three examples are all in the file. Use `ch_rear_grade_class`. The published receipt records this file's sha256, so even a comment edit leaves the receipt naming other bytes than the checkout's. Nothing compares the two, and the tiles would not change, but the round's accepted note covers the commit and not this hash, so say which is meant or publish again.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `data-raw/logs/review_tiles_694/screens.R:9-10` (sentence 225) — "or an http address that answers range requests" is not enough. The script opens the page from a `file://` address, so any http address is another origin and must also send a CORS header. Round 3 ran it without one: the page stopped, and the script says only "the page met an error". A person following the usage line with a plain range server gets that and no reason. Add "and allows any origin".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `tests/testthat/test-lnk_review_tiles.R:93` (sentence 263) — "every key column link reads is written, beside the two it makes": link makes one, `column_prefix`. The contract lists 12 fields for a key, 11 are read, and the assertion under the comment names the one. No effect on the test. Say "beside the one it makes".
  - **Rule:** code-check.md "Documentation Staleness"

## Enumeration

299 sentences: **251 hold, 6 are false, 42 are not claims; together 299.** The false ones are 18, 112, 183, 225, 233 and 263.

"Holds" with a remark means the words leave out a condition that would mislead nobody: 55, 85, 88, 107, 128, 207 and 208. They are not findings.

| sentences | verdict | held to |
|---|---|---|
| 1 to 2 | holds | `.gitleaks.toml`'s last lines; line 5 of the committed receipt is the sha256 of `keys.parquet` |
| 3 | not a claim | heading |
| 4 | holds | changed in round 5. 199,189 segments and 4 groups in the set; one access column per species and habitat per species and stage in the file's own list of columns; grade columns on five species and stages, reason columns on six |
| 5 | holds | changed in round 5. `proof.R`'s absent-where-blank checks (`verdict.csv`) |
| 6 | holds | `keys.json`, 14 keys |
| 7 to 8 | holds | 65,813,577 bytes; `publish.log`; `.lnk_review_tiles_publish()` |
| 9 | holds | both files exist |
| 10 | holds | the branch touches no modelling file, bundle or vocabulary row |
| 11 | not a claim | label |
| 12 | holds | RUNBOOK §6d holds it |
| 13 | not a claim | label |
| 14 | holds | the directory exists |
| 15 to 16 | not a claim | what is owed; label |
| 17 | holds | decoded in rounds 1 and 5 |
| 18 | **false** | first finding |
| 19 | not a claim | what is owed |
| 20 | holds | `.lnk_review_fetch()` |
| 21 | not a claim | start of the list in 22 |
| 22 to 24 | holds | `.lnk_review_fetch()`, `.lnk_review_receipt_free()` and the call sites; the test that builds and publishes one over the other |
| 25 to 29 | holds | `.lnk_review_output()`, `.lnk_review_publish_check()`, `.lnk_review_publish()` |
| 30 to 32 | holds | `.lnk_review_publish()`: two calls of the pool, the read-back, the 403 test, `names(ver)` |
| 33 to 38 | holds | the file's own code; 37 against the published `keys.parquet`: all 11 columns, 10 text and one double |
| 39 | not a claim | section rule |
| 40 to 42 | holds | `.lnk_review_tiles_receipt()`, `.lnk_review_tiles_set()` and its `ORDER BY` |
| 43 | holds | probed: without the setting duckdb describes the column as its own `GEOMETRY` type |
| 44 to 46 | holds | says what the next lines do |
| 47 | not a claim | section rule |
| 48 to 50 | holds | `.lnk_review_tiles_causes()` and the counts in `.lnk_review_tiles_check()` |
| 51 to 52 | holds | `.lnk_review_tiles_prop()` puts text in quotes unescaped; the words come from the key table |
| 53 to 54 | holds | `.lnk_review_tiles_prop()`; SQL `||` with a blank is NULL |
| 55 | holds | probed: 100.25 + 1/3 comes out of duckdb whole and out of jsonlite, at its `NA` setting, at 15 digits. The words leave that setting out; `I(17)`, used for `keys.json`, writes more |
| 56 to 58 | holds | `.lnk_review_tiles_features_sql()` |
| 59 | holds | probed: `json_object()` stops on the missing extension |
| 60 | holds | the check runs first in `.lnk_review_tiles_features()` |
| 61 to 63 | holds | `%.7f`; the axis order tried in round 1; `n` returned |
| 64 | not a claim | section rule |
| 65 to 68 | holds | `.lnk_review_tiles_words()`; `reference` read back equal by `proof.R` |
| 69 | not a claim | section rule |
| 70 to 71 | holds | `.lnk_review_tiles_tile()` |
| 72 to 74 | holds | 271,569 pieces of 199,189 segments; 443 MB of text (round 1) |
| 75 to 77 | holds | `.lnk_review_tiles_read_back()`; byte 101 of the built file is 14 |
| 78 to 81 | holds | 79 and 80 changed in round 5. The file's list of columns; `keys.json`; the contract |
| 82 to 84 | holds | the built receipt and the function; no connection argument |
| 85 | holds | the causes list; "position" also stands for group, order and edge type |
| 86 | holds | `.lnk_review_tiles_read_back()`, which refuses any difference |
| 87 to 88 | holds | the receipt is removed before any file is replaced. A set refused earlier leaves the old receipt with the old files it describes, which "part way" allows |
| 89 to 90 | holds | the returned list; the example's last two lines run on the built `keys.json`: one row, tuned, with its difference |
| 91 to 92 | holds | order of the calls; the receipt's `context` |
| 93 | not a claim | section rule |
| 94 to 98 | holds | `.lnk_review_tiles_output()` and `.lnk_review_tiles_publish()`, with the tests of each refusal |
| 99 | not a claim | linter mark |
| 100 to 101 | holds | the function, the driver's defaults, the built directory |
| 102 | not a claim | label |
| 103 | holds | the file exists |
| 104 | holds | all three example columns are in the file |
| 105 | holds | changed in round 5. Built again here: 162 MB against 65.8, so 2.4 to 2.5 times |
| 106 | holds | 15,053 grades round to 0, the largest 0.00004999 |
| 107 | holds | 14 keys, 2 with no groups. The file does carry a layer name and a description of ours, and nothing else |
| 108 to 110 | holds | the driver and the guard; builds took 31 to 47 s |
| 111 | holds | `lnk_review_tiles_build()`: the read-back comes before the copy and the receipt |
| 112 | **false** | first finding |
| 113 to 114 | holds | the directory's files |
| 115 | holds | the three prefixes are private: `publish.log` for the tiles, the review set's record for the others |
| 116 to 122 | holds | the driver, line by line; `--set` may also name a local set for a build |
| 123 to 127 | holds | `.lnk_review_tiles_publish()` then `.lnk_review_publish()`, in that order |
| 128 | holds | an uncommitted file under `data-raw/logs/` is let through, so the sentence is stricter than the code, on the safe side |
| 129 to 130 | holds | the review set's driver says so; the test of both modes |
| 131 | not a claim | heading |
| 132 to 133 | holds | 132's files exist. 133 changed in round 5: the file's list of columns |
| 134 to 136 | holds | 134 changed in round 5: the counts per species and stage; `publish.log` |
| 137 | not a claim | label |
| 138 | holds | the file exists |
| 139 | not a claim | label |
| 140 | holds | RUNBOOK §6d |
| 141 | not a claim | heading |
| 142 to 148 | holds | the file's header and columns, `keys.json`, `build.log` (0.8 min) |
| 149 to 153 | holds | `proof.log`; the ground figures from round 5 |
| 154 | holds | the receipt's commit; `publish.log` |
| 155 | not a claim | heading |
| 156 | holds | changed in round 5. `findings.md` |
| 157 | not a claim | table header |
| 158 to 161 | holds | `findings.md` |
| 162 | holds | changed in round 5. One layer, 58 columns |
| 163 | holds | changed in round 5. Built again here and counted at each of the three zooms: bull trout rearing 10,595 of 11,596 segments at 8, 20,748 of 24,018 at 9, 45,403 of 46,067 at 10. Grayling's, all in Pine, lose none |
| 164 | not a claim | heading |
| 165 to 170 | holds | `proof.R`, `verdict.csv`, `groups.csv` (336 rows, none differing) |
| 171 | holds | `altered.log` |
| 172 to 173 | holds | `screens.csv`, `screens.R` |
| 174 | not a claim | table header |
| 175 to 178 | holds | `screens.csv`; `grades` in `keys.json` |
| 179 to 180 | holds | no image is tracked; `page.html`'s own comment |
| 181 | not a claim | heading |
| 182 | holds | as 17 |
| 183 | **false** | first finding |
| 184 | holds | held to the npm registry in rounds 4 and 5 |
| 185 to 186 | not a claim | heading, label |
| 187 | holds | the files exist |
| 188 | not a claim | label |
| 189 | holds | the files exist |
| 190 to 192 | holds | `altered.R`; `altered.log` shows three groups and three keys |
| 193 | holds | `page.html` |
| 194 to 198 | not a claim | style rules |
| 199 to 201 | holds | the filter on `has`; `readSegments()`; the halo set two lines below |
| 202 to 206 | holds | `proof.R`: no `load_all()`, no contract read, exit 1 |
| 207 | holds | every compared column is cast by duckdb. The sampled lines' coordinates go through `as.numeric()`, where a last bit is far below a tile unit, and `keys.json` through jsonlite |
| 208 | holds | 25,455 of 199,189, and 19 of the key's, on an arm64 Mac, which its "here" allows; the first finding asks for the machine to be named here too |
| 209 | holds | `altered.R` |
| 210 | not a claim | section rule |
| 211 | holds | `want` leaves those out; the check passes |
| 212 | not a claim | section rule |
| 213 to 214 | holds | the left join over all segments; the test `5e-5 + 1e-9` |
| 215 to 218 | holds | `proof.R`'s two distances; tippecanoe's default detail, which the arguments leave alone, is 4,096 units |
| 219 | not a claim | section rule |
| 220 to 222 | holds | `run.sh`; run as committed in round 3 |
| 223 to 224 | holds | `screens.R` |
| 225 | **false** | third finding |
| 226 to 227 | holds | round 2's test with a marked address; `with_a_grade` is above 0 on two screens |
| 228 to 230 | holds | 228 probed: a string with `%20` and a raw space comes back unchanged; the other two say what the next line does |
| 231 to 232 | holds | the built directory and receipt |
| 233 | **false** | second finding |
| 234 to 238 | holds | the counts per species and stage; `access` is 0, 1 or 2; the flags are never blank; 15,053 grades round to 0 |
| 239 to 240 | holds | the review set's contract; `accessible` and `access` disagree on 64 rows |
| 241 | not a claim | a rule for later versions |
| 242 to 248 | holds | `.lnk_review_tiles_words()`, the built `keys.json`, and the values of each field in it |
| 249 | not a claim | label |
| 250 to 251 | holds | the `CASE` in the features' SQL, first band first; rounds 1 and 5 for the zooms |
| 252 to 253 | holds | 0.1 + 0.2 needs 17 digits; the published key table has `tune_run` and `reference`, which the review build does not list |
| 254 to 261 | holds | the helpers in `helper-review.R` and the functions they sit on |
| 262 | not a claim | section rule |
| 263 | **false** | fourth finding |
| 264 | holds | the next assertion |
| 265 | not a claim | section rule |
| 266 to 276 | holds | each against the assertion under it; the file passes (140) |
| 277 | not a claim | section rule |
| 278 to 279 | holds | the assertions; the grades' stand-in receipt is named `review_grade` |
| 280 | not a claim | section rule |
| 281 to 284 | holds | the assertions |
| 285 | not a claim | section rule |
| 286 to 289 | holds | the assertions; the wrapper script's `sed` and exit status |
| 290 | not a claim | section rule |
| 291 to 299 | holds | the assertions; six puts over two publishes |

### Prose the list missed

Every added line outside `planning/`, `man/`, logs, csv and json was compared with the list by script.

- **`page.html`'s opening comment, lines 3 to 7** (only its first line is in the list): the two addresses come in the fragment, and with none the page reads the two files beside it. Both hold (`at.get()` and `here()`). "Not the review map" and "screens.R opens it on the published files" hold.
- **The driver's numbered steps** are in the list without their numbers. Nothing else in a Markdown list or table is missing.
- **`page.html`'s visible text:** the title, the five headings and the legend say what the code under them draws. The words for `published`, `part` and `default`, and for grades withheld or never made, agree with `keys.json` for all 14 keys. "It" followed by each `difference` reads as a sentence. The five grade classes are the set's five. "None of these groups: the species is not modelled here, so there are no lines" is shown for westslope cutthroat's two keys alone.
- **The contract's three limits,** which are values and not comments: round 5 held the first two to the review set; the third is the accepted figure. The review set's contract says all three.
- **The `stop()` messages** in `R/lnk_review_tiles.R` and the changed ones in `R/lnk_review_build.R` and `R/lnk_tiles_build.R`: each says what its condition tests. A repeated key with no groups would get a message showing two equal lists, but the review build already refuses a key table that repeats a key.
- **`pretest_inputs.csv`'s two new rows:** `test-pretest.R` passed in rounds 1 and 3 on the same rows.
- **The sentences round 5 changed in `planning/`:** `task_plan.md` on the layout, `findings.md` on the trial's columns and `progress.md` on round 5 all agree with the measurements.

## Checked and sound

- `test-lnk_review_tiles.R`: 140 passes, no failure, no skip.
- The files beside the receipt match it, and the committed receipt equals the one beside the tiles. Since the build's commit, `R/` and `inst/` differ in three lines of roxygen only.
- Private text in the branch's added lines: none found, searching for home and temporary paths, host names, network addresses, signed-address markers, access key shapes and the names of the account's private repositories.

Not run: the full suite, `run.sh`, `screens.R`. The bucket was not contacted.
