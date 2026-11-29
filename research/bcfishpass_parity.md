# Parity with bcfishpass

**Verified:** 2026-11-29 (the table, its 50 pairs and the 48/50 count re-read against `parity_annotated.csv` of the 2026-11-02 run, and the run commands against `study_area_run.sh`, `parity_crosssection.R` and `study_area_verify.sql`; the scores, the per-crossing figures and the per-move figures are as measured on 2026-11-02, 2026-11-17, 2026-10-23 and 2026-10-20 and were not re-run) · **Issues:** #440, #478, #361, #362, #349, #277, #130 · **Produced by:** `data-raw/parity_crosssection.R`, `data-raw/logs/parity_0.78.0/moves.R`, `data-raw/crossings_parity.R`, log prefixes `data-raw/logs/parity_0.78.0/`, `data-raw/logs/crossings_upstream_478/` · **Run:** `20261102_083253-52f261f8`, link 0.78.0 (`34c4c598`), fresh 0.52.0

How closely link's `bcfishpass` config reproduces bcfishpass's own output, in km of accessible, spawning and rearing stream per group and species. This file is the current record: a parity run revises it in place, and the dated records at the end are its history. The table is the score at 0.78.0; the tree has moved since (0.95.1), so a re-score is owed before the table is read as today's (see "Re-scoring").

## Where parity stands

**48 of 50 pairs within tolerance** on ADMS, BULK, BABL and ELKR (accessible within 1 %,
spawning and rearing within 5 %). The two pairs over are BULK SK spawning (+10.99 %) and rearing
(+7.39 %), parked under #130 (SK upstream spawning over-credits multi-lake drainages; carried on from
fresh#190). Accessible km sits within 0.11 % on all 17 pairs.

Each cell is link km / bcfishpass km, link's difference, and in brackets the change in link's
km since the v0.68.0 build of 2026-10-23 where it is 0.1 km or more. Rearing leaves lake connection lines out on both sides.

| Group | Species | Accessible | Spawning | Rearing |
|---|---|---|---|---|
| ADMS | BT | 1230.3 / 1230.3, -0.01 % (-0.1) | 362.5 / 361.7, +0.22 % (-4.5) | 608.3 / 608.3, +0.00 % (-0.7) |
| ADMS | CO | 787.6 / 787.9, -0.03 % (-0.8) | 311.8 / 311.0, +0.26 % (-0.5) | 351.8 / 351.2, +0.18 % (-0.5) |
| ADMS | CH | 787.6 / 787.9, -0.03 % (-0.8) | 277.6 / 277.6, +0.00 % (-0.5) | 308.9 / 308.2, +0.21 % (-0.5) |
| ADMS | SK | 787.6 / 787.9, -0.03 % (-0.8) | 86.6 / 85.7, +1.09 % | 70.8 / 70.8, +0.00 % |
| BULK | BT | 7676.3 / 7676.4, +0.00 % (-0.2) | 1865.2 / 1848.0, +0.94 % (-1.1) | 3029.3 / 3048.6, -0.63 % (+21.4) |
| BULK | ST | 6462.7 / 6462.7, +0.00 % (-0.2) | 1287.6 / 1279.9, +0.60 % | 2242.6 / 2241.9, +0.03 % (+11.9) |
| BULK | CO | 5088.0 / 5088.0, +0.00 % (-1.6) | 1782.1 / 1768.3, +0.78 % | 2226.1 / 2217.6, +0.38 % (+11.8) |
| BULK | CH | 5088.0 / 5088.0, +0.00 % (-1.6) | 1260.2 / 1252.0, +0.66 % | 1742.1 / 1738.2, +0.22 % (+12.0) |
| BULK | PK | 5088.0 / 5088.0, +0.00 % (-1.6) | 1854.4 / 1850.0, +0.24 % | — |
| BULK | SK | 5088.0 / 5088.0, +0.00 % (-1.6) | 27.1 / 24.4, +10.99 % | 26.7 / 24.9, +7.39 % |
| BABL | BT | 6855.3 / 6855.4, +0.00 % (-0.2) | 896.5 / 890.1, +0.71 % (-2.6) | 2099.9 / 2107.3, -0.35 % (+23.3) |
| BABL | ST | 5955.4 / 5955.6, +0.00 % (-0.2) | 352.1 / 349.3, +0.82 % (-0.5) | 916.0 / 916.6, -0.06 % (+18.2) |
| BABL | CO | 5062.7 / 5063.6, -0.02 % (-1.1) | 811.1 / 805.1, +0.75 % (+0.2) | 1284.8 / 1287.0, -0.17 % (+4.6) |
| BABL | CH | 5062.7 / 5063.6, -0.02 % (-1.1) | 351.7 / 348.8, +0.82 % (-0.4) | 700.2 / 713.0, -1.79 % (+4.7) |
| BABL | SK | 5062.7 / 5063.6, -0.02 % (-1.1) | 57.2 / 56.3, +1.65 % | 299.9 / 299.9, +0.00 % |
| ELKR | BT | 4206.0 / 4207.2, -0.03 % (-2.1) | 1518.4 / 1497.5, +1.40 % (-8.2) | 2103.8 / 2104.1, -0.01 % (-1.4) |
| ELKR | WCT | 3681.3 / 3685.2, -0.11 % (-2.1) | 1558.9 / 1517.6, +2.72 % (-9.1) | 1885.4 / 1854.6, +1.66 % (-15.5) |

