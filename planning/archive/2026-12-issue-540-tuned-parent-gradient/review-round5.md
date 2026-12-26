# Code-check round 5 (#540): enumeration of what changed since ec033c70

## Checklist read

- `code-check.md`: `## Mechanisms`, the prose of every H3, table rows skipped. The other H3s ("Rules that stand alone", "Security", "Spreadsheets and PDFs") as index lines only.
- `code-check-shell.md`, headings read: "A second `trap … EXIT` replaces the first", "`wait` with no argument…", "Two bash 3.2 traps under `set -u`", "On this Mac `stat` and `date` are GNU…", "`aws s3 cp` cannot tell a missing key from a missing bucket", "An S3 multipart ETag…", "`a && b || c`…", "A failed `cd`…", "`grep -c`…" (9; the others as index lines).
- `code-check-r.md`, headings read: "A database driver's value is not a base R type…" (most of it). Eight more were extracted but not read through, and the rest were index lines.
- `code-check-python.md`, `code-check-spatial.md`: index lines only.

Index, diff and changed files read from file.


## Enumeration

Total: **124** items (a sentence each, or a table row or a run of sentences on one fact where the row says so), taken from every added line of the ten texts named in the brief. Four hold a false part (findings 1 to 4); every other one is right. `README.md`, `run.sh`, `publish.sh` and `check_export.R` are those in `data-raw/logs/tuned_parent_540/`. "DB" is a read-only query; "manifest" the published local root's, byte-equal to the bucket's at the readback.

