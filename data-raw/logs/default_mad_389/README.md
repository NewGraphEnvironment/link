# default_mad on five groups (link#389, link#480 batch 18)

`default_mad` (`default` with every group on `mad`, wet's discharge with the fill)
against `default` and `default_tuned`, each built for the closures of PARS, ELKR, LNIC,
BULK and MORR (19 groups) into a scratch schema on m4, 2026-12-04 to 2026-12-05.
Write-up: `research/habitat_discharge_models.md`, "`default`, `default_mad` and
`default_tuned` on five groups".

| Build | Schema | run_uid | Code |
|---|---|---|---|
| `default` | `zz480_default` | `20261204_184619-1b9957c7` | `f17f3ec0`; 69 groups (19 + 50 the line rule added); BONP re-modelled after a statement-bound stall under load |
| `default_tuned` | `zz480_default_tuned` | `20261205_031541-40457cd1` | `f17f3ec0`, nine groups re-modelled at `0c539e27` after the discharge fill stalled (below) |
| `default_mad` | `fresh_default_mad` | `20261205_105224-7f6943fc` | `0c539e27`, 95 min, clean |

fresh 0.58.0 from a scratch library. The second and third builds read the 50 line-rule
groups' barrier rows from the first through `data-raw/barriers_seed.R` (2,079,471 rows
each, the source's count), so their runs added no line-rule group.

## Files

- `km.R` → `km.csv`: accessible, spawning and rearing km per species, group and bundle
  (`lnk_rollup_wsg()`'s metrics; rearing without lake connection lines).
- `km_totals.csv`: the five groups summed per species and stage, with `mad` against
  `default` and `default_tuned` against `default_mad`.
- `control_coverage.csv`: the flow coverage report on an uncommitted copy of `default_mad`
  reading fwapg (BULK 26,099 of 26,099 lines without flow) beside the shipped bundle on wet
  (440), BULK and PARS.
- `group_minutes.csv`: the minutes each of the 19 closure groups and 50 line-rule groups took at
  the last provincial `default` run (80.3 and 173.7 in all), what seeding saves per bundle.
- `seed.csv`: the two seeds, their times and the rows they loaded.
- `coverage_default_mad.csv`: every group's log row in `fresh_default_mad`, with its flow coverage.
- `timeouts_default_tuned.txt`: the nine groups of the `default_tuned` build that passed the
  statement bound in the fill's `UPDATE`.
- `discharge_join.csv`: the discharge join before and after `0c539e27`. As one `UPDATE`, the
  fill's lateral lookups were planned per updated row and passed the 30 min statement bound
  in 9 of 19 groups of the `default_tuned` build; materialized first, the same values on BULK
  (0 of 32,472 rows differ, with and without the fill, wet and fwapg), LNIC in 6.4 s.

The run logs stay in the build worktree (`data-raw/logs/study_area_run/20261204_184619_*`,
`20261205_031541_*`, `20261205_105224_*` there) and are not committed.
