# research

What is known about link's methods and inputs, kept current so it does not have to be
re-derived. Each topic file carries its provenance in the line under its heading: `**Verified:**` where the file was checked against the code (naming what was not re-checked), and `**Status:** HISTORICAL` on a dated record, which names the topic file that holds what is known now.
Committed logs under `data-raw/logs/` hold the raw measurements. The PWF archives under
`planning/archive/` hold the story of the issue that produced each file.

Naming: `<topic>.md`, revised in place, from 2026-09-26. Files dated before that carry a
date in the name (`*_2026_05_25.md`); they are cited by path elsewhere and are not being
renamed.

## Methodology and parity with bcfishpass

| File | Covers |
|---|---|
| [`bcfishpass_parity.md`](bcfishpass_parity.md) | **The current parity record**: link's `bcfishpass` config against bcfishpass, km per group and species, what moved since the last score and why; revised in place by each parity run (#362) |
| [`bcfishpass_methodology.md`](bcfishpass_methodology.md) | bcfishpass methodology, the canonical reference |
| [`bcfishpass_comparison.md`](bcfishpass_comparison.md) | How link's output is compared with bcfishpass |
| [`bcfp_table_map.md`](bcfp_table_map.md) | bcfp ↔ link table relationships |
| [`barrier_rules.md`](barrier_rules.md) | What blocks access at a barrier: one holder per gradient position and controls by position (copies measured province-wide, what moved), several observation-lift rules per species, and which crossings are human-made barriers as a rules table, with three measured rule sets compared (the last an outlet drop of 0.5 m alone, on BULK and MORR under both models) and whether a rule change needs a re-model (#479: #386, #236, #341; #630, #711) |
| [`crossing_snap.md`](crossing_snap.md) | Where a PSCIS crossing or CABD dam snaps: no placeholder streams, a shared-vertex tie to the segment starting there (and why not fwapg's rule across two streams), what moved province-wide, and `FWA_LocateAlong` on link's inputs before and after fwapg's rework (#478, #313, #314, #383) |
| [`bcfp_segmentation_parity.md`](bcfp_segmentation_parity.md) | Where streams break, bcfishpass and link step by step: bcfishpass's five access scripts, link's break set, how it drifted (#45, #223), why parity numbers missed it, and what it does to BT habitat (#324) |
| [`observation_breaks.md`](observation_breaks.md) | Where a fish observation breaks a stream: `default`'s top per species per line against every record, what reads code 2, what moved, the sampling bias it removes, and a smaller near-exact set, dropped (#396); since #399 code 2 normally ends at each species' highest record, and since #470 which records count is one rule |
| [`minimal_network.md`](minimal_network.md) | The minimal network (`default_minimal`, `cut-min`) against `default` on four groups: a superset of cuts, the same access, more code 2 and rearing, crossing fields that read below a segment's start, how far observation lifts move the cuts (#415), and habitat classified on the minimal parent's gradient, under `default` (#463) and knowledge's tuned thresholds (#540), with westslope cutthroat's rule in the Elk River (#700) |
| [`kokanee_presence.md`](kokanee_presence.md) | Which groups `default` models kokanee in: the knowledge repository's rule (a record in a lake not on DFO's sockeye list, or above an O. nerka barrier with a lake above it), the owner's three choices, the 129 groups it marks and the eleven kept absent, and how far KO's return cuts (#516, #553) |
| [`species_paused.md`](species_paused.md) | Pausing a species in a bundle (`species_modelled.csv`): it adds no gradient breaks, what that moves on six groups (segments 0.2 to 6 %, habitat in two, the gradient at fish records), and what it leaves alone (barriers, accessible km) (#432, #433) |
| [`known_suspected_km.md`](known_suspected_km.md) | Accessible km with and without the species recorded upstream (access codes 2 and 1): the rollup's split, a baseline for #396's five groups, why link's observed km ran above bcfishpass's (the segment above a record) and equalled them after #399, and what has moved them since (#403, #399, #470) |
| [`bcfp_view_column_coding.md`](bcfp_view_column_coding.md) | `streams_vw_bcfp` column coding and the parity predicates |
| [`bcfp_compare_mapping_code.md`](bcfp_compare_mapping_code.md) | mapping_code comparison: enrich + score |
| [`bcfp_divergence_taxonomy.yml`](bcfp_divergence_taxonomy.yml) | Taxonomy that `lnk_parity_annotate()` tags divergences with |
| [`access_columns.md`](access_columns.md) | Which column says a segment is accessible: fresh's `accessible` against link's `access_<sp>`, the four mechanisms that split them, and the settle that makes the habitat flags follow link (#349) |
| [`accessible_km_divergence.md`](accessible_km_divergence.md) | (historical) `accessible_km` divergence for high-threshold species ([figure](blk359209845_bt_accessible_km.png)) |
| [`default_vs_bcfishpass.md`](default_vs_bcfishpass.md) | The `default` config vs bcfishpass, per WSG, incl. the reverted gradient floor |
| [`dimensions_audit.md`](dimensions_audit.md) | (historical) Audit of the bcfishpass bundle's `dimensions.csv` |
| [`rule_flexibility.md`](rule_flexibility.md) | Three configs, one pipeline, one CSV (data: `rule_flexibility_data.rds`) |
| [`output_vocabulary.md`](output_vocabulary.md) | Naming link's outputs: the four token axes (cut, acc, grad, flow), why access is its own axis, what stays out of tokens, and how each shipped config resolves (#414) |

## Habitat thresholds

| File | Covers |
|---|---|
| [`habitat_thresholds.md`](habitat_thresholds.md) | What `default_tuned` reads from knowledge's published thresholds table, what each filled row changes, link's use rate beside the picks; and the observation, literature and FISS evidence behind `default`'s CH and BT gradient and width values; its "Moved topics" table says where each older section went |
| [`habitat_scoring.md`](habitat_scoring.md) | How a threshold change is scored on one shared segmentation: the two pre-registered floors, step 5's results |
| [`habitat_baselines.md`](habitat_baselines.md) | `default`'s adopted values: GR's rearing gradient and spawning width and CH's rearing MAD minimum from knowledge's baselines register, BT's rearing gradient of 13.49 % from the owner's judgement, and WCT rearing's open upper flow; what each rests on, and what they move |
| [`habitat_discharge.md`](habitat_discharge.md) | The MAD (discharge) ranges in force for BT, GR, KO and RB, `default`'s width-converted minima, and MAD on wet's discharge |
| [`habitat_discharge_scoring.md`](habitat_discharge_scoring.md) | How the MAD ranges were scored: candidates, method, literature, FISS sites, results |
| [`habitat_discharge_models.md`](habitat_discharge_models.md) | `cw` against `mad` scored on observations, the main-stem discharge fill and wet's Build B |
| [`habitat_rearing_rules.md`](habitat_rearing_rules.md) | The wetland floor, through-wetland lines and the near-river test, the order-1 exception |
| [`habitat_rearing_km.md`](habitat_rearing_km.md) | Lake and wetland rearing connected to spawning, lake connection lines, and what `rearing_km` means |
| [`habitat_validation.md`](habitat_validation.md) | Scoring a run against fish observations (`lnk_habitat_validate()`): capture, cost, miss reasons, absences; `default` vs `bcfishpass` baseline |
| [`species_pooling.md`](species_pooling.md) | Which observation species count as evidence for which model species, by region: the state of knowledge behind `species_pooling.csv` |
| [`species_presence.md`](species_presence.md) | Which groups each species is modelled in: what a presence cell decides, the rule it is checked by (one record since 1950, releases and exclusions out, pooling applied), the first run's 351 flags, the codes the check does not count, the measures each record gets, the decisions in force (record rules; cells added, removed and kept; eleven settled from the literature, #590), the review tracker (#402), and the lift thresholds |

## Runs, scope and infrastructure

| File | Covers |
|---|---|
| [`study_area_run.md`](study_area_run.md) | The study-area runner: what a run does, the recompute guarantee, packing, and the provincial runs table |
| [`study_areas.md`](study_areas.md) | Drainage-independent components and host buckets |
| [`study_area_scope_and_funders.md`](study_area_scope_and_funders.md) | Funders, and field scope vs model scope |
| [`upstream_input_provenance.md`](upstream_input_provenance.md) | What pins fwapg, bcfishobs and bcfishpass inputs |
| [`recompute_parallel_2026_09_01.md`](recompute_parallel_2026_09_01.md) | Parallelising the post-consolidate recompute |
| [`recompute_cost.md`](recompute_cost.md) | What a group's recompute costs and why (the shape of its downstream walks, not the barriers below it), what cut the walks, and what eight provincial recomputes took (#261, #409, #394, #689) |

## Run records (dated; kept for their evidence)

The parity files here are the history of [`bcfishpass_parity.md`](bcfishpass_parity.md), which holds the current result.

| File | Covers |
|---|---|
| [`provincial_parity_2026_05_01.md`](provincial_parity_2026_05_01.md) | Provincial parity baseline, link 0.20.0 |
| [`provincial_parity_2026_05_11.md`](provincial_parity_2026_05_11.md) | Provincial parity, link 0.35.0 |
| [`provincial_parity_2026_05_12.md`](provincial_parity_2026_05_12.md) | Provincial parity, link 0.36.0 |
| [`provincial_parity_2026_05_25.md`](provincial_parity_2026_05_25.md) | Study-area mapping_code parity |
| [`parity_accessible_habitat_2026_07_03.md`](parity_accessible_habitat_2026_07_03.md) | Accessible + spawning + rearing parity |
| [`distributed_2hosts_2026_05_01.md`](distributed_2hosts_2026_05_01.md) | First 2-host distributed parity run |
| [`run_record_2026_08_31_cypher_pilots.md`](run_record_2026_08_31_cypher_pilots.md) | v0.47.0 orchestration on a real cypher |
| [`provincial_run_runbook.md`](provincial_run_runbook.md) | The retired manual five-host provincial run (historical) |
| [`post_compact_provincial_handoff.md`](post_compact_provincial_handoff.md) | Provincial run handoff notes |

## Related work

- [fresh](https://github.com/NewGraphEnvironment/fresh): the network engine link drives; its own `research/` holds the engine-side measurements.
- [bcfishpass](https://github.com/smnorris/bcfishpass): the method the access model follows, and the reference `bcfishpass_parity.md` scores against.
