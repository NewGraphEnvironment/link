# Findings — Backlog move 31: fresh 0.58.0, and lnk_aggregate() without its own segment pick (#571)

## Issue context

**If we do it:** link runs at fresh's latest release, whose `frs_aggregate()` places each point on one segment itself, so `lnk_aggregate()` drops its own fix for the double count, and move 17's provincial builds run at the pinned fresh. **If we never do:** link stays on fresh 0.57.0, `lnk_aggregate()` keeps a restriction fresh now makes redundant, and the next fresh pin carries a larger jump.

Backlog move 31 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 31.

### Batch 41: fresh 0.58.0, and the aggregate's own segment pick

**Why here:** one fresh pin, and the pin carries the fix #564 waits on. fresh v0.57.2 makes `frs_aggregate()` place each point on one segment, with the pick `lnk_aggregate()` already makes (the highest start, then the lowest id), so dropping link's restriction should move no per-crossing row. v0.57.3 changes documentation only; v0.58.0 returns 2D geometry from fresh's readers, makes the scratch schema settable through `options(fresh.schema_working)` and adds `frs_db_query(params)`; none of it reaches a link call.
**Touches:** `DESCRIPTION`, `R/lnk_aggregate.R`, `tests/testthat/test-lnk_aggregate.R`, `R/lnk_preflight_fresh.R`, `tests/testthat/test-lnk_preflight_fresh.R`, `RUNBOOK.md`, `CLAUDE.md`, `NEWS.md`, a new `data-raw/logs/fresh_pin_564/`
**Decided at the gate:** pin v0.58.0 unless a persisted digest moves, then v0.57.3; a per-crossing row that moves is a defect to find. Keep the overlap test as the guard on fresh's resolution. The pre-run gate is owed after the merge, before the next provincial run. Moves 17, 29 and 32 wait on this move.

| issue | title |
|---|---|
| #564 | Drop lnk_aggregate()'s ref_lfid restriction once fresh resolves the point's segment |

### #564

`lnk_aggregate()` restricts `frs_aggregate()`'s `ref` to one segment per point with `ref.linear_feature_id = p.ref_lfid` in `where`, because `frs_aggregate()` joined every FWA segment whose range held the point, and a point where two segments overlap counted everything upstream twice (#478). fresh's segment-placement fix (v0.57.2) resolves `ref` inside `frs_aggregate()` to one segment per point, with the rule link already uses. Once the pin reaches it: drop the restriction; keep `ref_lfid` only if something else reads it; keep the overlap test as the guard on fresh's resolution. Until the pin moves the restriction must stay.

## What the exploration read (2026-12-03)

- fresh v0.58.0 `R/frs_aggregate.R`: `CROSS JOIN LATERAL (... ORDER BY s.downstream_route_measure DESC, s.linear_feature_id LIMIT 1) ref` over `[downstream, upstream)`. link's own pick (R/lnk_aggregate.R:192-205) is the same rule. fresh's `where` doc now names `ref` as the point's one segment, so `upstream_where`'s `ref.wscode_ltree` / `ref.localcode_ltree` stay valid.
- `ref_lfid`, `ref_wscode`, `ref_localcode` are read by `.lnk_aggregate_barrier_pairs()` (R/lnk_aggregate.R:377-383), so the resolution stays.
- fresh's `R/` diff v0.57.0..v0.58.0: 16 files (frs_aggregate, frs_barriers_minimal, frs_break, frs_channel_width, frs_db_conn, frs_db_query, frs_feature_find, frs_feature_index, frs_habitat, frs_habitat_overlay, frs_lake_fetch, frs_network_features, frs_stream_fetch, frs_watershed_at_measure, frs_wetland_fetch, utils).
- link passes `to` to `frs_point_snap()`, `frs_break_find()` and `frs_barriers_minimal()`; no `frs_habitat()` call in `R/`.
- The four pinned internals' leading formals are identical at v0.57.0 and v0.58.0.

## Errors Encountered

| Error | Resolution |
|-------|------------|
