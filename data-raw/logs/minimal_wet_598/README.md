# minimal_wet_598: `default_minimal_mad` against `default_minimal` (#598)

**Verified:** 2026-12-14 · **Issues:** #598 (batch 50), #601 (backlog move 37) · **Produced by:** `run.sh`, `measure.R`

Two groups (BULK, which fwapg leaves without discharge and wet values; PARS, which both value) built under `default_minimal` and the new `default_minimal_mad` from one commit (`1a8681f6`, clean tree, fresh 0.60.1 from a scratch library) into scratch schemas `zz598_minimal` and `zz598_minimal_mad` on m4's local fwapg, one at a time (both use `working_<wsg>`), with no recompute. Each group's model-time habitat gate settles it. wet's load read by both `default_minimal_mad` builds: `discharge/fwa/v1/segment_monthly`, built 2026-10-24, wet `b4bbc50` (`wet_load.csv`).

| File | What it holds |
|---|---|
| `run.sh` | The four builds (adapted from `data-raw/logs/minimal_breaks_415/run.sh`); `status.tsv` and `<arm>_<WSG>.log` are its output |
| `measure.R` | Every measurement below, from the two schemas |
| `segments.csv` | Segments per arm, matched by line and measures |
| `log.csv` | Each build's log row: discharge source, fill, coverage, tokens |
| `tiers.csv` | Edge 1250 segments and km per `mad_m3s_source` tier, from each build's logged discharge relation joined by `linear_feature_id`, as the export joins it |
| `km.csv` | Accessible, spawning and rearing km per species per arm (`lnk_rollup_wsg()` defaults) |
| `km_change.csv` | Spawning and rearing change per species, beside #389's `default` to `default_mad` change (`data-raw/logs/default_mad_389/km.csv`) |
| `filled_km.csv` | Spawning and rearing km on the edge 1250 segments the fill valued, per arm |

## What it shows

- **The segments are the same.** BULK 36,371 and PARS 41,977 segments in both arms, every one matched by line and measures, with the same `id_segment`. Accessible km is identical for every species: the cuts and access read no discharge.
- **The log says what was read.** `default_minimal` logs `fwapg`, no fill, and 0 of 0 lines read flow (`q-fwapg`); `default_minimal_mad` logs `wet`, filled, BULK 440 of 26,099 lines and PARS 490 of 31,095 with no flow after the fill (`q-wet-fill`). Both resolve `cut-min-2 acc-v10 grad-seg`.
- **The fill values few main stems here,** because wet already values nearly every one: 4 edge 1250 segments in BULK (0.25 km) and 6 in PARS (0.34 km), all from the nearest valued line upstream. On fwapg BULK's 1,118 edge 1250 segments (436.2 km) have no value. Those filled segments hold the same spawning and rearing in both arms; under `mad` a line with no value fails every MAD test, so they hold it there through the fill (an unfilled `mad` build was not made to show it).
- **Most species move as `default_mad` moved `default`.** On the minimal network the switch to `mad` moves BT, RB, CM, PK and ST spawning and rearing within 0.5 percentage points of #389's change on the full network (for example BT in PARS: rearing +14.2 % here, +14.0 % there; PK in BULK spawning −43.1 % and −42.9 %). CO rearing (−21.0 % against −24.1 %) and SK (spawning −25.7 % against −29.4 %, rearing −8.9 % against −25.5 %) differ more. #389's builds (link `f17f3ec0`, 2026-12-04, fresh 0.58.0) predate kokanee's return (#553, whose access changes now cut BULK and PARS), `acc-v10`, fresh 0.60.1 and #583's CH and GR values, so the comparison is across those changes as well as the network; CH and GR are not compared at all, #583 having moved their values. KO's spawning and rearing do not move in either group.

## Not measured

The province: these are two groups. The fill's effect on classification beside an unfilled `mad` build. The knowledge repository's thresholds on this build.
