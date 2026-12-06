# Species pooling: which observations count as which species

**Verified:** 2026-11-29 (the tracker, groups and presence table loaded under `pkgload::load_all()` and `lnk_species_pooling()` run over all 246 groups for the counts below; the resolution rules read against `R/lnk_species_pooling.R` and `R/lnk_observation_records.R`; the naming-history and scenario tables are from 2026-09-27 and were checked against the committed `scenarios.csv`, `decade_region.csv` and `dv_streams_resampled.csv`, not regenerated from the database) · **Issues:** #290 (the tracker), #470 (the record rule), #425 and #398 (alias codes), #497 (steelhead counted as rainbow), #284 (the BT evidence it defines) · **Produced by:** `lnk_species_pooling()` over `configs/default/species_pooling.csv` and `inst/extdata/wsg_regions.csv` (`data-raw/wsg_regions.R`, `data-raw/wsg_regions_defs.csv`); the naming history and scenario sensitivity by `data-raw/species_pooling_evidence.R` → `data-raw/logs/species_pooling_290/` (bcfishobs 373,050 rows at the time) · **Status:** DV → BT pooled in the Fraser, Mackenzie, Columbia/Kootenay and the Skeena above Hazelton (134 groups); the tracker also holds the alias-code rows of the record rule; `obs_year_max` available, unused

## What it is

An observation record is evidence for a model species. Which records count is a biological position, and it varies by place and time: a Dolly Varden record from the interior Fraser before the 1990s is usually a bull trout recorded under the old name, while one on the coast, or anywhere in the Skeena today, is at least as likely a Dolly Varden. So the rule is data, one dated and sourced row per decision, and the state of knowledge accrues as rows.

- **`species_pooling.csv`** (bundle root; `default` declares it, `default_tuned` inherits it; the `bcfishpass` bundle declares none, so it counts each species' own code only, as bcfishpass's own filter does): `species_code` (the target) and `species_obs` (the evidence: a species, a group from `species_groups.csv`, or an alias code that is no species column such as `SST`); `scope_level` (`province`, `region`, `subregion`, `wsg`) and `scope` (`BC` for `province`); `pool` (`yes` / `no`); an optional `obs_year_max` (the row pools only records dated in or before that year; an undated record does not qualify; empty in every row today); and the record of why (`confidence`, `rationale`, `source`, `verified`, `issue`). Columns: `configs/dictionary_species_pooling.csv`.
- **`species_groups.csv`**: named sets (`SALMON` = CH, CM, CO, PK, SK; `CHAR` = BT, DV). A group may not share a code with a species, and groups do not nest. Only `lnk_species_pooling()` reads it. `lnk_presence()`'s presence groups are a separate, pipeline-facing concept and live in the bundle's `presence_groups.csv`.
- **`inst/extdata/wsg_regions.csv`** (package-level, since it is geography): each group's region and sub-region. It is hashed into the `config_hash` of any bundle declaring a tracker, because a region reassignment changes what pools.

**Resolution**, per group, target and evidence species: the most specific scope wins (wsg > subregion > region > province); at equal scope the row naming fewer groups wins; rows still tied must agree on `pool` and `obs_year_max`, or the call errors. Two identical rows are accepted. A row whose target is a group and a row whose evidence is a group tie at the same rank, so they must agree. Anything unlisted is **not pooled**, a species always counts as itself, and the target must be present in the group (`wsg_species_presence`). The known species are the presence table's columns; a code that is not a column there (`SA`, `C`, the mixed `BT/DV`) can be pooled only as an alias row, and a group named like one of them would not be caught by the collision check.

**Who reads it.** `.lnk_observation_species_map()` (`R/lnk_observation_records.R`) turns the tracker into the one record rule that the observation breaks, code 2 of the access walk and the barrier lifts all read (RUNBOOK §7, "The record rule"), and the presence check and the validator read the same map. A record counts only as a species its own group marks present. In `default` the alias rows count `SST` and `WST` as ST (and as RB where RB is present), `CCT`, `ACT` and `CT/RB` as CT, `ADV` as DV, `ABT` as BT, and `BT/DV` and `DV/BT` as BT only where DV pools into BT.

## Regions

The region is the first segment of each group's **outlet** `wscode_ltree` (the `wsg_outlet.csv` table shipped with the fresh package), not of its shallowest code, because a group can touch two drainages. LFRA's outlet is `100`, so it is Fraser, although its Boundary Bay streams are coded `900`. The thresholds query's segment-level `region` column calls those `900`: a small, known inconsistency. A sub-region is the longest whole-segment wscode prefix listed in `data-raw/wsg_regions_defs.csv`; there is one sub-region column, so nested sub-regions are not expressible. Coastal and cross-border region names are drafts, marked in that file.

## State of knowledge, 2026-11-29

Recomputed from the shipped tables: 246 groups, BT present in 167 and DV in 194.

