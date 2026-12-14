# Findings — Habitat map tiles: default against the tuned config on BULK and MORR, with a diff layer (#593)

## Issue context

## Problem

The habitat tiles trial (#566) published one layer for BULK and MORR: `default`, from a 2026-11-03 build (link 0.78.2). The owner wants to see on the map what changes when the thresholds tuned against fish observations are used instead (owner, 2026-12-06): "We want layers of default vs tuned so we can see what changes. Either toggle or symbology that shows the diffs."

A browser map cannot join two tile sources segment by segment, so showing the change through symbology alone is hard. A layer that already carries the change per segment makes it one style rule.

## Decisions (owner, 2026-12-06, at the plan gate)

- **"Tuned" is `default_tuned`:** knowledge's tuned thresholds (BT, CH, CO, GR, ST), with stream size read from mean annual discharge (wet's, main stems filled). Not `default_mad`, which keeps `default`'s thresholds and only changes the size model.
- **`default` is rebuilt too**, at the same commit as `default_tuned`, and its tiles in the trial prefix are replaced. A diff against the 0.78.2 build would mix 32 releases of code changes (0.78.2 to 0.106.0) (access rules, the record rule, lifts) with the config change. On builds at one commit (0.105.0) the two configs cut BULK and MORR into the same 71,399 segments (same `cut-full-top-5 acc-v9` tokens), so a join on `(blue_line_key, downstream_route_measure)` is exact.
- **A diff layer is built:** a third PMTiles file in the trial prefix, one feature per segment, giving per species whether spawning and rearing were gained (+1), lost (-1) or unchanged (0) going from `default` to `default_tuned`, built from both configs' published parts. It is a new published file with its own contract and key, not a change to tiles contract v1.

## Proposed

- [ ] Build BULK and MORR under `default` and `default_tuned` at one clean commit of `main`, each into a persist schema of its own (with the groups each one's barrier walk reads), not into the province schema `fresh_default`.
- [ ] Export both configs into a root seeded from the trial prefix, build both configs' tiles, and PUBLISH to `s3://fresh-bc/habitat-trial/fwa/v1`.
- [ ] The diff layer: its contract, its builder (from the two configs' parts in a catalog, as `lnk_tiles_build()` reads one config's), a manifest entry naming its sources, and PUBLISH carrying it (put, version, never deleted as stale while listed).
- [ ] Read back as #566 did: each tiles file at z14 against its database rows (the diff file against the two schemas' flags), and each downloaded file's md5 against the manifest.
- [ ] Say which grayling values the `default_tuned` build used: backlog move 33 (#583) is changing grayling's thresholds.

## Owed after merge

- Tell the Wedzin Kwa webmap (the infrastructure repository) the three keys and what each layer is.
- When the owner ends the trial, delete every object version under `habitat-trial/` (no noncurrent-expiry rule covers it).

## Not in scope

The province publish (#577); any change to tiles contract v1; changing what `default` or `default_tuned` read.


## Segment identity across the two configs (measured on m4, 2026-12-06)

At link 0.105.0, `default` and `default_tuned` builds of BULK and MORR (`zz480_default`, `zz480_default_tuned`)
cut identical segments: 71,399 each, 0 mismatches on (blue_line_key, downstream_route_measure,
watershed_group_code, length within 1 mm). Tokens `cut-full-top-5 acc-v9` on both; `grad-seg` with `q-fwapg`
against `q-wet-fill`. So the diff layer can join on (blue_line_key, downstream_route_measure); the builder still
refuses where the sets differ.

## Grayling values the builds read (main at 0.107.1, `a3e0b879`)

#583 (0.107.0) landed before the builds, so both configs' GR rows are identical at 0.107.1: spawn gradient max
0.0249, spawn width min 3, spawn MAD min 0.2, rear gradient max 0.0549, rear width min 1.5, rear MAD min 0.021. A GR
difference in the change tiles therefore comes from the model (`default_tuned` puts every group on `mad`, over wet's
filled discharge) and not from a GR threshold. Read `log_parameters_habitat_thresholds` of the builds to confirm.

## PR #594 touches PUBLISH

Backlog move 35 (PR #594, PUBLISH's pool on a free port) changes `R/lnk_publish.R` / `data-raw/habitat_publish.R`,
which Phase 2 also changes for `tiles_diff`. Merge main in before the PR if it lands first.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| A build of BULK or MORR recreates `working_<wsg>`, which #584's session keeps (`LNK_KEEP_WORKING=1`) for its counts | stopped the first run after it touched only `working_lske`; asked #584's session for a window before building again |
| `barriers_seed.R` from `zz480_default` refused: line-rule groups' builds not `default` as now (config_hash moved after 0.105.0) | model the 8 under `default` in this run; seed `default_tuned` from `zz593_default` |

## The `default` build's statement-bound hits (2026-12-07)

Run `20261207_002646-6bd601b4` (m4, link 0.107.1 `a3e0b879`): KISP, KLUM and LSKE each hit the
30 min statement bound in fresh's near-river walk (`CREATE TEMP TABLE pg_temp.frs_near_river_walk`),
#487's stall shape: LSKE and KLUM while another session's build loaded the same database; KISP's
statement began under that load, and its samples read no other active session for its last 20 min. Stall samples:
`data-raw/logs/study_area_run/20261207_002646_stall_{KISP,KLUM,LSKE}.tsv` in the build worktree.
The other ten groups finished. Recovery: re-model the three under the run_uid with a longer bound,
then `--recompute-only` over all 13 groups. Belongs in the evidence README, and as a stall
instance in #487's body.

## The `default` build is stamped dirty by run logs, not code (2026-12-07)

All 17 `zz593_default.log` rows (13 groups; four are timed-out or stopped attempts) and 23 `log_recompute` rows read `link_dirty` TRUE at
`a3e0b879`. The only untracked files outside `data-raw/logs/` were the driver logs written to the
build worktree's root (`run_default*.log`, `remodel_*.log`, `recompute_default.log`); `lnk_stamp()`
counts any path but `data-raw/logs`. Moved out before the `default_tuned` build. The recompute's
groups finished: KISP, KLUM and LSKE re-modelled in 5.5, 4.8 and 7.2 min with nothing else loading
the database, then `--recompute-only` over all 13 (five line-rule groups recomputed unchecked).
PUBLISH of `default` therefore needs `LNK_PUBLISH_ALLOW` with that reason (decided: a rebuild
costs over an hour for a stamp the code does not move). Lesson: write run logs outside the tree.

## Closure mode models the whole closure, so the seed's targets are the closure (2026-12-07)

The plan said `default_tuned`'s run would model BULK and MORR only. `study_area_run.sh --focal`
models the closure (LSKE, KLUM, KISP, BULK, MORR) whatever the schema holds; `--wsgs=` is for
`--recompute-only`. A seed with `--targets=BULK,MORR` loaded only BULK's dependencies, so the
preflight added LNAR, NASR, UNAR (read by KISP) and WORC (read by LSKE). `barriers_seed.R` refuses a
group named in both `--groups` and `--targets` (the first seed did load KISP, KLUM and LSKE, which
the run then re-modelled). Seeding the 8 line-rule groups with
`--targets=KISP,KLUM,LSKE,BULK,MORR` left the preflight reading "no groups added".
