# Task: Backlog move 20: The PSCIS placement in the persist schema (#532)

**If we do it:** a reader of a persisted build finds where link placed each PSCIS assessment, so a check joining PSCIS fields to segments uses link's own placement. **If we never do:** each reader reproduces `.lnk_pipeline_pscis_build()`'s match in its own SQL and drifts from it whenever the snap or the pick changes.

One batch (28), one member: #529, "Keep the PSCIS placement in the persist schema". Touches `R/lnk_pipeline_pscis_build.R`, `R/lnk_persist_init.R`, `R/lnk_persist_write.R`, plus the two lists of persist tables the drivers keep (`data-raw/schema_consolidate.R`, `data-raw/study_area_hosts.sh`), `data-raw/study_area_verify.sql` with its negative harness, and `data-raw/habitat_variants_build.R`'s reuse of old working schemas.

## Decided at the gate

No plan gate in this pane: this park was dispatched by a running coordinator, and the coordinator's plan gate (or the owner) approves it at the resume. The decisions below are mechanism, decided in the plan (2026-11-29, the planning session) and corrected by the Plan review (`review-plan.md`); the stored-data shape is under "Open decisions".

- **Where the match source comes from.** The working `<working>.pscis` gains a `match_source` text column, `snap` for every row Step 4b creates from `pscis_picked` and `xref` for every row the Step 5 xref insert adds (the insert names its columns, so it must list `match_source`). Two values, as the issue asks; which xref branch is not kept. Set in the build, never re-derived at persist. Xref rows leave both scores NULL; the docs say so.
- **Persist like the other per-group tables.** A `cols_pscis` named vector in `R/lnk_persist_init.R` drives both the DDL and the INSERT projection. `lnk_persist_write()` copies it beside the `barriers` block, probe-gated (only when `<working>.pscis` exists), DELETE by group then INSERT with `WHERE watershed_group_code = <aoi>` as the near-river block does. `lnk_persist_init()` validates and creates it with a `pscis_wsg_idx`. A new table: no migration.
- **A working table built before this release** (the variants harness reuses kept focal working schemas, `habitat_variants_build.R` calls `lnk_persist_write()` on them) has no `match_source`. The persist reads the working table's columns from the catalog and projects `NULL::text` for a missing `match_source`, rather than failing every old base. (Review G1, option a.)
- **It is a core persist table.** `consolidate_persist_core` (`data-raw/schema_consolidate.R`) and `_HOSTS_PERSIST_CORE` (`data-raw/study_area_hosts.sh`) both gain it (a test holds them equal), so consolidate copies it and a worker's partial groups drop it. The host baseline and the worker-rows pre-flight read only `streams` and `streams_mapping_code`, so neither counts the new table.
- **Consolidating from a source without the table** (an old leftover worker schema) skips it with consolidate's NOTE and leaves the destination's placement rows for those groups uncleared beside a replaced `barriers`. Same-release hosts make it unreachable in a driver run, and the destination-newer refusal covers the rest; documented in the RUNBOOK, not guarded. (Review G2.)
- **Verify checks, gated on a parameter.** `study_area_verify.sql` gains `-v pscis_from=<version>`, wired like `holder_from`, judging only the run's groups whose newest finished build is at that version or later and printing how many it judged. For judged groups it raises when: a persisted `barrier_source = 'PSCIS'` barrier has no placement row (`barriers.id_barrier` is the raw `stream_crossing_id` for PSCIS rows); a placement's `linear_feature_id`, `blue_line_key` or `downstream_route_measure` differs from its barrier's (equal by construction today, and what the reader relies on); or one `stream_crossing_id` is placed in two judged groups (the key forbids a repeat within a group, so that check would never fire; two groups is what the key does not prevent). An assessment that is not a barrier is checked only by the two-group check. (Review A1-A3.)
- **The gate's default and the version bump.** The default `pscis_from` is the next minor (0.96.0), written in the PR; the PR body says the merge must tag that version or the default moves with it. Proof builds log 0.95.1 and pass `-v pscis_from=0.0.0`.
- **The issue body's premise, corrected in findings, not in code.** `barriers_pscis_unified` in a persist schema is a view over `barriers`; no persisted table carries `run_uid` (Open decisions, 2).
- **Some xref placements land outside their CSV row's group** (BELA 203322 in ATNA; QUES 17103605 and 17103760 would land in ALBN, but neither is in this database's PSCIS, review round 3): they take the group of their crossing or line, as `barriers` does. The RUNBOOK says so, since a reader joining the CSV by its group code would mismatch.
- **The stale docstring** of `.lnk_pipeline_pscis_build()` (it names `snapped_blue_line_key`; the table holds `blue_line_key`) is fixed in Phase 1.
- **No token or `config_hash` moves;** the pretest map already covers every `R/` and driver file touched. Phase 4 proves every existing persisted table digests identical.
- **The table's shape (decision 1, owner: a, 2026-11-29).** `<schema>.pscis`, primary key `(stream_crossing_id, watershed_group_code)`, columns exactly the issue's list: `stream_crossing_id integer`, `watershed_group_code varchar(4)`, `linear_feature_id bigint`, `blue_line_key integer`, `downstream_route_measure double precision`, `distance_to_stream double precision`, `modelled_crossing_id integer`, `name_score integer`, `width_order_score integer`, `match_source text`. No `geom`.
- **No `run_uid` column (decision 2, owner: a, 2026-11-29).** A reader joins `<schema>.log` by group, as for every other persisted table.
- **The export does not carry the table in this move (decision 3, owner: a, 2026-11-29).** If wanted, it is its own issue naming move 20, placed nowhere in the backlog file.

