# Findings — Backlog move 45: The kokanee spawning step that stops a provincial default run (#644)

## Issue context

**If we do it:** the `default` bundle builds BABL, KOTL and the other kokanee groups in minutes again, and a provincial run of `default` finishes under its statement bound. **If we never do:** BABL takes about two hours, and a provincial run loses the groups that hit the bound (13 on 2026-12-16) and publishes nothing.

This is move 45 of `planning/backlog.md` (#640's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 45, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 60: The kokanee spawning step that stops a provincial `default` run

**Why here:** #636 (BABL under `default` takes about two hours since kokanee returned with #553, against 5.7 to 6.9 min before, and a provincial run on 2026-12-16 with a 60 min statement bound lost 13 groups, each in `INSERT INTO pg_temp.frs_qual_spawn_ko`, in fresh's `.frs_connected_waterbody()`) and #616 (KOTL's build took about five times as long with kokanee, the cause not measured; KOTL is one of the 13). Time the step first, on a quiet database, on BABL, KOTL and one kokanee group that finished: each part of that statement on its own (the test of each spawning segment against every rearing segment, the clustering, and the distance from each cluster to every lake polygon), at kokanee's inputs and at sockeye's. Kokanee takes the last two parts and sockeye does not, because `default`'s `dimensions.csv` leaves `spawn_connected_lake_adjacent` blank for kokanee and fresh reads blank as yes. Sockeye takes them under `bcfishpass`, where BABL took 70 to 73 min and SHUL 44 to 46, against 5.7 to 6.9 for BABL under `default` before kokanee returned (`data-raw/logs/known_habitat_573/`, `data-raw/logs/snap_tie_478/`), so those parts are the likely cause and sockeye there is a second case to time. The bundles differ in other ways too, so it is not proof. The fix is fresh's, the statement rewritten to return the same segments, as a pull request there from a branch, with the timings, under fresh's own merge gate; then link pins the release that carries it, which moves the `R/frs_habitat.R` line references in `dictionary_parameters_fresh.csv` (no test reads them). fresh has an open move on the same step (`repo:NewGraphEnvironment/fresh is:open connected`), so read it before writing the pull request. Should fresh's release not be out when the rest is ready, the build stops with its work pushed and the move `**waiting** on` that release: merging without the pin would tick this move and free move 17 with the step still slow. Setting kokanee's cell to `no` would also skip the two parts, and would credit spawning above a lake that does not touch it, as `default` already does for sockeye, so it changes output and goes to the owner only if the plan would take it. Done when: each part's minutes are recorded for the three groups, with the statement's share of KOTL's extra minutes (#616's question); the rewritten statement gives the same spawning flags as the old one in each, and for sockeye in BABL and SHUL under `bcfishpass`; BABL and KOTL each build under `default`, alone on a quiet database, within twice their minutes before kokanee (BABL 5.7 to 6.9, KOTL 4.8); and the other 11 groups the 2026-12-16 run lost are built or named with their time. KOTL's whole build took 24.7 min in #553 and this one statement passed 60 in that run, so building inside the bound here would prove nothing. Move 17's provincial `default` runs wait on it.

**Touches:** `DESCRIPTION`, `R/lnk_preflight_fresh.R`, `inst/extdata/configs/dictionary_parameters_fresh.csv`, `inst/extdata/configs/README.md`, `data-raw/pretest_inputs.csv`, `RUNBOOK.md`, `CLAUDE.md`, a new `data-raw/logs/kokanee_connect_636/`

**Decided at the gate:** nothing, unless the plan would change kokanee's rule rather than fresh's statement. That changes output, so the plan asks the owner whether kokanee keeps the test that spawning above a rearing lake touches the lake, which `default` already dropped for sockeye.

| issue | title |
|---|---|
| #636 | BABL under `default` takes about two hours: the kokanee connected-waterbody spawning step |
| #616 | KOTL's default build took about five times longer with kokanee modelled; cause not measured |


## Read while planning (2026-12-19)

- `.frs_connected_waterbody()` (fresh `R/frs_habitat.R`, line 2035 at fresh `origin/main` 56b8f9b7, v0.61.2) is byte-identical at v0.58.0 and v0.60.1 (`command cmp` of the function extracted from each tag). The 2026-12-16 stall is therefore not a change in the statement between the two runs' fresh versions.
- The stalled `INSERT INTO pg_temp.frs_qual_spawn_ko` is Phase 2 of that function: `rearing_segs` and `spawn_upstream` (an `EXISTS` per spawning segment over every rearing segment, `fwa_upstream(...) OR (same blue line AND measure >=)`), then with `lake_adjacent` TRUE `ST_ClusterDBSCAN(geom, 1, 1) OVER ()`, `ST_Collect` per cluster, and `EXISTS (ST_DWithin(cg.geom, lp.geom, 2))` per qualifying lake table. With `lake_adjacent` FALSE only `spawn_upstream` runs.
- `default`'s `rules.yaml`: SK's `spawn_connected` carries `lake_adjacent: false`; KO's carries none, which fresh reads as TRUE (`frs_habitat_connect()`, "Default TRUE for back-compat"). `dimensions.csv` column 27 `spawn_connected_lake_adjacent`: `no` for SK, blank for KO.
- fresh's v0.60.1 → v0.61.2 changes to `R/frs_habitat.R` are one roxygen comment.
- fresh's open work on the step: its move 10, connectivity-step batch (the first `requires_connected` rule governs all of a species' spawning, and the waterbody arm ignores the target). Not in flight on 2026-12-19 (no label, no comments), waits on fresh moves 5 and 9.
- link's pre-run gate maps fresh `^R/frs_habitat\.R$` to `segments` only (`data-raw/pretest_inputs.csv` row 150), which ranks by segment count and need not pick a kokanee lake group.
- Local fwapg on m4 holds `fresh`, `fresh_default`, `working_shul`, `zz608_main`, `zz608_branch`; one active client session at the read.

