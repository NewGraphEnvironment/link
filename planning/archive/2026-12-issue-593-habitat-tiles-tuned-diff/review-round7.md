# Code-check round 7 (#593, closing round over 4a93d537..5f294745)

## Checklist read

- code-check.md index (`/private/tmp/claude-501/s/576285181970/scratchpad/ck5/index`): the 14 mechanism headings; "One fact derived twice" and "A guard's scope, escape hatches, and remedies" applied to the reworded sentences.
- planning/active/review-round6.md in full, its enumeration table and finding 1's suggested wording included.
- The diff (`ck5/fixes6`) and the four changed files around each hunk: data-raw/logs/tiles_tuned_593/README.md (1-90), CLAUDE.md (20-31), planning/active/findings.md (60-92), planning/active/task_plan.md (46-64), plus planning/active/progress.md (60-76) and RUNBOOK.md 1843-1852 for contradictions.
- Sources, read only: `R/lnk_stall.R` (the `n_active` subquery: active backends in the database other than the sampler's); the three stall TSVs `20261207_002646_stall_{KISP,KLUM,LSKE}.tsv` in the build worktree's `data-raw/logs/study_area_run/` (sampled_utc, query_start, n_active per row); every schema's `log` for builds started 2026-12-06 12:00 to 2026-12-07 03:00 UTC (session TimeZone Etc/UTC); `remodel_{KISP,KLUM,LSKE}.log` and `run_default2.log` beside the build worktree; `data-raw/barriers_seed.R:77-86`; `seed.log:891-892`, `seed2.log` (tail); the evidence directory's file list and `readback.txt`.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** data-raw/logs/tiles_tuned_593/README.md:61-62, CLAUDE.md:31 — "the only active session for at least its last 20 minutes (its stall samples)" / "ran alone for at least its last 20 minutes" claims a lower bound the cited source cannot give. KISP's statement began 01:40:12 and hit the 30 min bound at about 02:10:12 (BULK's build starts 02:10:17), so its last 20 minutes are 01:50:12-02:10:12. Its stall samples are point readings one a minute from 01:50:45 to 02:09:43 (20 rows, each `n_active` 1): they cover about 19 of those minutes and say nothing between readings, so "at least" and "for ... 20 minutes" overstate them. (Separately, the `log` tables do show no other build after `zz584_bcfp_before` ELKR ended 01:47:48, which would support "no other build ran in its last 22 minutes", but that is a different claim from "only active session" and the README cites only the samples.) findings.md:67 ("its samples read no other active session for its last 20 min") and task_plan.md:52 ("alone for its last 20 min") are the defensible form. Second, the README now rests this sentence on "its stall samples", which are not in the evidence directory: they sit only in the build worktree, which the same README's Owed list (and CLAUDE.md:24) schedules for deletion, so the sentence's source disappears at cleanup. Suggested: "every one of its 20 stall samples, one a minute over its last 20 minutes, read no other active session", and copy the three TSVs (17.7 KB; no local paths, user names or addresses in them) into `data-raw/logs/tiles_tuned_593/` or say where they will live.
  - **Rule:** code-check.md "One fact derived twice" (the sentence's figure is derived from samples it does not keep, in a coarser form than the samples give)

## Checked and supported

| file:line | reworded sentence | source | verdict |
|---|---|---|---|
| CLAUDE.md:27 | "cut a group into the same segments when built at one commit from the same inputs for the same groups" | RUNBOOK.md:1847-1849 ("Two builds pass when they share the `cut` and `acc` tokens and were made at one commit from the same inputs for the same groups") | ok, sufficient as RUNBOOK states it |
| CLAUDE.md:31 | LSKE and KLUM while another session's build loaded the database | LSKE statement 00:35:06, KLUM 01:07:40, each 30 min, inside `zz584_bcfp_before` BABL 00:30:11-01:43:23; their samples `n_active` 2 | ok |
| CLAUDE.md:31 | KISP's statement began under that load | KISP query_start 01:40:12, BABL to 01:43:23, ELKR 01:43:28-01:47:48 | ok |
| CLAUDE.md:31 | Re-run, they took 4.8 to 7.2 min | remodel logs: KISP 5.5, KLUM 4.8, LSKE 7.2 "done in" | ok |
| README.md:58-60 | LSKE and KLUM while another session's build loaded the database; KISP's began under that load | as above | ok |
| README.md:3-5 | Produced by: BUILD and PUBLISH, `check.R`; `readback.txt` by hand, commands not kept | build.log, report/*.csv (BUILD), publish.log (PUBLISH), check.txt and change_km.csv (check.R), readback.txt (no script writes it); every file in the directory now has a producer | ok (the four tools named are the author's account; nothing kept contradicts them) |
| findings.md:66-67 | LSKE and KLUM under load; KISP began under it; its samples read no other active session for its last 20 min | stall TSVs, `log` tables | ok |
| findings.md:89-91 | `barriers_seed.R` refuses a group named in both `--groups` and `--targets`; the first seed loaded KISP, KLUM, LSKE, which the run then modelled | barriers_seed.R:83-86 (`intersect(groups, targets)`); seed.log:891 "BULK: loaded KISP, KLUM, LKEL, LSKE, MSKE, USKE, ZYMO"; zz593_default_tuned.log holds the five closure groups | ok |
| task_plan.md:51-52 | LSKE and KLUM beside another session's load, KISP alone for its last 20 min | stall TSVs | ok at the precision written |

Contradictions: grep of the four files and RUNBOOK.md for "another session", "alone", "only when", "refuses" finds none. progress.md:64-65 (LSKE beside BABL's build) and findings.md:78-79 (re-models "with nothing else loading the database") agree with the reworded sentences; CLAUDE.md:27 now matches RUNBOOK.md:1847.

Structure: CLAUDE.md:31's bold span opens and closes on one line; the README list item's continuation lines keep their two-space indent; task_plan.md's continuation keeps its six-space indent; findings.md's paragraph is unbroken. No broken markdown.