## Phase 1: Record the match source in the working table

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 532 532-backlog-move-20-the-pscis-placement-in-t --batch 28` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] Failing tests first (`tests/testthat/test-lnk_pipeline_pscis_build.R`): the Step 4b SQL selects `'snap'::text AS match_source`, the xref INSERT lists `match_source` and writes `'xref'`; a live test (`skip_if_no_db()`) builds a small group with an xref row, including one xref row with both ids set (pass a synthetic `loaded$pscis_modelledcrossings_streams_xref`), and reads `snap` / `xref` back.
- [x] `R/lnk_pipeline_pscis_build.R`: Step 4b `SELECT *, 'snap'::text AS match_source`; the xref INSERT's column list and both branches carry `'xref'`. Fix the docstring's output-column list (`blue_line_key`, the scores, `match_source`, NULL scores on xref rows).
- [x] Confirm nothing reading `<working>.pscis` selects `*` positionally (`.lnk_crossings_union()` names its columns; grep the rest).

## Phase 2: Persist the table

- [x] Failing tests first: `test-lnk_persist_init.R` (the DDL with the decided key and `pscis_wsg_idx`; add `pscis` to the no-lock test's table list), `test-lnk_persist_write.R` (DELETE by group then INSERT of `cols_pscis` with the group filter; skipped when the working table is absent; `NULL::text` for a working table without `match_source`), `test-schema_consolidate.R` (add `pscis` to the `fresh` fixture), `test-study_area_hosts.R` (the two core lists stay equal).
- [x] `R/lnk_persist_init.R`: `cols_pscis` (decision 1's shape), validate, `CREATE TABLE IF NOT EXISTS`, index.
- [x] `R/lnk_persist_write.R`: the block beside `barriers`.
- [x] `data-raw/schema_consolidate.R` `consolidate_persist_core` and `data-raw/study_area_hosts.sh` `_HOSTS_PERSIST_CORE`: add the table.
- [x] Roxygen of the exported `lnk_persist_init()` and `lnk_persist_write()` names the new table; `devtools::document()` regenerates their man pages.

## Phase 3: Verify the persisted placement

- [x] `data-raw/study_area_verify.sql`: `-v pscis_from=` (default `0.96.0`) and the three checks in "Decided at the gate", printing how many groups were judged; a schema with no `pscis` table is noted, not raised.
- [x] `data-raw/study_area_verify_negative.sh`: `PSCIS_FROM` like `HOLDER_FROM` (proof builds pass `0.0.0`); SETUP copies `pscis` and skips the new cases when the source schema has none; one case each that must fail (a deleted placement row, a moved measure, one assessment copied into a second group) and the clean case that must pass. Restore each defect and watch it go red.

## Phase 4: Prove it on three groups

- [x] On this host's local fwapg, model ADMS, BULK (1,398 xref rows by modelled crossing, 105 by line) and ATNA (a both-ids xref row, and a placement from another group's CSV row) under `default` into two scratch schemas: one from a worktree at `origin/main`, one from this branch at a committed, clean tree. One build at a time, the groups in the same order in both, since both use `working_<wsg>`; no other session building these groups.
- [x] Each build with `LNK_RUN_UID` and `LNK_RUN_LABEL` set and the drivers' statement timeout, then `wsg_recompute_one.R` per group, so `study_area_verify.sql` finds the run and its recompute.
- [x] Right after each branch build, compare the persisted `pscis` with that group's working `pscis` (before the next build overwrites it): equal rows.
- [x] Every persisted table but the new one digests identical between the two schemas (`data-raw/logs/snap_tie_478/compare_builds.R` as the template: `log*` tables and run-stamp columns out); every `xref` row's `stream_crossing_id` is in the bundle's xref CSV and no `snap` row's is; `study_area_verify.sql` passes on the branch schema with `-v pscis_from=0.0.0`, `expected_n=3` and the run's `run_uid`, and prints three groups judged.
- [x] Record it in `data-raw/logs/pscis_persist_529/` (scripts, CSVs, a README with the stamps).

## Phase 5: Documentation and release notes

- [x] RUNBOOK: the PSCIS pick paragraph says where the placement is persisted, what `match_source` means, that xref rows carry no scores and can land in another group than their CSV row; the consolidate core list gains it with the old-source caveat; §7 says an old variants base persists `match_source` NULL.
- [x] NEWS bullet under the development heading; no version change (the PR body carries `Bump: minor` and says the merge must tag 0.96.0, the verify's default `pscis_from`).
- [x] CLAUDE.md status block for the move (what landed, what is owed, facts not worth re-deriving).

## Owed at the end (reported, done after merge)

- [ ] The pre-run gate runs again before the next provincial run (`R/` and the drivers changed).
- [ ] Persisted groups gain `pscis` rows only when re-modelled: the next provincial run fills every group.
- [ ] `lnk_persist_init()` on every persist schema that receives a consolidate outside a driver run: a source initialised at this release refuses into a destination without the table.
- [ ] Tell the knowledge repository's PSCIS gradient check that the placement is persisted, so its stand-in can read it after that run.
- [ ] Drop the Phase 4 scratch schemas and worktree.

## Validation

- [x] Tests pass (`devtools::test()` 0 failed / 6,983 passed / 5 skipped; `devtools::check()` 0 errors, 0 warnings, 3 notes none in this branch's files)
- [x] `/code-check branch`: five rounds, ended by enumeration of the 104 prose sentences (`review-verdict.md`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Verification: Phases 1 and 2 by unit tests (SQL emitted, mocked) and the live PSCIS test; Phase 3 by the negative cases, each shown to fail with its defect restored; Phase 4 by digests of every existing persisted table, persisted against working rows per group, and the verify script on the branch build judging all three groups. `devtools::test()`, `lintr::lint_package()` per file and linter against `origin/main`, and `devtools::check()` before the PR.
