# Code-check round 4 — branch 535-backlog-move-23-which-crossing-and-lift

## Checklist read

- code-check.md: read the prose (not the `|` rows) of every H3 under `## Mechanisms`. Read in full: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice". Read about the first 40 lines of each of: "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is". Not read: 25 of 39 H3s (the stand-alone rules, Security, Spreadsheets and PDFs). None of them names a tool or shape this diff uses.
- code-check-r.md: read "`stats::aggregate()` has three separate silent behaviours…", "Postgres row order is never fixed unless the query fixes it…", "`clusterApply()` returns `NULL` for no tasks, not an empty list", "Verify a float-formatting fix in its consumer, not through `as.numeric()`" (including its CSV paragraph), "`on.exit()` at a script's top level never fires", and "`system2(stdout = TRUE)` warns on a non-zero exit…". Not read: 128 of 134.
- code-check-spatial.md: read "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", and "A relation between FWA watershed codes is not a place". Not read: 96 of 99.
- code-check-shell.md: read "psql does not interpolate `:'var'` inside a dollar-quoted string, and `\quit N` exits 0" (the SQL files use neither). Not read: 75 of 76.

## Mechanism this round

The mechanism is the same one earlier rounds named, met through a partition. `records.R` and its province-wide context query sort each steelhead record into one bucket, in a fixed order: adult or spawning first, then no stage, then another stage. So the "no stage" bucket means "no stage, and not counted adult through its activity". The prose writes that bucket as "carry no stage" or "with no stage", which is a wider population: every stageless record. It differs by 511 records province-wide, by all 6 adult records under the 123 lifts, and by 3 records under the 21. The column name `no_stage` hides the narrower population.

Two other sentences have the same shape. The research text says the re-cut lines are where "a BT cut goes", but on half of them a cut was added. The text says the 2011 document reads "a bound" into the lower class, but that is true only of the upper bound of each middle class.

## Enumeration

Every sentence or cell the branch added that states a number, a count, a quantifier or a scope. I re-checked each one against the committed outputs, a read-only query, or the code. Rows that round 3 checked, and that have not changed since, were re-read against the same sources.

