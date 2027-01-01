# Code-check round 3, set A, branch 734-backlog-sweep-2027-01-01 (at 4cb66a6b, base origin/main 9557e8be)

The enumeration round: 148 sentences. Batch 80 and its issue #725 are the other reviewer's.

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: the prose of all 14 H3 under "Mechanisms" (table rows and evidence blocks skipped), and "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". 23 of its 39 H3 headings not read.
- `code-check-shell.md`, `code-check-r.md`, `code-check-spatial.md`: no section read in full; the index only. The diff changes no shell, R or spatial code.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:2034 (single #203) — "a globally unique `id_segment` ... changes the export key" is false. The published export is keyed on position, `(blue_line_key, downstream_route_measure, upstream_route_measure)`, and its contract says that `id_segment` is not a key (`R/lnk_scenario_export.R:903` to 906, `RUNBOOK.md` §6d, "The key is FWA position"). The habitat query selects no `id_segment` (from line 243; the name stands only in joins, 266, 294 and 300), and neither `cols_barriers` nor `cols_barrier_overrides`, the two per-group tables, holds it. So the change would re-model the persist schemas and leave every key outside readers use as it is. The line is what the owner reads to choose whether to do #203, and it gives a cost to outside readers that is not there. #203's own body does not claim it. The clause dates from the 2026-11-09 pass; this pass rewrote the rest of the line and kept it, and no earlier round changed it. Say "re-models every persist schema; the export is keyed on position and does not change its key".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

One more sentence is false and is not raised as a finding, since the batch's own text and closing condition send the builder to the right files: Order row 78's "both are proved by one set of stub tests" (the same words in #736). The two issues are proved in two test files with two stub worlds. "Both are proved by stub tests of the driver's scripts" would hold.

## Enumeration

Sources are the checkout at 4cb66a6b, GitHub read 2027-01-01 about 05:35 UTC, and move 17's branch at 2ef9b9ec. The Verified block (A1 to A22) is judged as of its read. "Instruction" marks a sentence that tells the builder what to do and was checked for whether it can be done.

| id | claim | source opened | verdict |
|---|---|---|---|
| A1 | 24 open issues; four the file did not place | GitHub: 26 open now, less #735 and #736, filed after the read; `origin/main`'s backlog names none of #723, #725, #731, #732 in a move | held |
| A2 | no comments on the four; placed bodies read | GitHub: 0 comments on each of the four | held |
| A3 | main at 9557e8be, link 0.129.3 | `git log origin/main`; `DESCRIPTION:4` | held |
| A4 | the token check reads one file | `data-raw/study_area_run.sh:1452` to 1454 | held |
| A5 | three functions taken out of the driver; the test copies it | `data-raw/recompute_parity.sh:73` to 75; `tests/testthat/test-recompute_parity.R:18` | held |
| A6 | the merge procedure supports the release hook | rounds 1 and 2 read the hook runner; not opened again here (batch 80's subject) | held |
| A7 | four files read by path, #725 named three | `R/lnk_config.R:145`, 385, 403; `R/lnk_mapping_code_rules.R:39`; no fifth `files$...$path` read in `R/` outside the loader and the run log. #725's revision of 2026-12-31 names three | held |
| A8 | one live join on `id_segment` alone, in a QGIS views script | #203's grep run again, 48 hits outside `data-raw/logs/`, each read with its next lines: 37 add the group; `lnk_persist_write.R:265`, 297, `lnk_mapping_code.R:298` and `lnk_compare_run.R:261`, 287, 302 join a working schema; `lnk_habitat_validate_band.R:176` has the group on the line above; `wsg_vignette_data.R:302` is one group; `_lnk_map_compare.R:127`, 144 is the old helper; `build_species_views.R:135` is left | held |
| A9 | #725's first two boxes wait for a book | #725's revision of 2026-12-31: boxes 1 and 2 | held |
| A10 | flagged on age; #723 already names part of it | the research check run again; #723's revision of 2026-12-31, its last paragraph | held |
| A11 | the search for open work, first query | organization search run again: hits in the infrastructure repository | held |
| A12 | second query | run again: one hit outside link that reads the table | held |
| A13 | third query | run again: the same hit | held |
| A14 | fourth query | run again: link only | held |
| A15 | fifth query | run again: link only | held |
| A16 | requests on the credential, one waiting on #731; one reads the lift evidence from a build | the infrastructure repository's open requests (one lists #731 under what comes first); the knowledge repository's, which takes the table from the build | held |
| A17 | pin v0.68.1, so #203's condition is met | `DESCRIPTION:33`, 45; `origin/main`'s #203 line asked for v0.64.0 | held |
| A18 | the outside waits were read again | the three in A19 | held |
| A19 | three outside waits still open | crate's issue open; fwapg's issue on the default walk open; the map's issue in the knowledge repository open, and #537 says the map is to come | held |
| A20 | move 17 claimed, both gates passed, no run started | its branch, `progress.md`: both pass, 13 of 13; the launch boxes are open. The two are the gates of its first two runs; later runs have their own | held |
| A21 | 3 research files flagged | the research check run again: exactly three | held |
| A22 | the reasons; #734; one umbrella, one split issue | the same run: sections for the 2026-05-11 record, age for the other two; #736 and #735 | held |
| A23 | row 56, umbrella #736, batches 78 to 80 | `planning/backlog.md:465`; #736's body; each line of batches 78 and 79 found in it by script | held |
| A24 | 4 issues; waits on nothing; the speed track list opens | #731, #732, #723, #725; #736 "no other move"; `track:speed` is on #410, #411, #418, #487 | held |
| A25 | #487's sampler in 0.83.0; #616 in batch 60, move 45 | `NEWS.md:533`; the Moves row of 45 and batch 60's Order row | held |
| A26 | a cloud host waited 10.0 min at run 20261103; the track's label | the archived record of #454 and #713's ledger of it; the label on #466 | held |
| A27 | heading of the next item | — | no claim |
| A28 | #466; the publish track's label | labels on #466, #577, #490 | held |
| A29 | the umbrella is in the knowledge repository | its open issue on tuning and the map | held |
| A30 | nine items, each closed by the pull request named; #577's first item met 2026-12-25 | GitHub, each pull request's "Closes": 680, 693, 698, 699, 701, 716, 728, 578, 618; #577, "Before it" | held |
| A31 | three issues carry a second label | labels on #566, #577, #490 | held |
| A32 | #480 and #490 are placed in their moves | Moves rows 12 and 17 | held |
| A33 | Order row 78's subject | batch 78 | held |
| A34 | the test copies the driver; the script takes its pool from it; one set of stub tests proves both | first two held (A5). The third is not so: #731 is proved in `test-study_area_hosts.R` over `hosts_world()`, #732 in `test-recompute_parity.R` over `parity_world()`, which copies the driver and the parity script only (lines 17, 18) and never reads a token | false |
| A35 | Order row 79's subject | batch 79 | held |
| A36 | one rule under both files; both call closed issues work to come | `R/lnk_observation_records.R:40`, read by `lnk_pipeline_prepare.R:351` to 358 for the breaks and code 2; `known_suspected_km.md` on #398, #400, #423; `observation_breaks.md:205` on "#326's owed re-model", #326 closed 2026-10-27 | held |
| A37 | no code moves | the Touches line: three research files | held |
| A38 | Order row 80's subject | the other reviewer's batch; the row names #725, open | held |
| A39 | one issue, one gate; the same suite run | batch 80's gate has this question; #725 has six boxes | held |
| A40 | heading number | — | no claim |
| A41 | heading | — | no claim |
| A42 | carried by move 56, #736 | `planning/backlog.md:465` | held |
| A43 | Touches for batch 78 | each edit placed: the check (driver), its function (library), its tests and stub world, the parity test. No other tracked page outside `planning/` names the token's file | held |
| A44 | `terraform.tfvars` alone; `tofu` prefers `*.auto.tfvars` | driver 1452 to 1454; #731's measurement on OpenTofu 1.11.7 | held |
| A45 | lead-in | — | no claim |
| A46 | inside `preflight_local()`, which no test runs | driver 1070 to 1489, called once at 1774; `test-driver_config.R` runs the driver only to refusals before that and greps line 158 for the call | held |
| A47 | a test per row needs a function of its own | the read is inline at 1452, after the checks above it | held |
| A48 | the library's tests run over stub directories | driver 710; `helper-study_area_hosts.R:7` to 12, which makes `tf` | held |
| A49 | the token out of the command line and messages | driver 1460 to 1462 already feeds it on standard input; an instruction for the rest | held |
| A50 | the message names the file | driver 1456, 1465; #731's third proposal | held |
| A51 | made-up tokens in a temporary directory | instruction; `hosts_world()` is a temporary directory | held |
| A52 | two kinds of file | #731: `*.auto.tfvars` and `terraform.tfvars` | held |
| A53 | a JSON file stops the check | instruction; the closing condition takes (3) in | held |
| A54 | the message says whether `TF_VAR_do_token` is set | instruction; no reader of it in the driver today | held |
| A55 | confirm the order in the documentation | instruction | held |
| A56 | three functions taken out by their first lines | `data-raw/recompute_parity.sh:73` to 75 | held |
| A57 | an open request on the accounts behind the two credentials | the infrastructure repository's open request, by its text | held |
| A58 | not in this batch | no member or closing condition names it | held |
| A59 | four tests failed on a busy machine, passed alone | #732 | held |
| A60 | which lines was not recorded | #732: "was not read" | held |
| A61 | three things rest on the clock | the whole test file read: the signal wait, the holds, the caps; no fourth | held |
| A62 | 100 tries 0.1 s apart, then sent anyway | `test-recompute_parity.R`, the `seq 1 100` loop, whose end is followed by `kill` whatever it found | held |
| A63 | holds of 1 or 2 s | the `sleep 2` of the three slow stubs, and `"1"` written into `slow` | held |
| A64 | two caps, 18 and 20 s | the two `expect_lt(r$secs, ...)` | held |
| A65 | move 55 settled the same fault by waits with a deadline | `test-study_area_legs.R`, `wait_for()` and the stub's own wait, 40 s each; #707 closed by PR #729 | held |
| A66 | the proof, and the mutant switch | `test-recompute_parity.R`: `Sys.getenv("LNK_TEST_PARITY", ...)` | held |
| A67 | no load proof or suite on move 17's machine during a gate or run | instruction | held |
| A68 | live tests use the same database; minutes set the packing | live tests connect to the local database; move 17's plan: `build_minutes_append.R` after each run, later runs packed on the minutes | held |
| A69 | another machine, or between runs | instruction | held |
| A70 | runs start from its branch and take nothing from `main` | its plan, Phase 1; its `launch.sh` runs the driver of its own tree | held |
| A71 | merging #731 lets the token move; that branch reads the old place | the waiting request's list; the branch's driver, 1454 | held |
| A72 | the change waits for the last cloud launch, or the branch carries #731 | #731's note and the waiting request say the same; only the pre-run check reads the file, before the launch | held |
| A73 | label | — | no claim |
| A74 | no gate | nothing in the batch asks the owner | held |
| A75 | closing condition | #731 has four proposals; (3) and #732's deadline can each be met on the Touches line | held |
| A76 | label | — | no claim |
| A77 | #731, #732 | both open | held |
| A78 | heading number | — | no claim |
| A79 | heading | — | no claim |
| A80 | carried by move 56, #736 | `planning/backlog.md:465` | held |
| A81 | Touches for batch 79 | every edit named is in one of the three | held |
| A82 | work listed as owed that is done; measurements older than the alias rule | `observation_breaks.md:205`; its tables are of October builds, and 0.84.0 is #470, closed 2026-11-17 | held |
| A83 | flagged on age, 2026-10-31; #723 takes it in whole | the file's header; #723 | held |
| A84 | lead-in | — | no claim |
| A85 | header and section name #398 and #400; closed 2026-11-17 | `known_suspected_km.md:3` and its "What will move these numbers"; GitHub | held |
| A86 | "the next provincial run" | `known_suspected_km.md:151` | held |
| A87 | the export column still to build; #423 added it | its "Not done, and not filed"; `R/lnk_scenario_export.R`, the `access` column; #423 closed | held |
| A88 | the files to read against | each exists; §2c points on to §7, "The record rule" | held |
| A89 | the October measurements stay | instruction | held |
| A90 | nothing is built again | instruction; nothing in #723 asks for a build | held |
| A91 | each file says the version its tables were built at | can be met: the run records give 0.69.1, 0.71.1 and 0.72.0 | held |
| A92 | move 17's `default` run is about to be one | its plan, Phase 2, launch open | held |
| A93 | the README's rows | `research/README.md:23`, 27: the second says "what will move them" | held |
| A94 | label | — | no claim |
| A95 | no gate | nothing in the batch asks the owner | held |
| A96 | closing condition | each item of #723's list can be met on the Touches line | held |
| A97 | label | — | no claim |
| A98 | #723 | open | held |
| A99 | #203 | open | held |
| A100 | re-models every persist schema and changes the export key | the first half held. The export's key is `(blue_line_key, downstream_route_measure, upstream_route_measure)` and no exported table carries `id_segment`: see the finding | false |
| A101 | fresh's half done in v0.64.0, 2026-12-24 | fresh's release, published that day | held |
| A102 | numbers per group; matches on the parent line and both measures | fresh's `NEWS.md`, 0.64.0; what is left follows | held |
| A103 | the pin passed it on 2026-12-31, no output moved | PR #733 merged that day; `NEWS.md:1` to 4 | held |
| A104 | one live join; a new build of every schema; read again after move 17 | as A8; #203's own note says the same | held |
| A105 | #735 | open | held |
| A106 | eleven calls, and the table | `presence_literature_590/README.md`: 11 cells; #735 | held |
| A107 | split from #725, waits for the book | #735; #725 points to it | held |
| A108 | #730 | closed | held |
| A109 | closed 2026-12-31 by PR #733, 0.129.3 | GitHub; `NEWS.md` | held |
| A110 | fresh v0.68.1, crate v0.29.0, before move 17's runs, no output moved | `NEWS.md:3`; `DESCRIPTION:44`, 45 | held |
| A111 | #717 | closed | held |
| A112 | closed 2026-12-31 by PR #728, 0.129.0 | GitHub; `NEWS.md:16` | held |
| A113 | no upper limit in `default` and `default_tuned` | `NEWS.md:18` | held |
| A114 | what #723 gives when done | matches batch 79's closing condition | held |
| A115 | both keep naming finished work as to come | as A36 | held |
| A116 | flagged on age | the research check run again | held |
| A117 | 2026-10-30; more than 60 days at 2026-12-30; 2,080 words | the check run on the file at 4ad4bb03 with that day as today: 2,080 words, flagged | held |
| A118 | read at 4ad4bb03 | the commit is of 2026-12-30 | held |
| A119 | "Owed" on the next provincial run | the file at 4ad4bb03, "Owed", first bullet; still there | held |
| A120 | built again 2026-11-03, link 0.78.2 | `research/access_columns.md:173`; `research/study_area_run.md:86` | held |
| A121 | label | — | no claim |
| A122 | "Owed" listed four as open | the file at 4ad4bb03: none of #398, #400, #402, #403 marked done | held |
| A123 | all four marked done since 2026-12-30 | the file now; commits 55e965cd and 4747504c | held |
| A124 | aliases count since 0.84.0; a date can keep a record out | `lnk_observation_records.R`, `date_min` under `lift_floor`, which `default` sets (`config.yaml:183`); `lnk_pipeline_break.R`, the top per model species | held |
| A125 | the file states the alias rule, not the date | its cutthroat paragraph, from 55e965cd; no sentence on a record's date in it. Round 2's fix, holds | held |
| A126 | what to read it against | both files and §2c exist | held |
| A127 | the second file, flagged too | the research check | held |
| A128 | 2026-10-31 | its header | held |
| A129 | lead-in | — | no claim |
| A130 | header and section on #398 and #400 | as A85 | held |
| A131 | both closed 2026-11-17 | GitHub | held |
| A132 | "the next provincial run" | `known_suspected_km.md:151` | held |
| A133 | name a build by date and version | instruction; batch 79 says the same | held |
| A134 | the access column still to build | as A87 | held |
| A135 | #423 added it | as A87 | held |
| A136 | what to read it against | the three files exist; batch 79's list is the union of the two | held |
| A137 | the token's file can change once it lands | the waiting request | held |
| A138 | it waits for move 17's last cloud launch, or its branch | as A71 and A72; the same order in all three places | held |
| A139 | eleven salmon and steelhead calls | the README's table: CH, CM and ST, eleven cells | held |
| A140 | `default` models them or leaves them out | the same table: one added, ten kept absent | held |
| A141 | #725's other steps do not need the book | #725's six boxes | held |
| A142 | the record of the eleven calls | the README: "provisional until McPhail (2007) is read" | held |
| A143 | a cell is a row in the presence overlay | the README: `decide.py` writes the calls into the overlay | held |
| A144 | two things to decide | #725's revision of 2026-12-31 has the same box | held |
| A145 | neither built nor read | `research/species_presence.md:92`: the download "not read"; no such table in `inst/extdata` | held |
| A146 | not held on 2026-12-13 | the README, "Sources held" | held |
| A147 | the owner would have to get it | no store holds it, by the same record | held |
| A148 | related issues | both exist | held |

Copies compared: `planning/backlog.md` with #203, #723, #731, #735 and #736. Each line of batches 78 and 79 is in #736's body. The order on where the token is kept reads the same in batch 78, #731 and the waiting request. `backlog_edits.py`, run on a copy of `origin/main`'s file with its two stand-in numbers replaced, gives `planning/backlog.md` byte for byte.

Earlier rounds' changes in this set: batch 79's clause on #723 (A83) and #723's third bullet (A124, A125) hold.

Private text: the set was read for host names, addresses, ports, home paths, credentials and links to private repositories. None found.

148 of 148 sentences read, 2 false
