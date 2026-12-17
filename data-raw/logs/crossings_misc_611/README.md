# bcfishpass's misc crossings leave the bundles (#611)

**Verified:** 2026-12-17 · **Issues:** #611 (backlog move 40, #617) · **Produced by:** `side.R`, `compare.R`, `misc_reach.R` in this directory

## What was asked

Four bundles declared `overrides/user_crossings_misc.csv` and five more inherited it from `default`, every run loaded it, and its rows reached no output. The owner's answer at the plan gate (2026-12-17) was to take it out of the bundles, not to build its rows. Does taking it out move anything, and what does link leave out?

## Nothing moved but the file and `config_hash`

Main (`51c8cac4`) against the branch (`d28097b8`), both at link 0.112.1 on fresh 0.60.1 (`stamp_*.csv`, `compare_bundles.csv`, `compare_tables.csv`):

- **All nine bundles:** the four output specs and the tokens are equal. Every other loaded file (198), every other file `config_hash` covers but the `config.yaml` of the four bundles that declared the misc file (249, the rules and dimensions among them), and every other entry of the parsed manifest (517, the `pipeline:` settings among them) are equal. `user_crossings_misc` is gone from each bundle, and `config_hash` moves in each. `default_extrabreaks` and `default_rearbreaks` have no vocabulary row and are refused on both sides.
- **The crossings built for USKE** (14 of the 42 rows are filed there) are equal under `default` and `bcfishpass`, 129 rows in each, as is every other table the load, prepare and crossings steps leave (49 and 45 tables, `crossings` among them). Later steps were not run: they read these tables, the loaded files, rules and settings above, and the same database.

## What link leaves out

42 rows in 14 watershed groups: 31 culverts, 7 beaver dams, 2 log jams, 1 sediment plug and 1 weir; 26 `POTENTIAL`, 16 `BARRIER`. bcfishpass adds them to its crossings (source `USER_CROSSINGS_MISC`, id plus 1,200,000,000).

Stream above them in link's provincial `default` build (0.78.2, `acc-v5`; `misc_reach.txt`), each kind's union counted on its own, so the rows may overlap and are not to be summed. The segment a crossing sits on counts from the crossing up, with that segment's marks:

| rows | km upstream | km with no human-made barrier below in link | km whose next barrier below is a dam |
|---|---|---|---|
| 31 culverts | 1,093.0 | 275.9 | 0.5 |
| 10 natural obstructions | 958.6 | 289.5 | 17.6 |
| Burrell Creek weir (KETL) | 1,125.3 | 0 | 327.1 |

- **On those stretches link's mapping codes and crossing marks can differ from bcfishpass's,** which counts a crossing there. Access does not depend on it: a crossing never blocks access in link.
- **At two of the beaver dams link drops a crossing of its own:** modelled crossings 12600461 (Tezzeron Creek, LTRE) and 20000182 (TAKL) are fixed to `NONE` in both bundles because reviewers moved them into the misc file.

## How

```bash
# clean worktrees of both commits; R_LIBS names a library holding fresh 0.60.1
Rscript side.R main <tree of 51c8cac4> .
Rscript side.R branch <tree of d28097b8> .
Rscript compare.R
Rscript misc_reach.R > misc_reach.txt
```

After `d28097b8` the branch changed only a comment under `R/`, and under `inst/` two line numbers in a dictionary and the README rendered from it.

`side.R` builds into `zz611_<side>_<bundle>` on the local fwapg and drops each schema. `compare.R` stops on any other difference: it was seen to, with one digest altered at a time, for a `crossings` table, `default`'s `pipeline` entry and `bcfishpass`'s `rules.yaml`.
