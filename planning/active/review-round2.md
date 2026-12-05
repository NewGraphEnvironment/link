# Code-check round 2, link#480 (HEAD 71887be0, base b424bbdf)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped); from "Rules that stand alone", none in full (the index lines only); about 70 headings not read.
- code-check-r.md, by heading: "`identical()` on two reader results tests the reader, not the file", "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "Inside a dplyr verb, a column named like a local variable wins", "`unlist()` prefixes a `split()` group's name, so reassembling by name silently yields all-NA". About 190 headings not read.
- code-check-shell.md: index lines only (the one shell change is an added `echo`); about 140 headings not read.
- code-check-spatial.md: index lines only (the vignette and figure scripts use sf reads and writes the index covers); about 130 headings not read.

## What was checked

Round 1's fixes first:

- `data-raw/barriers_seed.R`. The new species, override-file and pipeline-key checks (lines 96-120), traced against `lnk_load_overrides()` and `crate::crt_ingest()`. The same `identical()` comparison on `loaded` passed in `habitat_variants_build.R`'s `bundle_cfg()` at the build commit (`7ddccb74`, `stamp_build.txt`), so readr's `problems` pointer does not reach it. Also traced: the `config_hash` check against `.lnk_config_hash()`, which hashes files and not the in-memory schema; the reused-root check against `lnk_downstream_files()`, whose `run_id` comes from the manifest's `group_parts` and is text, like `log.run_id`; the attribute copy against `lnk_downstream_load()`, which reads `manifest`, `built` and `inputs`, and filters `inputs` to the groups it loads. `default` and `default_tuned` resolve to the same species in the same order (rules.yaml keys).
- The new data files. `group_minutes.csv` sums to 19 closure groups at 80.3 min and 50 line-rule groups at 173.7. `seed.csv` gives 7.2 and 3.9 min. `timeouts_default_tuned.txt` has 9 lines. `coverage_default_mad.csv` has BULK at 440 of 26,099, LARL at 19 and LSKE at 1,572.
- Each changed prose line against these files, `km_totals.csv`, `wsg_roles_480.csv`, `model_skipped.csv` and both thresholds CSVs.
- The habitat_score README's claim that "the score stops" on the model-only inputs: `habitat_variants_score.R` stops when a variant's method table puts its groups on another model than its row names (`default_tuned` is all `mad`).

Then the rest of the branch:

- `R/lnk_discharge.R`: the temp-table join and the coverage count.
- `R/lnk_log.R`: the coverage columns and the soft wrapper.
- `R/lnk_preflight_discharge.R`.
- `thresholds_knowledge_fill.R`.
- The bundle-variant paths in `habitat_variants_build.R` and `_score.R`.
- `habitat_validate_inputs.R`.
- `wsg_vignette_data.R`, the vignette and the README.
- `build_rules.R`, `regen_provenance.R`, and the `study_area_run.sh` line.

No code defect found outside the prose below.

## Findings

- **[severity: bug]** RUNBOOK.md:2542-2543 and 2554-2555, data-raw/barriers_seed.R:11-15 and 24-26, NEWS.md:9, data-raw/study_area_run.sh:1784. These still say that two bundles at the same `cut` and `acc` tokens hold the same barrier and override rows. They also list token mismatch as the only refusal ("It refuses when the two bundles resolve to another `cut` or `acc` token, or when a source group's newest finished build is not the source bundle at those tokens"). Round 1 found that premise false, and its fix in `barriers_seed.R` lines 96-120 says so ("The tokens key the network, but a barrier row also reads files and keys they do not cover"). The script now also refuses on other species, on any differing override file but the thresholds and method table, on any differing pipeline key but schema and discharge, and on a source build whose `config_hash` is not the source bundle's today (lines 103-120, 147-149, 179-184). So the script contradicts its own header, and the RUNBOOK and decisions-block text an operator acts on describe a condition the code does not use. Inside a round 1 fix: yes. The fix changed the code and left these restatements unchanged.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** RUNBOOK.md:2248-2253. The bullet opens "`default` and `default_tuned` carry MAD ranges for BT, GR, KO and RB", and the round 1 rewrite then says "`default_tuned`'s come from knowledge's published thresholds table since #480 (BT rearing 0.35 …)". Only BT rearing's MAD minimum comes from knowledge's table. `default_tuned/parameters_habitat_thresholds.csv` carries `default`'s converted values for BT spawning (0.041), GR (0.20 and 0.021), KO (0.041) and RB (0.041 and 0.021). `default_tuned/config.yaml` itself says "GR rearing, fitted on width, runs on default's MAD floor". Inside a round 1 fix: yes.
  - **Rule:** none

- **[severity: bug]** research/habitat_discharge_models.md:60. "The fill is a bundle knob, `pipeline: discharge_fill`, set in `default_tuned` only (`default` and `bcfishpass` set none …)". `default_mad/config.yaml` sets `discharge_fill: true` on this branch. Round 1 fixed the same claim in RUNBOOK §7 (line 2281) and in this file's line 62, but not here. Inside a round 1 fix: no (its sibling line was fixed).
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: bug]** inst/extdata/configs/default_tuned/README.md:22, inst/extdata/configs/default_tuned/config.yaml:7-8, research/habitat_thresholds.md:18 and 33. Each lists BT spawning's "width 2 m" as a cell `default_tuned` fills and reads. The bundle puts every group on `mad`, and under `mad` the `*_mad_*` ranges replace channel width (RUNBOOK §7, "Not every column is live on link's path"), so BT spawning is sized on `default`'s MAD floor of 0.041 m³/s and the width of 2 is never read. These texts say exactly that for GR rearing ("fitted on width; under `mad` it runs on `default`'s MAD floor") and are silent about BT spawning, which is in the same position (its table row reads "fitted (`cw`)"). A reader takes width 2 m to be live. Inside a round 1 fix: no.
  - **Rule:** none

index, diff and changed files read from file
