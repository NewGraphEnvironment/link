# study_area_531: study-area runs at 0.95.0 (link#531)

Evidence for backlog move 19: #527 (the recompute and the compare), #522 (closure runs and the line rule), #525 (working schemas).

Closure mode now adds the groups one level of the line rule names (#546): `../closure_line_546/`.

## #527's recompute failures (Phase 1)

`line_deps_527.R` lists, for each of the 14 groups whose recompute exited 1, the modelled groups (`default`, 241) its downstream walk reads under the line rule (`.lnk_wsg_line_deps()`, FWA only), and those outside the 14. Output: `line_deps_527.csv`.

All 14 read 5 to 25 modelled groups, and every one has some outside the 14. The run's other 3 groups are not recorded, so at least 2 of each group's outside dependencies were not modelled in the run. Under `--buckets-exact` into a schema that does not already hold those groups' barrier rows, the 0.93.0 check (#386, #522) refuses all 14 with "group(s) on its lines holding no barrier rows". The run's job logs and schema name were asked for on #527 to confirm this.

Measured on a local fwapg at `78602c63`, 2026-11-29. The per-group query took 0.1 to 1.2 s.

## The end-to-end run (Phase 6), `proof_20261130/`

On a local fwapg at `5559ed2f` (0.98.0 merged into the branch), 2026-11-30, after reloading its primitives (`snapshot_bcfp.sh --with-bcfp-views --force`, ledger row `snapshot-20261130` in `data-raw/logs/bcfp_baselines.csv`): the vintage gate refused the run on loads 28 days old and two sources changed upstream.

- **The negative** (`negative_preflight_527.log`): `--buckets-exact --preflight-only` on #527's 14 failed groups into the empty scratch schema `fresh_531_proof` refuses before spend, naming the 37 line-rule groups the list leaves out and which run group reads each (3.7 s).
- **The run** (`run.log`, `20261130_155556_*`): `--buckets-exact --focal=KITL,TSAY,SAHD` into `fresh_531_proof`. KITL and TSAY are closed under the line rule (each reads only the other); SAHD is grayling only, and every grayling-only or rainbow-trout-only group reads 192 or more groups under the line rule applied transitively, so it ran under `LNK_GUARD_DOWNSTREAM_NOTE`. The pre-spend check named SAHD's 9 missing groups and went on under the reason. The recompute's downstream check passed for KITL and TSAY with no override and recorded the override for SAHD; 3 of 3 recomputes succeeded; the compare skipped SAHD with its `NOTE` and compared the other 2; the driver exited 0 in 15 min. Each group printed `dropped working_<wsg>`, and none of the three working schemas was left. `fresh_531_proof` was dropped afterwards.
- Local paths in these logs are written `<repo>` and `~`.
