# Code-check round 4 (#690): what came after round 3

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under "## Mechanisms" (table rows skipped), "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it". 23 other headings by index line only.
- `code-check-shell.md`: "psql does not interpolate `:'var'` inside a dollar-quoted string, and `\quit N` exits 0", "Two bash 3.2 traps under `set -u`". 76 by index line only.
- `code-check-r.md`: "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it" (its opening and first shapes). 137 by index line only.
- `code-check-spatial.md`: none opened; what came after round 3 holds no spatial code. 103 by index line only.
- index, diff and changed files read from file.

## Sentences walked

About 85 sentences and 38 table cells, planning/ left out: the evidence README (37 and all three tables), RUNBOOK §6b, §6d and §7 (12), CLAUDE.md's status block (17), NEWS.md (10), `research/minimal_network.md` (3), the two contracts' new limit (4), `run.sh`'s new refusal (2). Each was checked against the csv it comes from, `steps.tsv`, `verify/`, `publish/`, the drivers' logs, the grade files, the code, or a read-only query of the two persist schemas and `zz690_before`.

Every table cell holds. So do: the 981.4 km and its split, 10.8 km not drawn, 16 and 15 checks, the three altered copies, 45 other groups, the minutes, 3,022 entries, 902,391 grade rows and the eleven keys, the +2.5 / +1.3 / +1.1 %, and that no threshold is read by a barrier or access step. The minimal run's 52 input rows equal the `default_tuned` run's.

Failing, each a finding below:

1. README: 20 outside groups "that read SETN's barriers".
2. `research/minimal_network.md`: "every other figure above stands".
3. RUNBOOK §6d, "The review tiles": "the three limits".
4. README and `research/habitat_thresholds.md`: the margin claim, each citing the other.
5. CLAUDE.md: "nothing else moves".
6. NEWS.md: "The review set and its map tiles say".

Loose, not reported as a finding: CLAUDE.md's "only their barrier rows are current" of the other 45 groups. Their segments and access codes are as current as their barriers, since no threshold reaches those either; the sentence errs toward caution.

Also checked: `run.sh`'s refusal runs before any step and only when `parents` is asked for. `test-lnk_review_tiles.R` (17 tests) and `test-thresholds_knowledge_fill.R` (10) pass with no failure, error or skip. The changed files were searched for home and temporary paths, addresses, credentials and tunnel details: nothing of this branch's.

## Findings

- **[severity: bug]** data-raw/logs/rearing_limits_690/README.md:20 — "They name 20 groups outside the `default_tuned` run that read SETN's barriers" is false. `20261228_161529_outside_readers.tsv` has 16 that read SETN, 2 that read BULK and MORR (KISP, ZYMO) and 2 that read PINE (LPCE, MURR). A reader deciding what a later SETN rebuild touches gets four wrong groups, and one asking about BULK, MORR or PINE is told there are none. "that read one of the four groups' barriers (16 of them SETN's)" is what the file holds; the rest of the sentence stands for all four groups.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: bug]** research/minimal_network.md:109 — "every other figure above stands" is false for the bullet two above, "3,159 on a segment whose gradient changed, 585 in a cluster holding one". The two rebuilt bundles now differ on two more flags: coho rearing on 650 segments (649 before) and steelhead rearing on 257 (256 before), counted in the persisted tables and in `zz690_before`. The committed csv show the same: the Bridge River gain is 178 and 164 segments in `default_tuned_parent/gains.csv` against 177 and 163 in `default_tuned/gains.csv`. Both are one Bridge River segment whose own slope is 0.1192 and whose parent's is 0.0144, so by #540's classes the count is now 3,161 and 585. The near-river km do stand, since that count reads only the discharge minimum and the gradient.
  - **Rule:** code-check.md "Written data outlives the fix"
- **[severity: bug]** RUNBOOK.md:2081 — "the three limits that go beside the grades" describes `keys.json`, which holds four since this branch added one to `review_tiles_v1.yaml`. The line came in with the merge of main; the tests' two counts were moved and this copy was not.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** data-raw/logs/rearing_limits_690/README.md:46 and research/habitat_thresholds.md:38 — the claim that the chinook records on large rivers come from the margins has no source in either file. The README cites `research/habitat_thresholds.md`, and that file's only sentence on it cites `data-raw/logs/rearing_limits_690/`. The source is the knowledge repository's chinook stream-size research (electrofishing visits at river margins), named only in `planning/active/findings.md`. The same claim is now shown to map readers through `review_tiles_v1.yaml`, so one of the two files should name where it comes from.
  - **Rule:** code-check.md "Verification that reads its own output"
- **[severity: fragile]** CLAUDE.md:22 — "and nothing else moves" is wider than the proof. One steelhead mapping code moved in each bundle (`checks.csv`, last row, "st 1"): a SETN segment from `ACCESS;NONE` to `REAR;NONE`, following its rearing. It is right that it moved, but the mapping code is a persisted column, and neither the README nor NEWS.md says it did.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** NEWS.md:6 — "The review set and its map tiles say beside their other limits" holds for the tiles only. Their `keys.json` carries the sentence. The published review set is `segments.parquet`, `keys.parquet` and `receipt.json`, and none carries it: it is a comment in the header of `inst/extdata/review_segment_v1.yaml`, which the receipt names by path and hash. Someone reading the set alone is not told.
  - **Rule:** code-check.md "A proxy is not the property"
