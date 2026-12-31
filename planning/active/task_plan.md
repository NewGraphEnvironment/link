# Task: Backlog move 53: Bull trout's rearing gradient in `default` (#712)

**If we do it:** `default`'s bull trout rearing gradient rests on a number with a recorded basis, and
the province-wide builds of move 17 carry it. **If we never do:** those builds are made at 10.49 %,
which has no recorded source, and are owed again if the value is adopted later.

One batch (72), one member: #697 (BT `rear_gradient_max` 0.1049 → 0.1349 in `default`, the owner's answer;
the other two rearing values and spawning stay). One PR.

## Decided at the gate

- **Decision 1, answered by the owner (issue body, "Answered at the plan gate, 2026-12-31"; read at the
  resume, 2026-12-31 UTC):** "13.5 % (0.1349 in the file), built now in this PR. Run phases 1 to 5 at 0.1349 in
  place of 0.15 and wait on no register. Source: the owner's professional judgement from BC field experience
  with bull trout, with link's own held-out check. The province-wide runs then go at 13.5 %". What it was asked
  against is under "The question as it was asked".
- **What that changes in the plan as reviewed:** every 0.15 below is 0.1349; the register's 0.15 is a proposal
  link departs from, so it is recorded and neither stops nor tests the gradient; the third setting (13.49 %)
  is the value itself now, so Phase 3 classifies two settings; the written basis is the owner's judgement and
  link's held-out check, with the literature given for and against, never the value's source.

No plan gate ran in this pane: a `/coordinator` dispatched this `park review`, so the gate is the
coordinator's plan gate on the pushed plan. What the plan settles itself (mechanism, for the review):

- **"Wait for the seven more sources" is no longer an answer.** The batch text offers it; that read
  finished and merged in the knowledge repository on 2026-12-30 (merge commit `9abbe38e`), and its
  register still proposes 0.15. #697's body already carries what it found.
- **Evidence commit.** Where the literature is cited, it is the knowledge repository at
  `9abbe38eb1245913a5c792cd7057d65c43a5f6d8`, not `d32fe530` as the batch says: the later merge holds the
  same three values and the fuller note (the seven sources).
- **`default_tuned` is not built again, so wet's flow is not reloaded here (#687 stays with move 17).**
  The vignette needs `default` at 0.1349 and `default_tuned` on one segmentation. #480's build of both
  survives in the local database (`score480_*`, `working_score480_pars`), and `default` is sized by
  width, so only its bull trout row has to be classified again there, at the commit that build ran from,
  on fwapg's flow. `default_tuned`'s side is read as it stands: its bull trout cells have not moved.
  Building it afresh would read wet, and #687 puts a reload first, which in turn stops the review
  grades being remade.
- **The gradient's share is measured apart from that,** from `default` at both values on one base built
  at this branch's commit (Phase 2). No new km is compared with a cached one.
- **Groups measured:** PARS (the vignette's and README's) and seven Columbia groups (ELKR, BULL, REVL,
  UARL, CLRH, KOTL, and LARL as closure only). The Columbia set costs one base whether one or six
  groups are focal. Five of the six (all but KOTL) are held-out groups of #284's test, so this reads
  the same fish records again: a second look, not new evidence (review). Two builds, run side by side: 14 groups (40 min of
  modelling in the 2026-11-03 provincial run) and 15 groups (56 min).
- **`cw` only.** `default_mad` and `default_minimal_mad` take the value too, but both read wet, so
  what it moves under `mad` is not measured here and the write-up says so.
- **Bundles, counted again:** `default_xing` landed after the batch was written and also reads
  `default`'s thresholds file. So the value reaches six bundles (`default`, `default_minimal`,
  `default_parent`, `default_mad`, `default_minimal_mad`, `default_xing`), and `config_hash` moves for
  ten (those and the four `default_tuned*`), not five and nine.
- **Checksums by hand,** as #583 did: the provenance script would also move `bcfishpass`'s entries.

## The evidence, as #697 lists it

Copied from #697's body on 2026-12-30; only its citation links are left out (they are there).

