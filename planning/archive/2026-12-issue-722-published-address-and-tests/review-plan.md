# Plan review: #722

Blockers raised: 2
Owner forks: 0

A read-only Plan agent reviewed the drafted plan against the issues and the code on 2026-12-30. Each finding was probed or read against the code before it was folded in.

## Findings

1. **Blocker.** `tests/testthat/test-schema_names.R` would reject the planned #715 test: its meta-test fixes each per-run name and requires a refusal, and `sn_verb` has no `CREATE FUNCTION`. **Folded.** Confirmed: the pattern has no such verb, and nothing under `R/`, `tests/` or `data-raw/` creates a function today. The verb and a refused case are a checkbox in the #715 commit.
2. **Blocker.** Waiting for the refused host's row in `T0_kept_hosts.tsv` lets a library that considers every host pass, since rows are appended one at a time with a host probe between them. **Folded.** Confirmed in `hosts_kept_report()`. Both mid-run tests wait for the finished host's `burn` row in `T0_phases.tsv`, written after `burn_cyphers` returns.
3. **Gap.** A stub leg cannot see that the driver has deferred a host: deferral only prints, and `run_legs()` captures stdout. **Folded**, with `run.sh` writing its output to a file that `run_legs()` reads back, rather than through `tee`.
4. **Acceptance.** A library that announces the deferral and does not defer passes the new waits. **Folded**: the deferred test gains the order assertion, with `b` ending after the deferral and the dispatcher after `b`'s `burn` row.
5. **Gap.** Details of the waits: where the function is defined, a deadline on `$SECONDS`, return 0 at it, a new knob in the consolidate stub, and `die` for the copy in the kill test. **Folded.**
6. **Scope.** "A consolidate with no outcome keeps its host" also rests on sleeps: if `b` ends first, "the run goes on" is never exercised. **Folded** as a fourth sleep-ordered test.
7. **Acceptance.** Pair each broken copy with the test it must fail on, require zero skips, and run the pid-kept-pending copy against its test alone. **Folded** as the table.
8. **Gap.** The #715 test needs the second line's segment (139054311), the rollback registered after the schema helper, and the schema prepended to the current search path. **Folded.** Both segments were confirmed by a `SELECT`.
9. **Acceptance.** `--dry-run` prints no URL and never runs the verify script, so it does not prove that script's address. **Folded**: the verify script's `fetch()` is called too.
10. **Gap.** The held-back case did not say what to undo if the answer changes before the pull request, or that an issue body needs approval before filing. **Folded.**
11. **Gap.** NEWS goes under a development heading with `DESCRIPTION` left alone, and the close list omitted #722. **Folded.**

Nothing found on: the places the address stands, the default-address test under `R CMD check`, how the stand-in resolves, and Phase 3.

## Files the plan names

```
R/lnk_bucket_get.R
R/lnk_bucket_log.R
R/lnk_log.R
man/lnk_bucket_get.Rd
man/lnk_bucket_log.Rd
data-raw/sync_bcfishpass_csvs.R
data-raw/sync_bcfishpass_csvs_verify.py
tests/testthat/test-lnk_bucket.R
RUNBOOK.md
NEWS.md
data-raw/logs/rearing_limits_690/proof.R
tests/testthat/test-study_area_legs.R
tests/testthat/helper-study_area_hosts.R
data-raw/study_area_legs.sh
data-raw/study_area_hosts.sh
data-raw/study_area_phases.sh
tests/testthat/test-lnk_barriers_unify.R
tests/testthat/test-schema_names.R
tests/testthat/helper-schema.R
R/lnk_barriers_unify.R
CLAUDE.md
```
