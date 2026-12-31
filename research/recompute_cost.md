# What a group's recompute costs, and why

**Verified:** 2026-12-30 against link 0.127.0 (fresh pinned at v0.62.0), section by section; the
timings are dated where they stand and were not run again ·
**Issues:** #261, #409, #394, #689 (tracked on #377) · **Produced by:**
`data-raw/logs/recompute_cost_261/`, `data-raw/logs/prefilter_409/`,
`data-raw/logs/recompute_access_394/` and `data-raw/logs/recompute_cost_689/` (each README
indexes its scripts and outputs). The 2026-10 timings are on the 2026-10-23 `default` build
(`20261023_074321-24d85e8c`, 11.39 M segments).

## The answer

Until October 2026 a group's post-consolidate recompute was mostly its downstream walks; their share
since has not been measured. It makes one walk per distinct set of barriers among its present species' access views, plus three by source (all human-made
barriers, PSCIS crossings, dams). It walks no fish records: `lnk_access()` passes
`observations = NULL` and keeps the code the model wrote.

What a walk costs is set by its shape, not by how many barriers lie downstream of the group,
which was #261's hypothesis. Counted with the walk's own predicate, those correlate with the
minutes at Spearman −0.08 over 240 groups, and seven of nine groups taken apart have none. A
walk timing per group predicts the minutes at 0.982, against 0.993 between two provincial runs.

Three changes in October 2026 cut the walks: fresh reads only the features a group can reach, a
walk that is read as yes or no builds no arrays, and views holding the same rows are walked once.
Together they made the access step 5.6× (SETN) to 57× (CHWK) faster. A provincial recompute
summed 839 minutes before them. The six since summed 127 to 220, and the two of those whose
segments were counted held about half as many.

## The mechanism

`fresh::frs_network_features()` joins the group's segments to the walked feature table on
`whse_basemapping.fwa_downstream()`. Up to fresh 0.44.0 the planner drove from the feature side,
which holds every feature in the province, and probed the group's segments once per feature
through a `BitmapOr` on `blue_line_key` and `wscode_ltree <@ b.wscode_ltree`. Each walk cost:

- **the view's size**, 5.5 to 8.4 s for a view of chinook's size across the nine groups measured;
- **the view's size times the cost of probing the group's segments once**: 1.8 µs in SALR,
  10.3 µs in CHWK, up to 21 µs in LFRA. It is highest in groups that own segments of a main stem,
  such as the Fraser (`100`) and the lower Skeena (`400`), and in groups with coastal codes beside
  them. The group's code range does not predict it: SETN's range is narrow, and its walks cost
  about what CHWK's do under the same load;
- **the output pairs**, which dominate only where many features sit inside the group above many
  segments (SETN: 4.83 M pairs, a 526 MiB sort spill).

CHWK's natural walks cost 18× SALR's (546 against 30 s): each chinook walk cost 4.1× SALR's (its
probes 5.7×), and its eight natural views held 4.5× the province-wide rows of SALR's two. The
walks were 95 % of CHWK's re-run (589 of 618 s) and 61 % of SALR's (28 of 46 s).

**How many rows the views hold.** The chinook view held 7.24 M rows in that build. In the
`default` barriers published on 2026-12-30 it holds 7,243,376 (7,245,550 before overrides), as
do CM, CO, PK and SK; GR and KO hold about as many, ST and WCT 5.36 M, BT and RB 3.48 M
(`view_rows.csv`). Until 0.93.0 every group scanning a line kept its own copy of each gradient
barrier on it; one group holds each position now. Those copies were 1,864 rows on the 0.78.2
build ([`barrier_rules.md`](barrier_rules.md), "Copies of one barrier"), about 0.03 % of the
chinook view, so they were never what made a walk slow.

## What was done about it

