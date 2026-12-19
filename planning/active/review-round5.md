# Review round 5: the fixes after round 4, 4ddbac3f..206a73c3, and every sentence of the branch

## Checklist read

- `code-check-python.md`: in full. The diff holds no Python.
- `code-check-r.md`: 3 sections opened, long lines cut at 1,200 characters: "A `data-raw/` script must load the source tree, not the installed package"; "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other". The other 133 by heading only.
- `code-check-shell.md`: 77 headings, no section read. The diff holds no shell code.
- `code-check-spatial.md`: 101 headings, no section read. The diff holds no spatial code.
- `code-check.md`: the prose of every H3 under "## Mechanisms" (table rows skipped, lines cut at 1,500 characters), and "Documentation Staleness". The rest not read.

index, diff and changed files read from file

The index was opened in part; headings were taken from the full texts.

## Findings

- **[severity: bug]** CLAUDE.md:28 and data-raw/logs/crossing_rule_630/README.md:65 — **1. A barrier token does not name the next barrier down.** CLAUDE.md says the tokens other than `REMEDIATED` "name only the next barrier"; the README says "The token names the next barrier that counts". `parameters_mapping_code_rules.csv` says otherwise: `ASSESSED` is written where any assessed crossing that counts lies below (`any_pscis`, `has_barriers_pscis_dnstr`), for both residences, and `DAM` where any dam lies below for anadromous species. Only a resident species' `DAM` reads the next barrier. Measured in `zz638_default_tuned`, BULK and MORR, next barrier taken in the walk's own order (it agrees with `dam_dnstr_ind` on every CH segment reading `DAM` or `ASSESSED`):

  | token | accessible km | next barrier is another kind | which |
  |---|---:|---:|---|
  | BT `ASSESSED` | 2,766 | 964 (35 %) | a modelled crossing |
  | CH `ASSESSED` | 1,709 | 572 (33 %) | a modelled crossing |
  | CH `DAM` | 121 | 72 (60 %) | a modelled or an assessed crossing |

  It matters because a reader of the map or of the status block would take `ASSESSED` as "the next thing to fix is an assessed crossing", which is untrue on a third of those km. `planning/active/findings.md:28` already records the same for `DAM`, province-wide. Corrected fact: `ASSESSED` says an assessed crossing counts somewhere below; `MODELLED` says something below counts, none of it assessed; `DAM` is the next barrier for resident species and any dam below for anadromous ones. The second half of the README sentence, that a segment leaving for `MODELLED` was already above that crossing, holds. The CLAUDE.md sentence is inside the latest fix: round 4's enumeration reworded it, and the wording before it was wrong in the same way.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** research/barrier_rules.md:71 — **2. Most of the km that goes from `ASSESSED` to `MODELLED` does not land on a crossing "further down".** The 55 % is right (796.5 of 1,446.0 BT km). On 591.5 of those 796.5 km (74 %) the next barrier down was already a modelled crossing under `default_tuned`, nearer than the assessed one, and `ASSESSED` hid it, for the reason in finding 1. Only on 205.0 km does the modelled crossing lie beyond the assessed one. The sentence is the paragraph's reading of what the rule does, and as written it says the next barrier moved downstream, where for most of that length nothing about the next barrier changed. Say: "55 % of the BT km leaving `ASSESSED` reads `MODELLED` after; on three quarters of it a modelled crossing, with no PSCIS assessment, was already the next barrier down." This line was reworded in the latest fix, which kept "further down".
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** data-raw/logs/crossing_rule_630/measure.R:27-28 with :144-152 — **3. The header says the script exits 1 on a difference in anything but the marks PSCIS barriers set; a difference in the dam mark would pass.** `marks` holds six columns that are left out of the strict access comparison and only written to `same.csv`. One of them, `has_barriers_dams_dnstr`, is set by dams alone, so no crossing rule can move it, and a change in it would be a fault the script then reports as OK. Confirmed by reading: `compare()` returns a count nobody adds to `fail`, and no later check reads that column. The committed result is not affected: the row is 0 and 0 over 170,905 segments. Compare that one mark with `must()`, or say in the header that the marks are only written out. Round 1's third finding was about this header too, and the fix rewrote it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

None of these changes a build, the published trial or a number in an evidence table.

## Checked and sound: the rest of the latest fixes

