# Findings — Backlog move 23: Which crossing and lift rules default adopts (#535)

## Issue context

**If we do it:** `default` decides, with a source for each, which measured crossing rules it starts from, and whether bull trout also pass a barrier two salmon or steelhead records sit above. **If we never do:** the rule table and the several-lift mechanism built in 0.93.0 stay unused in `default`, which keeps the province's crossing status and one lift rule per species.

Move 23 of link's backlog, [`planning/backlog.md`](../blob/main/planning/backlog.md). Waits on moves 22 (the `acc` row's version rule, and `vocabulary.csv`) and 24 (`research/`). It lands before move 17. Start it with `/planning-init <this issue>`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 23, and places it nowhere in the backlog file.

## Batch 32: Which crossing and lift rules `default` adopts

**Why here:** one `acc` row and one write-up in `research/barrier_rules.md`.

**Touches:** `inst/extdata/configs/default/parameters_barrier_rules.csv`, a new `inst/extdata/configs/default/parameters_barrier_lifts.csv`, `research/barrier_rules.md`, `inst/extdata/vocabulary.csv`.

**Decided at the gate:** the values and their sources (outlet drop, slope times length, width ratio, the province's scores); unassessed crossings; POTENTIAL; field assessments as a source; the second BT rule's province-wide count, then adopt or reject.

| issue | title |
|---|---|
| #341 | Barrier rules as config: compare scenarios of what counts as a barrier at a crossing |
| #520 | Adopt or reject a second BT lift rule in default: two salmon or steelhead records since 1990 |


### #341

## Status (2026-11-24): the mechanism shipped in link 0.93.0 (#479); what `default` adopts stays open here

The rule table, its evaluator, the one predicate, the run log and the first scenario comparison landed in link 0.93.0 (#479, PR #521). This issue now holds only the choice it left open: **which measured rules `default` adopts, and from what source.** Write-up: `research/barrier_rules.md`, "Which crossings are human-made barriers". Evidence: `data-raw/logs/barrier_rules_341/`.

What the comparison found, under `bcfishpass` on ADMS and BULK: measured against outlet drop above 0.6 m or slope times length above 120, most crossings PSCIS calls a barrier or potential barrier are neither. Using the measured rules in place of the province's result for PSCIS crossings turns 779 of BULK's 1,564 from barrier to not (ADMS 27 of 69). Neither measurement exists for 566 of BULK's assessments. Adding the measured rules to the province's result adds 1 barrier in BULK and 3 in ADMS. So the province's result reads more than those two measurements.

## Problem

What counts as a barrier at a crossing was fixed in code, so a program could not ask "what if we used our rules instead?" and compare the answers.

## Done in 0.93.0

- [x] **One predicate.** The four `barrier_status IN (…)` sites read `.lnk_sql_barrier_selected()`, which reads `crossings.barrier_rule_id`.
- [x] **A bundle rule table,** `parameters_barrier_rules.csv`, with a dictionary (`dictionary_parameters_barrier_rules.csv`). `default` and `bcfishpass` ship one row, the source's own status, which reproduces today's barrier set: every persisted table equal to the build before it on 11 groups in both bundles, and the marker on exactly the status set.
- [x] **Answers from more than one table.** A rule reads `crossings` or the PSCIS assessment (`pscis_assessment`, with `slope_length` derived as `culvert_slope` times `length_or_width`). Our own field assessments as a source are not built.
- [x] **Retired** `lnk_thresholds()`, `thresholds_default.csv`, `lnk_score()` and `lnk_source()`.
- [x] **The run log records the rule set** (`log_parameters_barrier_rules`).
- [x] **Measured whether a rule change can be applied by recompute:** not a full re-model, but `crossings` is not persisted, so a rule that widens the barrier set re-runs the crossings phase per group, then the recompute. `lnk_aggregate()` takes 11 to 24 s and `lnk_access()` 6 to 30 s per group.
- [x] **Compared two scenarios** on #321's parity groups (above).

## What stays open

- **Which values `default` starts from,** with a source for each: outlet drop, slope times length, width ratio, or the province's component scores.
- **Unassessed crossings.** Do they keep their modelled type? They have no measurements (566 of BULK's assessments have neither measurement).
- **POTENTIAL.** Does it stay a status of its own in our rules, or become a set of conditions?
- **Our own field assessments** as a rule source.

## Target shape (written down, not built)

The rule table carries a `species` column (`*` only today) and an `outcome` column (`barrier` only today), so later axes are new values and rows, not a redesign:
- **`species`.** Passability differs between species; that is the split-out issue for #201 and #83.
- **Conditions on segment attributes and time.** For example, a 2 m pipe at a June–July discharge of 5 m³/s blocks chinook. Discharge per segment and month comes from wet (#331).

Where each piece lives: fresh does network traversal and aggregation; link decides what a barrier is; wet supplies flows and temperature.

Relates to #321 (the per-crossing totals these scenarios are compared through) and #331. The `lnk_score()` / `lnk_thresholds()` origin is #11 and #3.


### #520

**If we do it:** `default` decides, on measured lifts, whether bull trout also pass a barrier that two or more salmon or steelhead records since 1990 sit above. **If we never do:** the rule `bcfishpass` uses for BT stays unexamined in `default`, and the mechanism #479 built for it goes unused.

Follow-up to #479 (backlog move 11), which shipped several observation-lift rules per species (#236): a bundle's `parameters_barrier_lifts.csv` adds rules beside each species' `parameters_fresh.csv` row, a barrier lifts where any rule is met, and each evidence row names its rule. `default` declares no further rule. The owner's decision at #479's plan gate: not in that PR, with this issue to adopt or reject the rule.

**The candidate.** BT, rule `salmon`: `observation_species` CH;CM;CO;PK;SK;ST, threshold 2, floor 1990-01-01 (equal to those species' floors, as `lift_floor` requires), buffer 20 m, control applied. "Passable by salmon, passable by BT": `bcfishpass`'s BT access rule counts salmon and steelhead records with BT's own (`model_access_bt.sql`), at `default`'s salmon count of 2.

**What is measured so far** (`data-raw/logs/lift_rules_236/`, `research/barrier_rules.md`): on #479's eleven proof groups (TABR, LSAL, SALR, ADMS, ELKR, BULK, UPCE, PCEA, LPCE, FINA, PARS) the candidate adds 2 BT lifts, both in ADMS, both beside a barrier ADMS holds. A scratch bundle declaring it runs through prepare and persist (ADMS: 3 lifts under the rule, 2 of them by it alone).

**To do**
- Measure it province-wide on a `default` build at 0.93.0 or later with `data-raw/logs/lift_rules_236/measure.R` (no build needed: it reads the kept working schemas), and the BT accessible km the added lifts open.
- Read the added lifts' records: whether a salmon record above a BT barrier is evidence for BT in the places it adds lifts (the record rule, aliases and the presence of BT there).
- Decide: adopt (one row in `default`'s `parameters_barrier_lifts.csv`, sourced and dated, and a new `acc` token), or reject with the numbers in `research/barrier_rules.md`.


## What planning found (2026-11-30, at `ddcbd599`, on this host's local fwapg)

Probes, not measurements of record: Phase 3 makes the PSCIS ones reproducible (`data-raw/logs/barrier_rules_535/`).

### The province's result is its own five-score protocol

`whse_fish.pscis_assessment_svw`, 19,905 assessments, one per crossing:

| original result | current result | type | n | final score |
|---|---|---|---|---|
| BARRIER | BARRIER | CBS | 10,330 | 20 to 42 |
| PASSABLE | PASSABLE | OBS | 5,320 | none |
| POTENTIAL | POTENTIAL | CBS | 1,667 | 15 to 19 |
| UNKNOWN | UNKNOWN | OTHER | 1,438 | none |
| PASSABLE | PASSABLE | CBS | 865 | 0 to 14 |
| UNKNOWN | UNKNOWN | CBS | 195 | none |
| BARRIER | PASSABLE | CBS | 81 | 21 to 39 |
| POTENTIAL | PASSABLE | CBS | 5 | 16 to 19 |
| UNKNOWN | PASSABLE | CBS | 4 | one scored (34) |

- Of the 12,949 assessments carrying a final score, 12,948 sit inside their class's range: the original result is a function of the final score.
- Measurements present: outlet drop 13,603; culvert slope 13,509; length 16,319; stream width ratio 12,712. Neither outlet drop nor slope times length: 6,227, nearly all of them open-bottom or unknown structures; only 12 of the 11,997 in today's barrier set (current result BARRIER or POTENTIAL) have neither.
- Against today's set of 11,997: outlet drop above 0.6 m or slope times length above 120, in place of the result, takes 9,429 out (7,772 BARRIER, 1,657 POTENTIAL) and brings 41 in. So #341's ADMS and BULK finding ("most crossings PSCIS calls a barrier are neither") holds province-wide, and its cause is that the result reads five scores, not two measurements.
- 90 crossings have a current result that differs from the original (remediated or re-assessed): a rule on the scores reads the original. 87 of them are scored 15 or more with a current result of PASSABLE (81, 5 and the one UNKNOWN scored 34).
- One scored assessment is outside its class's range: original result UNKNOWN, final score 34.

### Where the crossing statuses come from (`R/lnk_crossings_union.R`)

PSCIS: the current result, after `user_pscis_barrier_status`. CABD dams: passability code (1 barrier, 2 POTENTIAL, 3, 5 and 6 PASSABLE, 4 UNKNOWN). Modelled crossings: open-bottom PASSABLE, everything else POTENTIAL, after the modelled-crossing fixes. `fresh_default.barriers` (0.78.2) holds 489,670 modelled rows, 10,121 PSCIS, 2,443 CABD.

### Tokens

- `.lnk_vocabulary_spec_acc()` digests further lift rules (rule columns, not `date`, `source`, `notes`) and only barrier rules whose `outcome` is not `barrier`; `.lnk_barrier_rules()` refuses any other outcome. So a crossing rule never moves `acc`, and a lift row always does.
- Tests naming `acc-v8`: `test-lnk_vocabulary.R` (two lines), `test-lnk_log.R` (one).
- `pretest_inputs.csv` already maps `parameters_barrier_lifts.csv` (observations) and `parameters_barrier_rules.csv` (crossings, dams).
- `R/lnk_log.R` and `R/lnk_persist_init.R` already snapshot both rule files per run.

### What this host holds

- `fresh_default`: 241 groups at 0.78.2 (`acc-v5`), plus the seeded 0.68.0 history rows. No schema at 0.93.0 or later.
- 115 `working_<wsg>` schemas, of the 0.78.2 run. `lift_rules_236/measure.R` needs a group's `natural_barriers`, control and habitat tables; these are the older code's (copies held by every scanner, controls filed by group).
- Prepare's steps are separate helpers (`R/lnk_pipeline_prepare.R`): `_prep_load_aux`, `_prep_observations`, `_prep_gradient`, `_prep_natural`, `_prep_overrides`, then `_prep_minimal`, `_prep_network`, `_prep_dams`. The count needs the first four and `lnk_barrier_overrides()`; it skips the network and near-river work.
- First-party packages: fresh 0.57.0 (the pin); crate 0.21.0 installed, 0.22.0 released.

### Open to salmon or steelhead, closed to bull trout, on the 0.78.2 build

`fresh_default.streams_access` joined to `streams`: 14,448 segments, 3,686.6 km, in 38 groups have `access_bt = 0` and a salmon species or steelhead above 0; BT accessible km are 583,353. Not the candidate's count: that build lifted salmon on five records, counted DV as BT everywhere, and a salmon habitat confirmation lifts for salmon only.

### Why the candidate and steelhead's own rule coincide

ST's `parameters_fresh` row lists CH;CM;CO;PK;SK;ST, threshold 2, floor 1990-01-01, buffer 20, control applied: the candidate's values. A BT barrier (gradient 25 % or more, falls, user-definite) is also an ST barrier (20 %). Both rules read the same `natural_barriers`, the same `observations_province` and the same control, and the record map does not depend on lift rules, so the candidate's lift set is ST's own observation lifts, position for position, in every group (confirmed by the plan review).

### A lift row is not a change in access

`lnk_barrier_overrides()` tests every row of `natural_barriers` (all four gradient classes and falls) for every rule of every species, with no presence test, and persist keeps a lift wherever the group holds a natural barrier within 1 m. So "lifts the candidate adds for BT" counts 15 % and 20 % positions, which never block BT, and groups where BT is not marked present (88 of the presence copy's 246 rows, before the overlay). `lift_rules_236/candidate_default.csv`'s counts are of that kind.

## What the build found (2026-12-01, m4, local fwapg)

### bcfishpass's BT rule counts salmon and steelhead records (Phase 2)

`smnorris/bcfishpass@3bd2824`, `model/01_access/sql/model_access_bt.sql`: a BT barrier (gradient 25 % or 30 %, falls, subsurface flow) is dropped where any one record of BT, CH, CM, CO, PK, SK or ST sits upstream (`fwa_upstream(..., false, 20)`, `n_obs >= 1`, no date floor, no control), or where user habitat classification for any of those species sits upstream (200 m tolerance). Its comment: "any features passable by salmon/steelhead should also be passable by BT". The `bcfishpass` bundle's BT row reproduces it (BT;CH;CO;SK;PK;CM;ST, threshold 1, floor 1900-01-01, control not applied). So #520's source holds: bcfishpass counts salmon and steelhead toward BT. The candidate differs from it in three ways: it does not pool salmon records with BT's own toward one count, it needs two, and it applies the control and the 1990 floor, as `default`'s salmon rules do.

### The province's scores are its protocol, read two ways the 2011 text does not say (Phase 3)

`data-raw/logs/barrier_rules_535/protocol.sql`, `protocol.out`. Source: BC Ministry of Environment (2011), *Field assessment for determining fish passage status of closed bottom structures*, section 3.2.4 and Table 2 (in the Zotero library, `moe2011Fieldassessment`). Recomputing the five component scores from the measurements:
- By the document's text (a bound such as "1-3 %" inclusive, full embedment at over 30 cm **or** over 20 % of the diameter): 1,792 of the 11,963 assessments with every measurement get a different final score (15 %). Every difference is at a class bound (slope exactly 3 %: 1,217; outlet drop exactly 30 cm: 355; length exactly 30 m: 157; width ratio exactly 1.3: 36) or embedment (239 with one of 30 cm and 20 % but not both).
- By the view's reading (each bound goes to the higher class; full embedment needs **both** 30 cm and 20 %): 2 of 11,963 differ (0.02 %). The final score is the sum of the five component scores wherever all five are stored (11,971 of 12,949); 978 lack one component and still carry a final score.
- The plan's stop ("more than 1 % disagree") is read as not met: the two readings are named, apply uniformly, and are the province's implementation of its own table, so the result is the protocol as the province applies it. Recorded here and in `research/barrier_rules.md`, so a later rule written on the measurements uses the province's bounds, not the text's.

## Errors Encountered

| Error | Resolution |
|-------|------------|
