# Findings — Backlog sweep 2026-12-06 (#589)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What the read measured (2026-12-06, `origin/main` ea11aec8, link 0.106.0)

- **Open issues:** 46, listed twice (step 1 and step 4), the same set both times. `backlog_moves.sh unplaced` named two: #588 (filed 2026-12-05) and this issue. No member of a ticked batch is left open.
- **#588's premise holds:** `default`'s CH row reads `rear_mad_min` 0.28 (as `bcfishpass`'s does); `default_tuned`'s reads 0.75 (knowledge's fitted cell, written by `data-raw/thresholds_knowledge_fill.R`). `default`'s `parameters_habitat_method.csv` holds 188 rows, every one `cw`, so a `default` floor reaches only `default_mad`.
- **Where 0.28 is printed outside logs and archives:** the two thresholds files above, `default_extrabreaks`' and `default_rearbreaks`' older copies (`extends: ~`, left alone), `research/habitat_discharge.md` line 21 ("CH rearing 0.28 is documented (Agrawal 2005, via Sheer 2009)"), `research/habitat_thresholds.md`'s table, and `tests/testthat/test-lnk_config.R`'s table of the cells where `default_tuned` departs from `default` (`CH,rear_mad_min,0.28,0.75`; the same table holds `GR,rear_gradient_max,0.0349,0.0549`, which #580 removes). Batch 43's Touches line named neither of the last two.
- **The knowledge repository, read 2026-12-06:** the chinook baselines #588 cites merged at 05:19 UTC (merge commit cd0208c4); the grayling baselines #580 cites merged 2026-12-04 (d0dd22a0); the kokanee and sockeye literature review merged at 05:35 UTC (16d874fb), closing the issue move 29 waited on (state reason completed), with `research/kokanee_sockeye.md` and a presence rule that marks present 126 of the 137 pending `absent_recorded` rows and leaves 11 undecided (the 138th pending row, CARP, `present_unsupported`, is outside its count). Open there on these subjects: a retune of the flow thresholds on wet's discharge, a tune on link's full network, the baseline-steering measurement, and the kokanee and sockeye library housekeeping (searches: `repo:NewGraphEnvironment/knowledge is:open chinook`, `... wet discharge`, `... baselines`, `... kokanee`).
- **Outside blockers of the other waiting moves, unchanged:** crate's snapshot contract (move 15) and fresh's configurable column names (#133) and fwapg's walk decision (#366) are open; move 17 waits on the operator's word, move 25 on the owner filing the drafted issue.
- **Singles #343 and #322:** the knowledge issue that takes them over is drafted in move 12's archive (`planning/archive/2026-12-issue-480-thresholds-from-knowledge/findings.md`, "Draft: knowledge issue taking over link#343 and link#322"), not filed.
- **Research check:** 2 files flagged: `research/species_presence.md` (words, placed in batch 46) and `research/provincial_parity_2026_05_11.md` (sections, historical).
- **Lanes on the draft:** `CLASH 33 34` and `CLASH 33 29` gain `tests/testthat/test-lnk_config.R`; both pairs already wait on move 33. Free: moves 33 and 35.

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
#343
#366
#377
#389
#410
#411
#418
#466
#487
#490
#491
#500
#502
#510
#516
#537
#540
#553
#566
#573
#575
#577
#580
#582
#583
#584
#585
#588
#589

## The pass, edit by edit

Against `planning/backlog.md` at ea11aec8 (the draft this plan read, checked with `lanes` and `unplaced`). The
build makes these seven edits after step 5's re-list. Written as edits, not a diff, so these notes carry no
other repository's issue number from the file's unchanged lines.

1. Insert this paragraph, and a blank line after it, directly before the line starting `How to use this file:`:

```markdown
**Verified:** 2026-12-06 against 46 open issues · **Produced by:** a read of the one open issue the file
did not place (#588) and its comments (none carried any); its premise against `origin/main` (ea11aec8, link
0.106.0): `default`'s CH `rear_mad_min` is 0.28 and `default_tuned`'s is knowledge's fitted 0.75; every group in
`default`'s method table is on `cw`, so the floor moves only `default_mad`, which puts every group on `mad`;
`tests/testthat/test-lnk_config.R` and `research/habitat_thresholds.md` print `default`'s 0.28 beside
`default_tuned`'s 0.75, as they print GR's rearing gradient, which batch 43's Touches line had left out; the
chinook evidence #588 cites merged in the knowledge repository on 2026-12-06 (merge commit cd0208c4), and the
grayling evidence #580 cites on 2026-12-04 (d0dd22a0); that repository's kokanee and sockeye literature review
merged on 2026-12-06 (16d874fb, its `research/kokanee_sockeye.md`: a kokanee presence rule offered for link's
review), so move 29's outside wait is met; open work there on chinook's flow thresholds
(`repo:NewGraphEnvironment/knowledge is:open chinook`, `... wet discharge`: a retune on wet's discharge and a
tune on link's full network, both open), which would move `default_tuned`'s fitted cells, not `default`'s; the
research check (2 files flagged: `species_presence.md`, placed in batch 46, and the 2026-05-11 parity record on
sections, a historical file move 24 left as it is) · the pass's own issue, #589 · no umbrella filed: #588 joins
move 33, and move 29 opens

```

2. Replace move 33's row in **Moves** with:

```markdown
| - [ ] 33 | #583 | 43: grayling's and chinook's `default` thresholds from the evidence (2 issues) | open: start here | E | — | opus |
```

3. Replace move 29's row in **Moves** with (its state cell becomes `open`; every other cell stays):

```markdown
| - [ ] 29 | #553 | 38: kokanee back in `default` (1 issue) | open | E | 12, 23, 26, 27, 28, 31, 32, 33, 34, 35 | opus |
```

4. In the paragraph starting `What knowledge waits on, placed`, after `grayling's proposed \`default\` (#580)`,
   insert ` and chinook's rearing MAD floor (#588)`.

5. Replace batch 43's row in **Order** with:

```markdown
| 43 | #583 | grayling's and chinook's `default` thresholds: #580, #588 | 2 | the owner's yes to the three values (GR's two, CH's rearing MAD floor); the evidence cited at the knowledge repository's merged commits; whether GR's `spawn_mad_min` is reconverted from 3 m | — | one thresholds edit, one fill re-run and one measured build pay for both, before move 17's provincial runs |
```

6. Replace the whole `### 43.` section (heading to the line before `### 44.`) with:

```markdown
### 43. Grayling's and chinook's `default` thresholds from the evidence

- [ ] Carried by move 33, #583

**Touches:** `inst/extdata/configs/default/parameters_habitat_thresholds.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv`, `inst/extdata/configs/default_tuned/config.yaml`, `README.md`, `research/habitat_discharge.md`, `research/habitat_thresholds.md`, `tests/testthat/test-lnk_config.R`, `inst/extdata/configs/default_mad/README.md`, a new `data-raw/logs/grayling_default_580/`, a new `data-raw/logs/chinook_default_588/`

#580 (GR `rear_gradient_max` 0.0349 to 0.0549 and `spawn_channel_width_min` 4 to 3 in `default`, each value
recorded with what it rests on and its standing; the other four GR values stay). The values reach `default`,
`default_minimal`, `default_parent` and `default_mad`, which read `default`'s thresholds file. `default_tuned`
carries its own copy, written by `data-raw/thresholds_knowledge_fill.R` from `default`'s file with knowledge's
fitted cells on top (its GR rearing gradient is already 0.0549, its spawning width 4, copied from `default`), so
the move re-runs the fill and commits its file and checksum, or says why `default_tuned` keeps 4. `default_tuned`
and `default_mad` put every group on `mad`, where GR spawning is sized by `spawn_mad_min` (0.2, converted from
4 m), so the width change reaches them only if that minimum is reconverted. `config_hash` moves for every
`default`-family bundle, since each hashes `default`'s `config.yaml`, which holds the thresholds file's checksum.
No output token moves. Gate: the owner's yes to the two values; the evidence cited at the
knowledge repository's merged commit, not the branch commit the issue names; whether `spawn_mad_min`,
converted from the old 4 m width (#307), is reconverted from 3 m or kept as #580's placeholder (reconverted,
`research/habitat_discharge.md` changes too). It does not wait on that repository's open read of grayling's
FISS workbook records (owner, at this pass's go). `README.md` prints GR's values in force; the PARS vignette prints the values of its cached run, which move 12 rebuilt (PR #586).
A before-and-after build of a few grayling groups measures what moves. Move 17 waits on it, as it waited on move 32.

#588 (CH `rear_mad_min` 0.28 to 0.5 m³/s in `default`, a floor from a stream-type population in place of an
ocean-type California model, each of CH's six values recorded with what it rests on and its standing; the other
five stay, and the `bcfishpass` bundle keeps bcfishpass's 0.28). Every group in `default`'s method table is on
`cw`, so the floor moves nothing under `default`, `default_minimal` or `default_parent`: it reaches `default_mad`,
which puts every group on `mad`. `default_tuned` keeps knowledge's fitted 0.75, which the fill copies over
`default`'s. Gate: the owner's yes to 0.5; the evidence cited at the knowledge repository's merge commit
(cd0208c4), not the branch commit the issue names. `research/habitat_discharge.md`'s sentence calling 0.28
documented is rewritten. `tests/testthat/test-lnk_config.R`'s table of the cells where `default_tuned` departs
from `default`, and `research/habitat_thresholds.md`'s, print both species' `default` values, so both change with
this batch (GR's rearing-gradient row leaves the test's table once both bundles read 0.0549). A before-and-after
`default_mad` build of a few chinook groups measures what the floor moves. `default_mad`'s `README.md` says CH
carries bcfishpass's floor and that GR spawning's 0.20 m³/s is converted from `default`'s 4 m width, both stale
after this batch (`default`'s width becomes 3 m, so 0.20 is then the old width's conversion, kept or reconverted
at the gate). Both issues ask
for each value's basis and standing to be recorded; `research/habitat_thresholds.md` is 23 prose words under the
research check's limit (2,977 of 3,000), so the plan says where those records go, or trims that file. The gate
also shows, beside #580's evidence, link's own use rate against loosening GR's rearing gradient
(`research/habitat_thresholds.md`: 367 km added in PARS, 0 locations found against 48 expected).
```

7. In the `### 38.` section, replace the paragraph starting `#516 (source kokanee's presence column` (to the
   line before `### 39.`) with:

```markdown
#516 (source kokanee's presence column, decide its 138 review rows, model KO again: a new `acc` row). The
knowledge repository's literature review telling kokanee from sockeye records, which it waited on (owner,
2026-11-29, at move 22's gate), merged on 2026-12-06 (16d874fb): its `research/kokanee_sockeye.md` offers a
kokanee presence rule in link's own fields, which marks present 126 of the 137 pending rows that are groups
with kokanee records not marked present (`absent_recorded`, counted at link 0.95.1) and leaves 11 undecided; the
138th pending row, CARP (marked present with no counting record), is outside its count. It informs the four
questions in #516's body; two choices it leaves to link (sockeye records above a barrier, question 1b;
introduced kokanee, question 4), and those, the 11 undecided groups and CARP stay the owner's at the gate. That repository's open work on
its kokanee and sockeye library items (duplicates merged, scans OCRed) changes the store, not the rule, and the
move does not wait on it. It also waits on moves 12, 23, 26, 27, 28, 31, 32, 33, 34 and 35, which edit its files. Gate: those four questions. It lands before
move 17 where it can, so its `acc` row does not make the provincial builds stale.
```

## Errors Encountered

| Error | Resolution |
|-------|------------|
