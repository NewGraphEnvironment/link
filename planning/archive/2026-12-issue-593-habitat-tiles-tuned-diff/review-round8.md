# Code-check round 8 (#593, closing round over d7b78d47)

## Checklist read

- code-check.md index (`/private/tmp/claude-501/s/576285181970/scratchpad/ck5/index`): mechanism headings; "One fact derived twice" and "Verification that reads its own output" applied to the new sentences.
- planning/active/review-round7.md in full.
- The diff (`ck5/fixes7`) and the changed files around each hunk: data-raw/logs/tiles_tuned_593/README.md (52-90), CLAUDE.md:31, and for contradictions planning/active/findings.md (62-92), planning/active/task_plan.md (46-56), planning/active/progress.md (grep).
- Sources, read only: the three added TSVs `data-raw/logs/tiles_tuned_593/stall/20261207_002646_stall_{KISP,KLUM,LSKE}.tsv` (every row's sampled_utc, role, state, query_start, load1, n_active; field count 15 on all 63 lines; `cmp` equal to the copies in the build worktree's `data-raw/logs/study_area_run/`); `R/lnk_stall.R:56-65` (the `n_active` subquery); RUNBOOK.md 3287-3320 ("A stalled statement leaves samples"); `data-raw/wsg_run_one.R:133-141` (N unset: `min(10, bound/2)`); `zz584_bcfp_before.log` rows started after 2026-12-06 20:00 UTC (session TimeZone UTC).

index, diff and changed files read from file

## Findings

- **[severity: bug]** data-raw/logs/tiles_tuned_593/README.md:80 — "`n_active`: other active sessions at the reading" misdefines the column. `R/lnk_stall.R:60-62` counts active backends on the database with only the sampler's own (`pid <> pg_backend_pid()`) left out, so the stalled group's own backend is counted; RUNBOOK.md's §8d says the same ("active backends on the database, the sampler left out"). Every KISP row reads `n_active` 1, which is KISP's own backend alone, but under the README's definition it reads as one *other* session at every reading. That contradicts findings.md:67 ("its samples read no other active session") and task_plan.md:52 ("KISP alone"), and makes LSKE's and KLUM's 2 read as two other sessions where `zz584_bcfp_before` shows one build (BABL, 00:30:11-01:43:23, spanning LSKE's 00:35:06 and KLUM's 01:07:40 statements). Suggested: "(`n_active`: active sessions on the database at the reading, the sampled one included, the sampler left out)".
  - **Rule:** code-check.md "One fact derived twice" (the README restates the column's meaning instead of taking it from `R/lnk_stall.R` / RUNBOOK §8d, and the restatement differs)

- **[severity: fragile]** planning/active/findings.md:67-68 — still cites the samples at `data-raw/logs/study_area_run/20261207_002646_stall_{KISP,KLUM,LSKE}.tsv` "in the build worktree", which the README's Owed list schedules for deletion; the same files now live in `data-raw/logs/tiles_tuned_593/stall/`. Once archived, the record points at a path that will not exist while the kept copy goes unnamed. Point it at `stall/` in the evidence directory.
  - **Rule:** none

## Checked and supported

| file:line | sentence | source | verdict |
|---|---|---|---|
| README.md:58-60, CLAUDE.md:31 | LSKE and KLUM hit the bound while another session's build loaded the database | LSKE query_start 00:35:06, KLUM 01:07:40 (TSVs), each inside `zz584_bcfp_before` BABL 00:30:11-01:43:23; every LSKE and KLUM row `n_active` 2 (own backend plus one) | ok |
| README.md:60 | stall samples in `stall/` | the three TSVs present, 20 rows each | ok |
| README.md:79 | stall samples for KISP, KLUM and LSKE | `wsg` column, one group per file | ok |
| README.md:79 | taken about once a minute | consecutive `sampled_utc` 58-62 s apart in all three files; RUNBOOK §8d "Every 60 s ... or more often" | ok |
| README.md:79-80 | once each statement had run 10 minutes | `wsg_run_one.R:136-137` (`min(10, bound/2)` = 10 at a 30 min bound); first rows 10.3 (LSKE), 10.5 (KLUM), 10.6 min (KISP) after query_start; RUNBOOK "more than N minutes" | ok |
| README.md:60-61, CLAUDE.md:31 | re-run 5.5 / 4.8 / 7.2, "4.8 to 7.2 min" | unchanged by this diff; checked in round 7 | ok |
| TSVs | no local path, user name, host address or credential | grep for home and temp paths, user name, `postgres`, `@`, dotted quads, host labels: none; the only text column (`query`) is the same 200-character SQL prefix in every row | ok |

Contradictions: after the cut, no sentence in README.md or CLAUDE.md:31 says anything about KISP's load; findings.md:66-67 and task_plan.md:51-52 keep the narrower KISP claims round 7 judged defensible, and they do not contradict the trimmed sentences, except through finding 1's definition. Grep of the five files for "KISP", "alone", "another session" finds no other conflict.

Markdown: README.md:59-61 is one list item with its continuation lines indented two spaces (line 60 is longer than its neighbours but unbroken); the new `stall/` item at 79-80 keeps the two-space continuation; CLAUDE.md:31's bold span opens and closes on the line. No broken markdown.
