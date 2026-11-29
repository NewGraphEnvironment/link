# study_area_531: study-area runs at 0.95.0 (link#531)

Evidence for backlog move 19: #527 (the recompute and the compare), #522 (closure runs and the line rule), #525 (working schemas).

## #527's recompute failures (Phase 1)

`line_deps_527.R` lists, for each of the 14 groups whose recompute exited 1, the modelled groups (`default`, 241) its downstream walk reads under the line rule (`.lnk_wsg_line_deps()`, FWA only), and those outside the 14. Output: `line_deps_527.csv`.

All 14 read 5 to 25 modelled groups, and every one has some outside the 14. The run's other 3 groups are not recorded, so at least 2 of each group's outside dependencies were not modelled in the run. Under `--buckets-exact` into a schema that does not already hold those groups' barrier rows, the 0.93.0 check (#386, #522) refuses all 14 with "group(s) on its lines holding no barrier rows". The run's job logs and schema name were asked for on #527 to confirm this.

Measured on m4's local fwapg at `78602c63`, 2026-11-29. The per-group query took 0.1 to 1.2 s.
