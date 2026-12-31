# Findings — Backlog move 53: Bull trout's rearing gradient in `default` from the literature (#712)

## Read while planning (2026-12-30)

- **The seven-source read is finished.** Its issue in the knowledge repository closed on 2026-12-30 with merge commit `9abbe38e`; the register's three BT rearing values are the same there and at `d32fe530`, only the gradient's note is longer.
- **Which bundles read `default`'s thresholds file** (each loaded at link 0.127.0): `default`, `default_mad`, `default_minimal`, `default_minimal_mad`, `default_parent`, `default_xing`. `default_tuned`, `_parent` and `_xing` read `default_tuned`'s; `default_tuned_review` has its own; `bcfishpass`, `default_extrabreaks` and `default_rearbreaks` have their own and do not extend `default`.
- **wet's flow in the local database is still the load built 2026-10-24** (table comment read 2026-12-30), the one #480's `default_tuned` was built on (its `log.discharge_source` is `wet`).
- **#480's build survives:** `score480_default` and `score480_default_tuned` hold PARS (46,187 segments; `default_tuned` BT rearing 1,530 km, spawning 2,031 km, as cached), and `working_score480_pars` has its `streams`, `streams_breaks` and `streams_access`. Both were built at `7ddccb74` (link 0.105.0, fresh 0.58.0). A second variants pass at `3eda2d94` re-classified the same base and passed its digest check, so the route in Phase 2 has been run once already.
- **`score480_*` is listed as droppable on the owner's word,** so Phase 2 checks it is there first.
- **Closures at an empty schema:** PARS: LPCE, UPCE, PCEA, PARA, PARS plus CARP, FINA, KISK, LBTN, LHAF, NATR, PINE, UBTN, UHAF by the line rule. Columbia: LARL, KOTL, UARL, BULL, REVL, CLRH, ELKR plus CANO, COLR, DUNC, KETL, KHOR, KOTR, SLOC, SMAR. Minutes are each group's in the 2026-11-03 provincial run; kokanee has been modelled since, so expect more.
- **The harness takes a scratch bundle by path** (`equals_bundle` a relative directory), as #583's `default_before` did.
- **The README's PARS roll-up predates #583** (grayling's gradient and width moved), so both rows are re-taken, not BT's alone. That also settles the roll-up #583 left owed.
- **The vignette's first parameter table** hard-codes `bcfishpass`'s BT row (0.1049, unchanged) and `default`'s GR row at values from before #583. The GR row is not this move's; it is owed with the vignette's other caches after move 17.
- **No pull request was open in this repository** when this was read.

## Phase 1 (2026-12-30)

