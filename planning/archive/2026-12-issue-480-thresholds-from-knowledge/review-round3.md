# Code-check round 3, link#480 (HEAD 8261aa20, base b424bbdf)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms`, table rows skipped (all 14). From "Rules that stand alone" and later sections: index lines only. About 75 headings not read.
- code-check-r.md, by heading: "`on.exit()` at a script's top level never fires", "`download.file(quiet = TRUE)` never tells you the HTTP status", "A URL handed to a reader goes through R's 60 s connection timeout", "A `data-raw/` script must load the source tree, not the installed package", "`identical()` on two reader results tests the reader, not the file". About 195 headings not read.
- code-check-shell.md: index lines only. The one shell change is an `echo` line, and round 2 already reviewed it. About 140 headings not read.
- code-check-spatial.md: index lines only. No spatial code changed in this round's scope. About 130 headings not read.

index, diff and changed files read from file

## Mechanism

**A restated fact is corrected only at the sentence a reviewer cites. Nobody enumerates the other sentences that restate it.**

Two lists agree only by accident:

- the places the author edited (the cited line, or the file being changed);
- the places that restate the fact, as a value, a list, a quantifier or a "so"/"as … require" justification, across NEWS, the RUNBOOK, research, the config READMEs, script headers and evidence READMEs.

Every round 1 and round 2 finding falls in the gap between the two lists. A compression ("shared tokens ⇒ the same rows"; "`default_tuned` reads knowledge's table"; "the refusals are X and Y") is true at one site. It reappears unqualified at the others. The sweep went by file or by wording, never by claim. So each fix leaves a sibling behind: a retired value still in the present tense, a shorter copy of a list, a justification resting on a premise that the fix itself disproved.

Code has the same failure. A guard added in round 1 to `barriers_seed.R` (the reused-root check) was described in round 2 as running "before writing anything". It runs inside the load loop.

## Places (each with verdict)

### (a) What `default_tuned` reads

