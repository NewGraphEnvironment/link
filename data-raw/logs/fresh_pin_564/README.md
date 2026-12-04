# The fresh pin from 0.57.0 to 0.58.0, and `lnk_aggregate()` without its own segment pick (#564)

**Verified:** 2026-12-03 · **Issues:** #564 (backlog move 31, #571) · **Produced by:** `run.sh`, `aggregate.R`, `digest.R`, `compare.R` in this directory

## What was asked

fresh 0.57.2 makes `frs_aggregate()` place each point on one segment, by the rule `lnk_aggregate()` already applied through its `where` (`ref.linear_feature_id = p.ref_lfid`): the segment holding the point's measure (`[downstream, upstream)`) with the highest start, then the lowest id. Does dropping link's restriction at fresh 0.58.0 move any per-crossing row, and does moving the pin from v0.57.0 to v0.58.0 move anything persisted?

## Answer

**Nothing moves.**

- **Every per-point row is identical** between arm A (link `5c714fef`, the restriction in place, fresh 0.57.0) and arm B (this branch, `59028b91`, the restriction dropped, fresh 0.58.0): 426,821 rows of every column, exact, over every crossing of ADMS, BBAR and BULK under `default` and ADMS under `bcfishpass`, and a synthetic point at the start of every segment of those groups that starts inside the segment below it on its line (`arms.csv`, `ab_rows_differ` 0).
- **The comparison can see the double count.** Arm C (`5c714fef` with only the restriction removed, on fresh 0.57.0) moves the habitat totals of 33,791 of those rows, every one at a point inside two segments, and never below arm A (`arms.csv`, `overlap_summary.csv`). Where the two segments share their codes the total doubles: BBAR's 4 real crossings at an overlap with habitat above them read twice their arm-A totals (`overlap_points.csv`, for example BT spawning 10.673 against 21.346 km). Where the lower segment carries another `localcode`, arm C adds what lies above that code instead, so a point can keep its total for a species whose habitat that code does not reach (1 point, ADMS SK, `syn_700262505`), and a point with no habitat above it under arm A can gain some (823 rows). Below-barrier totals move with them, and at 13 BBAR rows whose crossing is on one segment, through a barrier above it at an overlap.
- **Every persisted table's digest is identical** before and after the pin: 54 table-group digests (43 under `default` over ADMS, BBAR and BULK, 11 under `bcfishpass` over ADMS), with the same row and column counts and the same output tokens (`cut-full-top-5 acc-v9 grad-seg q-fwapg`; `cut-full-ssf-all-4 acc-bcfp-6 grad-seg q-fwapg`) (`compare.csv`, `digest_*_tokens.csv`). The log tables are not compared.
- **Timing says little:** each arm ran once, in the order A, B, C, with nothing controlling the cache. Arm B took 12.6, 19.3, 42.8 and 7.4 s; arm C, the old code on fresh 0.57.0 joining more rows and also run warm, 17.0, 29.8, 68.9 and 9.6 s; arm A, run first, 17.5, 21.6, 47.6 and 18.6 s (`timing.csv`). So fresh's per-point lateral made arm B no slower than arm C; against arm A the order may account for the gap.

## How

`run.sh <before|after> <link tree> <R library> <fresh sha>` builds ADMS, BBAR and BULK under `default` into `fresh_pin564_<step>` and ADMS under `bcfishpass` into `fresh_pin564_bcfp_<step>`, on the local fwapg, through `wsg_run_one.R` under `load_all`, with the habitat gate at model time and no recompute. Before is link `5c714fef` (the branch point, link 0.103.0) on fresh v0.57.0 (`cc56d676`); after is this branch (`59028b91`) on fresh v0.58.0 (`6b13be42`), each built from its own worktree. Each fresh was installed alone into a scratch library (`R CMD INSTALL -l` from a worktree of the tag), so the shared library was not touched, and `FRESH_GIT_SHA` carries the tag's commit into the stamps. Each step waited for five probes in a row, a minute apart, that found no other client running a statement on the database (13 and 4 minutes, `run_before.out`, `run_after.out`; a statement that starts and ends between probes is not seen, and the first passed in the last idle minutes of a test suite run against another tree); the builds took 2.6 to 9.8 minutes (`builds.csv`).

After each `before` build, `run.sh` copies its `crossings` and `barriers_anthropogenic` out of `working_<wsg>` (which the next build of the group overwrites) into `zz564_in`, adds the synthetic points, and drops `working_<wsg>`. `aggregate.R <A|B|C>` then runs `lnk_aggregate()` from each arm's tree on those points, against the before build's persist schema and with its barriers, so the three arms read one build and differ only in code and fresh.

The groups: ADMS under both configs (the precedents built one `bcfishpass` group, and the changed `frs_network_features()` read runs under both), BULK (#478's parity group), and BBAR, first alphabetically of the three groups (BBAR, CLAY, COLR) tied for the most crossings at an overlap in fresh's `crossings.csv` (5) whose last build took under 15 minutes and that held no `working_<wsg>` this move did not make: OKAN (13) is left out for its stall history, and ELKR, ALBN, COTR, GUIC and UBTN (6 or 7 each) each held a leftover working schema. That count is a proxy: a build rebuilds `crossings` from the database primitives, where ADMS holds 3 crossings at an overlap, BBAR 6 and BULK none (`arms.csv`); the synthetic points (3,693 to 10,430 per group) carry the comparison there.

`compare.R` stops on anything outside the expected set: a failed build, a digest or token that moves, any row where arms A and B differ, or arm C moving a total at a point inside one segment, falling below arm A, or moving nothing. The plan first asked that arm C move every overlap point with habitat above it; the ADMS SK point above showed that holds only where both segments share their codes, so that check is reported (`unmoved_with_habitat`) rather than a stop.

The scratch schemas (`fresh_pin564_*`, `zz564_in`, `zz564_out`) were dropped after the compare. To re-run, make worktrees of link `5c714fef` (and a copy of it with `"ref.linear_feature_id = p.ref_lfid AND",` deleted from `R/lnk_aggregate.R`) and `59028b91`, and libraries of fresh `v0.57.0` and `v0.58.0`, then from the repo root:

```bash
D=data-raw/logs/fresh_pin_564; S7=cc56d6769d11fb7f1985c073bca2de0b4e7de5d4; S8=6b13be42bf7850cdafc7be2c54db7ac6724a4047; bash $D/run.sh before <5c714fef tree> <lib 0.57.0> $S7 && (cd <5c714fef tree> && R_LIBS=<lib 0.57.0> Rscript $OLDPWD/$D/aggregate.R A $OLDPWD/$D) && (cd <59028b91 tree> && R_LIBS=<lib 0.58.0> Rscript $OLDPWD/$D/aggregate.R B $OLDPWD/$D) && (cd <patched tree> && R_LIBS=<lib 0.57.0> Rscript $OLDPWD/$D/aggregate.R C $OLDPWD/$D) && bash $D/run.sh after <59028b91 tree> <lib 0.58.0> $S8 && for s in before after bcfp_before bcfp_after; do Rscript $D/digest.R fresh_pin564_$s $D/digest_$s.csv; done && Rscript $D/compare.R
```

## Stamps

link 0.103.0 (`5c714fef`) before and this branch (`59028b91`) after; fresh 0.57.0 (`cc56d676`) and 0.58.0 (`6b13be42`); PostgreSQL 17.5 in the local fwapg container; R packages RPostgres 1.4.10, pkgload 1.5.0.
