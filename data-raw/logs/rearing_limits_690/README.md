# No upper flow limit on chinook, coho and steelhead rearing in the tuned bundles (#690)

**Question.** `default_tuned` and `default_tuned_parent` stopped chinook, coho and steelhead rearing at a mean annual discharge of 100, 40 and 60 m³/s. No fish record set those limits and the published rules carry none. What does opening them change, and does it change anything else?

**Answer.** It adds 981.4 km of rearing over the three species in the Morice, Bulkley and Seton groups, all of it on stretches above an old limit: the Bulkley River for all three species, the lower Morice River for coho and steelhead, and, which the issue did not name, the Fraser River and the lower Bridge River in Seton. No rearing is lost, and no segment, slope, access code or barrier moves, nor any other species or stage. One steelhead mapping code in SETN follows its rearing. The four groups are rebuilt under both bundles, `default_tuned_parent` is published in place of the last build, and the knowledge repository's grades are the same row for row.

## Runs

From one clean commit, `5c875557`, on fresh 0.62.0, on one host, one step at a time (`run.sh`, `steps.tsv`), with the same inputs as the builds they replace.

| step | config and schema | run_uid | minutes |
|---|---|---|---:|
| `minimal` | `default_minimal_mad`, `fresh_default_minimal_mad` | `20261228_154223-0021340e` | 33 |
| `tuned` | `default_tuned`, `fresh_default_tuned` | `20261228_161529-6b3d0e47` | 39 |
| `parents` | `streams_parent`, built then verified (`streams_parent/`, `streams_parent_verify/`) | | under 1 |
| `parent` | `default_tuned_parent`, `fresh_default_tuned_parent` | `20261228_165453-72817119` | 38 |

- Each run is MORR, BULK, PINE and SETN alone. No threshold reaches a barrier or an access code, so the barrier rows the schemas already held for the groups below them stand. The habitat the other 45 groups hold in `fresh_default_tuned` is still at the old limits.
- `study_area_verify.sql` passes for each run (`verify/`), and no downstream check was overridden in the two tuned runs. In the minimal run it is, by design: only that network's cuts and slopes are read.
- The driver's logs: `data-raw/logs/study_area_run/20261228_154223_*`, `20261228_161529_*`, `20261228_165453_*`. They name 20 groups outside the `default_tuned` run that read a rebuilt group's barriers (SETN's for 16); those barriers are the same rows as before.
- The runs were launched with a written `--pretest-note` in place of the pre-run gate: they are not provincial.

## What moved

`proof.R` compares each new build with a copy of the one it replaces, row by row, by stream and measures. It passes for both bundles (`default_tuned/`, 16 checks; `default_tuned_parent/`, 15). PINE, where none of the three species is modelled, is the control. Three altered copies each fail their own check (`altered/`): a gain moved to a small stream, a segment of rearing lost, and a flag flipped in PINE.

Rearing over the four groups under `default_tuned_parent` (`habitat.csv`; `default_tuned` gains the same km to 0.01):

| species | before | after | gained |
|---|---:|---:|---:|
| chinook | 3,464.6 | 3,719.9 | 255.4 |
| coho | 4,370.3 | 4,734.7 | 364.4 |
| steelhead | 3,646.1 | 4,007.7 | 361.6 |

Where the gain lies (`gains.csv`), in km:

| group | river | m³/s | chinook | coho | steelhead |
|---|---|---|---:|---:|---:|
| BULK | Bulkley River | 112 to 188 | 164.8 | 164.8 | 164.8 |
| MORR, BULK | Morice River | 67 to 98 | | 91.7 | 91.8 |
| SETN | Fraser River | 1,530 to 1,697 | 65.4 | 65.4 | 65.4 |
| SETN | Bridge River | 42 to 103 | 25.1 | 42.5 | 39.6 |

Chinook gains nothing on the Morice, which is below its old limit there. Of the km above an old limit, 10.8 are still not drawn, nearly all of them coho on the Bridge that coho cannot reach (`not_drawn.csv`).

**What the added km do not say.** Rearing drawn on a large river is the whole channel line. The chinook records there come from river margins (the knowledge repository's `research/chinook_stream_size.md`), and the coho and steelhead records there have not been studied yet. The Bridge River is this large only by its modelled natural flow: most of its km here lie below Terzaghi Dam, where the flow the fish meet is not the natural one.

## The export and the grades

- `publish.sh` replaced `default_tuned_parent` in the live export. `check_export.R` passed first (`publish/`): the export holds the builds and recomputes the proof read, by id, its rows equal the database's both ways, and no other config's entry changed. After it, all 3,022 entries of the manifest hold their md5 in the bucket.
- The grading script refuses a schema whose logs hold two runs, so it read `grade_views.sql`'s views of the new run. All 902,391 grade rows equal the last set's. In the key table chinook, coho and steelhead rearing now read as the published rule drawn whole, and the other eleven keys read as before, but for the run they name.

## The review set and its tiles

Both were made at `5af9efbb`, after the grades, and published in place of the last ones.

- **The review set** (`review_set/`): `review_set_proof.R` passes its 23 checks. The set has the same 1,711,228 rows on 199,189 segments, and only `habitat_tuned` and what the keys say of their rule moved, for chinook, coho and steelhead rearing, by the km above.
- **The tiles** (`review_tiles/`): the proof of `data-raw/logs/review_tiles_694/` passes its 18 checks against that set, and fails on a copy of the set with three values changed (`altered.log`). Their `keys.json` carries a fourth limit: rearing drawn on a large river is the whole channel line.
- Each file was read back as sent, and an unsigned request for it is refused.

## Files

`config_hashes.tsv`: the bundles' hashes before and after; only the three tuned bundles moved. `proof.R` takes about a minute a bundle. In `losses.csv` a lost segment is written with the nearest gain and the distance to it; it has no rows here. `review_set_proof.R`: the review set made from this build, against the one it replaces.
