# recompute_cost_689: the provincial recompute's minutes, and the size of the views it walks

Evidence for link#689, read 2026-12-30 from the published habitat export,
`s3://fresh-bc/habitat/fwa/v1/` (private; reading it needs credentials). The verdict is in
[`research/recompute_cost.md`](../../../research/recompute_cost.md).

- `minutes.R` reads every `log_recompute` record under `provenance/recompute_id=<id>/`
  (`RUNBOOK.md` §6d) for the four `default` runs of 241 groups the export holds, and stops
  unless each run has 241 distinct finished groups. `minutes.csv` has one row per run and
  group; `minutes_summary.csv` one per run: minutes summed over groups, median, longest group,
  the most recomputes running at one moment, and the span from the first start to the last end.
- `view_rows.R` counts the rows each species' access view holds province-wide, before and after
  overrides, from the published `default` barriers (241 groups, 7,746,602 rows), with the
  view's own filter (`R/lnk_barriers_views.R`). `view_rows.csv`.

A publish replaces the parts and never deletes `provenance/`, so a run's recompute records stay
readable after its parts are gone. The barrier parts are only the newest build's: the manifest
live at the read named run `20261230_131328-1dc82bc1`.

What the numbers do not settle: a group is recomputed as soon as what it reads has landed, so
in all four runs some recomputes ran beside modelling, and the span is longer than the recompute
alone. The minutes come from hosts and builds that differ in more than the recompute code.
