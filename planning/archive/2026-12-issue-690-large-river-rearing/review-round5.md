# Code-check round 5 (#690): what changed since `5af9efbb`

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under "## Mechanisms" (table rows and evidence blocks skipped), "Documentation Staleness", "Gitleaks pre-commit hook", `"Public bucket" ≠ listable: GetObject vs ListBucket`. The others by index line only (22).
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: every index line read, no section opened. The diff holds no R, shell or spatial code: prose, one ignore line and machine-written csv, json and log files.
- index, diff and changed files read from file.

## Enumeration

Size: 43 entries. 27 are sentences the diff wrote or changed (rows 1 to 27), 7 cover the nine machine-written files (rows 28 to 34: 96 value cells in `km.csv` and `replaced.csv`, 41 verdict rows, two receipts, three logs), 9 are copies elsewhere of a fact they changed (rows 35 to 43). 41 hold, 2 fail (rows 5 and 14, one finding).

| # | entry | source | verdict |
|---:|---|---|---|
| 1 | `.gitleaksignore`: one line, one file, one rule, one line number | `gitleaks` 8.30.1 with the repo's config, on a copy of the file under another path: one finding, `generic-api-key` at line 5, the sha256 of `keys.parquet`. In place: none. The review set's own receipt has no finding | holds; exempts that finding only |
| 2 | CLAUDE.md: gains 255 / 364 / 362 on four rivers above an old limit | `default_tuned_parent/habitat.csv`, `gains.csv` | holds |
| 3 | CLAUDE.md: none lost, and no segment, access, barrier, other species or stage moves | `checks.csv`, both bundles | holds |
| 4 | NEWS.md: none lost, nothing else moves; one steelhead mapping code follows its rearing | the same, and the persisted tables: one SETN segment, `ACCESS;NONE` to `REAR;NONE` | holds |
| 5 | README, Answer: 981.4 km, all above an old limit, on the Bulkley, lower Morice, Fraser and "the lower Bridge River" | `gains.csv`; route measures in the persisted tables | km and limits hold; **"lower Bridge" fails** for 2.9 km of coho |
| 6 | README: no rearing lost; no segment, slope, access code or barrier moves, nor other species or stage | `checks.csv` | holds |
| 7 | README: one steelhead mapping code in SETN | as row 4 | holds |
| 8 | README: four groups rebuilt under both, one bundle published, grades the same row for row | `builds.csv`, `publish/`, `review_set/verdict.csv` (902,391 rows) | holds |
| 9 | README: 20 outside groups read a rebuilt group's barriers, SETN's for 16 | `20261228_161529_outside_readers.tsv`: 16 SETN, 2 BULK and MORR, 2 PINE | holds |
| 10 | README: those barriers are the same rows as before | `checks.csv`, 332,306 rows | holds |
| 11 | README: rearing on a large river is the whole channel line | the rule reads a flow and a slope, no width | holds |
| 12 | README: chinook records there come from margins, with its source | the knowledge file's "Limits" and "What it means" sections | holds |
| 13 | README: coho and steelhead records there not studied yet | no research file there on it | holds |
| 14 | README: the Bridge is this large only by its modelled natural flow; most of its km lie below Terzaghi Dam | the knowledge file; the dam at route measure 40,220 m, km by side of it below | "most" holds (all 25.1 of chinook, all 39.6 of steelhead, 39.6 of 42.5 of coho); **"only" is wider than its source** for the rest |
| 15 | README: set and tiles made at `5af9efbb`, after the grades, in place of the last ones | both receipts' `commit`, clean; the grades' run id in the key table; both publish logs | holds |
| 16 | README: 23 checks pass | `review_set/verdict.csv` | holds |
| 17 | README: same 1,711,228 rows on 199,189 segments | verdict, receipt, #332's receipt | holds |
| 18 | README: only `habitat_tuned` and what the keys say of their rule moved, for three keys, by the km above | `replaced.csv`; the two receipts' km differ in three keys only | holds of the rows. `keys.parquet` also names the new run for all 14 keys, which the section above it says |
| 19 | README: the tile proof passes 18 checks | `review_tiles/verdict.csv` | holds |
| 20 | README: it fails on a copy with three values changed | `altered.log`: three named failures, 15 of 18 | holds |
| 21 | README: `keys.json` carries a fourth limit | `review_tiles_v1.yaml` at `5af9efbb`, whose sha256 the receipt names: four | holds |
| 22 | README: each file read back as sent, unsigned request refused | both publish logs | holds |
| 23 | RUNBOOK §6d: the four limits | as row 21 | holds |
| 24 | NEWS.md: the tiles' `keys.json` says it beside its other limits | as row 21 | holds |
| 25 | `habitat_thresholds.md`: drawn bank to bank, chinook records from the margins, evidence folder | as rows 11 and 12 | holds |
| 26 | `minimal_network.md`: +2.5 / +1.3 / +1.1 % | recomputed from both `habitat.csv`: 2.52, 1.29, 1.06 | holds |
| 27 | `minimal_network.md`: 3,161 on a changed gradient, one Bridge segment for coho and steelhead, the rest stand | counted again in the persisted tables: coho 419 and 231, steelhead 157 and 100, chinook 142 and 89, against #540's 418, 156 and the same others; both new ones on the Bridge | holds |
| 28 | `review_set/km.csv` (12 rows, 24 km) | equal to the receipt within 1e-6 and to `habitat.csv` within 0.01 | holds |
| 29 | `review_set/replaced.csv` (12 rows, 72 cells) | gains equal `habitat.csv`; drawn and difference equal the key table | holds |
| 30 | `review_set/verdict.csv` (23 rows) | each found value against the receipt, `km.csv` and `replaced.csv` | holds |
| 31 | `review_set/receipt.json` | contract and CRS file sha256 at `5af9efbb`; config hash in `config_hashes.tsv`; run id; twelve row counts sum to 1,711,228 | holds |
| 32 | `review_tiles/receipt.json` | names the set's recipe and both its files' sha256; contract sha256 | holds |
| 33 | `review_tiles/verdict.csv` (18 rows), `altered.log` | the proof and `altered.R` in `review_tiles_694/` | holds |
| 34 | the two `publish.log` | order, target and versions against the drivers | holds |
| 35 | `review_tiles_v1.yaml`: the limits | four, the new one last | holds |
| 36 | `review_segment_v1.yaml`: "what a grade is, and three limits" | one and three bullets | holds |
| 37 | CLAUDE.md: tiles "now carry a fourth limit" | as row 21 | holds |
| 38 | CLAUDE.md, #694 block: 199,189 segments, 65.8 MB | the new receipt: 65,813,198 bytes | holds |
| 39 | CLAUDE.md, #332 block, and RUNBOOK §6d: 1,711,228 rows, 12 keys, 61 MB | the new receipt: 60,905,040 bytes | holds |
| 40 | `default_tuned/README.md`: the open maxima | thresholds file, `checks.csv` | holds |
| 41 | README's gain table, Bridge row: 42 to 103 m³/s, 25.1 / 42.5 / 39.6 | `gains.csv` | holds |
| 42 | NEWS.md and CLAUDE.md: "the Fraser and Bridge rivers" | `gains.csv`; neither says "lower" | holds |
| 43 | `tuned_parent_540/README.md` and `review_tiles_694/README.md`: the replaced builds' numbers | each names its own run or commit | hold as records |

Private text: the diff's added lines were searched for home and temporary paths, host names and aliases, network addresses, tunnel details, credentials and names of private repositories. Nothing found; a control search over the same lines matched.

## Findings

- **[severity: fragile]** data-raw/logs/rearing_limits_690/README.md:5 and :46 — both sentences about the Bridge River leave out a second stretch. Of the 42.5 km coho gains there, 2.9 km (15 segments, route measures 91.7 to 94.6 km, at the table's low end of 42 m³/s) lie between Carpenter Reservoir and La Joie Dam. That is more than 50 km upstream of Terzaghi Dam, which stands at 40.2 km. So "all of it on ... the lower Bridge River" (line 5) is false for coho. Line 46's "this large only by its modelled natural flow" is stated of the whole river, while its source (`chinook_stream_size.md`) speaks only of the river below Terzaghi. Nothing in either repository says what flow the upper stretch carries. A reader checking the coho map finds new rearing where the text says there is none. "The Bridge River in Seton" on line 5, and "Below Terzaghi Dam, where most of its km here lie, the Bridge River is this large only by its modelled natural flow" on line 46, are what the sources hold. Line 5's paragraph was changed after round 4 for other words; this one was there before. Line 46's sentence is new.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