- **For 15 %.** Isaak et al. 2015 cut their stream network at 15 % because under 1 % of the species occurrences in their fish database were steeper. Bull trout were found to 14.5 % in the Morice, 15.6 % in Montana's Bitterroot streams (Rich et al. 2003) and about 16 % in Idaho's Boise basin (Dunham and Rieman 1999).
- **Against it, lower.** Two papers read Idaho's bull trout as rare or absent above 10 %, which `link`'s habit writes as 10.49 %: Hagen 2008 and Rich et al. 2003, both citing Rieman and McIntyre 1995 and Dunham and Rieman 1999. Neither original states that limit; the first plots no bull trout above 10 %, and the second, which includes the first's patches, plots them in six reaches from about 11 to 16 %. In one Northwest Territories watershed, fitted juvenile occupancy peaks near 5 % and nears zero at 10 %, where its author says the models did poorly (Mochnacz 2021). Isaak et al.'s cut keeps nearly every record; it does not test where young bull trout stop, and about 95 % of the juvenile sites in their data are at 12 % or less. Hagen 2008 also puts adfluvial production in the Arrow Lakes tributaries at 7 % or less. `link`'s own observations have a 95th percentile of 12.5 % for bull trout and 13.1 % pooled with Dolly Varden, all life stages.
- **`link`'s own held-out test reads both ways** (`research/habitat_scoring.md`, step 5). On eight groups not used to set the number, bull trout and Dolly Varden records, counted together, turned up in the streams added from 10.49 to 13.49 % at 0.60 to 0.71 of the core rate, so both steps were taken. The step from 13.49 to 14.49 % was not: 8 records where about 25 were expected. Without the two Babine groups, where the records are nearly all Dolly Varden, the first two steps read 0.49 and 0.40, under the bar of 0.5 (recomputed from the committed `bands.csv`). So it stops short of 15 %, and for bull trout alone it does not settle whether to go past 10.49 %.
- **Against it, higher.** Washington's 2019 fish passage manual gives 20 % as the upper limit of rearing, as expert judgement, and there are sightings to 30 %.
- **Seven more sources, looked for in the knowledge repository, do not settle it.** Isaak et al. still used 15 % in 2022, on patches from the same network, so it is the same evidence and not a second source. Studies that compared reaches with and without bull trout split. Steeper reaches held them less often in Montana's Bitterroot streams, in Glacier National Park and in Alberta's Kakwa River. Gradient made no difference in the two Boise basin papers, nor at 56 tributary sites in BC, which were picked as good bull trout habitat, so that test is a weak one. The proposal stays 15 %.

The knowledge repository also records that the owner weighed the 10 % reading of the Idaho studies and
kept 15 % on 2026-12-28, before the Northwest Territories curve and link's own test were read.

## Phase 1: `default`'s bull trout row (batch 72, #697; one commit)

