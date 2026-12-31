# The fresh pin from 0.62.0 to 0.68.1 (#730)

**Verified:** 2026-12-31 · **Issues:** #730, before the province-wide builds of #502 · **Produced by:** the scripts in this directory

## What was asked

link pinned fresh v0.62.0, six minor releases behind. Every machine of a province-wide run has to use one fresh, so the pin decides what the province is built with. Does moving it to v0.68.1 (and crate from v0.28.0 to v0.29.0) move anything link persists?

## Answer

**Nothing moves.** Seven builds on each fresh are identical: 172 table digests, 134 of them of tables that hold rows, columns' names, full types and order included (`compare.csv`), and 31 columns of each build's log row, the output tokens, `config_hash` and `streams_md5` among them (`log_compare.csv`). The log's other 14 columns name the run, the moment, the host and the code, and are not compared. Both builds of each pair read the same inputs (`inputs.csv`). Views and indexes are not compared.

| group | config | what it was chosen for |
|---|---|---|
| ADMS | `default` | sockeye's connected spawning, known habitat, chinook's near-river pair by width |
| ADMS | `default_minimal` | the same rules on the longest segments |
| BABL | `default` | sockeye and kokanee beside large lakes, known habitat |
| KOTL | `default` | kokanee, westslope cutthroat, bull trout's lake rearing |
| BULK | `default_mad` | sized by flow, filled discharge, known habitat, the near-river pair by flow |
| MORR | `default_tuned` | sized by flow, four near-river pairs |
| MORR | `bcfishpass` | the order-1 rearing exception and the known-spawning trigger |

**The comparison could have failed.** `exercised.csv` counts segments of the after builds under the rules these groups were chosen for, once for each species where it says "any species" (for filled discharge, it reads the log's flag). A count shows that a rule had ground to work on, not what it changed there. KOTL has no chinook, so its near-river pair is named in the log and never walked, and the `bcfishpass` build has no wetland rearing; both have ground in other builds. One rearing flag turned over in a transaction changes that table's digest and no other, and `default` and `default_minimal` give different digests in ADMS (`planted.csv`).

**What the builds do not run:**

- `lnk_habitat_validate()` reads fresh's habitat predicates. Their text is identical on both versions in 564 cases: 13 bundles, each species with both a habitat threshold row and a `parameters_fresh.csv` row, both size models, with the near-river table and without (`predicates.txt`). 44 of the cases are fresh's refusal of a near-river rule given no table, the same on both.
- The recompute was not run here. The fresh functions it calls, and those they call, are the same at both tags.
- `lnk_aggregate()`, the per-crossing totals: `frs_aggregate()` and the functions it calls are the same at both tags.
- The pre-run gate's map needs no change: link's modelling path reaches the same 20 fresh files at both tags (`reach.md`). The gate's pick finds no changed file unmapped for `default` and `default_mad`, and names the same 13 groups for both (`pick.csv`). The gate itself is owed, since a new pin voids its record.

**crate.** No file under `R/` changed between v0.28.0 and v0.29.0. It adds one table schema and rewords another.

**wet stays at v0.4.7**, which does not hold back a reload of the published flow (#687): it reads the manifest built on 2026-12-27 and loads a part with the new `area_source` column into a new table (`wet_part.txt`). What a reload meets is the old table's columns, whatever the wet version.

## Six first attempts stalled

Six of the 14 builds were cancelled at their 15 minute statement bound on the first attempt, three on each fresh, every one in fresh's near-river walk (`frs_near_river_walk`), the stall #487 records. Three groups were building at once and the machine's load average stood between 3 and 19 as they started. Each finished on its own afterwards in 2.6 to 9.2 minutes (`status.tsv`, `builds.csv`). The compared builds are the finished ones. The stall is not the new fresh's: it came on both. The retry wrote over the first attempt's log, so the stall samples in it are lost; `run.sh` now keeps each failed attempt's log. The statement's name comes from the database server's own log.

So the minutes in `builds.csv` do not compare the two versions: some builds ran beside others and some alone.

## How

`run.sh <before tree> <before library> <after tree> <after library>` builds both arms on the local fwapg into a scratch schema per build, `fresh_pin730_<step>_<config>_<wsg>`, through `wsg_run_one.R` under `load_all`, with the habitat gate at model time and no recompute. It waited once, for five checks a minute apart that found no other client running a statement. A group's before and after builds run one after the other, since they share a working schema. `compare.R` stops on anything outside the answer above; `digest.R` holds its digest.

Before is link `dcf44344` on fresh v0.62.0 (`3ad8dea6`); after is the next commit, `ef562092`, which changes `DESCRIPTION` alone, on fresh v0.68.1 (`958b6f93`). Each fresh sat in a library of its own with crate v0.29.0 (`55d411a9`) and nothing else, installed by `pak::pkg_install(..., dependencies = FALSE)`. Everything else came from the shared library.

To run it again, from the repo root with bash 5, two worktrees and two such libraries:

```bash
D=data-raw/logs/fresh_pin_730; bash $D/run.sh <dcf44344 tree> <lib 0.62.0> <ef562092 tree> <lib 0.68.1> && Rscript $D/compare.R
```

`LANES=1` builds one group at a time, which makes the stall less likely. The scratch schemas were dropped after the comparison.

## Stamps

link 0.129.1; PostgreSQL 17.5 in the local fwapg container; R 4.5.2.