**Read only the features the group can reach** (fresh v0.45.0, fresh#272; in link since 0.69.6).
A downstream walk given `aoi` copies the group's segments into an indexed, analyzed session table
and walks only the features on one of the group's blue lines, or on a watershed code that is an
ancestor of, or equal to, a group segment's: the two conditions `fwa_downstream()` needs. link
passes `aoi` on every downstream walk. Tried first by hand on nine groups (2026-10-27), this
returned the same features per segment in all 32 walks, and a group's walks ran 3.6× (SPAT) to
24.6× (CHWK) faster in total in eight of them; SETN, whose cost is output, gained 1.2×. Over the
2026-10-23 run's 50,352 s of job time that was an estimated 36 to 51 % saved, spread across
groups: the ten costliest held 18 % of walk time, and CHWK 1.9 % of the whole.

**Ask for yes or no where that is all that is read** (`result = "exists"`, fresh v0.47.0,
fresh#281; in link since 0.69.7). The per-species views and `pscis` are read only as "is any
feature downstream". The join still enumerates every (segment, feature) pair, so an output-bound
group gains little: SETN 1.2×. Arrays stay where an element is read: `anthropogenic` and `dams`
(`dam_dnstr_ind`), and at model time `remediations` (`remediated_dnstr_ind`). The upstream walk
over fish records, also at model time only, asks for each segment's distinct species since 0.73.0
(`result = "distinct"`).

**Walk each distinct barrier set once** (0.69.7). The species views over one barriers table often
hold the same rows: CH, CM, CO, PK and SK are one shape before overrides, and overrides rarely
reach a group. At the step before this one, walks repeating an earlier walk's segments were 58 % of
walk seconds in CHWK, LFRA and SETN, and none in SALR. `.lnk_walk_keys()` digests each view's rows
that `fwa_downstream()` could admit from the group, and tables with equal digests share a walk: 7
walks instead of 11 in those three groups. The digest query costs 0.7 to 9.2 s there and 0.16 s in
SALR, where nothing repeats.

The access step alone, seconds, mean of two runs per group in a balanced order, four for "yes or no"
(2026-10-29):

| group | fresh 0.44.0 | reachable features only | yes or no | one walk per set |
|---|---|---|---|---|
| SALR | 26.9 | 3.9 | 4.0 | 4.0 |
| CHWK | 535.0 | 21.5 | 19.6 | 9.3 |
| LFRA | 1,145.7 | 89.5 | 74.5 | 35.3 |
| SETN | 763.6 | 347.3 | 292.0 | 136.5 |

The whole recompute under the first change alone, run alternately under fresh v0.44.0 and v0.46.0,
serially, four times each (each version's fastest run, 2026-10-29):

| group | total, 0.44.0 (s) | total, 0.46.0 (s) | | walks, 0.44.0 (s) | walks, 0.46.0 (s) | |
|---|---|---|---|---|---|---|
| SALR | 42 | 23 | 1.8× | 28 | 10 | 2.9× |
| LKEL | 111 | 46 | 2.4× | 88 | 25 | 3.6× |
| LSKE | 580 | 178 | 3.3× | 518 | 117 | 4.4× |
| CHWK | 686 | 75 | 9.2× | 658 | 45 | 14.7× |
| SETN | 1,424 | 804 | 1.8× | 1,274 | 666 | 1.9× |
| all five | 2,843 | 1,126 | 2.5× | 2,566 | 863 | 3.0× |

- **Outputs did not move** at any step. Every table the recompute writes was digest-identical in
  every run; scratch models of ADMS and ELKR were identical in every persisted table at each of the
  four steps of the first table, and ADMS, NATR and ELKR in the five table kinds compared under
  fresh v0.44.0 and v0.46.0.
- **The walks are no longer nearly all of a recompute:** 41 % (SALR) to 83 % (SETN) after the first
  change, against 66 to 96 % before it.
- **A small walk got slower.** The group's own session table is built for every walk, so each PSCIS
  and dam walk cost 1.0 to 1.3 s more in SALR, LKEL and CHWK, and 3.5 to 3.9 s in SETN. fresh's own
  timing of that build, on a quiet database, is 0.07 to 0.7 s; what makes up the rest is not
  measured. One walk per set makes fewer calls.
- **Array order can differ between fresh versions.** Until 0.45.0 the walk's `ORDER BY` had no
  unique tiebreak, so features at one position came back in plan order; it ends on the feature id
  now (nine natural walks changed order between v0.44.0 and v0.46.0). link reads only a first
  element, and only from the arrays named above. No two human-made barriers shared a position on
  the 2026-10-23 build (502,233 rows), so `dam_dnstr_ind` could not move.

`lnk_access()` still copies the group's segments into a scoped table of its own before the walks
copy them again (#411); what dropping it would save is not measured.

## What the province costs

Minutes summed over the groups' recomputes, from `log_recompute`. The first four runs are
[`study_area_run.md`](study_area_run.md)'s; the last four were read from the published export
(`data-raw/logs/recompute_cost_689/`). 241 groups each.

| run | config | link | fresh | most at once | segments | minutes summed | longest group |
|---|---|---|---|---|---|---|---|
| 2026-10-17 | `default` | 0.66.0 | 0.39.0 | 4 | 11.39 M | 597 | SETN 16.2 |
| 2026-10-23 | `default` | 0.68.0 | 0.42.0 | 8 | 11.39 M | 839 | LFRA 22.8 |
| 2026-11-02 | `default_minimal` | 0.78.1 | 0.52.0 | 8 | 4.99 M | 126.8 | HOMA 5.0 |
| 2026-11-03 | `default` | 0.78.2 | 0.52.0 | 8 | 5.55 M | 156.2 | SETN 5.5 |
| 2026-11-14 | `default` | 0.82.0 | 0.52.0 | 8 | not recorded | 128.5 | SETN 5.1 |
| 2026-12-09 | `default` | 0.107.1 | 0.58.0 | 8 | not recorded | 181.2 | SETN 8.1 |
| 2026-12-25 | `default` | 0.115.3 | 0.62.0 | 8 | not recorded | 166.0 | SETN 9.4 |
| 2026-12-30 | `default` | 0.127.0 | 0.62.0 | 8 | not recorded | 219.7 | SETN 7.3 |

No single change can be credited with the fall from 839, and the rise since is not explained:

- `default`'s segments halved between the second run and the fourth, because streams break in
  fewer places since 0.69.0 and 0.69.2.
- The first two runs differ in width, and a wider pool sums more minutes for the same work,
  because the database is shared.
- The first four ran on the dispatcher, a different machine from November on, and the last four
  on a cloud host.
- Since 0.68.6 a group is recomputed once what it reads has landed, so many recomputes ran beside
  modelling.
- The species modelled changed: `default` left out RB and KO from 0.76.0, took RB back in 0.91.0
  and KO in 0.109.0, and each present species is one more view to read, and to walk where its rows
  differ from the others'.
