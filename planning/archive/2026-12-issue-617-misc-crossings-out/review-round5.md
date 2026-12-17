# Code check, round 5 (enumeration): branch `617-backlog-move-40-the-misc-crossings-in-th` against `51c8cac4`

## Checklist read

- `code-check.md`: the prose of the 14 H3s under `## Mechanisms` (table rows skipped; the end of "Restore the bug and prove the guard fires" not reached), plus "Documentation Staleness", "Do not edit files a long test run is reading" and the opening of "An assertion that matches an interpolated value cannot see the claim around it". The other headings not read beyond the index.
- `code-check-spatial.md`: "FWA `upstream_route_measure` misses the next segment's start", in full. The others not read beyond the index.
- `code-check-r.md`, `code-check-shell.md`, `code-check-python.md`: index headings only, and not all of them.

## Enumeration

111 rows: 89 of (a), sentences the branch added or changed, split by claim, and 22 of (b), copies elsewhere of a fact the branch changed. 105 hold, 6 are FALSE, none unverifiable. The six FALSE rows are three defects. "As row N" means the same check. (b) was found by reading every tracked text file outside `planning/`, dated logs and older NEWS entries for `misc`, for a number word or digit before "copies", "files", "CSVs", "bundles", "sources" or "branches" (line breaks folded), and for "every" or "all" before "copy", "crossing", "override" or "correction". Evidence README is `data-raw/logs/crossings_misc_611/README.md`; the three scripts are beside it.

