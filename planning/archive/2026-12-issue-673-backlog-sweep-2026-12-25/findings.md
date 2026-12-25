# Findings — Backlog sweep 2026-12-25 (#673)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## The append

Each block goes into `planning/backlog.md` as written, `<move 51's umbrella>` replaced by the number of the issue filed for the move.

Before the line that opens "How to use this file", with a blank line after it:

```markdown
**Verified:** 2026-12-25 against 25 open issues · **Produced by:** a read of the three open issues the file did
not place (#668, #669, #671) and their comments (none carried any); each premise against `origin/main` (e1ba81b6,
link 0.115.2): `.github/workflows/sync-bcfishpass-csvs.yml` sets no `timeout-minutes`, and its last ten runs took 2.4
to 4.8 minutes, so #668 is open; `default`'s presence table leaves coho unmarked in NAZR, in the copy and the overlay,
and the tracker holds no coho row for it, so #669 is open; PR #672, open with its checks green, fixes #671 and closes
it on merge, so no move plans it again; open work in the other repositories on these subjects
(`repo:NewGraphEnvironment/knowledge is:open coho`): the pull request that writes the owner's upper Fraser coho rule
(decided 2026-12-24) into that repository's research, and a pick report that waits on #669's release; #540 waits on nothing outside this file since
2026-12-24, when its target groups were chosen (MORR, BULK, PINE and SETN); the outside waits
re-read: crate's snapshot contract (move 15) and fwapg's decision on the default downstream walk (#366) are still open,
and fresh's half of #203 is done (v0.64.0, 2026-12-24: the segment number stays per watershed group, and rows are
matched on the parent line and both measures where both tables carry them), past link's pin of v0.62.0, the latest being v0.64.1, which no open
issue here asks for; every move in move 17's `waits on` was ticked before this pass; no open move is claimed; the
research check (1 file flagged: the 2026-05-11 parity record on sections, a historical file move 24 left as it is) ·
the pass's own issue, #673 · one umbrella filed, for move 51
```

After move 50's row in `## Moves`:

```markdown
| - [ ] 51 | #<move 51's umbrella> | 67, 68: coho in the Nazko, and a timeout on the weekly CSV sync (2 issues) | open: start here, before move 17's builds | C | — | sonnet |
```

Move 17's `waits on` cell: `, 51` after `45`.

After batch 66's row in `## Order`:

```markdown
| 67 | #<move 51's umbrella> | coho in the Nazko: #669 | 1 | — | likely | one presence cell and one `acc` row, by a rule the owner decided on 2026-12-24; before move 17's provincial builds, so they carry it and `default`'s groups are re-modelled once |
| 68 | #<move 51's umbrella> | a timeout on the weekly CSV sync: #668 | 1 | — | likely | one line in one workflow, too small for a move of its own |
```

In batch 25's section, after the sentence on PR #663 that ends "since the dams' digest changes once at the first load with it.":

```markdown
Move 51 (coho in the Nazko, #669, which moves the `acc` token of `default` and the bundles that extend it) lands before it too, so the builds carry it and are not owed again.
```

At the end of three open batches' sections, whose members are in prose only, so the member check can read them: batch 23 `Members: #491.`, batch 25 `Members: #490, #510.` (#389 is closed; its province-wide run is folded in), batch 34 `Members: #201, #83.`.

Before `## Singles`:

