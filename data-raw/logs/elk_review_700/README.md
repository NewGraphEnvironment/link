# The Elk River in the habitat review groups, with westslope cutthroat's tuned rule drawn (#700)

**Question.** The review map shows tuned habitat beside `default` in four watershed groups, none of which models westslope cutthroat (WCT). What does cutthroat's tuned rearing rule draw where they live, and can the map show it without any other config taking a rule that rests on too few groups?

**Answer.** In the Elk River group (ELKR) the rule draws 2,514.9 km of rearing against `default`'s 2,049.3. Both draw 1,935.6; the rule alone draws 579.3 and `default` alone 113.7. The rule lives in a bundle of its own, `default_tuned_review`, which only the map reads. Against `default_tuned_parent`, built from the same inputs, it changes nothing but WCT rearing and the mapping code that follows it: +630.2 km, none lost. The five groups are exported, graded and published as one review set with its map tiles.

## Runs

From one clean commit, `ca2a9ba1`, on fresh 0.62.0, on one host, one step at a time (`run.sh`, `steps.tsv`).

| step | config and schema | groups | run_uid | minutes |
|---|---|---|---|---:|
| `tuned` | `default_tuned`, `fresh_default_tuned` | ELKR, the 11 groups its walk reads and the 3 those read | `20261229_051003-66232425` | 73 |
| `minimal` | `default_minimal_mad`, `fresh_default_minimal_mad` | ELKR | `20261229_062341-2f13658b` | 10 |
| `parents` | `streams_parent`, built then verified | ELKR | | under 1 |
| `parent` | `default_tuned_parent`, `fresh_default_tuned_parent` | ELKR | `20261229_063930-252824ae` | 11 |
| `review` | `default_tuned_review`, `fresh_default_tuned_review` | BULK, ELKR, MORR, PINE, SETN | `20261229_065028-3e7a75b1` | 44 |

- **The network is the published `default`'s:** `cuts.R` holds ELKR's 38,402 segments and their access to the export before anything else is built (`cuts.csv`), since the two sides of the map must be cut alike.
- **One input had a newer version at its source.** The fish observations were published again while `tuned` ran, and the input check refused the next step (`minimal_refused.log`). The rest ran under a written `--preflight-note`, on the version `default` and `tuned` had read. Nothing was loaded again.
- `steps.tsv` holds two refused starts, that one and a first `tuned` that stopped in the pre-flight. Neither built anything.
- `study_area_verify.sql` passes for each run (`verify/`). In the minimal run the downstream check is overridden by design: only its cuts and slopes are read.
- Three groups outside the `tuned` run read barriers it rebuilt: FRCN, OKAN and SIML. The driver named them and did not recompute them, because they were built at another version (`20261229_051003_outside_readers.tsv`), so their access in `fresh_default_tuned` is from before this run.
- The runs were launched with a written `--pretest-note` in place of the pre-run gate: they are not provincial. The driver's logs: `data-raw/logs/study_area_run/20261229_051003_*`, `_062341_*`, `_063930_*`, `_065028_*`.

## What the rule draws

WCT in ELKR, in km (`review/wct_km.csv`):

| | `default` | `default_tuned_parent` | `default_tuned_review` |
|---|---:|---:|---:|
| accessible | 3,760.3 | 3,760.3 | 3,760.3 |
| rearing | 2,049.3 | 1,884.7 | 2,514.9 |
| spawning | 1,596.0 | 1,348.1 | 1,348.1 |

Where the 630.2 km over `default_tuned_parent` lie (`review/wct_gains.csv`):

- **530.8 km pass the new limits and not the old.** 74.3 of them are the Elk River itself, at 45 to 56 m³/s, above the old limit of 40; `default`, which sizes by width, draws that stretch already. The other 456.5 are slopes over 8.49 %: 150.0 up to 10 %, 253.9 at 10 to 15 %, 47.8 at 15 to 20 % and 4.8 above 20 %.
- **99.4 km a rule admitted under the old limits too, or are known habitat,** and are drawn now because they join a stretch the new limits admit.

