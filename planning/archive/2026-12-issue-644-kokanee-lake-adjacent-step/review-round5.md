# Code-check round 5 (#644): commit 848c7ca8

## Checklist read

- code-check.md: "A proxy is not the property", "Verification that reads its own output", "One fact derived twice", "A guard's scope, escape hatches, and remedies"
- code-check-r.md: "`on.exit()` at a script's top level never fires", "`trace(exit =)` also fires when the function raises, and `returnValue()` then has no value"
- writing.md: "State each claim by the code's definition", "Check that each guard covers the set its sentence names"

## Enumeration

Set: the claims in the two rewritten sentences (the Phase 4 paragraph's first sentence, and item 6 of "How it was measured"). There are 12 claims.

| claim | source | verdict |
|---|---|---|
| Fourteen builds, under `default`, one at a time, by `phase4_run.sh` | `phase4_run.sh`: KOTL and BABL, then 11 groups, then BABL before, so 14 sequential `build` calls, each `Rscript "$driver" "$wsg" default`; `phase4_builds.csv` has 14 rows | holds |
| with the trace loaded | `phase4_run.sh` sets `R_PROFILE_USER=$HERE/trace_profile.R` and `KC_TRACE_OUT` for every build | holds |
| 13 through `data-raw/wsg_run_one.R` | `driver=data-raw/wsg_run_one.R`, replaced only for `wsg = TAKL`; TAKL appears once among the 14 | holds |
| TAKL through `build_whole.R` | `[ "$wsg" = TAKL ] && driver=$HERE/build_whole.R` | holds |
| makes the same calls | `build_whole.R`: `lnk_wsg_downstream_check()` with the same `on_fail`/`override` from the environment, then `lnk_pipeline_run(mapping_code = TRUE, cleanup_working = FALSE, habitat_gate from LNK_HABITAT_GATE, notes = guard$note)`, then `DROP SCHEMA`: the same modelling calls as `wsg_run_one.R` lines 199-254. It leaves out `wsg_run_one.R`'s driver-side checks (the species skip, the `LNK_STATEMENT_TIMEOUT_MIN` assertion), which are not modelling calls. Both connect through `lnk_db_conn()`, which passes no `options`, so `PGOPTIONS` reaches TAKL's connection as it reached the 13 whose assertion passed | holds |
| into a working schema of its own | `working <- sprintf("zz644k_%s", tolower(wsg))` | holds |
| the database already held a `working_takl` this move did not make | `phase4_run.sh` comment, `build_whole.R` header, `task_plan.md` (schemas of its own) | holds, as the run's own record |
| starts no stall sampler | `build_whole.R` has no `system2()` or sampler; `wsg_run_one.R` starts `wsg_stall_sample.R` when the bound is set (here `stall_after_min = min(10, 60/2) = 10` < 60 min bound, file exists), so the contrast with the 13 holds | holds |
| item 6: the trace times builds through `wsg_run_one.R` or `build_whole.R` (`kotl_inplace.csv`, `phase4_trace.csv`) | KOTL's in-place build through `wsg_run_one.R` (README line 23); `phase4_trace.csv` holds TAKL rows (24) from `build_whole.R` | holds |
| a trace row says nothing about success on its own | `trace_profile.R`'s exit tracer writes a `step_whole` row whatever the outcome | holds |
| KOTL's v0.60.1 build is not one `phase4_run.sh` ran | `phase4_run.sh` header ("KOTL's before is Phase 1's in-place build") and loops (BABL is the only `before`); not in `phase4_builds.csv` | holds |
| read KOTL's v0.60.1 rows with its closed `log` row (`log_minutes.csv`) | `log_minutes.csv`: `zz644_before,KOTL` has `date_end` 08:49:28; `R/lnk_log.R` `.lnk_log_run_fail()` never sets `date_end` (set means success); `lnk_pipeline_run()` closes the row (`.lnk_log_run_finish()`) after connect, and the traced step sits inside connect | holds |

Grep of README, NEWS.md, CLAUDE.md, RUNBOOK.md (and `research/`) for a statement that every Phase 4 build went through `wsg_run_one.R`: none. README line 23 names `wsg_run_one.R` for KOTL's v0.60.1 build only, which is correct; NEWS and RUNBOOK name no driver for Phase 4.

## Clean
