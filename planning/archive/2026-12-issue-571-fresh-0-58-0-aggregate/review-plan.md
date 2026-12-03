# Plan review: Backlog move 31 (#571), batch 41 (#564)

Blockers raised: 3
Owner forks: 0

One synchronous Plan-agent review, 2026-12-03 (15:08 to about 15:18 UTC). It read the plan, the issue context, R/lnk_aggregate.R, the tests, the preflight, the gate files, data-raw/logs/fresh_pin_511/, data-raw/wsg_run_one.R, and fresh's R/ at v0.57.0 and v0.58.0. Its verdict: dropping `ref.linear_feature_id = p.ref_lfid AND` is output-neutral read from the code (both picks are the same predicate and order over the same rows of `lnk_agg_pts`; a point no segment holds gives zeros either way; a NULL-localcode segment is the same pick under both), and no other fresh 0.58.0 change reaches a link call. Each finding was probed before folding: the shared library's fresh (0.57.1), the shared `working_<wsg>` name, `LNK_KEEP_WORKING`, RUNBOOK's lack of an aggregate pick passage, and the 0.97.0 precedent were read on this machine.

## Findings and verdicts

1. Blocker: the before and after builds share one working schema, so arms read over "the before build" find it overwritten. **Folded**: the three aggregate arms run on one build, right after the before build; the build pair answers only digests and tokens.
2. Blocker: arm C cannot differ "exactly at the overlap points": below-barrier totals move elsewhere, and a zero-habitat overlap point doubles 0 to 0. **Folded**: the expected set is total columns at overlap points with an arm-A total above zero; below-barrier columns reported, not a stop.
3. Gap: arm C can be vacuous (3,531 is ADMS segment starts, not crossings). **Folded**: synthetic overlap points with habitat upstream, at least one must differ; the pre-count names fresh's crossings.csv as its source.
4. Gap: "copy" fresh_pin_511 understates the edits, and there is no aggregate harness. **Folded**: the edits are listed; a new aggregate.R with its tables and ids.
5. Gap: "(or cleanup_working = FALSE)" is wrong (wsg_run_one.R already passes it). **Folded**: deleted; `LNK_KEEP_WORKING=1` only.
6. Blocker on this host: the shared library holds fresh 0.57.1, so every `load_all()` on the branch refuses at the 0.58.0 floor. **Confirmed and folded**: every branch R command under `R_LIBS=<v0.58.0 scratch lib>`, non-interactive.
7. Acceptance: the preflight cannot refuse 0.57.0 from the branch (load_all refuses first). **Folded**: three outputs (pass on 0.58.0; load_all refusal; `version_ok` FALSE from the base worktree).
8. Acceptance: skipped tests pass silently. **Folded**: the overlap test and the `none` re-check must be shown to run.
9. Ordering: `--pick-only` must come after the last code-check fix; commit Phase 1 before building. **Folded**: moved to the end of Phase 3; a commit step closes Phase 1.
10. Assumption: the before commit was unpinned. **Folded**: `5c714fef`, the branch point.
11. Gap: dropping working schemas can hit another session's. **Folded**: check before building; drop only what this move created.
12. Gap: no RUNBOOK passage names the aggregate's own pick. **Confirmed and folded**: RUNBOOK edit limited to §8d's pin paragraph.
13. Gap: the preflight loses the reason for the floor. **Folded**: a line at :166-170.
14. Gap: the roxygen has nothing to rewrite. **Folded**: no roxygen or man/ change expected.
15. Assumption: wrong precedent version (0.96.0 is #529). **Confirmed and folded**: 0.97.0 (#511).
16. Scope: build one `bcfishpass` group too, and cap the large group's build time. **Folded** as mechanism: ADMS under `bcfishpass`; the large group under 15 min.
17. Gap: CLAUDE.md's Owed line for fresh 0.57.0 goes stale. **Folded**: superseded by this block; `scripts/update_hosts.sh` in Owed.
18. Acceptance: time the aggregate arms. **Folded**.
19. Scope: `pretest_inputs.csv` maps fresh's `inst/extdata/crossings.csv` `none` though link loads it. **Declined for this PR** (the file is unchanged between the pins, and a map edit voids every gate record): an issue drafted under Owed, filed on the owner's word.

The review listed five "owner decisions". None is a fork: the quiet-database timeout follows the umbrella's own gate decision (the pin needs the digests, so the move stops rather than merging unmeasured); editing #564's body is this repo's own issue; filing finding 19 is drafted, not filed; the extra `bcfishpass` build is mechanism; host installs are already Owed.

## Files the plan names

```
planning/active/task_plan.md
planning/active/findings.md
planning/active/progress.md
planning/backlog.md
DESCRIPTION
R/lnk_aggregate.R
tests/testthat/test-lnk_aggregate.R
R/lnk_preflight_fresh.R
tests/testthat/test-lnk_preflight_fresh.R
R/lnk_points_snap.R
R/lnk_pipeline_prepare.R
R/lnk_pipeline_load.R
R/lnk_barriers_emit.R
R/lnk_working_schemas.R
data-raw/pretest_inputs.csv
data-raw/pretest.R
data-raw/pretest_run.sh
tests/testthat/test-pretest.R
data-raw/wsg_run_one.R
data-raw/logs/fresh_pin_511/run.sh
data-raw/logs/fresh_pin_511/digest.R
data-raw/logs/fresh_pin_511/compare.R
data-raw/logs/fresh_pin_511/README.md
data-raw/logs/field_assessments_557/aggregate.R
data-raw/logs/crossings_upstream_478/parity.R
data-raw/logs/fresh_pin_564/run.sh
data-raw/logs/fresh_pin_564/digest.R
data-raw/logs/fresh_pin_564/compare.R
data-raw/logs/fresh_pin_564/aggregate.R
data-raw/logs/fresh_pin_564/README.md
research/barrier_rules.md
NEWS.md
RUNBOOK.md
CLAUDE.md
```
