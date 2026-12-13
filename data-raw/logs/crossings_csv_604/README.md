# The load stops staging a crossings table the union drops (#604)

**Verified:** 2026-12-12 · **Issues:** #604 (backlog move 39, #609) · **Produced by:** `run.sh`, `digest.R`, `compare.R`, `mutate.sh`, `counts.R`, `timing.R` in this directory

## What was asked

`lnk_pipeline_load()` read fresh's province-wide `crossings.csv` into `<schema>.crossings`, appended the misc crossings and applied two overrides to that table. `lnk_pipeline_crossings()` then dropped it and rebuilt it from the database primitives. Does removing the read, and the writes it fed, move anything?

## Answer

**Nothing the digests cover moves.**

- **165 table digests are equal before and after, 0 differ** (`compare.csv`): BULK and USKE under `default` and `bcfishpass`; every persisted table but the log tables, per group (19 tables under `default`, 16 under `bcfishpass`), and each build's working `crossings`, `crossings_lookup`, `crossing_fixes`, `pscis_fixes` and `barriers*` tables. `pscis_fixes` is absent on both sides for USKE, which has no PSCIS status override.
- **The digest sees one changed value** (`mutate.txt`): one `barrier_status` flipped in a copy of a working crossings table, and one `length_metre` moved by 1 mm in a copy of the persisted `streams`, each change its table's digest.
- **The load step alone, on BULK, took 1.30 to 1.77 s before and 0.04 to 0.08 s after** (`timing.csv`; five repeats of each, one after the other on the same host with no other statement active at the start). Nothing is claimed about a whole build.

## What the builds exercised

Override rows per group, the same in both bundles (`counts.csv`):

| Group | Modelled crossing fixes | PSCIS status overrides | Misc crossings |
|---|---|---|---|
| BULK | 524 | 589 | 0 |
| USKE | 85 | 0 | 14 |

`working` crossings hold 5,578 rows in BULK and 129 in USKE under both bundles.

## How

`run.sh <before|after> <link tree> <R library> <fresh sha>` builds BULK and USKE under both bundles into `zz609_<step>` and `zz609_bcfp_<step>`, on the local fwapg, through `wsg_run_one.R` under `load_all`, with the habitat gate at model time, the downstream guard off with a note, and no recompute. Before is link `5532336b` (the branch point, 0.108.1) and after is `4feb480a` (this branch's change), each from its own clean worktree, both on fresh 0.60.1. Nothing under `R/`, `inst/`, `DESCRIPTION` or `wsg_run_one.R` changed on the branch after `4feb480a`. Each build's working tables are digested and the working schema dropped before the next, since both steps use the same `working_<wsg>` name.

Another session was building other groups on the same database during part of the run. Each step waited up to 10 minutes for a quiet database and built either way (`run_before.out`, `run_after.out`).

The scripts changed during code-check. Two launches were stopped while still waiting, before any build, to add the checks that a working schema is free and is this run's own before it is digested or dropped. The check that refuses a step whose persist schemas already exist was added after both steps had run; each step had been built into schemas that did not exist before it.

To re-run, make clean worktrees of `5532336b` and `4feb480a` and a library holding fresh 0.60.1 alone, then, from this directory:

```bash
bash run.sh before <tree of 5532336b> <library> <fresh sha>
MUTATE_KEEP=1 bash run.sh after <tree of 4feb480a> <library> <fresh sha>
Rscript compare.R .
bash mutate.sh
```

The scratch schemas were dropped after the compare.