| file:line | claim | checked against | verdict |
|---|---|---|---|
| CLAUDE.md:22 | the salmon rule is CH, CM, CO, PK, SK, two records since 1990, 20 m, control applied; inherited by three bundles; acc-v9 with `next`; bcfishpass keeps acc-bcfp-6 | lift CSV row; vocabulary rows; new test in test-lnk_observation_records.R | holds |
| CLAUDE.md:22 | 241 groups at 0.99.0: lifts at 253 BT-blocking positions, 102 of which open 1,402 km | `split_rests_on.csv` (253); `subset_salmon/candidate_totals.csv` (102, 1401.945); `zz535.a_count2` = 253 | holds |
| CLAUDE.md:22 | six groups: 73 lifts; 1,073.10 km against 1,073.19 | `overrides_moved.csv` (2+8+14+6+16+27); `bt_accessible_km.csv`; `diff.log` | holds |
| CLAUDE.md:22 | no crossing rule file changed; the result is the protocol (MoE 2011, Table 2) | `git diff --stat`; `protocol.out` | holds |
| CLAUDE.md:24 | owed: fill `next`; pre-run gate; re-model to acc-v9; drop the scratch schemas and worktrees | plan items | holds |
| CLAUDE.md:27 | 963 added, 334 at a BT-blocking position, 123 open BT-present water | `run/candidate_totals.csv` | holds |
| CLAUDE.md:27 | #479's two ADMS lifts were 15 % and 20 % positions | `added_lifts.csv` ADMS: GRADIENT:1500 and GRADIENT:2000 | holds |
| CLAUDE.md:28 | SST and WST records "sit at rearing locations" | `bcfishobs.observations`: of 762 SST/WST records, 396 have stage Adult; about 50 carry a rearing activity | **wrong** (F4) |
| CLAUDE.md:28 | of 17,309 steelhead records, 1,586 adult or spawning, "11,346 carry no stage" | read-only query: 11,857 carry no stage (NULL, '' or 'Unknown'), and 511 of them are counted adult by activity | **wrong** (F1) |
| CLAUDE.md:29 | 800 pairs; 402 distinct steelhead records under the 123 | `added_lifts_records.csv` against `count2_lifts.csv` | holds |
| CLAUDE.md:30 | stored scores put each class bound in the higher class and need both 30 cm and 20 % for full embedment; "the 2011 text says otherwise on both"; 1,792 of 11,963 differ against 2 | `protocol.out` (numbers hold); `protocol.sql:9-13` puts the lower bounds (15 cm, 1 %, 1.0, 15 m) in the higher class, as the stored scores do | numbers hold; **bounds wording wrong** (F3) |
| CLAUDE.md:31 | `barrier_copies_386/build.R` matches only the pre-0.99.0 wording; `proof/build.R` matches both | barrier_copies_386/build.R:87; proof/build.R | holds |
| NEWS.md:4 | the rule's values; three bundles inherit it | lift CSV; test | holds |
| NEWS.md:4 | 1,626 km, 123 lifts, 20 groups; 102 rest on salmon and open 1,402 km | `candidate_totals.csv`; subset totals | holds |
| NEWS.md:4 | the 21 lifts stand on 28 steelhead records, 3 adult or spawning by stage or activity | `steelhead_records_distinct.csv`; recomputed from `added_lifts_records.csv` (28, 3) | holds |
| NEWS.md:5 | acc-v9 for the four bundles; bcfishpass keeps acc-bcfp-6 | test-lnk_vocabulary.R; round 3's resolve | holds |
| NEWS.md:6 | all but 2 of 11,963 match, read as the province applies the table | `protocol.out` | holds |
| RUNBOOK.md:760-762, 1729 | default declares BT `salmon`; three bundles inherit; bcfishpass declares none | config.yaml `files:`; test | holds |
| barrier_rules_535/README.md:3-5 | m4, 2026-11-30, 19,905 rows, md5 23b82a50… | `province.out` §0 | holds |
| barrier_rules_535/README.md:12-13 | reproduces the planning probe on every number | round 3 (findings.md) | holds |
| barrier_rules_535/README.md:17-18 | 12,948 of 12,949; one UNKNOWN scores 34 | `province.out` §2 | holds |
| barrier_rules_535/README.md:19-22 | 1,792 of 11,963, at a bound or on embedment; 2 under the stored reading | `protocol.out` component tables (all bound cases are upper bounds; embed 239+1) | holds |
| barrier_rules_535/README.md:23-28 | 9,429 of 11,997 leave, 41 join; added 41; score ≥ 20 1,667; the correction file takes 34 out and puts 243 in | `province.out` §5; read-only `\copy` of `user_pscis_barrier_status.csv` joined to the view (34 out, 243 in, 1,383 of 1,387 matched) | holds |
| province.sql:7-10 | the correction file takes 34 assessed crossings out and puts 243 in; it is not applied here | same query | holds |
| protocol.sql:4-14 | Table 2 values; classes; units in metres | `protocol.out` | holds |
| lift_rules_520/README.md:3-7 | the candidate's values; equal to steelhead's own rule | round 3 (ST row) | holds |
| lift_rules_520/README.md:9-13 | m4, 153f6154, fresh 0.57.0, obs version; 241 of 241; 69 to 125 s, median 85 | round 3 | holds |
| lift_rules_520/README.md:26-36 | ADMS 34/2, BULK 200/0; threshold 99 and 1; 7,245,091 twice; evidence ≥ 2; −0.09 % | `candidate_province.csv`, `candidate_totals.csv`, `validate_ADMS.csv` | holds |
| lift_rules_520/README.md:40-48 | 963 / 334 / 123 in 20; 1,626 km; per-group km; 13 groups under 42 km | `candidate_totals.csv`; `candidate_province.csv` | holds |
| lift_rules_520/README.md:52-54 | 102 → 1,402; +1 → 1,443; +20 → 1,626 | three totals files | holds |
| lift_rules_520/README.md:56-61 | 105; 22; 36 falls, 13 on two records, 12 on two salmon | round 3 (`count2_lifts.csv`) | holds |
| lift_rules_520/README.md:62-64 | 402 distinct: 6 adult or spawning, 336 another stage, "60 with no stage" | recomputed: 66 of 402 have no stage, and all 6 adults have no stage (adult by "Spawning location" or "Major spawning location" only) | **wrong** (F1) |
| lift_rules_520/README.md:65-66 | the 21 stand on 28 (3, 9, "16") | recomputed: 19 of 28 have no stage; all 3 adults have no stage | **wrong** (F1) |
| lift_rules_520/README.md:67-68 | per-lift columns count (lift, record) pairs | records.R | holds |
| lift_rules_520/README.md:68-69 | a run code names a run, not a stage, so it does not count as adult | records.R `adult_sql` | holds |
| lift_rules_520/README.md:69-70 | 1,586 of 17,309 adult or spawning; "11,346 carry no stage" | query: 11,857 have no stage | **wrong** (F1) |
| lift_rules_520/README.md:71-72 | 35 data-error exclusions, 20 naming rainbow or residents | `context_steelhead_exclusions.csv` | holds |
| lift_rules_520/README.md:74 | Shakan Creek, LNIC, 41 km | round 3 | holds |
| lift_rules_520/README.md:80-92 | proof groups; no lift opens water across a group boundary; ADMS and LNIC end on the post-condition; JERV retry 3.3 min | `zz535.a_region`: 0 of 19,640 rows cross a group (subset state); `build_after.log`:1240-1242 | holds |
| lift_rules_520/README.md:97-99 | 73 lifts, all evidence `salmon`, nothing lost, no other species' lifts move | `overrides_moved.csv`, `evidence_added.csv`, `diff.log` | holds |
| lift_rules_520/README.md:100-102 | 10 lines re-cut, no other species' accessible km moves on them; identical segments unchanged; BT access moves on 5,237 | `recut_lines.csv`; `diff.log` | holds |
| lift_rules_520/README.md:103-108 | per-group km; 1,073.10 against 1,073.19; one log row per hash | `bt_accessible_km.csv`; `diff.log` | holds |
| research/barrier_rules.md:3 | header: dates, issues, producers | log directories present | holds |
| research/barrier_rules.md:37 | until #535 none declared; ADMS 34 own, 3 salmon, 2 | lift_rules_236 record (unchanged) | holds |
| research/barrier_rules.md:39 | equal to steelhead's rule; bcfishpass counts salmon and steelhead, pooled, any date, no control | round 3 (findings.md:141) | holds |
| research/barrier_rules.md:41 | 963, of which 334 block BT; the rest are 15 % or 20 % positions; #479's two lifts are that kind | `added_lifts.csv` held_as | holds |
| research/barrier_rules.md:42 | 123; 1,626 km in 20 groups; LNIC 351 km, 310 above the four Clapperton falls; per-group km; within 0.1 % | `candidate_province.csv`; round 3's per-lift split (about 309.9) | holds |
| research/barrier_rules.md:43 | 102 → 1,402; +1 (41 km); +20 (183 km) | subset totals | holds |
| research/barrier_rules.md:43 | 402 distinct: 6 adult, 336 another stage, "60 unstaged"; province "11,346 carry no stage" | as F1 (66 of 402; 11,857 of 17,309) | **wrong** (F1) |
| research/barrier_rules.md:43 | 35 exclusions, 20 naming rainbow trout | context CSV | holds |
| research/barrier_rules.md:44 | 105 / 22 / 36 / 13 | round 3 | holds |
| research/barrier_rules.md:46 | adopted values; "on the count above", the 102 lifts and 1,402 km; differs from bcfishpass | lift CSV; subset totals | holds |
| research/barrier_rules.md:46 | adds 73 lifts, 1,073.10 km (estimate 1,073.19); identical segments: no other species' access, habitat or mapping code moves | proof CSVs; `diff.log` | holds |
| research/barrier_rules.md:46 | "on the 10 lines re-cut where a BT cut goes" | read-only segment counts per line, before against after: 5 lines gain a segment, 5 lose one | **wrong** (F2) |
| research/barrier_rules.md:46 | other species' habitat moves "by under 1 km a species" (CM spawning 1,027 → 761 m; ST and RB rearing 931 → 150 m) | `recut_habitat_other_species.csv`: under 1 km per flag holds; per species, ST and RB move 266 m spawning plus 781 m rearing, 1,047 m | **wrong as written per species** (F2) |
| research/barrier_rules.md:59 | Table 2 scores and classes | `protocol.sql` header | holds |
| research/barrier_rules.md:61 | 10,411 / 1,672 / 865; 86 remediated; one UNKNOWN 34; 5,320 open-bottom unscored and PASSABLE | `province.out` §1-2 | holds |
| research/barrier_rules.md:62 | the province's reading: bounds go to the higher class; all but 2 of 11,963 | `protocol.out` | holds |
| research/barrier_rules.md:62 | the text's reading: "a bound inclusive in the lower class"; 1,792, each at a bound or on embedment | `protocol.sql:9-13` (lower bounds are in the higher class under the text too); `protocol.out` (all bound differences are upper bounds) | count holds; **wording wrong** (F3) |
| research/barrier_rules.md:63 | 90 differ; 87 score 15 or more and are now PASSABLE | `province.out` §4 | holds |
| research/barrier_rules.md:65 | 11,997; 9,429 (7,772 and 1,657); 41; 41; 1,667 POTENTIAL; correction file 34 out, 243 in | `province.out` §5 (current POTENTIAL = 1,667, all scored 15-19); correction query | holds |
| research/barrier_rules.md:67 | fresh_default at 0.78.2: modelled crossings at 489,660 positions, PSCIS 10,121 | `fresh_default.barriers`: 489,670 rows, 489,660 metre-rounded positions; PSCIS 10,121 | holds |
| research/barrier_rules.md:69, 71, 73 | POTENTIAL as a status; field assessments split out; `*` and `barrier` only | round 3 | holds |
| vocabulary.csv acc-v9 | salmon count, floor and control; 253 positions; 102 open 1,402 km | as CLAUDE.md:22 | holds |
| vocabulary.csv acc-v8 | retired `next` | convention | holds |
| parameters_barrier_lifts.csv:2 | source cell (bcfishpass counts salmon and steelhead); notes 253 / 102 / 1,402 | round 3; subset totals | holds |
| config.yaml:201-205 | checksum of the lift CSV | `shasum -a 256` = fee1b340…, matches; the CSV is unchanged since 7835e8fa | holds |
| analyze.R:11-35 | three counts; S_before and S_after; kept segments; `--only` | code; `a_count2` = 253 in subset state | holds |
| analyze.R:63-65 | BT's access gradient 0.25, so 2500, 3000 and falls block | round 3 | holds |
| count.R:4-31 | candidate values; per-group steps; five tables copied; schema dropped | code | holds |
| records.R:4-19, 223-225 | what each block reads; a run code is not a stage, records "sit at rearing locations too" | code; SST/WST activity | holds ("too") |
| records.R:355-357 | per-lift columns count pairs | code | holds |
| proof/diff.R:7-21 | checks 1-5; re-cut lines are where a lift "removes a BT cut or exposes the BT barriers above it" | segment counts (5 lose, 5 gain) | holds |
| proof/build.R:1-20 | copied from barrier_copies_386 with one change | diff against barrier_copies_386/build.R:87 | holds |
| test-dictionaries.R:410-413 | default declares the lifts table; the loop checks every declaring bundle | code | holds |
| test-lnk_observation_records.R:360, 366, 368 | salmon only; no other species gains a rule; bcfishpass declares none | asserts | holds |
| test-lnk_vocabulary.R:115-116 | a branch's own `next` rows are counted | code | holds |

