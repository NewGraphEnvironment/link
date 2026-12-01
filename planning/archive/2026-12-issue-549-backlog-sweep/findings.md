# Findings — Backlog sweep 2026-12-01 (#549)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

## What the read found (2026-12-01, `origin/main` 153f6154, link 0.99.0)

- 48 open issues; the file places all but six and the sweep's own: #548, #546, #545, #542, #540, #516. None of the six carries a comment.
- **#545** (fill script): `data-raw/vocabulary_version_fill.R` line 54 calls `pkgload::load_all()`; the two internals use base R and `utils` alone (`R/lnk_vocabulary.R:57-140`); `digest` is called only by the `acc` spec (`:328`), which the fill does not reach. Premise holds.
- **#546** (closure runs): the downstream check reads `.lnk_wsg_line_deps()` (`R/lnk_wsg_downstream_check.R:699`); closure resolution is `lnk_wsg_resolve(expand = !exact)` (`data-raw/study_area_wsgs.R:54`); the variants base checks each group in error mode (`data-raw/habitat_variants_build.R:771`, `:835`). Premise holds. Split from move 19, so it may not join move 19 (ticked anyway).
- **#542** (observations table): `inst/extdata/configs/default/overrides/` holds `observation_exclusions_link.csv` and no observations file. The readers of observations: `R/lnk_presence_check.R`, `R/lnk_pipeline_prepare.R`, `R/lnk_pipeline_access.R`, `R/lnk_pipeline_break.R`, `R/lnk_pipeline_run.R`. Adjacent work in the knowledge repository: a per-stream record table from the Province's observations and the literature beside NuSEDS, and our eDNA results added to the upper Fraser coho records (open-issue search for "observations").
- **#540** (tuned thresholds on the parent gradient): carries `track:publish` (umbrella in the knowledge repository, open). Its body waits on #480 and #531; #531 merged in PR #547, so it waits on move 12 alone.
- **#548** (public read): carries `track:wedzin-webmap` (umbrella in a private repository) and `track:publish`. Infrastructure only; waits on the owner's word after budget and anomaly alerts. Split from #334 (closed).
- **#516** (kokanee): waits on the knowledge repository's open literature review telling kokanee from sockeye records (owner, 2026-11-29). Its four questions are in its body.
- **Move 23 (#535)** is claimed and parked on `535-backlog-move-23-which-crossing-and-lift`; both members free. Nothing is folded into it.
- **The research check** flags `research/accessible_km_divergence.md` (3,004 words), `research/study_area_run.md` (3,146 words) and `research/provincial_parity_2026_05_11.md` (5 issue-headed sections; HISTORICAL, left by move 24: its archive's findings table reads "neither; left"). `WORDS_MAX=3000`, `SECTIONS_MIN=3`.
- The peer issues the waiting moves name are all still open (flow method, table snapshot contract, kokanee review, publish umbrella).

## Lanes on the draft

`backlog_moves.sh lanes` on the draft after the Plan review's Touches fixes: new clashes 12–27, 12–28, 12–29, 17–26 (`CLAUDE.md`), 17–27 (`research/study_area_run.md`), 23–28, 23–29, 26–29 (`tests/testthat/test-lnk_vocabulary.R`), 28–29; each ordered in `waits on` as task_plan.md's table says. `free` on the draft offers moves 26 (lane H) and 27 (C); `unplaced` prints only #549.

## Batch sections as drafted

### 35. The vocabulary fill without the Imports floors

- [ ] Carried by move 26, #<u26>

**Touches:** `data-raw/vocabulary_version_fill.R`, `tests/testthat/test-lnk_vocabulary.R`, `CLAUDE.md`

#545 (the release step that fills `next` in `inst/extdata/vocabulary.csv` calls `pkgload::load_all()` only to
reach `.lnk_vocabulary_fill()` and `.lnk_vocabulary_read_path()`, which use base R alone, so on a host with
a dependency below DESCRIPTION's `Imports:` floors it stops after the release has bumped DESCRIPTION and NEWS).
No owner gate: sourcing `R/lnk_vocabulary.R` alone, or a convention line, is a mechanism the plan decides. It
lands before move 23's release, the next to run the fill: move 23 waits on it.

### 36. Closure runs model the groups the line rule reads

- [ ] Carried by move 27, #<u27>

**Touches:** `R/lnk_wsg_resolve.R`, `R/lnk_wsg_downstream_check.R`, `R/lnk_downstream.R`, `data-raw/study_area_wsgs.R`, `data-raw/study_area_run.sh`, `data-raw/study_area_lines.sh`, `data-raw/study_area_lines_check.R`, `data-raw/wsg_recompute_one.R`, `data-raw/habitat_variants_build.R`, `research/study_area_run.md`

#546 (a closure run resolves the outlet closure, while the recompute's downstream check reads every group the
line rule names, so a closure run into a schema that lacks them needs `LNK_GUARD_DOWNSTREAM_NOTE`; the
transitive line rule reaches 192 to 196 of 241 groups, one level 17 to 44). Split from move 19, so it joins
a move of its own. Gate: #546's three options (one level, with the override reason written for the added
groups and their outputs marked unchecked; the added groups' barriers loaded from a published export at 0.93.0
or later; a walk limited to what the focal groups' paths reach, not measured); the variants base's error-mode
check on groups whose lines depend on each other. One small closure run into an empty schema proves it. Moves 12 and 17 wait on it (the variants build; the study-area research file).

### 37. A link-owned table of fish observations

- [ ] Carried by move 28, #<u28>

**Touches:** a new `inst/extdata/configs/default/overrides/observations_link.csv`, `inst/extdata/configs/default/overrides/README.md`, `inst/extdata/configs/default/config.yaml`, `R/lnk_observation_records.R`, `R/lnk_presence_check.R`, `R/lnk_pipeline_prepare.R`, `R/lnk_pipeline_break.R`, `R/lnk_pipeline_access.R`, `R/lnk_vocabulary.R`, `tests/testthat/test-lnk_observation_records.R`, `RUNBOOK.md`, `research/species_presence.md`, `inst/extdata/vocabulary.csv`

#542 (records the provincial database does not hold, our own surveys, colleagues' data and the literature,
count in link the way bcfishobs records do, each with its source; link can take a record out today, never add
one). Gate: its shape (a bundle file beside the exclusions, or a dataset loaded beside bcfishobs) and columns;
what it feeds (the presence check only, or also the breaks, code 2 and the lifts, which moves the `cut` and
`acc` specs with every row); how a source is cited; the first row, the Duncan cutthroat sighting, whose date
and place come from the owner. The knowledge repository is building per-stream record sets from the literature
and from our own eDNA beside the Province's observations (an open-issue search for "observations" there): the
plan decides whether this table reads them or they read it. Waits on move 23, which writes
`inst/extdata/vocabulary.csv`.