```markdown
### 67. Coho in the Nazko

- [ ] Carried by move 51, #<move 51's umbrella>

**Touches:** `inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv`, `inst/extdata/configs/default/wsg_species_presence_review.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/vocabulary.csv`, `inst/extdata/configs/default_mad/README.md`, `inst/extdata/configs/default_minimal_mad/README.md`, `inst/extdata/configs/default_tuned_xing/README.md`, `tests/testthat/test-lnk_vocabulary.R`, `tests/testthat/test-lnk_log.R`, `tests/testthat/test-lnk_csv_sync.R`, `research/species_presence.md`, `research/habitat_thresholds.md`, `CLAUDE.md`, a new `data-raw/logs/presence_check_669/`

#669 (mark coho present in NAZR in `default`'s presence table, the one cell the owner's upper Fraser coho rule of
2026-12-24 changes: a group comes in on surveys in two or more years, or on one survey confirmed by a photo, a genetic
or an eDNA sample, and a group already in stays; the Nazko has DFO records of 1999 and 2001, weak ones, which the owner
accepted knowing it). The change is an overlay row with its reason and a tracker row: the
presence check reads the Province's observations and link's own, so it will flag the cell `present_unsupported`, and the
row takes that flag, decision `add`, issue `#669`, and a story that opens with the owner's decision. DFO's
counts do not go into `observations_link.csv`: the issue finds the overlay row enough, and a row there would feed the
breaks and the lifts and needs a stream and a measure the counts do not give. The cell is in the `acc` spec, so all
seven bundles of the `default` family take a new `acc` row (`introduced` and the old row's `retired` both `next`), the
overlay's checksum in `config.yaml` is written by hand, `config_hash` moves for the family, and the presence digest in
`test-lnk_csv_sync.R` is pinned again with the one cell named. `research/species_presence.md` states the rule for upper
Fraser coho and the new overlay counts, inside the research check's 3,000 words (2,840 now), and no longer that every flagged cell is
`keep`; `research/habitat_thresholds.md` names the token too, swapped in place, since it holds 2,997 words. The overlay reason and the
research file cite the knowledge repository's `research/coho_upper_fraser.md` at a commit on its default branch, once
its open pull request has merged; until then, at the commit #669 gives. Gate: none, the owner has decided the cell and
the rule. Done when: NAZR `co` reads `t` in the loaded table of `default` and `default_tuned`, and no other species cell
moves; a run of `data-raw/wsg_species_presence_check.R` with `--seed-tracker`,
`--out=data-raw/logs/presence_check_669` and
`--evidence=data-raw/logs/presence_check_402/evidence` (without `--out` it overwrites the dated record in
`presence_check_402/`) flags NAZR `co` `present_unsupported` and leaves its decided row
unchanged (a row it adds for another cell, on newer records, is reported and not decided here); the vocabulary resolves
for the seven bundles of the `default` family at the new `acc` token (the test has no line for `default_parent`, so it
gains one) and for `bcfishpass` unchanged; and the research check reads both research files `OK`. After the release, the
merging session gives its version on the knowledge issue that waits on it (named in #669). The check needs fresh at
link's `DESCRIPTION` pin and a local fwapg holding `fresh_default`, so the host has both before the build starts.
Members: #669.

### 68. A timeout on the weekly CSV sync

- [ ] Carried by move 51, #<move 51's umbrella>

**Touches:** `.github/workflows/sync-bcfishpass-csvs.yml`

#668 (the weekly override-CSV sync sets no `timeout-minutes`, so a stuck run holds a runner for GitHub's default six
hours). Add `timeout-minutes: 20` to its one job; its last ten runs took 2.4 to 4.8 minutes. Gate: none. Done when: the
job carries the line. After the merge, the merging session starts a run by hand from the default branch and it ends
inside 20 minutes; a red exit for shape or review drift is the sync's own result, not this change's.
Members: #668.
```

In the tracks line under `## Moves`, the text on #540:

```markdown
#540, MORR, BULK, PINE and SETN drawn on the parent gradient (groups chosen 2026-12-24; it waits on nothing outside this file, and is built after move 51, since its full and minimal builds need one `acc` token and move 51 changes it)
```

In batch 25's section, in place of the sentence that names knowledge#220 as the umbrella (closed 2026-11-29, folded into the one below):

```markdown
knowledge waits on it: its publish umbrella,
knowledge#301, which took in knowledge#220 on 2026-11-29.
```

In `## Singles`, the #661 line is replaced by the first of these (dropped where PR #672 has merged, see the plan), and the #203 line by the second:

```markdown
- #671: `verify_extra.sql` refuses a run on an estimated row count and names no table; PR #672 fixes it and closes it on merge.
- #203: a globally unique `id_segment` re-models every persist schema and changes the export key. fresh's half is done (v0.64.0, 2026-12-24): it keeps the number per watershed group and matches rows on the parent line and both measures where both tables carry them, so what is left is link's own choice, best read again when link's fresh pin reaches v0.64.0.
```

First under `## Closed and transferred`:

```markdown
- #661: closed 2026-12-24 by PR #663 (0.114.2): `cabd.dams` is numbered by `cabd_id`, so one set of dams gives one digest.
```

## What was checked on the draft

With a stand-in umbrella number: `lanes` prints one new clash, moves 17 and 51 on `CLAUDE.md`, ordered (17 waits on 51), and every other pair of open moves free; PR #672's two files overlap no move; the coverage read leaves only #673, the pass's own.

## Frozen set

#83
#201
#203
#224
#270
#332
#366
#377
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
#537
#540
#577
#668
#669
#671
#673
