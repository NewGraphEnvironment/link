# Findings — Backlog move 40: The misc crossings in the union, or out of the bundles (#617)

## What was measured (2026-12-16, read-only, on a local fwapg)

Producer: `data-raw/logs/crossings_misc_611/misc_reach.R`, then in this directory (the placement and group checks came from a query it grew from). Access and barrier marks are read from the persisted provincial `default` build (0.78.2, `acc-v5`), so km are sizes for a decision, not what a new build will give. Corrected 2026-12-17: the figures here at the plan gate left out the stretch between each crossing and the next cut (1,075.9 and 259.4 km for the culverts, 949.6 and 282.8 for the natural obstructions, 1,125.0 and 326.9 for the weir).

- **All 42 rows place on one FWA segment each, all on main stems.** Two sit in another group than the CSV says: id 45 (USKE, sits in MSKE), id 52 (MSKE, sits in USKE). bcfishpass takes the segment's group (`load_crossings.sql` at `smnorris/bcfishpass@3bd2824`), and its reference view holds all 42.
- **Union of stream above the rows:**

| rows | km upstream | km with no human-made barrier below today | km whose next barrier below is a dam |
|---|---|---|---|
| 31 culverts | 1,093.0 | 275.9 | 0.5 |
| 10 natural obstructions | 958.6 | 289.5 | 17.6 |
| Burrell Creek weir (id 53, KETL) | 1,125.3 | 0 | 327.1 |

  No stream above any row reads a remediated crossing next below. The weir's only human-made barrier below is a dam, the Grand Coulee placeholder.
- **Accessible km above the ten natural obstructions:** BT 687.3, SK 439.9, CH 312.3, ST 38.0, CO 2.0, PK 2.0. Of those, 20.1 km (SK), 8.4 km (BT), 0.2 km (CO) and 0.1 km (CH) read code 2, the species recorded upstream, though several of the rows' notes call the obstructions impassable. KO and RB were paused in that build, so theirs are not measured.
- **One row has stream above it in another group:** id 24 (Garner Creek, USKE), whose upstream reaches into SPAT.
- **On Dragon Creek (QUES), two modelled crossings sit below misc crossing 4;** misc crossing 3, further down, has none below it, so they lie between the two.
- **Reviewers moved two beaver dams into this file on purpose.** Modelled crossings 12600461 (Tezzeron Creek, LTRE) and 20000182 (TAKL) are fixed to `NONE` in both bundles, with the note "Adding as Beaver dam in Anthropogenic barriers fix table". link applies the `NONE` and not the misc row, so today it holds no crossing at either place.
- **The bundle copies are bcfishpass's file at its head** (`bcfishpass` and `default`, 42 rows). `default_extrabreaks` and `default_rearbreaks` hold an older copy with the Lower Nicola weir upstream has since removed as a duplicate of a CABD dam.
- **bcfishpass gives the natural rows the feature type `ROAD, RESOURCE/OTHER`,** so they count as resource-road barriers in its summaries. An open upstream issue raises it; nobody has answered.

## Code read

- `.lnk_crossings_union()` (`R/lnk_crossings_union.R`) has three branches. Every reader of `crossings` after it is source-blind (breaks, classify's labels, `barrier_rule_id`, `lnk_barriers_emit()`, the anthropogenic part of `lnk_barriers_unify()`) except `barriers_anthropogenic_unified` (`R/lnk_barriers_views.R`) and `.lnk_crossing_sources` (`R/lnk_barrier_rules.R`).
- `default`'s rules name `CABD` or `PSCIS;MODELLED_CROSSINGS`, so a misc row would match none; `bcfishpass`'s one rule is `*`.
- classify labels a crossing `barrier`, `potential`, `passable` or `unknown`, never `blocked`, so no crossing blocks access.
- A misc barrier is neither PSCIS nor a dam, so a segment whose barriers below hold no PSCIS crossing and no dam next reads `MODELLED`, and one with a PSCIS barrier further down reads `ASSESSED`. `dam_dnstr_ind` and `remediated_dnstr_ind` read the first barrier below, so a new one can end them (`R/lnk_pipeline_access.R`).
- `crossings` is not persisted; `barriers` holds only the crossings a rule selects, with the id from `aggregated_crossings_id`, and is exported.
- The weekly sync creates and merges a byte-drift pull request in one step with the workflow's own token, which starts no checks (PR 563: 6 seconds, no checks). Its only guard is the trial load in `R/lnk_csv_sync.R`, which resolves the token specs, and the `acc` spec calls `.lnk_barrier_rules()`.

## Issue context

**If we do it:** the misc crossings in `overrides/user_crossings_misc.csv` either reach the model as crossings or barriers, or leave the bundles, so no bundle declares a file that changes nothing. **If we never do:** four bundles declare it and four more inherit it, every run loads it, and its rows reach no output while they read to a user as part of the model.

This is move 40 of `planning/backlog.md` (#612's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 40, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 54: The misc crossings in the union, or out of the bundles

**Why here:** #611 (`.lnk_crossings_union()` has no branch for `user_crossings_misc`, so its 42 rows reach no output, while
bcfishpass inserts them into its `crossings` with source `USER_CROSSINGS_MISC`). Gate: the issue's two options,
read beside an open upstream issue in bcfishpass on how the file's ten natural obstructions (beaver dams, log
jams, a sediment plug) are typed, where bcfishpass counts them as resource-road crossings. Option 1
adds a misc source: a branch in the union, its rows staged again where the union can read them (since move 39 the
load no longer writes them), `barrier_status` from the row, an id range of its own (bcfishpass's offset,
`1200000000`, is where link numbers its CABD placeholder dams, and misc ids 3 to 5 collide), the new source in
the barrier rules' source list, dictionary and README, in `default`'s rule scopes (every rule there names
`CABD` or `PSCIS;MODELLED_CROSSINGS`, so a misc row would match none), in the `anthropogenic_unified` view, and in
the cut spec so a token moves (`.lnk_vocabulary_spec_cut()` names no crossing source today); whether the natural
obstructions go in as crossings or as natural barriers is part of the gate. It changes output in the groups the
rows sit in, so it carries its own proof there (USKE, MSKE, QUES among them) and a parity read against the
reference. Option 2 takes the file out of the four bundles that declare it, their provenance, `NOTICE.md` and
the gate's map; it moves `config_hash` for those four and the four extending `default`. Either changes what
move 17's provincial runs would build, so move 17 waits on this move. No open move fits it: move 39 is the move it
came from, move 25's barrier ingredients wait on the owner and touch `R/lnk_barriers_unify.R`, so move 25 waits
on this one, and moves 37 and 38 change a bundle and a range rule. It waits on moves 37 (`vocabulary.csv`, its
test and `RUNBOOK.md`) and 38 (the `default` family's `config.yaml` files and `RUNBOOK.md`); moves 29 (presence) and 39 (the load, the gate's map and the test
pinning the misc file to `none`), which it clashed with at the read, have merged since.

