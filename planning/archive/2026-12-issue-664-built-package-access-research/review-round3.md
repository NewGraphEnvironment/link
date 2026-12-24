## Checklist read

- Index of applicable headings: read.
- `code-check-python.md`: read in full. The diff holds no Python.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (table rows skipped), and "Documentation Staleness".
- `code-check-r.md`, by heading: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree", "A database driver's value is not a base R type", "Postgres row order is never fixed", "An `information_schema` lookup", "`sprintf(\"%g\", x)`".
- `code-check-shell.md`, `code-check-spatial.md`: no heading names a shape this diff changes (R, SQL, Markdown).
- `planning/` files in the diff were left out; they are outside set A.
- index, diff and changed files read from file

## Mechanism

A sentence was checked against what was in hand when it was written (one file, one wording, one build or artifact), not against each referent it names: which build, which time, which set of groups or species, which rule in the current code. Corrections then travelled by file and wording rather than by fact. Copies of an old fact that sit under another topic, in other words (an explanation inside a different measurement, an "Owed" bullet, a "Facts" bullet of another status section), stayed in the present tense.

## Set

Size 100: 67 sentences the diff wrote or changed (A), 33 other copies of changed facts (B). TRUE 82, STALE/FALSE 4 (all in B), OUT OF SCOPE 14 (all in B). B was found by searching the named files for each fact in several phrasings, so it is complete only as far as those searches.

### A. Sentences written or changed (67: all TRUE)

Table rows count as one each. Quoted "What this said then" text is not counted.

**CLAUDE.md (15)**

| # | line, claim | checked against |
|---|---|---|
| 1 | 532: a group writes an override only beside a natural barrier it holds | `.lnk_sql_override_held()` |
| 2 | 676: lifts on 2 since 1990; BT, RB, WCT on 1 | `default/parameters_fresh.csv` |
| 3 | 724: at 0.78.2, `R/` has moved since | `settled.txt`, `git log -- R/`, schema `log` |
| 4 | 875: one holder per position since #479 | `.lnk_sql_gradient_held()` |
| 5 | 950: validator wants `linear_feature_id`, `fresh_default` lacks it | `lnk_habitat_validate.R:437`, database columns |
| 6 | 964: rebuilt province-wide, 0.78.2 | `settled.txt` |
| 7-8 | 974: rebuilt since; validator still refuses, `lnk_persist_init()` adds the column | same as 5, `lnk_persist_init.R` |
| 9-10 | 985: 241 of 241 settled, 234 gated, 7 with no habitat rows, 0 failing; `fresh` known for 12 | `settled.txt`, `settled_groups.csv`, `settled_species.csv`, `log.species` |
| 11 | 987: one holder; older builds keep copies | code, `barrier_rules.md` |
| 12 | 988: KO 129 groups, PCEA FINA FINL in, CARP out, threshold 2, Peace rows lift | `presence.csv`, `lift.csv`, `parameters_fresh.csv` |
| 13 | 990: fresh closed the tolerance | fresh#258 (closed, not planned, 2026-12-03) |
| 14-15 | 1042: thresholds logged 241 of 241; `fresh` has the table for 12 | `settled.txt` |

**RUNBOOK.md (8)**

| # | claim | checked against |
|---|---|---|
| 16 | the 1.6-3.5 %, 17 %, 90 % figures belong to the 2026-10-17 build before the gate | `access_disagree_349/classes.csv` |
| 17-18 | the gate is what settles A and A′; it is needed for B anyway | fresh 0.62.0 `<=` test, fresh#258 |
| 19 | Peace rows sat under four groups; one holder since #479 | `groups_blocked.csv`, code |
| 20-21 | RB rule; steelhead count since #501; RB had no rule before | `parameters_fresh.csv`, `species_pooling.csv` |
| 22 | §8c: holder is the owner or another scanner, so a group with no segment of the path can hold a row | code (the fallback) |
| 23 | `fresh_default` at 0.78.2, every reader refused | `settled.txt`, `log` dates against `R/` |

**research/study_area_run.md (1)**

| # | claim | checked against |
|---|---|---|
| 24 | line 34: persisted under each until #479; closure misses readers in 150 of 241 | code, `recompute_early_374/README.md` |