## Findings

- **[severity: bug]** CLAUDE.md:28; research/barrier_rules.md:43; data-raw/logs/lift_rules_520/README.md:64-65, 69-70 — The steelhead "no stage" counts are the records with no stage *and* not counted adult. They are not all the records with no stage.
  - **Where the narrower set comes from.** The context query in `records.R` (its CASE tests adult before unknown) and `st_distinct()` (records.R:179, `no_stage = stage_unknown & !adult_or_spawning`) both put a stageless record whose activity reads spawning or holding into the adult bucket first.
  - **Province-wide.** 11,857 of 17,309 steelhead records carry no stage, not 11,346. 511 of them are counted adult only through their activity: "Spawning location" (343 overall), "Major spawning location" (144), "Holding or staging location" (24).
  - **Under the 123 lifts.** 66 of the 402 distinct records carry no stage, not 60. All 6 "adult or spawning" records have no life stage; each is a "Spawning location" or "Major spawning location" record.
  - **Under the 21 lifts.** 19 of the 28 carry no stage, not 16; again all 3 adults have none.
  - **Why it matters.** The owner's reason for leaving steelhead out is that stage cannot be read. These sentences understate how often it is missing, and they hide that no record under these lifts is adult by its life stage.
  - **Fix.** Say "11,346 carry neither a stage nor a spawning or holding activity", or give 11,857 with the 511 overlap. Do the same for 60/66 and 16/19, and note that the 6 (and 3) are adult only by activity.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: bug]** research/barrier_rules.md:46 — "on the 10 lines re-cut where a BT cut goes" covers only half the lines. I counted segments per line in `fresh_535_before` and `fresh_535_after` (read-only).
  - **Five lines gain a segment:** COWN 354125635 (15 → 16), COWN 354135103 (7 → 8), JERV 360813421 (29 → 30), JERV 360886548 (21 → 22), SQAM 360723012 (7 → 8).
  - **Five lose one:** COWN 354154854, JERV 360881875, JERV 360884314, SQAM 360774073, SQAM 360875983.
  - `proof/diff.R`'s own header states the right scope: an added lift "removes a BT cut or exposes the BT barriers above it".
  - **The habitat clause.** "Their habitat moves by under 1 km a species" holds per flag but not per species. ST and RB each lose 266 m of spawning and 781 m of rearing (`recut_habitat_other_species.csv`), 1,047 m in all. Say "under 1 km a species and flag", or give the largest move.
  - **Rule:** none
