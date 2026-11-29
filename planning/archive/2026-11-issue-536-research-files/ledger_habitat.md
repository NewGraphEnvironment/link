# Claim ledger: Phase 2 (habitat evidence), 2026-11-29

Checked with: the configs under `inst/extdata/configs/{default,default_tuned,bcfishpass}/`, `R/` (read), `pkgload::load_all()` plus `lnk_species_pooling()` over all 246 groups, and the committed logs under `data-raw/logs/`. No model, score or database query was run. A "held (log)" verdict means the number matches the committed CSV or README of its producer; "carried" means kept with its own date and producer and not re-checkable without a re-run.

## Corrections found (current statements that were wrong or stale)

| Where | Was | Now | Evidence |
|---|---|---|---|
| wetland floor (`habitat_rearing_rules.md`) | the floor bounds the 1050 / 1150 wetland-flow rule as a W rule (#311) | in `default` every wetland species is on the stream door, and the builder skips the floor there; the floor bounds only the W polygon rule over mainlines 1000 / 1100 | `R/lnk_rules_build.R` (`carve_floored <- ... wetland_flow != "stream"`), `default/rules.yaml` BT block (1050/1150 rule has no `waterbody_type`, no `wetland_ha_min`) |
| `lnk_aggregate()` and `rearing_km` (`habitat_rearing_km.md`) | per-crossing default `rearing_km` still sums the flag, connection lines included | it splits `rearing_km` / `rearing_lake_connection_km` since the #478 rebuild | `R/lnk_aggregate.R` lines 52-56, 304-308 |
| pooling counts (`species_pooling.md`) | BT present in 158 groups, DV pooled in 125 | 167 and 134 (same 33 unpooled groups; the added BT groups are all in pooled regions); regional table recomputed | `lnk_species_pooling()` over `default`, run under `load_all()` |
| pooling scope list (`habitat_validation.md`) | DV counts as BT in the Fraser, Mackenzie, Skeena and Columbia | Skeena only above Hazelton | `default/species_pooling.csv` |
| tracker shape (`species_pooling.md`) | scope levels region, subregion, wsg; presence groups "still live in code" | `province` scope and alias rows exist; presence groups are `presence_groups.csv`; pipeline reads the tracker through `.lnk_observation_species_map()` | `species_pooling.csv`, `presence_groups.csv`, `R/lnk_observation_records.R` |
| validator (`habitat_validation.md`) | exclusions `observation_exclusions` only; no log or near-river checks | also `observation_exclusions_link`; stops on a config, `discharge_fill`, `discharge_source` or near-river mismatch against the schema's log; labels `gradient_below_min`, `fails_gradient_or_width`, `rule_excludes` | `R/lnk_habitat_validate.R` doc block |
| `habitat_validation.md` source of absences | "private `knowledge` repo" | `knowledge` repo (public since 2026-11-01) | repo CLAUDE.md status of 2026-11-01 |
| species presence (`species_presence.md`) | the pipeline's observation filter matches codes exactly and drops alias codes; `.lnk_pipeline_break_obs_species()` | alias codes count through the tracker since 0.84.0; that function no longer exists | `R/lnk_observation_records.R`; grep of `R/` |
| species presence | the three misplaced records "not carried out" | listed in `observation_exclusions_link.csv` (#436) | the file's three rows |
| species presence, lifts | `default` lifts on 5 records (then 1990-01-01 test) | `default` 2 records on or after 1990-01-01, `bcfishpass` 5 with `1990-01-02`; BT, RB, WCT 1 | `parameters_fresh.csv` in both bundles; `default/config.yaml` `observation_record_date: lift_floor` |
| MAD values (`habitat_discharge.md`) | rule values read as the landed values | the rule named P05; the walk landed P10 for BT, GR and RB rearing and BT, GR spawning, P05 for RB spawning | `verdict.csv` of `habitat_score_302` |

## `habitat_thresholds.md` (old file, by heading)

| Old heading | Claim checked | Against | Verdict | Now in |
|---|---|---|---|---|
| (header, Status) | the file's value list and status | `default` and `default_tuned` CSVs | rewritten per topic file | each file's header |
| Verdict (CH/BT table) | 11 values, `default` and `default_tuned` | both `parameters_habitat_thresholds.csv`, `parameters_fresh.csv` (`spawn_gradient_min` 0, `cluster_bridge_gradient` 0.05) | held, all 11 | `habitat_thresholds.md` |
| Method | rule, Changes 1-4, counts (1,745 CH, 2,560 BT, 4,275 BT+DV, 3,988) | `habitat_thresholds_284/` named in the producer; numbers cross-checked with `species_pooling_290/scenarios.csv` (S1: n 3,988, P95 0.1309) | held; "55 groups in `fresh_default`" dated as then | `habitat_thresholds.md` |
| Chinook | spawning/rearing gradient and width, literature | observation percentiles carried; literature cited as written | carried, not checkable (no re-run, no re-read of the literature) | `habitat_thresholds.md` |
| Bull trout | rearing 0.1349 table, spawning, `cluster_bridge_gradient` | n and P95 match `scenarios.csv` S1 and BT-only rows | held (log) for the table; rest carried; "140 of 158 BT groups" dated 2026-09 (167 now) | `habitat_thresholds.md` |
| FISS site evidence | 9,679 sites, width error −30 % / +55 % | carried from `habitat_thresholds_284/` | carried | `habitat_thresholds.md` |
| Biases | seven bias statements | carried; "55 groups" dated | carried | `habitat_thresholds.md` |
| Step 5 — scoring | the two validator findings | `habitat_validation.md`, `R/lnk_habitat_validate.R` | held | `habitat_scoring.md` |
| Scoring design, fixed 2026-09-29 | variants, groups, band, rule | `data-raw/habitat_score/` file names exist; `--floor=found|expected` in `habitat_variants_score.R`; default `found` | held; "two full runs are not bit-reproducible" marked fixed since 0.68.0 | `habitat_scoring.md` |
| Results, 2026-09-29 | verdict table, +1,105 km, per-group table | `habitat_score_284/verdict.csv` (46/76/0.60; 21/29/0.71; 8/25/0.32) and `habitat_change.csv` (sum 19,133 → 20,237, KOTL +142.64) | held (log); capture 81.2 → 84.2 %, taper, elevation, bridge km carried | `habitat_scoring.md` |
| The floor, discussed after the build | two floors | `verdict.csv` columns `decision`, `decision_expected_floor` | held | `habitat_scoring.md` ("Rule and floors in force") |
| MAD (discharge) ranges … | the seven landed values | both CSVs | held | `habitat_discharge.md` |
| Verdict (302) | −36 / −82 / −4 % and −32 / −76 / −2.8 % | `habitat_score_300`/`_305` `habitat_change.csv` rows | held (log) | `habitat_discharge.md`, `habitat_discharge_models.md` |
| Candidates | seven rule values | carried from `habitat_thresholds_302/` | carried | `habitat_discharge_scoring.md` |
| Method (302) | instrument, locations, rule, Change 1, no cap, coverage | carried; the P05-vs-landed point corrected | carried, one correction | `habitat_discharge_scoring.md`, `habitat_discharge.md` |
| Literature | per-species citations | carried as cited (not re-read) | carried | `habitat_discharge_scoring.md` |
| FISS sites | three share rows | carried from `habitat_thresholds_302/fiss_*` | carried | `habitat_discharge_scoring.md` |
| Scoring design, fixed 2026-10-02 | ladders, core, held-out groups, rule | `variants_302.csv`, `wsg_roles_302.csv` exist; floor in script | held | `habitat_scoring.md` |
| Results, 2026-10-02 | step table, rearing km table | `habitat_score_302/verdict.csv` (BT rear P10→P05: 2,037 km, 45, 297; P02 band 2,523 km) | held (log) for BT rear; rest carried | `habitat_discharge_scoring.md` |
| `cw` against `mad` | design | `data-raw/habitat_score/README.md` (model-only variants) | held; condensed | `habitat_discharge_models.md` |
| Scoring design, 2026-10-02 (cw vs mad) | order classes, merge rule, rule, reading table | README and `model_verdict.csv` columns (`ratio_size_adjusted`, `decision_size_adjusted`) | held; condensed | `habitat_discharge_models.md` |
| Results, 2026-10-03 | of-record table, km table, band reasons | `habitat_score_300/model_verdict.csv` (band km 4,992.91 / n 246; GR 3,893 / 158; RB 864 / 123 and 500 / 19) | held (log) for band km and n; ratios, reasons carried | `habitat_discharge_models.md` |
| Filling discharge on river-polygon main stems | fill order, gates, gap, reach, accuracy | `R/lnk_discharge.R` (three fill names, order); `default/config.yaml` has no `discharge_fill`; `default_tuned/config.yaml` has `true`; numbers carried from `discharge_fill_305/` | rule held; numbers carried | `habitat_discharge_models.md` |
| Re-scored with the fill | table and km | `habitat_score_305/model_verdict.csv` (4,490.77 / 52; 3,610.97 / 101; 730.89 / 38; 1,958.65 / 78; 140.12 / 6) | held (log) | `habitat_discharge_models.md` |
| `default`'s MAD ranges … | rule, table, sensitivity, literature, before/after | `default` CSV values; `query_width_mad_equivalent.R` exists; numbers carried; the lake-bucket "artifact" paragraph restated as resolved by fresh 0.37 | values held; rest carried | `habitat_discharge.md` |
| MAD on wet's discharge | summary, source table, limits | `discharge_wet_331/` file names; "158 BT groups" dated | carried; counts dated | `habitat_discharge.md` |
| Verdict (331) | 0.043 / 0.043 | `default_tuned` CSV | held | `habitat_discharge.md` |
| Why the values move | coverage table | carried from `source_vs_coverage.*` | carried | `habitat_discharge.md` |
| Scoring (Build A) | ladder table | `habitat_score_331/verdict.csv`, `_spawn_any/verdict.csv` (1,772/21/241.4/0.09; 2,050/48/279.4/0.17; 1,448/0/0.7; 1,448/4/194.7/0.02) | held (log) | `habitat_discharge_scoring.md` |
| `cw` against `mad` on `default_tuned` (Build B) | table, km | `habitat_score_331m/model_verdict.csv` (3,109 / 22; 364 / 17; 1,496 / 15; 267 / 13) | held (log) for km and n | `habitat_discharge_models.md` |
| Not done (331) | #343 open items | not re-checked against the issue | carried | `habitat_discharge.md` |
| The wetland floor on `rearing` | what changed, measured, reading | `R/lnk_rules_build.R`, `rules.yaml`; numbers carried from `wetland_floor_311/` (the README line 198.8 km was not found by grep) | mechanism corrected (see above); numbers carried, not re-checked | `habitat_rearing_rules.md` |
| Lake and wetland rearing connected to spawning | values and species | `dimensions.csv` (10,000 for BT, CH, CO, RB, ST, WCT; GR lakes only; none SK, KO) | values held; ladder and measured carried | `habitat_rearing_km.md` |
| Lake connection lines | decision, table | `.lnk_sql_lake_connection()` (edge 1450 in lake); `lake_connection_317/README.md` rows ADMS BT 784.9 / 620.7 / 164.2, CH, CO | held (log) for ADMS rows; others carried | `habitat_rearing_km.md` |
| One meaning of `rearing_km` | decision, exceptions, capture table, parity, upstream lines | `R/lnk_rollup_wsg.R`, `R/lnk_aggregate.R`; `lake_connection_319/README.md` (2,503 km, 74,369, 911) | corrected (lnk_aggregate); upstream line numbers cited at their pin, not re-read | `habitat_rearing_km.md` |
| Through-wetland lines and the near-river test | arms, decision | `wetland_door_364/README.md` table (all six arms); `dimensions.csv` (`stream`, CH `wetland_flow`), `thresholds.csv` (CH 3 / 15 / 1000) | held (log); table columns corrected ("removed km") | `habitat_rearing_rules.md` |
| Order-1 streams off large rivers | arms, decision | `order1_327/README.md` (21.4, 11.7, 12.8, 272.9); `dimensions.csv` (`rear_stream_order_bypass` no); `bcfishpass/dimensions.csv` (yes for BT, CH, CO, ST, WCT) | held (log) | `habitat_rearing_rules.md` |

## `habitat_validation.md`

| Heading | Verdict |
|---|---|
| What it measures | held against `R/lnk_habitat_validate.R`; label list extended |
| Method | corrected (see top table); buffer, match types, source exclusion held (`match_types = c("A","B")`, `source_exclude = "Releases Database"`) |
| Reading it | held; point 4 dated to the baseline |
| Baseline | carried (2026-09-27, 2026-10-09 re-read); dated as the pre-2026-10 vintage |
| Reconciliation with #284 | held (4,275 / 1,745 match the pooling scenarios); renamed "Relation to the step 5 counts" |
| How #284 step 5 used it | held; renamed "How step 5 uses it" |

## `species_pooling.md`

| Heading | Verdict |
|---|---|
| What it is | corrected (province scope, alias rows, `presence_groups.csv`, record rule) |
| Regions | held; `wsg_outlet.csv` path restated as fresh's table |
| State of knowledge | recomputed 2026-11-29 (246 groups; BT 167; DV 194; pooled 134; unpooled list unchanged) |
| How DV and BT are recorded through time | held (log) against `decade_region.csv`, `dv_streams_resampled.csv` (Skeena 86 %, 85 % kept) |
| The Skeena is a different case | held |
| Sensitivity | held (log) against `scenarios.csv` (S0-S4, BT only) |
| What this leaves open | updated: the 0.1349-vs-0.1249 question was settled by step 5 |

## `species_presence.md`

| Heading | Verdict |
|---|---|
| What a presence cell decides | corrected (record rule; `presence_groups.csv`; KO paused; overlay 136 rows) |
| The rule | held; exclusions now two files |
| What it found | held (log): per-species table equals `presence_check_402/summary.csv`; totals 24 and 327 re-summed |
| What the check does not count | corrected (alias rows now count) |
| Measures before a record counts | carried from `measures.csv`, `recall.csv` (not re-run); "Still to come" now "Not yet done" |
| The first review | carried from `decisions.md`; tracker counts re-counted (121 add, 11 remove, 80 keep, 144 pending = 138 + 6) |
| The second review | held; "79 keep" is the check's after-flag count, "80 keep" the tracker's |
| The tracker | held (356 rows) |
| Lifts are a separate threshold | corrected (see top table) |

## Deleted content, and why

- `habitat_thresholds.md`: all MAD, scoring, wet, rearing and `rearing_km` sections moved verbatim or condensed into the six new files (git keeps the original). Dropped outright: the "Update 2026-10-07 (#311) / (#310)" cross-notes (the later sections state the result), the sentence listing issue numbers in the Status line, and the #302 results paragraph "What the verdict … Nothing switches today" (the models file carries the current reading).
- `habitat_discharge_models.md`: #300's design text condensed from about 1,100 to about 450 words; the design of record is unchanged. The #305 byte-identity sub-bullets condensed to one sentence.
- `habitat_validation.md`: the "Status" tail naming #284; the two issue-headed sections renamed and folded.
- `species_presence.md`: about 1,400 words of restatement (the second review's 58 % rainbow paragraph kept; promoted-cell detail and per-cell lists shortened; lift-threshold history shortened to the current thresholds; the "A d declared file" tracker prose shortened). No count was deleted that a heading cites.
- `species_pooling.md`: the "Before #290 every one pooled" narrative kept as one sentence; the dated BT-present counts replaced by the 2026-11-29 recompute (the 2026-09-27 counts are named in the text).

## Not checked

- Literature quotations and citations in all files (carried as written).
- Every observation percentile, selection ratio and density in the 2026-09 method (carried from `habitat_thresholds_284/`; only the scenario rows and step 5 verdicts were matched).
- Upstream line numbers in `smnorris/bcfishpass@620dbe4` (cited at their pin).
- Whether #343, #515, #516 and fresh#250 are still open.
- All km tables outside those named "held (log)".
