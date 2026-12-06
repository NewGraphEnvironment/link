# Code check, round 2 (#583)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); under "Rules that stand alone", "Documentation Staleness". The other headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" were not read (the diff is config values, prose, two small R scripts and three SQL files).
- code-check-r.md: by heading: "Postgres row order is never fixed unless the query fixes it", "A `data-raw/` script must load the source tree, not the installed package", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package" (applied to config_check.R, rules_check.R, km.sql, trace.sql, ch_other_waterbody.sql and the two test files). All other headings not read.
- code-check-shell.md: none read in full (no shell in the diff; the SQL runs through psql `\copy` with no psql variables, as round 1 noted).
- code-check-spatial.md: none read (ch_other_waterbody.sql reads FWA attributes and polygon keys only).

## Verified, no finding

- **The round-1 fix holds in every copy** (CLAUDE.md:28, NEWS.md, research/habitat_baselines.md, the logs README:42-47), checked against `trace_other.csv` per segment:
  - Every GR "other" row on edges 1000/1100/2000/2300 (cw 629, mad 125) has gradient at most 0.0349 and passes its size test at both values: width at least 1.5 m under cw, `mad_m3s` at least 0.021 under mad. No GR "other" row is on an edge outside those four or 1200/1450.
  - The GR lake lines (cw 206 rearing and 56 `lake_rearing`; mad 35) are all on edges 1200/1450. fresh's `.frs_rule_inherits()` (fresh `R/utils.R`) gives an L or W rule no inherited gradient, width or MAD test, so "the lake rule, which reads neither" is true.
  - All 14 CH "other" rows have `mad_m3s` below 0.28 (at most 0.1307). `ch_other_waterbody.csv` puts all 14 in wetland polygons. I re-ran the placement against local fwapg: each segment's start measure lies inside exactly one FWA feature, and that feature is the one the SQL picked, with the same edge type. CH's rearing W rule (`default/rules.yaml`) inherits nothing (same fresh helper), so "no minimum decides them" holds.
- km.csv against every published number: cw GR rearing +934.53 and spawning +276.30; mad GR rearing +712.58; CH rearing −217.09 (−217.78 + 0.69); 694.0 km and 215.0 km in band. CH, BT and RB do not move under cw, and spawning does not move under mad. PARS matches #480: 1,481.84, 1,588.12, 1,828.18.
- model_verdict.csv and totals.csv:
  - GR rearing: 940.0 km, 3 found, 21.85 expected, 0.137, "not habitat".
  - GR spawning: 276.3 km, 1 found, 22.64 expected, 0.044, "not habitat".
  - GR locations: on rearing 224 → 227 of 244 accessible, on spawning 206 → 207.
  - CH: the `default_mad` removed band holds 0 chinook locations, the core holds 19, and n_rearing is 19 in both mad variants.
- The register at knowledge `cd0208c4` (`inst/method/baselines.csv`) gives GR's six values and CH's six exactly as the new test pins them. Its notes support each sentence quoted from it ("2 of 152 visits"; 0.21/0.25 m³/s spawning flows that are not MAD; Woll's winter table the same as its summer one, so dropping "summer" changes nothing).
- Checksums:
  - In `config.yaml`, `default` (43e2f0e6…) and `default_tuned` (699ef96d…) each equal `shasum -a 256` of their thresholds file.
  - Both scratch `*_before` thresholds files equal origin/main's (29afa9c2…).
  - The committed `variants_583.csv` and `wsg_roles_583.csv` have the md5 that `stamp_score.txt` records.
- `config_before.csv` / `config_after.csv`: drift 0 and tokens unchanged in both; `config_hash` moved for exactly the five bundles named. `rules_check.log`: all three rules bodies are identical.
- Build logs:
  - 12 `BLOCKED` lines in `build_583.log`.
  - The madb pass's re-classify of `default` gives the six digests in `base_habitat_digest.csv`.
  - The base took 61.4 min and the madb pass 7.4 min.
- `research_check.sh`: `habitat_thresholds.md` 2,999 words, `habitat_baselines.md` 608 and `habitat_discharge.md` 2,407, all OK.

## Findings

- **[severity: fragile]** inst/extdata/configs/default_mad/config.yaml:4-6 — The `description:` says `default_mad`'s streams are sized by "the MAD ranges in default's parameters_habitat_thresholds.csv (converted from its width minima, link#307)".
  - After this diff that is false for two more cells: GR `spawn_mad_min` 0.2 was converted from a 4 m width the row no longer holds (it is now 3 m), and CH `rear_mad_min` 0.5 comes from Woll 2015 through the register.
  - The diff rewrote the same fact in this bundle's README.md:14, which now says which minima are converted and which are not, and in `default/config.yaml`'s `source:` text. It left this copy, the manifest's own description. The plan's grep (`GR[^|]{0,60}(4 m|0\.20?\b)`) cannot match it, because the sentence names no species.
  - The sentence was already loose before the move (CH, CO, ST and WCT were never converted). Still, it is the one copy of the fact this diff edited elsewhere and left standing, in published text.
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** tests/testthat/test-lnk_config.R:480 and planning/active/task_plan.md:76 — The test title still reads "default's MAD ranges for BT, GR, KO and RB are its width minima converted (#307)".
  - The comment added under it now says GR's spawning 0.2 is not converted from the current width, so the title and the body disagree.
  - The Phase 1 checkbox at task_plan.md:76 is ticked `[x]` and lists, as done, "its title stops claiming GR's is width-converted if 0.2 is kept". 0.2 was kept (decision 2), and the title was not changed.
  - Under the repo's Working Conventions ("PWF checkboxes are an integrity contract"), a ticked box must name what ran. Either change the title, or reword the box to what happened.
  - **Rule:** none

index, diff and changed files read from file
