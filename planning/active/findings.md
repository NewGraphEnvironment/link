# Findings — Backlog move 20: The PSCIS placement in the persist schema (#532)

## Issue context

**If we do it:** a reader of a persisted build finds where link placed each PSCIS assessment, so a check joining PSCIS fields to segments uses link's own placement. **If we never do:** each reader reproduces `.lnk_pipeline_pscis_build()`'s match in its own SQL and drifts from it whenever the snap or the pick changes.

Move 20 of link's backlog, `planning/backlog.md`. Waits on nothing.

### Batch 28: The PSCIS placement in the persist schema

**Why here:** one persisted table and its init; the knowledge repository's PSCIS gradient check measured its crossings on a stand-in for it.

**Touches:** `R/lnk_pipeline_pscis_build.R`, `R/lnk_persist_init.R`, `R/lnk_persist_write.R`.

**Decided at the gate:** the table's name (`pscis` or `crossings_pscis`) and key.

| issue | title |
|---|---|
| #529 | Keep the PSCIS placement in the persist schema |

### #529's ask

Keep `<schema>.pscis` (or a `crossings_pscis` beside `barriers_pscis_unified`) in the persist schema: `stream_crossing_id`, `watershed_group_code`, `linear_feature_id`, `blue_line_key`, `downstream_route_measure`, `distance_to_stream`, `modelled_crossing_id`, `name_score`, `width_order_score`, and whether the row came from the snap or the xref, written with the run's `run_uid` like the other persisted tables. Its reader compares crew-measured stream slope at assessed crossings with link's segment gradient; until this lands it reproduces link 0.78.2's match.

## What the code holds (2026-11-29, origin/main `67e164ae`)

- `<working>.pscis` is `pscis_picked` filtered to the group (Step 4b), so snap rows carry every column of `pscis_streams_150m`: `blue_line_key` (renamed from the snap's `snapped_blue_line_key`), `distance_to_stream`, `name_score`, `width_order_score`, `modelled_crossing_id`, `geom_snapped` and more. The docstring still says `snapped_blue_line_key`.
- The Step 5 xref INSERT names 12 columns and leaves the scores NULL; nothing records which path a row came from.
- `stream_crossing_id` is unique within a group's table after Steps 4c, 4d and the xref `DISTINCT ON`.
- `barriers_pscis_unified` in every persist schema is a **view** (`relkind = 'v'`) over `barriers`, not a table: the issue's "only `barriers_pscis_unified` reaches the persist schema ... keyed by `barriers_pscis_unified_id`" reads it as a table.
- `barriers.id_barrier` is `aggregated_crossings_id::text`, which is the raw `stream_crossing_id` for PSCIS rows (`lnk_barriers_unify()`), so a placement row is joinable to its barrier.
- **No persisted table carries `run_uid`.** Every per-group table is keyed by `watershed_group_code`; a build is named by the group's newest `<schema>.log` row. The issue's "like the other persisted tables" does not hold.
- The persist core set lives in two lists, `consolidate_persist_core` and `_HOSTS_PERSIST_CORE`, held equal by `test-study_area_hosts.R`. Consolidate refuses a destination missing a core table and skips, with a NOTE, a source missing one.
- No table named `pscis` or `crossings_pscis` exists in `fresh`, `fresh_default`, `fresh_default_minimal` or the scratch persist schemas on the local fwapg.
- The knowledge check (closed, outcome in its PR) reads a placement that "reproduces link 0.78.2's PSCIS match", the published build's; whether it reads the database or the export decides whether the export must carry the table (Open decision 3).

## Measured at the proof (2026-11-29)

- The shared R library held fresh 0.57.0 (installed 2026-11-25) against the 0.56.0 pin, and link#533 (fresh 0.57.0) was working on the same machine, so the proof read 0.56.0 from a scratch library.
- Placement shares: ATNA 2 snap / 2 xref, ADMS 69 / 0, BULK 102 / 1,462. ATNA holds 203324 (both ids) and 203322 (CSV row under BELA).
- The negative harness exits 1 on a one-host run for 6a and 6c by design (skips counted as failures); every other case answered right.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Docs stated QUES 17103605 and 17103760 land in ALBN (from the plan review reading the CSV); neither is in the local PSCIS, so no build places them (review round 3) | Kept only the measured BELA 203322 example; Step 5's doc says when a CSV row places nothing |
| `lnk_persist_write()` refused a bad working pscis after replacing other tables (review round 1) | Probe and refusal moved before the first DELETE (`df6de39b`) |
