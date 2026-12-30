# Code-check round 4 (enumeration), branch 711

## Checklist read

- `code-check.md`: the prose of all 14 headings under `## Mechanisms`, table rows skipped, and 2 of the rest: "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it". The other headings of that file not read.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`, `code-check-python.md`: no heading read this round. The text changed since round 3 is prose and one script comment, which none of them governs; rounds 1 to 3 list what was read for the code.

index, diff and changed files read from file. The changed prose, scripts, builder, driver and contract were read in the checkout at `3389d2cb`; tests were read as their diff and not run. The generated CSVs and logs were summed by script.

## Enumeration

**The set.** Built by a script that takes every line the branch added (the whole file where the branch made it) in the places the brief names, joins wrapped lines, and splits on sentence ends and list items; no word filter. 437 pieces, of which about 50 are field names of the contract's YAML, leaving about 387 sentences, table rows and list items.

| place | pieces |
|---|---:|
| evidence README | 99 |
| CLAUDE.md status | 25 |
| NEWS.md | 12 |
| RUNBOOK.md hunks | 22 |
| research/barrier_rules.md, its index row | 23 |
| `default_xing` README and config.yaml, `default_tuned_xing` README | 34 |
| layer contract | 79 |
| run.sh, measure.R, across.R, check_rollup.R, readback.sh comments | 81 |
| driver and builder comments | 59 |
| tiles_check_swapped.txt header | 3 |

**Changed since round 3: all re-derived.**

| # | where | sentence speaks of | source counts | same |
|---:|---|---|---|---|
| 1 | README:9 | four builds, one load of each input that logs a version | `log_input`, 30 group builds: 11 of 13 inputs carry a version id or content hash, one value per group in each | yes |
| 2 | README:18 | assessed crossings link placed (1,735) and those `default` counts (1,145) | `pscis` 1,564 + 171; PSCIS barriers 1,051 + 94 | yes. One of the 1,735 has the status REMEDIATED; it is an assessed crossing |
| 3 | README:75, first sentence | logged inputs with no version | the discharge table (4 rows, tuned pair only) and `fwa_stream_networks_order_parent` (30 rows): no version id, no content hash | yes |
| 4 | README:75, second sentence | "Each of the other 11 has one version per group across the four runs" | 13 groups, 13 distinct (group, version) pairs for each of the 11 | yes. Two groups are in all four runs and 11 in two; none has a second version |
| 5 | README:79 | "the versions of the four inputs a loader recorded" | `verify/inputs.txt`, 4 rows, all `loader` | yes |
| 6 | run.sh:22-24 | "each input that a loader recorded", four named | the query's `artifact_recorded_by = 'loader'`; the same four | yes |
| 7 | CLAUDE.md:22 | "870 of the 1,145 assessed crossings `default` counts" on BULK and MORR | as row 2 | yes |
| 8 | CLAUDE.md:22 | "one GeoJSON point per assessed crossing two builds placed" | the builder reads `pscis` only | yes |
| 9 | NEWS.md:3 | "870 of the 1,145 assessed crossings `default` counts" on the Bulkley and Morice | as row 2 | yes |
| 10 | RUNBOOK.md:1967-1971 | the four configs, "built since #690 opened the tuned bundles' upper flow limits for chinook, coho and steelhead rearing" | `rear_mad_max`: `default` 100, 40, 60; `default_tuned` 9999 for the three; `default` unchanged | yes |

**Other copies of those facts.**

| # | where | sentence | verdict |
|---:|---|---|---|
| 11 | CLAUDE.md:22 | "from one load of each input", without the README's "that logs a version" | wider than what the logs show, and true. The two inputs with no version were not reloaded: each table's file number (221,206,673 and 6,421,251) is older than the first build's schema (368,669,864), a reload would have given a new one, and the database counts no row written to either. The logged row counts are one value each. No reader is misled |
| 12 | research/barrier_rules.md:69 | "870 of 1,145 PSCIS barriers" | holds; population named |
| 13 | README:5 | "`default_tuned` has since gained rearing on its main rivers (#690)" | holds; the right config is named, and the species are given at README:23 |
| 14 | planning/active findings.md:48, task_plan.md:3, progress.md:21 | the issue's own text and the working log, with older forms ("main rivers put back", "a downstream group (GR)") | outside the set; a dated record, not a statement of the result |

**Marked looser by round 3, or resting on round 2: all re-derived.**

| # | where | sentence | verdict |
|---:|---|---|---|
| 15 | `default_xing` README | "What moves is the barrier marked below a segment (`has_barriers_*` ...)" | looser. The human-made, PSCIS and remediation marks move, and `dam_dnstr_ind` and `remediated_dnstr_ind` on 37 and 16 segments; the dams mark and the species flags do not. The sentence before it says access never changes |
| 16 | `default_xing` README | refuses a `default` build "so a run models its line-rule groups itself" | holds against `default`, which is what it names |
| 17 | readback.sh header | "Exits 1 on any difference" | true of `check`; `list` compares nothing. The two listings are byte-equal, 171 lines |
| 18 | layer contract | "the assessed road and rail crossings" | holds. Railway names are among the 1,735; every type is a culvert, bridge, pipe arch or ford |
| 19 | across.R header | "each whole" | looser by the 79 m round 3 names; moves no figure |
| 20 | README:57 | the two commits "differ only by the crossing layer's two new files" | holds. `git diff --stat` over `R/`, `inst/extdata/`, `DESCRIPTION`: two files |
| 21 | README:64 | the layer's 870 `stops` against `measure.R`'s | counts agree (870, 791, 79) in the build log and both `crossings.csv`; the id comparison is round 2's |
| 22 | README:74 | modelled crossings, "the version loaded 2026-12-29" | holds; load stamp 2026-12-29 16:48 UTC. The newer version at the source was not looked up |

**Looser than their source, found this round, and not misleading.**

| # | where | sentence | why it stands |
|---:|---|---|---|
| 23 | README:19 | "What stays a barrier: 155 crossings by their drop and 120 by a reviewer's correction" | these are the assessed crossings; 5,194 modelled crossings and 35 dams stay too. The bullet before it sets the subject and the one after it says every other barrier is equal |
| 24 | README:19 | "None stays on the province's result alone", citing `crossings_reason.csv` | true of BULK and MORR, the README's subject. The file covers 13 groups and shows one each in KISP and ZYMO |
| 25 | README:11-16 | column "crossing barriers": "the province's result", "the drop" | corrections stand over both; README:18 and 19 say so |

**The rest.** Every other piece is unchanged since round 3 and has a plain "holds" there. The following were re-derived anyway and agree:

- every kilometre and share in the README table, `barrier_rules.md` and README:21 and 23, from both `tokens_km.csv`, both `tokens_moved.csv` and #630's file (+164.8, +256.6, +256.6 km; no other species or stage moves; 10.76 to 14.17 %; 796 of 1,446 km);
- 726 and 144, 375 with a drop of 0 and none of those with a final score under 15; 155 and 120, 105 with no drop, all in BULK;
- 216, 133, 16 and 2, 2, 0 unplaced assessments, none placed under another group in a build of 17 groups;
- 6,374 crossing barriers in `default` (1,145, 5,194, 35); GR in MSKE alone, 29,967 rows;
- both `same.csv`, `across.csv`, `marks.csv`, `expected.csv`, `main_stems.csv`, an empty `moved_since.csv`, the same 870 rows under both models;
- the build, publish, read-back, tiles and roll-up logs against the trial tables; run ids, minutes and group counts; the byte-equal rules files and their recorded checksum.

**Result.** 25 members listed: 10 changed since round 3, all matching their source; 15 others, of which 6 (rows 11, 15, 19, 23, 24, 25) use a wider noun than their source, none in a way that would mislead a reader. No member is a finding.

**Code.** The builder, driver, contract and configs are unchanged since the publish commit. `across.R`, `measure.R` and `run.sh` changed in comments and one column's name, used consistently and matching the header of `main_stems.csv`. Both shell scripts parse. Nothing broken was noticed.

Not checked: the test-suite counts in progress.md, which have no log in the branch. Searched the diff for home-directory paths, addresses in the 100.x range, host names of the private network and remote-login commands: nothing beyond a rule's name quoted in an earlier review file.

## Clean
No issues found.