- [x] Before building: the backlog's members re-check for batch 72, as /planning-init step 4 gives it
- [x] Read the owner's answer in the issue body's last `### Answered at the plan gate`; record it under "Decided at the gate"
- [x] Re-read the register at `9abbe38e` (`inst/method/baselines.csv`): BT rearing reads 0.15 (a proposal the owner departed from), 1.5 and 0.021
- [x] Before the edit, record in `data-raw/logs/bull_trout_default_697/config_before.csv` every shipped bundle's `config_hash`, four tokens and `lnk_config_verify()` result (the shape of `data-raw/logs/grayling_default_580/config_check.R`, but over every directory under `inst/extdata/configs`: that script names 8 bundles; expect 13 rows)
- [x] `inst/extdata/configs/default/parameters_habitat_thresholds.csv`: BT `rear_gradient_max` 0.1049 → 0.1349 and nothing else (`git diff --word-diff` shows one cell)
- [x] `inst/extdata/configs/default/config.yaml`: that file's `checksum:`, its `source:` text (BT's rearing gradient, the owner's judgement with link's held-out check, #697) and `synced:`; `shape_checksum` stays
- [x] `config_after.csv` the same way: tokens equal in all 13 bundles, `config_hash` moved in exactly the ten named above, verify clean in all 13
- [x] Both fills to temporary files, each `cmp` equal to its committed file: `Rscript data-raw/thresholds_knowledge_fill.R --out=<tmp1>` (`default_tuned`) and `Rscript data-raw/thresholds_knowledge_fill.R --underpowered=WCT_rear --out=<tmp2>` (`default_tuned_review`; without the flag its cutthroat cells differ)
- [x] Rules unchanged: `lnk_rules_build()` to a temporary file for `default` and the top-level sample; bodies equal below the `# Generated:` line (BT's `rear_wetland_flow` is `stream`, so no gradient is baked in)
- [x] Tests in `tests/testthat/test-lnk_config.R`: the "differs from default only in" table gains `BT,rear_gradient_max,0.1349,0.1049`, and its title still tells the truth; a check of its own holds `default`'s BT rearing gradient at the owner's 0.1349 and its other two rearing cells to the register at `9abbe38e`, and says where the gradient departs from it. Both seen to fail with 0.1049 put back
- [x] `inst/extdata/configs/default/README.md`: a bullet beside grayling's and chinook's, and the thresholds row of its file table; `inst/extdata/configs/default_tuned/README.md` and its `config.yaml` description read again (they state 0.1049 as `default_tuned`'s own, which stays true)
- [x] The whole suite green, its files run six at a time, one R process each (about 9 min against 16 to 22 in one process); every failure and skip listed (`findings.md`)

## Phase 2: `default` at 0.1349 on #480's segmentation (first, since only this can raise a new question)

- [x] Two scratch R libraries, each filled with `R CMD INSTALL -l <lib>` from a worktree of the tag (`pak` would add other packages): the new one holds link's pins (fresh 0.62.0, crate 0.28.0, gq 0.25.2), the old one fresh 0.58.0. The shared library holds fresh 0.68.0, crate 0.26.0 and gq 0.25.1 and is left alone; reported. **Set `R_LIBS=<lib>` in the environment of every command**, not `.libPaths()`: the harness's workers are new R processes and would load the shared fresh with no error. `variant_timing.csv`'s `fresh_version` proves which was used
- [x] Commit the inputs under `data-raw/logs/bull_trout_default_697/pars_480/`: the bundle `default_bt1349/` (`name: default_bt1349`; it `extends:` `default` by relative path and holds link 0.105.0's thresholds file with the one BT cell at 0.1349) and `variants.csv` (the `default` row, and `default_bt1349` stepping from it with `equals_bundle` its path)
- [x] In a detached worktree at `3eda2d94` (#480's second variants pass), copy that directory in at the same path (untracked there, and outside what its clean-tree check reads), with #480's `base_habitat_digest.csv` in it, and run `Rscript data-raw/habitat_variants_build.R --base=default --step=variants --wsgs=PARS --only=default_bt1349 --variants=<that variants.csv> --roles=data-raw/habitat_score/wsg_roles_480.csv --prefix=score480_ --out=<that directory>` with the old library. About 10 min. It writes `score480_default_bt1349` and the scratch working schema only
- [x] What licenses it: the harness re-classifies PARS with that commit's `default` first and stops unless the digest equals #480's (`d598f10f...`). If it stops, or `score480_*` is gone, do not build `default_tuned`: write the choice (reload wet's flow now, or leave the cached km and maps at the old value and say so on the page) under `## Open decisions`. Phases 3 and 5 go on, and so do the parts of Phase 4 that read the bundles and not the cache: the vignette's check, its cell count and the README's printed row, without which the vignette cannot build
- [x] Copy the log, `built.csv`, `stamp_build.txt` and `variant_timing.csv` back into the branch and commit them, so the cache's source is in git

## Phase 3: what it moves, one commit, two builds side by side

- [x] Commit the inputs first: `data-raw/habitat_score/variants_697.csv` (`default`; bundle variant `default_before` at 0.1049, stepping from it), `wsg_roles_697.csv` (BT: ELKR, BULL, REVL, UARL, CLRH `held_out`; KOTL, PARS `in_sample`, as in #284), and the bundle `data-raw/logs/bull_trout_default_697/default_before/` (`extends:` the branch's `default` by relative path, with `origin/main`'s thresholds file), plus the row for it in `data-raw/habitat_score/README.md`
- [x] Build from a detached worktree at that commit, so edits here do not mark it dirty. Check first: free disk (about 13 GB of schemas expected), the 1-minute load, and that no other session is modelling
- [x] Start both detached, with the new library, the same `--base=default --variants=data-raw/habitat_score/variants_697.csv --roles=data-raw/habitat_score/wsg_roles_697.csv --jobs=2`, and each its own rest: `--wsgs=PARS --prefix=score712p_ --out=data-raw/logs/bull_trout_default_697/pars` and `--wsgs=ELKR,BULL,REVL,UARL,CLRH,KOTL --prefix=score712c_ --out=data-raw/logs/bull_trout_default_697/columbia`. Each base models one group at a time, so this is two groups at once on the database. If the load holds above the core count, let one finish first. Wait on each run's own end marker, with a deadline
- [x] Both logs end "build ... done", every focal group settled in error mode (`base_recompute.csv`), segments and access equal by the harness's own checks
- [x] `km.sql` → `km.csv`: spawning and rearing km (connectors out, by `lnk_rollup_wsg()`'s rule) per focal group and species at both values. Expected: only BT rearing moves, up on balance in every group. (The review's scale figures were for 10.49 to 15 %, so they are upper bounds: 217 km in PARS, 303 in KOTL, 295 in ELKR, 144 in BULL, 140 in UARL, 119 in CLRH, 62 in REVL)
- [x] `trace.sql` → `trace.csv`, `trace_other.csv`: every changed flag of every species, classed by whether its segment's gradient lies in (0.1049, 0.1349]. Those outside are many (101 of 422 km in #284's first step) and are explained by class, not one by one: joined to spawning by the change, dropped where clusters merged (a little BT rearing lost is expected), lake or wetland line; the query leaves none unclassed. Any other species, or BT spawning, moving is a stop. Mapping codes are not counted: the harness builds none, and its table is empty
- [x] `habitat_variants_score.R` on each, with the same `--base`, `--variants`, `--roles`, `--wsgs`, `--prefix` and `--out` as its build (without `--wsgs` it stops on the other half's groups). Against `default`, `default_before`'s `removed` band is 10.49 to 13.49 %, #284's two steps taken together. Report found, expected and the ratio for the five held-out Columbia groups and, apart, for PARS and KOTL. Only the unadjusted ratios go beside #284's: this score adjusts by stream order, #284 by elevation. It is reported, and decides nothing: the owner has answered
- [x] Copy both `--out` directories from the worktree into the branch before the worktree goes
- [x] `lnk_stamp()` output, commands, logs and CSVs committed with a `README.md` indexing them

## Phase 4: the vignette, the README and its figure

- [x] Cross-check: BT spawning and rearing km in PARS in `score480_default_bt1349` against `score712p_default`, both by `lnk_rollup_wsg()` (the vignette's own km count lake connection lines, about 1.5 % more). Report the difference (the later build also breaks streams for kokanee); over 1 % is explained before going on
- [x] `data-raw/wsg_vignette_data.R`: `tuned_schemas` points `default` at `score480_default_bt1349`, the config-name check takes `default_bt1349`, and the comment and the cached `builds` say what each side is
- [x] Run it, commit only `inst/vignette-data/pars_tuned.rds` and `pars_tuned.gpkg`, and restore the other four from git (`git status` shows two files). `default_tuned`'s km equal the old cache's to the digit; `default`'s spawning too
- [x] `vignettes/pars-habitat-connectivity.Rmd`: the `setequal(moved, ...)` check gains `rear_gradient_max` and a check of both values; "Four bull-trout cells" becomes five, with a sentence on the gradient and its source; the map caption and lead-in still say what the map shows. The first parameter table is `bcfishpass`'s for bull trout and does not move
- [x] `Rscript data-raw/readme_figure.R`; read the PNG at its published width
- [x] `README.md`: the printed BT row (0.1349) from a real run; the PARS roll-up re-taken with the README's own call on `score712p_default`, both species' rows; the figure's caption and alt text checked against the new figure
- [x] Install the branch in the new scratch library, then build the article and the README page there; both finish, and the numbers in the text match the tables

## Phase 5: the record and the release text

- [x] `research/habitat_baselines.md`: BT's row, what it rests on (the owner's judgement, link's held-out check), the literature for and against it and that the register proposes 0.15, what Phase 3 measured, and that `mad` was not; its header and `research/README.md`'s row
- [x] `research/habitat_thresholds.md` (13 words under the 3,000 limit, so no net growth): the BT row of the knowledge table (`default` 0.1349, `default_tuned` 0.1049), the BT row of the later table, the note over the #480 km table (its PARS BT rearing, 2,663 km, was built before this move too), and the heading and last bullet that say `default` keeps 0.1049 with no source; `research/habitat_scoring.md`: one line on where the value went. The research check passes
- [x] `RUNBOOK.md`: the `cw` against `mad` comparison in PARS says it was measured at `default`'s 10.49 %
- [x] Sweep: `git grep -nE '0\.1049|10\.49|10\.5 ?%'` outside `planning/archive`, `data-raw/logs`, NEWS history and the frozen `bcfishpass`, `default_extrabreaks` and `default_rearbreaks` copies; each hit left is `default_tuned`'s or dated history, listed in `findings.md`
- [x] `NEWS.md` bullet under the development heading, no version change; PR body `Bump: minor`
- [x] `CLAUDE.md` status block: what landed, what is owed, what is not worth re-deriving
- [ ] #697's and #712's bodies say what was decided and built (0.1349), #697 retitled
- [ ] `/code-check branch`, then `/planning-archive`, then `/gh-pr-push` closing #697 and #712

## Owed at the end (reported, done after merge)

- [ ] The pre-run gate before the next provincial run, since `inst/extdata/` changed; that run re-models every `default`-family group
- [ ] The published maps keep `default` at the old value until it is exported again; the habitat review set and its tiles are rebuilt after that export
- [ ] Tell the knowledge repository `default` holds 0.1349 and why: its register proposes 0.15, and its tests skip a `proposed` row, so nothing there flags the difference, on the owner's word
- [ ] What the value moves under `mad`, from move 17's `default_mad` run
- [ ] Drop `score712p_*`, `score712c_*`, their working schemas, `score480_default_bt1349`, and the worktrees, on the owner's word

## The question as it was asked (answered, above)

1. **Should the default maps show bull trout rearing in streams up to 15 % steep, instead of about 10.5 %?** The published evidence reads both ways: #697 lists it for and against, and this plan repeats that list under "The evidence, as #697 lists it". link's own check against fish records supports about 13.5 % and not beyond (past it, 8 locations were found where 25 were expected), counting bull trout and Dolly Varden together; for bull trout alone it does not settle going past 10.5 %. You kept 15 % on 2026-12-28, before that check and a Northwest Territories study that finds few young fish above 10 % were weighed. The seven more sources being read then are in, and the proposal stayed 15 %.
   - (a) Recommended: yes, 15 %. The next default maps draw steeper streams as bull trout rearing, and the number has a recorded source. How much is added is measured after your yes; the earlier test at 13.5 % added about 6 % more rearing, and 15 % adds more. The maps tuned to fish records do not change, and maps already published do not change until they are made again. Before the province-wide model runs it can be undone by changing one number; after them, undoing it means running the province again. Those runs still wait for your word.
   - (b) no, keep about 10.5 %. The maps stay as they are and the number stays without a source. The request is closed and the province-wide runs stop waiting on it. It can be taken up again later, but runs made in between would be owed again.
   - (c) another number, such as the 13.5 % link's own check supports, with the province-wide runs waiting for it. It is first recorded, with its reason, in the shared table of sourced values, so nothing is built yet. Nothing is deleted, and it can be changed.
   - (d) another number, as (c), but the province-wide runs do not wait. They are made at about 10.5 % and are owed again for bull trout once the new number is in.
   If not answered: nothing is built, and the province-wide runs go on waiting.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: one cell in the thresholds diff; tokens equal and `config_hash` moved in
exactly ten bundles; the fill's two outputs byte-identical; both tests seen to fail at the old value; the
build moves BT rearing alone, each segment in the band or explained; the vignette builds on its own checks.