- `proof_compare.R`'s new guard, run on made-up files: a main file lacking `default_tuned`, an empty one, a changed rule and a lost crossing each exit 1; equal files exit 0. The added line sits after `merge()`, which takes an empty frame.
- "modelled or recomputed again" in NEWS, the help for step 11 and `mapping_code`, and RUNBOOK's two sentences match `.lnk_persist_clear_unmodelled()`, `.lnk_mapping_code_persist()` and `wsg_recompute_one.R`, which rebuilds the codes with no condition. The man page carries the same words as the roxygen.
- `research/barrier_rules.md` on user-definite barriers: 87, all in BULK, and 84 under both bundles; 57 and 9 in `findings.md` are right.
- `bundles_state.R`'s first line now describes what it writes.

Not checked: no test was run, nothing was rebuilt, and the published files were listed, not downloaded again.

## Enumeration

| # | verdict | evidence |
|---:|---|---|
| 1 | holds | `default_tuned_xing/config.yaml` and its 14 rule rows, read one by one; `status_correction` in `.lnk_barrier_rule_sources` |
| 2 | holds | `bundles_main.csv` against `bundles_branch.csv`: nine rows equal, one added; tokens and the scenario's hash resolved again here |
| 3 | holds | `.lnk_export_spec()` asks for 0.26.0; crate 0.26.0's `segment.yaml`; `tiles_habitat_v2.yaml` |
| 4 | holds | `crossings.csv` (791 + 79 leave, 0 join), 1,051 + 94 in the schema; `same.csv`: only PSCIS rows, marks and the second token differ |
| 5 | holds | read-only listing: the manifest and three v2 files are there |
| 6 | not a claim | pointer; the three sections exist |
| 7 | holds | `R/` and `inst/extdata/` did change; the rest is a to-do list |
| 8 | holds | `lnk_barriers_views()` takes natural and user-definite barriers only; `same.csv` access 0 differ; 84 user-definite barriers at a placed crossing (query) |
| 9 | wrong | finding 1: `ASSESSED` is any assessed crossing below, and `DAM` any dam below for anadromous species |
| 10 | holds | `lnk_barriers_unify.R:202`; 0 of 1,523 persisted PSCIS barriers off a main line; 1,053 and 1,051 counted |
| 11 | holds | `.lnk_manifest_tiles_lost()`; the stale step in `habitat_publish.R` covers `tiles` |
| 12 | holds | the `outlet_drop` rows (`>=`, 0.5) |
| 13 | holds | `config.yaml` |
| 14 | holds | rule rows; all 114 remediated crossings in the province's view are `PASSABLE`, so passable and own status agree |
| 15 | holds | `same.csv`; `vocabulary.csv` not in the diff |
| 16 | holds | `.lnk_pipeline_stage_pscis()` and the source's join |
| 17 | holds | `.lnk_barrier_rules()` and `.lnk_status_correction_prepare()` |
| 18 | holds | `parameters_mapping_code_rules.csv` tokens; the export SQL; `tiles_check.txt` 0 and 0 |
| 19 | holds | crate 0.26.0 `required: false`; the test in `test-lnk_db_load.R` |
| 20 | holds | `.lnk_manifest_previous()` refuses parts under another column list |
| 21 | holds | `.lnk_tiles_contract_path()`, `.lnk_tiles_barrier_check()` |
| 22 | holds | one contract path, v2 |
| 23 | holds | as 11 |
| 24 | holds | `tiles_habitat_diff_v1.yaml` and `R/lnk_tiles_diff.R` not in the diff |
| 25 | not a claim | pointer |
| 26 | holds | main's `lnk_pipeline_run()` writes codes only under `TRUE`; the export joins on `id_segment` |
| 27 | holds | `.lnk_mapping_code_persist()` deletes and rewrites; called by the model with codes and, with no condition, by `wsg_recompute_one.R` |
| 28 | holds | the four sources in `.lnk_barrier_rule_sources` |
| 29 | holds | the join's `c.crossing_source = 'PSCIS'` and the `applies_to` check |
| 30 | holds | `.lnk_pipeline_stage_pscis()` |
| 31 | holds | `.lnk_crossings_apply_overrides()` sets the status; duplicates refused in all three assessment sources |
| 32 | holds | stage returns early with no rows; `CREATE TABLE IF NOT EXISTS` |
| 33 | holds | the duplicate query joins PSCIS crossings |
| 34 | holds | text unchanged but for the line it sits on |
| 35 | holds | the delete has no species condition; codes are written later, under `if (isTRUE(mapping_code))` |
| 36 | holds | step 11's order in `lnk_pipeline_run()`; phase 13 is marked optional three lines below |
| 37 | holds | as 27 |
| 38 | holds | crate's NEWS for 0.26.0 |
| 39 | holds | `nullif(split_part(...), '')` and the `NULL::text` branch; the column-contract check |
| 40 | holds | `.lnk_tiles_barrier_check()` and the loader test |
| 41 | holds | for a build with codes, as the sentence before it says: each residence must end on `TRUE`; 0 without in `tiles_check.txt` |
| 42 | holds | `access IN (1, 2)` and `access IS NULL` in the check |
| 43 | holds | the v2 YAML |
| 44 | holds | as 11 and 22 |
| 45 | holds | the export SQL |
| 46 | holds | rules file tokens; `tiles_check.txt` |
| 47 | holds | the check runs before the GeoJSON is written; live test in `test-lnk_tiles_build.R` (read, not run) |
| 48 | holds | `.lnk_crossings_apply_overrides()` and the source table |
| 49 | holds | as 17, 29 and 32 |
| 50 | holds | the rule rows; the cases in `test-lnk_barrier_rules.R` |
| 51 | holds | resolved here: the same four tokens |
| 52 | holds | each `is_null` row checked: ours on four rules, the correction on two, the drop on one. The remediated state is kept by an `in` row on `pscis_status`, not an `is_null` one |
| 53 | holds | as 8 |
| 54 | holds | `.lnk_export_rows()` |
| 55 | holds | rules file: the two residences differ at `DAM`; measured `MODELLED` with a dam below on 69 BT segments |
| 56 | holds | `zz638_default`: blocked segments read `SPAWN` with no second token (13 SK, 14 CH), else empty |
| 57 | holds | the export's `access` is 0 only where blocked |
| 58 | holds | as 20; columns as the v2 YAML |
| 59 | holds | the v2 YAML; 5 to 14 is the file's zoom range, the first-appearance zooms are 5 to 12 (wording from v1) |
| 60 | holds | as 11, and the v1 file still listed at #593's prefix |
| 61 | holds | the check's two conditions |
| 62 | holds | `.lnk_manifest_tiles_lost()` compares by key; trial prefix listed |
| 63 | holds | as 27 and 35 |
| 64 | holds | `test-lnk_config.R` compares every other file and key; `same.csv` |
| 65 | holds | `barriers_seed.R` compares every loaded file but the thresholds and method table |
| 66 | holds | `.lnk_tiles_key()` under the v2 contract; the published keys |
| 67 | holds | the scripts and outputs are in the directory |
| 68 | holds | the rule rows, read one by one |
| 69 | holds | the rule rows, read one by one |
| 70 | holds | `log.csv`: one link commit, one fresh commit, none dirty |
| 71 | holds | `crossings.csv`: 870 leave, 0 join in the two groups |
| 72 | holds | counted in both schemas |
| 73 | holds | `crossings.csv`: 726 and 144 |
| 74 | holds | `crossings.csv`: 375 |
| 75 | holds | `crossings_kept.csv`: 140 + 15, and 120 in BULK |
| 76 | holds | `crossings.csv`: 1,158 and 1, PSCIS 3231 |
| 77 | holds | `same.csv`, every row; nine habitat tables, barriers and lifts under `held` |
| 78 | holds | `expected.csv`, `marks.csv` |
| 79 | holds | counted in both schemas: 22,066, 18,880, 5,482, 4,926 |
| 80 | holds | a heading |
| 81 | holds | all 45 cells summed from `tokens_km.csv`; every off-diagonal row of `tokens_moved.csv` starts at `ASSESSED` |
| 82 | holds | all 27 cells from `tokens_moved.csv` |
| 83 | holds | `measure.R` uses `.lnk_sql_lake_connection()` |
| 84 | holds | `tokens_km.csv`: equal totals under both configs, every species and habitat |
| 85 | wrong | the table's cells hold (`tokens_km.csv`); the sentence under it does not, finding 1 |
| 86 | holds | `tiles_check.txt`; 7 x 71,402 + 2 x 42,534 = 584,882 |
| 87 | holds | `tiles_check.txt`, three files |
| 88 | holds | `tiles_check.txt`, `build.log`, `publish.log`, `readback.txt`; the run logs read `statement_timeout=90min` |
| 89 | holds | no unfinished `log` row in any of the three schemas; no timeout line in the run logs beyond the setting |
| 90 | holds | `phases.tsv`, first start to last end: 73.2, 98.9, 43.8; 13, 13 and 5 groups |
| 91 | holds | `line_added.tsv` (8 groups); `barriers_seed.R`'s comparison |
| 92 | holds | diff between the two commits: export and tiles code, docs, tests, evidence; no modelling code or bundle |
| 93 | holds | the script |
| 94 | holds | `proof_counts.csv` sums to 14,366 for the two bundles |
| 95 | holds | the script; both CSVs present |
| 96 | holds | header and files match one to one, but for the exit rule in 109 |
| 97 | holds | files present and as described |
| 98 | holds | files present and as described |
| 99 | holds | files present and as described |
| 100 | holds | the script |
| 101 | holds | zoom 14 read; deduplicated on the segment key; all six columns compared |
| 102 | holds | the comparison line in the script |
| 103 | holds | the comparison line in the script |
| 104 | holds | `no_token`, `token_blocked`, `src_ok`, `md5_ok` |
| 105 | holds | each feeds `fail` or stops the script |
| 106 | holds | the two guards under those comments |
| 107 | holds | `compare()` and its `modelled` / `held` label |
| 108 | holds | `same.csv`; each file's query read |
| 109 | wrong | finding 3: a difference in the dam mark is written and does not fail the run |
| 110 | holds | no `compare()` on a log table; line-rule groups appear under `held` only |
| 111 | not a claim | usage line |
| 112 | holds | usage and section labels; `lg` covers every modelled group of both schemas |
| 113 | holds | `crossing_assessments_link.csv` holds its header only; the query's main-line condition |
| 114 | holds | the script; it reproduces the scenario's hash |
| 115 | holds | the script |
| 116 | holds | run on made-up files: a changed rule, a main file lacking `default_tuned`, an empty main file and a lost crossing each stop it; equal files pass |
| 117 | not a claim | usage line |
| 118 | holds | the script |
| 119 | holds | `.lnk_barrier_rule_sources`, `.lnk_crossing_assessments_link_join()` |
| 120 | holds | `derived` on both assessment sources, none on the correction |
| 121 | holds | left joins; every row condition is wrapped in `COALESCE(..., false)` |
| 122 | holds | the `unknown source_table` check |
| 123 | holds | as 64 |
| 124 | holds | the `outlet_drop` rows; exceptions in the table below it |
| 125 | holds | both `config.yaml` files |
| 126 | holds | `config.yaml`; a child's file replaces the parent's |
| 127 | holds | `config.yaml`; a child's file replaces the parent's |
| 128 | holds | each table row worked through the 14 rule rows; tokens resolved here |
| 129 | holds | `log.csv`: name and hash differ |
| 130 | holds | `same.csv`; `lnk_aggregate()` stops its below-barrier totals at the barriers given |
| 131 | holds | the research file's paragraph |
| 132 | holds | `discharge_source: wet` inherited from `default_tuned` |
| 133 | holds | as 65 |
| 134 | holds | as 124 |
| 135 | holds | as 14 |
| 136 | holds | as 4 and 130 |
| 137 | holds | the file's sha256 equals the checksum |
| 138 | holds | diff of v1 and v2 |
| 139 | holds | the builder's SQL and key |
| 140 | holds | CM and KO absent on MORR: 584,882 cells, not 642,618 |
| 141 | holds | as 18 |
| 142 | holds | the rules file |
| 143 | holds | `tiles_check.txt`: no blocked segment with a token |
| 144 | holds | not in the contract's columns; both keys are |
| 145 | holds | the fingerprint test |
| 146 | not a claim | YAML keys; the column lists match the builder |
| 147 | not a claim | YAML keys; the column lists match the builder |
| 148 | not a claim | YAML keys; the column lists match the builder |
| 149 | holds | as the band rule it states: every band starts at zoom 12 or below, and all 71,402 segments were read at z14. The repository's record of #335 has 60 of 5.46 M very short segments missing at province scale; the line is v1's |
| 150 | holds | the two threshold sets of #535 and this one |
| 151 | holds | `DESCRIPTION` at `62271aba` is 0.112.3; the directories exist |
| 152 | holds | the rule rows |
| 153 | holds | the plan's recorded answers |
| 154 | holds | as 70 |
| 155 | holds | as 71 and 72 |
| 156 | holds | as 74 |
| 157 | holds | `same.csv` |
| 158 | holds | 10.8 to 14.2 %, `tokens_moved.csv` |
| 159 | holds | `tokens_km.csv` |
| 160 | wrong | finding 2: the share holds (796.5 of 1,446.0 km), the place does not |
| 161 | holds | as 8 |
| 162 | holds | query: 87, all BULK, 84, the same under both bundles |
| 163 | holds | the fixture's rows |
| 164 | holds | the eight ids left out and the seven kept make the 15 in the fixture |
| 165 | holds | the eight ids left out and the seven kept make the 15 in the fixture |
| 166 | holds | the assertion below it |
| 167 | holds | the export's join |
| 168 | holds | the assertions beside them |
| 169 | holds | the assertions beside them |
| 170 | holds | v1's pinned fingerprint is asserted against v1's file |
| 171 | holds | the fixture and the four refusal cases |
| 172 | holds | resolved here |

Totals: 161 hold, 4 wrong (9, 85, 109, 160), 7 not a claim; 161 + 4 + 7 = 172.