Pink has no freshwater rearing. Five pairs bcfishpass reports and the `bcfishpass` config does not
model in that group are left out: CM and PK accessible in ADMS and BABL, CM in BULK.

**The build.** The drainage closure of the four groups is 17 groups, all modelled under
`bcfishpass` on one development machine into a scratch schema (`fresh_parity441`), from a worktree at `34c4c598`,
recomputed and verified by `study_area_verify.sql` (PASS). The primitives are the 2026-10-23 load
`fresh_parity361` was built on, and the reference did not move on any of the 50 pairs. The full
stamp is in `data-raw/logs/parity_0.78.0/README.md`.

## Crossings, and habitat upstream of each crossing

Against bcfishpass run 148 (`v0.7.15-51-g3bd2824c`, 2026-11-17), with link's `bcfishpass` config built at `2b12adf0` (`zz478_parity.log`; `data-raw/logs/snap_tie_478/status_parity_bcfishpass.tsv`) into scratch schema `zz478_parity` for ADMS, BULK, MORR (upstream of BULK) and their downstream groups (LFRA, HARR, FRCN, THOM, STHM; LSKE, KLUM, KISP), downstream first. Producers: `data-raw/crossings_parity.R` (logs in `data-raw/logs/crossings_parity_232/`) and `data-raw/logs/crossings_upstream_478/` (`parity.R`, `defect.R`).

**The crossings.** Joined on `aggregated_crossings_id`, ADMS and BULK hold 9,173 crossings on both sides, and every one agrees on `barrier_status`; all but 4 sit on the same stream within 1 m. 27 are on one side only (19 link, 8 bcfishpass). Every CABD dam matches (42). The differences (`crossings_parity_rows.csv`):

- **Modelled crossings:** 15 on link's side only and 1 on bcfishpass's (spelled `MODELLED CROSSINGS` there), and 2 in ADMS on another stream, 1 more 1.6 m apart: the modelled-crossings table's vintage.
- **PSCIS, 7 on bcfishpass's side only and 4 on link's, all BULK.** At two positions each side kept a different one of two assessments (198104 and 198113, 198105 and 198114), the dedup choosing differently; 123530 and 123529 sit 20 m apart on one stream, one on each side. Three (8733, 8745, 8758) are crossings bcfishpass placed from PSCIS where link keeps the modelled crossing 2 to 6 m away; 8744 and 58123 have no counterpart. One PSCIS (199455) is 3 m apart.

**Habitat upstream of each crossing.** `lnk_aggregate()` against `bcfishpass.crossings_upstream_habitat`, per main-stem crossing (bcfishpass reports no other) and species, on the 9,145 crossings both hold (`distribution.csv`, `per_crossing.csv`). link's rearing is `rearing_km + rearing_lake_connection_km`, because bcfishpass counts lake connection lines in rearing.

- **98 to 100 % of crossings are within 0.1 km** in every species and metric of both groups; in ADMS every metric rounds to 100 %, with no crossing more than 2.1 km apart except in sockeye spawning (12.8 km at most) and pink spawning, which link places none of (8.3 km).
- **Spawning and rearing totals over all crossings** agree within 1.5 % except sockeye (ADMS spawning 302.7 against 327.1 km; BULK spawning 1,102 against 1,496 and rearing 5,100 against 4,662, the parked BULK SK difference of the group parity above) and two species link places none of: ADMS pink spawning (0 against 8.4 km) and BULK chum spawning (0 against 1.1).
- **Below the next barriers upstream** runs higher in BULK (BT rearing 36,331 against 34,483 km): `lnk_aggregate()` stops at the barriers its table holds, here BULK's own, while bcfishpass's set is province-wide, so a crossing whose next barrier upstream is in MORR keeps MORR's habitat.

**What the network-wide sum changes.** An earlier `lnk_aggregate()` summed only the crossing's own stream above it (replaced in 0.92.0). On the same build, summed over every crossing, the old sum against the network sum: ADMS chinook spawning 774.5 km against 1,349.5 over the network, rearing 827.5 against 1,562.3; BULK chinook spawning 4,201 against 22,996, rearing 4,852 against 33,498 (`defect_adms.csv`, `defect_bulk.csv`).