### 38. Kokanee back in `default`

- [ ] Carried by move 29, #<u29>

**Touches:** `inst/extdata/configs/default/species_modelled.csv`, `inst/extdata/configs/default/species_pooling.csv`, `inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv`, `inst/extdata/configs/default/wsg_species_presence_review.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/dictionary_species_pooling.csv`, `R/lnk_observation_records.R`, `R/lnk_pipeline_species.R`, `R/lnk_presence_measures.R`, `tests/testthat/test-lnk_config.R`, `tests/testthat/test-lnk_vocabulary.R`, `inst/extdata/vocabulary.csv`, `RUNBOOK.md`, `research/species_presence.md`

#516 (source kokanee's presence column, decide its 138 review rows, model KO again: a new `acc` row). It waits
on the knowledge repository's literature review telling kokanee from sockeye records (owner, 2026-11-29, at move
22's gate), whose answers settle the four questions in #516's body. It also waits on moves 12, 23, 26 and 28, which edit its files. Gate: those four questions. It lands before
move 17 where it can, so its `acc` row does not make the provincial builds stale.

## Frozen set

#2
#20
#21
#52
#83
#115
#130
#132
#133
#169
#201
#203
#213
#224
#270
#322
#332
#335
#341
#342
#343
#346
#366
#377
#387
#389
#390
#410
#411
#418
#466
#480
#487
#490
#491
#500
#502
#510
#516
#520
#535
#537
#540
#542
#545
#546
#548
#549

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Step 6's public scan (`public_leak_scan`, class `project_repo`) reads a dated research filename such as the 2026-05-11 parity record's as a private project slug; the draft's `**Verified:**` paragraph tripped it | The paragraph names that file in words; the build writes no dated research filename into `planning/backlog.md` or an umbrella body |

## Code-check round 1 (branch, 2026-12-01)

Four findings, all verified and fixed: #335's single now says it is in flight (its own branch, tiles now, browser reads after #548); batch 32's Touches names `tests/testthat/test-lnk_vocabulary.R`, which move 23's parked plan edits, so `lanes` prints the 23–26 clash the wait rests on; the tracks line names #335 and #490 among the `track:wedzin-webmap` carriers; #554's body names move 27 beside move 17 (edited on GitHub).

## Code-check round 2 (branch, 2026-12-01)

Two findings, both verified and fixed. Move 23 was not parked: its build had committed on `535-backlog-move-23-which-crossing-and-lift` since 07:52 local, so its new wait on move 26 binds nothing it reads; #535's body gained an "Owed at the release" line (fill on a host meeting every Imports floor if it releases a `next` row before #550 merges), #550's body says so, and "parked" is gone from task_plan.md; move 23's release runs the fill only if it writes a row. Batch 37's token option edits the token pins in `tests/testthat/test-lnk_vocabulary.R`: added to its Touches (file and #552), which makes a 26–28 clash, ordered as 28 waits on 23 and 26 (it already ran after 26 through 23). Not fixed: `tests/testthat/test-lnk_log.R` pins a token too and no batch names it; it clashes with nothing.

## Code-check round 3 (branch, 2026-12-01)

Mechanism named: every fact about another move was a hand copy from a stand-in (a Touches line from the files an issue names, a state word from a label, a fact fixed in one copy). Seven findings, all fixed: batch 36 gains `RUNBOOK.md` (28 and 29 wait on 27), batch 37 gains `data-raw/snapshot_bcfp.sh` (move 15 waits on 28), #535's header names its wait on move 26 and its Touches the token test, the #335 single says claimed and parked rather than building, #552 lists every move waiting on it, move 29's wait names knowledge#304, and task_plan.md carries a "Changed after the go" paragraph over the report it keeps. Tick, coverage and scan re-run clean; every `lanes` clash is ordered.

## Code-check round 4 (enumeration, 2026-12-01)

The terminal enumeration: 15 `lanes` clashes, all ordered, no cycle; Touches identical across backlog and bodies for batches 32 and 35–38; every state word matches GitHub; no private reference. Three findings on waiter lists, fixed: batch 36 and #551 name move 29 among move 27's waiters; batch 35 names all four of move 26's waiters; #500 and #502 name the waits this pass added. Not changed: #535's "It lands before move 17", which predates this pass (moves 12, 28 and 29 also wait on 23; the Moves table is the record).