| # | set | where | claim | checked against | verdict |
|---|---|---|---|---|---|
| 1 | a | CLAUDE.md:20 | bcfishpass's misc crossings leave the bundles (heading) | `git ls-tree` of HEAD: no copy in any bundle | HOLDS |
| 2 | a | CLAUDE.md:22 | move 40 (#617) lands batch 54: #611 | `planning/backlog.md:237`, `:307` | HOLDS |
| 3 | a | CLAUDE.md:22 | by #611's option 2; owner, plan gate 2026-12-17, decision 1 b | bodies of #617 (last "Answered at the plan gate") and #611, read with `gh` | HOLDS |
| 4 | a | CLAUDE.md:22 | 42 rows in 14 groups | the `bcfishpass` and `default` files at `51c8cac4`, counted | HOLDS |
| 5 | a | CLAUDE.md:22 | 26 rows in 11 groups in the two older copies | the `default_extrabreaks` and `default_rearbreaks` files at `51c8cac4`, counted | HOLDS |
| 6 | a | CLAUDE.md:22 | four bundles declared it; five extend `default` | `config.yaml` diffs; `extends:` in all nine (`default_minimal_mad` through `default_minimal`) | HOLDS |
| 7 | a | CLAUDE.md:22 | its rows reached no output | load, union and break code at `51c8cac4` and v0.108.1: the crossings step dropped the staged table. True of the pipeline as it stood; link before the crossings step (v0.31.0) did stage the rows for the break. An export also copies the bundle's files, so "output" is modelled output | HOLDS |
| 8 | a | CLAUDE.md:22 | tokens, specs and every other loaded file equal in nine bundles | `compare_bundles.csv`: 9, 36 and 198 equal | HOLDS |
| 9 | a | CLAUDE.md:22 | USKE's 129 crossings equal under both bundles | `compare_tables.csv`, `tables_*.csv` | HOLDS |
| 10 | a | CLAUDE.md:22 | only `config_hash` moves, in all nine | `compare_bundles.csv`: 9 moved; the 9 moved `file` rows are the four edited `config.yaml` files | HOLDS |
| 11 | a | CLAUDE.md:22 | link stays short of those crossings against bcfishpass | local copy of the reference view holds 42 `USER_CROSSINGS_MISC` rows; `.lnk_crossings_union()` has three branches | HOLDS |
| 12 | a | CLAUDE.md:22 | pointers: RUNBOOK §2a, the evidence directory | both exist and say so | HOLDS |
| 13 | a | CLAUDE.md:24 | pre-run gate owed, `inst/extdata/` changed | `git diff --stat`; the map gives `any` for the changed `config.yaml` | HOLDS |
| 14 | a | CLAUDE.md:24 | every group re-models at the new `config_hash` | hash moves for every bundle | HOLDS |
| 15 | a | CLAUDE.md:24 | moves 17 and 25 no longer wait on this one | `planning/backlog.md` move table: 17 and 25 are the only rows waiting on 40 | HOLDS |
| 16 | a | CLAUDE.md:27 | the gate diffs a range of commits | `pretest_changed_link()` | HOLDS |
| 17 | a | CLAUDE.md:27 | the deletion is a changed file in it | that function run over `51c8cac4..HEAD` for six bundle chains lists the path | HOLDS |
| 18 | a | CLAUDE.md:27 | an unmapped one refuses the gate | same run with the row removed: the path is the one unmapped, six times of six | HOLDS |
| 19 | a | CLAUDE.md:28 | the plan is at `2c34747e`, reachable | `git show`; ancestor of HEAD | HOLDS |
| 20 | a | CLAUDE.md:28 | it holds ids, placement, rules, tokens, proof groups and each option's size | that file read: decisions 1 to 4, "Decided at the gate", Phases 2 and 3 | HOLDS |
| 21 | a | CLAUDE.md:77 | from move 39 `user_crossings_misc` reached no table | `R/lnk_pipeline_load.R` after `4feb480a` | HOLDS |
| 22 | a | CLAUDE.md:77 | it has since left the bundles (#611) | as row 1 | HOLDS |
| 23 | a | CLAUDE.md:1000 | the misc crossings are not in link; no bundle carries the file | as rows 1 and 11 | HOLDS |
| 24 | a | NEWS.md:3 | the bundles no longer carry the file; #611, move 40, #617 | as rows 1 and 2 | HOLDS |
| 25 | a | NEWS.md:4 | declared in the four named bundles | `config.yaml` diffs | HOLDS |
| 26 | a | NEWS.md:4 | inherited by the five that extend `default` | `extends:` | HOLDS |
| 27 | a | NEWS.md:4 | loaded by every run | `lnk_load_overrides()` reads every `files:` entry | HOLDS |
| 28 | a | NEWS.md:4 | its rows reached no output | as row 7 | HOLDS |
| 29 | a | NEWS.md:4 | `lnk_load_overrides()` no longer returns the key | called for three bundles, and the new test for nine | HOLDS |
| 30 | a | NEWS.md:5 | no output and no token moves | `compare_*.csv`; nothing changed under `R/` | HOLDS |
| 31 | a | NEWS.md:5 | `config_hash` moves for all nine; earlier builds read as another bundle | `compare_bundles.csv`; `.lnk_config_files()` | HOLDS |
| 32 | a | NEWS.md:6 | 42 crossings bcfishpass counts; 31 culverts, 10 natural, 1 weir; 14 groups | file and reference view, counted | HOLDS |
| 33 | a | NEWS.md:6 | a mapping code above one can differ from bcfishpass's | union and barrier views read three sources; bcfishpass's `load_crossings.sql` inserts the rows | HOLDS |
| 34 | a | NEWS.md:6 | the evidence directory lists them | `misc_reach.txt`: 42 rows by id, kind and group | HOLDS |
| 35 | a | RUNBOOK.md:130 | left out (#611); the file adds 42 crossings, by kind and group | as row 32 | HOLDS |
| 36 | a | RUNBOOK.md:132 | "natural obstructions such as beaver dams" | 7 of the 10 are | HOLDS |
| 37 | a | RUNBOOK.md:133 | bundles do not carry it, on the owner's decision (2026-12-17) | #617's body | HOLDS |
| 38 | a | RUNBOOK.md:134 | a mapping code or crossing mark above one can differ | as row 33 | HOLDS |
| 39 | a | RUNBOOK.md:134 | USKE and MSKE hold 22 | 14 + 8 by the CSV; 14 + 8 by the segment's group (ids 45 and 52 swap) | HOLDS |
| 40 | a | RUNBOOK.md:135 | which rows, and how much stream, are in the directory | rows yes; the km there are short (rows 63 to 65) | HOLDS |
| 41 | a | research/bcfp_table_map.md:37 | 42 rows, kinds, groups, added to `crossings`; link does not carry the file; owner's decision | as rows 32 and 37 | HOLDS |
| 42 | a | research/bcfp_table_map.md:37 | above them bcfishpass reads a crossing below where link may read none | `has_barriers_anthropogenic_dnstr` in `fresh_default` above the rows | HOLDS |
| 43 | a | research/bcfp_table_map.md:37 | **259 km** above the culverts and **283 km** above the natural obstructions read no human-made barrier in the 0.78.2 build | `misc_reach.R`'s query, and the same with the stretch between each crossing and the next cut counted: 275.9 and 289.5 | **FALSE** |
| 44 | a | research/bcfp_table_map.md:86 | user misc crossings: left out; none in `<schema>.crossings`, 14 of them in USKE | union code; 14 by either grouping | HOLDS |
| 45 | a | data-raw/crossings_parity.R:13 | source `USER_CROSSINGS_MISC`, id plus 1.2e9 | `load_crossings.sql` at `3bd2824`, lines 448 and 497 | HOLDS |
| 46 | a | data-raw/crossings_parity.R:14 | expected on bcfishpass's side only; link leaves them out | union code. `default`'s placeholder dams share ids 1200000003 to 5 but sit in other groups, and the script joins by group | HOLDS |
| 47 | a | data-raw/pretest_inputs.csv:131 | deleted from the bundles (#611) | as row 1 | HOLDS |
| 48 | a | data-raw/pretest_inputs.csv:131 | rows reached no output, so a range spanning the deletion models nothing new | as row 7; the gate's histories start at 0.68.0 | HOLDS |
| 49 | a | tests/testthat/test-lnk_config.R:913 | no bundle carries the misc crossings (description) | test body: files, `files:`, provenance, loaded; run on a copy of HEAD, 345 pass | HOLDS |
| 50 | a | tests/testthat/test-lnk_config.R:914 | link's crossings are PSCIS, CABD dams and modelled crossings | `.lnk_crossings_union()` | HOLDS |
| 51 | a | tests/testthat/test-lnk_config.R:914 | its rows reached no output, so it left the bundles | as row 7 | HOLDS |
| 52 | a | tests/testthat/test-lnk_csv_sync.R:35 | the listed stems are the copies the sync must cover, targets in both bundles | `.lnk_sync_targets()` run on both: 14 targets each, the same 14 stems; 52 pass | HOLDS |
| 53 | a | tests/testthat/test-lnk_pipeline_load.R:56 | load writes no crossings table and updates none, without the misc stub | read; `lnk_pipeline_load()` names no crossings table (not run: it writes) | HOLDS |
| 54 | a | tests/testthat/test-pretest.R:317 | correction files map to crossings, the deleted misc file to none (description) | `pretest_match()` run directly (test file not run: it writes) | HOLDS |
| 55 | a | tests/testthat/test-pretest.R:335 | gone from the bundles; a spanning range lists the path; an unmapped path refuses | as rows 17 and 18 | HOLDS |
| 56 | a | evidence README:3 | date, issues, producers | `stamp_*.csv` run times; the three scripts are there | HOLDS |
| 57 | a | evidence README:7 | four declared, five inherited, every run loaded it, rows reached no output; owner took it out | as rows 6, 7 and 3 | HOLDS |
| 58 | a | evidence README:11 | `51c8cac4` against `d28097b8`, link 0.112.1, fresh 0.60.1 | `stamp_*.csv`; `R/`, `DESCRIPTION` and `NAMESPACE` unchanged from there to HEAD, `inst/` only in the presence-group dictionary lines | HOLDS |
| 59 | a | evidence README:13 | 198 loaded, 249 files, 517 manifest entries equal; specs and tokens equal | recounted from `compare_bundles.csv` | HOLDS |
| 60 | a | evidence README:13 | rules and dimensions are among the 249; `pipeline:` among the 517; the four `config.yaml` excepted | item names in the same file | HOLDS |
| 61 | a | evidence README:13 | the misc key gone and the hash moved in each bundle; two bundles refused on both sides | same file; the refusal reproduced, for want of a `cut` row | HOLDS |
| 62 | a | evidence README:14 | 14 rows filed in USKE; 129 crossings; 49 and 45 tables equal; later steps not run, and what they read | `compare_tables.csv`; no file a later step reads changed but the misc file and the four manifests | HOLDS |
| 63 | a | evidence README:24 | **31 culverts: 1,075.9 km upstream, 259.4 with no human-made barrier below** | as row 43: 1,093.0 and 275.9 (0.5 next below a dam is unchanged) | **FALSE** |
| 64 | a | evidence README:25 | **10 natural obstructions: 949.6 km, 282.8 with none below** | as row 43: 958.6 and 289.5 (17.6 unchanged) | **FALSE** |
| 65 | a | evidence README:26 | **weir: 1,125.0 km, 326.9 next below a dam** | as row 43: 1,125.3 and 327.1 | **FALSE** |
| 66 | a | evidence README:18 | 42 rows, 14 groups, the five subtypes, 26 `POTENTIAL`, 16 `BARRIER` | file, counted | HOLDS |
| 67 | a | evidence README:18 | bcfishpass's source name and id offset | as row 45 | HOLDS |
| 68 | a | evidence README:20 | link's `default` build, 0.78.2, `acc-v5` | newest `fresh_default.log` row of all 241 groups | HOLDS |
| 69 | a | evidence README:20 | each kind's union counted on its own; not to be summed | `distinct on (kind, id_segment, group)` | HOLDS |
| 70 | a | evidence README:28 | mapping codes and crossing marks can differ there; bcfishpass counts a crossing | as row 33 | HOLDS |
| 71 | a | evidence README:28 | access does not depend on it; a crossing never blocks access | `label_block = "blocked"`, labels never `blocked`; access views hold natural sources only. A new cut could move a code only within 1 m of one: the nearest cut above any of the 42 is 27.5 m | HOLDS |
| 72 | a | evidence README:29 | at two of the beaver dams link drops a crossing of its own; ids, stream, groups | `fresh.modelled_stream_crossings` within 50 m of a natural row: only those two (Tezzeron Creek, LTRE; TAKL) | HOLDS |
| 73 | a | evidence README:29 | fixed to `NONE` in both bundles because reviewers moved them | both fixes files, reviewer note "Adding as Beaver dam …" | HOLDS |
| 74 | a | evidence README:34 | the commands | arguments match the scripts; `compare.R` and `misc_reach.R` rerun, outputs byte-identical | HOLDS |
| 75 | a | evidence README:41 | `side.R` builds in its own schemas and drops each | code; no `zz611*` schema left | HOLDS |
| 76 | a | evidence README:41 | `compare.R` stops on any other difference; seen for the three named | nine digests altered one at a time: it stopped on all but a declaring bundle's own `config.yaml`, which it allows by name | HOLDS |
| 77 | a | side.R:1-4 | what it records; usage; fresh at the pin | code; pin 0.60.1 in `DESCRIPTION` and `stamp_*.csv` | HOLDS |
| 78 | a | side.R:5 | writes only its own schema, refuses to reuse it, drops it | code (setup's `CREATE SCHEMA IF NOT EXISTS fresh` is a no-op here) | HOLDS |
| 79 | a | side.R:30 | every file `config_hash` covers and the whole manifest, paths without the tree | `.lnk_config_files()`; `flat` takes every element of `cfg` | HOLDS |
| 80 | a | side.R:73 | every column of every row as text, in an order the content fixes | `t::text`, `ORDER BY x COLLATE "C"` | HOLDS |
| 81 | a | compare.R:1-4 | stops on any difference but the three named | as row 76 | HOLDS |
| 82 | a | compare.R:19 | a child names its parent's file `extends:<parent>/config.yaml` | `.lnk_config_files()`; `compare_bundles.csv` | HOLDS |
| 83 | a | compare.R:45 | "only the misc file went and config_hash moved" (printed) | as rows 8 to 10; the four `config.yaml` are named in the header | HOLDS |
| 84 | a | misc_reach.R:1 | what lies above and below each misc crossing; read-only | groups above and barriers below by row, km by kind; the session is set read-only | HOLDS |
| 85 | a | misc_reach.R:4 | the file from main at `51c8cac4`; the provincial `default` build | `git show` in the script; as row 68 | HOLDS |
| 86 | a | dictionary_presence_groups.csv:2 | `group_code` is read at `R/lnk_presence.R:161` | that line | HOLDS |
| 87 | a | dictionary_presence_groups.csv:3 | `species_code` is read at `R/lnk_presence.R:162` | that line | HOLDS |
| 88 | a | configs/README.md:220 | the rendered `group_code` row | `test-dictionaries.R` (render compared): 464 pass | HOLDS |
| 89 | a | configs/README.md:221 | the rendered `species_code` row | same | HOLDS |
| 90 | b | RUNBOOK.md:2087 | `test-lnk_csv_sync.R` checks "the **fourteen** known copies and the presence table" in both bundles | the test's `stems` at HEAD: 14 **with** the presence table, so 13 and it. At `51c8cac4`: 15 with it | **FALSE** |
| 91 | b | RUNBOOK.md:2081 | every CSV under `overrides/` of the two bundles is a copy except link's own | directory listings against `.lnk_sync_targets()` | HOLDS |
| 92 | b | RUNBOOK.md:119 | a restored insert must not reuse the offset bcfishpass gives the misc rows | `load_crossings.sql`, line 448 | HOLDS |
| 93 | b | R/lnk_crossings_union.R:46 | "Skipped relative to bcfp's `load_crossings.sql`": road tenure, UTM, PSCIS metadata, the feature-type cascade | `load_crossings.sql` at `3bd2824`, lines 441 to 518: the misc insert is skipped too, and is not in the list | **FALSE** |
| 94 | b | R/lnk_crossings_union.R:9 | precedence PSCIS, CABD, modelled; the three `crossing_source` values | the function | HOLDS |
| 95 | b | R/lnk_pipeline_crossings.R:8 | the union is PSCIS, CABD and modelled (and `man/`) | the function | HOLDS |
| 96 | b | R/lnk_pipeline_load.R:46 | the override CSVs the load stages (and `man/`): three, misc not among them | the function | HOLDS |
| 97 | b | R/lnk_barrier_rules.R:121 | the crossing sources are three (and the dictionary, `configs/README.md:126`) | the union | HOLDS |
| 98 | b | R/lnk_barriers_unify.R:22 | anthropogenic barriers come from three sources | the union, `lnk_barriers_views.R:233` | HOLDS |
| 99 | b | R/lnk_wsg_downstream_check.R:120 | placeholder dam ids from 1200000000, no word of misc | the function | HOLDS |
| 100 | b | NOTICE.md:27 | the listed files are mirrored under `default/overrides/` | all six present in both | HOLDS |
| 101 | b | NOTICE.md:13 | the override CSVs are redistributed | listings | HOLDS |
| 102 | b | research/bcfp_table_map.md:25 | link and bcfishpass read the same files | row 41 names the exception next to it | HOLDS |
| 103 | b | research/bcfp_table_map.md:53 | bcfishpass's step 4: misc rows, id + 1,200,000,000 | `load_crossings.sql` | HOLDS |
| 104 | b | research/bcfp_table_map.md:62 | link's crossings build: three branches and their ids | the union | HOLDS |
| 105 | b | research/bcfishpass_parity.md:50 | the crossings compared, one-sided rows explained without misc | ADMS and BULK hold no misc row | HOLDS |
| 106 | b | CLAUDE.md:999 | the sync covers `bcfishpass` and `default` only; the other two hold older copies | `sync_bcfishpass_csvs.R`; `extends: ~` | HOLDS |
| 107 | b | CLAUDE.md:1682 | crossings come from three primitives; the override-CSV table does not list misc | the union; the table | HOLDS |
| 108 | b | README.md:94 | link reads bcfishpass's corrections to crossings, barriers and habitat | the remaining files do this | HOLDS |
| 109 | b | configs/*/README.md, configs/*/overrides/README.md (13 files) | what `overrides/` holds; `default`'s four own files | listings; none names misc or counts the copies | HOLDS |
| 110 | b | data-raw/sync_bcfishpass_csvs.R:5, the workflow, data-raw/README.md:110 | which files sync | targets come from `provenance:`; no list to go stale | HOLDS |
| 111 | b | data-raw/audit_configs.R:341 | undeclared override files are flagged | read from disk and `cfg$files` | HOLDS |

## Findings

- **[severity: fragile]** data-raw/logs/crossings_misc_611/misc_reach.R:28 (the `up` join), and the figures taken from it at data-raw/logs/crossings_misc_611/README.md:24-26 and research/bcfp_table_map.md:37 — the km "above" each kind of crossing leave out the stretch between a crossing and the next cut upstream. The query keeps a segment only when its **start** is upstream of the crossing, so it drops the segment the crossing sits on (unless another crossing of its kind lies below it), and the part of that segment above the crossing is 27 m to 2.6 km. Counting that part once per kind (read-only, the same build, the segment's own marks):

  | rows | km upstream, printed | with the stretch | none below, printed | with it | next is a dam, printed | with it |
  |---|---|---|---|---|---|---|
  | 31 culverts | 1,075.9 | 1,093.0 | 259.4 | 275.9 | 0.5 | 0.5 |
  | 10 natural obstructions | 949.6 | 958.6 | 282.8 | 289.5 | 17.6 | 17.6 |
  | Burrell Creek weir | 1,125.0 | 1,125.3 | 0 | 0 | 326.9 | 327.1 |

  The one figure a decision leaned on is the most affected: 259 km of culvert stretch with no human-made barrier below is 276. The owner's answer (leave them out) does not turn on it. Fix either way: add the part of the holding segment above the lowest crossing of its kind and rerun, then correct the README, `bcfp_table_map.md:37` and `planning/active/findings.md:12-14` (its accessible km have the same gap); or say beside the numbers that they count only whole segments starting above a crossing and so run up to 17 km short.
  - **Rule:** code-check-spatial.md "FWA `upstream_route_measure` misses the next segment's start"

- **[severity: fragile]** RUNBOOK.md:2087 — "the fourteen known copies and the presence table are targets in both bundles" is false since this branch. `test-lnk_csv_sync.R`'s list now holds 14 names **including** the presence table (15 at `51c8cac4`), and `.lnk_sync_targets()` returns 14 for each bundle. It should read "the thirteen known copies and the presence table".
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** R/lnk_crossings_union.R:46-51 — the list "Skipped relative to bcfp's `load_crossings.sql`" names road tenure, UTM, PSCIS metadata and the feature-type cascade, and not the misc crossings, which that file inserts (`smnorris/bcfishpass@3bd2824`, lines 441 to 518) and this function leaves out. The omission predates the branch, but the branch turns it from a gap into a decision, and this is the place in the code a reader looks for it. Suggested line: "The misc crossings (`user_crossings_misc.csv`): left out on purpose (link#611)." A comment only (`@noRd`, so no `man/` change), but it edits a file the gate watches.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Code read for bugs

`side.R`, `compare.R`, `misc_reach.R`, the four `config.yaml` edits, the map row and the test edits: nothing beyond the first finding. On a detached copy of HEAD, `compare.R` and `misc_reach.R` rewrote their committed outputs byte for byte, and `test-lnk_config.R` (345), `test-lnk_csv_sync.R` (52) and `test-dictionaries.R` (464) passed. No host, address, home path or credential beyond the local docker defaults the repo already documents in the added text.

Not run: `side.R`; `test-pretest.R` and `test-lnk_pipeline_load.R` (they write to the database).