**Cost.** Eight species take 0.13 minutes on ADMS and 0.3 on BULK, over 3,615 and 5,577 crossings and their barriers (`stamp.csv`). An earlier version, which computed each crossing's immediate barriers upstream once per species, took 15.4 minutes on ADMS and 91.5 on BULK; building the pairs once gave row-for-row the same table (28,920 ADMS and 44,616 BULK rows, compared when the change was made; the comparison was not kept).

## What moves a score

A score moves when code, an input or the reference moves. Each re-score since 2026-10-17 scored the same four groups against the same reference load and came out 48/50, so the moves below are the ones a reader can put down to code. Per-pair before-and-after figures are in each log directory's `pair_moves.csv`.

- **Observation lifts counted over every group (0.66.6, run `20261020_171738-477072be`).** Accessible km did not move on any pair: province-wide counting added 10 override positions in the closure and removed none (BT and WCT at five Columbia positions, held by LARL), none reaching a scored pair. The habitat gate took BT rearing off BULK (-0.269 km), BABL (-0.325) and ELKR (-0.633), as predicted, and 0.002 to 0.043 km of spawning or rearing from ten other pairs; on segments both builds share those are the only changes. ADMS chinook gained 0.088 km of spawning and 0.167 km of rearing for another reason: two builds over the same inputs broke 8 lines in ADMS, BULK and ELKR at different places (39 segments in one build only), because a PSCIS crossing with two modelled crossings on one `linear_feature_id` matched a different one each time (the pick in `R/lnk_pipeline_pscis_build.R`; the run-to-run defect carried on #277). The mapping-code compare moved on 51 of 86 group-by-species rows by -0.06 to +0.05 points, from the gate and from lines broken in different places (349 segments on 75 lines in 12 of 17 groups); the 8 lines in the scored groups are confirmed to be the tie and the other 67 are not examined. Evidence: `data-raw/logs/parity_0.66.6/`.
- **Reproducible PSCIS pick and `default` sees dams outside BC (0.68.0, run `20261023_215312-16fb3aae`).** Three pairs moved, all CO rearing and all on link's side: ADMS -0.3 km, BULK -1.3 (the reference also moved +0.3) and BABL -1.4. All three are the CO gradient test on through-wetland lines under the `bcfishpass` bundle: 52 FWA edge 1050 lines (2.1 km) and 5 main-stem lines (1.2 km) whose rearing cluster lost its connection. Only ADMS and BULK were predicted (-0.22 and -1.45 km); BABL was an extrapolation and missed. The PSCIS pick moved no pair by 0.1 km. Evidence: `data-raw/logs/parity_0.68.0/`.
- **Streams break where bcfishpass breaks (0.78.0, run `20261102_083253-52f261f8`).** About 40 of the 50 pairs moved by 0.1 km or more. Rearing rose in BULK and BABL for BT, CH, CO and ST by 4.6 to 23.3 km a pair; BULK CH, CO and ST crossed the reference and all but BULK CO ended nearer it. Most of the gain is on segments both builds share, where it can come from a rule or from rearing clusters that re-broken lines join or cut; it is consistent with the order-1 rearing exception (`rear_stream_order_bypass`, BT, CH, CO, ST and WCT in this bundle), which was not isolated. Spawning fell toward the reference in ADMS BT (-4.5 km), ELKR BT (-8.2) and ELKR WCT (-9.1) on lines the two builds break differently, and ELKR WCT rearing fell 15.5 km. Accessible fell by up to 2.1 km a pair, every pair still within 0.11 %. Eight pairs moved away from the reference (BULK CO rearing by 3.3 to 8.5 km, seven others by 0.2 to 2.1 km). A bracket in the table is the difference of two totals each rounded to 0.1 km, so it can read 0.1 for a smaller move. 95,106 of the new build's 129,329 segments in the four groups are shared with the old (`moves.log`). The expected moves, written before scoring, were wrong on three of four bounds. The inputs were held: the same primitive load, a reference that moved on 0 of 50 pairs, no override added or lost; FWA and discharge were not compared. Evidence: `data-raw/logs/parity_0.78.0/`.

`default` at the same 0.78.0 code: KETL, KOTL, BULK and MURT match their last builds row for row in every stream, barrier, access, mapping-code and habitat table (`data-raw/logs/test_builds_440/identical.csv`); against the last provincial build their moves line up with the changes since 0.68.0, not checked row by row.

## What is not yet explained

Against `bcfp_divergence_taxonomy.yml` at its tolerances (accessible 1 %, habitat 5 %, `tol_acc` and `tol_hab` in `parity_crosssection.R`; BULK SK is parked there), two pairs are UNEXPLAINED at 0.78.0 (BULK SK rearing and ELKR WCT spawning; the label follows `lnk_parity_annotate()`'s default `tolerance = 2`, so ELKR WCT spawning's +2.72 %, inside the 5 % habitat tolerance, is still labelled) and one is class C (BULK SK spawning, `sk-lake-clustering-divergence`):

| Pair | link vs bcfishpass |
|---|---|
| BULK SK rearing | +7.39 % |
| ELKR WCT spawning | +2.72 % |

BABL ST rearing, BABL CH rearing and ELKR WCT rearing, UNEXPLAINED at 0.68.0, are within tolerance now. Where streams break is the first suspect for ELKR WCT spawning (`bcfp_segmentation_parity.md`), not measured on this pair. The other open input is the SK difference: SK upstream spawning over-credits multi-lake drainages (fresh#190, link#130).

The 50 pairs were scored against bcfishpass `v0.7.15-50-g620dbe4`, loaded 2026-10-23 (`data-raw/logs/parity_0.78.0/` README names the build); a re-score owed against a newer reference.

## What these four groups cannot show

Province-wide lift counting changes access only behind a barrier held in another group, and none of the four scored groups has one. The candidate under the `bcfishpass` config, TURN BT behind a UKEC falls (69 BT records upstream, none in UKEC), cannot be scored: bcfishpass models neither TURN nor UKEC (no `bcfishpass.streams` rows in run 143, and none in the local reference). In the list of groups blocked whole by such a barrier, TURN BT is the only row for a species the `bcfishpass` config models; the list was built under `default`, so this is not a search of the `bcfishpass` config (`data-raw/logs/parity_0.66.6/turn_bt.txt`).

## Re-scoring

Rebuild the closure into a scratch schema, verify, score, compare:

```bash
psql ... -c "CREATE SCHEMA <scratch>"   # --pretest-note records into it, so it must exist
bash data-raw/study_area_run.sh --focal=ADMS,BULK,BABL,ELKR --config=bcfishpass   --schema=<scratch> --run-label=<label> --recompute-jobs=8 --cy-workspaces=   --pretest-note="<why: a parity scratch build, not a run the gate clears>"   --preflight-note="<why: primitives held at the load the previous build read>"
psql ... -v schema=<scratch> -v run_uid=<uid> -v expected_n=17 -f data-raw/study_area_verify.sql
LNK_LOAD=loadall LNK_SCHEMA=<scratch> LNK_CONFIG=bcfishpass LNK_PARITY_OUT=<dir>/parity_annotated.csv   Rscript data-raw/parity_crosssection.R ADMS BULK BABL ELKR
```

The flags and variables above exist in the scripts at this commit (checked by reading them; the sequence was not run here). `LNK_CONFIG` is required, and `LNK_SCHEMA` is required for any config but `bcfishpass` writing `fresh`. Keep the reference fixed across the two runs being compared (do not pass `--refresh-primitives`), or a move cannot be put down to code. Both notes are needed for that: a new scratch schema has no gate record, and a held primitive load is past the 7-day vintage gate within a week. `moves.R` compares two builds of the closure, so the previous build's schema is kept until the next re-score (`fresh_parity441` here). Then revise this file: the table, what moved, the run line under the heading.

## History

Earlier results, kept as written and cited by path elsewhere:

| File | What it scored |
|---|---|
| `data-raw/logs/parity_0.78.0/` | 2026-11-02, link `34c4c598` (0.78.0), the four groups: 48/50 (the table above) |
| `data-raw/logs/parity_0.68.0/` | 2026-10-23, link `1d00c04c` (0.68.0), the four groups: 48/50 |
| `data-raw/logs/parity_0.66.6/` | 2026-10-20, link `6e5cc837` (0.66.6), the four groups: 48/50 |
| `data-raw/logs/provincial_246/` | 2026-10-17, link `a17e9177`, the four groups: 48/50 |
| [`parity_accessible_habitat_2026_07_03.md`](parity_accessible_habitat_2026_07_03.md) | 2026-07-03, accessible + spawning + rearing on 11 groups after the access-segmentation fix |
| [`provincial_parity_2026_05_25.md`](provincial_parity_2026_05_25.md) | 2026-05-25, per-segment mapping_code on 50 study-area groups |
| [`provincial_parity_2026_05_12.md`](provincial_parity_2026_05_12.md) | 2026-05-12, link 0.36.0, province-wide rollup + mapping_code |
| [`provincial_parity_2026_05_11.md`](provincial_parity_2026_05_11.md) | 2026-05-11, link 0.35.0, province-wide rollup |
| [`provincial_parity_2026_05_01.md`](provincial_parity_2026_05_01.md) | 2026-05-01, link 0.20.0, the first province-wide baseline |
