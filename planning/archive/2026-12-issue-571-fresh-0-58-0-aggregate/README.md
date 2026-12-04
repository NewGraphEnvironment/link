## Outcome

Backlog move 31 (#571) landed #564: link pins fresh v0.58.0 (floor and `Remotes:`), and `lnk_aggregate()` drops `ref.linear_feature_id = p.ref_lfid` from its walk, because fresh 0.57.2's `frs_aggregate()` places each point on one segment by the same rule (highest start, then lowest id). `lnk_agg_pts` keeps its own resolution, which the barrier pairs read. The 0.58.0 floor is the guard, since the formals check cannot see a behaviour change; the overlap test guards fresh's placement. Learned on the way: an older fresh with the restriction dropped does not always double (where the lower overlapping segment carries another `localcode` it walks a different set), so the planned "every overlap point moves" check was restated; fresh's `crossings.csv` read is discarded by `.lnk_crossings_union()`, which settled the plan review's finding 19 without an issue; every group with the most overlap crossings held a leftover `working_<wsg>`, so BBAR was built.

## Measurement

- Overlap test with the restriction dropped on fresh 0.57.0: 0.100 km against 0.050 (red); on 0.58.0: passes.
- Arms A (old code, fresh 0.57.0) and B (this branch, fresh 0.58.0) identical over 426,821 per-point rows on one build each of ADMS, BBAR, BULK (`default`) and ADMS (`bcfishpass`); arm C (restriction dropped, 0.57.0) moves the habitat totals of 33,791 rows, all at overlap points, never below A, and below-barrier totals of 13 more.
- 54 persisted table-group digests and the output tokens identical before and after the pin.
- Suite 1723 tests, 0 failing on branch (0.58.0) and base (0.57.0); lints unchanged; pre-run gate pick with no unmapped file.
- Timing: one run each, order A, B, C, no cache control, so only "arm B no slower than arm C" holds.

## Evidence

`data-raw/logs/fresh_pin_564/` (its README has the re-run command).

## Owed

- fresh 0.58.0 at the tag into each host's shared library (this Mac holds 0.57.1; m1, any worker; `scripts/update_hosts.sh`, `--auto-install` for cloud hosts) and a re-prep, since `load_all()` refuses anything below 0.58.0.
- The full pre-run gate at move 17's launch (`R/` and the `DESCRIPTION` pin moved).

Closed by: the pull request for branch 571-backlog-move-31-fresh-0-58-0-and-lnk-agg
