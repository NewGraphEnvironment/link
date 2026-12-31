# bcfp ↔ link table relationship map

**Verified:** 2026-11-29 · **Issues:** #154, #277, #478, #158 (the crossings build), #341 (barrier rules) ·
**Produced by:** a read of `R/lnk_crossings_union.R`, `R/lnk_crossings_apply_overrides.R`,
`R/lnk_pipeline_pscis_build.R` and `R/lnk_pipeline_crossings.R`; of `model/01_access/sql/load_crossings.sql` and `db/schema.sql` in a local bcfishpass checkout (`7f444f1b`, not the pinned reference build); and a read-only query of two local working schemas. Not re-checked: the sources table's falls and observations rows, and the CSV table's "When applied" cells for `lnk_pipeline_prepare` / fresh. The 2026-05-10 hypotheses for BULK's extra modelled crossings and the open-work list were deleted (resolved by the snap, pick and match rebuild in `R/lnk_pipeline_pscis_build.R`).

How bcfishpass assembles `bcfishpass.crossings`, and how link reproduces it. It exists so a per-group
difference in barrier or mapping-code counts can be traced to a table and a rule rather than to SQL
details. The reference is bcfishpass's `model/01_access/README.md`, `pscis/README.md` and
`modelled_stream_crossings/README.md`.

## Sources (raw inputs)

| Source | bcfishpass pulls via | link pulls via | Notes |
|---|---|---|---|
| 4 PSCIS BCDC views (assessment, design proposal, habitat confirmation, remediation) | `pscis.sh` loads all four and combines them into `pscis_points_all` | `snapshot_bcfp.sh` loads all four into `whse_fish.pscis_*`, but `lnk_pipeline_crossings()` reads only `pscis_assessment_svw` (its `pscis_table` default) | read: the other three views are loaded and unused |
| Modelled stream crossings (bchamp gpkg, roads ∩ FWA) | refreshed periodically into `bcfishpass.modelled_stream_crossings`, keeping a stable `modelled_crossing_id` | `snapshot_bcfp.sh` loads it into `fresh.modelled_stream_crossings` | |
| CABD dams (CABD public API, BC filter) | `load_dams.sql` from `cabd.dams` | `snapshot_bcfp.sh` loads `cabd.dams`; `lnk_pipeline_prepare()` snaps and filters it into `<schema>.dams` | |
| Observations (bchamp parquet) | `bcfishobs/process.sh` → `bcfishpass.observations` | `snapshot_bcfp.sh` loads `bcfishobs.observations` | |
| Falls | bcfishpass's `load_falls.sql` | fresh's `falls.csv` | not re-checked here |
| User-curated CSVs | `bcfishpass/data/` | each bundle's `overrides/`, kept equal to bcfishpass's copy by `data-raw/sync_bcfishpass_csvs.R` (the weekly workflow) | |

## User-curated override and cross-reference CSVs

link and bcfishpass read the same files; link redistributes them under its bundles.

| CSV | What it does | bcfishpass applies it | link applies it |
|---|---|---|---|
| `pscis_modelledcrossings_streams_xref.csv` | force-matches a PSCIS crossing to a modelled crossing, a stream, or nothing | `04_pscis.sql` writes its rows into `bcfishpass.pscis` first | `.lnk_pipeline_pscis_build()` step 5 overrides the snap's match and adds PSCIS rows the snap missed |
| `user_pscis_barrier_status.csv` | overrides a PSCIS crossing's `barrier_status` | the PSCIS branch's CASE in `load_crossings.sql` | `.lnk_crossings_apply_overrides()`, an UPDATE after the union |
| `user_modelled_crossing_fixes.csv` | `structure` of `OBS` (bridge), `NONE` (no crossing), `CBS` (culvert) or another value | `load_crossings.sql` keeps a modelled crossing only where `structure` is NULL or `OBS`, and sets `barrier_status` | `.lnk_crossings_union()` applies the same filter (a blank `structure` counts as NULL); `.lnk_crossings_apply_overrides()` flips `OBS` rows to PASSABLE |
| `user_barriers_definite.csv`, `user_barriers_definite_control.csv` | user-added barriers; rows observations may not override | bcfishpass's `barriers_user_definite.sql`, gated per species | `lnk_pipeline_prepare()` |
| `user_habitat_classification.csv` | habitat eligibility per segment range | `load_habitat_known.sql` | `lnk_pipeline_classify()` hands it to fresh's overlay |
| `wsg_species_presence.csv` | which species exist per group | read at model selection | `lnk_presence()` (salmon and char groups expand) |
| `cabd_exclusions`, `cabd_blkey_xref`, `cabd_passability_status_updates`, `cabd_additions` | CABD dam edits | `load_dams.sql` | `lnk_pipeline_prepare()` mirrors it |

