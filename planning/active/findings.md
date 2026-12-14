# Findings: Backlog sweep 2026-12-13 (#612)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

## What the read measured (2026-12-13, `origin/main` 5532336b, link 0.108.1)

As measured at the read. Since then move 39's build, in progress at the read, filed #611 itself and merged
(PR 614), and move 29 merged (PR 613), both after the go; the decisions' last bullet in `task_plan.md` and
`planning/backlog.md` as written record it. The lines below on move 39 being parked, and on its not filing #611,
are superseded.

- Open issues: 34. Unplaced by `backlog_moves.sh unplaced`: #611 and this sweep (#612, exempt by number).
- #611 has no comments. Its premise holds on `origin/main`:
  - `R/lnk_crossings_union.R` unions three branches, `PSCIS`, `CABD` and `MODELLED_CROSSINGS`; no misc branch.
  - `R/lnk_pipeline_load.R` lines 121-133 append the misc rows (id `user_crossing_misc_id + 1200000000L`) to
    `<working>.crossings`, the table the union drops and rebuilds.
  - `R/lnk_wsg_downstream_check.R` line 149 numbers the CABD placeholder dams `row_number() + 1200000000`, so
    bcfishpass's misc offset collides with them, as #611 says.
  - `overrides/user_crossings_misc.csv` is byte-identical in `bcfishpass` and `default`: 42 data rows (43 lines,
    the last with no newline, so `wc -l` reads 42 and `wc -l` less the header 41), 14 groups (USKE 14, MSKE 8, MIDR 3, QUES 3, UTRE 3, BONP 2, TAKL 2,
    one each in BOWR, ELKR, HORS, KETL, LTRE, SHUL, SUST); 31 culverts, 7 beaver dams, 2 log jams, 1 sediment
    plug, 1 weir; 26 `POTENTIAL`, 16 `BARRIER`. Every count in #611's body checks.
  - Declared under `files:` in four bundles: `bcfishpass`, `default`, `default_extrabreaks`, `default_rearbreaks`;
    the last two hold an older 26-row copy in 11 groups (LNIC among them; md5 a91c6534 against b113a8bc), and
    `default_mad`, `default_tuned`, `default_parent` and `default_minimal` inherit it through `extends: default`.
  - The crossing sources are named in three more places: `.lnk_crossing_sources` (`R/lnk_barrier_rules.R:121`,
    checked at line 75), the `anthropogenic_unified` view (`R/lnk_barriers_views.R:233`) and
    `R/lnk_barriers_unify.R`'s docs; `default`'s barrier rules scope every rule to `CABD` or
    `PSCIS;MODELLED_CROSSINGS`, and `.lnk_vocabulary_spec_cut()` names no crossing source.
  - The placeholders are numbered by `.lnk_dams_usa_sql()` (`R/lnk_wsg_downstream_check.R:133-149`); misc ids
    3 to 5 collide with them.
  - `data-raw/pretest_inputs.csv` line 129 maps it, with the other crossing corrections, to `crossings`.
  - Read also by `tests/testthat/test-lnk_csv_sync.R`, `research/bcfp_table_map.md` and `RUNBOOK.md`.
- #611 says "Since backlog move 39 (#604) the load no longer stages the file". Move 39 (#609) is parked on its
  branch (`609-backlog-move-39-the-crossings-csv-read-d`, baseline commit only, no PR), so that sentence reads
  move 39's planned change: #611 waits on it.
- #611's last line, "Found in backlog move 39 (#609)", names the move it came from, so by the sweep's rule it joins
  a move other than 39, even though its files match.