- **[severity: bug]** CLAUDE.md:30; research/barrier_rules.md:62 — The text's reading of class bounds is misdescribed.
  - The repo's own transcription of Table 2 (`protocol.sql:9-13`: "< 15 = 0, 15-30 = 5, > 30 = 10"; "< 1 = 0, 1-3 = 5"; "< 1.0 = 0, 1.0-1.3 = 3"; "< 15 = 0, 15-30 = 3") puts each lower bound in the higher class. The stored scores do the same.
  - The text and the stored scores differ only on the upper bound of the middle class (30 cm, 3 %, 1.3, 30 m). `protocol.out` agrees: every bound difference is view 10 or 6 against recomputed 5 or 3.
  - **What is wrong.** research:62's "(a bound inclusive in the lower class …)" is wrong for the four lower bounds. CLAUDE.md:30's "the stored PSCIS scores read each class bound into the higher class … the 2011 text says otherwise on both" says the text disagrees on every bound.
  - **Fix.** Name the upper bound: "a value on the upper bound of the middle class (30 cm, 3 %, 1.3, 30 m)".
  - **Rule:** none
- **[severity: bug]** CLAUDE.md:28 — "A summer- or winter-run code (SST, WST) names a run, not a life stage: such records sit at rearing locations." Stated without a qualifier, this generalises from a few records.
  - Of the 762 SST/WST records in `bcfishobs.observations`, 396 carry life stage Adult. About 50 carry a rearing activity ("Rearing location", "Rearing (feeding or resting)" and the like).
  - `records.R:223-225` and the lift_rules_520 README say "too" or "so it does not count as adult", and those hold.
  - **Fix.** Write "some sit at rearing locations", or keep only the first clause.
  - **Rule:** none