**Left out (2026-12-17, link#611): `user_crossings_misc.csv`.** bcfishpass adds its 42 rows (31 culverts, 10 natural obstructions, 1 weir, in 14 groups) to `crossings`; link's bundles do not carry the file, on the owner's decision. Above them bcfishpass reads a crossing below where link may read none: 275.9 km above the culverts and 289.5 km above the natural obstructions read no human-made barrier in link's 0.78.2 `default` build. Evidence: `data-raw/logs/crossings_misc_611/`.

## bcfishpass's crossings build

`bcfishpass.crossings` is one table filled by five `INSERT … ON CONFLICT DO NOTHING` statements,
and the conflicts are the dedup.

Constraints on the table (`db/schema.sql`): primary key `aggregated_crossings_id` (text); unique
`(blue_line_key, downstream_route_measure)`, `modelled_crossing_id`, `stream_crossing_id` and
`user_crossing_misc_id`. An insert that would break any of them is silently dropped.

| Step | Inserts | `aggregated_crossings_id` |
|---|---|---|
| 1 | PSCIS rows that carry a `modelled_crossing_id`, claiming that id and taking road tenure from the modelled side | `stream_crossing_id` |
| 2 | PSCIS rows with no modelled crossing | `stream_crossing_id` |
| 3 | CABD dams | `cabd_id` |
| 4 | user misc crossings | `user_crossing_misc_id` + 1,200,000,000 |
| 5 | modelled crossings: `WHERE (f.structure IS NULL OR coalesce(f.structure,'CBS') = 'OBS') AND p.stream_crossing_id IS NULL` | `modelled_crossing_id` + 1,000,000,000 |

A modelled crossing is therefore dropped when (1) a PSCIS row already holds its `modelled_crossing_id`,
(2) an earlier row holds its `(blue_line_key, downstream_route_measure)`, or (3) a user fix other than
`OBS` names it.

## link's crossings build

`.lnk_crossings_union()` builds `<schema>.crossings` as `CREATE TABLE AS … UNION ALL`, with no unique
constraints and no `ON CONFLICT`, so every dedup is written into the SQL or done before it.

- **PSCIS branch:** reads `<schema>.pscis`, which `.lnk_pipeline_pscis_build()` makes: a multi-stream
  snap within 150 m, name and width-order scores, one modelled crossing per PSCIS per stream, a per-PSCIS
  pick through `fresh::frs_candidates_pick()`, a 5 m cluster dedup, a
  `(blue_line_key, downstream_route_measure)` dedup among the PSCIS rows (step 4d, mirroring the table's
  unique constraint), then the cross-reference overrides. The pick's tie rules are in `research/crossing_snap.md`.
- **CABD branch:** reads `<schema>.dams`; `passability_status_code` maps to `BARRIER`, `POTENTIAL`,
  `PASSABLE` or `UNKNOWN`. The code read is the one after `cabd_passability_status_updates.csv`, where
  bcfishpass's `load_crossings.sql` reads the raw `cabd.dams` code and applies the updates to
  `bcfishpass.dams` only (`smnorris/bcfishpass@620dbe4`). On 2026-10-23 the two rows of that file that
  match a dam in CABD already carried its code there, so nothing differed; a matching row added later could.
- **Modelled branch:** keeps a modelled crossing only if its `modelled_crossing_id` is absent from
  `<schema>.pscis` (the snap-derived and cross-reference matches together, as bcfishpass's step 1 claim
  is) and its fix `structure` is blank or `OBS`. `barrier_status` is `PASSABLE` for `OBS`, else
  `POTENTIAL`.
- **Ids:** PSCIS `stream_crossing_id`, CABD `dam_id`, modelled `modelled_crossing_id` + 1,000,000,000.
- Which crossings count as barriers is the bundle's `parameters_barrier_rules.csv`, evaluated into
  `crossings.barrier_rule_id` after the union.

### Where link's dedup differs

| bcfishpass | link | Difference |
|---|---|---|
| unique `(blue_line_key, downstream_route_measure)` across all sources | a position dedup among PSCIS rows only; none between sources | a PSCIS and a modelled crossing, or a dam, at one position would both stay. Read in the code; on `working_adms` (3,615 positions) and a BULK smoke schema no position held two sources, so no case was seen |
| `p.stream_crossing_id IS NULL` joined on `modelled_crossing_id` | `NOT IN (SELECT modelled_crossing_id FROM <schema>.pscis)` | same rule |
| user misc crossings inserted | left out (link#611) | link has no misc crossings in `<schema>.crossings`, 14 of them in USKE |

## Column value coding

`fresh.streams_vw_bcfp` codes habitat and access as integers, not booleans; the parity predicate is
`IN (1, 2)`. The coding, the group barrier columns and the join key are in
`research/bcfp_view_column_coding.md`.
