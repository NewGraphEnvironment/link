# Code-check round 3, branch 711

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under `## Mechanisms`, table rows skipped, and 6 of the rest: "Do not edit files a long test run is reading", "A preview flag is only safe if it previews", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Process Visibility", "Credentials". 19 not read.
- `code-check-r.md`: 11 headings, evidence blocks left out and one cut at 9,000 characters: `on.exit()` at top level, `data-raw/` loads the source tree, a database driver's value, a value compared as `::text`, `sort()`/`order()` collation, `file(open = "wb", encoding = )`, `stats::aggregate()`, `tolerance`, Postgres row order, `function(...)` mock, `ifelse()` all-NA. 131 not read.
- `code-check-shell.md`: 8 headings, read the same way: two bash 3.2 traps, Quoting (cut), `mktemp`, `wait` with no argument, S3 multipart ETag, second `trap … EXIT`, failed `cd`, `a && b || c`. 71 not read.
- `code-check-spatial.md`: 5 headings: GeoJSON in a projected CRS, a name is not a key, FWA `upstream_route_measure`, FWA main flow, tippecanoe. 98 not read.

index, diff and changed files read from file. The index and the full copy of the changed files were used as printed in the checkout and the diff; generated CSVs and logs were summed by script. `planning/active/` was skimmed, not checked.

## Mechanism

A count is made over one set and the sentence then names that set by a shorter or wider noun. The producer's qualifier (assessed, on main flow, measured, in this group, carrying a load record, under the tuned model) sits in the script or the table and is lost when the figure is written into prose. The figure stays right, so checking the figure does not catch it. Two forms: the noun is too wide ("crossings" for assessed crossings, "each input" for the four with a load record), or a property of some members is given to all ("the network" for two configs' rearing).

A fix can bring it back. Finding 1 is in text rewritten after round 2: the correction put "`default` counts as barriers" in and took "assessed" out.

## Enumeration

103 claims, taken sentence by sentence from the files named in the brief; 6 rows are findings (in bold), and four more are looser than their source and not worth a change.

