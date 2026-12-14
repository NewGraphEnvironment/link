# Code-check round 2 (#584)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check-r.md: by heading. Read: "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector"; "A `function(...)` mock hides arguments the real callee no longer accepts". The remaining headings (about 190) were not read: none names a tool or shape this diff uses beyond those.
- code-check-shell.md: by heading, index lines only for `wait` with no argument, a failed `cd`, `a && b || c`, `set -u` (the evidence scripts use `wait "$pid"`, `cd ... || exit 1`, `set -uo pipefail`); full sections not read (about 110 headings not read).
- code-check-spatial.md: by heading, index line for "FWA `upstream_route_measure` misses the next segment's start" (the overlap predicate's 1 cm tolerance); full sections not read (about 120 headings not read).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped); "Documentation Staleness" under Rules that stand alone.

## Findings

- **[severity: fragile]** research/bcfishpass_comparison.md:39 — "at most 0.8 km of MORR steelhead rearing is left for that trace to explain" is not supported. The 0.8 km is the **net** total gap (`morr_st_bcfp_after.csv`, TOTAL −0.768). The same file's top ten lines alone differ by 5.6 km in absolute terms, with link **above** bcfishpass on some (360873170 +1.213 km, several +0.07 to +0.09 km) and below on others (360858622 −2.524, 360671887 −1.357). The trace describes a defect that would make link validate a cluster bcfishpass denies, which is link over-crediting, so offsetting per-line differences can hold more of it than the net shows. The net bounds nothing per line.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** RUNBOOK.md:2759-2760 — "(`linear_feature_id, id_segment, species_code` on `streams_habitat`; that and `measure, threshold, distance_max` on the near-river table)" says the near-river key includes `species_code`. It does not. fresh v0.60.1's `frs_habitat_classify()` roxygen (R/frs_habitat_classify.R:106-108) and fresh's 0.60.0 NEWS give the key as `(linear_feature_id, id_segment)` plus `measure`, `threshold`, `distance_max`. The branch's own CLAUDE.md fact ("no `species_code`") and the evidence README ("the first query grouped near-river by `species_code`, which its key does not hold") agree with fresh. The RUNBOOK sentence contradicts all three, and it is the sentence a reader rebuilding the duplicate check would copy.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** CLAUDE.md:27 and data-raw/logs/known_habitat_573/README.md:41-44 — "`contain_round` adds nothing in ... BABL, ... MORR" and "in BABL and MORR no segment of a listed species matches a known spawning range under `contain_round` that exact containment misses" have no committed producer. The exact-containment arm (`bundles/bcfp_trigger_contain`, `build_bcfp_arm.log`, `cmp_bcfp_*trigger_contain*.csv`) built BULK and ELKR only. No CSV or script in the directory measures the bcfishpass bundle's BABL or MORR segments under both range rules. For MORR CO the claim follows from the after-build's 0 km change, but not for BABL CH, CO, ST or MORR ST, where the after-build moved. The default arms (a different segmentation) found MORR CO segments that `contain_round` matches and containment misses (+2.47 km). So the claim is not obvious from the committed numbers either.
  - The same README asserts three more numbers with no file behind them: "`bcfishpass` against `default` on MORR: 9 of 11 tables differ" (README.md:30); "ELKR's 9 changed segments lie on lines holding one known `1` row and no negative row" (README.md:43-44; ELKR's known table holds 318 negative WCT rows, so this is the fact that keeps fresh's "any `1` triggers" difference out of the result); and "of which 2.7 km lies in BABR" (README.md:51). `babl_sk_*.csv` gives only the 2.707 km outside BABL's segments, not where it lies.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** NEWS.md:8 — "no build holds a duplicate on fresh 0.60.0's new keys" is wider than what was measured. Every 0.58.0 build's count in `dupkeys.csv` reads `dupkey query failed`: `bcfp_before` for all five groups, and `default_before` for BABL and MORR. The evidence README says so ("Every build at 0.60.1 counts 0 ... The 0.58.0 counts failed"). NEWS should say "no build at 0.60.1".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/lnk_habitat_gate.R:235 — "which would pin a fifth fresh internal". This branch takes the pinned internals from four to three (`.lnk_fresh_required_internal_formals()`, and the test's `expect_length(..., 3L)`), so calling `.frs_range_pred()` from fresh would pin a fourth. The count is stale as of this diff.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked and holding

- Every number in NEWS, CLAUDE.md, RUNBOOK and the evidence README was recomputed from `km_bcfp_before.csv` / `km_bcfp_after.csv`, `km_default_branch.csv` / `km_default_<arm>_<g>.csv`, `babl_sk_*.csv`, `morr_st_*.csv`, `cmp_*.csv` and the logs, and holds:
  - the BABL, MORR, ELKR and BULK rearing deltas;
  - the default arms' spawning deltas;
  - 96.64 / 97.73 / 97.76 of 97.76 km;
  - 1,169.4 / 1,175.3 / 1,176.0;
  - 10 of 55, 22 and 28 table-groups;
  - the 17 MORR segments;
  - BABL bcfishpass 70 to 73 min, default 4 to 7 min;
  - the 3.8 h and 0.75 h stall.
- The bcfishpass config comment "The known table holds no BT rows today" holds (0 BT rows), as does every trigger species' `cluster_rearing` TRUE in the bcfishpass bundle.
- The dictionary file:line references (`R/lnk_pipeline_connect.R:131`, fresh `frs_habitat.R:1442..1521`, `R/lnk_config.R:551..580`) land on their tokens.
- The `reach.md` files map to inputs other than `none` in `pretest_inputs.csv`.
- No code defect found in `.lnk_known_spawning_connect_check()`, `.lnk_habitat_gate_overlay()`, `lnk_habitat_gate()`'s `range_mode` default or `lnk_pipeline_connect()`.

index, diff and changed files read from file