| Region | Groups | BT present | DV present | DV → BT pooled |
|---|---|---|---|---|
| Fraser | 68 | 60 | 54 | 60 |
| Mackenzie | 65 | 50 | 39 | 50 |
| Columbia (incl. Kootenay, 7) | 17 | 16 | 15 | 16 |
| Skeena (above Hazelton, 8) | 12 | 12 | 12 | **8** |
| Stikine | 16 | 8 | 13 | — |
| Central Mainland Coast | 15 | 3 | 15 | — |
| East Vancouver Island | 9 | 2 | 9 | — |
| Yukon | 8 | 1 | 3 | — |
| Nass | 7 | 7 | 7 | — |
| South Mainland Coast | 7 | 4 | 7 | — |
| West Vancouver Island | 7 | 1 | 7 | — |
| Outer North Coast Islands | 6 | 0 | 4 | — |
| Taku | 4 | 1 | 4 | — |
| Haida Gwaii | 2 | 0 | 2 | — |
| Alsek, Skagit, Unuk | 1 each | 0, 1, 1 | 1 each | — |

DV pools into BT in **134 groups**. It is not pooled in **33 BT-present groups**: the 4 Skeena groups below Hazelton (KLUM, LKEL, LSKE, ZYMO) and the 29 in unlisted regions (BARR, BRKS, COWN, HOMA, INKR, ISKR, JERV, KINR, KITR, KLAR, KLIN, LBIR, LDEN, LISR, LNAR, MSTR, NASR, PARK, SKGT, SPAT, SQAM, SWIR, TAHR, TAYR, TUYR, UBIR, UDEN, UNAR, UNUR). The same 33 groups were unpooled at the first seed (2026-09-27, when BT was marked in 158 groups and DV pooled in 125); the nine added BT groups all fall in pooled regions, from the presence table's later resync and review. Before the tracker every one of those 33 pooled, because the rule was "wherever BT is present". The region rule moved no step 5 number (all its groups are in pooled regions); the Hazelton split dropped 852 DV records in the four lower Skeena groups.

**The seed is an operator call** (2026-09-26): inland, DV records are bull trout recorded under the other name. The Skeena rows were revised on 2026-09-27, also by operator call, after the naming history below: the Skeena region row is `no`, and the sub-region `Skeena above Hazelton` (membership in `data-raw/wsg_regions_defs.csv`) is `yes`. McPhail and Carveth (1993) support treating inland char records as unreliable to species: juveniles "can not be reliably identified except biochemically", and the two hybridize where they co-occur. Confidence is `medium` on every row.

**Where the next rows are likely to go** (counts of mixed records as of 2026-09-27). Mixed records (`BT/DV`, `DV/BT`, `DVxBT`) mark the contact zones: Skeena 48 (KLUM 26, SUST 15, MORR 4); Mackenzie 25 (FIRE 19, UOMI 5); Fraser 20 (LFRA 18); the Skagit (SKGT 6) and 3 each in KITR, HOMA and LBIR, which are unlisted regions. The lower Fraser tributaries (LFRA, CHWK) are coastal-influenced and the first candidates for a `wsg` row either way. The unlisted coastal and northern BT-present groups (Nass and Stikine above all) are where a `pool = yes` row would need evidence rather than an assumption.

## How DV and BT are recorded through time

The DV share of all BT and DV records (`decade_region.csv`; releases removed; 24,337 records, 692 undated), with the record count in brackets:

| | ≤ 1960s | 1970s | 1980s | 1990s | 2000s | 2010s |
|---|---|---|---|---|---|---|
| Columbia | 89 % (36) | 87 % (474) | 67 % (177) | **1 %** (1,384) | 0 % (743) | 0 % (1,631) |
| Fraser | 93 % (46) | 86 % (310) | 89 % (478) | 37 % (1,089) | 14 % (605) | 5 % (1,081) |
| Mackenzie | 94 % (16) | 74 % (453) | 57 % (348) | 23 % (1,016) | 9 % (1,456) | 7 % (1,562) |
| **Skeena** | 100 % (24) | 100 % (346) | 100 % (141) | **91 %** (1,742) | **86 %** (450) | **98 %** (447) |
| Coast and north | 100 % (56) | 100 % (554) | 100 % (764) | 96 % (2,247) | 89 % (1,030) | 83 % (2,461) |

**In the interior the name changed.** Char were mostly recorded as DV until the 1980s, and the name flips to BT through the 1990s, consistent with bull trout being recognised as a separate species and recording practice catching up. The streams that carry a DV record show what happened after (`dv_streams_resampled.csv`; a later BT record counts first, whenever it came):

| Region | Streams with a DV record | Later recorded as BT | Not sampled after 1995 | Sampled after 1995, DV only |
|---|---|---|---|---|
| Columbia | 163 | 74 % | 26 % | 0 % |
| Fraser | 547 | 27 % | 51 % | 23 % |
| Mackenzie | 329 | 34 % | 45 % | 21 % |
| Skeena | 1,180 | **1 %** | 14 % | **85 %** |
| Coast and north | 2,356 | 2 % | 35 % | 63 % |

In the Fraser and Mackenzie about half the DV streams were fished in the inventory era and never again, so their only char evidence is an old "DV" that is almost certainly a bull trout; where they were re-sampled it often came back BT (74 % in the Columbia, where no DV stream was re-sampled without a BT record). Pooling is well founded there.