| # | where | claim | source | verdict |
|---:|---|---|---|---|
| 1 | CLAUDE.md:20 | heading: tuned thresholds on the parent gradient, four groups | builds.csv | right |
| 2 | CLAUDE.md:22 | extends, schema, reads each segment's `default_minimal_mad` parent's gradient, four tokens; no vocabulary row, no other `config_hash` | config.yaml, builds.csv; vocabulary.csv equal to v0.116.0's; the only change under `inst/` is the new bundle | right |
| 3 | CLAUDE.md:22 | built for the four, run id, published beside `default` at the address | builds.csv, publish.log, manifest | right |
| 4 | CLAUDE.md:22 | segments and access equal; over the four rearing up to 2.7 % (CO), in one group by more (BULK SK, 40 to 47 km) | habitat.csv: +2.74 % pooled; 40.167 to 47.202; the only group above 2.74 % is BULK (SK +17.5, CO +4.0) | right |
| 5 | CLAUDE.md:22 | mechanics, write-up, evidence pointers | files exist | right |
| 6 | CLAUDE.md:24 | Owed: hand-off, issue drafted, pre-run gate because `inst/extdata/` changed, what to drop | git diff; three persist schemas and `zz540_minimal` exist | right (the draft issue is not in the repo) |
| 7 | CLAUDE.md:27 | four pairs would let in up to 175 km ST and 106 CH rearing on these groups | near_river.csv 174.965, 105.816 | right |
| 8 | CLAUDE.md:27 | #462's 0 km was `default`'s one pair | grad_parent_463/README.md | right |
| 9 | CLAUDE.md:28 | ANALYZE and `random_page_cost=4` first; 2 s a query, one per species and group, against over 31 min | findings.md (1.1 to 2.2 s, 27 of 27); `lnk_scenario_export()` loop; steps.tsv gap | right |
| 10 | CLAUDE.md:28 | `default` does not fill, so not affected | `.lnk_discharge_sql(fill = FALSE)` is a plain join | right |
| 11 | CLAUDE.md:28 | an autoanalyzed table can miss the last group written | ZYMO is the last `log` row; it holds 23,859 segments | right |
| 12 | CLAUDE.md:29 | an export clears `version_id` on every part and the dependency map; PUBLISH writes it again | `.lnk_manifest_previous()`, `_groups()`, `.lnk_export_dependencies()`; habitat_publish.R:364-381 | right |
| 13 | CLAUDE.md:29 | PUBLISH re-uploads every config's segment parts | habitat_publish.R `m$parts`; publish.log 161 parts | right |
| 14 | CLAUDE.md:29 | "so compare manifests on `md5`" | seeded against published manifest | **false for the dependency map**: finding 3 |
| 15 | CLAUDE.md:30 | "The live root was exported 2026-12-25 by link 0.115.3" (241 groups of `default`, `acc-v10`) | published manifest | **false**: finding 1 |
| 16 | CLAUDE.md:30 | the statements below that name a 2026-11-14 export describe an earlier one | round 4's evidence; CLAUDE.md:193, 242, 476 | right |
| 17 | CLAUDE.md:31 | a column change stops the scheduled publish of `default` until this config is exported again or removed | `.lnk_manifest_previous()` stops on kept parts under another contract | right |
| 18 | NEWS.md:1 | heading "(development version)" | accepted | right |
| 19 | NEWS.md:3 | draws the tuned thresholds on the slope they were tuned on; `default_tuned` on the `default_minimal_mad` segment's gradient | config.yaml | right |
| 20 | NEWS.md:3 | no other bundle's tokens or `config_hash` move, no vocabulary row | as above | right |
| 21 | NEWS.md:4 | built for the four, published beside `default` in the private export | publish.log | right |
| 22 | NEWS.md:4 | segments and access equal; over the four together up to 2.7 % (coho) | habitat.csv | right |
| 23 | NEWS.md:5 | near-river distances stay each segment's own; up to 175 km more steelhead rearing over the four | near_river.csv | right |
| 24 | NEWS.md:6 | streams_parent.R accepts `cut-min` successors, refused since 0.93.0; refuses more than one `cut` token per schema | diff; vocabulary.csv (`cut-min-2` introduced 0.93.0) | right |
| 25 | NEWS.md:6 | barriers_seed.R seeds a bundle differing only in where it reads its gradient | diff | right |
| 26 | NEWS.md:7 | pointers | files exist | right |
| 27 | RUNBOOK.md:1342 | "That was `default`'s one pair", after "on the four proof groups" | grad_parent_463/README.md | right |
| 28 | RUNBOOK.md:1342-1345 | carries four, on more lines; 175, 106, 91, 36 km on the named groups | near_river.csv 174.965, 105.816, 91.337, 35.939; rules.yaml | right |
| 29 | RUNBOOK.md:1345-1348 | to measure another bundle, `--keep-working`: a build persists only its own pairs and drops `mad_m3s` | no `mad_m3s` column in any of the three persist schemas (DB); driver flag exists | right |
| 30 | RUNBOOK.md:1357-1359 | passes the same checks against `default_tuned`; over the four up to 2.7 % (CO) | verdict.csv, habitat.csv | right |
| 31 | research/README.md:24 | index row: parent gradient under `default` (#463) and the tuned thresholds (#540) | minimal_network.md | right |
| 32 | research/minimal_network.md:3 | verified date, issues, produced by run.sh and proof.R at `ec033c70`, fresh 0.62.0, status | builds.csv; verdict.csv | right for the builds (proof.R itself ran at `7883d99d`, same `R/` and `inst/`) |
| 33 | research/minimal_network.md:92 | costs nothing under `default`'s one pair; it does under `default_tuned`'s four (below) | near_river.csv | right |
| 34 | research/minimal_network.md:104 | segments and access kept, habitat moves only where the gradient reaches; near-river is where the build still departs | verdict.csv, habitat_classes.csv | right |
| 35 | research/minimal_network.md:104 | parents from `default_minimal_mad`, the minimal network on the same discharge | config.yaml, `q-wet-fill` on both | right |
| 36 | research/minimal_network.md:106 | over the four: CO 2.7, SK 2.2, GR 1.8, CH 1.4, ST 1.2, BT and RB 0.2, KO unchanged | habitat.csv 2.74, 2.20, 1.76, 1.38, 1.16, 0.20, 0.15, 0 | right |
| 37 | research/minimal_network.md:106 | spawning under 0.3 % except GR −1.0, SK +1.5, KO 41 to 45 km | habitat.csv; largest other is BT −0.29. "Over the four" stands in the bullet's lead | right |
| 38 | research/minimal_network.md:106 | by group more: BULK SK 40 to 47 km | habitat.csv | right |
| 39 | research/minimal_network.md:106 | gradient changed on 11,646 of 64,510 km | gradient.csv 11,645.676 of 64,510.128 | right |
| 40 | research/minimal_network.md:107 | 3,159 / 585 / none | habitat_classes.csv; sum 3,744 equals habitat.csv `n_diff` | right |
| 41 | research/minimal_network.md:108 | 175, 106, 91, 36 km, an upper bound before connectivity | near_river.csv; bound tested (below) | right |
| 42 | research/minimal_network.md:108 | shorter segments, a distance of their own | definition | right |
| 43 | README.md:1,3 | title and question (two sentences) | proof.R | right |
| 44 | README.md:5 | segments and every access column equal; every difference explained | segments.csv, access.csv (0 in every column), habitat_classes.csv | right |
| 45 | README.md:5 | over the four: rearing rises for most, 2.7 % at most; spawning under 0.3 % but GR, KO, SK; BULK sockeye 40 to 47 km | habitat.csv: 7 of 8 rearing species rise | right |
| 46 | README.md:5 | 175 km ST and 106 km CH rearing | near_river.csv | right |
| 47 | README.md:5 | published at the address (private), config name | publish.log | right |
| 48 | README.md:9 | one clean commit, fresh 0.62.0, one host, one step at a time, after a reload | builds.csv (12 clean), steps.tsv, manifest `exported_by` `ec033c70` | right |
| 49 | README.md:13-17 | runs table, `minimal`: four, run_uid, 36 | steps.tsv, phases | right |
| 50 | README.md:13-17 | runs table, `tuned`: 49 = the four, below, line rule; run_uid; 255 | 11 in the closure and 38 in line_added.tsv | right |
| 51 | README.md:13-17 | runs table, `parents`: built then verified, under 1 | steps.tsv 12 s | right |
| 52 | README.md:13-17 | runs table, `seed`: 27, 7 min | DB, steps.tsv | right |
| 53 | README.md:13-17 | runs table, `parent`: four, run_uid, 38 | steps.tsv | right |
| 54 | README.md:19 | verify passes for each run | verify/ | right |
| 55 | README.md:19 | the four pass their check in both schemas | recomputes.csv, no override in 8 | right |
| 56 | README.md:19 | overridden for the four in the minimal run and 21 line-rule groups | verify/; all 21 are in line_added.tsv, none in the closure | right |
| 57 | README.md:20 | the driver's own logs | present for all three stamps | right |
| 58 | README.md:21 | launched with `--pretest-note`; not provincial; a failed group costs itself | run.sh `drive()` | right |
| 59 | README.md:25 | proof.R passed every check | verdict.csv | right |
| 60 | README.md:29-33 | results table, 12 builds, 8 recomputes | builds.csv, recomputes.csv | right |
| 61 | README.md:29-33 | results table, segment counts | segments.csv | right |
| 62 | README.md:29-33 | results table, gradient, 11,646 of 64,510 km | gradient.csv | right |
| 63 | README.md:29-33 | results table, access 0 | access.csv | right |
| 64 | README.md:29-33 | results table, 3,159 / 585 / 0 | habitat_classes.csv | right |
| 65 | README.md:35 | over the four, per group in habitat.csv; km of the flags, so lake connection lines are in | proof.R sums the flag | right |
| 66 | README.md:39-48 | habitat table, BT | recomputed from habitat.csv, every cell | right |
| 67 | README.md:39-48 | habitat table, CH | recomputed from habitat.csv, every cell | right |
| 68 | README.md:39-48 | habitat table, CM | recomputed from habitat.csv, every cell | right |
| 69 | README.md:39-48 | habitat table, CO | recomputed from habitat.csv, every cell | right |
| 70 | README.md:39-48 | habitat table, GR | recomputed from habitat.csv, every cell | right |
| 71 | README.md:39-48 | habitat table, KO | recomputed from habitat.csv, every cell | right |
| 72 | README.md:39-48 | habitat table, PK | recomputed from habitat.csv, every cell | right |
| 73 | README.md:39-48 | habitat table, RB | recomputed from habitat.csv, every cell | right |
| 74 | README.md:39-48 | habitat table, SK | recomputed from habitat.csv, every cell | right |
| 75 | README.md:39-48 | habitat table, ST | recomputed from habitat.csv, every cell | right |
| 76 | README.md:50 | GR in PINE only | habitat.csv | right |
| 77 | README.md:54 | counts a segment under the discharge minimum where a large river is near, for four species and stages | thresholds csv: BT spawn, CH, CO, ST rear | right |
| 78 | README.md:54 | measured on the full network, not the parent's | proof.R, `streams_near_river` | right |
| 79 | README.md:54 | population: accessible, fails the discharge minimum, passes the gradient maximum; let in and dropped | proof.R | right (also only on the lines each pair's rules read, which the script header says) |
| 80 | README.md:54 | an upper bound: connectivity could still drop | my query, below | right |
| 81 | README.md:58-61 | near-river table, ST 1 m³/s 250 m 175.0 / 0 | near_river.csv | right |
| 82 | README.md:58-61 | near-river table, CH 3 m³/s 1,000 m 105.8 / 1.1 | near_river.csv | right |
| 83 | README.md:58-61 | near-river table, BT 1 m³/s 500 m 91.3 / 0 | near_river.csv | right |
| 84 | README.md:58-61 | near-river table, CO 3 m³/s 2,000 m 35.9 / 0 | near_river.csv | right |
| 85 | README.md:63 | "Under `default`, with one pair on through-wetland lines, the same measurement gave 0 km" | grad_parent_463/README.md | **false as worded**: finding 2 |
| 86 | README.md:63 | a tuning that scored the pairs on the minimal network reads up to that much more habitat | as the bound | right |
| 87 | README.md:67 | publish.sh copied, exported, published | publish.log | right |
| 88 | README.md:67 | passed first: rows equal both ways, the map's pairs, every `default` entry's content unchanged | export_check.csv; seeded against published: 140 + 482 entries and 2,273 files equal; 2,211 pairs | right |
| 89 | README.md:67 | widened after the publish, 21 of 28 columns, all but the seven ratios, and every column of the eight barrier parts | part read with duckdb, table below; export_barriers.csv | right |
| 90 | README.md:67 | fails on four altered manifests | altered_manifests.txt | right |
| 91 | README.md:67 | 2,974 entries hold their md5 | readback.log; 161 + 490 + 2,322 + 1 | right |
| 92 | README.md:67 | `default`'s 140 parts uploaded again, version ids moved | 0 of 140 ids kept; its 482 per-group ids all kept | right |
| 93 | README.md:71 | stalled twice | steps.tsv gap 00:19 to 00:51, then rc 1; findings.md | right |
| 94 | README.md:71 | joins the filled discharge inline; can be looked up once per segment, scanning the whole table | `.lnk_export_rows()`; findings.md | right |
| 95 | README.md:71 | BBAR 31 min | steps.tsv gap, findings.md | right |
| 96 | README.md:71 | ZYMO at a 10 min bound with `enable_nestloop=off`; 23,859 segments read as 1 | DB 23,859; findings.md | right |
| 97 | README.md:71 | about 2 s a query, one per species and group, 165 for 27 groups | DB `log.species`: 165 over 27, 3 to 9 each | right |
| 98 | README.md:71 | only a bundle with `discharge_fill: true` | `.lnk_discharge_sql()` | right |
| 99 | README.md:72 | what check_export.R first refused, three things | the script's diff from 56c121c8 to 6c9c4b0e shows all three fixed | right |
| 100 | README.md:76 | read only cuts and gradients of the minimal build | verify/ override note | right |
| 101 | README.md:77 | cannot feed a one-group run | 8 per-group parts, four groups | right |
| 102 | README.md:78 | `acc-v10` against `acc-v11`, differing by coho in NAZR | manifest tokens; v0.116.0 NEWS | right |
| 103 | README.md:79 | one run of each, one host | builds.csv | right |
| 104 | run.sh:79 | the export joins inline; the planner can look it up once per segment, "scanning the national table" (BBAR 31 min) | `discharge.fwa_v1_segment_monthly` | right but for "national": finding 4 |
| 105 | run.sh:81 | two things avoid it: fresh statistics, dearer lookups | findings.md | right |
| 106 | run.sh:82-83 | about 2 s in all 27 groups (one per species and group) | findings.md, one timed per group; the step's 7 min for 165 agrees | right |
| 107 | run.sh:83 | the plan moves, the rows do not; the bound makes a stall fail | findings.md (digests equal in 26); `statement_timeout` | right |
| 108 | publish.sh:2-5 | adds the config to the live export; usage | code | right |
| 109 | publish.sh:6 | `seed` copies the live root, every config | `aws s3 sync --delete` | right |
| 110 | publish.sh:7-8 | `build`, `check` | code | right |
| 111 | publish.sh:9-10 | `publish` refuses unless the live manifest is the seeded one | code | right |
| 112 | publish.sh:11 | `readback` | code | right |
| 113 | publish.sh:12 | PUBLISH puts every segment part again with the same bytes | publish.log, md5s | right |
| 114 | publish.sh:24 | a verdict is of one root; whatever changes or rechecks it drops the verdict first | stubbed run, below | right |
| 115 | publish.sh:33 | what run.sh's seed step needs, for the same query | same two settings | right |
| 116 | publish.sh:42 | the build rewrote the map, so the live one is read again | code; the two maps' md5s differ | right |
| 117 | publish.sh:57 | a single PUT's ETag is the md5 | readback matched 2,974 | right |
| 118 | check_export.R:2-3 | parts equal what the database holds; nothing of another config changed | export_check.csv, export_barriers.csv, manifests | right |
| 119 | check_export.R:8-9 | compared without `version_id`, cleared on every part and the map | as CLAUDE.md:29 | right |
| 120 | check_export.R:9-10 | compared in the groups the log says it modelled; those pairs must be the exported ones | code | right |
| 121 | check_export.R:12-15 | loads by `lnk_db_load()` (md5), both ways; discharge from the kept working streams, no persisted table holds it, one value per FWA segment | information_schema; the unique index on (group, line) would fail on two values | right |
| 122 | check_export.R:15-17 | 21 of 28, all but the seven ratios, computed from them and the logged thresholds | `.lnk_export_rows()` | right |
| 123 | check_export.R:17-19 | barrier parts on every column; files written; exit 1 on any difference | code | right |
| 124 | check_export.R:33,71,126 | section comments | code | right |

### Copies elsewhere of what those sentences changed

| copy | agrees? |
|---|---|
| `planning/active/task_plan.md`, Phase 5: "the parts load back equal to the database" | yes, since the check covers 21 columns and the barrier parts |
| `planning/active/progress.md`: 21 columns and the barrier parts; 2,974; four altered manifests | yes |
| `planning/active/findings.md:61`: live root exported 2026-12-25 by 0.115.3 | true when written, before the publish; CLAUDE.md:30 repeats it after (finding 1) |
| `planning/active/findings.md`, Errors: 27 of 27 groups in 1.1 to 2.2 s; "31 of 193 queries" | yes, reading it as one query per group; 193 is the 165 of the 27 groups plus the four's 28 |
| `planning/active/findings.md`, Errors: "the national wet table" | same wrong word as finding 4 |
| RUNBOOK §2, §6b, §7, §8c and the bundle's README and config.yaml | yes; none restates a figure besides RUNBOOK.md:1342-1359 |
| `planning/active/review-round4.md` | quotes earlier wordings (accepted) |

### The 28 segment columns against `check_export.R`

Read from a published part: 28 columns, plus the path keys `config` and `species`.

| columns | compared with | n |
|---|---|---:|
| `watershed_group_code`, `blue_line_key`, `downstream_route_measure`, `upstream_route_measure`, `length_metre`, `gradient`, `linear_feature_id`, `stream_order`, `edge_type`, `channel_width`, `channel_width_source` | `streams` | 11 |
| `accessible`, `spawning`, `rearing`, `lake_rearing`, `wetland_rearing` | `streams_habitat_<sp>` | 5 |
| `access`, `has_barriers_dnstr` | `streams_access` | 2 |
| `mapping_code_barrier` | `streams_mapping_code` | 1 |
| `mad_m3s`, `mad_m3s_source` | the kept minimal build's working streams | 2 |
| `accessible_ratio_gradient`; `spawning_ratio_` and `rearing_ratio_` `cw`, `mad`, `gradient` | not compared | 7 |

21 and 7, so the README is right. `.lnk_export_rows()` divides `gradient`, `channel_width` and `mad_m3s` by the logged thresholds to get the seven. The barrier parts hold 13 and 4 columns, the same as the tables', and all are compared.

**The discharge reference.** No table of the three persist schemas has a `mad_m3s` column. Every segment of the four groups finds its line in the kept tables (42,534; 28,868; 46,777; 81,010), and 176 of them have no value there (1,168 rows once counted per species), so the export's 1,168 NULL rows are NULL on both sides because the line has none, not because the join missed.

**Vacuous passes.** None found.

| case | what happens |
|---|---|
| no parts loaded, or a group and species missing | `setequal()` on (group, species), and `n_db == 0`, both fail |
| NULL on one side only | `EXCEPT ALL` counts it |
| no barrier entries | `nrow(NULL) != 8` is zero-length, so `\|\|` stops the script with no verdict |
| a barrier part missing | the count is not 8 |
| empty `barriers` | fails; an empty `barrier_overrides` may pass, which is legitimate (all four hold rows here) |
| a condition that is NA or empty | `bad()` takes anything but `FALSE` as a failure |

**The verdict file.** publish.sh run on stubbed `aws`, `psql` and `Rscript`, each case starting from an old `pass`: `seed` failing, `build` failing in `psql`, `build` failing in `Rscript`, `check` failing in `aws`, and a good `seed` with no build all leave no verdict, and `publish` then refuses. A good `build` leaves `pass`, and `publish` goes on. Round 4's finding 1 is closed.

**The upper bound.** For ST, CH and CO in BULK, MORR and SETN (PINE has none of the three) I rebuilt the let-in set from the database (the same km as `near_river.csv`) and clustered it with the segments that pass their own tests and are not rearing. No such segment touches rearing habitat through a let-in one, so connectivity adds nothing by contact and the bound holds. BT spawning was not tested.

## Findings

The first three are the mechanism earlier rounds named: a sentence that drops the population it was measured over. No code finding.

- **[severity: bug]** CLAUDE.md:30 — "The live root was exported 2026-12-25 by link 0.115.3" is false since the publish the same block records. The published manifest reads `built` 2026-12-26T01:57:51Z and `link_version` 0.116.0; 2026-12-25T16:11:50Z and 0.115.3 are the `exported` and `exported_by` of its `default` entry alone. A session that checks the root against this line would conclude that somebody had replaced it. Say "`default` in the live root was exported …". The bullet is one round 4 reworded (its second half), and round 4 passed this half.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** data-raw/logs/tuned_parent_540/README.md:63 — "Under `default`, with one pair on through-wetland lines, the same measurement gave 0 km (#462)" was not the same measurement. #462 ran on BULK, SETN, MORK and COTR, not on MORR or PINE; it tested channel width (a 15 m river, segments failing the rear width), not discharge; and it counted only segments not already rearing. In a README about four other groups, a reader takes 0 km as measured on them. RUNBOOK.md:1340 names "the four proof groups" and is right. Say "on BULK, SETN, MORK and COTR, by width". Not inside an earlier fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** CLAUDE.md:29 — "so compare manifests on `md5`" gives a false difference for one of the two things the sentence names. An export rewrites the dependency map, and here its md5 changed (`b6afcfe4…` to `39029959…`) while its 2,211 pairs did not, which is why `check_export.R` compares the pairs. The advice holds for kept parts (140 segment and 482 per-group entries equal). Say "compare parts on `md5` and the dependency map on its pairs". This sits inside round 4's fix, which added the map to the sentence.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** data-raw/logs/tuned_parent_540/run.sh:80 — "scanning the national table": the table is `discharge.fwa_v1_segment_monthly`, keyed on the Freshwater Atlas, which covers British Columbia. The README's "the whole discharge table" is right. One word, nothing depends on it; listed because the brief asks for every false statement. `planning/active/findings.md` has the same word. Not inside an earlier fix.
  - **Rule:** none