## Phase 1: the cost is the plan, not a part (2026-12-20, m4)

- On BABL's kokanee input (snapshot at the step's entry, fresh v0.60.1), the parts run into temp tables take seconds: (a) `spawn_upstream` 1.5 s, (b) the clustering 0.1 s (1,323 spawning segments, every one upstream of rearing; 640 clusters), (c) the lake test 6.3 s (`time_parts.csv`, `time_parts_counts.csv`).
- The single statement is planned with `spawn_upstream` estimated at 1 row (it holds 1,323): the join of `streams_habitat` to `streams` on its three keys (`id_segment`, `watershed_group_code`, `linear_feature_id`) is estimated at 1 row. So the planner puts `valid_clusters` (inlined, referenced once) on the inner side of a nested loop over `clustered`, with `c.cluster_id = cg.cluster_id` as a join filter: the cluster aggregate and both lake `EXISTS` subplans run again for every row of `clustered` (`plans/babl_default_ko_whole_statement_v0601_explain.txt`, the captured statement on its snapshot). Captured in the build it took 145.7 min.
- The same statement with `valid_clusters AS MATERIALIZED` runs in 7.8 s on the same snapshot and keeps 177 segments (`equivalence_runs.csv`; 8.1 s under EXPLAIN ANALYZE). `MATERIALIZED` changes no result (the CTE's rows are the same; only how often it is computed), and PostgreSQL 17.5 here (12 or later takes the keyword).
- So the plan's part-by-part rewrite (per-segment lake test, semi-join union) is not needed: no part is over budget. Phase 2 makes the one change that removes the rescans and keeps the statement's text otherwise.
- fresh's open work on the step is its backlog move 11 now (fresh#355, last updated 2026-12-13, not in flight), not move 10.

## Phase 5: fresh v0.61.3 against v0.60.1 and the tested commit (2026-12-21, m4)

- fresh v0.61.3 is `50b4ba7c`; the tested fix commit `9c47113c` is its ancestor, and `git diff 9c47113c v0.61.3 -- R/ inst/extdata/` is empty. `.frs_connected_waterbody()` extracted from each (203 lines) and the whole `R/frs_habitat.R` are byte-identical (`command cmp`). So Phase 4's after builds stand for the tag; not re-run.
- `git diff v0.60.1 v0.61.3 -- R/` beyond the fix: one roxygen comment in `R/frs_habitat.R` (the rules example, KO lake-only). `inst/extdata/`: `parameters_habitat_rules.yaml` synced from link (`b221f9d4`) and the two vignette bundles `fwa_network_query.rds`, `subbasin_data.rds` rebuilt; link reads none of them (its only `system.file(package = "fresh")` read is `falls.csv`, unchanged).
- The three pinned internals (`.frs_habitat_models`, `.frs_near_river_specs`, `.frs_sql_num`) have the same ordered formals at v0.60.1 and v0.61.3, and every export's formals digest equally (`d05bf311...`), 51 exports at both.
- Every `fresh/R/frs_habitat.R:<n>` reference in `dictionary_parameters_fresh.csv` moved to n + 1 (the roxygen line at about 226), each checked by the line's text at both tags; the connect frame is `R/lnk_pipeline_connect.R:133`.
- Not changed, outside the box: the same row's `fresh/R/frs_habitat_classify.R:165` and `R/lnk_barrier_overrides.R:140` point at a roxygen line and a column definition, not a `species_code` read (stale before this move).
- Installed at the tag into `~/Projects/repo/.rlib-644-v0613` (fresh alone, `R CMD INSTALL` from the detached worktree `~/Projects/repo/fresh-644-v0613`), run with `FRESH_GIT_SHA=50b4ba7c20845cefee921ad5152f13ea474b016e`; m4's shared library holds 0.61.2.
- origin/main moved to v0.112.4 (#645, #647) during the build; merged in, with move 45's backlog row back to `open` (the release it waited on is out).

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `cannot insert multiple commands into a prepared statement` (RPostgres `dbExecute()` with two statements) | One statement per call; BABL `default`'s classified copy made by hand with psql |
| `export` inside a backgrounded `&&` list did not reach the next background jobs | Set the variables before backgrounding |
