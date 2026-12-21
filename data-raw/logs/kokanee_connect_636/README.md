# kokanee_connect_636: why fresh's lake-adjacent spawning step took hours

link#644 (backlog move 45: link#636, link#616), measured on m4 on 2026-12-20, PostgreSQL 17.5 (`server_version.txt`), fresh v0.60.1 (`6e016767`), link at `e3c160b7` for the builds.

## The answer

The step's cost was the query plan, not any part of the statement. fresh's `.frs_connected_waterbody()` writes one `INSERT … WITH rearing_segs, spawn_upstream, clustered, cluster_geoms, valid_clusters SELECT …` for a species whose rules leave `lake_adjacent` TRUE (KO under `default`, SK under `bcfishpass`). PostgreSQL estimates `spawn_upstream` at one row (it holds 1,323 on BABL's kokanee input), inlines `valid_clusters`, and runs it (the cluster aggregate and both lake `EXISTS` subplans) again for every row of `clustered` (`plans/babl_default_ko_whole_statement_v0601_explain.txt`). Run one at a time into temp tables, the parts take seconds. With `valid_clusters AS MATERIALIZED` the statement takes seconds and keeps the same segments. The fix is NewGraphEnvironment/fresh#382 (PR fresh#383). `issue_table.R` prints this table from the CSVs:

| group | species | bundle | statement in a build | its parts (spawn_upstream, cluster, lake test) | with `valid_clusters AS MATERIALIZED` | connect step, v0.60.1 then the fix | habitat identical |
|---|---|---|---|---|---|---|---|
| KOTL | KO | default | 28.5 min | 3.0 s, 0.3 s, 2.0 s | 5.0 s (379 segments) | 31.1 min, 2.8 min | TRUE |
| SHUL | KO | default | 25.9 min | 0.8 s, 0.1 s, 1.7 s | 2.9 s (284 segments) | 27.4 min, 1.3 min | TRUE |
| BABL | KO | default | 145.7 min | 1.5 s, 0.1 s, 6.3 s | 7.8 s (177 segments) | 147.6 min, 1.7 min | TRUE |
| SHUL | SK | bcfishpass | 33.0 min | 0.8 s, 0.1 s, 2.2 s | 3.3 s (276 segments) | 33.1 min, 0.2 min | TRUE |
| BABL | SK | bcfishpass | 90.6 min | 1.6 s, 0.1 s, 3.9 s | 5.8 s (162 segments) | 91.5 min, 0.6 min | TRUE |

SK under `default` sets `lake_adjacent: false` and takes none of this: its statement took 0.6 s in BABL and 0.4 s in SHUL (`capture_entry.csv`).

No part is over any budget. The twice-before bounds are BABL 13.8 and KOTL 9.6 min for a whole build. BABL's build up to connect took 4.8 min and KOTL's 3.4 (`build_pre_connect.csv`), and the statement now takes 8 and 5 s. Phase 4's whole builds, below, take 6.99 min (BABL) and 6.05 min (KOTL).

## KOTL in place (#616's question)

One whole KOTL build under `default` at fresh v0.60.1, through `data-raw/wsg_run_one.R` into `zz644_before` with the trace loaded (`trace_profile.R`, `kotl_inplace.csv`; link `fdfaf941`): the build took T = 27.07 min (`zz644_before.log`) and the kokanee statement S = 21.05 min. The rest, T − S = 6.0 min, is near #553's 4.8 min for KOTL before kokanee returned (link 0.108.1 then, so the commits differ). S / (24.7 − 4.8) = 1.06: the step accounts for all of the 19.9 extra minutes #616 asked about. This build is also Phase 4's KOTL before.

## Phase 4: whole builds at the fix

Fourteen builds under `default`, one at a time, by `phase4_run.sh`, with the trace loaded: 13 through `data-raw/wsg_run_one.R`, and TAKL through `build_whole.R`, which makes the same calls into a working schema of its own (the database already held a `working_takl` this move did not make) and starts no stall sampler. No other client session was active at any build's start; the host's 1-minute load was 6.4 to 9.7 (`phase4_builds.csv`, which also holds each build's exit status: 0 for all). Build minutes are each build's `log` row (`log_minutes.sql`, `log_minutes.csv`), the statement's from the trace (`phase4_trace.csv`, `kotl_inplace.csv`); `phase4_table.R` prints both tables. "The fix" is fresh's branch at `9c47113c` (its DESCRIPTION reads 0.61.2), from a library holding fresh alone; fresh v0.61.3 (`50b4ba7c`), which link pins, has the same `R/` and `inst/extdata/` (`git diff 9c47113c v0.61.3 -- R/ inst/extdata/`, empty; the release commit changes only `DESCRIPTION` and `NEWS.md`), so these builds were not repeated at the tag. Link was `0cb3621c`, except KOTL's v0.60.1 build (`fdfaf941`, above); `R/` and `inst/` are the same at both.

| group | build, v0.60.1 | its kokanee statement | build at the fix | its kokanee statement |
|---|---|---|---|---|
| KOTL | 27.07 min | 21.05 min | 6.05 min | 1.6 s |
| BABL | 135.94 min | 126.69 min | 6.99 min | 6.5 s |

Both builds at the fix are within the twice-before bounds (KOTL 9.6, BABL 13.8 min). Every persisted table of BABL and KOTL is equal between `zz644_before` and `zz644_after`: 27 table-group digests, the `log` tables left out (`digest.R`; `digest_before.csv`, `digest_after.csv`, `digest_compare.csv`).

The other 11 groups the 2026-12-16 run lost, each built into `zz644_after` under the provincial run's 60 min statement bound:

| group | build at the fix | its kokanee statement |
|---|---|---|
| UNRS | 4.64 min | 1.7 s |
| CLRH | 5.21 min | 4.5 s |
| STUL | 2.76 min | 3.7 s |
| FRAN | 7.14 min | 1.6 s |
| FINA | 4.63 min | 10.2 s |
| OKAN | 4.83 min | 2.0 s |
| PCEA | 5.05 min | 3.8 s |
| REVL | 8.77 min | 3.5 s |
| PARA | 3.18 min | 5.2 s |
| TAKL | 3.68 min | 4.1 s |
| BULL | 4.47 min | 2.8 s |

BABL's v0.60.1 build here, with no other client at its start, spent 126.7 min on the statement, against 145.7 min in its capture beside other sessions.

## How it was measured

1. `build_pre_connect.R` builds a group through classify into `zz644w_<wsg>_<bundle>` and keeps `streams_habitat` as `streams_habitat_classified`, so the connect step can be re-run from the same input (`build_pre_connect.csv`).
2. `capture_entry.R` restores that table, traces fresh's `.frs_connected_waterbody()` and `.frs_db_execute()`, and runs link's connect phase: each species' rows are kept at the step's entry (`streams_habitat_pre_cwb_<sp>`), each statement is timed (`capture_entry.csv`, `capture_connect.csv`), and the spawning statement's SQL is written to `sql/`. The five captures ran three at a time with a 1-minute load up to 64 and up to four other client sessions in their stamps: the in-build times are under load. `capture_logs/` holds their output.
3. `time_parts.R` runs each part of the captured SQL into a temp table on its snapshot (`time_parts.csv`, `time_parts_counts.csv`, `plans/`).
4. `equivalence.R` runs the captured statement (old) and the same with `MATERIALIZED` (new) on the snapshot and compares the segment sets both ways (`equivalence_runs.csv`, `equivalence.csv`). The old statement was re-run in four cases (22.0, 28.4, 30.7 and 71.6 min); BABL's kokanee one was not.
5. `final_check.R` re-runs the whole connect phase with fresh at the fix and compares `streams_habitat` row for row with the v0.60.1 result (`final_check.csv`). Its KOTL and SHUL `default` rows stamp `14b34d6d`, a fresh commit later amended into `fc5c1fde` with the same tree.
6. `trace_profile.R` (loaded with `R_PROFILE_USER`) times the step and each statement inside it during a whole build, through `wsg_run_one.R` or `build_whole.R` (`kotl_inplace.csv`, `phase4_trace.csv`). Its exit tracer also fires when a call raises, so a row says nothing about success on its own; read it with its build's exit status (`phase4_builds.csv`) or, for KOTL's v0.60.1 build, which `phase4_run.sh` did not run, its closed `log` row (`log_minutes.csv`).
7. `link_suite.R` ran link's tests against fresh `main` and against the fix (`link_suite_fresh_*.csv`: 1,784 tests, 0 failed, none differing).

`time_parts.R` and `equivalence.R` run SQL only; their `fresh_version` column names whichever fresh the session loaded (0.61.2), not the statement's source, which is v0.60.1's as captured.

## The pre-run gate's input

`gate_pick.R` runs `data-raw/pretest/lake_vertices.sql` (vertices of lakes and reservoirs of 200 ha or more, per group) and `pretest_pick(per_input = 2)` over `fresh_default`'s history: UNRS and CLRH (`gate_pick.csv`). The plan expected BABL or KOTL; BABL ranks third and KOTL fifteenth. Twelve of the 13 groups the 2026-12-16 run lost are in its top 25; the thirteenth, BULL, ranks below 25th (`gate_pick.csv` keeps the top 25).

## fresh's review

`fresh_review/`: six `/code-check` rounds over fresh's branch and how the loop ended (`fresh-review-enumeration.md`).
