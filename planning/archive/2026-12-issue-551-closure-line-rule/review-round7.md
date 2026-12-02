# Code-check round 7 (link#546 / #551): round 6's cuts and rewordings

## Checklist read

- `code-check.md`, H3 "A guard's scope, escape hatches, and remedies", prose in full (table rows skipped).
- The round 6 fix diff (`round6_fix.diff`) and round 6's findings (`planning/active/review-round6.md`).
- Each edited passage in its paragraph, in the tree at HEAD: `R/lnk_wsg_downstream_check.R` 791-830 (`.lnk_wsg_line_added` roxygen) and 866-921 (`.lnk_wsg_check_added`); `RUNBOOK.md` 2436-2465 and the branch's §8c hunk; `data-raw/study_area_lines.sh` 1-30 and 58-72; `data-raw/study_area_run.sh` 1010-1035; `research/study_area_run.md` line 34; `data-raw/wsg_recompute_one.R` 238-244.
- The mechanical grep over `git diff 7e254fd8...HEAD` (planning and run logs excluded), with each hit traced to its file.
- `git diff 7e254fd8...HEAD --stat -- man/ NAMESPACE` and the roxygen hunks of `R/lnk_wsg_downstream_check.R` and `R/lnk_log.R`, each checked for `@noRd`.
- index, diff and changed files read from file

## 1. The edited passages

| location | reads correctly? | note |
|---|---|---|
| R/lnk_wsg_downstream_check.R:803-804 | yes | The paragraph now says only that added groups' recomputes can read further groups and take the narrow check, which `.lnk_wsg_check_added()` (R:890-921) does. Nothing earlier or later in the block referred to the cut sentence. The first paragraph's "could not pass" is about the groups the function names (modelled, unheld, named by the line rule), which the post-condition refuses. |
| RUNBOOK.md:2443-2446 | yes | "so a closure cannot hold everything its recomputes read. Closure mode models one level of it instead": "it" resolves to the line rule in the paragraph's first sentence. The paragraph's closing "Since 0.93.0, then, the closure decides whether the recompute's post-condition passes" predates the branch and claims no guarantee. |
| data-raw/study_area_lines.sh:14-18 | yes | The comment ends on the narrow-check clause, and the function body that follows does not refer to the cut "So ..." sentence. |
| data-raw/study_area_lines.sh:64-66 | yes | "knows which groups take the narrow check" matches `study_area_run.sh:1021-1029`, which reads the file to set `LINE_ADDED` for the narrow check. |
| data-raw/study_area_run.sh:1019-1020 | yes | "would run the full check, which can refuse it" matches `wsg_recompute_one.R:247-258`: without `LNK_LINE_ADDED` the group takes the full check, which fails it only when it names an unheld, unloaded or dam group. |
| research/study_area_run.md:34 | **no: the referent of "it" is unclear** | See the finding below. |

## 2. Mechanical grep

`git diff 7e254fd8...HEAD -- . ':(exclude)planning' ':(exclude)data-raw/logs/study_area_run' | grep '^+' | grep -i -E 'one level is enough|by construction|would .*fail|recomputed unchecked|records? (them|the added groups?) .*unchecked|always'`

| hit (diff line) | file | verdict |
|---|---|---|
| 4, 18 | CLAUDE.md / NEWS.md | Fine. "the summary and `study_area_verify.sql` name groups recomputed unchecked" is about the groups that were recorded unchecked, not every added group. "always" does not appear. |
| 145 | R/lnk_wsg_downstream_check.R:878 | Fine. It describes only the refusal that names outside groups. |
| 174 | R reason string | Fine. It is written only after `inside` is empty and the check did not pass (R:895-906). |
| 204 | RUNBOOK.md §8c | Fine (as for 4). |
| 286 | data-raw/logs/closure_line_546 README | Fine. It is a measured result: the NOTE named BELA, whose check did refuse. |
| 334, 741 | data-raw/logs/closure_line_546/branch_preflight.log:37, run.log:40 | Captured driver output from an earlier commit's banner ("recomputed unchecked" for every added group). The driver's source no longer prints that wording (grep finds it nowhere outside these two logs and `planning/`). These are historical evidence, not live claims; do not re-point them. |
| 400, 914 | logs | Fine. Measured output for BELA. |
| 962 | data-raw/study_area_finish.sh | Fine. It lists the groups whose recompute recorded an override. |
| 1183, 1202 | data-raw/study_area_verify.sql | Fine. They report rows that carry the override. |
| 1259 | data-raw/wsg_recompute_one.R:242 | Fine. "records the rest as an override, so its log row says it was recomputed unchecked" depends on there being a rest; a check that passes leaves none. |
| 1286 | research/study_area_run.md:34 | "complete by construction" is about `recompute_deps.R`'s line rule, which is allowed. The cut sentence is gone. |
| 1440, 1566, 1578 | tests | Fine. They exercise the override path and the summary. |

No hit repeats a claim an earlier round corrected: that an added group is always recorded unchecked, that the full check always refuses it, or that one level always suffices. No "would ... fail" survives.

## 3. roxygen and man/

`git diff 7e254fd8...HEAD --stat -- man/ NAMESPACE` is empty. Every roxygen block the branch changes carries `@noRd`: `.lnk_wsg_run_unread` (R:752), `.lnk_wsg_line_added`, `.lnk_wsg_check_added`, and `.lnk_log_recompute_finish` (R/lnk_log.R:1633). So no `man/` file should have changed.

## Findings

- **[severity: fragile]** research/study_area_run.md:34 — Round 6 cut "On a database holding every modelled group's FWA, one level is enough …, so closure mode models that level" and put "Closure mode models one level of it" in its place. The sentence before now ends "So a closure that models every group its recompute reads is most of the province (`…closure_line_rule.csv`, 2026-11-29)". The nearest nouns "it" can attach to are "the province" and "a closure", and "the line rule" is last named three sentences earlier. A reader arriving at the bullet's end reads "one level of the province". The RUNBOOK copy does not have this problem: "it" there follows a clause about the line rule. Fix: "Closure mode models one level of the line rule and recomputes the added groups under a narrow check …".
  - **Rule:** `code-check.md`, "A guard's scope, escape hatches, and remedies" (compression runs both ways: re-read the source beside a compressed passage, which here means the passage around the cut). Also `writing.md`, "Each section, bullet and caption reads alone".
