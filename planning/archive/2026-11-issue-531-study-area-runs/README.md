# #531: study-area runs at 0.95.0 (backlog move 19: #527, #522, #525)

## Outcome

A study-area run now asks, before it spends anything, whether the recompute's post-condition will pass: `study_area_run.sh` runs `lnk_wsg_downstream_check()` in warn mode on each run group against the schema as it stands (`.lnk_wsg_run_unread()`, `data-raw/study_area_lines_check.R`, `data-raw/study_area_lines.sh`), and refuses naming what the run cannot supply unless `LNK_GUARD_DOWNSTREAM_NOTE` gives a reason. That is the cause of #527, where 14 of 17 recomputes on an exact list failed after modelling because each read line-rule groups the list left out (0.93.0's one-holder rule). A failed recompute now names its stage and reason on the prefixed line; the compare skips a group none of whose species the reference models; `wsg_run_one.R` drops `working_<wsg>` unless `LNK_KEEP_WORKING=1`, and `lnk_working_schemas()` lists what is left. The owner decided (2026-11-30) to split #522's closure half into #546 and to drop working schemas by default. What was learned: a guard that predicts another guard must call it, not restate it. The first version tested "the schema holds rows for the group" and missed unpersisted dams and unloaded groups (review round 1); the fix then dropped a run group with no FWA streams, which running it does not cure (round 2); round 3 closed on an enumeration of the check's refusal branches against run membership. Durable finding: `research/study_area_run.md` ("The recompute is the correctness guarantee").

## Measurement

- The line rule applied transitively reaches 192 to 196 of 241 `default` groups from FINA, from PARS + BULK and from #527's 14 groups (one level: 22, 27 and 79), so a closure that models what its recompute reads is most of the province; the plan's 40-group ceiling tripped and closure mode became #546.
- Every grayling-only and rainbow-trout-only group reads 192 or more groups transitively; 38 groups (mostly coastal) read none.
- The pre-spend check costs about half a second a group: 7 s for #527's 14 groups.
- End to end on a scratch schema (2026-11-30): #527's 14 groups refused before spend naming 37 groups; KITL and TSAY passed the post-condition with no override, SAHD under a written reason; the compare skipped SAHD; exit 0 in 15 min; no working schema left.
- Full suite 7,128 passed, 0 failed; `R CMD check` 0 errors, 0 warnings, 4 notes, all on main.
- A wrong turn kept: Phase 1 named the cause from FWA alone; #527's job logs were never shared, so it rests on the computation and on the end-to-end negative.

## Evidence

`data-raw/logs/study_area_531/` (its README; the run's logs under `proof_20261130/`).

## Owed

- The pre-run gate runs again before the next provincial run (`R/`, `data-raw/pretest_inputs.csv` changed)
- The scheduled job whose run is #527 (outside this repo) runs a list holding its line-rule groups (the new pre-spend check names them), or keeps `LNK_GUARD_DOWNSTREAM_NOTE` (said on #527 in Phase 1)
- Each host drops its leftover working and test schemas once, read from `lnk_working_schemas()` and decided by the operator

Closed by: the pull request for branch 531-backlog-move-19-study-area-runs-at-0-95
