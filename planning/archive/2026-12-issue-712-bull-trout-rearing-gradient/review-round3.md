## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of the 14 headings under `## Mechanisms` (table rows skipped) and "Documentation Staleness"; the other 24 headings not read.
- `code-check-r.md`: 7 headings, 135 not. "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "A database driver's value is not a base R type — and it fails twice"; "Regenerated binaries churn git even when nothing changed"; "A `data-raw/` script must load the source tree, not the installed package"; "`identical()` on two reader results tests the reader, not the file"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package". All but the `identical()` one were read for their first 3.6 kB only.
- `code-check-spatial.md`: 2 headings, 101 not, each for its first 2.5 kB. "A GeoPackage is a SQLite database, and that leaks in three ways"; "The same leak reaches R and OGR SQL, and a GeoPackage's bytes are not its content".
- `code-check-shell.md`: 0 headings read, 79 not (the diff adds no shell script).

index, diff and changed files read from file (generated tables, planning files and the large .md files read in the worktree at `fda53d02`)

## Findings

- **[severity: fragile]** planning/backlog.md:1760, :1776, :1792, :1798 and :537 (not in the diff) — batch 72, the entry this branch carries, still says the value goes "0.1049 to 0.15 in `default`, exactly 0.15 and not 0.1549", that a value other than 0.15 "goes into the knowledge repository's register first, since its test compares the two", and that the batch "Closes when `default` holds 0.15". The branch ships 0.1349, nothing goes into the register first, and that test skips the row because it is marked `proposed` (its `setdiff(unique(r$link_version), "proposed")`). The issue's own body was corrected on all three; this file was not. Once the move is ticked, the backlog records it as done with a value `default` does not hold and a closing condition that was not met, in the file sessions read to plan the province-wide builds. The same entry counts five bundles taking the value and nine hashes moving, where it is six and twelve. Lines :342-350 are a dated read and can stay. Correct the entry here or with the tick.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** inst/extdata/configs/default_extrabreaks/config.yaml:15-18 and inst/extdata/configs/default_rearbreaks/config.yaml:11-14 — the sentence round 2's fix wrote lists what has moved in `default`'s thresholds since v0.58.0 "on `cw` groups (GR in link#580, BT rearing gradient in link#697)", and the list is not complete. link#364 gave `default`'s CH row a rearing near-river pair (`rear_river_measure` `model`, 15 m width, 3 m³/s, within 1,000 m). Under `cw` it reads the width, and it acts on CH's 1050/1150 rearing rule in `default`'s `rules.yaml`, which carries no `near_river: false`. Both frozen files equal `default`'s at v0.58.0 byte for byte and have no near-river columns. So a reader using the list to decide which species a `cw` comparison is safe for is told chinook's thresholds have not moved there. Name CH's pair (link#364), or say that the list is examples. (This is one of the places earlier rounds changed.)
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Documentation Staleness"
- **[severity: fragile]** research/minimal_network.md:100 (not in the diff) — the comparison of the switch to `mad` on the two networks quotes "BT rearing in PARS +14.2 % here, +14.0 % there" and then says "CH and GR are not quoted, #583 having moved their values". By that sentence's own rule bull trout's figure should no longer be quoted without a note: both builds had BT rearing at 10.49 %, and #697 has moved it. As written it tells a reader that the species quoted still hold the values they were measured at. This branch added exactly that note to the same measurement at RUNBOOK.md:2625 ("BT's measured at a 10.49 % rearing gradient, before #697 set 13.49 %") and not here.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked and found true

- The register at `9abbe38e`: BT's gradient row is 0.15 and `proposed`, width 1.5 and MAD 0.021 are placeholders, there is no BT spawning row, and its test leaves `proposed` rows out. Each literature statement in research/habitat_baselines.md agrees with that row's note and with the literature file's section.
- `km.csv`, `trace.csv`, `model_verdict.csv`, `model_bands.csv` and `model_size.csv` against every figure in the README of the evidence, CLAUDE.md, NEWS.md and research/habitat_baselines.md: 825.1, 640.4, 184.4 and 0.3 km; 491.8 km with 38 found, 80.2 and 36.8 expected; UARL 25 and the other four 13; PARS 8 and KOTL 4, both underpowered by order.
- `config_before.csv` against `config_after.csv`: 13 bundles, 12 hashes moved, `bcfishpass`'s not, six values moved, tokens equal.
- `default_before`'s file equals main's; `default_bt1349`'s differs from the one at `3eda2d94` in the one cell; the harness reproduced `d598f10f` first; BT's gradient is the only BT cell of `default` moved since.
- README's printed rows and whole roll-up, re-run read-only on `score712p_default`; the same BT spawning and rearing km on `score480_default_bt1349`; `pars_tuned.rds` names the two schemas the script reads; the figure shows what its caption says.
- Private text: searched the added lines for home and temporary paths, network addresses, e-mail addresses, tokens, tunnel and login details, private repository names and machine names. The one machine name outside planning/ is in the evidence README's build record, which the brief accepts.

## The mechanism

