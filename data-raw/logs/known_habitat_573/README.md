# Known habitat in classify and connect, at fresh v0.60.1 (#584: #573, #132)

Built 2026-12-07 into scratch schemas `zz584_*` of a local fwapg; every build's stamp
(link and fresh sha, `fwapg_sha`, the bcfishpass primitives' version) is in `stamps.csv`,
read from each schema's `log`. Each scratch schema was seeded with the barrier and override
rows of the groups its targets' walks read, copied by SQL from this host's persisted
`fresh` / `fresh_default` builds (`seed.R`), leaving out the schema's own targets.
`schema_groups.csv` lists, per schema, every group holding barrier rows and whether the
schema built it or `seed.R` copied it. Where a downstream group's rows came from differs
between arms: BULK is built in `zz584_bcfp_before` and `zz584_bcfp_after` and copied in
`zz584_bcfp_keysabsent` (61,198 rows against 61,197); MORR is built in `zz584_bcfp_after`
and copied in `zz584_bcfp_arm`.

| arm | tree | fresh | schema |
|---|---|---|---|
| before | main `a3e0b879` (0.107.1) | 0.58.0 `6b13be42` | `zz584_bcfp_before`, `zz584_default_before` |
| keys absent | branch `b81c98c4` (pin, keys, no bundle setting them) | 0.60.1 `6e016767` | `zz584_bcfp_keysabsent`, `zz584_default_branch` |
| after | branch `426489ee` (the `bcfishpass` bundle sets both keys) | 0.60.1 | `zz584_bcfp_after` |
| arms | `426489ee`, a bundle under `bundles/` | 0.60.1 | `zz584_default_arm` (one at a time), `zz584_bcfp_arm` |

Comparison reference: bcfishpass `v0.7.15-59-g7bafb952`, `model_run_id` 151.

## Results

- **With neither key set, the pin moves nothing.** At main on 0.58.0 against the branch on
  0.60.1: MORR and BABL identical in every compared table under both bundles
  (`cmp_bcfp_before_vs_keysabsent.csv` 22 table-groups, `cmp_default_before_vs_branch.csv`
  28; `streams`, `streams_access`, `streams_mapping_code`, each `streams_habitat_<sp>`, keyed
  on line and start measure, geometry by md5). The comparison does see a difference where
  there is one (`bcfishpass` against `default` on MORR: 9 of 11 tables differ,
  `cmp_negative_control_bcfp_vs_default_MORR.csv`).
- **No duplicate keys.** Every build at 0.60.1 counts 0 rows sharing fresh 0.60.0's keys,
  and 0 with a NULL in one (`dupkeys.csv`); fresh refuses a duplicate itself, so the builds'
  completing is the same proof. The 0.58.0 builds' counts failed and `dupkeys.csv` holds only
  that (psql's error text was removed from the file); `build.sh` was edited while the builds
  ran, and the committed copy is the last.
- **The `bcfishpass` bundle (trigger, `contain_round`)** against before, rearing km only
  (accessible and spawning do not move; `km_bcfp_before_vs_after.csv`):
  BABL CH +15.48, CO +2.58, ST +18.03; MORR ST +5.87; ELKR WCT +1.44; BULK CO +0.15;
  ADMS nothing (`cmp_bcfp_before_vs_after.csv`: 10 of 55 table-groups).
  **Every change is the trigger:** BULK and ELKR built with the trigger on exact containment
  (`bundles/bcfp_trigger_contain`) equal the after-build (`cmp_bcfp_trigger_contain_vs_after.csv`),
  and in BABL (CH, CO, ST) and MORR (CH, ST) no segment matches a known spawning range under
  `contain_round` that exact containment misses; MORR coho has 11 such segments and does
  not move in the after-build (`round_only_matches.txt`, on the after-build's segments).
  ELKR's 9 changed segments lie on lines holding one known WCT row each, a `1`, and no
  negative row (`elkr_wct_changed.txt`).
- **MORR steelhead rearing against bcfishpass:** 1,169.4 km before against bcfishpass's
  1,176.0 (gap −6.6 km; the 2026-04-30 figure was about 50), 1,175.3 after (gap −0.8 km)
  (`morr_st_bcfp_before.csv`, `morr_st_bcfp_after.csv`). The 17 changed segments are the
  trigger. The reference's 33 MORR steelhead known rows equal link's copy
  (`known_rows_morr_st.txt`).
- **BABL sockeye known spawning under `default`:** the union of known ranges on BABL's lines
  is 100.47 km, of which 2.7 km lies in BABR (the known rows there sum to 2.77 km,
  `babl_sk_outside_babl.txt`). Of the 97.76 km on BABL's segments, `default`
  credits 96.64 km under exact containment (today; 96.43 of it on segments the test matches),
  97.73 km under `contain_round` (the 1.09 km of two segments a sub-metre end left out) and
  97.76 km under `overlap` (one straddling segment more) (`babl_sk_default_*.csv`). Every
  segment exact containment matches is credited.
- **`default`'s arms against the branch build, spawning km only** (accessible and rearing do
  not move; `km_default_arms.csv`): `contain_round` adds BABL SK 1.09, PK 1.08; MORR CO 2.47,
  SK 0.47. `overlap` adds BABL SK 1.98, PK 1.97, CH 0.89, CO 0.89, ST 0.89; MORR CO 3.07,
  SK 1.59, PK 0.62. **The trigger arm equals `default`** in MORR and BABL, as predicted: the
  overlay writes known spawning before connect.
- **Under `bcfishpass` BABL's sockeye spawning does not move** (the overlay is off there).

## The stall

At 10:25 UTC two near-river walks (`CREATE TEMP TABLE pg_temp.frs_near_river_walk`), from
BABL's and MORR's `default_branch` builds, had been active 3.8 h and 0.75 h, CPU-bound with
no wait event and no blocker; they were ended (`stall_near_river_20261207.txt`, the
`[wsg_stall]` samples in `glog_*_default_branch.log`). The builds left then ran one at a time,
the `default` builds in 4.7 to 5.9 min (`run_serial.log`). Before that, MORR's
`default_before` build had taken 255.3 min (`stream_morr.log`); its group log was not kept.
Not explained here.

## Files

- `build.sh`, `seed.R`, `run_streams.sh` (two streams; stopped at the stall), `run_serial.sh`
  (the rest, one at a time), `measure.R` (`km_*`, `morr_st_*`, `babl_sk_*`; its two `not credited` categories were
  renamed after the run in the script and in `babl_sk_bcfp_*.csv`, values unchanged), `compare.R`
  (`cmp_*`), `km_tables.R` (`km_bcfp_before_vs_after.csv`, `km_default_arms.csv`), `run_arm.sh`
  (the BULK and ELKR contain arm), `known_rows_diff.R` (`REF_PGHOST`, `REF_PGPORT`, `REF_PGUSER` name the reference).
  `round_only_matches.R`, `elkr_wct_changed.R`, `babl_sk_outside_babl.R` print the `.txt` of
  the same name.
- `stamps.csv`, `schema_groups.csv`: read from the scratch schemas' `log` and `barriers` once
  the builds were done.
- `bundles/`: the measurement arms, each `extends:` a shipped bundle by relative path.
- `ref_morr_st.csv`: bcfishpass's MORR steelhead rearing per blue line at the reference above,
  read once by `measure.R` and reused by every MORR measurement.
- `reach.md`: fresh's files reached from `wsg_run_one.R` at v0.60.1; `vocabulary.txt`: the
  tokens at main and the branch (none moves).
- Logs: `build_before.log`, `run_streams.log`, `stream_*.log`, `run_serial.log`,
  `build_bcfp_arm.log` (blank lines and `drop cascades` / `already exists` notices removed).