| # | where | sentence | verdict |
|---:|---|---|---|
| 1 | evidence README | "when an assessed crossing is a human-made barrier by its outlet drop (0.5 m or more) instead of by the province's result" | holds. Corrections stand over both, said below |
| 2 | evidence README | the first trial "stays at its own address"; `default_tuned` "has since gained rearing on its main rivers" | holds. Listings equal; rearing up for CH, CO, ST only |
| 3 | evidence README | "Four builds at one commit (`46236696`) from one load of each input" | holds. `log`: one `link_sha`; `log_input`: one identity for each of the 11 inputs that carry one (4 `loader`, 7 `probe`). Two carry none: the tuned pair's discharge table and `fwa_stream_networks_order_parent`. `verify/inputs.txt` shows 4 (finding 3) |
| 4 | evidence README | run table: 13 / 2 and 7 seeded; 75, 21, 70, 20 minutes; run ids | holds. `log`, `builds/steps.tsv` |
| 5 | evidence README | "1,145 of the 1,735 placed crossings as barriers, 1,039 by the province's result and 106 by a reviewer's correction" | holds for assessed crossings: 1,039 of 1,145 read BARRIER or POTENTIAL. "Placed crossings" leaves "assessed" to the title; see finding 1 |
| 6 | evidence README | "870 stop being barriers and none starts"; 1,051 to 260, 94 to 15 | holds. Persisted barriers, both groups |
| 7 | evidence README | "the same 870 as on 2026-12-19" | holds. `moved_since.csv` has a header and no row |
| 8 | evidence README | 726 `BARRIER`, 144 `POTENTIAL`, 375 with a drop of 0 | holds. Query: 460 + 266, 35 + 109, 266 + 109 |
| 9 | evidence README | 155 by their drop, 120 by a correction, "all 120 in BULK", 105 with no drop | holds. 140 + 15; 120 + 0; 105 null |
| 10 | evidence README | "None stays on the province's result alone" | holds. `status_unmeasured` in BULK and MORR: 72 and 67, none a barrier. True of these two groups only (KISP and ZYMO each keep one), which is the README's scope |
| 11 | evidence README | "What is equal within each pair": segments, every habitat table, access, lifts, evidence, placements, every non-PSCIS barrier, first and third tokens | holds. Both `same.csv` files, 0 each way |
| 12 | evidence README | "What is equal across the pairs", "and so do the two scenarios" | holds. `across.csv`, 8 rows, 0 each way |
| 13 | evidence README | "the same segments under either model, 10.8 to 14.2 % of each species' accessible km" | holds. 10.76 (CH, CO, PK, SK) to 14.17 (RB), equal in the two pairs |
| 14 | evidence README | "on each of the 71,402 segments: none differs" | holds. `marks.csv`, `expected.csv`, both pairs |
| 15 | evidence README | "to the metre for all seven rearing species" | holds. `km_differ` 0 in all 14 rows; KO has 0 km on the Morice in both |
| 16 | evidence README | up 165, 257, 257 km; "its spawning has not moved" | holds. +164.8, +256.6, +256.6; spawning 0.0 for all nine species |
| 17 | evidence README | "`ASSESSED` has an assessed crossing counted somewhere below, and `NONE` has no human-made barrier below" | holds. Mapping code rules, both residences; direction right |
| 18 | evidence README | "Rearing leaves lake connection lines out. A rule never changes a config's total." | holds. Totals equal to 0.1 km for every species |
| 19 | evidence README | km table, 16 rows | holds. Recomputed from both `tokens_km.csv` |
| 20 | evidence README | "Every token and group is in `measure/*/tokens_km.csv`" | holds. |
| 21 | evidence README | trial table: 21.5 MB each, version 2, 1,447 rows, 1,735 points | holds. `export.log`, `crossings_build.log` |
| 22 | evidence README | "built at `3ee6dffb`"; the two commits "differ only by the crossing layer's two new files" | as round 2 measured; not repeated |
| 23 | evidence README | tiles: "71,402 segments, 0 cells differ in each" | holds. `tiles_check.txt` |
| 24 | evidence README | three of four swapped: "fails for those three" | holds. Last line of `tiles_check_swapped.txt` |
| 25 | evidence README | table: 3,360 comparisons, 0 differ, 8 edited copies all fail | holds. `rollup_check.txt` |
| 26 | evidence README | the 870 `stops` against `measure.R`'s: the same crossings | as round 2 measured; counts agree here |
| 27 | evidence README | 225 of 225 and the layer equal; 8 of 8 refused | holds. `readback.txt`; 1 manifest, 4 tiles, 1 table, 2 layer files |
| 28 | evidence README | 171 objects before and after the same | holds. The two listings are byte-equal, 171 lines |
| 29 | evidence README | 216 inside BULK (133 with a drop, 16 at 0.5 m or more), 2 inside MORR; "No build counts them under either rule" | holds. Point-in-polygon query |
| 30 | evidence README | "Three of BULK's crossings are on side channels, which no build's barriers hold" | holds. 1,564 placed against 1,561 on main flow; MORR 171 and 171 |
| 31 | evidence README | "was already above that modelled crossing" | holds. Direction right |
| 32 | evidence README | modelled crossings newer at source; "version loaded 2026-12-29" | holds. Load stamp 2026-12-29 16:48 UTC. The newer source version was not looked up |
| 33 | evidence README | Files: `verify/` "the verifier's output and the inputs read" | **narrower**: 4 of 13 inputs (finding 3) |
| 34 | CLAUDE.md status | "the same file byte for byte" | holds. `cmp`, and the recorded sha256 |
| 35 | CLAUDE.md status | "870 of the 1,145 crossings `default` counts as barriers stop being barriers and none starts" | **false population** (finding 1): it counts 6,374 |
| 36 | CLAUDE.md status | "from one load of each input" | holds. As above |
| 37 | CLAUDE.md status | "segments, access and habitat do not move" | holds. |
| 38 | CLAUDE.md status | "one GeoJSON point per crossing two builds placed" | **population dropped** (finding 1): per assessed crossing |
| 39 | CLAUDE.md status | "#630's trial is kept as it was" | holds. |
| 40 | CLAUDE.md status | "No token and no other bundle's `config_hash` moves" | holds. All 12 other bundles hash and resolve alike here and on `origin/main` |
| 41 | CLAUDE.md status | seeds from `default_xing`, "refuses one of `default` or `default_tuned`"; two and two runs, 191 minutes | holds. 75 + 3 + 21 + 70 + 2 + 20 |
| 42 | CLAUDE.md status | "GR, in MSKE alone here" | holds. 29,967 rows, one group |
| 43 | CLAUDE.md status | "in no build: 216 inside BULK, 133" | holds. MORR's 2 not mentioned |
| 44 | NEWS.md | "0.5 m or more deciding which assessed crossings are barriers" | holds. |
| 45 | NEWS.md | "the same segments, access and habitat as `default`" | holds. |
| 46 | NEWS.md | "870 of the 1,145 crossings `default` counts as barriers stop counting" | **false population** (finding 1) |
| 47 | NEWS.md | "No other config's `config_hash` or output token moves" | holds. |
| 48 | NEWS.md | "one GeoJSON point per assessed crossing that two builds of the same groups placed" | holds. |
| 49 | NEWS.md | "refuses to write a layer that disagrees with the barriers either build holds" | holds. Both sides compared before the write |
| 50 | barrier_rules.md and its index row | header: 2026-12-30 at `46236696` (0.126.0) | holds. DESCRIPTION at that commit |
| 51 | barrier_rules.md and its index row | 0.5 m or more a barrier, less passable; what stands over it; no drop keeps the result | holds. |
| 52 | barrier_rules.md and its index row | "870 of 1,145 PSCIS barriers leave and none joins" | holds. Population named |
| 53 | barrier_rules.md and its index row | "375 of the 870 have a measured drop of 0: the other four scores made them barriers" | holds. All 375 have a final score of 15 or more |
| 54 | barrier_rules.md and its index row | "identical"; "the same 11 to 14 % ... under either model" | holds. |
| 55 | barrier_rules.md and its index row | BT 2,766 to 1,320 and 7,213 to 7,848; chinook "with no human-made barrier below it" +124 and +45 | holds. 123.8 and 44.6; direction right |
| 56 | barrier_rules.md and its index row | "55 % of the BT km leaving `ASSESSED` reads `MODELLED`" | holds. 796 of 1,446 km |
| 57 | barrier_rules.md and its index row | 87 user-definite in the 13 groups, all in BULK, 84 at a crossing's measure (unchanged text) | holds. Query on `zz711_default` |
| 58 | barrier_rules.md and its index row | index row: "three measured rule sets ... on BULK and MORR under both models" | holds. Only the last is under both, as it says |
| 59 | RUNBOOK.md | §2a: `default_xing` "under the same rules, a byte copy", resolves to `default`'s tokens | holds. |
| 60 | RUNBOOK.md | §6d: "The scenario under both models, on the network with main rivers put back" | **false population** (finding 2) |
| 61 | RUNBOOK.md | §6d: "the first is kept" | holds. |
| 62 | RUNBOOK.md | §6d layer: "per PSCIS crossing two builds of the same groups placed"; "whether each build holds it" | holds. |
| 63 | RUNBOOK.md | §6d: the four refusals | holds. Each has its check in the builder; the builder refuses more besides |
| 64 | RUNBOOK.md | §6d: "no build counts it" | holds. |
| 65 | RUNBOOK.md | §7: seeds from `default_xing`, refuses the two others; "nothing else" differs; a test holds the files equal | holds. Tests read |
| 66 | bundle READMEs, config.yaml | `default_tuned_xing`: "takes its line-rule groups from a `default_xing` build ... refuses one of `default` or `default_tuned`" | holds. |
| 67 | bundle READMEs, config.yaml | `default_tuned_xing`: "a test holds equal" | holds. |
| 68 | bundle READMEs, config.yaml | `default_xing`: "0.5 m or more ... whatever the province's result says" | holds. What stands over it is linked in the same file |
| 69 | bundle READMEs, config.yaml | `default_xing`: "resolves to the same four output tokens" | holds. |
| 70 | bundle READMEs, config.yaml | `default_xing`: "What moves is the barrier marked below a segment (`has_barriers_*` ...)" | wider than measured: the dams mark and the species flags do not move. The sentence before says access never changes. Not reported |
| 71 | bundle READMEs, config.yaml | `default_xing`: refuses `default`, "so a run models its line-rule groups itself" | holds against `default`; the script would also take a `default_tuned_xing` build. Not reported |
| 72 | bundle READMEs, config.yaml | config.yaml: "differ from `default` and `default_tuned` in the same way" | holds. |
| 73 | bundle READMEs, config.yaml | config.yaml: no-drop, remediated, "every modelled crossing and every dam" keep their status | holds. The one remediated crossing here is PASSABLE; the modelled and dam barriers are equal in count |
| 74 | bundle READMEs, config.yaml | config.yaml: which barrier lies "below a segment" | holds. Direction right |
| 75 | layer contract | header: "the assessed road and rail crossings two builds ... placed" | holds. Kind of crossing not checked |
| 76 | layer contract | "Every property is on every point ... null, never 0" | holds. The writer reads this back |
| 77 | layer contract | "no build counts it, whatever its result or drop" | holds. |
| 78 | layer contract | "A crossing on a side channel is in neither build's barriers" | holds. 3 of 3 |
| 79 | layer contract | "ordered by stream_crossing_id"; receipt holds configs, run ids, cutoff | holds. Query order; `side()` |
| 80 | layer contract | `province_result`: four values | holds. Those four in the two groups |
| 81 | layer contract | `correction` "stands over it and over the outlet drop in both builds" | holds. |
| 82 | layer contract | `decided_by`, four values | holds. `.lnk_crossing_layer_decide()` |
| 83 | layer contract | `stops` "by the province's result only" | holds. All 870 are decided by the drop, so no correction is among them |
| 84 | layer contract | `barrier_province`, `barrier_rule`, `main_flow` | holds. |
| 85 | script headers | run.sh: "13 groups"; "the 7 groups BULK and MORR read"; "the same 7" | holds. 5 closure groups and 8 the line rule added |
| 86 | script headers | run.sh `verify`: "no downstream check overridden but for the groups the line rule added" | holds. The five it refuses are the five not added |
| 87 | script headers | run.sh `verify`: "one version of each input across the four" | **wider than the check** (finding 3) |
| 88 | script headers | measure.R `same.csv`: "0 but for PSCIS crossings, the marks they set and the second token" | holds. |
| 89 | script headers | measure.R `expected.csv`, `marks.csv`, `crossings.csv`: their groups | holds. The modelled groups; BULK and MORR; the modelled groups |
| 90 | script headers | measure.R `crossings_reason.csv`: "placed on main flow"; side channels "in no build's barriers" | holds. Changed after round 1 |
| 91 | script headers | measure.R exits: what each non-zero exit covers | holds. Each clause has its line |
| 92 | script headers | measure.R comment: "modelled in another group of the closure run and in neither of these two" | holds. Changed after round 2 |
| 93 | script headers | across.R `across.csv`: "All 0" | holds. |
| 94 | script headers | across.R `moved_since.csv`: "and not both" | holds. |
| 95 | script headers | across.R `main_stems.csv`: "each whole"; the two builds by schema | holds. 79 m of the Bulkley line is in KISP and left out, which moves no figure |
| 96 | script headers | across.R exits: chinook, coho, steelhead | holds. Changed after round 1 |
| 97 | script headers | check_rollup.R: "every cell"; "each of which must fail" | holds. |
| 98 | script headers | readback.sh `check`: every object, md5, sha256, 403 | holds. |
| 99 | script headers | readback.sh: "Exits 1 on any difference" | true of `check`; `list` compares nothing. The two listings were compared here and are equal. Not reported |
| 100 | script headers | driver: what a PUBLISH checks | holds. Each is in `.lnk_review_publish()` or its check |
| 101 | script headers | builder file header: "each assessed crossing two builds placed" | holds. |
| 102 | script headers | builder roxygen: "every PSCIS crossing the two builds placed"; "up to five"; "held by both" | holds. |
| 103 | script headers | tiles_check_swapped.txt header: which three, which schemas, which passes | holds. The cells that differ fit the pairs named |

