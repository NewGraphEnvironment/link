## Checklist read

Round 2, fresh eyes. Read the round-1 fix commit (767e20eb) and probed a different sample (8+ claims each) in species_presence, species_pooling, habitat_rearing_rules, habitat_rearing_km, bcfishpass_comparison, default_vs_bcfishpass, bcfp_table_map, study_area_run against configs, R/, and committed logs. Nothing was run, nothing edited except this file.

## Real problems

1. **Round-1 fix is itself wrong (study_area_run.md line 27).** It now says "the longest group finished before 2026-10-23 took 16.3 minutes in total (SETN)". The source for 16.3 min / SETN is `data-raw/logs/statement_timeout_371/README.md` line 53: "The longest group of `20261023_074321-24d85e8c` that finished took 16.3 min (SETN)", that is, a group OF the 2026-10-23 run (KTSU's 65.4 min stall excluded), not "before 2026-10-23". The same file's 2026-10-17 modelling record gives SETN 16.5 (main:research/study_area_run.md l.485). Suggested text: "the longest group of the 2026-10-23 run that finished took 16.3 minutes (SETN), KTSU's 65.4 being the stall itself".

2. **CLAUDE.md line 929 cites a heading that does not exist.** `research/habitat_discharge.md`, "`default`'s MAD ranges". The file's headings are "Values in force", "`default`'s minima, converted from its width minima", "Calibration on fish observations", "MAD on wet's discharge". Only habitat_thresholds.md's Moved-topics table row carries the old wording. Fix the quoted heading to "`default`'s minima, converted from its width minima".

3. **Citations to moved headings left dangling outside the edited files** (the split made them stale; not touched by this branch):
   - `inst/extdata/configs/default_tuned/config.yaml:43` cites `research/habitat_thresholds.md`, "MAD on wet's discharge" (now `habitat_discharge.md`).
   - `data-raw/habitat_variants_score.R:4` cites `research/habitat_thresholds.md`, "Scoring design" (now `habitat_scoring.md`).
   - NEWS.md older entries cite `habitat_thresholds.md` headings (immutable history, fine). `tests/testthat/test-lnk_config.R:375` cites the file generally (still resolves).
   The NEWS bullet says "No R/, inst/ or output change", so editing these comments conflicts with it; say so in NEWS or leave them and list them as owed. Low severity, but a reader following them lands on a file with no such heading.

4. **Public-text hygiene: the claimed scrub is incomplete (research/post_compact_provincial_handoff.md).** Its header (added this branch) says "host names and paths restated in words". Remaining after the branch: the host names `M4` (lines 23, 27, 53, 57, 60, 62, 133, 200, 201, 210), `host = "m1"` (an added line, ~line 150, inside the R list), `m1 + 3 cyphers -> M4` (line 133), tunnel port `63333` and database user `newgraph` (lines 24, 42, 59, 196-210, `ssh -R 63333:127.0.0.1:63333 <worker>`). Per the global rule these are host/port facts that stay out of a public repo's text. The branch also introduces `<infrastructure repo>/cypher-env` and `/scripts/cypher` as paths, which describe a private repo's layout (invented from the old `rtj/env/do/dev/cypher`; I could not verify they match). Also unchanged but now in files this branch re-touched: research/accessible_km_divergence.md lines 240, 331 (`localhost:63333`, user `newgraph`).

## Probed and found true (no action)

species_presence: overlay 136 rows; tracker 356 rows (144 pending, 121 add, 80 keep, 11 remove); summary.csv totals 24 present-no-record and 327 absent-recorded; BT present 167 and DV 194 after overlay; species_modelled (KO paused, RB modelled); observation thresholds (2 / 1) in parameters_fresh; presence_groups; after/ re-run flags 223.
species_pooling: regional BT/DV counts match the shipped presence table plus overlay (167 BT; Fraser 60, Mackenzie 50, Columbia 16 ...); alias rows in the tracker (SST, WST, RB<-ST, ADV, ABT, BT/DV) match; S1 DV 59 spawning staged matches the habitat_thresholds_284 evidence set.
habitat_rearing_rules: wetland floor, rear_wetland_flow, near-river pair (CH model / 3 / 15 / 1000, others NA), rear_near_river, order-1 bypass values all match dimensions.csv and parameters_habitat_thresholds.csv.
habitat_rearing_km: distances (10,000 m; GR lakes only; SK/KO none), lake_ha_min values, 1450 table rows match lake_connection_317 README.
bcfishpass_comparison: break_order of both bundles, subsurfaceflow only in bcfishpass, observation_threshold/species/control_apply cells, nine habitat types, tolerance default 2, _targets.R 15 groups.
default_vs_bcfishpass: lake floors, rear_wetland by bundle, river_skip_cw_min, spawn_gradient_min 0, spawn_connected_lake_adjacent, SK/KO spawn_connected blocks.
bcfp_table_map: pscis_table default, 150 m snap, 5 m dedup (step 4c/4d), id offsets, dam_id ids, four PSCIS views loaded.
study_area_run: 8 h 48 / 30 min pause source, 2026-11-03 leg minutes (109.8, 159.2, 42.9), recompute figures.
Round-1 fixes otherwise verified: parity ELKR WCT spawning +2.72 % and BULK SK rearing UNEXPLAINED (pair_moves.csv, tolerance default 2); DV spawning 2.04 (selection.csv BT_spawn_dv); stamp.txt "link 0.52.0 @ 911bed3"; any_dam_resident/any_remed fallbacks (R/lnk_mapping_code_rules.R lines 161, 163); DV/BT counts as BT only where pooled.
Links: every markdown link between research files and the planning archive literature.md resolves; the NEWS bullet's "seven topic files" and "BC has 241 modelable groups" hold; other cited NEWS claims (intermittent in default README and config.yaml) hold.
