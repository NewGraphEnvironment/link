# Task: Backlog move 19: Study-area runs at 0.95.0: the recompute, the closure, the working schemas (#531)

**If we do it:** a `study_area_run.sh` run on 0.95.0 gets past recompute and can publish, a closure run models every group its downstream check reads, and finished runs stop filling the database with working schemas. **If we never do:** every scheduled study-area run on 0.95.0 or later stops at recompute and publishes nothing, scratch closure builds need a written override, and leftover schemas fill the disk again.

Batch 27 of `planning/backlog.md`: #527, #522, #525. One end-to-end `study_area_run.sh` on a small closure proves all three.

## Decided at the gate

No plan gate in this pane: the coordinator dispatched this park (`park review`), so its plan gate reads this file. The decisions below are the plan's; the owner's forks are under "Open decisions" below. Decided here: Phase 1's cause is tested from the job logs and the line-rule computation before any modelling; the compare skips a group whose species the reference does not model (Phase 3); the batch stays one PR, and closure mode splits out under the umbrella's rule only if Phase 4's ceiling trips.

## Decisions answered by the owner, 2026-11-30 (recorded in #531's body)

1. **#522: split.** The transitive line rule reaches 192 to 196 of 241 groups (Phase 4's measurement), so the ceiling trips. This PR carries the pre-spend check, in both bucket modes and under `--preflight-only`; closure mode's half is #546.
2. **#525: drop by default.** `wsg_run_one.R` drops `working_<wsg>` after the run's log row closes unless `LNK_KEEP_WORKING=1`; `study_area_run.sh --keep-working`; `lnk_working_schemas()`.

## Phase 1: Name #527's cause, and unblock its job

