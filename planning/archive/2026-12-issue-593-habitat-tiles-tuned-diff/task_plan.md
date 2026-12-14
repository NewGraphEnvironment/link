# Task: Habitat map tiles: default against the tuned config on BULK and MORR, with a diff layer (#593)

The habitat tiles trial (#566) published one layer for BULK and MORR: `default`, from a 2026-11-03 build (link 0.78.2). The owner wants to see on the map what changes when the thresholds tuned against fish observations are used instead (owner, 2026-12-06): "We want layers of default vs tuned so we can see what changes. Either toggle or symbology that shows the diffs."

A browser map cannot join two tile sources segment by segment, so showing the change through symbology alone is hard. A layer that already carries the change per segment makes it one style rule.

## Context

The trial (#566, merged as v0.106.1) published one tiles layer for BULK and MORR: `default`
from a 2026-11-03 build (link 0.78.2). The owner (2026-12-06) wants to see what changes under
the tuned thresholds. At the plan gate the owner chose `default_tuned` (not `default_mad`), a
rebuild of `default` at the same commit (so every difference is the config), and a diff layer.
On builds at one commit (0.105.0) the two configs cut BULK and MORR into the same 71,399
segments (same `cut-full-top-5 acc-v9` tokens), so a per-segment join is exact.

## Decided at the gate (owner, 2026-12-06, in the pane, through AskUserQuestion)

- "Tuned" is `default_tuned`: knowledge's tuned thresholds on mean annual discharge (wet's, main
  stems filled), every group on `mad`.
- `default` is rebuilt at the same commit and its trial tiles replaced.
- A diff layer is built: a third PMTiles file, its own contract and key, not a change to v1.

Decided in the plan (mechanism, promoted class; one line of why each):
- Builds go into scratch schemas `zz593_default` and `zz593_default_tuned`, never the province
  schemas (`fresh_default` is one 241-group build).
- `default` is built by `study_area_run.sh` in closure mode (adds the line-rule groups once);
  `default_tuned`'s schema is seeded from it with `barriers_seed.R` (the #480 path: same
  `cut`/`acc` tokens), so its run models BULK and MORR only.
- The pre-run gate is overridden with `--pretest-note` naming this two-group trial in scratch
  schemas, as #480 did; the province's gate is untouched.
- Builds run from a clean detached worktree of main (0.106.1), with fresh 0.58.0 from the
  scratch library (the shared library holds 0.57.1), so they are nameable for PUBLISH.
- Diff layer content: per species modelled in a segment's group under both configs,
  `<sp>_spawning` and `<sp>_rearing` as +1 (gained in `default_tuned`), -1 (lost), 0 (same);
  plus `n_gained` and `n_lost` (cells) so a map can filter "anything changed". Every segment of
  the two groups is a feature (unchanged ones carry zeros), so the layer stands alone and a map
  filters on `n_gained + n_lost > 0`. Segment columns as tiles v1. Access is not in it: the two
  configs share `acc`, so access cannot differ (the builder refuses if it does).
- The diff's key: `tiles/diff/v1/<to>~<from>.pmtiles` (here `default_tuned~default`); listed in
  the manifest under its own `tiles_diff` list with both configs' parts as sources, the contract
  version and fingerprint, and build stamps, mirroring a tiles entry.
- The builder refuses rather than guess: a segment in one config with no match in the other,
  segment columns that differ, a species modelled in a group under one config only, or access
  that differs.

## Phase 1: build both configs (background, parallel with Phase 2)

