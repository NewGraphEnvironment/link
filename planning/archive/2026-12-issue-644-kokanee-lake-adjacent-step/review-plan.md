# Plan review for #644 (move 45), 2026-12-19

Blockers raised: 3
Owner forks: 0

A Plan agent read the plan against #644, #636, #616 with comments, fresh's `R/frs_habitat.R` at `origin/main` 56b8f9b7, fresh's open move 10, and link's drivers, pretest code, dictionary and configs. Each finding was probed or read before folding; all were folded into `task_plan.md`.

## Blocker

- **B1. `LNK_KEEP_WORKING=1` keeps the schema after connect, not before; and `working_<wsg>` is shared between bundles.** Probed: `data-raw/wsg_run_one.R` runs the whole `lnk_pipeline_run()` and keeps `working_<wsg>` afterwards. Folded: `build_pre_connect.R` runs the phases to classify into `zz644w_<wsg>_<bundle>` and copies the classified table.
- **B2. The statement's input is the habitat table after kokanee's rearing cluster.** Probed: `cluster_rearing` is TRUE for KO and SK in `default`'s `parameters_fresh.csv`, and `frs_habitat_connect()` runs it before the spawning check. Folded: a `trace()` on `.frs_connected_waterbody` snapshots the input on entry and stamps the step.
- **B3. `zz608_main` is not a valid Phase 4 reference.** Probed: its BABL `log` row is link 0.111.0 (98975d2b), `wsg_upstream` `{MORR}`. Folded: a before/after pair at one link commit, two scratch libraries, two persist schemas.

## Gap

- G1, part 0 (the downstream trace's insert) and the whole original statement against the parts' sum: folded into Phase 1.
- G2, part (a) is shared with SK under `default`: SK `default` added to the equivalence set and the test's FALSE branch.
- G3, a numeric target: the twice-before bound minus the rest of the build; the contingency reads it.
- G4, KOTL's share and the 11 groups: S, T, T − S against 4.8 and S / (24.7 − 4.8); the 11 under a 60 min bound; #553's same-fresh pair cited as the main evidence on the pin.
- G5, environment: host m4, `LNK_SCHEMA`, `LNK_RUN_LABEL`, the guard in warn mode with a note in every build.
- G6, `RemoteSha` is not written by `R CMD INSTALL`: `FRESH_GIT_SHA` recorded instead.
- G7, the gate input: an FWA-only query run before any build, two columns, the same for every bundle; proved with `pretest_pick(per_input = 2)`; it voids every bundle's gate record.
- G8, dictionary lines are all one off after v0.61.0; the README is rebuilt by `data-raw/dictionary_readme_build.R`; the stale `lnk_pipeline_connect.R:131` reference.
- G9, fresh's merge gate: link's suite against fresh main and the branch; the database test proved red locally; the planted-defect wording fixed.
- G10, the timing template named: `data-raw/logs/grayling_default_580/variant_timing.csv`.

## Ordering

- O1, Phase 4 cannot wait for a release the builder cannot cut: Phase 4 runs at the fix branch's head; the pin moved to a Phase 5 after the tag; the move goes waiting with the rest pushed.
- O2, the release may carry more than the fix: Phase 5 diffs v0.60.1 against the tag and re-runs the after builds if `R/` moved.

## Assumption

- A1, part (c)'s rewrite is set-equal under conditions (NULL `cluster_id` excluded, every polygon at or above the floor, one `EXISTS` per table, clustering kept): written into Phase 2.
- A2, part (a): only the union of two semi-joins is taken as exact; other shortcuts must pass the per-segment equivalence.
- A3, equivalence on the Phase 2 segment set first, then the final habitat after a whole connect.

## Scope

Files beyond #644's Touches list, all needed: `data-raw/pretest/<input>.sql`, `NEWS.md`, `planning/backlog.md` (the waiting marker), and fresh's `R/frs_habitat.R`, `tests/testthat/test-frs_habitat_connect.R`, `NEWS.md`, `DESCRIPTION`.

## Files the plan names

```
DESCRIPTION
NEWS.md
RUNBOOK.md
CLAUDE.md
planning/backlog.md
R/lnk_preflight_fresh.R
R/lnk_pipeline_run.R
R/lnk_pipeline_connect.R
tests/testthat/test-lnk_preflight_fresh.R
tests/testthat/test-dictionaries.R
tests/testthat/test-pretest.R
inst/extdata/configs/dictionary_parameters_fresh.csv
inst/extdata/configs/README.md
inst/extdata/configs/default/rules.yaml
inst/extdata/configs/default/dimensions.csv
inst/extdata/configs/default/parameters_fresh.csv
inst/extdata/configs/bcfishpass/rules.yaml
inst/extdata/configs/bcfishpass/parameters_fresh.csv
data-raw/wsg_run_one.R
data-raw/dictionary_readme_build.R
data-raw/pretest_inputs.csv
data-raw/pretest.R
data-raw/pretest_pick.R
data-raw/logs/kokanee_return_516/README.md
data-raw/logs/fresh_pin_564/run.sh
data-raw/logs/fresh_pin_564/digest.R
data-raw/logs/fresh_pin_564/compare.R
data-raw/logs/grayling_default_580/variant_timing.csv
```
