# Code-check round 1: #584 branch diff against origin/main (a3e0b879)

## Checklist read

- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check-r.md: by heading. Read: "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "A `function(...)` mock hides arguments the real callee no longer accepts"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "Two repos pinning the same remote at different tags is an unsolvable install" (index line, checked against wet/crate/gq, none pins fresh). About 150 headings not read (no tool or shape in the diff they name).
- code-check-shell.md: by heading. Read: "`mktemp` template needs enough X's, and a failed `mktemp` leaves an empty var"; "A failed `cd` lets every later command run in the directory you were already in"; "Two bash 3.2 traps under `set -u`"; "`wait` with no argument waits for every background job in the shell". About 90 headings not read.
- code-check-spatial.md: by heading. None read (no spatial tool in the diff); about 115 not read.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped); "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1" (index line, for `apply_habitat_overlay: no` and the species lists). Other standalone, security and spreadsheet headings not read.

Verified against the fresh source checkout at v0.60.1 (`6e016767`): `.frs_range_pred()` (R/utils.R:1857) is text-identical to `.lnk_range_pred()`; `frs_habitat_overlay()` uses it in its bridge join; `frs_habitat_connect()` reads `known_upstream = NULL` as "every trigger species", `character(0)` as none, intersects `known_species` with `species` and `cluster_rearing`, and `.frs_run_connectivity` is now a wrapper of it with `known = NULL`. The dictionary `consumed_by` line references (fresh R/frs_habitat.R:1442–1521, R/lnk_pipeline_connect.R:131, R/lnk_config.R:551–580) each resolve to a line naming their token.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** data-raw/logs/known_habitat_573/README.md:4-6 — The record says "Every build of one bundle read the same downstream barrier and override rows, copied by SQL from this host's persisted builds (`seed.R`)". The `bcfishpass` builds did not. `build_before.log` shows `zz584_bcfp_before` seeded 37 groups and then **built BULK itself** at main / fresh 0.58.0, as `zz584_bcfp_after` did at the branch. `zz584_bcfp_keysabsent` built only MORR and BABL, and its seed line lists BULK among the 9 groups copied from the persisted `fresh` schema. MORR's walk reads BULK's barrier rows (BULK is in its line-rule deps), so the before/keysabsent MORR comparison read different downstream BULK rows. Separately, `build_bcfp_arm.log` (the `bcfp_trigger_contain` arm) shows no seed line, so build.sh ran with source `-`, and no committed script seeds `zz584_bcfp_arm`. Its downstream inputs are unrecorded. The recorded numbers still stand: the comparisons came out identical where the README says so. But the provenance sentence is wrong, and the arm's inputs cannot be reproduced from the scripts. Either correct the sentence (bcfishpass before/after built BULK; keysabsent read it from `fresh`) and record how `zz584_bcfp_arm` was seeded, or say it was not.
  - **Rule:** none

No defect found in the R code, the tests, DESCRIPTION, the bundle config or pretest_inputs.csv. Checked:
- the gate's predicate is fresh's, text for text;
- the default `range_mode` is forced before `overlay` is used;
- every gate caller (lnk_pipeline_run, wsg_recompute_one.R, habitat_variants_build.R twice) passes `.lnk_habitat_gate_overlay()`, which carries the attribute;
- the trigger's `upstream` NULL / `character(0)` semantics match fresh;
- the `known` table exists in the working schema whenever the bundle declares the file, because prepare writes it independently of `apply_habitat_overlay`;
- the preflight lists match fresh 0.60.1's formals;
- no sibling package pins fresh;
- withr is in Suggests;
- `local_mocked_bindings(.package = "fresh")` was already used on main.
