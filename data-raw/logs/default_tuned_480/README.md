# default_tuned_480: `default_tuned` from knowledge's table, against `default` (link#480)

One build on m4 (local docker fwapg, fresh 0.58.0): `default`'s base over the closure of the
groups in `data-raw/habitat_score/wsg_roles_480.csv` plus one level of the line rule
(`closure.txt`, `line_added.txt`), into `score480_default`; then two bundle variants classified on
its segmentation, `default_tuned` (knowledge's fitted rows, every group on `mad`, wet with fill)
and `default_mad` (`default`'s thresholds, every group on `mad`, wet with fill), into
`score480_default_tuned` and `score480_default_mad`.

- Base and `default_tuned`: `build_480b.log` at link `7ddccb74` (395.9 min, beside another
  modelling run on the same database). `default_mad`: `build_480_mad.log`, `--step=variants
  --only=default_mad` at `3eda2d94`. `built.csv`, `stamp_build.txt`, `variant_timing.csv`.
- Score: `habitat_variants_score.R --base=default --variants=data-raw/habitat_score/variants_480.csv
  --roles=data-raw/habitat_score/wsg_roles_480.csv --prefix=score480_` at `3eda2d94`
  (`score_480b.log`, `stamp_score.txt`): `summary.csv`, `totals.csv` (capture and cost),
  `model_*.csv` (each bundle's bands against `default`, size-adjusted; `model_skipped.csv` names
  the flags left out for `user_habitat_classification` reaches), `habitat_change.csv`.
- `km_pars_bulk.sql` → `km_pars_bulk.csv`: spawning and rearing km per species in PARS and BULK
  under the three bundles (`d_`, `m_`, `t_`).
- `trace_pars.sql` → `trace_pars.csv`: PARS's GR and BT rearing differences between `default_mad`
  and `default_tuned` against the one filled cell each should come from.

Read in `research/habitat_thresholds.md`, "What it changes" and "link's use rate beside the
table's picks". `NOTICE` lines and blank lines are stripped from the copied logs.