- [x] Clean detached worktree of origin/main at 0.107.1 (`~/Projects/repo/link-593-build`, at `a3e0b879`).
- [x] `study_area_run.sh --focal=BULK,MORR --config=default --schema=zz593_default` (closure
      mode, `--pretest-note`, scratch fresh 0.58.0): run `20261207_002646-6bd601b4`, 13 groups
      (5 closure + 8 line-rule). KISP, KLUM, LSKE hit the 30 min bound (LSKE and KLUM beside another
      session's load, KISP alone for its last 20 min); re-modelled under the run at 90 min (KISP 5.5, KLUM 4.8, LSKE 7.2 min), then `--recompute-only` over
      all 13. Rows stamped `link_dirty` by run logs in the worktree root (findings): PUBLISH
      takes `LNK_PUBLISH_ALLOW`.
- [x] `barriers_seed.R --from=default:zz593_default --to=default_tuned:zz593_default_tuned
      --groups=LKEL,LNAR,MSKE,NASR,UNAR,USKE,WORC,ZYMO --targets=KISP,KLUM,LSKE,BULK,MORR`
      (the closure, not BULK and MORR: closure mode models it; findings).
- [x] `study_area_run.sh --focal=BULK,MORR --config=default_tuned --schema=zz593_default_tuned`:
      decisions read "no groups added"; run `20261207_033150-174f65e1`, 5 groups, 43 min, clean.
- [x] Check: same link sha `a3e0b879` and tokens `cut-full-top-5 acc-v9` in both; BULK 42,531
      and MORR 28,868 segments in each, none differing by line, measures, order or edge type;
      `default_tuned` clean, `default` dirty by logs only; GR values in findings (identical in
      both configs at 0.107.1).

## Phase 2: the diff layer (code)

- [x] `inst/extdata/tiles_habitat_diff_v1.yaml`: layer `habitat_diff`, segment columns,
      compared columns (`spawning`, `rearing`), bands and zooms as v1.
- [x] `R/lnk_tiles_diff.R`: `lnk_tiles_diff_build(conn, catalog, from, to, root, ...)`
      (exported, family export) reusing `.lnk_tiles_source_load()` (both configs into one
      scratch table), `.lnk_tiles_pivot_sql()`, `.lnk_segment_lines_sql()`,
      `.lnk_tiles_features_write()`, `.lnk_tippecanoe_version()`; its own pinned fingerprint;
      the refusals above; returns an entry like `lnk_tiles_build()`'s with `from`, `to`.
- [x] Manifest: a separate `tiles_diff` list, because every tiles helper keys on one
      `e$config` (`.lnk_manifest_tiles_set`, `_stale`, `_lost`, `.lnk_manifest_previous_tiles`).
      New `.lnk_manifest_tiles_diff_set()` and `_stale()` (sources equal both configs' parts);
      the key sits under `tiles/` but outside `tiles/v1/`, so v1's contract check skips it;
      export (`lnk_scenario_export.R` ~:1180, :1196, :1506) drops a diff's file and entry when
      either config is re-exported and carries it otherwise; PUBLISH's lost/redefined
      judgement and `.lnk_publish_refusals()` cover diff entries (dirty build, stale sources).
- [x] `lnk_catalog()`: a `tiles_diff` attribute. `habitat_publish.R`: BUILD
      `--tiles-diff=<to>~<from>` (after `--tiles`); PUBLISH puts, versions, lists as named
      (not stale), and reads back the diff entries; `verify_tree()` checks them.
- [x] Tests (`test-lnk_tiles_diff.R`, additions to the export/publish tests): SQL and refusals
      on a fixture table, manifest carry/drop/stale, publish stub S3 put and read-back; DB and
      tippecanoe tests skip as `test-lnk_tiles_build.R`'s do.
- [x] RUNBOOK §6d ("The tiles"): the diff layer. NEWS is written at the release by /gh-pr-merge in this repo
      (no development heading); `Bump: minor` in the PR body.

## Phase 3: export, tile, publish, read back

- [x] Seeded a root from `s3://fresh-bc/habitat-trial/fwa/v1`; BUILD
      `--configs=default:zz593_default,default_tuned:zz593_default_tuned --wsgs=BULK,MORR
      --tiles --tiles-diff=default_tuned~default` from a clean worktree at `70f3674b`: 3.0 min,
      all verify (`141db713`).
- [x] Read back at z14 (`check.R`): both configs 71,399 segments, 0 cells differ; the change
      layer equals the change computed from the schemas, 13,715 segments changed;
      `change_km.csv` by species, stage and group.
- [x] PUBLISH to the trial prefix, run by the owner past the dirty-build refusal
      (`LNK_PUBLISH_ALLOW`, auto mode refused the override): md5s equal, presigned 206,
      unsigned 403 (`90317f88`). PUBLISH's summary lines now name the change tiles.
- [x] Evidence README with the three keys, what each layer is, the grayling values used
      (GR is not modelled in BULK or MORR, so no file carries a GR column).

## Validation

- [x] Tests pass; `devtools::check()` 0 errors, 0 warnings, 3 notes all on files this branch does not
      touch; `lintr` on changed files against main: 2 added indentation lints, each the pattern its
      file already carries; `pkgdown::check_pkgdown()` no problems
- [x] `/code-check branch`: 9 rounds, ended on round 6's enumeration of Phase 3's claims
      (inside-a-fix yes), verdict at `d4a9fcc8`
- [ ] PWF checkboxes match landed work; `/planning-archive`; `/gh-pr-push`

## Owed at the end (reported, done after merge)

- [ ] Tell the Wedzin Kwa webmap (infrastructure repository; not edited here) the three keys
      and what each layer is.
- [ ] Drop `zz593_*` schemas, the build worktree and the scratch roots on the owner's word.
- [ ] When the trial ends, delete every object version under `habitat-trial/`.