One assumption is behind the earlier findings and these three: that a statement about another artifact (a register's test, a frozen bundle's file, an earlier build, a plan's closing condition) stays true while the text being edited is right. Two things follow. The statement is written from what the author knows of the artifact and not read back from it (the test's skip, the "literature agrees" line, the list of moved cells). And the change is looked for by its number, so text that depends on the value without printing 0.1049 or 10.49 % is not found (the departures file, the frozen bundles' advice, the use-rate section, the minimal-network comparison).

## Places the mechanism reaches

False now (4 places, the three findings):

1. planning/backlog.md, batch 72 and its row — false now (0.15, the register first, the closing condition, five and nine bundles).
2. inst/extdata/configs/default_extrabreaks/config.yaml, description — incomplete now (CH's near-river pair missing).
3. inst/extdata/configs/default_rearbreaks/config.yaml, description — the same.
4. research/minimal_network.md:100 — false by its own exclusion rule.

Still true:

5. inst/extdata/configs/default/parameters_habitat_thresholds.csv and config.yaml (`source`, `synced`, `checksum`) — true; the checksum matches the bytes.
6. inst/extdata/configs/default/config.yaml, description — true; it names the departures file, which now has the entry.
7. inst/extdata/configs/default/README.md, the bullet and the file row — true.
8. inst/extdata/configs/default_tuned/config.yaml and README.md (0.1049 as filled; "every other cell is default's") — true.
9. inst/extdata/configs/default_tuned_review, `_parent` and `_xing` — true; they name no BT rearing cell of `default`.
10. inst/extdata/configs/default_mad, `_minimal`, `_minimal_mad`, `_parent` and `_xing` — true; they speak of `default`'s file as inherited, and their size-model text is about width and MAD.
11. inst/extdata/configs/default_extrabreaks and default_rearbreaks, `gradient_classes` comments and thresholds files — true; both are frozen, and the classes are said to come from fresh's file.
12. inst/extdata/configs/default_extrabreaks/README.md and default_rearbreaks/README.md — true; no threshold is stated.
13. inst/extdata/configs/bcfishpass (file and README) — true; 0.1049 is the parity value.
14. inst/extdata/parameters_habitat_rules.yaml, parameters_habitat_dimensions.csv and `default`'s rules.yaml — true; no BT gradient is baked in.
15. inst/extdata review and tiles contracts, and the dictionaries with configs/README.md — true; they state no BT rearing limit for `default`. The published review set and tiles draw the old one until the next export, which CLAUDE.md's "Owed" says.
16. R/ and man/ — true; the one mention is `lnk_habitat_validate_band()`'s example on #284's ladder.
17. README.md, rows, roll-up, figure and caption — true, re-run.
18. NEWS.md, new entry — true.
19. RUNBOOK.md:2606-2628 — true with its new note; its other passages on `default` against `default_mad`, `_tuned`, `_xing` and `_parent` state what each isolates, which holds.
20. CLAUDE.md, first status block — true.
21. vignettes/pars-habitat-connectivity.Rmd, comparison section, its guard, table and captions — true. Its parameter table at :92-103 gives BT as `bcfishpass`'s 0.1049, true.
22. data-raw/wsg_vignette_data.R — the block is true. The header at :34 still says the comparison "reads one build"; it now reads two passes over one base's segments, and the block and the cache say so.
23. data-raw/readme_figure.R, build_rules.R, thresholds_knowledge_fill.R, barriers_seed.R, audit_configs.R — true; they read the file or name no value.
24. data-raw/query_habitat_thresholds_obs.R and species_pooling_evidence.R — true; they read `default`'s current value, so a re-run compares with 0.1349.
25. data-raw/habitat_score/README.md and the 697 inputs — true.
26. research/habitat_baselines.md, research/README.md and research/default_vs_bcfishpass.md (§7 and "Linear km differs") — true.
27. research/habitat_thresholds.md, the three notes, both tables, and the BT rearing paragraph and its literature line — true.
28. research/habitat_scoring.md, the new sentence — true.
29. research/rule_flexibility.md:22 (`bcfishpass` differs from `default` in thresholds) — true.
30. research/habitat_discharge_models.md:130 (`default_tuned` differs from `default_mad` only in filled cells, BT both stages) — true.
31. tests/testthat/test-lnk_config.R, both blocks — true. test-lnk_pipeline_classify.R's 0.1049 is a fixture. test-thresholds_knowledge_fill.R uses its own small table with no BT rearing row, so its changed-cell list holds.

Dated history:

32. CLAUDE.md, the older status blocks (2026-09-26 to -29 on 0.1349 in `default_tuned`; #480; #389).
33. NEWS.md, the entries for #284, #283, #290, #480 and the extra-breaks bundle.
34. planning/backlog.md:342-350, a verification note dated 2026-12-29.
35. research/habitat_scoring.md, step 5's tables and ladder.
36. research/habitat_discharge.md:36-39, before and after #307.
37. research/habitat_discharge_models.md, #300, #305 and #331's scores, and the five-group table headed 2026-12-05.
38. research/habitat_discharge_scoring.md, #302 and #331's scores.
39. research/habitat_validation.md:45-61, headed as the run of 2026-09-27 and "not today's `default`".
40. research/species_pooling.md:85-110, #290's scenarios.
41. research/known_suspected_km.md, observation_breaks.md, habitat_rearing_km.md, habitat_rearing_rules.md and barrier_rules.md, builds under named issues; the first two and the last concern access, breaks or marks, which the value does not move.
42. research/minimal_network.md, the sections other than :100, builds at named commits.

42 places: 4 false or incomplete now, 27 still true, 11 dated history.