| Place | Verdict |
|---|---|
| `inst/extdata/configs/default_tuned/README.md` table (BT spawning MAD row added in round 2) | holds |
| `inst/extdata/configs/default_tuned/README.md`, "The MAD maxima are `default`'s (CH 100, CO 40, ST 60 m³/s rearing)" | **finding 5** (incomplete list; the sibling list in `default_mad/README.md` was fixed in round 1) |
| `research/habitat_thresholds.md:5,9,11`, table at 13-31 | holds as cell values. On line 11, the "so the two share segments and access" justification is **finding 6** |
| `research/habitat_thresholds.md:33` (GR fitted on width, runs on the MAD floor) | **finding 3** (round 2's BT-spawning fix not applied here) |
| `research/habitat_thresholds.md:37,88,130` | hold |
| `research/habitat_discharge.md:3,5,9`, table 11-19, line 21 | hold |
| `research/habitat_discharge.md:33` ("`default_tuned`'s 0.96") | **finding 4** |
| `research/habitat_discharge_models.md:3,93,106` | hold (dated to #331) |
| `research/habitat_discharge_models.md:5,21,44,76` | hold (the #300 design, dated 2026-10-02) |
| `research/habitat_discharge_models.md:114` ("beside `default_tuned` it changes knowledge's filled thresholds alone") | **finding 2** |
| `research/habitat_discharge_models.md:129` ("knowledge's table fills only the rearing pairs") | **finding 7** |
| `research/habitat_discharge_models.md:130` | holds against `km_totals.csv` |
| `research/habitat_rearing_rules.md:7` | holds against `default_tuned/dimensions.csv` |
| `research/habitat_scoring.md:5` | holds (the harness can score them; the inputs are qualified in the habitat_score README) |
| `research/habitat_scoring.md:64` ("`default_tuned` keeps 0.1349 either way") | **finding 4** |
| `research/species_pooling.md:92` | holds |
| `research/README.md:41` | holds |
| RUNBOOK.md:2094 ("Tune in `default_tuned`") and `inst/extdata/configs/bcfishpass/README.md:22` | **finding 8** |
| RUNBOOK.md:2109 ("`default_tuned` is a thin bundle") | holds (about `extends:`; the bundle README says it holds five files) |
| RUNBOOK.md:2248-2254 (round 2 fix) | holds within the bullet's scope (BT, GR, KO, RB) |
| RUNBOOK.md:2258-2263, 282, 331, 794, 1930 | hold (inheritance unchanged) |
| RUNBOOK.md:2331 ("beside `default_tuned` the filled thresholds alone") | **finding 2** |
| NEWS.md, first #480 bullet and its sub-bullets | hold against both thresholds CSVs and `km_pars_bulk.csv` |
| README.md:11-13, vignette 523-600 | hold. The vignette compares cells, and its `stopifnot()` checks the moved set |
| `data-raw/logs/default_tuned_480/README.md` | holds |

### (b) `default_mad` and which bundles set `discharge_fill`

| Place | Verdict |
|---|---|
| RUNBOOK.md:2281-2282, 2295 | holds (`grep -l discharge_fill */config.yaml` lists `default_mad` and `default_tuned` only) |
| `research/habitat_discharge_models.md:60,62` (round 2 fix) | holds |
| `research/habitat_discharge.md:9,41` | holds |
| `inst/extdata/configs/default_mad/README.md`, config.yaml | holds against both thresholds CSVs (maxima list complete after round 1) |
| `data-raw/logs/default_mad_389/README.md` | holds against `seed.csv`, `discharge_join.csv` and `coverage_default_mad.csv` |
| NEWS.md, the #387/#389 bullet | holds ("runs everywhere" reads loosely as the covered groups) |

### (c) What `barriers_seed.R` checks

| Place | Verdict |
|---|---|
| `data-raw/barriers_seed.R:25-30`, RUNBOOK.md:2556-2560 ("refuses, before writing anything, … and when `--root` holds another build") | **finding 1** |
| `data-raw/barriers_seed.R:100-106` ("as `habitat_variants_build.R`'s `bundle_cfg()`") | **finding 9** |
| NEWS.md:9 (round 2 fix) | **finding 10** |
| `data-raw/study_area_run.sh:1784` (round 2 fix) | holds |
| RUNBOOK.md:2543-2546 (round 2 fix) | holds |
| `research/habitat_discharge_models.md:112` | holds |
| `research/habitat_discharge_models.md:114` ("as their shared `cut` and `acc` tokens require") | **finding 6** |
| `data-raw/logs/default_mad_389/README.md:14-16` | holds |

### (d) Ladders retired; which harness inputs still build

| Place | Verdict |
|---|---|
| `data-raw/habitat_score/README.md:14-26` | holds |
| `data-raw/habitat_score/README.md:27-29` (structure variants listed under "What they still build and score", `variants_364.csv`) | **finding 11** |
| `data-raw/habitat_score/README.md:31-35, 41-56, 80-101` | holds against `bundle_cfg()` and the files in `data-raw/habitat_score/` |
| `data-raw/habitat_variants_build.R:190-200`, `_score.R:7-14, 120-127` | holds |
| NEWS.md, the ladders sub-bullet | holds |
| `research/habitat_scoring.md:5`, `habitat_thresholds.md:37` | hold |

### (e) Flow-coverage log columns

| Place | Verdict |
|---|---|
| RUNBOOK.md:2320-2327 | holds against `.lnk_discharge_coverage()`, `.lnk_discharge_read_each()` (near-river pairs are counted through `.lnk_discharge_read_rules()`) and `.lnk_log_discharge_coverage()` |
| NEWS.md, R/lnk_log.R `cols_log` comment, `lnk_preflight_discharge()` roxygen | hold |
| BULK 440 of 26,099 | holds against `coverage_default_mad.csv` |
| `research/habitat_discharge_models.md:131` | holds (LARL 19 and LSKE 1,572 are the minimum and maximum of the 19 rows) |

### (f) The discharge join's temp table

| Place | Verdict |
|---|---|
| R/lnk_discharge.R:419-445 | holds. It is equivalent to the old `UPDATE … FROM (subquery)`, since the temp table is restricted to the groups' FWA lines, which the working streams split |
| NEWS.md ("same values; LNIC 6.4 s") | holds as compressed. The values were checked on BULK, and LNIC gives the time (`discharge_join.csv`) |
| `data-raw/logs/default_mad_389/README.md:34-37` | holds |

## Findings

1. **[fragile] `data-raw/barriers_seed.R:177-188`, with its header at 25-30 and RUNBOOK.md:2556-2560.**
   - **The claim.** The header and the RUNBOOK say the script "refuses before writing anything … when --root holds other builds of a group than that one".
   - **The code.** The reused-root check sits inside the per-target loop. It runs after `lnk_downstream_load()` has already written earlier targets' dependencies into the target schema.
   - **The case.** A reused root can hold some groups at the source's newest run_id and others at an older one. That is the case after the source re-models some groups, which is what the check exists for. A target whose dependencies are current then loads them, and a later target whose dependencies are stale then stops. The schema is left partly seeded, against the stated contract.
   - **Remedy.** Compute `stale` over the union of every target's `lnk_downstream_files()` rows (or over the manifest's `group_parts` run_ids against `src`) before the loop.
   - **Inside a round 1/2 fix:** yes. Round 1 added the check; round 2 wrote "before writing anything" over it.
   - **Rule:** code-check.md "A guard that fails toward pass" ("Where the guard sits": "A precondition must be evaluated … ahead of any" write).

2. **[bug] RUNBOOK.md:2330-2331 and research/habitat_discharge_models.md:114.**
   - **The claim.** "`default_mad` … beside `default_tuned` [measures / changes] the filled thresholds alone".
   - **The configs.** `default_tuned` also carries its own `dimensions.csv` and `rules.yaml`. CH `rear_near_river` is `both` there; `default`, and so `default_mad`, has `wetland_flow`. The two bundles therefore differ in CH rearing's near-river scope, a rules difference, as well as in the thresholds.
   - **What still holds.** Line 130's "only where knowledge's table fills a cell" is still true, because the scope sits inside the filled CH rearing cell. "Thresholds alone" is not.
   - **Inside a round 1/2 fix:** no.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a restatement dropping a condition).

3. **[bug] research/habitat_thresholds.md:33 (and the cell table at line 18).**
   - **The text.** Line 33 still names GR rearing as the only fitted-on-width rule that runs on `default`'s MAD floor under `mad`: "GR rearing was fitted on width; under `mad` it runs on `default`'s MAD floor (0.021 m³/s) with the published gradient".
   - **The config.** BT spawning is in the same position. The `default_tuned` CSV holds `spawn_mad_min` 0.041, and every group is on `mad`, so the width of 2 is not read.
   - **Round 2's fix.** It named this file at lines 18 and 33 but edited only `default_tuned/README.md`. `research/habitat_discharge.md:13` already says it ("BT spawning was fitted on width").
   - **Inside a round 1/2 fix:** yes. Round 2's finding was applied in one of the places it named.
   - **Rule:** code-check.md "A fix lands in one of two callers that share a harness".

4. **[bug] research/habitat_discharge.md:33 and research/habitat_scoring.md:64.**
   - Both lines are unchanged by the branch, and both state a retired `default_tuned` value in the present tense:
     - habitat_discharge.md:33: "the converted 0.20 sits just under it and `default_tuned`'s 0.96 above it". Since #480, `default_tuned`'s GR `spawn_mad_min` is 0.20 (the table on line 15 of the same file says so).
     - habitat_scoring.md:64: "so `default_tuned` keeps 0.1349 either way". It reads 0.1049 now (habitat_thresholds.md:130). `species_pooling.md:92` was re-tensed on this branch for the same fact; this line was not.
   - **Inside a round 1/2 fix:** no.
   - **Rule:** code-check.md "Written data outlives the fix" ("When a derived value changes, enumerate every artifact quoting it").

5. **[bug] inst/extdata/configs/default_tuned/README.md, "The MAD maxima are `default`'s (CH 100, CO 40, ST 60 m³/s rearing)".**
   - **The configs.** `default_tuned`'s CSV also caps WCT rearing at 40 and WCT spawning at 59.15.
   - **Round 1's fix.** Round 1 found this list incomplete in `default_mad/README.md` and fixed it there. The sibling sentence was left.
   - **Inside a round 1/2 fix:** no (its sibling was).
   - **Rule:** code-check.md "A fix lands in one of two callers that share a harness".

6. **[fragile] research/habitat_thresholds.md:11 and research/habitat_discharge_models.md:114.**
   - **The text.** Both justify shared segmentation and access by the tokens alone:
     - habitat_thresholds.md:11: "It resolves to … `default`'s cut, access and gradient tokens, so the two share segments and access".
     - habitat_discharge_models.md:114: "Accessible km are the same in all three bundles …, as their shared `cut` and `acc` tokens require".
   - **The branch's own premise.** Round 1 disproved this premise. Its fix states the opposite at `barriers_seed.R:100-106`: "The tokens key the network, but a barrier row also reads files and keys they do not cover".
   - **What holds.** The conclusions are true here, because the three bundles also inherit every barrier input. The stated reason is the falsified one, and a reader will reuse it for a bundle that overrides a correction file.
   - **Inside a round 1/2 fix:** no. These are restatements the round 1 and round 2 sweeps did not reach.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (justifications that were never measured; restatements by behaviour of a second function).

7. **[bug] research/habitat_discharge_models.md:129.**
   - **The text.** It says "Converting their minima as #307 did, or tuning them (knowledge's table fills only the rearing pairs)".
   - **The configs.** For the salmon, knowledge's table also fills the rearing MAD minima: `default_tuned` holds CH `rear_mad_min` 0.75, CO 0.1 and ST 0.5, against `default`'s 0.28, 0.03 and 0.02. So it tunes minima as well as pairs (rearing only; no salmon spawning row is fitted).
   - **Inside a round 1/2 fix:** no.
   - **Rule:** none.

8. **[bug] RUNBOOK.md:2094 and inst/extdata/configs/bcfishpass/README.md:22.**
   - **The text.** Both are unchanged and both tell the operator to tune in `default_tuned`: "Tune in `default_tuned`, never here" and "Calibrated values belong in `default_tuned`".
   - **What changed.** Since #480, `default_tuned/parameters_habitat_thresholds.csv` is generated by `data-raw/thresholds_knowledge_fill.R`, from `default`'s file plus knowledge's table at a pinned md5. The bundle README's "When the table moves" says how it changes, and the tests expect its cells.
   - **The effect.** A hand-tuned cell is overwritten by the next fill and fails `test-lnk_config.R`. Tuning now belongs to knowledge (habitat_thresholds.md:3 Status: "link keeps no calibration of its own").
   - **Inside a round 1/2 fix:** no.
   - **Rule:** code-check.md "Written data outlives the fix" (enumerate every artifact quoting a changed fact).

9. **[fragile] data-raw/barriers_seed.R:100-106.**
   - **The comment.** "every pipeline key but the schema and the discharge source and fill, must be the same in both bundles (as habitat_variants_build.R's bundle_cfg())".
   - **The code.** `bundle_cfg()` (`habitat_variants_build.R:628-653`) checks species, the `cut`/`acc`/`grad` tokens and the override files. It does not compare pipeline keys.
   - **The consequence.** The two callers that guard "same barrier inputs" now differ. A bundle variant whose barrier-relevant pipeline key differs from the base's (`cabd_additions_barriers`, `observation_record_date`, …) is classified on the base's barriers and access without a refusal, while the seed refuses the same pair. No shipped bundle differs in those keys today. The comment asserts a parity that does not exist.
   - **Inside a round 1/2 fix:** yes. Round 1 wrote the comment and the pipeline-key check.
   - **Rule:** code-check.md "A fix lands in one of two callers that share a harness".

10. **[bug] NEWS.md:9 (round 2 rewrite).**
    - **The text.** "(it refuses other override files or pipeline keys, a stale source build, or a root holding other builds)".
    - **The code.** It does not refuse a differing habitat thresholds file or method table, nor a differing `discharge_source` or `discharge_fill` (`barriers_seed.R:113,116-117`). Those exceptions are exactly what lets the documented `default` → `default_tuned` / `default_mad` seed pass, so read as written the NEWS line says that seed is refused.
    - **Also missing.** The species refusal (lines 107-110). RUNBOOK §8c and the script header carry both.
    - **Inside a round 1/2 fix:** yes (round 2).
    - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression drops the condition).

11. **[bug] data-raw/habitat_score/README.md:17 and 27-29.**
    - **The claim.** Under "What they still build and score:", the README lists "Structure variants (#364, #327) … `variants_327.csv` and the structure rows of `variants_364.csv`".
    - **The same README disagrees.** Line 63 says #364's structure rows "build only on `default` as it stood before #364 changed it (link `b26d406f`); afterwards they equal the base".
    - **The build.** `habitat_variants_build.R:471-483` stops on a structure variant equal to the base. At HEAD `default`'s CH and CO already carry `rear_wetland_flow=stream`, so `ch_door_stream` and `co_door_stream` equal the base and the whole `variants_364.csv` build stops. `variants_327.csv` still builds (its `dims` differ from `default`).
    - **Round 1's fix.** It added "the score stops on them at HEAD" to the model-only bullet and not to this one.
    - **Inside a round 1/2 fix:** no (its sibling bullet was).
    - **Rule:** code-check.md "A fix lands in one of two callers that share a harness".
