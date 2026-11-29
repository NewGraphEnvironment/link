# The fresh pin from 0.56.0 to 0.57.0 (#511)

**Verified:** 2026-11-29 · **Issues:** #511 (backlog move 21, #533) · **Produced by:** `run.sh`, `digest.R`, `compare.R` in this directory; `pretest_run.sh --pick-only` (`pick_*/`)

## What was asked

fresh 0.57.0 says its `lake_rearing` bucket now reads reservoirs as well as lakes. Does moving link's pin from v0.56.0 to v0.57.0 change anything persisted besides that flag, and does every change land on a reservoir?

## Answer

**Only `lake_rearing` moves, and only from FALSE to TRUE on reservoir segments.**

- Every persisted table's digest with `lake_rearing` left out is identical before and after: 36 table-group digests over NARC and CHWK under `default` and NARC under `bcfishpass`, with the same row and column counts and the same output tokens (`compare.csv`, `digest_*_tokens.csv`). So segments, access, mapping codes, barriers, spawning, `rearing` and `wetland_rearing` do not move.
- 132 `lake_rearing` rows move, every one FALSE to TRUE, on 5 reservoirs (`fwa_manmade_waterbodies_poly`), none on a lake (`lake_rearing_changes.csv`):

  | config | group | species | segments | km |
  |---|---|---|---|---|
  | default | CHWK | BT | 31 | 10.89 |
  | default | CHWK | CO | 35 | 11.96 |
  | default | CHWK | RB | 31 | 10.89 |
  | default | NARC | BT | 17 | 8.92 |
  | default | NARC | CO | 1 | 0.21 |
  | default | NARC | RB | 17 | 8.92 |

- Lake hectares, as `lnk_compare_rollup()` counts them (lakes and reservoirs, each waterbody once per species), rise by the reservoirs flagged (`lake_ha.csv`): NARC BT and RB +235.65 ha (one reservoir), NARC CO +2.86, CHWK BT and RB +57.01, CHWK CO +62.01. No other species moves.
- `log.habitat_gate_n` and `_km`, which count `lake_rearing` among the flags the gate settles, did not move in any group (`gate.csv`).
- Nothing moves under `bcfishpass` in NARC.

Not measured: SK. Under `default` its `lake_ha_min` is 200 ha, and the only SK group with a reservoir that large on its stream lines is OKAN (231 ha), left out for its stall history. CH gains nothing on NARC's 236 ha reservoir, above its 100 ha floor, because CH has no access on any of its 17 segments (`access_ch = 0`), so the gate settles it FALSE.

## How

`run.sh <before|after> <link tree> <R library> <fresh sha>` builds NARC and CHWK under `default` into `fresh_pin511_<step>` and NARC under `bcfishpass` into `fresh_pin511_bcfp_<step>`, on the local fwapg, through `wsg_run_one.R` under `load_all`, with the habitat gate at model time and no recompute. Before is `origin/main` (`67e164ae`, link 0.95.1) on fresh v0.56.0 (`7566f850`); after is this branch (`4fd70c74`) on fresh v0.57.0 at the tag (`cc56d676`). Each fresh was installed alone into a scratch library (`R CMD INSTALL -l` from a worktree of the tag), so the shared library was not touched, and `FRESH_GIT_SHA` carries the tag's commit into the stamps. Each step waited for five consecutive quiet minutes on the database (17 and 11 minutes); the minutes in `builds.csv` are 1.7 to 2.8 per build.

NARC holds the largest reservoir on any FWA stream line in the province (235.6 ha; OKAN's 231.0 is next), so CH's 100 ha floor is in play there; CHWK is the group fresh measured its own change on. fresh's NEWS reports CO +24 and BT +20 lines on CHWK; this build counts CO +35 and BT +31 on link's `default` segmentation, a different build of the group.

`compare.R` stops on anything outside that expected set: a failed build, a digest or token that moves outside `lake_rearing`, a `lake_rearing` change that is not FALSE to TRUE on a reservoir, or a disagreement between the per-group `lake_rearing` digest and the row compare.

The scratch schemas were dropped after the compare. To re-run, rebuild worktrees of link `67e164ae` and `4fd70c74` and libraries of fresh `v0.56.0` and `v0.57.0`, then from the repo root:

```bash
D=data-raw/logs/fresh_pin_511; bash $D/run.sh before <main tree> <lib 0.56.0> 7566f85013d94d4a59a045bd5a857acf975f27b9 && bash $D/run.sh after <branch tree> <lib 0.57.0> cc56d6769d11fb7f1985c073bca2de0b4e7de5d4 && for s in before after bcfp_before bcfp_after; do Rscript $D/digest.R fresh_pin511_$s $D/digest_$s.csv; done && Rscript $D/compare.R
```

## Stamps

link 0.95.1 (`67e164ae`) before and this branch (`4fd70c74`) after; fresh 0.56.0 (`7566f850`) and 0.57.0 (`cc56d676`); PostgreSQL 17.5 in the local fwapg container; R packages RPostgres 1.4.10, yaml 2.3.12.