## The Skeena is a different case

- Skeena DV is **not** a legacy name. It is still 86 % or more of char records in every decade, the 2010s included.
- 85 % of Skeena DV streams were sampled again after 1995 and still recorded only DV; only 1 % were ever later recorded as BT.
- Whatever these fish are (true Dolly Varden, a local recording convention, or both), the naming-change argument that justifies interior pooling does not cover them. Pooling the Skeena is a judgement and it carries the most weight: 1,929 of the 2,822 DV records the first seed pooled into the threshold evidence are Skeena records, mostly from the 1990s on. The adopted split keeps the 1,077 above Hazelton and drops the 852 below.

## Sensitivity: what pooling does to the BT evidence

Each scenario is a scratch tracker run through the threshold producer (`scenarios.csv`, `data-raw/species_pooling_evidence.R`): S0 the first seed with the whole Skeena pooled; **S1 the adopted tracker**, the Skeena pooled only above Hazelton (BULK, MORR, KISP, BABL, BABR, SUST, MSKE, USKE); S2 no Skeena pooling; S3 no Skeena and interior rows limited to records before 1995 (`obs_year_max` 1994); S4 S1 with the interior rows limited to before 1995. A reimplementation of the rule over the S0 evidence reproduces the producer exactly for S0–S2 and supplies the BT-only row; it cannot stand in for S3 or S4, because the producer applies the year to each record before it deduplicates locations (an earlier draft that took S3 from the reimplementation read 537 DV records against the true 543, and a P95 of 0.1203 against 0.1202).

| | DV records pooled | Rearing n | Rearing gradient P95 | Rule gives | Rearing width P5 | Spawning n (DV staged) | Bridge loss |
|---|---|---|---|---|---|---|---|
| S0 whole Skeena | 2,822 | 4,764 | 0.1348 | **0.1349** | 1.48 m | 76 | 1.7 % |
| **S1 above Hazelton (adopted)** | 1,970 | 3,988 | 0.1309 | **0.1349** | 1.47 m | 59 | 1.5 % |
| S2 no Skeena | 893 | 3,058 | 0.1204 | **0.1249** | 1.68 m | 18 | 1.0 % |
| S3 no Skeena, interior pre-1995 | 543 | 2,829 | 0.1202 | **0.1249** | 2.07 m | 9 | 1.1 % |
| S4 above Hazelton, interior pre-1995 | 1,620 | 3,759 | 0.1310 | **0.1349** | 1.57 m | 50 | 1.5 % |
| BT records only | 0 | 2,443 | 0.1253 | **0.1249** | 1.91 m | 0 | 1.2 % (from `bridge_bt.csv`) |

- **`default_tuned`'s BT `rear_gradient_max` of 0.1349 hung on a thread** (retired with #480: `default_tuned` reads knowledge's 0.1049). The rule floors the P95 to the hundredth. Under the adopted split the P95 is 0.1309, only **0.0009** above the 0.13 line where the result drops to 0.1249 (S4 is 0.0010 above); a handful of records would flip either. Without the upper Skeena (S2, S3) the rule gives 0.1249, the BT-only value. Step 5 scored both values on held-out groups and 0.1349 held ([`habitat_scoring.md`](habitat_scoring.md)), so the thread is the calibration's, not the shipped value's.
- **Rearing width** stays within the rule's 0.5 m keep band in every scenario except S3, whose 2.07 m is past it; on that evidence the rule would tighten rearing width to about 2.1 m. It was not checked against the literature.
- **The staged spawning evidence** is mostly DV. Without the upper Skeena it nearly vanishes (18 records in S2, 9 in S3).

**Validator scores** (`validate_scenarios.csv`, `default` on `fresh_default` at the time, BT, buffer 0; the model is the same in every row, only the evidence changes):

| | Any stage: n | Capture on any rearing | Rear-staged: n | Capture on any rearing |
|---|---|---|---|---|
| S0 | 5,104 | 82.4 % | 1,053 | 66.5 % |
| **S1 (adopted)** | 4,275 | 83.5 % | 628 | 66.1 % |
| S2 | 3,259 | 86.2 % | 205 | 75.6 % |
| S3 | 2,992 | 87.2 % | 2 | — |
| S4 | 4,008 | 84.1 % | 425 | 61.6 % |

Skeena DV records sit on modelled BT rearing less often than the rest, which fits them being partly true Dolly Varden, in smaller and steeper water than the interior bull trout the thresholds describe. Most of the "rear-staged" BT evidence is DV, because bcfishobs gives BT no life stage: 848 of S0's 1,053 staged records are Skeena DV, and limiting the interior to pre-1995 records leaves 2 staged records without the Skeena (S3), too few to read.

## What this leaves open

- **The year column exists but is empty.** Filling the interior rows with `obs_year_max = 1994` is S4: it keeps 0.1349, cuts the pooled evidence by 350 DV records, and rests on the mechanism the naming history shows.
- **The Hazelton split is a judgement.** Every Skeena group above and below it is mostly DV (72 to 100 % from 1995 on).