- Peer repos (`gh api search/issues`, `crossings misc`, open issues and PRs): none in fresh, crate or the
  knowledge repository; in the fork of bcfishpass one open issue, on the USA dam placeholders that stopped being
  barriers in its v0.7.7, whose id range is the one #611's option 1 must avoid. Upstream bcfishpass
  (`repo:smnorris/bcfishpass is:open user_crossings_misc`): two open issues, that one's upstream counterpart and
  the maintainer's own (2026-12-09), that the file's natural obstructions get a road-crossing feature type and
  belong in a natural-barrier table. (The first search, for `crossings misc` with the upstream repo, was misread as
  none; the Plan review's search found them.)
- Move 39's parked plan leaves the misc branch to "its own issue", placed at the next sweep, and its Phase 4 files
  it from a draft; #611 was opened after the park commit and is that issue, so move 39 must not file it again.
- Claims: move 39 (#609) and move 29 (#553) carry `in-flight`; #608, #601, #537, #500, #502 do not; #611 none.
- Crate's self-describing snapshot contract issue, which move 15 waits on: still open.
- Research check: one file flagged, `research/provincial_parity_2026_05_11.md` on `sections` (words 2,412). Four
  earlier passes left it as a historical record move 24 left as it is; this pass does the same and proposes no
  issue.

## Lanes (draft run, `BACKLOG_ROOT` set)

New clashes the draft makes, each answered by a `waits on`:

- 17 and 40: `CLAUDE.md` (move 17 waits on 40 under the open decision's (a); 40 waits on 17 under (b))
- 25 and 40: `R/lnk_barriers_unify.R` (move 25, waiting on the owner, waits on 40)
- 29 and 40: `default`'s `config.yaml`, `vocabulary.csv` and its test, `RUNBOOK.md` (40 waits)
- 37 and 40: `vocabulary.csv` and its test, `RUNBOOK.md` (40 waits)
- 38 and 40: the three `default` family `config.yaml` files, `RUNBOOK.md` (40 waits)
- 39 and 40: `R/lnk_pipeline_load.R` and its Rd, `data-raw/pretest_inputs.csv`, `research/bcfp_table_map.md` (40 waits)

## Draft edits to `planning/backlog.md`

As drafted at the read. The build wrote them with the changes moves 29 and 39's merges and the review rounds
asked for (`review-round1.md`, `review-round2.md`); `planning/backlog.md` as written is the record.

The build writes exactly these, with `#99999` replaced by move 40's umbrella number once filed. Under the open
decision's (b), the Verified block's last clause reads "move 40 waits on move 17" instead, move 17's row is left
as it is, and move 40's `waits on` gains 17; batch 54's sentence "so move 17 waits on this move" becomes "so it
lands after move 17's provincial runs, whose groups it re-models".

1. A `**Verified:**` block inserted immediately above "How to use this file:":

```markdown
**Verified:** 2026-12-13 against 34 open issues · **Produced by:** a read of the one open issue the file
did not place (#611) and its comments (none carried any); its premise against `origin/main` (5532336b, link
0.108.1): `.lnk_crossings_union()` builds `<schema>.crossings` from PSCIS, CABD dams and modelled crossings with
no misc branch, and `.lnk_crossing_sources` (barrier rules) and the `anthropogenic_unified` view name only those
three; `.lnk_pipeline_load_crossings()` appends the misc rows (id `user_crossing_misc_id + 1200000000`) to the
table the union drops; `.lnk_dams_usa_sql()` numbers the CABD placeholder dams from `1200000001`; the
`bcfishpass` and `default` copies of `overrides/user_crossings_misc.csv` hold 42 rows in 14 groups (31 culverts,
7 beaver dams, 2 log jams, a sediment plug and a weir; 26 `POTENTIAL`, 16 `BARRIER`), `default_extrabreaks` and
`default_rearbreaks` an older 26-row copy in 11 groups, and the four bundles extending `default` inherit it;
move 39 parked on its own branch, not yet built, and its plan leaves the misc branch to its own issue, which #611
is; #611 names move 39 as where it was found, so it joins a new move; open work upstream in bcfishpass
(`repo:smnorris/bcfishpass is:open user_crossings_misc`: two issues, one that the file's natural obstructions are
counted as road crossings and belong in a natural-barrier table, one on the USA dam placeholders, whose ids share
the range #611's misc branch must avoid), and the second in the fork of bcfishpass, none in fresh, crate or the
knowledge repository; crate's snapshot contract issue, which move 15 waits on, still open; the research check (1
file flagged: the 2026-05-11 parity record on sections, a historical file move 24 left as it is) · the pass's own
issue, #612 · one umbrella filed, for move 40; move 25 waits on move 40, and move 17 waits on move 40
```

2. A Moves row after move 39's:

```markdown
| - [ ] 40 | #99999 | 54: the misc crossings in the union, or out of the bundles (1 issue) | open | L | 29, 37, 38, 39 | opus |
```

3. Move 17's row: `waits on` ends `..., 34, 39, 40` (was `..., 34, 39`), under the open decision's (a).

4. Move 25's row: `waits on` `40` (was `—`):

```markdown
| - [ ] 25 | #537 | 34: dams and barrier ingredients (2 issues) | **waiting** on the owner reading the dam-and-access issue drafted in #479's archived plan, and filing it | G | 40 | fable |
```

5. An `## Order` row after batch 53's:

```markdown
| 54 | #99999 | the misc crossings: #611 | 1 | add a misc branch to the union (the issue's option 1, with its own proof and parity read) or take the file out of the four bundles (option 2) | — | one decision on a file every bundle declares and no output reads; after move 39, which stops the load staging it |
```

6. A batch section before `## Singles`:

```markdown
### 54. The misc crossings in the union, or out of the bundles

- [ ] Carried by move 40, #99999

**Touches:** `R/lnk_crossings_union.R`, `R/lnk_pipeline_crossings.R`, `R/lnk_pipeline_load.R`, `R/lnk_barrier_rules.R`, `R/lnk_barriers_views.R`, `R/lnk_barriers_unify.R`, `R/lnk_vocabulary.R`, `man/lnk_pipeline_crossings.Rd`, `man/lnk_pipeline_load.Rd`, `man/lnk_barriers_views.Rd`, `man/lnk_barriers_unify.Rd`, `tests/testthat/test-lnk_crossings_union.R`, `tests/testthat/test-lnk_pipeline_crossings.R`, `tests/testthat/test-lnk_csv_sync.R`, `tests/testthat/test-lnk_vocabulary.R`, `tests/testthat/test-lnk_log.R`, `tests/testthat/test-pretest.R`, `data-raw/pretest_inputs.csv`, `inst/extdata/vocabulary.csv`, `inst/extdata/configs/dictionary_parameters_barrier_rules.csv`, `inst/extdata/configs/README.md`, `inst/extdata/configs/default/parameters_barrier_rules.csv`, `inst/extdata/configs/bcfishpass/config.yaml`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default_extrabreaks/config.yaml`, `inst/extdata/configs/default_rearbreaks/config.yaml`, `inst/extdata/configs/bcfishpass/overrides/user_crossings_misc.csv`, `inst/extdata/configs/default/overrides/user_crossings_misc.csv`, `inst/extdata/configs/default_extrabreaks/overrides/user_crossings_misc.csv`, `inst/extdata/configs/default_rearbreaks/overrides/user_crossings_misc.csv`, `research/bcfp_table_map.md`, `RUNBOOK.md`, `NOTICE.md`, `CLAUDE.md`, a new `data-raw/logs/crossings_misc_611/`

#611 (`.lnk_crossings_union()` has no branch for `user_crossings_misc`, so its 42 rows reach no output, while
bcfishpass inserts them into its `crossings` with source `USER_CROSSINGS_MISC`). Gate: the issue's two options,
read beside an open upstream issue in bcfishpass that the file's ten natural obstructions (beaver dams, log jams,
a sediment plug) are counted there as resource-road crossings and belong in a natural-barrier table. Option 1
adds a misc source: a branch in the union, its rows staged again where the union can read them (move 39 stops
the load writing them), `barrier_status` from the row, an id range of its own (bcfishpass's offset,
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
on this one, and moves 29, 37 and 38 change presence, a bundle and a range rule. It waits on moves 29, 37 and 38
(the `default` family's `config.yaml` files and `RUNBOOK.md`) and on move 39, whose batch 52 edits the load,
the gate's map and the test pinning the misc file to `none`.
```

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
#516
#537
#540
#553
#577
#590
#593
#598
#601
#603
#604
#605
#608
#609
#611
#612
