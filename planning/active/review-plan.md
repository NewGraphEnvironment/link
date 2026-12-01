# Plan review for #551 (move 27, batch 36: #546), 2026-12-01

Blockers raised: 0
Owner forks: 1

A synchronous Plan review of the drafted plan against #551, #546 and the code at d1972cf9. It found 13 findings: 0 Blockers, 1 Assumption, 1 Acceptance, 8 Gaps, 1 Scope, 1 Ordering and 1 list of assumptions. Each finding was probed or read against the code before it was folded in. All 13 are folded into `task_plan.md`.

The core claim holds. One level of the line rule over the whole closure makes every closure group's post-condition pass. Dams are read only on the group's own drainage path, which lies inside the closure (`R/lnk_wsg_downstream_check.R:548-553, 583`). No group lacks FWA streams on this Mac.

## Findings and verdicts

1. **Assumption: the proof would drop other work's `working_*` schemas.** Probed: this Mac holds 124 `working_*` schemas. `wsg_run_one.R:248-262` drops `working_<wsg>` unconditionally, and FINA's closure ∪ added touches at least nine of them. Folded: the proof's focal set must touch no existing `working_<wsg>`, or the owner is asked first.
2. **Acceptance: the proof commands as drafted did not run.** The `--preflight-only` command had no `--focal=`, and the run had no `--pretest-note`. Read: `study_area_run.sh:1747-1762` and the `PRETEST_NOTE` handling. Folded: `--focal=` on every command, `--pretest-note` on the run, the control as a no-spend `--preflight-only` at `origin/main`, explicit assertions, and time estimated before the run.
3. **Gap: a blanket override would hide real failures of the added groups.** Read: `wsg_recompute_one.R` passes the note as `override=`, and the check returns `override` for any refusal. Folded: added groups get a narrow check that errors when a refusal names a run group and overrides only for groups outside the run, the same rule as `.lnk_wsg_run_unread()`.
4. **Gap: a notes write before the finish breaks the log row's three states.** Probed: `.lnk_log_recompute_finish()` takes no notes (`R/lnk_log.R:1629`). Folded: it gains `notes =`, written in the same `UPDATE` as `date_end`. `R/lnk_log.R` joins the touched files.
5. **Gap: the `--line-added` CLI could not feed the driver, and `study_area_wsgs.R` ignores `LNK_SCHEMA`.** Folded: the mode takes per-host closures and prints TSV rows (`wsg`, `added_by`, `host_index`). It sets the schema from `LNK_SCHEMA`, and the driver passes it.
6. **Gap: other callers of `recompute_one`.** `recompute_parity.sh` and `recompute_sweep.sh` `eval` a copy of `recompute_one` under `set -u`. The early scheduler runs it in a background subshell. `--recompute-only --wsgs=` and the finish hints also call it. Folded: the variables are read with defaults and exported before the scheduler starts, both `--recompute-only` forms read the file, and the hints are updated.
7. **Gap: "unchecked" was not visible where outputs are read.** Folded: groups are named unchecked by their recorded status, `study_area_verify.sql` gains a NOTE, and added groups are left out of the compare.
8. **Scope: the variants base's check is the owner's to decide.** #551's body reserves it for the gate, and one level over the focal groups is enough there. Folded: it moved to `## Open decisions` as item 2 (the owner fork counted above). The recommendation is warn mode with one level over the focal groups; the focal re-settle's error mode is kept.
9. **Gap (load): giving each added group to the first host that named it loads the dispatcher.** Folded: the group goes to the host with the fewest groups among those whose closures name it. Confirmed sound for consolidate, coverage and the early scheduler. `run_wsgs.tsv` keeps its header.
10. **Gap: the tests could not be written as described.** `.lnk_wsg_line_deps()` hard-codes the FWA table, and `test-study_area_lines.R:61` asserts the exact `Rscript` arguments. Folded: the line-rule lookup is made injectable and the assertion updated. `.lnk_wsg_run_unread()` does not run the check on added groups at all.
11. **Ordering.** Folded: code is committed before the proof, docs come after the proof, and the member check and owner's answers come before tests.
12. **Assumptions to state.** Folded under "Decided at the gate": every modelled group persists a barrier row, `wsg_run_one.R` skips with `paused = TRUE`, and the `fwa_absent` fold applies on partial databases.
13. **Docs the plan missed.** Folded: the `study_area_run.sh` header, help and bucket comment, `research/study_area_run.md` lines 20 and 34, RUNBOOK near line 2362, `data-raw/logs/study_area_531/README.md`, and the `READERS_PATHS` owed note.

## Files the plan names

```
R/lnk_wsg_downstream_check.R
R/lnk_wsg_deps.R
R/lnk_wsg_resolve.R
R/lnk_log.R
R/lnk_downstream.R
data-raw/study_area_wsgs.R
data-raw/study_area_run.sh
data-raw/study_area_finish.sh
data-raw/study_area_recompute.sh
data-raw/study_area_lines.sh
data-raw/study_area_lines_check.R
data-raw/study_area_verify.sql
data-raw/wsg_recompute_one.R
data-raw/wsg_run_one.R
data-raw/recompute_parity.sh
data-raw/recompute_sweep.sh
data-raw/recompute_readers.R
data-raw/habitat_variants_build.R
data-raw/logs/study_area_531/closure_line_rule.csv
data-raw/logs/study_area_531/README.md
data-raw/logs/closure_line_546/README.md
tests/testthat/test-lnk_wsg_downstream_check.R
tests/testthat/test-study_area_lines.R
tests/testthat/test-study_area_recompute.R
tests/testthat/test-study_area_finish.R
RUNBOOK.md
research/study_area_run.md
NEWS.md
```
