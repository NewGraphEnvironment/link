# Code-check round 3 (#644)

## Checklist read

- code-check-python.md: in full (index entries; no Python in the diff).
- code-check.md: the prose of the fourteen H3s under `## Mechanisms` as the index states them (A guard that fails toward pass; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A wrapper's exit is not the work; One fact derived twice; Written data outlives the fix; and the rest by heading). Stand-alone rules: "Documentation Staleness" only. About 30 others not read: none names a tool or shape this diff uses.
- code-check-r.md: by heading, as the index states them: "`trace(exit =)` also fires when the function raises"; "`on.exit()` at a script's top level never fires"; "A `data-raw/` script must load the source tree"; "Postgres row order is never fixed unless the query fixes it"; "`sort()` and `order()` collate by `LC_COLLATE`"; "`system2(stdout = TRUE)` warns on a non-zero exit"; "Rscript reads a script as it runs". About 150 not read.
- code-check-shell.md: by heading: "Quoting"; "Two bash 3.2 traps under `set -u`"; "A `local` statement cannot read a variable it is assigning in the same statement"; "On this Mac `stat` and `date` are GNU". About 85 not read.
- code-check-spatial.md: no section read; the SQL reads FWA polygons by `watershed_group_code` and `area_ha` only. About 110 not read.

One process note: to check the link-suite counts I ran `Rscript -e` reading the two `link_suite_*.csv` files (no database, a second of CPU). No other R, test or SQL was run.

## Findings

- **[severity: fragile]** data-raw/logs/kokanee_connect_636/README.md:23 — "The rest, T − S = 6.0 min, is near #553's 4.8 min for KOTL before kokanee returned (link 0.111.0 then, so the commits differ)." #553's 4.8 min build ran at `origin/main` `5532336b`, link **0.108.1** (`data-raw/logs/kokanee_return_516/README.md`, the state table; `build.log` line 7). 0.111.0 is the 2026-12-16 provincial run's version (#616), not #553's. The number is right and the version beside it is wrong. Rounds 1 and 2 checked this paragraph's figures (S, T − S, 1.06), not the parenthetical. Fix: "(link 0.108.1 then, `5532336b`)".
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (a compression of several sources mislabels one of them)

- **[severity: fragile]** data-raw/logs/kokanee_connect_636/README.md:28 — "The five captures ran ... at a 1-minute load of 35 to 64 ... (the stamp columns): the in-build times are under load." The stamp columns of `capture_entry.csv` run from 7.4 to 64.34. 35.8 to 64.3 is the range of the five `spawn_insert` rows only, and those stamps are taken at the statement's **start**. The stamps taken at each long statement's end (its `subtractive` row) read 53.8 (KOTL KO), 30.4 (SHUL KO), 11.41 (BABL SK bcfishpass), 9.31 (SHUL SK bcfishpass) and 7.4 (BABL KO). For BABL KO, the 146 min statement in the table, the load at the end was 7.4. So the evidence shows load at the start and a fall during the long statements. It does not show 35 to 64 throughout. This is round 2's mechanism again: a range quoted from a subset of its own column. "Four R worker processes this session did not start, each holding a CPU" has no committed source; no CSV, log or progress entry records it. Fix: give the stamps as measured ("35 to 64 at each statement's start, 7 to 54 at its end"), and either cite where the R workers were seen or drop the claim.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (a range restates a population; check it against every member)

- **[severity: fragile]** README.md:39 ("the thirteenth, BULL, has no value (no lake or reservoir of 200 ha or more is coded to it)"), data-raw/pretest/lake_vertices.sql:11 ("the thirteenth, BULL, has no such lake"), and README.md:23 ("alone on the database"). The README cites `gate_pick.csv` for this paragraph, but that file holds only the top 25 values (`gate_pick.R`, `head(v, 25)`). BULL's absence from it shows that BULL ranks below 25th. It does not show that BULL has no value. Nothing committed records the query's full output or BULL's row count. In the same way, `kotl_inplace.csv` carries no `active_other` column, so "alone on the database" for KOTL's before build has no committed source; only the load, 6.5 to 6.9, is recorded. Rounds 1 and 2 read "BULL absent" from the same 25-row CSV. Fix: have `gate_pick.R` write every valued group, or record BULL's count from the query in the README, and cite where KOTL's solitude was observed.
  - **Rule:** code-check.md, "Verification that reads its own output" (the cited artifact cannot answer the claim it is cited for)

- **[severity: fragile]** data-raw/logs/kokanee_connect_636/trace_profile.R:5-6 — "Without KC_TRACE_OUT set it does nothing (the stall sampler is an Rscript too)." The parenthetical gives the stall sampler as the reason for the guard. The guard does not exclude the sampler. `wsg_run_one.R` starts `wsg_stall_sample.R` through `system2(..., wait = FALSE)`, which inherits the environment, `R_PROFILE_USER` and `KC_TRACE_OUT` included, and the sampler `pkgload::load_all()`s link, which loads fresh. So the hook fires and installs both traces in the sampler too. It writes no rows only because the sampler never calls `.frs_connected_waterbody()`. Harmless to the data, but the comment states a mechanism the code does not have. Fix: "(the stall sampler loads it too; it writes nothing because the sampler never enters the step)".
  - **Rule:** none

## Mechanism

All three rounds found the same thing. A sentence condenses an evidence column or file, and the condensed form says more than the evidence holds. Round 2 found a range taken from a subset of measurements, and a part named wrongly. This round found three more. A load range taken from start-of-statement stamps only. A version copied from a neighbouring source: the 2026-12-16 run's 0.111.0, beside #553's 4.8 min, which ran at 0.108.1. A claim that one group has no value, cited to a file that holds only the top 25. Each sentence reads true against the one file its author had open. The check that catches all of them is the walk below: each claim against every member of the column it summarises, and against the file it cites.

## Enumeration

Every added sentence or cell in the files named. "holds" means checked against the named source in this round.

### NEWS.md

| claim | source | verdict |
|---|---|---|
| gate reads new input `lake_vertices`, vertices of lakes/reservoirs ≥ 200 ha per group | `data-raw/pretest/lake_vertices.sql` | holds |
| mapped to fresh `R/frs_habitat.R`, link's connect phase, the habitat rules | `pretest_inputs.csv` three new rows | holds |
| step, which kokanee take under `default`, ran 21 to 146 min in KOTL, SHUL, BABL at v0.60.1 | KO: `kotl_inplace.csv` 21.049, `equivalence_runs.csv` 21.965 / 28.355, `capture_entry.csv` 28.511 / 25.874 / 145.684; SK bcfishpass 30.7 to 90.6 inside | holds (re-check when BABL's Phase 4 before row lands) |
| where its parts take seconds | `time_parts.csv` max 0.105 min | holds |
| PostgreSQL ran its cluster aggregate and lake test again for every spawning segment upstream of rearing (BABL's plan) | `plans/babl_default_ko_whole_statement_v0601_explain.txt`: nested loop, `clustered` outer, `cg` GroupAggregate + SubPlans 3/4 inner, no Materialize | holds |
| 2026-12-16 run lost 13 groups to it | link#636, link#616 bodies ("every one in the same statement") | holds |
| fix is in fresh (fresh#382) | fresh#382 OPEN, PR fresh#383 OPEN | holds once Phase 5 pins the release; above source if merged before (the plan forbids that) |
| connect phase 0.2 to 2.8 min in five cases, against 27 to 148 | `final_check.csv` 0.168–2.817; `capture_connect.csv` 27.44–147.55 | holds |
| link's habitat identical | `final_check.csv` identical TRUE ×5 | holds |
| adding the input voids every bundle's gate record | `pretest.R` `PRETEST_RULES` covers `data-raw/pretest*` and `data-raw/pretest/**` | holds |
| on `default`'s history it picks UNRS and CLRH, two of the groups that run lost | `gate_pick.csv`; link#636 list | holds |

### RUNBOOK.md §7 bullet

| claim | source | verdict |
|---|---|---|
| `lake_adjacent` TRUE for KO under `default` (no key), SK under `bcfishpass`; `default`'s SK false | `configs/*/rules.yaml` grep | holds |
| keeps spawning upstream of rearing only in clusters (DBSCAN gaps ≤ 1 m) within 2 m of lake/reservoir ≥ 200 ha | captured SQL (`ST_ClusterDBSCAN(geom, 1, 1)`, `ST_DWithin(..., 2)`, `area_ha >= 200`) | holds for Phase 2; the step's Phase 1 (downstream trace from outlets) also keeps spawning, which the sentence does not cover (fresh `R/frs_habitat.R` roxygen). Not a finding: the bullet is about the lake test |
| one statement; at v0.60.1 upstream set estimated at one row | all seven `plans/*_a_spawn_upstream.txt` show `rows=1` estimate | holds |
| re-ran the inlined cluster aggregate and lake test once per row | BABL plan | holds (round 2 changed it) |
| 21 to 146 min in KOTL, SHUL and BABL | as NEWS | holds |
| parts take seconds | `time_parts.csv` | holds |
| 13 groups lost at the 60 min bound on 2026-12-16 | link#616 | holds |
| fresh#382 computes that CTE once (`AS MATERIALIZED`), with the same segments | fresh PR #383 diff, `equivalence.csv` | holds as the PR's content; present tense holds after Phase 5 |
| gate picks for a change to the step by `lake_vertices` (§8d) | `pretest_inputs.csv` fresh `frs_habitat.R` row | holds |

### RUNBOOK.md §8d entry

| claim | source | verdict |
|---|---|---|
| `lake_vertices`: vertices of lake and reservoir polygons ≥ 200 ha coded to the group | the SQL (groups by the polygon's `watershed_group_code`) | holds |
| which the step tests clusters against | captured SQL (the step tests every such polygon in the province, these among them) | holds as worded (round 1 changed it) |
| on `default`'s history it picks UNRS and CLRH, two of the groups lost on 2026-12-16 | `gate_pick.csv`; link#636 | holds |
| (unchanged context sentence) "each returning `(watershed_group_code, value)` for every group" | `lake_vertices.sql` returns only groups with a large lake | pre-existing looseness: `dams.sql` and `crossings.sql` also omit groups; `pretest_pick()` drops NA. Not a finding |

### CLAUDE.md status block (2026-12-20)

| claim | source | verdict |
|---|---|---|
| move 45, batch 60: #636 and #616 | `findings.md` issue context | holds |
| statement (KO under `default`) ran 21 to 146 min in KOTL, SHUL, BABL at v0.60.1 | as NEWS | holds (round 2 changed it) |
| its parts take seconds | `time_parts.csv` | holds |
| estimated upstream set at one row; ran inlined `valid_clusters` again for every row of `clustered` | plans | holds |
| fresh#382 (PR fresh#383) writes `valid_clusters AS MATERIALIZED` | PR #383 | holds |
| connect phase 27 to 148 min → 0.2 to 2.8 min in five cases, identical habitat | `capture_connect.csv`, `final_check.csv` | holds |
| the gate gains `lake_vertices` | diff | holds |
| Mechanics: RUNBOOK §7 ("The lake-adjacent spawning step"), §8d | RUNBOOK headings | holds |
| Owed: the release, then the pin (Phase 5); move waiting until then | `task_plan.md` | holds |
| new input voids every record | `PRETEST_RULES` | holds |
| drop `zz644*`, `.rlib-644-*`, `fresh-644*` on m4 | scratch names in progress / memory | holds |
| Fact: time a slow statement's parts into temp tables first; every part took seconds, hours were the plan (`plans/`) | `time_parts.csv`, plans | holds |
| Fact: `capture_entry.R` captures statement and input at entry, so it can be re-run on its snapshot without a 2 h build | `capture_entry.R` (snapshot at entry, SQL to `sql/`) | holds for the re-runs. The capture itself still runs the slow statement once, since the tracer does not stop it (BABL's capture took 147.6 min) |
| Fact: `trace_profile.R` times the step and each statement in it during a whole `wsg_run_one.R` build | `trace_profile.R` (`in_cwb` gate) | holds (rounds 1 and 2 changed it); TAKL's Phase 4 build ran through `build_whole.R`, also traced |

### data-raw/logs/kokanee_connect_636/README.md

| line | claim | source | verdict |
|---|---|---|---|
| 3 | measured on m4 2026-12-20, PostgreSQL 17.5, fresh v0.60.1 `6e016767` | `server_version.txt`, CSV stamps | holds |
| 3 | link at `e3c160b7` for the builds | `build_pre_connect.csv` | holds for Phase 1's builds. BABL KO parts, equivalence and final check stamp `536ee41c`, KOTL in place `fdfaf941` (line 23 says so), and Phase 4's CSVs record no link sha. Name these when Phase 4 is written up |
| 7 | cost was the plan, not any part | `time_parts.csv`, plans | holds |
| 7 | one `INSERT … WITH rearing_segs, spawn_upstream, clustered, cluster_geoms, valid_clusters SELECT` | `sql/*` | holds |
| 7 | for species whose rules leave `lake_adjacent` TRUE (KO `default`, SK `bcfishpass`) | rules.yaml | holds |
| 7 | estimates `spawn_upstream` at one row (holds 1,323 BABL KO) | plan; `time_parts_counts.csv` | holds |
| 7 | inlines `valid_clusters`, reruns aggregate and both EXISTS per row of `clustered` | plan | holds |
| 7 | parts take seconds in temp tables | `time_parts.csv` | holds |
| 7 | with MATERIALIZED, seconds and same segments | `equivalence_runs.csv`, `equivalence.csv` | holds (BABL KO's same-segment check is `final_check.csv` only, line 30 says so) |
| 7 | fix is fresh#382 (PR #383); `issue_table.R` prints the table from the CSVs | `issue_table.R` | holds |
| 11–15 | table cells | recomputed with `issue_table.R`'s rounding from the five CSVs | holds |
| 17 | SK under `default` false; its statement 0.6 s BABL, 0.4 s SHUL | `capture_entry.csv` 0.01, 0.007 min | holds |
| 19 | twice-before bounds BABL 13.8, KOTL 9.6 | link#644 (2×6.9, 2×4.8) | holds |
| 19 | build to connect BABL 4.8, KOTL 3.4 | `build_pre_connect.csv` sums 4.790, 3.354 | holds |
| 19 | statement now 8 and 5 s | `equivalence_runs.csv` new 0.13, 0.083 min | holds |
| 23 | whole KOTL build at v0.60.1 through `wsg_run_one.R` into `zz644_before`, trace loaded, link `fdfaf941` | `kotl_inplace.csv`, `phase4_run.sh` header | holds |
| 23 | alone on the database | no committed column (`kotl_inplace.csv` has load only) | **no source** (finding 3) |
| 23 | T = 27.07 min (`zz644_before.log`) | database table, not committed | not checkable here; rounds 1 and 2 accepted it |
| 23 | S = 21.05; T − S = 6.0 | `kotl_inplace.csv` 21.049 | holds |
| 23 | near #553's 4.8 min (link 0.111.0 then) | `kokanee_return_516/README.md`: 0.108.1 | **above its source** (finding 1) |
| 23 | S / (24.7 − 4.8) = 1.06; all of 19.9 extra minutes | arithmetic 21.05/19.9 = 1.058 | holds |
| 23 | also Phase 4's KOTL before | `phase4_run.sh` header | holds |
| 27 | `build_pre_connect.R` builds through classify into `zz644w_*`, keeps `streams_habitat_classified` | script header | holds |
| 28 | `capture_entry.R` restores, traces, runs connect; snapshot per species; times statements; SQL to `sql/` | script | holds |
| 28 | captures three at a time | `capture_entry.csv` starts 05:32, 05:35, 05:35 | holds for the first three (the last two ran later, beside other Phase 1 work) |
| 28 | beside four R worker processes this session did not start, each holding a CPU | none committed | **no source** (finding 2) |
| 28 | 1-minute load 35 to 64 (the stamp columns) | stamps 7.4–64.34; spawn_insert starts 35.8–64.3; ends 7.4–53.8 | **above its source** (finding 2) |
| 28 | up to four other client sessions | `active_other` max 4 | holds |
| 29 | `time_parts.R` times each part into a temp table | script | holds |
| 30 | `equivalence.R` old and new on the snapshot, compared both ways | script | holds |
| 30 | old re-run in four cases 22.0, 28.4, 30.7, 71.6; BABL KO not | `equivalence_runs.csv` | holds |
| 31 | `final_check.R` re-runs connect at the fix, compares row for row | script (EXCEPT ALL both ways) | holds |
| 31 | KOTL and SHUL `default` rows stamp `14b34d6d`, amended into `fc5c1fde`, same tree | `final_check.csv`; rounds 1 and 2 | holds |
| 32 | `trace_profile.R` via `R_PROFILE_USER` times the step and each statement in a whole `wsg_run_one.R` build | script | holds (TAKL ran through `build_whole.R`) |
| 32 | exit tracer fires when a call raises; read with the build's exit status | code-check-r.md; `phase4_builds.csv` rc | holds |
| 33 | `link_suite.R`: 1,784 tests, 0 failed, none differing | both CSVs: 1784 rows, 8219 expectations, 0 failed, 11 skipped, columns 1–6 byte-equal | holds |
| 35 | `fresh_version` names the session's fresh (0.61.2), statement is v0.60.1's | `time_parts.csv`, `equivalence_runs.csv` | holds |
| 39 | `gate_pick.R` runs the SQL and `pretest_pick(per_input = 2)`: UNRS, CLRH | script; CSV | holds |
| 39 | plan expected BABL or KOTL; BABL third, KOTL fifteenth | `task_plan.md`; CSV ranks | holds |
| 39 | twelve of 13 lost groups in top 25 | CSV against #636's list | holds |
| 39 | BULL has no value (no ≥ 200 ha lake coded to it) | `gate_pick.csv` holds top 25 only | **no source** (finding 3) |
| 39 | Phase 4's BULL build says whether the step was its cost | #616 already records BULL stalled in this statement; `phase4_trace.csv` BULL after 2.8 s | holds |
| 43 | six `/code-check` rounds over fresh's branch, `fresh-review-enumeration.md` | `fresh_review/` files round1–6 | holds |

### data-raw/pretest/lake_vertices.sql comment

| claim | source | verdict |
|---|---|---|
| vertices of lake/reservoir polygons ≥ 200 ha per group | the query | holds |
| the step tests each cluster of spawning upstream of rearing for such a polygon within 2 m | captured SQL | holds |
| 200 ha is the floor of SK's and KO's lake rule in every bundle | rules files (round 2 checked; bcfishpass carries no KO) | holds |
| ranks by own large lakes' outline, not shown that time follows it (test reads other groups' lakes) | `time_parts_counts.csv` lake vertices | holds (round 1 changed it) |
| picks UNRS and CLRH, two of the 13 groups lost | CSV; #636 | holds |
| twelve of the 13 in its top 25 | CSV | holds |
| BULL has no such lake | not in the committed evidence | **no source** (finding 3) |
| FWA tables only, same for every bundle | query | holds |

### data-raw/pretest_inputs.csv, three `lake_vertices` rows

| row | claim | source | verdict |
|---|---|---|---|
| link `R/lnk_pipeline_connect.R` | calls fresh's connectivity step, whose lake-adjacent test reads lakes and reservoirs ≥ 200 ha | `lnk_pipeline_connect()` calls `frs_habitat_connect()`; captured SQL | holds |
| link rules/dimensions/thresholds/method | habitat rules, including which species take the test | `dimensions.csv` `spawn_connected_lake_adjacent`, `rules.yaml` `lake_adjacent` | holds |
| fresh `R/frs_habitat.R` | the step tests clusters against lakes and reservoirs ≥ 200 ha | `.frs_connected_waterbody()` at line 2035 of `R/frs_habitat.R`; `frs_habitat_connect()` is in the same file | holds |

### Header comments of the new scripts

| file | claim | verdict |
|---|---|---|
| build_pre_connect.R | builds through classify as `lnk_pipeline_run()` calls the phases; copies `streams_habitat_classified`; nothing persisted; schema refused if it exists | holds (header read; body not re-walked this round) |
| build_whole.R | a whole build as `wsg_run_one.R` makes it: downstream check, `lnk_pipeline_run(mapping_code = TRUE, cleanup_working = FALSE, habitat_gate)`, working schema dropped, no stall sampler; TAKL only | holds (`habitat_gate` parses differently for a value other than 0/1; wsg_run_one refuses one) |
| capture_entry.R | restores in place, keeps indexes, ANALYZE; two traces; snapshot at entry; times statements, keeps the spawn INSERT; copies final habitat to `_connected_v0601`; 180 min bound | holds |
| capture_entry.R (lines 121–123) | the five `capture_connect.csv` rows were copied from the printed line | holds as disclosed |
| digest.R | method of `fresh_pin_564/digest.R`: base tables but log, by group, rows as column text in name order, C order | holds (identical query shape; tables without `watershed_group_code` skipped, as in the original) |
| equivalence.R | old as captured, new with MATERIALIZED, no-gate case skips new, compared both ways | holds |
| final_check.R | restores, runs connect with whichever fresh, compares every column and row with `_connected_v0601` | holds |
| gate_pick.R | runs the SQL, `pretest_pick(per_input = 2)` over `fresh_default` history; writes top 25 | holds |
| issue_table.R | prints from the CSVs; seconds to one decimal under 10 s | holds |
| link_suite.R | suite against whichever fresh; writes file, test, passes, failed, skipped, error | holds (column `nb` is expectations, labelled "passes" in the comment; the CSV says `nb`) |
| phase4_run.sh | whole builds under `default`, one at a time, trace loaded; after into `zz644_after`, before BABL only into `zz644_before`; KOTL before is Phase 1's | holds |
| stamp.R | connection and stamps as `grayling_default_580/variant_timing.csv` | holds |
| time_parts.R | parts (a), (b), (c) as described; (0) timed by `capture_entry.R`; EXPLAIN ANALYZE under 20 min; counts listed | holds |
| trace_profile.R | loaded through `R_PROFILE_USER`; traces step and statements inside it; without `KC_TRACE_OUT` does nothing "(the stall sampler is an Rscript too)" | **rationale above its source** (finding 4) |

### Copies of changed facts outside the diff

| copy | fact | verdict |
|---|---|---|
| fresh NEWS (fresh-644 `NEWS.md` dev bullet) | 21 to 146 min; aggregate and lake test re-run once per spawning segment upstream of rearing; output unchanged | consistent |
| fresh#382 body | 21 to 146 min; 13 groups lost; plan mechanism; table; four re-runs; KOTL 21.05 in place | consistent |
| fresh PR #383 body | 145.7 min, parts 8 s (1.5 + 0.1 + 6.3 = 7.9); table; suite 1,784 / 8,219 / 0 / 11 | consistent |
| planning/active/findings.md Phase 1 | parts 1.5, 0.1, 6.3 s; 1,323 segments, 640 clusters; 7.8 s, 8.1 s under EXPLAIN ANALYZE (plan file 8,124.8 ms) | consistent |
| `kokanee_return_516/README.md` | #553's KOTL 4.8 min at 0.108.1 | contradicts README.md:23 (finding 1) |

### Owed, not findings

- When Phase 4's BABL before row lands, re-check "21 to 146 min" in NEWS, RUNBOOK §7, CLAUDE.md, fresh NEWS and fresh#382 against its statement minutes.
- RUNBOOK §7's and NEWS's present tense about fresh#382 hold only once Phase 5 pins the release (fresh#382 and PR #383 are open today).

index, diff and changed files read from file
