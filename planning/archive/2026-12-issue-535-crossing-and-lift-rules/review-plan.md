# Plan review: backlog move 23, which crossing and lift rules default adopts (#535)

Blockers raised: 2
Owner forks: 2

Reviewed 2026-11-30 by a Plan reviewer reading `task_plan.md` against #535, #341, #520 and the code at `ddcbd599`, before the baseline. It read code and files only: no R, tests or database. Each finding was checked against the code before it was folded. The two owner forks are findings 1 and 5, which changed what open decisions 1 and 2 put to the owner; neither was decided by the review.

## Findings and verdicts

1. **Blocker. The count mixed in lifts that cannot move BT access, and its "BT is marked present" assertion would stop the script.** Confirmed: `.lnk_pipeline_prep_overrides()` passes every species' rules with no presence test, `natural_barriers` holds every gradient class and falls (`R/lnk_pipeline_prepare.R`), and BT is blank in 88 of the presence copy's 246 rows. Folded: Phase 1 reports three counts (every added lift; those at a BT-blocking position; those with BT-present water above), presence is a column read through `lnk_presence()`, and open decision 1 says the eleven-group "2 lifts" counted every class.
2. **Blocker. The proof build would have overwritten this host's kept `working_<wsg>` schemas.** Confirmed: `barrier_copies_386/build.R` takes a working prefix; the plan said two builds share `working_<wsg>`. Folded: prefixes `w535b_` and `w535a_`, and the drop step names only this move's schemas, never a `working_<wsg>`.
3. **Gap. "Each position once, at its holder" could not be computed from what the driver kept.** Confirmed: `natural_barriers` carries no owner or class, and `.lnk_sql_gradient_held()` is a per-group join over `gradient_barriers_raw`. Folded: the driver writes a held-barrier table per group (held gradient rows with their class, plus the group's falls) and matches lifts to it within 1 m, as `.lnk_sql_override_held()` does at persist.
4. **Gap. The km estimator was under-specified and wrong in four ways** (defined per lift but validated per group; user-definite barriers missing; nested lifts double-counted; an ADMS-only build sees only ADMS's barriers). Accepted on reading. Folded: one definition (S_before, S_after, distinct segments, prepare's segment filters, BT-present groups), user-definite barriers collected once, validation restricted to ADMS-held rows, tolerance fixed at 1 %.
5. **Gap. Phase 3 under decision 2 (b) to (d) could not run as written.** Confirmed: `barrier_rules_341/compare.R` reads a build's persist schema and kept working `crossings`, and its rule sets are hard-coded. Folded: its own compare script, ADMS and BULK built first, the province-wide table of built crossings owed; decision 2 (c) now says an assessed crossing with neither measurement keeps the province's result.
6. **Gap. Phase 4a lacked what a cheaper model needs to run the proof.** Folded: the frozen worktree, a run-decisions block, a new `proof/diff.R`, the km comparison named, cross-boundary groups in the proof set.
7. **Assumption. The proof's expected changes were incomplete.** Accepted: a lifted BT barrier exposes the BT barriers above it, which become cuts. Folded: other species are held equal only on segments identical in both builds, and re-cut segments are listed.
8. **Assumption. `acc-v9` and `acc-v8` were hard-coded across a wait of unknown length.** Folded: the next free `acc-vN` after merging `origin/main`, retiring whatever `default` resolved to there.
9. **Gap. Steps missing for a bundle that newly declares the file.** Confirmed in `config.yaml` (two checksums per entry), `test-dictionaries.R` (the comment and the declaring loop), `NEWS.md` (no development heading), `test-lnk_vocabulary.R` (two bundles tested to refuse). Folded, with the `streams_parent` rebuild owed and the `status` row's `source` cell deliberately left.
10. **Ordering. The bcfishpass SQL was read after the owner decided on it.** Folded: read in Phase 2, with a branch if it does not say what #520 says.
11. **Ordering. The mid-build stop could strand the build.** Folded: Phase 3 ends with a park rule (commit, push, `/planning-update`, keep the scratch tables), and an over-long projection skips to Phase 3 and then parks.
12. **Ordering. A duplicate ADMS build, and a run that later commits could change.** Folded: every Phase 1 run and the "before" build load from one frozen worktree; ADMS's build is Phase 4a's "before". Not taken: building `observations_province` once for all groups, a saving that would need its own proof of equality.
13. **Assumption. Three planning numbers disagreed, and the protocol check had no failing branch.** Confirmed: one `UNKNOWN` assessment is scored 34, so 87 crossings, not 86, are scored 15 or more with a current result of `PASSABLE`; 489,660 is positions and 489,670 rows. Folded: the numbers, a stop if the document cannot be read or more than 1 % of scores disagree, and the library addition owed, not written.
14. **Scope.** All four of #341's open asks and all three of #520's are carried. Folded: width ratio named as deliberately not an option; the PR closes #341 and #520 and #341's target-shape text moves to the research file; the record table reads `species_code_recorded` and the record's source; the always-empty user-definite bucket dropped. Decision 6 (crate) comes from neither issue and is the owner's.
15. **Acceptance. Checks that could not fail.** Folded: the two identities of the lift call are no longer assertions; the threshold-99 mutation gains a threshold-1 one; "is it lifted for steelhead" (an identity) became which species are present where water opens and whether a salmon rule also lifts it; the upstream BT question reads raw records; the README-staleness and `config_hash` checks are dropped.
16. **Gap, small.** Folded: the origin placeholder is a command; the setup step's `CREATE SCHEMA IF NOT EXISTS fresh` is named.

## Checked and found right

- The four `_prep_*` helpers run after `lnk_pipeline_setup()` alone; the control table is built in `_prep_load_aux`.
- The candidate equals steelhead's own rule cell for cell, over the same barriers, records and control, so its lift set is steelhead's own observation lifts.
- A crossing rule mints no token; the rule file is in `config_hash`; retiring a token with `next` fits the reader and the append-only test; the three extending bundles inherit the file; `pretest_inputs.csv` already maps it; three test lines name `acc-v8`.

## Files the plan names

R/lnk_pipeline_prepare.R
R/lnk_barrier_overrides.R
R/lnk_barriers_unify.R
R/lnk_persist_write.R
R/lnk_lift_rules.R
R/lnk_barrier_rules.R
R/lnk_vocabulary.R
R/lnk_rollup_wsg.R
R/lnk_wsg_resolve.R
R/lnk_log.R
data-raw/logs/lift_rules_236/measure.R
data-raw/logs/lift_rules_236/prove.R
data-raw/logs/lift_rules_236/candidate_default.csv
data-raw/logs/barrier_rules_341/compare.R
data-raw/logs/barrier_copies_386/build.R
data-raw/logs/barrier_copies_386/diff.R
data-raw/regen_provenance.R
data-raw/vocabulary_version_fill.R
data-raw/logs/lift_rules_520/count.R
data-raw/logs/lift_rules_520/README.md
data-raw/logs/lift_rules_520/proof/diff.R
data-raw/logs/barrier_rules_535/province.sql
data-raw/logs/barrier_rules_535/README.md
data-raw/logs/barrier_rules_535/compare.R
inst/extdata/configs/default/parameters_barrier_lifts.csv
inst/extdata/configs/default/parameters_barrier_rules.csv
inst/extdata/configs/default/parameters_fresh.csv
inst/extdata/configs/default/config.yaml
inst/extdata/vocabulary.csv
tests/testthat/test-lnk_vocabulary.R
tests/testthat/test-lnk_log.R
tests/testthat/test-dictionaries.R
research/barrier_rules.md
RUNBOOK.md
NEWS.md
