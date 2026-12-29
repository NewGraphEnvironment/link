# Code-check round 7 (enumeration): the fixes to round 6, `5806a702` to `3b84ca4c`

## Checklist read

- `code-check-python.md`: headings only; the diff holds no Python. 11 of 11 not read in full.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: none read; the change is one SQL condition, prose and one CSV. 142, 79 and 103 not read.
- `code-check.md`: the prose of "A guard that fails toward pass", "A proxy is not the property" and "Verification that reads its own output" under `## Mechanisms`, most of "A fixture that cannot reach the failure mode" (each paragraph cut at 260 characters, tables skipped), and "Documentation Staleness" in full. Not read: the other 34 of 39; "Restore the bug and prove the guard fires" was applied from its heading and first sentence.

## Enumeration

Set size: **38 members** = 5 altered copies (A), 15 sentences on the withheld grades (B), 12 sentences on what the gain check tests or what its copies are (C), 6 kinds of private text (D). **F1** marks the members with a finding.

### A. Each value of `--alter` (5)

All five were run from the current `proof.R`. The segments of `gain` and `edge` were read with a scratch copy of the script that prints them.

| # | value | segment altered | as described | checks that fail, and why | committed CSV |
|---|---|---|---|---|---|
| 1 | `gain` | `id_a` 170: edge type 1100, in no waterbody, slope 0, flow 0.0023 m³/s against a minimum of 0.03 | yes: a stream line outside the limits | the gain check (1 by neither: rule 1 reads the line type and its flow fails); "touches" (1 alone); mapping (the code did not move with the flag) | byte-equal |
| 2 | `edge` | `id_a` 9: edge type 1300, slope 0, flow 0.40 m³/s, in a lake of 0.53 ha | yes: within the limits. The lake rule lists the line type and refuses the lake, which is under 10 ha | the gain check (1 by neither); mapping | byte-equal |
| 3 | `elkr` | the first bull trout row of ELKR | yes | "in ELKR nothing but WCT rearing differs", bull trout rearing on 1 segment | byte-equal |
| 4 | `pine` | the first bull trout row of PINE | yes | "MORR, BULK, PINE and SETN are equal in every flag", 1 segment | byte-equal |
| 5 | `spawn` | the first accessible bull trout segment whose gradient did not change | yes | "spawning differs only where the gradient changed", 1 on an unchanged gradient | byte-equal |

`gain` and `edge` now alter two segments and their CSVs differ, so round 6's F1 is fixed. The new condition cannot pick a line with no flow value: `q < 0.03` is not true of a NULL. Unaltered, the script passes 18 of 18 (review) and 13 of 13 (parent). Every file it writes equals the committed one but `verdict.csv`, which holds the run's time.

### B. Why westslope cutthroat rearing's grades are withheld (15)

Searched for `withheld`, `underpowered`, "six groups", "too few to trust", "no grade", "no better than" and "rests on six" in every tracked file, and in the issue's body.

| # | where | verdict |
|---|---|---|
| 1 | `NEWS.md:4` (changed here) | right: six groups is why no other bundle takes it, the curve is why the grades are withheld |
| 2 | `planning/active/findings.md:91` (changed here) | right. The page does say both: `review_tiles_v1.yaml`'s limits |
| 3 | `CLAUDE.md:22` | right |
| 4 | `data-raw/logs/elk_review_700/README.md:45` | right |
| 5 | `inst/extdata/review_segment_v1.yaml:39-42` | right |
| 6 | `inst/extdata/review_tiles_v1.yaml:111-114` | right |
| 7 | `planning/active/progress.md:22` | right, and it records the correction |
| 8 | `RUNBOOK.md:2046` | states both facts, gives neither as the cause of the other |
| 9 | `planning/active/findings.md:21`, `:44` | says it is withheld, gives no cause |
| 10 | `inst/extdata/configs/default_tuned_review/config.yaml:5-7` | six groups, as why the other bundles do not take it: right |
| 11 | that bundle's `README.md:3` | the same: right |
| 12 | `research/minimal_network.md:112` | the same: right |
| 13 | `planning/active/findings.md:65` | the same: right |
| 14 | `planning/active/task_plan.md:30` | wrong cause: **F1** |
| 15 | the body of issue #700, "Watch for" | wrong cause: **F1** |

### C. What the gain check tests, and what its copies are (12)

| # | where | verdict |
|---|---|---|
| 1 | `proof.R` header, `gained` | right |
| 2 | `proof.R` header, `--alter` (changed here) | right for both, by A |
| 3 | `proof.R`, the comment above the rules | right |
| 4 | `proof.R`, the comment above the clusters | right |
| 5 | the two check names | right |
| 6 | the evidence README, the five copies (changed here) | right for all five |
| 7 | the evidence README, the first run | right |
| 8 | `planning/active/findings.md:53` (changed here) | right: every rearing rule as fresh compiles it, and the known-habitat table |
| 9 | `planning/active/progress.md:40` | right. `gain` fails "touches" as well, which it does not say |
| 10 | `planning/active/progress.md:43` (new) | right: 66 members, two findings, one segment picked by both |
| 11 | `RUNBOOK.md:1374-1376` | right |
| 12 | `planning/active/task_plan.md:55`, `:58` | the check as first planned: no line types, no known habitat, and four copies for five. `findings.md:53` and `progress.md:40` record what replaced it. Not a finding |

### D. Private text in the added lines (6 kinds)

The 128 added lines were searched, `review-round6.md` included, with a line that must match added as a control; only the control matched. Home or scratch paths: none. Host names and addresses: none. Private repository names and URLs: none. E-mail addresses: none. Credentials: none. Connection details, ports and buckets: none.

## Findings

- **[severity: fragile]** issue #700's body, "Watch for", first bullet; `planning/active/task_plan.md:30` — F1. Two copies of the reason still say the grade is withheld because the rule rests on six groups. The issue: "The rule rests on six groups, so its grade is withheld and the page says so beside the lines." The plan, describing the limit both contracts carry: "a rule that rests on six watershed groups, too few to trust, so it has no grade". The contracts say the curve predicts no better than no rule does. `findings.md:91` is that same bullet of the issue, copied; this diff corrected the copy and left the original, which is public and is what a reader of the pull request opens. Read as written, more groups would bring the grade back. This is inside the fix for round 6's F2, which named `findings.md` and `NEWS.md` only, and it is the cause round 5's F5 found wrong in `CLAUDE.md`. Put `findings.md:91`'s wording in the issue's body, and the contracts' reason in the plan's line.
  - **Rule:** code-check.md "Documentation Staleness"