**Touches:** `R/lnk_crossings_union.R`, `R/lnk_pipeline_crossings.R`, `R/lnk_pipeline_load.R`, `R/lnk_barrier_rules.R`, `R/lnk_barriers_views.R`, `R/lnk_barriers_unify.R`, `R/lnk_vocabulary.R`, `tests/testthat/test-lnk_pipeline_load.R`, `man/lnk_pipeline_crossings.Rd`, `man/lnk_pipeline_load.Rd`, `man/lnk_barriers_views.Rd`, `man/lnk_barriers_unify.Rd`, `tests/testthat/test-lnk_crossings_union.R`, `tests/testthat/test-lnk_pipeline_crossings.R`, `tests/testthat/test-lnk_csv_sync.R`, `tests/testthat/test-lnk_vocabulary.R`, `tests/testthat/test-lnk_log.R`, `tests/testthat/test-pretest.R`, `data-raw/pretest_inputs.csv`, `inst/extdata/vocabulary.csv`, `inst/extdata/configs/dictionary_parameters_barrier_rules.csv`, `inst/extdata/configs/README.md`, `inst/extdata/configs/default/parameters_barrier_rules.csv`, `inst/extdata/configs/bcfishpass/config.yaml`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default_extrabreaks/config.yaml`, `inst/extdata/configs/default_rearbreaks/config.yaml`, `inst/extdata/configs/bcfishpass/overrides/user_crossings_misc.csv`, `inst/extdata/configs/default/overrides/user_crossings_misc.csv`, `inst/extdata/configs/default_extrabreaks/overrides/user_crossings_misc.csv`, `inst/extdata/configs/default_rearbreaks/overrides/user_crossings_misc.csv`, `research/bcfp_table_map.md`, `RUNBOOK.md`, `NOTICE.md`, `CLAUDE.md`, a new `data-raw/logs/crossings_misc_611/`

**Decided at the gate:** nothing yet; the gate is #611's option 1 or option 2.

| issue | title |
|---|---|
| #611 | .lnk_crossings_union() has no branch for user_crossings_misc, so its rows reach no output |


### #611

**If we do it:** the barriers listed in `overrides/user_crossings_misc.csv` count where bcfishpass counts them, and the file is read for something. **If we never do:** the file is declared in the bundles and loaded every run, and changes nothing, while its rows read to a user as part of the model.

## What happens

bcfishpass inserts these rows into its `crossings` table, with id `user_crossing_misc_id + 1200000000` and source `USER_CROSSINGS_MISC` (`smnorris/bcfishpass@3bd2824`, `model/01_access/sql/load_crossings.sql`). link's `.lnk_crossings_union()` builds `<schema>.crossings` from PSCIS, CABD dams and modelled crossings only, so no row reaches it. Since backlog move 39 (#604) the load no longer stages the file either, so no table reads it (the pre-run gate maps it `none`).

`lnk_load_overrides()` still reads the file. A missing file fails the load, but nothing validates its rows.

The `bcfishpass` and `default` bundles each carry 42 rows in 14 watershed groups: USKE 14, MSKE 8, MIDR 3, QUES 3, UTRE 3, BONP 2, TAKL 2, and one each in BOWR, ELKR, HORS, KETL, LTRE, SHUL and SUST. By subtype: 31 culverts, 7 beaver dams, 2 log jams, 1 sediment plug and 1 weir; 26 are `POTENTIAL` and 16 `BARRIER`.

## Options

1. Add a misc branch to the union (source and id offset for the rows, `barrier_status` from the row). The id offset bcfishpass uses, `1200000000`, is where link numbers its CABD placeholder dams (`1200000001` to `1200000005`), so choose another range. It changes output, so it needs its own proof on the groups above and a parity read against the reference.
2. Leave the misc crossings out for good and take the file out of the bundles.

Found in backlog move 39 (#609). Nothing here is posted upstream.


