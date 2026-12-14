# Code-check round 9 (#593, closing round over d4a9fcc8)

## Checklist read

- planning/active/review-round8.md in full.
- The diff (`ck5/fixes8`): data-raw/logs/tiles_tuned_593/README.md (76-82), planning/active/findings.md (62-70).
- Sources, read only: RUNBOOK.md headings (`## 8d.` at 2713, next `##` at 4027) and 3287-3368 ("A stalled statement leaves samples"); R/lnk_stall.R 1-65 (column order, the leader/worker/blocker union, the `n_active` subquery); the three TSVs in data-raw/logs/tiles_tuned_593/stall/ (header, every row's role, state, query_start, sampled_utc, n_active).
- For consistency: every line naming KISP, KLUM, LSKE, stall samples or n_active in data-raw/logs/tiles_tuned_593/README.md, planning/active/findings.md, planning/active/task_plan.md, planning/active/progress.md, and CLAUDE.md's 2026-12-14 status block (line 31).
- code-check.md index: "One fact derived twice", "Verification that reads its own output".

index, diff and changed files read from file

## Clean

- README.md:79-81, the pointer "RUNBOOK §8d, \"A stalled statement leaves samples\"": the heading exists at RUNBOOK.md:3287, inside `## 8d.` (2713 to 4027). ok
- That section's column list (`sampled_utc`, `wsg`, `role`, `pid`, `leader_pid`, `blocks_pid`, `state`, `wait_event_type`, `wait_event`, `query_start`, `query`, `load1`/`load5`/`load15`, `n_active`) equals the TSV header, in order; `n_active` "active backends on the database, the sampler left out" matches R/lnk_stall.R:60-62 (`datname = current_database() AND state = 'active' AND pid <> pg_backend_pid()`), so the stalled backend is counted. ok
- README.md:79-80, "taken about once a minute once each statement had run 10 minutes": first rows 10.3 (LSKE), 10.5 (KLUM), 10.6 min (KISP) after query_start; consecutive rows about 60 s apart; 20 rows each. ok
- findings.md:68, `data-raw/logs/tiles_tuned_593/stall/20261207_002646_stall_{KISP,KLUM,LSKE}.tsv`: all three files exist at that path. ok
- findings.md:66-67, "LSKE and KLUM while another session's build loaded the same database; KISP's statement began under that load, and its samples read no other active session for its last 20 min": LSKE and KLUM rows all `n_active` 2 (own backend plus one); KISP query_start 01:40:12, inside the other build's window cited in round 8; every KISP row `n_active` 1 (its own backend alone, no worker rows), samples 01:50:45 to 02:09:43. ok
- task_plan.md:51-52, "LSKE and KLUM beside another session's load, KISP alone for its last 20 min": same evidence as above. ok
- README.md:58-61 and CLAUDE.md:31, LSKE and KLUM under another session's build, stall samples in `stall/`: as above; unchanged by this diff. ok
- progress.md:64-69 (LSKE TIMEOUT beside the other build; the three re-modelled): consistent with the TSVs; unchanged. ok
- Markdown: README.md:79-81 is one list item with two-space continuation lines; findings.md:68 is a plain code span on its own line. No broken markdown.

No defects found.
