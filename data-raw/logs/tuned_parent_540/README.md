# Knowledge's tuned thresholds on the parent gradient: MORR, BULK, PINE and SETN (#540)

**Question.** Does a build that reads knowledge's tuned thresholds (`default_tuned`) on each full segment's minimal-network parent's gradient, the gradient they were tuned on, change only what that gradient decides? What does it cost that the near-river distances stay each segment's own?

**Answer.** Yes: on all four groups the segments and every access column are `default_tuned`'s, and every habitat difference sits on a segment whose gradient changed or in a cluster holding one. Over the four groups together, rearing rises for most species, by 2.7 % at most (coho), and spawning moves by under 0.3 % for all but GR, KO and SK; in one group a species can move more (sockeye rearing in BULK, 40 to 47 km). The near-river distances do cost something here: reading the parent's would let in up to 175 km more steelhead rearing and 106 km more chinook rearing. The build is published beside `default` at `s3://fresh-bc/habitat/fwa/v1` (private), config `default_tuned_parent`.

## Runs

All from one clean commit, `ec033c70`, on fresh 0.62.0, on one host, one step at a time (`run.sh`, `steps.tsv`), after a reload of the primitives.

| step | config and schema | groups | run_uid | minutes |
|---|---|---|---|---:|
| `minimal` | `default_minimal_mad`, `fresh_default_minimal_mad` | the four | `20261225_192738-1dab3620` | 36 |
| `tuned` | `default_tuned`, `fresh_default_tuned` | 49: the four, the groups below them, and those the line rule adds | `20261225_200427-72714fce` | 255 |
| `parents` | `streams_parent`, built then verified (`streams_parent/`, `streams_parent_verify/`) | the four | | under 1 |
| `seed` | barrier rows from `default_tuned` into `fresh_default_tuned_parent` | 27 | | 7 |
| `parent` | `default_tuned_parent`, `fresh_default_tuned_parent` | the four | `20261226_011920-2e8703f0` | 38 |

- `study_area_verify.sql` passes for each run (`verify/`). The four pass their downstream check in both `default_tuned` and `default_tuned_parent`. The check is overridden for the four in the minimal run, by design, and for 21 line-rule groups of the `default_tuned` run.
- The driver's own logs: `data-raw/logs/study_area_run/20261225_192738_*`, `20261225_200427_*`, `20261226_011920_*`.
- The runs were launched with a written `--pretest-note` in place of the pre-run gate: they are not provincial, and a failed group costs only itself.

## Results

`proof.R` passed every check (`verdict.csv`).

| check | file | result |
|---|---|---|
| one commit, clean, the bundles' tokens, the parents' own runs | `builds.csv`, `recomputes.csv` | 12 builds, 8 recomputes |
| segments identical | `segments.csv` | BULK 42,534; MORR 28,868; PINE 46,777; SETN 81,010 |
| gradient equals the parent's | `gradient.csv` | every segment; it changed on 11,646 of 64,510 km |
| access identical, every column | `access.csv` | 0 differences |
| habitat differences explained | `habitat_classes.csv` | 3,159 on a changed gradient, 585 by connectivity, 0 unexplained |

Habitat over the four groups (`habitat.csv`, per group there). Km are of the persisted flags, so rearing includes lake connection lines.

| species | rearing, own slope | parent slope | change | spawning, own slope | parent slope | change |
|---|---:|---:|---:|---:|---:|---:|
| BT | 5,138.1 | 5,148.2 | +0.20 % | 5,585.3 | 5,569.1 | −0.29 % |
| CH | 3,417.3 | 3,464.6 | +1.38 % | 1,979.6 | 1,979.4 | −0.01 % |
| CM | | | | 2,724.8 | 2,731.7 | +0.25 % |
| CO | 4,253.7 | 4,370.3 | +2.74 % | 2,556.3 | 2,555.7 | −0.03 % |
| GR | 1,021.5 | 1,039.5 | +1.76 % | 629.9 | 623.8 | −0.98 % |
| KO | 417.0 | 417.0 | 0 | 41.4 | 44.6 | +7.71 % |
| PK | | | | 2,161.8 | 2,163.3 | +0.07 % |
| RB | 9,306.5 | 9,320.6 | +0.15 % | 5,124.7 | 5,116.9 | −0.15 % |
| SK | 823.9 | 842.0 | +2.20 % | 437.1 | 443.5 | +1.45 % |
| ST | 3,604.2 | 3,646.1 | +1.16 % | 2,097.1 | 2,094.6 | −0.12 % |

GR is in PINE only.

### The near-river distances

`default_tuned` lets a segment under the discharge minimum count where a large enough river is near, for four species and stages. That distance is measured on the full network, not the parent's. `near_river.csv` gives, over accessible segments that fail the discharge minimum and pass the gradient maximum, the km the parent's distance would let in and drop. It is an upper bound: connectivity could still drop what the pair lets in.

| species, stage | river, within | let in | dropped |
|---|---|---:|---:|
| ST rearing | 1 m³/s, 250 m | 175.0 km | 0 |
| CH rearing | 3 m³/s, 1,000 m | 105.8 km | 1.1 km |
| BT spawning | 1 m³/s, 500 m | 91.3 km | 0 |
| CO rearing | 3 m³/s, 2,000 m | 35.9 km | 0 |

#462 measured 0 km for `default`'s one pair, chinook's on through-wetland lines, by channel width on BULK, SETN, MORK and COTR (`data-raw/logs/grad_parent_463/`). So a tuning that scored these pairs on the minimal network reads up to that much more habitat than this build holds.

## The export

`publish.sh` copied the live root, exported the four groups into it, and published. `check_export.R` passed first (`publish/`): each species' rows equal the database both ways in the groups that model it, the dependency map holds the live one's pairs, and every entry of `default` has its content unchanged. Widened after the publish and run again on the same root, it compares 21 of the 28 columns (all but the seven ratios, which the export computes from them) and every column of the eight barrier parts (`export_check.csv`, `export_barriers.csv`). It fails on four altered manifests (`altered_manifests.txt`). After the publish, all 2,974 manifest entries hold their md5 in the bucket. PUBLISH uploaded `default`'s 140 segment parts again with the same bytes, so their version ids moved.

## What went wrong on the way

- **The seed's export stalled twice on a query plan.** `lnk_scenario_export()` joins the filled discharge inline, and the planner can look it up once per segment, scanning the whole discharge table each time. BBAR ran 31 min. With `enable_nestloop=off`, a wrong fix passed on a plan check that looked for the wrong thing, ZYMO hit a 10 min bound: the table's statistics predated the last group written, so 23,859 segments read as 1. `ANALYZE` and `random_page_cost=4` bring the query to about 2 s; the export runs one per species and group, 165 for these 27 groups. Only a bundle with `discharge_fill: true` can meet it.
- **`check_export.R` first refused a good export:** it compared `version_id`, which an export clears; a named vector with an unnamed one; and every species in every group.

## Limits

- Read only the cuts and gradients of `fresh_default_minimal_mad`: its access, gated habitat and mapping codes miss the barriers of the groups downstream.
- The export of `default_tuned_parent` cannot feed a one-group run: the groups below the four are not exported.
- `default` at the same address was built at `acc-v10`, this at `acc-v11`; they differ by coho in NAZR, which is not one of the four.
- One run of each build, on one host.