The Plan review showed the driver does not lose the error text: `message()` goes to stderr, `recompute_one()` (also the early scheduler's, `study_area_recompute.sh:198`) sends `>log 2>&1`, and the finish phase concatenates every job log. So the reason should be in `<TS>_recompute.d/<WSG>.log`, and the likeliest reading of "no error text" is a view in the external job that keeps only `[wsg_recompute_one]`-prefixed lines.

- [x] Comment on #527: ask for the run's `<TS>_recompute.d/*.log` (kept on failure, `study_area_finish.sh:722`) and the persist schema it wrote to; say the scheduled job can run today with `LNK_GUARD_DOWNSTREAM_NOTE="<reason>"`; and give the compare answer (above)
- [x] Test the cause without modelling: on a local fwapg, for each of #527's 17 groups, `.lnk_wsg_line_deps()` intersected with the modelled groups (`lnk_wsg_resolve(cfg, loaded, NULL)`), less the 17; record in `findings.md` whether the groups with a non-empty remainder are exactly the 14 that failed. If #527's schema already held the province, `.lnk_wsg_unheld()` would have found those rows and the hypothesis is wrong: say which
- [ ] (not needed yet: the logs are not shared; nothing disagrees) Only if the logs, once shared, and the computation disagree: model the smallest failing group `--buckets-exact` into scratch `fresh_531_repro` and keep its job log
- [x] Commit the evidence under `data-raw/logs/study_area_531/` with a README

## Phase 2: The recompute's failure line carries its reason (#527)

- [x] Tests first, in `tests/testthat/test-study_area_finish.R` (its Rscript stub and `LNK_TEST_FINISH_LIB` hook) for the summary, and a local driver test (`test-driver_config.R` pattern) for the script: a failing recompute writes `[wsg_recompute_one] <WSG> FAILED (<post-condition|recompute>): <first line of the message>` with the full message beneath
- [x] `wsg_recompute_one.R`: the handler writes that line with the prefix, so a prefix filter keeps the reason; wrap `lnk_wsg_downstream_check()` (`:236`) in its own `tryCatch` so a post-condition failure is named apart (the check raises a plain `stop()`, so class cannot tell them apart); the `log_recompute.notes` message already exists (`:169-170`) and stays
- [x] `study_area_finish.sh`: under the failed-recompute summary, print each failed group's failure line from its job log
- [x] Restore the old handler and show the new tests fail (`code-check.md`, "Restore the bug and prove the guard fires")

## Phase 3: The compare skips groups the reference does not model (#527)

- [x] Pull the species intersection in `R/lnk_compare_mapping_code.R:124-133` into a helper, and test it with no database: the classed condition `lnk_compare_no_shared_species` (inheriting `error`) only when link's active species are non-empty, no `species =` narrowing was given, and none is in the reference; an empty link side (nothing persisted) and a narrowed `species =` stay plain errors
- [x] `R/lnk_compare_mapping_code.R`: raise it with the same message. `lnk_compare_run.R:200` and `wsg_vignette_data.R:107` are unaffected, since the class inherits `error`
- [x] `data-raw/study_area_compare.R` (which reaches it through `wsg_compare.R:94`): report that class as `NOTE: <n> group(s) with no species the reference models skipped: <WSG> (<species>)`, as the paused skip; other errors unchanged; still `stop()` when no group was compared and none skipped this way

## Phase 4: Runs refuse before spend when they leave out a group their recompute reads (#522; decision 1)

- [x] Measure before changing: for focal sets FINA, PARS+BULK and #527's 17 groups, the groups the outlet closure gives, the groups the transitive line rule adds, and the seconds it takes; write to `findings.md`. **Ceiling, set now:** if the transitive set for any of the three exceeds 40 groups, closure mode adds one level only and the driver writes the override reason for the added groups' recompute itself, or, if one level does not pass either, the closure-mode half becomes its own issue naming move 19 (the umbrella's split rule) and this PR carries the exact-list check alone
- [x] Tests: the check names a missing line-rule group and passes when the schema already holds it (`test-lnk_wsg_downstream_check.R`); the driver's lib refuses, passes, and honours a non-blank reason (`test-study_area_lines.R`); each shown to fail on a mutant (3 of 78, 3 of 15)
- [x] The pre-spend check (decision 1): `.lnk_wsg_run_unread()`, `data-raw/study_area_lines_check.R`, `lines_check` in `data-raw/study_area_lines.sh`, in both bucket modes and under `--preflight-only`; called per group (4 s for #527's 14). Live: #527's 14 refused into an empty schema naming 37 groups, passed into `fresh_default`. Was: the exact-list check (decision (a)): mirror the guard: line-rule groups intersected with the modelled groups, less every host's list, less the groups the schema already holds (`.lnk_wsg_unheld()`, `lnk_wsg_downstream_check.R:570-573`), so an exact re-run into a populated schema (move 17's) passes. Before any spend and under `--preflight-only` (`study_area_run.sh:1731`): start `recompute_deps.R` before the buckets resolve and wait for it before the spin (`:1909-1925`, `:1972`), walking its `line` rows transitively, or call `.lnk_wsg_line_deps()` per group, whichever the measurement says is cheaper. Refuse naming the missing groups unless `LNK_GUARD_DOWNSTREAM_NOTE` is set
- [x] (split to #546 by decision 1) Closure mode (decision (a)): in `study_area_wsgs.R`, or an opt-in argument to `lnk_wsg_resolve()`, never its default (`study_area_buckets.R:303` and `habitat_variants_build.R:736` call closure mode); the decisions block names the groups the line rule added
- [x] Named as deferred in the PR (and in #546): the variants base checks each group in error mode before modelling it (`habitat_variants_build.R:771`), and groups whose lines depend on each other pass in no order, so #522's variants case is not fixed here; per-host closures overlap more, and a shared group is modelled twice (closure mode only warns)
- [x] (not needed: nothing `wsg_run_one.R` reaches calls it; the new data-raw files sit outside `PRETEST_LINK_PATHS`) `data-raw/pretest_inputs.csv`: change `R/lnk_wsg_deps.R`'s row from `none` if code `wsg_run_one.R` reaches now calls it (`test-pretest.R:44`)
- [x] RUNBOOK §8c and §8d (around the "not a correctness lever" sentence) and the driver comment at `study_area_run.sh:1767-1768`: since 0.93.0 the closure decides whether the recompute's post-condition passes

## Phase 5: Runs drop their working schemas; a lister names the rest (#525; decision 2)

- [x] (the grep over every naming site is replaced by a pattern test of the names link makes, and a live test) Tests: `lnk_pipeline_run()` stamps a comment on its working schema (link version, UTC time, `run_uid` or run label); `lnk_working_schemas()` lists link-made schemas with size, age and maker, NA for unstamped ones; a test greps the package's and scripts' schema-name sites and fails on a pattern the lister lacks (live parts skip without a database)
- [x] New `R/lnk_working_schemas.R`: `lnk_working_schemas(conn)` lists schemas matching the patterns the grep finds (`working_*`, `zz_test*`, `zz_lnk_*`, `lnk_test_*`, `test465*`, `test270*`, `score<n>_*`, `fresh_<n>_*` and the variants `--working-prefix`), never a persist schema a config names; size from the catalogue; maker and age from the stamp, or for a scratch persist schema from its own `log` table (`run_uid`, `date_start`); exported, with an example guarded on a connection
- [x] Stamp in `R/lnk_pipeline_run.R` after setup (`:226`), which has `run_uid` and `run_label` (`:153-155`); `lnk_pipeline_setup()` has neither and stays unchanged
- [x] Decision (a): the drop happens after the run's log row closes, so a failed drop (a lock, a timeout) cannot leave a persisted group's row open for coverage to read as failed: `wsg_run_one.R` keeps `cleanup_working = FALSE` and drops `working_<wsg>` itself after `lnk_pipeline_run()` returns, warning on failure, unless `LNK_KEEP_WORKING=1`; the drop's seconds print outside the "done in" clock, which the pre-run gate reads
- [x] (`exp_gradient_extra_breaks.R` builds its own working schema, so its header is unchanged) `study_area_run.sh --keep-working`: both legs (`remote_leg_cmd`, `data-raw/study_area_remote.sh:102`, tested in `tests/testthat/test-study_area_remote.R`), the decisions block, and the `--recompute-only` refusal list (`:402-405`); the three research scripts' headers
- [x] `data-raw/pretest_inputs.csv`: map `R/lnk_working_schemas.R` (`any`: `lnk_pipeline_run()` calls its stamp) (`none` only if nothing `wsg_run_one.R` reaches calls into it, else `any`)
- [x] RUNBOOK: where working schemas go, and the lister

## Phase 6: One end-to-end run proves the three, then docs and release

- [x] (KITL,TSAY,SAHD exact, SAHD under the reason: no small closure holds an RB-only or GR-only group) `study_area_run.sh --config=default --schema=fresh_531_proof` at this branch on a small closure holding a group whose line rule adds a group outside its outlet closure and an RB-only or GR-only group (picked from Phases 1 and 4): the recompute passes with no override, the compare skips the RB/GR group with its NOTE, the driver exits 0, and no `working_<wsg>` of the run is left (`lnk_working_schemas()` lists none of them)
- [x] The negative, on a list like #527's 17 groups: `--buckets-exact` refuses before spend, naming the line-rule groups left out; and `--preflight-only` does the same
- [x] Commit the run's logs under `data-raw/logs/study_area_531/`
- [x] Drop `fresh_531_proof` (and `fresh_531_repro` if Phase 1 made it)
- [x] `NEWS.md` (development heading), `CLAUDE.md` status block, RUNBOOK; `Bump: minor` in the PR body (new export). The PR says scheduled runs publish again only once the external job runs a complete list or sets the override, rather than claiming #527 fixed by the merge alone
- [x] `devtools::document()`, `devtools::test()` (7,128 passed, 0 failed), `lintr` per-file against `origin/main` (only indentation-style lints added), `devtools::check()` (0 errors, 0 warnings, 4 notes, all on main)

## Owed at the end (reported, done after merge)

- [ ] The pre-run gate runs again before the next provincial run (`R/`, `data-raw/pretest_inputs.csv` changed)
- [ ] The scheduled job whose run is #527 (outside this repo) runs a list holding its line-rule groups (the new pre-spend check names them), or keeps `LNK_GUARD_DOWNSTREAM_NOTE` (said on #527 in Phase 1)
- [ ] Each host drops its leftover working and test schemas once, read from `lnk_working_schemas()` and decided by the operator

## Validation

- [x] Tests pass (full suite 7,128 passed, 0 failed before the review fixes; touched files after)
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`): 3 rounds, ended by enumeration (`review-verdict.md`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Verification: Phase 1 reproduces the failure before Phase 2 changes it; each new guard is shown to fail with its fix reverted; Phase 6's end-to-end run on a scratch schema is the acceptance for all three issues, and its logs are committed.
