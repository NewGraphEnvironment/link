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

## Phase 1 measured (2026-12-03, this Mac)

Scratch libraries, each holding fresh alone (`R CMD INSTALL -l` from a worktree of the tag): `~/Projects/repo/.rlib-564-v0570` (v0.57.0, `cc56d6769d11fb7f1985c073bca2de0b4e7de5d4`) and `~/Projects/repo/.rlib-564-v0580` (v0.58.0, `6b13be42bf7850cdafc7be2c54db7ac6724a4047`). Link worktrees at `5c714fef`: `link-564-base` (as is) and `link-564-patched` (only `ref.linear_feature_id = p.ref_lfid AND` removed).

- **Red:** the overlap test from `link-564-patched` on fresh 0.57.0 fails at `tests/testthat/test-lnk_aggregate.R:219`: `got` 0.100 km, `want` 0.050 km (the point's upstream counted twice). The other 4 tests in the file pass (27 expectations).
- **Green:** the same test on this branch on fresh 0.58.0: 2 expectations, 2 passed, 0 skipped.
- **Floor proof:** (1) branch, fresh 0.58.0: `lnk_preflight_fresh()` `version` "0.58.0", `version_ok` TRUE, `ok` TRUE; (2) branch `load_all()` on fresh 0.57.0: `The package "fresh" (>= 0.58.0) is required.`; (3) `link-564-base` on fresh 0.57.0, `lnk_preflight_fresh(min_version = "0.58.0", quiet = TRUE)$version_ok`: FALSE.
- **Suite, branch on fresh 0.58.0** (`testthat::test_local()`, `NOT_CRAN=true`): 1723 tests, 0 failing, 11 skipped (3 in `test-lnk_fwapg_gate.R`, 6 in `test-lnk_pkg_git_state.R`, 2 in `test-pretest.R`, none of them the `none` re-check). "no fresh file mapped none is reached at the fresh DESCRIPTION pins" ran at the v0.58.0 pin: 2 passed.
- **Lint** on the three changed R files: 26 lints on each side, identical by file, linter and line text; none new.
- **`devtools::document()`:** no `man/` or `NAMESPACE` change.

## Phase 2 measured (2026-12-03, this Mac): nothing moves

Evidence and re-run command: `data-raw/logs/fresh_pin_564/README.md`.

- Arms A (`5c714fef`, fresh 0.57.0) and B (`59028b91`, fresh 0.58.0) identical over 426,821 per-point rows (every crossing of ADMS, BBAR, BULK under `default` and ADMS under `bcfishpass`, plus 23,442 synthetic points at overlap starts). Arm B 7.4 to 42.8 s, arm A 17.5 to 47.6 s, arm C 9.6 to 68.9 s; one run each in the order A, B, C with no cache control, so only "B no slower than C" holds (review round 2).
- Arm C (restriction removed, fresh 0.57.0) moved 33,791 rows, all at overlap points, never below A. BBAR's 4 real crossings at an overlap double exactly. 823 rows with an arm-A total of zero gained habitat, and ADMS SK `syn_700262505` did not move despite habitat above it: there the lower segment's `localcode` (…833729) differs from the upper's (…832756), so the extra `ref` row walks another set. The plan's "every overlap point with habitat moves" assumed a pure double; restated in `compare.R`.
- 54 persisted table-group digests and the output tokens identical before and after the pin.
- Overlap crossings: the pre-count from fresh's `crossings.csv` (288 in 115 groups; BBAR 5) is a proxy, because `.lnk_crossings_union()` rebuilds `crossings` from the primitives (R/lnk_crossings_union.R:120); the builds hold ADMS 3, BBAR 6, BULK 0. That also settles review finding 19: the `none` row is right in effect.
- The before step's quiet gate passed at 22:20:50 UTC, in the base suite's last idle minutes (it ended about 22:22); builds are deterministic, and the arms ran after.
- `compare.R` counts came back as `integer64` and read as raw bits; cast to `int` in SQL before the compare ran.

## Pre-run gate pick at the reviewed head (2026-12-03 23:27 UTC)

`R_LIBS=<v0.58.0 scratch lib> bash data-raw/pretest_run.sh --config=default --schema=fresh_default --pick-only` (bash 5; macOS bash 3.2 is refused) exited 0 with no unmapped file across `4dfbfa49..HEAD` (137 changed files; inputs crossings, dams, gradient, near_river_conn, obs_upstream, observations, segments). Pick: QUES, BULK, SETN, LFRA, TOAD, OKAN, HARR, TAKL, UPCE, HORS, SAJR (the same eleven as at 0.90.0 and 0.97.0). Changed and not exercised: `data-raw/schema_consolidate.R`, `data-raw/study_area_run.sh`, `data-raw/wsg_recompute_one.R`, `R/lnk_access.R`. The full gate stays owed to move 17's launch.

`test-pretest.R` re-run on the clean tree: 36 tests, 0 failing; "pretest_check.R clears a run only on a passing record…" (skipped on the dirty tree in Phase 1) ran; the one skip is "the launch check asks an every-input history…", which skipped on base too.

Code-check: 3 rounds, ended by round 3's enumeration of the 65 sentences the branch wrote or changed. Round 3's two fixes (the preflight comment, BBAR's tie-break) were checked against round 3's own evidence, not by a fourth reviewer.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `count(*)` as `integer64` read as raw bits in `compare.R` | `count(*)::int` in the SQL |
| `compare.R` stopped: ADMS SK overlap point with habitat did not move in arm C | the other segment carries another `localcode`; check restated (moves only at overlaps, never below A) |
