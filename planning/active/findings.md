# Findings — Rebuild the Bulkley and Morice under the 0.5 m outlet-drop rule, for default and default_tuned, with roll-up totals (#711)

## Exploration, 2026-12-29 (read from the local database and the branch point c5152d18)

**Which builds of BULK and MORR exist**

| schema | newest build | why not reused |
|---|---|---|
| `fresh_default` | `20261103_163715-269b585a`, link 0.78.2, `cut-full-top acc-v5` | older cuts and access; `default` is now `cut-full-top-5 acc-v11` |
| `fresh_default_tuned` | `20261228_161529-6b3d0e47`, link 0.118.0, bundle hash equal to today's | read another load of two inputs (below) |
| `zz638_*` (the 2026-12-19 trial's) | gone from the database | |

**Inputs moved on 2026-12-29.** That build read `bcfishobs.observations` version `1797917929634` and PSCIS assessments with content md5 `6e8ddfbf3708…`; the database now holds `1798523115359` and `743a7e187878…`, loaded 2026-12-29 about 16:47 to 16:50 UTC. `cabd.dams` (`9c1a9af326bd…`) and the modelled crossings (`1797972699907`) are the same.

**Nothing on the modelling path has changed since `5c875557` but** a quoting change in `R/lnk_pipeline_access.R` and a refusal in `R/lnk_pipeline_run.R` of a working schema that holds results, so a rebuild should differ from the 2026-12-28 one only by its inputs.

**What BULK and MORR read** (the line rule, `.lnk_wsg_deps_line()`): KISP, KLUM, LKEL, LSKE, MSKE, USKE, ZYMO. The 13-group closure run adds LNAR, NASR, UNAR and WORC, which only KISP, KLUM and LSKE read.

**Minutes.** 2026-12-19: `default`, 13 groups, 65 modelling and 13 recompute; `default_tuned_xing`, 13 groups, 93 and 14. 2026-12-28 and 29: BULK about 8 and MORR about 5 to 6 under the tuned bundles.

**Crossings on the 2026-12-28 build.** PSCIS crossings placed: BULK 1,564 (1,563 assessed, 1 remediated; 998 with a measured drop), MORR 171 (104 with a drop); 3 of BULK's are off the main flow. PSCIS barriers 1,051 and 94, as on 2026-12-19. No crossing has two placements.

**Where the rule is evaluated.** `lnk_pipeline_crossings()` calls `.lnk_barrier_rules_apply()`, which writes `barrier_rule_id` on the working `crossings`; the four barrier sets read it. `wsg_recompute_one.R` reads persisted barriers only. The rule id is not persisted, so the crossing layer works out what decided each crossing and holds that against the persisted barriers.

**`barriers_seed.R`** compares tokens, species, every override file but thresholds and method, and pipeline keys but schema, discharge and gradient. `default` and `default_tuned` pass, as in #638. `default_xing` and `default_tuned_xing` will, if their rules files hold the same rows.

**The export** asks crate 0.26.0 or later and link pins 0.28.0. `.lnk_review_publish()` takes any directory with a crate receipt, given an `output` list (name, label, content types), and needs a private target (an unsigned request must answer 403).

**The old trial** at `s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1` holds 171 objects; its manifest was last written 2026-12-24.

## Found while building and reviewing, 2026-12-30

- **An assessment with no placement is not always far from a stream.** About 100 in BULK snap to one and are then dropped, nearly all by the hand-kept match file (`pscis_modelledcrossings_streams_xref.csv`).
- **`measure.R`'s reason table covers main-flow crossings,** 1,732 of them, where the layer holds 1,735: 3 of BULK's are on side channels.
- **The layer's receipt records each build's `link_sha` and does not compare them.** The input check in `run.sh verify` covers the four loaded primitives, not the Freshwater Atlas tables or the discharge the tuned pair reads. All four builds ran in one chain on one database.
- **A column with no value is written as null, not left out,** so every point carries every column (the plan said absent).

## Issue context

**If we do it:** a map can switch, on the Bulkley and Morice, between the province's crossing barriers and an outlet-drop rule of 0.5 m, for `default` and for `default_tuned`, with kilometres of spawning and rearing beside each, all on `link`'s current network. **If we never do:** the only published build of the rule predates main rivers being put back, so its lines and totals disagree with every current layer, and the rule can be shown only on old data.

## Problem

#630 added the config `default_tuned_xing`: for an assessed crossing, an outlet drop of 0.5 m or more is a barrier and less is passable, whatever the province's result says. #631 publishes the roll-up table beside the tiles. Both were built for BULK and MORR on 2026-12-19 and published at `s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1`.

Two things have moved or are missing:

- #690 has since put main rivers back in the habitat, so that build is behind the current `default` and `default_tuned` layers.
- The rule was built under `default_tuned` alone. Comparing tuned with default under both sets of barriers needs all four combinations.

## Proposed

- [ ] BULK and MORR built at one `link` commit for the four combinations: `default` and `default_tuned`, each with the province's crossing barriers and with the 0.5 m rule. A crossing rule changes no `access_<sp>`, only the barrier-below marks, so the plan says whether `default` needs a build of its own under the rule or can take its marks another way.
- [ ] Tiles in the current contract, published under a new version, with the 2026-12-19 build kept as it is.
- [ ] The roll-up table over all four: km of spawning and rearing by group, config, barrier scenario, species, access and barrier class.
- [ ] A crossing layer for the same two groups: each assessed crossing's outlet drop, the province's result and the rule's result, so a reader can see which crossings change. On the 2026-12-19 build 870 of 1,145 assessed barriers stopped being barriers; report the count on this one.
- [ ] Read back as #630 and #631 did: each tiles file against its rows, the table against `lnk_rollup_wsg()`.

## Decided

- The cutoff is an outlet drop of 0.5 m or more, decided 2026-12-29. A crossing with no measured drop keeps the province's result, as in #630.
- BULK and MORR only.

## For the plan gate

- Which existing builds can be reused at the current commit, and which have to be run again.

Relates to #630, #631, #690, #335