## Findings

- **[severity: bug]** NEWS.md:3 and CLAUDE.md:22 — "870 of the 1,145 crossings `default` counts as barriers". `default` counts 6,374 crossings as barriers on BULK and MORR, not 1,145: 1,145 PSCIS, 5,194 modelled crossings and 35 dams (`zz711_default.barriers`; without the dams, 6,339). 1,145 is the assessed (PSCIS) crossings alone. A reader takes it that three quarters of the crossing barriers go, when it is 870 of about 6,300, and that nothing else counts below a segment, which the `MODELLED` token contradicts. CLAUDE.md:22 drops the same word again in "one GeoJSON point per crossing two builds placed": the builds hold modelled crossings too and the layer has none. **An earlier round changed both sentences.** True form: "870 of the 1,145 assessed crossings `default` counts as barriers", and "per assessed crossing". README.md:18 ("the 1,735 placed crossings") is right under its title but should carry the same word if it is edited.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Documentation Staleness"

- **[severity: fragile]** RUNBOOK.md:1967-1968 — "The scenario under both models, on the network with main rivers put back (#711: `default`, `default_xing`, `default_tuned`, `default_tuned_xing` …)". The network did not change and two of the four configs had nothing put back. #690 opened `rear_mad_max` for chinook, coho and steelhead in the tuned bundles only. `default` still holds 100, 40 and 60 m³/s, which no group reads because its method table is all `cw`. In this file "network" means where streams break, and #690 moved no segment. What came back is main-river rearing in `default_tuned` and `default_tuned_xing`. A reader comparing the two trials would look for moved segments, or expect `default`'s rearing to have changed. Say that `default_tuned`'s main-river rearing is back (#690).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/logs/crossing_rule_711/run.sh:22-23 (header) and README.md:78 — `verify` is said to check "one version of each input across the four", and `verify/` to hold "the inputs read". The check at lines 107 to 111 keeps only rows with `artifact_recorded_by = 'loader'`: 4 of the 13 inputs the runs logged. The eight Freshwater Atlas tables (`probe`) and the discharge table the tuned pair reads are not compared, and `inputs.txt` does not list them. The builds are not affected: each of the seven `probe` inputs that carry a version has one across the four runs (one per group for the stream network). The discharge table and `fwa_stream_networks_order_parent` log none, so nothing shows their load either way. The script's own failure message has the right scope ("each of the four inputs"). Round 1's token table noted the gap, and the header kept the wider claim.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No defect found in the builder, the driver, the contract, the configs or the tests; the tests were read and not run. Searched the diff for home-directory paths and for addresses in the 100.x range: none.