**research/access_columns.md (37)**

| # | claim | checked against |
|---|---|---|
| 25 | header: date, issues, producers | the diff, the files |
| 26 | export reads `access` (#423) | `lnk_scenario_export.R:239-240` |
| 27 | "Measured 2026-10-19, before #349" | `summary.md` (note 1) |
| 28 | tolerance closed; fresh tests `<=` at 0.62.0 | fresh at `v0.62.0`, fresh#258 |
| 29 | whole groups blocked at the measurement | `groups_blocked.csv` |
| 30 | rules now: both thresholds 2 since #427 | `parameters_fresh.csv` |
| 31-33 | KOTL barriers closed to GR; one BULL record, BULL unmarked; ELKR stays blocked | `lift.csv`, `presence.csv`, the overlay |
| 34-36 | UKEC lifts on 3; Peace rows on 172 to 244; KO marks | `lift.csv`, `presence.csv` |
| 37 | built at threshold 5; holds the KO lifts, not GR | `log_parameters_fresh` at 0.78.2, `lift.csv` |
| 38-39 | persisted under each; one holder since #479 | code |
| 40-41 | 17 records against 5 then; 129 groups and 172 now | `groups_blocked.csv`, `lift.csv`, `presence.csv` |
| 42-44 | RB rule; steelhead since #501; BT salmon rule | `parameters_fresh.csv` (note 3), `species_pooling.csv`, `parameters_barrier_lifts.csv` |
| 45-46 | measured 2026-10-19 (settle counts; verification build) | run stamps (note 1) |
| 47 | settled means the last write was a gate | `settled.R`, `wsg_recompute_one.R` |
| 48 | read 2026-12-24 with the invariant | `settled.txt` |
| 49-53 | five table rows | `settled.txt` (the `fresh` versions cover its 12 logged groups, as bullet 57 implies) |
| 54-55 | settled but old; no RB or KO habitat, predates #427 and #479 | `settled.txt`, version order |
| 56 | the seven groups: no species logged, no habitat rows | `log.species` = `{}` in both schemas, `settled_species.csv` |
| 57 | 205 unknown, no log, 15.4 million rows with no access row | `settled_groups.csv`, 16,708,387 − 1,330,224 = 15,378,163 |
| 58 | `score284_*` gone | `pg_namespace` |
| 59-60 | pre-#349 builds unsettled; recompute-only settles | driver mechanics |
| 61 | re-model first: RB, KO, BT lifts come only that way | holds (note 2) |

**access_columns_658/README.md (6)**

| # | claim | checked against |
|---|---|---|
| 62 | three reads, run 2026-12-24 | `settled.txt` |
| 63 | two scripts load the tree (0.115.1, fresh 0.62.0), one uses DBI | script sources, `DESCRIPTION` |
| 64-66 | what `settled.R`, `lift.R`, `presence.R` answer | script sources and outputs |
| 67 | `persisted_lift` is what `fresh_default` holds | `lift.R` |

### B. Other copies (33)

**STALE/FALSE (4)**: F1 to F4 below.

**TRUE (15)**

| # | copy | why |
|---|---|---|
| 5 | `barrier_rules.md:20` one holder, with the fallback | matches the code |
| 6 | `barrier_rules.md:31` owner rule complete for 0.93.0+ builds | no position on `fresh_default` needs the fallback (line 20) |
| 7 | `bcfp_segmentation_parity.md:55` one holder since 0.93.0 | matches |
| 8 | `barrier_rules.md:13` copies | past tense |
| 9 | RUNBOOK export section, 7.7M rows on their own lines | dated 2026-11-12 |
| 10 | RUNBOOK near-river bullets (pre-#364 schema; missing column refused) | code |
| 11 | RUNBOOK placeholder guard | conditional on the build's version |
| 12 | RUNBOOK §3 "schemas built before it are unsettled" | mechanics |
| 13 | RUNBOOK §5 threshold 5 | the `bcfishpass` bundle |
| 14 | RUNBOOK "would publish unsettled flags" | mechanics |
| 15 | RUNBOOK "`default` pauses nothing since #516" | `species_modelled.csv` |
| 16 | `species_presence.md:131` lift thresholds | `parameters_fresh.csv` |
| 17 | `habitat_validation.md:21` spawning capture not strictly a subset of accessible | still so, through overlay rows and the one-way gate |
| 18 | `habitat_validation.md:69` `score284_<variant>` | what the script writes |
| 19 | CLAUDE.md:981 "only RB counting" | the rule row still reads `RB`; steelhead arrive by pooling |

**OUT OF SCOPE (14)**

| # | copy | reason |
|---|---|---|
| 20-26 | CLAUDE.md status text: the #479 holder sentence, the #465 7.7M rows, #349 "Four mechanisms", the 0.68.0 rebuild headlines, "while RB is paused", the #432 header, `score284_default` | what a release did or measured |
| 27-28 | `species_presence.md:50` (KO in four groups), `species_paused.md` | dated measurements |
| 29 | RUNBOOK §6d "only DUNC in `fresh_default`" | dated 2026-10-14 |
| 30-33 | READMEs of `prefilter_409`, `recompute_early_374`, `barrier_copies_386`, `downstream_export_465` | dated evidence records |

## Findings

**F1. `research/minimal_network.md:64` states the old lift thresholds and pause as current.**
It reads: "`default` lifts a natural barrier for BT on one record and for salmon and steelhead on five since 1990. ... RB's belong to a paused species, which cuts nothing."
- Salmon and steelhead lift on 2 since #427 (`default/parameters_fresh.csv`).
- BT also lifts on two salmon records since #535 (`parameters_barrier_lifts.csv`).
- RB is modelled since #501 (`species_modelled.csv`).

The header dates the proof 2026-11-02, when the sentence held, but the sentence is in the present tense in a file revised in place. It should be put in the past tense, tied to that build, with the current rule or a pointer to it.
Rule: `code-check.md`, "Documentation Staleness".

**F2. `CLAUDE.md:881` says barrier copies can still disagree.**
"Copies of one barrier held by several groups can disagree under group-filtered controls (2 rows today); a draft issue asks whether to fix it, which would let the narrower owner rule save ~11 more minutes."
- #479 (0.93.0) fixed it: controls apply by position and one group holds each gradient position (RUNBOOK §5, "One holder per position").
- The owner rule of `recompute_deps.R` is complete for a schema built at 0.93.0 or later. What remains open is the scheduler's move to it.

This is not a re-model "Owed" line that a later run paid. The same section's line 875 was marked superseded and this one was not.
Rule: `code-check.md`, "Documentation Staleness".

**F3. `CLAUDE.md:766` says copies are persisted once per group.**
"natural views hold co-located copies of a barrier persisted once per group". This is true of builds before 0.93.0, `fresh_default` 0.78.2 included, and false of later ones. It is the fact line 875 now marks superseded, in another section's "Facts" list. It should say "until #479".
Rule: `code-check.md`, "Documentation Staleness".

**F4 (low; the branch did not touch this line). `RUNBOOK.md:3793` overstates "by its owner alone".**
"From 0.93.0 each gradient position is persisted by its owner alone".
- `.lnk_sql_gradient_held()` (`R/lnk_barriers_unify.R`) gives the position to the lowest-coded modelled scanner when the owner is not modelled or does not scan the line.
- `research/barrier_rules.md:20` and the branch's own new §8c sentence say so.
- Under `default`, no position on `fresh_default` needs that fallback (`barrier_rules.md:20`), so this is wrong about the rule, not about that schema.

It should read as §8c does: "the owner, or, where the owner would never hold it, another group that scans the line".
Rule: `code-check.md`, "Documentation Staleness".

## Notes, not findings

1. The three "Measured 2026-10-19" dates in `access_columns.md` are Vancouver dates. The run stamps in `access_disagree_349/` read 2026-10-20 UTC, and stored artifacts are kept in UTC by convention.
2. "the RB, KO and BT lifts ... arrive only with a re-model" leaves out the grayling lift at the UKEC falls, which the same file reports and which also needs a re-model. The sentence is not false.
3. "one record, any date" means no date floor. An undated record still never counts toward a lift (RUNBOOK §5).
