# cutthroat_limit_717: westslope cutthroat rearing's upper flow, opened (link#717)

`default`'s WCT `rear_mad_max` 40 → 9999 (open), on the owner's answer (2026-12-31 UTC), and with
it `default_tuned`'s, which the fill script takes from `default`. Read in
`research/habitat_baselines.md`. No model was built.

- `config_check.R` → `config_before.csv`, `config_after.csv`: every shipped bundle verifies clean
  and keeps its output tokens; `config_hash` moves in the ten bundles that hash `default`'s files
  and in no other. Before is `origin/main` at 0.128.0.
- `above_limit.R` → `above_limit.csv`, `above_limit.log`: accessible line above 40 m³/s by group
  and river, and how much of it is not WCT rearing. Read-only. It reads:
  - `fresh_default_tuned`, for the 14 cutthroat groups it holds, built 2026-12-29 in one run
    (link 0.120.0) at the 40 m³/s limit: 1,844.8 km accessible, 948.6 drawn
    (nearly all lake and reservoir lines, whose rule reads no flow), 896.2 not;
  - `fresh_default` (2026-11-03, link 0.78.2) for SHUL and USHU, which no `default_tuned` build
    holds: 144.5 km outside lakes and reservoirs, an upper bound;
  - flow from wet's annual pick, built 2026-10-24 (wet `b4bbc50`), a line's own value: a main-stem line with none, which
    `default_tuned` fills along the network, is not counted.
- `data-raw/thresholds_knowledge_fill.R`, run for `default_tuned` and (with
  `--underpowered=WCT_rear`) for `default_tuned_review`: one cell of the first moved, none of the
  second. `test-thresholds_knowledge_fill.R` reproduces both files from the published table.