Little is drawn above 20 % though the rule allows 25 %: the access model treats a steeper stretch as a barrier to the species.

**Spawning has no tuned rule,** and the two sides still differ: `default` alone draws 269.4 km and the tuned side alone 21.5 (`review/wct_spawning.csv`). Both use `default`'s limits, one read by flow and the other by width, and 263.1 of the 269.4 km are streams under the minimum flow.

**What this does not say.** The rule rests on six groups, too few to trust, and its grades are withheld because its curve predicts no better than no rule does. Drawing it is for looking, not adopting.

## The proofs

`proof.R` compares two builds row by row, by stream and measures.

- **`--compare=review`** (`review/`, 18 checks): `default_tuned_review` against `default_tuned_parent`. MORR, BULK, PINE and SETN are the control and equal in every segment, access code, barrier, flag and mapping code. In ELKR only WCT rearing and its mapping code differ.
- **`--compare=parent`** (`parent/`, 13 checks): ELKR's `default_tuned_parent` against `default_tuned`, #540's checks for a fifth group. Segments and access are equal, 11,455 segments read another gradient than their own, and spawning differs only on those, sockeye and kokanee aside. Rearing moves by +1.1 km (bull trout), +19.7 (WCT) and −5.8 (rainbow trout).
- **Five altered copies each fail their own check** (`altered/`): a WCT gain moved to a stream line outside the limits, one moved to a segment within them whose line type or waterbody no rule takes, a bull trout flag flipped in ELKR and one in PINE, and bull trout spawning flipped on an unchanged gradient.
- **The first run failed a check, and the check was wrong** (`altered/first_run.csv`). Six gained segments, short stream lines in wetlands of 2.3 to 6.4 ha, are under the tuned minimum flow. The bundle's wetland rule takes no slope or flow limit: the control build draws 124 such lines. The check had named the lake rule alone. It now tests each gain against every rearing rule, as fresh compiles it, and against the known-habitat table. Three gains (1.07 km, on one line of a type no rule reads) are drawn as known habitat, joined by the new rule.

## The export and the grades

- `publish.sh` added `default_tuned_review` to the live export. `check_export.R` passed first (`publish/`): its rows equal the database's both ways, the four groups' equal the published `default_tuned_parent`'s, and no other config's entry changed. After it, all 3,110 entries of the manifest hold their md5 in the bucket.
- The knowledge repository graded the build with its published curves. All 902,391 rows of the four groups are the last set's. ELKR adds bull trout rearing and spawning, grayling rearing (every segment `not_accessible`) and WCT rearing (every segment `withheld`).

## The review set and its tiles

Made after the grades, at `5e98708b`, and published in place of the last ones.

- **The review set** (`review_set/`): 1,941,640 rows on 237,591 segments, 77.0 MB. `review_set_proof.R` passes its 26 checks. The four groups' 1,711,228 rows are the replaced set's in every column.
- **The tiles** (`tiles/`): 237,591 segments, 78.1 MB. The proof of `data-raw/logs/review_tiles_694/` passes its 18 checks, and fails on a copy of the set with three values changed. `tiles_screens.R` opened the published file on the Elk River, five screens on four keys, and every segment it read equals the set's (`tiles/screens.csv`).
- Each file was read back as sent, and an unsigned request for it is refused.

## Files

`cuts.R`, `run.sh`, `proof.R`, `check_export.R`, `publish.sh`, `review_set_proof.R`, `tiles.sh` and `tiles_screens.R` each say how they are run. `review_set/elk.csv` has the Elk's km under both configs for every species and stage with a key; the group also models rainbow trout and kokanee, which have none. `parent/habitat_classes.csv` counts, and does not judge, rearing that moved on an unchanged gradient.
