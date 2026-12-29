# Review round 4, enumeration (#700, branch diff at ec5020db)

## Checklist read

- `code-check.md`: "A guard that fails toward pass", "A proxy is not the property", "Verification that reads its own output", "Restore the bug and prove the guard fires", "One fact derived twice", "Documentation Staleness". The first, third, fourth and fifth in their first part only.
- `code-check-shell.md`: "`a && b || c` runs `c` when any step before the `||` fails", "`grep -c` prints the count AND exits 1 when it is zero".
- `code-check-r.md`: "`identical()` on two reader results tests the reader, not the file" and "A database driver's value is not a base R type — and it fails twice", their first parts.
- The other headings by index line only.
- index, diff and changed files read from file

## The set

How each set was taken: the first from every added line of the diff outside `planning/`, file by file; the second from a search of every tracked text file for the claim (which bundle, which groups, cutthroat's state, the limits, the keys, the km, the tokens), each hit read; the third from every line of the six scripts that can stop them.

"Standing tuned build" is `zz480_default_tuned` for ELKR (2026-12-05: the old cutthroat limits, each segment's own slope, and the list of known habitat under the older range rule). "Published `default`" is the live export's ELKR part. Flags were read from both.

### 1. Sentences the branch wrote or changed: 46 rows

| # | sentence | where | read or run | verdict |
|---:|---|---|---|---|
| 1 | no segment: 1,276 of 78,273 km in the five groups, mostly side channels | `review_segment_v1.yaml` 18-19; `review_tiles_v1.yaml` 3rd limit | counted on the atlas: 1,276.17 of 78,273.21 km; 686 km of it is edge type 1100, 1150, 1300 or 1350 | right |
| 2 | large river: the whole channel line is drawn; records come from the margins | `review_segment_v1.yaml` 32-33; `review_tiles_v1.yaml` 4th | the knowledge repository's `large_rivers.md`: "Electrofishing samples the margins". Its two reports also place steelhead parr "throughout mainstem and side channel", so the margin holds for the electrofishing records only | right for those records; imprecise as "fish records" |
| 3 | young chinook and coho are caught there (above 100 and 40 m³/s) | `review_segment_v1.yaml` 33-34; `review_tiles_v1.yaml` 4th | same page: 61 of 172 and 95 of 224 visits | right |
| 4 | records neither support nor oppose steelhead above 60; two reports describe it in the Bulkley and Morice | `review_segment_v1.yaml` 34-37; `review_tiles_v1.yaml` 4th | same page: 0 of 177 visits, "our visits do not say"; both reports quoted there | right |
| 5 | cutthroat, "open above 40 m3/s since link#700", was not part of that count | `review_segment_v1.yaml` 37-38; `review_tiles_v1.yaml` 4th ("was not checked") | the page counts three species. Flags: published `default` already draws rearing on all 85.2 km of the Elk River above 40 m³/s, and a standing tuned build on 10.6 of them, so only the tuned side opens | right; "open since" is the tuned side only |
| 6 | cutthroat rearing rests on six groups, too few to trust, underpowered, and no other config adopts it | `review_segment_v1.yaml` 39-41; `review_tiles_v1.yaml` 5th | the tuning page (6 of 14 groups hold both outcomes); the thresholds table; the six thresholds files in `configs/`: 0.25 and open in this bundle alone | right |
| 7 | grades withheld because its curve predicts no better than no rule | `review_segment_v1.yaml` 41-42; `review_tiles_v1.yaml` 5th | `grade_withheld` is held-out deviance of the curve >= that of no rule; 1,546.1 against 1,430.4 | right |
| 8 | `drawn` reads published because the rule's own limits are used | `review_segment_v1.yaml` 43 | the knowledge branch's `.knw_review_keys()`: an underpowered key with no word of difference reads `published` | right by the code; `keys.parquet` will show it |
| 9 | rule allows 25 %; the access model treats steeper than 20 % as a barrier; little is drawn above 20 % | `review_segment_v1.yaml` 43-45; `review_tiles_v1.yaml` 5th | `parameters_fresh.csv` (0.2). Flags: 26.5 km of ELKR above 20 % is accessible at all, of 3,741; 1.0 km drawn by the standing tuned build, 1.7 by `default`; round 1 put the gain there at 5 km | right; `wct_gains.csv` will give the km |
| 10 | cutthroat spawning has no tuned rule; both sides use the default limits, one by flow and one by width | `review_segment_v1.yaml` 46-47; `review_tiles_v1.yaml` 6th | the four cells are the same in every thresholds file; `default` is sized by width in ELKR, the tuned family by flow | right |
| 11 | so the tuned side leaves out small streams that `default` draws; not tuning | `review_segment_v1.yaml` 47-48; `review_tiles_v1.yaml` 6th | **flags**, standing tuned build against the published `default`: 265.7 km drawn by `default` alone, 264.8 of it under 0.164 m³/s (median 0.06), 0.3 over 59.15 | right; `wct_spawning.csv` will give the km |
| 12 | both draw known habitat whatever the limits say | `review_segment_v1.yaml` 48-49 | **flags** on list segments, by the bundle's range rule: `default` spawns on 295 of 295 cutthroat segments in ELKR; `default_tuned_parent` on 1,213 of 1,213 chinook segments in BULK, MORR and SETN | right for spawning, which is what the sentence is about |
| 13 | no grayling is drawn in ELKR under either config; every stream reads as above a natural barrier | `review_segment_v1.yaml` 50-51; `review_tiles_v1.yaml` 7th | **flags**: access 0 on 38,402 of 38,402 segments of `default` and 38,583 of 38,583 of the standing tuned build, a barrier below on every one, no spawning or rearing flag | right; `elk.csv` will repeat it |
| 14 | "the limits to carry beside it"; the tiles' limits are seven | `review_segment_v1.yaml` 21; `review_tiles_v1.yaml` | counted: 7, as both tests expect | right |
| 15 | README: only two cells differ; the three-row table; one file of its own; the rest inherited, tokens included | bundle README 3-18 | the two files compared cell by cell; `lnk_vocabulary_resolve()` gives the parent's four tokens; the config hash differs | right |
| 16 | README: little is drawn above 20 % | bundle README 20 | as row 9 | right |
| 17 | README: reads the parent bundle's networks and table, and the same seeded rows; built last; every other species must come out equal | bundle README 24 | `.lnk_gradient_parent()` on both; no thresholds cell is read before classify; `barriers_seed.R` leaves the thresholds out of its comparison | right; `proof.R` tests the equality |
| 18 | README: the refill command; the checksum report; the refusal once not underpowered | bundle README 26-33 | the test re-makes the committed file from the pinned table; the status test in the script; `lnk_config_verify()` is clean | right |
| 19 | README: if fitted, `default_tuned` takes the gradient and minimum and not the open maximum; with both done nothing is left to add | bundle README 33 (changed in round 3) | the script fills only published cells and opens only `open_cells`; both files would then be equal | right |
| 20 | `config.yaml`: purpose, six groups, underpowered, two cells, minimum already 0.03, open because the published rule has no maximum | `config.yaml` 3-12 | the published rule is `mad>=0.03\|g<=0.25\|none`; the cells | right |
| 21 | `config.yaml`: a threshold reaches no segment, access code or barrier; same networks and table | `config.yaml` 13-15 | as row 17 | right |
| 22 | `config.yaml`: provenance (source, tag, sha, table md5, checksums) | `config.yaml` 26-34 | the sha and md5 are `default_tuned`'s and the script's; no drift | right |
| 23 | thresholds file: the two WCT cells | row `WCT` | 0.25 and 9999; the other 22 cells of the row and the other ten rows are `default_tuned`'s | right |
| 24 | roxygen and `man/`: `default_tuned_review` is the map's own, which no other bundle adopts | `lnk_review_build.R` 883-885; Rd 30-32 | as row 6; both texts say the same | right |
| 25 | usage: `--config` defaults to `default_tuned_review` | `habitat_review_publish.R` 12 | the call below it | right |
| 26 | fill script header: fills one underpowered key as if fitted and opens its maximum, since the published rule has none; `default_tuned`'s file is refused | `thresholds_knowledge_fill.R` 30-35 | the code; a key whose published rule did carry a maximum would stop on "open_cells names cells a fitted row fills" | right |
| 27 | fill script messages: the two refusals, the reason written for the opened cell | same, 92-95, 151-163 | the tests pass (103 expectations) | right |
| 28 | `cuts.R` header: the map sets the two side by side; the builder refuses a missing segment or another access code | `cuts.R` 7-8 | `.lnk_review_segment_causes()` | right |
| 29 | `cuts.R` header: `default` was built on another machine type; the live run is still the one named | `cuts.R` 8-11 | the live manifest: run and host kind | right |
| 30 | `cuts.R` header: what it writes, who reads it, exit 1 on any difference | `cuts.R` 13-14 | run, below | right |
| 31 | `proof.R` header: what each comparison holds; the stops named; #540's checks for the fifth group | `proof.R` 2-41 | rounds 1 to 3; the code is unchanged since but for the spawning query | right |
| 32 | `proof.R`: `wct_spawning.csv` is "what each draw alone, and why" | `proof.R` 52-53 | the query gives a cause for "default only" and the words "review only" for the other side (12.9 km on the standing build) | imprecise; the table names itself correctly |
| 33 | `proof.R`: known habitat is drawn on both sides, so it is in neither row whatever its flow | `proof.R` 329-332 (changed in round 3) | as row 12: no list segment is "default only" once both sides use one range rule. The standing tuned build is older than that rule and misses 15 of the 295, so a trial on it shows some | right |
| 34 | `proof.R`: what an unchanged gradient fixes, and what the three kinds mean | `proof.R` 353-361 | round 3's measurement; the SQL | right |
| 35 | `proof.R`: "hashed, not looped"; "each is read once"; "check_export.R refuses an export of any other" | `proof.R` 91, 117, 141 | the settings; `MATERIALIZED`; the ids check, below | right |
| 36 | `check_export.R` header: 21 of 28 columns, all but the seven ratios | `check_export.R` 25-27 | the contract in the live manifest has 28; the query compares 21; seven are ratios | right |
| 37 | `check_export.R` header: the rest (both comparisons passed on the newest rows; version_id; species by the log; the four groups on every column; barrier parts) | `check_export.R` 2-31 | the code, and the checks below | right |
| 38 | `publish.sh` header: the five steps; PUBLISH puts every segment part again, with the same bytes | `publish.sh` 5-14 | the last publish log: 161 parts put, 0 of 490 barrier parts; `readback` compared 3,022 entries | right |
| 39 | `publish.sh`: "a single PUT's ETag is the md5"; "the build rewrote the root's dependency map" | `publish.sh` 39, 55 | the same log | right |
| 40 | `review_set_proof.R` header: from its inputs and not its builder; five groups, 14 keys; the four groups unchanged | `review_set_proof.R` 2-7, 13-15 | the script reads no receipt | right |
| 41 | `review_set_proof.R`: the last set's rows, and 38,402 segments under six keys, four with a grade row | 29-32 | the last set: 1,711,228 rows, 902,391 with a grade row, and every graded or withheld key has a row on each of its segments, not only the accessible ones; `default` holds 38,402 | right |
| 42 | `review_set_proof.R`: "every set writes the same paths" | 54 | recorded in `findings.md`; not measured again | right |
| 43 | `run.sh` header and comments: what each step builds, reads and seeds; 11, 3 and 27 groups; LBTN and LPCE hold no override | `run.sh` 2-32, 43, 115-122 | the live dependency map: ELKR reads those 11; those 11 read DUNC, KETL and SLOC besides; the four read exactly the 27; the standing schema holds 27, 25 and 27 | right |
| 44 | `run.sh`: why no reload, why statistics first, why the output folder must be new, how it stops | `run.sh` 53-54, 116, 158-159, 166-168, 186 | the code; rounds 1 and 2 | right |
| 45 | tests: comments and names in the five files | `test-lnk_config.R`, `test-lnk_vocabulary.R`, `test-lnk_gradient_parent.R`, `test-lnk_review_tiles.R`, `test-thresholds_knowledge_fill.R` | the five files run here: 915 expectations, 0 failed, 1 skipped; "WCT keeps its own in every bundle but the review map's" read in all six thresholds files (40 in five) | right |
| 46 | usage lines, section rules, option lists, "Adapted from" lines | all | no claim beyond the option names, which the code takes | no claim |

None is wrong. Three are imprecise (rows 2, 5 and 32), none in a way that would mislead a reader of the map.

### 2. Copies elsewhere of a fact the branch changed: 26 rows

| # | copy | where | now | named in Phase 6 |
|---:|---|---|---|---|
| 1 | built from `default_tuned_parent` and `default` | RUNBOOK 2019 | false once published | yes, §6d |
| 2 | the four groups (BULK, MORR, PINE, SETN) | RUNBOOK 2021-2022 | false once published | yes, §6d |
| 3 | a segment has four rows in PINE and ten in the other three | RUNBOOK 2028-2030 | no longer whole: six in ELKR | yes, §6d "groups" |
| 4 | cutthroat has keys and no groups | RUNBOOK 2031-2032 | false once published | yes, §6d "WCT" |
| 5 | after a new build of `default_tuned_parent`, in order | RUNBOOK 2039, 2051-2052 | false once published | yes, §6d "the order" |
| 6 | 1,107 of 65,617 km in the four groups | RUNBOOK 2057 | still true of the four; the set is five | **no** |
| 7 | 64 rows of 1,711,228 | RUNBOOK 2059 | the last set's count | **no** |
| 8 | the keys "with no lines (westslope cutthroat)" | RUNBOOK 2080 | false once published | yes, "WCT" |
| 9 | "the four limits that go beside the grades" | RUNBOOK 2081 | **false now**: the contract holds seven | **no** |
| 10 | `grad-seg`, "every bundle but two" | RUNBOOK 1163 | false now: three | yes, §6b |
| 11 | "What follows holds for both bundles" | RUNBOOK 1309 | incomplete now | yes, §6b "the review bundle" |
| 12 | the list of thin bundles in §7 | RUNBOOK 2640-2655 | lacks this one; nothing in it is false | **no** (Phase 6 names the thresholds row only) |
| 13 | the fill script opens CH, CO and ST | RUNBOOK 2386-2388 | true; the new option is not there | yes, §7 |
| 14 | the review set joins `default_tuned_parent` and `default`, four groups, 12 keys, 1,711,228 rows | CLAUDE.md 42 | false once published | **no** |
| 15 | 1,107 of 65,617 km in the four groups | CLAUDE.md 47 | still true of the four | **no** |
| 16 | a new `default_tuned_parent` export stops the next build | CLAUDE.md 49 | false once published: a new `default_tuned_review` export does | **no** |
| 17 | the tiles hold 199,189 segments in four groups | CLAUDE.md 32 | false once published | **no** |
| 18 | "carry a fourth limit to read" | CLAUDE.md 22 | a dated statement, true of that release | not needed |
| 19 | coho and steelhead on large rivers not studied yet | CLAUDE.md 28 | false now | yes |
| 20 | cutthroat keeps `default`'s values; its maxima 40 and 59.15 | `default_tuned/README.md` 29, 31 | true of that bundle | yes, a pointer |
| 21 | three maxima opened | `default_tuned/README.md` 8; its `config.yaml` 69 | true of that bundle | not needed |
| 22 | cutthroat keeps `default`'s values | `research/habitat_thresholds.md` 36, 38 | true of `default_tuned` | yes |
| 23 | cutthroat rearing at 40 m³/s in `default` and `default_tuned` | `research/habitat_discharge_models.md` 62; `habitat_discharge.md` 21; `habitat_validation.md` 22; `default_mad/README.md` 17 | true of the bundles each names | not needed |
| 24 | four groups under `default_tuned_parent` | `research/minimal_network.md` 104; NEWS 4, 12-13, 20-21, 35-37; `rearing_limits_690/`, `review_segment_332/`, `review_tiles_694/` READMEs | dated records of those builds | not needed |
| 25 | only the parent bundles resolve to `grad-parent-2`; the bundle lists | `test-lnk_vocabulary.R` 374-389; `test-lnk_config.R` 889, 1022 | changed on the branch | done |
| 26 | cutthroat "has keys and no groups" | `test-lnk_review_build.R` 55 and its helper | about the test's own small set | not needed |

### 3. Checks that can stop a run: 39 rows

`proof.R`'s are taken from rounds 1 to 3: since round 3 only the `wct_spawning.csv` query and its comment changed, and that table is not judged. The rows below are the other five scripts.

| # | script | what makes it fail | read or run | could a correct build fail it |
|---:|---|---|---|---|
| 1 | cuts | the live `default` holds ELKR from another run, or from none | read on the live manifest: passes | no |
| 2 | cuts | a segment on one side only, another access code, or a count other than 38,402 (one check, per species) | run whole on PINE (published `default` against `default_tuned`, two machine types): 46,777 of 46,777, pass. Run on ELKR against an older tuned build: exit 1, 619 access differences | no |
| 3 | check_export | another config's parts or barrier parts changed | run on the live manifest with this config added, `version_id` dropped: passes; one md5 altered, one part removed: refused | no |
| 4 | check_export | another config's entry changed | same: passes; one run id altered: refused | no |
| 5 | check_export | a provenance or config file gone or changed | same: passes; one removed: refused | no |
| 6 | check_export | dependency map: fewer groups, other row count | same: passes; row count altered: refused | no: the map is computed province-wide whatever is exported |
| 7 | check_export | dependency map: `--deps` not the live file; other pairs | unchanged from #690, where it passed on a real export | no |
| 8 | check_export | tiles, change tiles or roll-up changed | passes on the live manifest, which holds none; one added: refused | no |
| 9 | check_export | config not listed once; groups not the five; tokens not the bundle's | tokens: the live parent entry equals this bundle's in the manifest's form | no |
| 10 | check_export | `proof.R` has not passed, unaltered, for `review` or `parent` | rounds 1 to 3; an `--alter` run into the same folder makes it refuse | no |
| 11 | check_export | the rows `proof.R` read are not the newest now | its own function run on two bundles' standing logs through a written `ids.csv`: identical; one id altered: not | no |
| 12 | check_export | `proof.R` did not read the five groups; exported builds and recomputes are other ones | the live parent entry's four run and recompute ids match the database | no |
| 13 | check_export | species loaded not the manifest's; groups and species not the build's | #690's, same code | no |
| 14 | check_export | a species with no rows; parts differ from the database | #690's query with five groups; reads the kept discharge | no, if `keep` ran after the last `review` |
| 15 | check_export | the four groups' rows are not `default_tuned_parent`'s | round 3 ran it: 0, and 1 each way with a flag flipped. ELKR sits in a part of its own drainage, filtered out on both sides | no |
| 16 | check_export | a barrier part differs, or not ten parts | standing ELKR build: 65,014 barriers and 852 overrides, so both its parts exist | no |
| 17 | review_set_proof | rows; rows with a grade row; no repeat | sums as in the first table; made on a stand-in ELKR: both totals hold | no |
| 18 | review_set_proof | every grade row on its segment; counts per class; key table byte for byte | #690's | no |
| 19 | review_set_proof | 14 keys, one set of words each | the key table has 14 rows; all have a group once ELKR is graded | no |
| 20 | review_set_proof | both sides' flags and km against the parts (four checks) | #690's, with WCT added | no |
| 21 | review_set_proof | tuned km are `proof.R`'s | the column name is the one `proof.R` writes; four decimals in five groups stay under the 0.01 allowed | no |
| 22 | review_set_proof | the Elk: six keys of 38,402 | run on the stand-in: pass | no |
| 23 | review_set_proof | grayling: all `not_accessible`, nothing drawn | run: pass; the grading code tests access before any other reason | no |
| 24 | review_set_proof | cutthroat rearing all withheld, spawning has no row | run: pass; one row altered: fail. A withheld key says so on every segment, accessible or not (coho in the last set: 152,412 of 152,412) | no |
| 25 | review_set_proof | bull trout graded; cutthroat rearing differs | run: pass | no |
| 26 | review_set_proof | the columns, and the four groups' rows in every column, are the last set's | run: pass; one flag altered: 1 lost, 1 made, fail. Strict: it also fails if a word of a key changed; the grading branch changes no word of a tuned or `default` key | no, on that branch |
| 27 | review_set_proof | the lines (six checks) | the builder's cut and the script's projection run on ELKR's 38,402 published segments: one line each, length within 2.1e-10 m, ends within 1.3e-10 m, measures within 1.3e-10 m | no |
| 28 | review_set_proof | GDAL opens it | the count is written from the same total | no |
| 29 | publish.sh | dirty worktree | run with stand-in tools: refused | no |
| 30 | publish.sh | `seed`: the live manifest moved during the copy | the same comparison as `publish` | no |
| 31 | publish.sh | `publish`: no verdict, or a verdict of another root | run: refused, both | no |
| 32 | publish.sh | `publish`: live manifest moved, or cannot be read | run: refused, both; with all three agreeing it goes on | no |
| 33 | publish.sh | `readback`: manifest, a part, or a stored md5 differs | run: each stops, exit 1; none altered: exit 0. The first `cmp` alone would not stop the script, and the loop after it compares the manifest again | no |
| 34 | run.sh | bash version, clean tree, unknown step, used output folder (four) | read | no |
| 35 | run.sh | `expect`: the newest run finished other groups | DUNC, KETL and SLOC hold no barrier rows in the full schema today, so the driver adds them | no |
| 36 | run.sh | `parents`: another group's parent rows moved, or none are there | read; the four are there | no |
| 37 | run.sh | `copy_rows`: a difference, or not 27, 25, 27 groups | counted on the standing schema: 27, 25, 27 | no |
| 38 | run.sh | `keep`: the working streams are not the persisted build's | read | no |
| 39 | run.sh | `verify`: the verify script, or a downstream check overridden | KETL also reads OKAN, outside the 15: the full schema holds 52,544 barrier rows of it, so its check passes and is not an override | no, while OKAN's rows stay there |

## Findings

- **[severity: fragile]** `planning/active/task_plan.md` (Phase 6), for `RUNBOOK.md:2081`, `RUNBOOK.md:2057-2059` and `CLAUDE.md:32,42,47,49` — copies of facts this branch changes that Phase 6 does not name, so the docs step can end with them false. This does not hold up the builds.
  - `RUNBOOK.md:2081` says `keys.json` holds "the four limits". The contract on this branch holds seven, so it is false already.
  - `CLAUDE.md:42` and `:49` say the review set is made from `default_tuned_parent`, for four groups and 12 keys, and that a new export of that bundle stops the next build. After the publish it is `default_tuned_review`, five groups and 14 keys. `CLAUDE.md:32` gives the tiles' four groups and segment count. Phase 6 plans a new status block and one line of the #690 block, and leaves these two blocks as they are.
  - `RUNBOOK.md:2057` and `CLAUDE.md:47` give 1,107 of 65,617 km "in the four groups", still true of the four and not of the set; `RUNBOOK.md:2059` gives the last set's row count.
  - Add these lines to Phase 6. The list of thin bundles in RUNBOOK §7 (2640-2655) has no entry for the new bundle either, and Phase 6 names only the thresholds row there.
  - **Rule:** code-check.md "Documentation Staleness"

## False or stale copies Phase 6 does not name

`RUNBOOK.md` 2057, 2059, 2081 and the thin-bundle list at 2640-2655; `CLAUDE.md` 32, 42, 47, 49. Everything else that will be false is named there.

## The mechanism, checked again

Each sentence about what is drawn was read against flags, not the threshold rule: rows 5, 9, 11, 12 and 13 of the first table. The two that rounds 1 to 3 found wrong (cutthroat spawning, and the large-river line) now agree with the flags of both sides. What is left to the build is only the km, which no sentence on the branch states: `wct_km.csv`, `wct_gains.csv` and `wct_spawning.csv` will give them.

## Checked, and nothing found

- **One statement outside the set:** `planning/active/findings.md` says the line rule closes at the 15 groups. KETL also reads OKAN. It changes nothing while OKAN's rows are in the full schema (last row of the third table).
- **Private text:** looked in the added lines for host names, addresses, home paths, credentials, email addresses and client names. The one credential is the local container's default, as round 1 says; nothing else.
