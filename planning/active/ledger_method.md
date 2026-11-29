# Claim ledger: method files (#536, Phase 3)

Files: `research/bcfishpass_methodology.md`, `bcfp_table_map.md`, `bcfp_view_column_coding.md`,
`default_vs_bcfishpass.md`, `accessible_km_divergence.md`, `dimensions_audit.md`. Checked 2026-11-29.

Checked against: the worktree (`R/`, `inst/extdata/configs/{default,bcfishpass}/`), a local
bcfishpass checkout at `7f444f1b` (a branch dated 2026-07-06, not the pinned reference build), and
read-only queries of the local database (`fresh.streams_vw_bcfp`, `fresh_default`, `working_adms`,
`working_bulk_smoke`, `whse_basemapping.fwa_stream_networks_sp`). Verdicts: held, corrected, deleted,
not checkable (nc).

## research/bcfishpass_methodology.md

| heading | claim | checked against | verdict |
|---|---|---|---|
| Reading the rollup | two `config` values: `bcfishpass` parity, `default` methodology | `R/lnk_compare_run.R`, `lnk_compare_rollup()` roxygen; bundle purposes in each README | held |
| Reading the rollup | every `tar_make()` makes the rollup; dated slices (`_rollup_full.csv`, `_parity_only.csv`, `_methodology_default_vs_bcfp.csv`) saved to `data-raw/logs/` | `ls data-raw/logs`: one `rollup_full_post88` file, no parity-only or methodology slices; `data-raw/_targets.R` header names a retired driver | corrected: now `lnk_compare_rollup()` / `lnk_compare_run()`; slices deleted |
| Rollup query asymmetry | link `h.lake_rearing IS TRUE`; bcfp `h.rearing IS TRUE` joined to the lake polygons | `R/lnk_compare_rollup.R` (`h.lake_rearing = TRUE`), `R/lnk_compare_run.R` `.lnk_compare_rollup_bcfishpass()` (`h.rearing = TRUE`) | held |
| Rollup query asymmetry | -100 % rows are not defects where the dimension is `no` | consequence of the two queries; not re-run | held (logic) |
| Per-species rear-rule waterbody filter | the eight-row table (BT none; CH strict; CM, PK none; CO permissive plus 1050/1150; SK lake only; ST permissive; WCT strict) | each `load_habitat_linear_<sp>.sql` "REARING ON SPAWNING STREAMS" insert (lines 53 to 112 per file) | held; added: the later two rearing passes of WCT are permissive (lines 140 to 142, 231 to 233) while CH's stay strict; SK uses `rear_lake_ha_min` |
| Per-species rear-rule | dimensions mappings column | `bcfishpass/dimensions.csv`: BT `rear_all_edges` yes; CH no/no; CO yes/yes; ST `rear_stream_in_waterbody` yes, `rear_wetland` no; WCT no/no; CM, PK `rear_no_fw`; SK `rear_lake_only` | held |
| Per-species rear-rule | spawn rule strict for all species | line 53 of every `load_habitat_linear_<sp>.sql` (SK at 175 to 176) | held |
| FWA edge type composition | MORR table of 2026-04-30 (e.g. 1000: 12,501 segments, 4,760 km) | `fresh_default.streams` MORR (built 2026-11-03): 1000 is 20,694 segments, 7,531.5 km; FWA holds 7,531 km on MORR 1000 | corrected: table replaced with the current build's counts (13 edge types) |
| FWA edge type composition | edge types not in `fresh.streams`: lake shorelines 1500/1525, wetland shorelines 1700, banks 1800+, ... excluded by `frs_network_segment` | `select distinct edge_type from fwa_stream_networks_sp`: 1000-1475, 1425, 2000, 2300, 6010 only | corrected: those types are not in the FWA stream table at all; link removes only 6010 (`edge_type != 6010`, `R/lnk_pipeline_prepare.R`); `frs_network_segment` not credited |
| FWA edge type composition | 1410 already a barrier in bcfp | `R/lnk_pipeline_prepare.R` subsurface source `edge_type IN (1410, 1425)` | held |
| Methodology choices 1 | subsurface opt-in; `default` leaves it out, `bcfishpass` opts in | `default/config.yaml` and `bcfishpass/config.yaml` `break_order` | held |
| 1 | reasons (FWA flag unreliable), "not in any open issue" | not code; no issue search | nc (kept as the stance, marked) |
| 2 | 1700 not in `fresh.streams`; 1050/1150 credited by `rear_wetland` (CO, "default-bundle ST/WCT") | edge list above; `dimensions.csv` | corrected: default `rear_wetland` is yes for BT, CH, CO, CT, DV, RB, ST, WCT |
| 3 | BT `rear_all_edges = yes`; default keeps it | `default/dimensions.csv`: BT `rear_all_edges` is no | corrected |
| 3 | 1450 in lakes are connectors (link#317) | `R/lnk_compare_run.R` roxygen | held |
| 4 | `rear_stream_order_bypass = no` everywhere in the bcfishpass bundle, parity workaround in a retired script | `bcfishpass/dimensions.csv`: yes for BT, CH, CO, ST, WCT; bcfp SQL has the inline exception for all five; `bcfishpass/rules.yaml` BT carries `channel_width_min_bypass` | corrected (#326) |
| Recently-fixed parity gaps | fresh#186, fresh#187 (v0.25.0), ST/CO flip | history; the flip is in the bundle (ST, CO `rear_stream_in_waterbody` yes) | deleted (history); the flip is stated in the rear-rule table |
| Remaining >5 % departures | one row, BULK SK +11.0 | `research/bcfishpass_parity.md` table (+10.99 % spawning, +7.39 % rearing) | corrected: merged into "Known parked departures" |
| Known parked departures | BULK SK: two lakes (Elwin 287.9 ha, Day 316.8 ha), blue line 360846413, 6.38 against 3.70 km, three hypotheses, line refs `frs_habitat.R:1494-1540` | gh: fresh#190 closed, link#130 open; the lake sizes, km and hypotheses nc; line refs dead | corrected: the per-stream detail and line refs deleted; the +10.99 / +7.39 parity figures and the #130 pointer kept; the dead map link `data-raw/maps/BULK_SK_spawning_compare.html` deleted (`data-raw/maps/sk_spawning_BULK.R` exists) |
| Reading order, Conventions | file list; "every decision in dimensions.csv"; re-run `build_rules.R` | `data-raw/build_rules.R` exists; barrier and lift rules now also live in bundle CSVs | held (wording widened to "sibling parameter files") |

Deleted from this file: the dated CSV slice list; the old MORR edge table; the fresh#186/#187 lines; the
BULK SK stream-level detail and its three hypotheses (not checkable, superseded by #130's state).

## research/bcfp_table_map.md

| heading | claim | checked against | verdict |
|---|---|---|---|
| Status update (2026-05-11) | three mechanisms "addressed", link#154 queued | `R/lnk_pipeline_pscis_build.R` (snap, score, pick, dedup steps 1 to 5); link#154 shipped | corrected: replaced by "link's crossings build"; the status table deleted |
| Sources | four PSCIS views loaded by bcfp and by link; link consumes only assessment | `pscis.sh` and `01_pscis_points_all.sql`; `data-raw/snapshot_bcfp.sh` loads all four; `lnk_pipeline_crossings()` default `pscis_table` | held |
| Sources | modelled crossings, CABD, observations, user CSVs, sync script | `snapshot_bcfp.sh`, `data-raw/sync_bcfishpass_csvs.R` | held |
| Sources | falls: bcfp `load_falls.sql`, same data source | not re-read | nc (marked) |
| User-curated CSVs | `structure` filter: bcfp "excludes non-OBS fixes"; link "keeps all rows and flips PASSABLE for NONE/OBS" | `load_crossings.sql` (`f.structure IS NULL OR coalesce(f.structure,'CBS')='OBS'`); `R/lnk_crossings_union.R` `fix_filter` (`NULLIF(cf.structure,'') IS NULL OR 'OBS'`) | corrected: link filters the same way; the PASSABLE flip now only touches OBS rows |
| User-curated CSVs | xref: link excludes modelled crossings whose ids appear in xref | `R/lnk_crossings_union.R` `xref_clause` reads `<schema>.pscis` (snap and xref together) | corrected |
| User-curated CSVs | `user_crossings_misc` not mentioned | `.lnk_crossings_union()` has no misc branch | added |
| bcfp's crossings build | five inserts, `ON CONFLICT DO NOTHING`, constraints (pk plus three unique) | `load_crossings.sql` (conflicts at lines 137, 361, 437, 519, 638); `db/schema.sql` lines 15050 to 15147 | held (kept, cited by `R/lnk_crossings_union.R`); added: fifth constraint on `user_crossing_misc_id` and `p.stream_crossing_id IS NULL` in step 5; misc id offset 1.2e9 |
| link's crossings build | union branches, no constraints, link joins FWA | `R/lnk_crossings_union.R` | held |
| Differences from bcfp's dedup | link sees only xref linkages; no position dedup; CBS fixes kept | pscis build step 3b, 4c, 4d; union filter | corrected; position dedup exists among PSCIS rows; none between sources (code) |
| (new) cross-source position collisions | none seen | `working_adms` 3,615 positions and `working_bulk_smoke`: 0 positions with two sources | measured |
| Hypotheses for BULK +1,336 | four hypotheses, 2026-05-10 | resolved by the pick and dedup rebuild (#154, #277, #478) | deleted |
| Open work | five unchecked boxes | not tracked here; superseded | deleted |
| Column value coding | duplicate of `bcfp_view_column_coding.md` | see below | replaced by a pointer |

## research/bcfp_view_column_coding.md

| heading | claim | checked against | verdict |
|---|---|---|---|
| The predicate that matters | coded 0/1/2/3, `IN (1,2)`; "1 = modelled, 2 = observed" | `load_habitat_linear.sql`: 2 is modelled and confirmed by the habitat classification, 3 confirmed only; access 2 is observed; local view values -9, -1, 0, 1, 2, 3 (spawning_st, rearing_ch), access -9, 0, 1, 2 | corrected: code table added; -4/-5 exist in the SQL, absent in the local copy |
| The predicate | `= 1` under-counts, `> 0` over-counts (3), `IN (1,2)` reconciles exactly | predicate used in `parity_crosssection.R`, `habitat_diff_segments.R`, `lnk_compare_rollup()`; code 3 meaning from the SQL | held (the "+42 %" scare and "2.6 to 8.7 % under" figures nc, kept as technique only) |
| The predicate | 3 is "a category link does not credit" | link applies the known-habitat overlay (#55), so link does credit such reaches | corrected: described as confirmed-only, unmodelled |
| Accessibility | `barriers_<group>_dnstr = ''`, varchar, equals `access IN (1,2)` | local view: both select 1,453,010 rows | held |
| Accessibility | group columns table | local view lists also `barriers_ct_dv_rb_dnstr`, `barriers_anthropogenic_dnstr`, `barriers_pscis_dnstr`, `barriers_dams_dnstr`, `barriers_dams_hydro_dnstr`, `access_salmon` | held; CT/DV/RB added |
| Shape gotchas | no `rearing_cm`/`rearing_pk`; spawning and access for all 8 | local view columns | held |
| Shape gotchas | link side boolean habitat, integer access; length on `streams`; full-key join | `fresh_default` column types (`streams_habitat_bt.spawning` boolean, `streams_access.access_bt` integer, `streams.length_metre` double) | held |
| Harness | `parity_crosssection.R`, `lnk_compare_rollup()`; BULK SK parked | files exist; #130 open | held |

## research/default_vs_bcfishpass.md

| heading | claim | checked against | verdict |
|---|---|---|---|
| What the rollup measures | from `data-raw/_targets.R` `compare_bcfishpass_wsg()` | that function is gone; the rollup is `lnk_compare_rollup()` / `lnk_compare_run()` | corrected |
| What the rollup measures | hectares: link `lake_rearing = TRUE`, bcfp `rearing = TRUE` joined to polygons | code (see methodology) | held |
| Known asymmetries (3) | centerline double-count; bcfp no lake/wetland distinction; Option B (no 0.5 multiplier) | `R/lnk_compare_run.R` roxygen ("never added together"), connection lines apart (#317); the WCRP 0.5 multiplier nc (bcfp `crossings_upstream_habitat_wcrp`, not re-read) | held and updated; multiplier nc |
| 1 Lake rearing extended | rear_lake_ha_min table: BT 10, CH 100, CO 2, CT/DV/RB 10, GR 40, SK/KO 200, ST 60, WCT 10 | `default/dimensions.csv`: CO blank (no floor, #310), rest as listed | corrected: CO none; KO has no row in the bcfishpass bundle |
| 1 | `lnk_rules_build()` prefers the dimensions column | `R/lnk_rules_build.R` lines 190 to 192, 464 | held |
| 1 | rationale per floor; "[TODO citations]" | not code | nc, marked as not literature-derived |
| 2 Wetland rearing added | `rear_wetland = yes` for BT, CO, CT, DV, GR, RB, SK, ST, WCT | `default/dimensions.csv`: BT, CH, CO, CT, DV, RB, ST, WCT (not GR, SK) | corrected |
| 2 | v0.10.0 explicit edge types `[1000,1100,2000,2300]`, wetland rule separate with `thresholds: false`, aggregate sentence | `rules.yaml` of both bundles; `R/lnk_rules_build.R` `stream_edges`; since #364 the wetland-flow rule is `rear_wetland_flow`-scoped and has an area floor (#311) | corrected; the `rearing = rear_stream OR ...` aggregate sentence deleted (not checked) |
| 3 Intermittent streams included | bcfp excludes intermittent, default includes | neither bundle's `rules.yaml` tests `feature_code`; bcfp habitat SQL has no such filter; `GA24850150` appears only in the mapping-code SQL and `R/lnk_pipeline_mapping_code.R` | corrected: not a departure (reported to the parent: `default/config.yaml` and README repeat the claim) |
| 3 | "20+ years of field work", intermittent attribute independent of edge_type | not code | nc (kept as the stance) |
| 4 Spawn gradient minimum | `spawn_gradient_min = 0` as bcfp; 0.0025 over-pruned | `parameters_fresh.csv` both bundles all 0; dictionary row text | held; dangling "§9" fixed to the follow-up heading |
| 5 River-polygon cw_min skipped | `river_skip_cw_min = yes` | both bundles all `yes`; bcfp spawn SQL `OR r.waterbody_key IS NOT NULL` | held (note: also yes in bcfishpass) |
| 6 Exactly-at-minimum spawns | bcfp `>`, fresh `>=` | bcfp SQL `cw.channel_width > t.spawn_channel_width_min`, `mad > spawn_mad_min`; fresh `BETWEEN` (`R/utils.R` 440, 503) | held |
| 6 | 5,670 segments at exactly 2.0 m; 1.78 / 4.54 / 5.27 km | 2026-10-11 measurement; today `fresh.streams` join count was not the same population | nc, kept with its date |
| Results | per-WSG tables for ADMS, BULK, BABL, ELKR, DEAD (link 0.9.0, fresh 0.21.0) | bundles and fresh have changed far beyond that build | deleted; a five-line summary kept with its date; found in passing: the old "spawning identical everywhere" claim contradicted its own DEAD ST row (+13.37 km) |
| Obs 1 Lake and wetland differentiate | fresh#165, #169; bcfp bundle only SK lakes | `bcfishpass/dimensions.csv` | held (version tags nc) |
| Obs 2 Linear km inflates | spawning equal since v0.10.0 | thresholds identical except MAD; dimensions identical except SK `spawn_connected_lake_adjacent` (yes against no) | corrected: the exception and DEAD ST named |
| Obs 3 SK spawning | two faults fixed; residual +4/+18/+93 km pre-v0.10.0 | `default/rules.yaml` SK and KO have `spawn_connected`; `spawn_lake` no | held; deltas dated |
| Obs 4 RB | bcfp ships no `habitat_linear_rb` | `ls model/02_habitat_linear/sql`: bt ch cm co pk sk st wct | held; RB pause 2026-11-02 to 11-23 (#501) added |
| Obs 5 Compare reference | `spawning_sk` 1/2 model, 3 known; Shass Creek 3.87 km; link does not propagate flags (#55) | SQL coding; #55 closed; `R/lnk_pipeline_classify.R` applies the overlay | corrected: link applies the overlay; Shass Creek not re-measured |
| Obs 6 Three-way overlap | four buckets BABL SK | 2026-05 numbers, pre-v0.10.0, not re-run; map html dead | nc, dated; map replaced by its script |
| Obs 7 `csv_only` by gradient | table | not re-run | nc, dated; #55 now applied |
| Obs 8 Segment averaging | bcfp segments ~100 m regularly; link segments follow break points | `research/bcfp_segmentation_parity.md`: segments now 0.9995-1.006 of bcfp's on the `bcfishpass` bundle | corrected |
| Follow-up: spawn gradient minimum design | blanket 0.0025 over-pruned (ADMS SK 88.83 to 2.32, BULK 230 to 255 km, BABL 13 km to 0); four candidates | 2026-05 measurements not re-run | held as history, dated; "§9" reference fixed |
| Versions | fresh 0.21.0, link 0.9.0, bcfp `ea3c5d8`, FWA 20240830 | superseded | deleted (moved into the Results line) |
| Related | link#51, #52, #21 | gh: #51 closed, #52 and #21 open | held |

## research/accessible_km_divergence.md (historical)

| heading | claim | checked against | verdict |
|---|---|---|---|
| (all) | the defect: `gradient_barriers_minimal` reduction as a break source, fixed by #223 | `research/bcfp_segmentation_parity.md` history row 2026-07-03; gh #223 closed; `R/lnk_pipeline_break.R` documents the table as per-species post-lift positions since #326 | defect closed: file marked historical, body kept as the record, successor named |
| TL;DR, RESOLVED, ROOT CAUSE, Environment, Ruled OUT, Narrowed hypotheses, Next steps, Gotchas, Session log | all measurements of 2026-07-02/03 (FINA superset: link 23,507, bcfp 23,483, common 23,483; +1,436 / +234 / +2,020 km; blue line 359209845 segment 4,607 m, 4,163 m over-credit) | not re-run (read-only DB on the 2026-07 builds no longer exist in that form) | nc; kept unedited with the header's historical line |
| (status) | accessible km now agree | `research/bcfishpass_parity.md` "within 0.11 % on all 17 pairs" | held (cited in the header) |
| (deleted from header) | "Living doc — append dated entries"; relates to `planning/active/findings.md` (task notes, since archived) | file absent | deleted |

The `Ruled OUT` list and the figure link are kept. Line numbers and ephemeral paths in the body (`lnk_pipeline_prepare.R:592`, `/tmp/blk_proof.R`, the `:63333` tunnel table) are the 2026-07 record, flagged in the header.

## research/dimensions_audit.md (historical)

| heading | claim | checked against | verdict |
|---|---|---|---|
| Per-species bcfp rear-rule waterbody filter | the eight-row table | `load_habitat_linear_<sp>.sql` (see methodology ledger) | held; now carried, updated, in `bcfishpass_methodology.md` |
| Per-species spawn-rule | strict for every species | SQL line 53 each file | held |
| Mismatches | ST and CO `rear_stream_in_waterbody` should be `yes` | `bcfishpass/dimensions.csv`: both `yes` | closed |
| Other columns reviewed | `rear_all_edges`, `rear_lake_only`, `rear_no_fw`, `rear_wetland` (CO only), `spawn_stream_in_waterbody`, `river_skip_cw_min` | `bcfishpass/dimensions.csv` | held |
| Open questions 1 to 3 | default decisions | `default/dimensions.csv`: ST and CO `rear_stream_in_waterbody` yes; ST, WCT `rear_wetland` yes; BT `rear_all_edges` no | settled in the bundle |
| Open question 4 | `rear_stream_order_bypass` stale | `bcfishpass/dimensions.csv` yes for BT, CH, CO, ST, WCT | settled (#326) |
| Action | five edits | items 1 to 4 done; item 5 (a `tar_make` re-run) is history | closed |

Not checked: the "~50 km MORR ST under-credit" figure.

## Deleted content, summary

- methodology: the saved CSV slice list, the 2026-04-30 MORR edge table, fresh#186/#187 history, BULK SK stream-level detail and hypotheses.
- bcfp_table_map: the 2026-05-11 status table, the four BULK +1,336 hypotheses, the open-work list, the duplicated column-coding section.
- default_vs_bcfishpass: the five per-group result tables, the "Versions" list, the dead interactive-map path.
- accessible_km_divergence: "Living doc" sentence and the retired task-notes path in the header only.

## Needs the parent

- `inst/extdata/configs/default/config.yaml`, the three default-family READMEs and `data-raw/_targets.R` still say intermittent streams are a departure; not editable under this move (rule 4 and "No edit under inst/"). Reported only.
- `research/bcfishpass_methodology.md` cites `research/habitat_thresholds.md`, "Lake connection lines"; update to the new file once `habitat_thresholds.md` is split (Phase 5).
- `research/provincial_parity_2026_05_11.md` (historical, outside the plan) cites `bcfishpass_methodology.md:108` by line number; left as written.