- **Full suite at the change, eight files at once: 118 files, 0 errors, 6 skips.** Five tests in `test-recompute_parity.R` (4) and `test-study_area_legs.R` (1) failed at a 1-minute load near 20 and passed when run again at a load under 8; both order events by clock time (#707). Skips: three in `test-lnk_fwapg_gate.R` (this database's fwapg predates the change they test), one in `test-lnk_review_build.R` and two in `test-pretest.R` (each needs something this host's scratch library or schema lacks).
- **The two checks fail at 0.1049:** in a copy of the tree with the old cell, "default_tuned differs from default only in ..." and "default's BT rearing gradient is the owner's 0.1349 ..." both fail (and the provenance check, on the checksum).
- **Config:** 13 bundles, tokens equal, verify clean, `config_hash` moved in exactly the ten named (twelve since round 2's fix, which corrects the description of `default_extrabreaks` and `default_rearbreaks`); both fills byte-identical; three rules bodies identical.

## Phases 2 to 5 (2026-12-31 UTC)

- **PARS on #480's base:** digest `d598f10f` reproduced; BT rearing 2,663.2 to 2,818.4 km by the vignette's own count (connection lines in). The later base gives the same 1,682.66 and 2,778.29 km by `lnk_rollup_wsg()`.
- **Measured:** `data-raw/logs/bull_trout_default_697/README.md` holds the numbers; +825.1 km of BT rearing over seven groups, nothing else.
- **Sweep for the old value:** what is left is `default_tuned`'s own, dated history, the vignette's `bcfishpass` table, #284's ladder, and unit tests that use 0.1049 as an arbitrary range.
- **README example:** `lnk_load_overrides()` returns a tibble, which prints 0.1349 as 0.135, so the example converts to a data frame.

## Kept from the build (2026-12-31 UTC)

- **#284's own two steps, 10.49 to 13.49 %, on the five held-out Columbia groups:** 35 locations found against about 82 expected (0.43), from `data-raw/logs/habitat_score_284/bands.csv` (stage any). This move's 0.47 on the same groups is a new measurement, not a copy of that one.
- **Without UARL the four other held-out groups hold 13 of about 70 expected (0.19), pooled.** ELKR alone holds 3 where about 53 would be expected at its own core rate (`columbia/model_bands.csv`).
- **`tests/testthat/test-pretest.R:774` skips in a git worktree:** it asks `dir.exists(".git")`, and there `.git` is a file. The `source-tests` job runs from a checkout, so it runs there.
- **Two test files fail under load** (`test-study_area_legs.R`, `test-recompute_parity.R`) and pass alone: #707.
- **Dry-run a trace on an existing schema pair before the long build ends:** `trace.sql` named a loop variable like a column, found in under a second that way.

## Issue context

**If we do it:** `default`'s bull trout rearing gradient rests on a number with a recorded source, and the province-wide builds of move 17 carry it. **If we never do:** those builds are made at 10.49 %, which has no recorded source, and are owed again if the value is adopted later.

Move 53 of link's backlog, [`planning/backlog.md`](../blob/main/planning/backlog.md). Start it with `/planning-init <this issue>`: one phase per batch, one PR. `/gh-pr-merge` ticks the move on merge. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 53, and places it nowhere in the backlog file.

**Waits on:** no other move.

## Batch 72: Bull trout's rearing gradient in `default` from the literature

**Why here:** one threshold cell and one measured build, before move 17's provincial runs, which would otherwise be built at the old value and owed again

**Touches:** `inst/extdata/configs/default/parameters_habitat_thresholds.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `README.md`, `tests/testthat/test-lnk_config.R`, `research/habitat_baselines.md`, `research/habitat_thresholds.md`, `research/habitat_scoring.md`, `research/README.md`, `data-raw/habitat_score/README.md`, a new `data-raw/habitat_score/variants_697.csv`, a new `data-raw/habitat_score/wsg_roles_697.csv`, a new `data-raw/logs/bull_trout_default_697/`, `vignettes/pars-habitat-connectivity.Rmd`, `data-raw/wsg_vignette_data.R`, `inst/vignette-data/pars_tuned.rds`, `inst/vignette-data/pars_tuned.gpkg`, `man/figures/readme-pars.png`, `RUNBOOK.md`, `CLAUDE.md`

#697 (BT `rear_gradient_max` 0.1049 to 0.15 in `default`, exactly 0.15 and not 0.1549; the other two rearing values and
spawning stay). The value reaches `default`, `default_minimal`, `default_parent`, `default_mad` and
`default_minimal_mad`, which read `default`'s thresholds file. `default_tuned` and the three bundles that extend it keep
0.1049, knowledge's fitted value, which the fill copies over `default`'s: tried on a copy, the fill writes both tuned
files byte for byte as they are. `config_hash` moves for all nine, since each hashes `default`'s `config.yaml`, which
holds the thresholds file's checksum. No output token moves. In `tests/testthat/test-lnk_config.R` the table of the cells
where `default_tuned` departs from `default` gains this one, and `default`'s three bull trout rearing cells are held to
the knowledge repository's register in a check of their own, since the register has no spawning row for the species.
The PARS vignette compares the two bundles' bull trout rows as it builds, and stops once `rear_gradient_max` differs. Its
check, its "Four bull-trout cells" sentence, its cached km and the README figure all change here, so PARS is one of the
groups measured, with `default` and `default_tuned` classified on one segmentation, and `data-raw/wsg_vignette_data.R`
and `data-raw/readme_figure.R` run after it. Three things to know before that build:
(1) `default_tuned` reads wet's flow, and #687 has that table reloaded before any new build that reads it (batch 25). Its
own thresholds do not move here, but the vignette compares the two bundles on one segmentation, and its cache is from a
build at link 0.105.0. So the plan first settles whether `default_tuned` is built again. If it is, #687's reload comes
first, with batch 25's steps for the old table and what they stop. The gradient's share is read from `default` built at
the old value and at 0.15 from one commit, never from new km against the cached ones.
(2) `data-raw/wsg_vignette_data.R` names its two source schemas in `tuned_schemas`, scratch ones from #480. Point that
line at the new build first: left alone, it caches the old km again with no error.
(3) The script also rewrites the other four files in `inst/vignette-data/` from whatever the persist schemas hold that
day. Commit only the two `pars_tuned` files, and restore the four.
`README.md` prints `default`'s bull trout row, 0.1049 among its values, and PARS km measured at the old value, and
`RUNBOOK.md`'s comparison of the two size models in PARS was measured there too.
Gate, in the owner's words: should the default maps show bull trout rearing in streams up to 15 % steep, instead of about
10.5 %? The published evidence reads both ways: #697 lists it, for 15 % and against it, and the plan puts that list to
the owner as it stands there, with no summary of it here. link's own check against fish records (`research/habitat_scoring.md`)
supports about 13.5 % and not beyond (8 locations found where 25 were expected), counting bull trout and Dolly Varden
together; for bull trout alone it does not settle going past 10.5 %. Yes; no; or wait for the knowledge repository's
open read of seven more sources, and then whether move 17's builds wait too.
What each answer does here: a yes merges this move and frees move 17. On a no, or a wait that move 17 is not to share, a
small pull request takes 53 out of move 17's `waits on` cell and its sentence out of batch 25, since closing an umbrella
frees nothing; on a no it closes #697 and this move too, and on a wait this move's state becomes `**waiting**` on that
read. A value other than 0.15 goes into the knowledge repository's register first, since its test compares the two.
The evidence is cited at that repository's merge commit (d32fe530), not the branch commit the issue
names. `research/habitat_thresholds.md` is 13 words under the research check's limit (2,987 of 3,000), so the value's
basis goes in `research/habitat_baselines.md`, where grayling's and chinook's went.
A before-and-after build of a few bull trout groups measures what moves, as batch 43's did. Move 17 waits on this move.
Until `default` is exported again, the published maps keep drawing `default` at the old value.
Closes when `default` holds 0.15 with its basis in `research/habitat_baselines.md`, the tests and the vignette pass and
the measured build is recorded; or when the owner says no.
Members: #697.

| issue | title |
|---|---|
| #697 | Bull trout: adopt a rearing gradient limit of 15 % from the literature |

