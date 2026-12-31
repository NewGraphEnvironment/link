# Review round 4: enumeration (#712, #697)

Read at `34b80ed9` against `7d8559f2`.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: 15 headings read of 39, the 14 under "Mechanisms" (rule text; their dated tables skipped) and "Documentation Staleness"; 24 not, by heading only.
- `code-check-r.md`: 9 headings read of 142 (row order in Postgres, `data-raw/` loading the source tree, `information_schema` lookups, `[[` on a named atomic vector, testthat's relative tolerance, tests under `R CMD check`, regenerated binaries, driver values, `identical()` on reader results), some without all their dated evidence; 133 not, by heading only.
- `code-check-shell.md`: 1 heading read of 79 (the diff changes no shell script); 78 not, by heading only.
- `code-check-spatial.md`: 1 heading read of 103 (GeoPackage as a SQLite database); 102 not, by heading only.
- index, diff and changed files read from file

## Clean

No issues found.

Ordinary bug review of `data-raw/wsg_vignette_data.R`, `tests/testthat/test-lnk_config.R`, `km.R`, `trace.sql`, `config_check.R` and `rules_check.R`: no defect that fails or misleads on the inputs they read. Three things were tried and hold:

- `trace.sql` joins the two sides with an inner join, so a segment on one side only would be missed. A full join of the two Columbia `streams_habitat_bt` tables gives 187,124 rows, none unmatched.
- `km.R` ignores an `NA` on one side only. `km.csv` has `NA` on both sides or neither (ELKR's GR and KO cells are the only ones).
- `config_check.R` and `rules_check.R`, run again at this commit, give the committed `config_after.csv` byte for byte and "body identical: TRUE" three times.

Private text: the added lines were searched for home and temporary paths, network addresses, remote login commands, e-mail addresses, access tokens, bucket addresses and port numbers. Only local worker ports in the build logs matched.

## Enumeration

Shortened names: E = `data-raw/logs/bull_trout_default_697`; H = `inst/extdata/configs`. "Recomputed" means from the named CSV or the scratch schemas, in this round.

### SET A: what the diff says

CLAUDE.md, status block

1. `default`'s BT `rear_gradient_max` is 0.1349, from 0.1049: true. `H/default/parameters_habitat_thresholds.csv` BT row; the same file at `7d8559f2`.
2. The owner's judgement from BC field experience, with link's held-out check: true. The gate answer in #712 and #697's bodies and `planning/active/task_plan.md`.
3. The register proposes 0.15, so `default` departs from it: true. The register at `9abbe38e`, BT gradient row 0.15, `proposed`.
4. Six bundles read the value: true. `E/config_after.csv`, `bt_rear_gradient_max`: 0.1349 in six of 13.
5. The `default_tuned` family keeps 0.1049: true. Same file, four rows.
6. `config_hash` moves for every bundle but `bcfishpass`, the two frozen ones by description alone, and no token does (place changed by an earlier round): true. `E/config_before.csv` against `config_after.csv`: 12 of 13 hashes differ, 13 of 13 token strings equal; the frozen bundles' diff is their description only.
7. Only BT rearing moves, +825.1 km (+7.8 %), none lost: true. Recomputed from `E/km.csv`: 10,593.58 to 11,418.68, +825.10, 7.79 %; `E/trace.csv` holds only false to true.
8. 491.8 km hold 38 locations against 80 (0.47) and 37 by order (1.03), 25 in UARL: true. `E/columbia/model_verdict.csv` (491.76, 38, 80.16, 0.474, 36.77, 1.034); `model_bands.csv` UARL 25.
9. Owed: the pre-run gate; the re-model carries the value: true. `inst/extdata/` is in the diff.
10. Owed: until `default` is exported again the maps, the review set and its tiles draw 10.49 %: true. Both sides of the review set hold 0.1049 (the published `default` export predates the change; `default_tuned_review` holds 0.1049).
11. Owed: the register's tests skip `proposed` rows (place changed by an earlier round): true. Its test at `9abbe38e` drops `"proposed"` from the versions it compares.
12. Owed: what moves under `mad` comes from move 17's `default_mad` run: true. `planning/backlog.md` batch 25.
13. Owed: the schemas to drop: true. The prefixes in both `E/*/build.log` and `E/pars_480/build_pars480.log`.
14. `score480_default_tuned` and `working_score480_pars` are what the comparison is built on: true. `data-raw/wsg_vignette_data.R:152-154`; the `pars_480` build log.
15. About 8 minutes at `3eda2d94` under fresh 0.58.0, no reload of wet's flow: true. Build log, 8.3 min, fresh 0.58.0; only `default_bt1349` was classified.
16. The harness refuses unless `default` reproduces #480's digest: true. `data-raw/habitat_variants_build.R` at `3eda2d94`, lines 1184-1201; digest `d598f10f` in both files.
17. 184 of the 825 km are gentler streams joined to spawning: true. `E/trace.csv`, 184.44 km.

NEWS.md

18. Rearing up to 13.49 %, from 10.49 %: true. As 1.
19. Judgement with link's check; the old value had no recorded source: true. As 2; `research/habitat_thresholds.md:145`.
20. 825 km, +7.8 %, and nothing else moves: true. `E/km.csv`.
21. The five other configs that take it: true. `E/config_after.csv`.
22. `default_tuned` and those that extend it keep 10.49 %: true. Same file.
23. Which `config_hash` moves and why (place changed by an earlier round): true. As 6.
24. The basis is in `research/habitat_baselines.md`: true. That file's new section.
25. The Parsnip article, its map and the README figure show the new value: true. `inst/vignette-data/pars_tuned.rds` names build `default_bt1349`; the figure was opened.

README.md

26. Figure caption, places, sides and colours: true. `man/figures/readme-pars.png` opened; `data-raw/readme_figure.R`.
27. `default_tuned` drops rearing from the smallest and steepest streams and adds spawning beside larger rivers: true. Table River in `pars_tuned.gpkg`: 112.8 km of gentle and 17.0 km of steeper rearing dropped, mostly orders 1 to 3; spawning 161.2 to 199.4 km.
28. Printed threshold rows (`as.data.frame()`, rows 1 and 5): true. The example's code run; same output.
29. BT roll-up row: true. `lnk_rollup_wsg()` on `score712p_default`: 6882.15, 953.72, 5928.43, 1682.66, 2778.29, 40.16.
30. GR roll-up row: true. Same call: 4608.68, 369.82, 4238.86, 1095.23, 1694.73, 31.35.

RUNBOOK.md

31. BT and RB 12 to 14 % above `cw`, BT's at a 10.49 % gradient, before #697 set 13.49 %: true. `data-raw/logs/grayling_default_580/km.csv`, PARS: BT +13.8 %, RB +12.4 %; its base held 0.1049.

data-raw/habitat_score/README.md and the 697 inputs

32. The two files, and `default` against `default_before`: true. `variants_697.csv`, `wsg_roles_697.csv`.
33. Two bases, each half with its own `--wsgs`, `--prefix` and `--out`: true. Command lines in both build logs.
34. The held-out groups are five of #284's: true. `research/habitat_scoring.md`, "Groups"; the roles file marks ELKR, BULL, REVL, UARL, CLRH held out.
35. `variants_697.csv` and `wsg_roles_697.csv` rows: true. They match the variants and roles printed in both score logs.

E/README.md

36. The change, the gate date (2026-12-31 UTC) and its basis: true. As 1 and 2.
37. All 13 verify clean, tokens equal: true. `config_after.csv`: 0 drift rows in 13.
38. Hash moved in ten and in the two frozen bundles, the value in six (place changed by an earlier round): true. As 4 and 6.
39. `default`, `default_tuned` and the sample rebuild to the committed bodies: true. `rules_check.R` run again.
40. The fill script wrote both committed files byte for byte: true. Run again in this round into scratch, both forms; `cmp` finds no difference.
41. Two bases, link 0.127.0 at `d5ac3acd`, fresh 0.62.0, side by side: true. The stamps and the start times in both build logs.
42. Both variants classified on one segmentation: true. `built.csv` in each half.
43. PARS: 7 groups, 38.7 min: true. `E/pars/build.log`.
44. Columbia: five held out, KOTL in sample, 14 groups, 81.7 min: true. `E/columbia/build.log`; the roles file.
45. The files each half holds; access unchanged in every focal group: true. Directory listing; `base_recompute.csv`, TRUE in seven of seven.
46. `BLOCKED` lines are warn-mode checks while a base is modelled; focal groups settled in error mode: true. Their positions in both build logs.
47. `km.R`'s result: true. As 7.
48. `trace.sql`'s result, 640.4, 184.4 and 0.3 km, none lost, none unclassed: true. `trace.csv`: 640.37, 184.44, 0.30.
49. `default_before`'s `removed` band is what the move adds: true. 491.76 km there equals the five groups' sum in `km.csv` (491.75).
50. The held-out figures: true. As 8.
51. PARS 8 found, 15.0 and 5.9 expected; KOTL 4, 14.3 and 6.9; too few by order: true. `model_verdict.csv` in each half: 15.04 and 5.86, 14.25 and 6.92, both underpowered.
52. `pars_480/`: what was classified, where, and the digest that licenses it: true. As 15 and 16.
53. `pars_tuned.*` read it: true. Build names inside the `.rds`.
54. The recipe for running it again (place changed by an earlier round): true. `3eda2d94` holds `wsg_roles_480.csv` and not `pars_480/`; its harness reads the digest from `--out` and stops without it; the flags match the build log.
55. PARS BT 1,682.66 and 2,778.29 on both bases: true. `lnk_rollup_wsg()` on `score712p_default` and `score480_default_bt1349`.
56. `NOTICE` and blank lines are stripped from the logs: true. 0 of either in the six logs.

Scripts and bundles under E

57. `config_check.R` header: true. The code calls what it names, and reads the tree it is given.
58. `km.R` header: true. Its two prefixes and groups; the roll-up it calls leaves connection lines apart.
59. `km.R` comment, a species with no row in a group is left out: true. `R/lnk_rollup_wsg.R`; `km.csv` has no such rows.
60. `rules_check.R` header: true. Code read and run.
61. `trace.sql` header, the classes and the stop on "unclassed": true. The `CASE` and the last block, read against the text. The edge types listed are every one from 1050 to 1475 but 1250.
62. `default_before` description: true. Its CSV equals `7d8559f2`'s byte for byte; `extends:` resolves to this branch's `default`.
63. `default_bt1349` description: true. Its CSV differs from `3eda2d94`'s in the one BT cell; that commit is link 0.105.0 and, by `default_tuned_480/README.md`, where #480's second variants pass ran.

data-raw/wsg_vignette_data.R

64. Header, two passes over one base's segments (place changed by an earlier round): true. `default_tuned_480/built.csv` (`7ddccb74`) and the `pars_480` log, one base.
65. The block: `default_tuned` is that build's; `default` is `default_bt1349`, the one BT cell that has moved since: true. The BT row at `3eda2d94` and at this commit differs in `rear_gradient_max` only; `default_tuned`'s BT row is unchanged.
66. The rds records each side's build: true. Read from the file.
67. The new guard (config name per schema): true. It holds on the two schemas' `log` rows.

Bundle files

68. `H/default/README.md`, the departure row, value and basis: true. As 1 and 2; `bcfishpass` holds 0.1049.
69. Same row, the check took the steps to 13.49 % and not the next, counting both species: true. `research/habitat_scoring.md`, step 5.
70. Same row, it does not settle it for bull trout alone, and sources read both ways: true. 89 and 90 to 93 below.
71. Same row, the register's 15 %, and `default_tuned`'s 10.49 %: true. As 3 and 5.
72. `H/default/README.md`, the thresholds row: true. Each cell it names read in the CSV.
73. `H/default/config.yaml`, `source`: true. Same cells.
74. `synced` and `checksum`: true. `lnk_config_verify()`, 0 drift.
75. The thresholds CSV, BT row: true. One cell differs from `7d8559f2`.
76. `H/default_extrabreaks/config.yaml` description (place changed by an earlier round): true. Its CSV equals `default`'s at v0.58.0; cells for `cw` (BT, GR) and `mad` (BT, CH, GR among them) have moved since.
77. `H/default_rearbreaks/config.yaml` description (same): true. Same check.

planning/backlog.md, batch 72 (place changed by an earlier round)

78. The gate answer and "kept as it was put": true. As 2; the gate text is unchanged in the diff.
79. The change and which bundles it reaches: true. As 4.
80. Which hashes move and why: true. As 6.
81. The two test tables described: true. `test-lnk_config.R:644` and `:731-755`.
82. The comparison is at the old value and at 0.1349 from one commit: true. `built.csv` in each half, one link commit.
83. The register keeps 0.15, not compared with `default`: true. As 11.
84. The closing condition: true. It states a condition; the value and the basis it names are in place.

research/

85. `README.md` row: true. `habitat_baselines.md`'s headings.
86. `default_vs_bcfishpass.md` header, #697 added: true. Section 7.
87. Same file, section 7 (place changed by an earlier round): true. Both CSVs' BT rows; the link resolves.
88. Same file, "for BT, steeper streams since #697": true. As 87. The unchanged sentence after it, equal spawning thresholds, holds for the eight species both bundles model; GR's width differs in the files (3 m, 4 m) and `bcfishpass` does not model GR.
89. `habitat_baselines.md`, title and header: true. The logs' versions; the scripts and inputs exist; the register commit was read.
90. Same file, first paragraph, value, basis, and the register's row, width, MAD and missing spawning row (place changed by an earlier round): true. The register at `9abbe38e`.
91. Same file, link's check: 0.60, 0.71, then 8 found and about 25 expected; 0.49 and 0.40 without the Babine groups: true. Recomputed from `habitat_score_284/bands.csv`: 0.604, 0.713, 8 and 24.8, 0.489 and 0.397.
92. Same file, for a higher limit: true. The evidence table at `9abbe38e`, data rows 95 (15 %, under 1 %), 190 (14.5 %), 1312 (15.6 %), 1316 (about 16 %), 1324 (20 %, no study cited).
93. Same file, for a lower one: true. Rows 1321 and 1330 (the 10 % reading, stated by neither original), 1332 (near zero at 10 %), 487 (0.95 at 12 %), 1313, 1325 and 1345 (less often in steeper reaches), 1333 and the two Idaho rows (no relation).
94. Same file, "only BT rearing moves": true. As 7.
95. Same file, the seven table rows: true. Each recomputed from `km.csv`.
96. Same file, the split of the 825.1 km: true. As 48.
97. Same file, `mad` not measured, and the two bundles read wet's flow: true. Both method tables are `mad` throughout; `discharge_source: wet` in both.
98. Same file, the use rate, and "largely the same fish records": true. As 8 and 34.
99. Same file, the added streams are small and small streams hold fewer records per km: true. `columbia/model_size.csv`: 420.6 of 491.8 km in orders 1 to 3; core rates 1.5, 7.6 and 24.1 per 100 km by class.
100. Same file, 25 in UARL, 13 in the other four; PARS 8, KOTL 4: true. `model_bands.csv` in each half.
101. Same file, the closing reading: true. It follows from 50 and 100.
102. `habitat_scoring.md:64`: true. `verdict.csv` of #284 under both floors; `default_tuned`'s cell before and after #480; `default`'s now.
103. `habitat_thresholds.md:16`: true. Both CSVs' cells; the published table's fit.
104. Same file, `:46`: true. `default` at `3eda2d94` held 0.1049.
105. Same file, `:64`, "`default` is read before #697" (place changed by an earlier round): true. Same.
106. Same file, `:83`, "`default` holds these values": true. The table's rows against `default`'s CSV.
107. Same file, `:93`: true. As 1.
108. Same file, `:135`: true. `default_tuned`'s history; the published table's flag.
109. Same file, `:144`, the literature line (place changed by an earlier round): true. As 92 and 93.
110. Same file, `:145`: true. n 15 and P95 0.106 in that file's own table; no source is recorded for 0.1049.
111. `minimal_network.md:100` (place changed by an earlier round): true. Both builds predate this change, so BT was at 0.1049.

tests/testthat/test-lnk_config.R

112. The renamed test: true. The table holds the published table's cells and three opened maxima.
113. Its comment on BT: true. As 5.
114. The row `BT,rear_gradient_max,0.1349,0.1049`: true. Both CSVs.
115. The new test's title and comment: true. As 90.
116. "Every bundle that reads default's file, and none that has its own": true. `config_after.csv`: six at 0.1349, and the five others the test names at 0.1049. The comment describes the first list, and the six are exactly the ones that read `default`'s file.

vignettes/pars-habitat-connectivity.Rmd

117. The guard's list of five cells: true. The two bundles' BT rows differ in exactly those.
118. The guard's two gradient values: true. Same.
119. "Five bull-trout cells differ": true. Same.
120. 13.49 %, its basis, and 10.49 % in the published table: true. As 1, 2 and 5.
121. 0.35 against 0.021 m³/s, and small headwater streams drop out: true. Same rows; as 27.

Set A: 121 checked, 121 true, 0 false.

### SET B: other copies of a changed fact

The four round 3 called false, read again:

1. `planning/backlog.md`, batch 72: true now. As A78 to A84.
2. `H/default_extrabreaks/config.yaml`: true now. As A76.
3. `H/default_rearbreaks/config.yaml`: true now. As A77.
4. `research/minimal_network.md:100`: true now. As A111.

Copies round 3 called still true, read again:

5. `H/bcfishpass/parameters_habitat_thresholds.csv`, 0.1049: true, the parity value.
6. `H/default_tuned/README.md` and `config.yaml`: true. Its CSV regenerates byte for byte (A40).
7. `H/default_tuned_parent/` README and `config.yaml`: true. They claim nothing of `default`'s BT rearing.
8. `H/default_tuned_xing/` README and `config.yaml`: true. Same.
9. `H/default_tuned_review/` README and `config.yaml`: true. Its CSV regenerates too (A40).
10. `H/default_mad/` README and `config.yaml`: true. It reads `default`'s file.
11. `H/default_xing/` README and `config.yaml`: true. Same.
12. `H/default_minimal/`, `default_minimal_mad/` and `default_parent/`: true. Same.
13. `inst/extdata/review_segment_v1.yaml`: true. It states no BT rearing limit for `default`.
14. `inst/extdata/review_tiles_v1.yaml`: true. Same.
15. `RUNBOOK.md`, other passages on `default` against another bundle (`:1199`, `:1340-1364`, `:1623`, `:2085-2181`, `:2440-2465`, `:2690-2706`): true.
16. `research/habitat_discharge.md`: true. Its rows are about discharge minima, unmoved.
17. `research/habitat_discharge_models.md:107-131`: true. It is a dated comparison of `default_tuned` with `default_mad`.
18. `research/habitat_validation.md:45-61`: true as dated; it says it is not today's `default`.
19. `research/species_pooling.md:85-110`: true as dated scenarios.
20. `research/rule_flexibility.md:22`: true.
21. `research/habitat_rearing_km.md`: true. Builds under named issues.
22. `data-raw/query_habitat_thresholds_obs.R`: true. It reads `default`'s current value.
23. `data-raw/thresholds_knowledge_fill.R`: true. Run in this round.
24. `tests/testthat/test-lnk_pipeline_classify.R`, 0.1049: true. A fixture.
25. `R/lnk_habitat_validate_band.R`, example: true. It does not name `default`'s value.
26. `vignettes/pars-habitat-connectivity.Rmd:92-103`: true. The BT row is `bcfishpass`'s.
27. `CLAUDE.md`, older status blocks: dated history, accepted.
28. `NEWS.md`, older entries: dated history, accepted.
29. `planning/backlog.md:342-350` and `:537`: a dated note and the gate as put, accepted.

Places round 3 did not list, found by meaning:

30. `data-raw/species_pooling_evidence.R:347`, a figure label placing 0.1349 in `default_tuned`: out of date since #480, not by this change; a label on a dated figure. Not a finding.
31. `research/habitat_baselines.md:7`, the bundles GR's and CH's cells reach: true for the four it names. `default_xing` and `default_minimal_mad`, added later, also read them; it is about #583 and not this change. Not a finding.
32. `planning/backlog.md:1783`, what the README printed before the build: the plan's context, true when written. Not a finding.
33. Issue bodies #697 and #712: true. They give the decided value and its basis.

Set B: 33 checked, 0 false; 2 out of date for reasons older than this change (30, 31), 3 dated history.