- **[severity: fragile]** data-raw/logs/lift_rules_520/records.R:59, 101, 123, 141 (reads of `ZZ.a_count2`) — `records.R` reads `a_count2` in whatever state the last `analyze.R` call left it, and writes into `<out>/`.
  - `analyze.R --only=` narrows `a_count2` in place (analyze.R's `DELETE … WHERE NOT EXISTS a_only`). The current state is the 253-lift salmon subset, which `proof/diff.R` requires.
  - So re-running `Rscript records.R run` now, before a fresh `analyze.R run`, would silently overwrite these committed files with the subset's population and raise no error: `run/count2_lifts.csv`, `steelhead_records_distinct.csv`, `split_rests_on.csv`, `split_kind_count.csv` and `added_lifts_records.csv`.
  - The two consumers need opposite states, and neither checks which one it is reading.
  - **Fix.** A one-line refusal in `records.R`: `a_count2`'s count must equal `count(*) FROM a_added WHERE blocks_bt`.
  - **Rule:** code-check.md "A guard that fails toward pass"

Code otherwise: no bug found.
- In count.R, analyze.R, records.R, proof/build.R, proof/diff.R, the two SQL probes, the config and vocabulary rows, and the tests.
- `ev_cand` holds no duplicate (lift, record) rows: 8,149 rows, 8,149 distinct. So `n_salmon` in records.R counts distinct records.
- `a_count2` holds 253, and no `a_region` row crosses a group.
- The `aggregate()` formula calls read no NA columns.
- The lift CSV's checksum matches the file, and the CSV is unchanged since the 7,178-pass test run.
- Two style notes, not findings: research/barrier_rules.md:46 has a comma where a full stop belongs ("(the estimate: 1,073.19), On every …"). `count.R` builds its candidate by `rbind`ing onto any lift file the code dir already declares, so run against a tree where `default` declares `salmon` it would stop on a duplicate rule. That failure is loud, and the README pins the code dir to `153f6154`.

index, diff and changed files read from file
