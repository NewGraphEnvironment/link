# Code check, round 3 (the enumeration round): #662's backlog sweep

Reviewed at 9fa29c85 against origin/main 750690a8.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (tables skipped), plus "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it" and "An assertion that matches an interpolated value cannot see the claim around it"; the other 22 not read past the index.
- `code-check-shell.md`: "`gh` CLI", most of it; the other 76 not read past the index.
- `code-check-r.md`: "`R CMD build` ships every top-level directory not in `.Rbuildignore`", and "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it" in part; the other 135 not read past the index.
- `code-check-spatial.md`: "An ogr2ogr load's column order depends on whether it was the database's first"; the other 100 not read past the index.
- The index was read in part (its R half and the convention's copy of the rest). The diff was read for `planning/backlog.md` in full and equals `git diff origin/main...HEAD`; the plan files were read in part. Of the changed files, the changed parts of `planning/backlog.md` and the sections beside them were read, not the whole file.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:435 (the Order row for batch 66), and the same words in #664's body under batch 66, "Why here" — both still give the batch's size as "one research file and one pointer to a closed issue". That was the batch before rounds 1 and 2. It now also corrects four statements in `CLAUDE.md`'s 2026-10-20 status and one in its 2026-10-31 status (lines 1486, 1497 and 1498; #664's Touches and Done when). **Not text a round reworded: the two copies the fixes did not reach.** A session sizing the move from the table or from "Why here" plans for one file and a pointer, against a Done when that names three files. "No code moves" beside it still holds.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** planning/backlog.md:1497 (batch 66's sentence on `CLAUDE.md`) — **this is text already reworded twice, by rounds 1 and 2.** It lists where `CLAUDE.md` states (a) to (d), and the list is one short. `CLAUDE.md:1209`, in the 2026-10-06 status on #307, says "Only NATR and PARS hold all four species, so NATR is the one-WSG check" (BT, GR, KO and RB). That follows from (d)'s old kokanee presence and is false since #553: by `default`'s presence table with its overlay, 14 groups hold all four (ELKR, FINA, FINL, FIRE, INGR, INKR, LOMI, NATR, OSPK, PARA, PARS, PCEA, TOOD, UPCE). The consequence is small: NATR still works as a check. It is a consequence of (d), not a repeat of its words, so it may be judged outside the batch. A session following the two statuses named would leave it.
  - **Rule:** code-check.md "Documentation Staleness"

### The mechanism

One fact is written in several places, and each fix corrected the copy the finding named, then wrote down a new hand-kept list of where the copies are. The list is itself a claim, so the next round found it short: round 1's list missed two statements, round 2's misses one, and the batch's own size, copied into two other places, was not on any list.

It reaches these places, and no others in the set below:

1. planning/backlog.md:435 and #664's "Why here" for batch 66 (first finding).
2. planning/backlog.md:1497 (second finding).

A remedy that ends it: let line 1497 state the rule and give its places as known examples, for instance "correct every present-tense statement in `CLAUDE.md` that repeats or rests on (a) to (d); known at lines 665, 974, 977, 979 and 1209". The Done when at 1498 and #664's Done when already state the rule and need no change.

## Enumeration

The set has 65 members: 49 sentences, clauses or table cells (43 the branch adds or changes in `planning/backlog.md`, 6 rows covering the body of #664), and 16 rows of places in the tracked files (outside `planning/` and `data-raw/logs/`) that state or come near (a) to (d). The long `**Verified:**` sentence is split into its clauses. Verdicts on the 49: 45 hold, 1 is not checkable here, and 3 are wrong (25 and 47 are one claim in two copies; 40 is wrong only as a full list).

### `planning/backlog.md`

| # | first words | source read | verdict |
|---|---|---|---|
| 1 | "2026-12-23 against 29 open issues" | the open list today: 30, one of them #664, filed by this pass | holds |
| 2 | "a read of the three open issues the file did not place" | #658, #660, #661: no comments on any; none in main's copy of the file | holds |
| 3 | "each premise against `origin/main` (750690a8, link 0.114.1)" | `git rev-parse`, `DESCRIPTION` on main | holds |
| 4 | "four requests for the snapshot script's own CABD URL" | the plan session's measurement, not repeated by instruction; #661 records three of the same kind | not checkable |
| 5 | "`cabd_load()` … numbers them as they arrive" | `data-raw/snapshot_bcfp_lib.sh` on main: `SELECT ogc_fid, geom … ORDER BY ogc_fid` | holds |
| 6 | "while `.lnk_table_content_md5()` hashes that number" | `R/lnk_artifact.R:560`: `t::text` over whole rows | holds |
| 7 | "so #661 is open and can stop any run on more than one host" | #661 | holds |
| 8 | "PR #663, open with its checks green" | the PR: open, three checks passed, closes #661; its diff numbers rows by `cabd_id` | holds |
| 9 | "`link_0.48.0.tar.gz` (7.4 MB) is tracked at the root" | 7,396,008 bytes; added by 01686c904; `git grep` on main finds no mention | holds |
| 10 | "while `R CMD build` leaves a package's own earlier builds out" | `tools:::.build_packages`, its `<package>_[0-9.-]+` exclusion | holds |
| 11 | "`research/access_columns.md` still calls `fresh_default` unsettled" | the file, "Which schemas are settled" | holds |
| 12 | "points at a tolerance issue fresh closed as not planned" | the fresh issue: closed, not planned, 2026-12-03; `RUNBOOK.md:554` | holds |
| 13 | "gives a lift threshold of 5 records where `default`'s … holds 2" | the file, two places; `parameters_fresh.csv` GR and KO | holds |
| 14 | "open work in the other repositories on these subjects" | the three searches, run again: both named items are among the results | holds |
| 15 | "the infrastructure repository's scheduled provincial runs, stopped" | the run's open issue: the stop at the host pre-flight and its cause; the hold until the release was read by round 1, not re-read here | holds |
| 16 | "and crate's table snapshot contract" | crate#66, open | holds |
| 17 | "fresh v0.62.0 (2026-12-23) exports the three functions" | the release date; NAMESPACE at v0.61.3 (none), v0.62.0 and v0.63.0 (all three) | holds |
| 18 | "crate's contract (move 15), fwapg's decision … and fresh's move" | crate#66 and fwapg#36 open; link #366 and #203 open; fresh's move itself was read by round 1, not re-read here | holds |
| 19 | "move 48 is claimed, its plan parked on its branch" | #656's in-flight label; its branch on origin | holds |
| 20 | "the research check (2 files flagged …)" | the check over `research/`: `access_columns.md` on age, the 2026-05-11 record on sections (`README.md` is flagged only when passed by name) | holds |
| 21 | "the pass's own issue, #662 · one umbrella filed" | #662, #664 | holds |
| 22 | Moves row 49, "open: fresh v0.62.0 exports" | as 17; #657 says the same | holds |
| 23 | Moves row 50, "65, 66: a built package out" | #664; the parser reads it as open, lane V, and `free` lists it | holds |
| 24 | Order row 65, "one file and one ignore line" | batch 65 | holds |
| 25 | Order row 66, "one research file and one pointer" | batch 66 at 1486, 1497 and 1498 | **wrong** (first finding) |
| 26 | Order row 66, "no code moves, so it and batch 65 share" | batch 66's Touches: documents only | holds |
| 27 | "PR #663 (#661, …) merges before it too" | #502 (its waiting line and batch 25), PR #663 | holds |
| 28 | "and #510's `snapshot_bcfp.sh --force` … comes after its release" | #510's third box; PR #663's note that earlier digests match none recorded after | holds |
| 29 | "#660 (a 7.4 MB built package is tracked" | #660; `.gitignore` has no pattern for it | holds |
| 30 | "Remove the file and ignore `link_*.tar.gz`" | #660's fix | holds |
| 31 | "`R CMD build` already leaves" | as 10 | holds |
| 32 | "The copy in history stays, as the issue says. Gate: none" | #660 | holds |
| 33 | Batch 65, "Done when: the file is out" | the pattern matches a build made at the root | holds |
| 34 | "#658 (the research check flags the file on age" | the check's output; the file's header line | holds |
| 35 | "Re-read each section against" | #658; the three R files exist; `RUNBOOK.md` §3 and §5 | holds |
| 36 | "(a) 'Which schemas are settled' lists" | the file; `research/study_area_run.md` and `CLAUDE.md` for both runs and their recomputes; #616 and #636 for the 13 groups | holds |
| 37 | "(b) the tolerance in fresh for the near-equal case" | the file, line 46; `RUNBOOK.md:554` | holds |
| 38 | "(c) the lift thresholds of 5 records" | the file, lines 50 to 52 and 76; `parameters_fresh.csv` | holds |
| 39 | "(d) kokanee's presence, given as CARP, NATR and PARS" | the file, line 75; the overlay: 129 rows, all present, CARP not among them | holds |
| 40 | "`CLAUDE.md` states all four in its 2026-10-20 status" | `CLAUDE.md:974` (a), 979 (b), 977 (c, for kokanee, and d), 665 (c) | holds for what it names; **wrong** as the full list (second finding) |
| 41 | "`research/README.md`'s row changes only if. Gate: none" | the row names the subject and none of (a) to (d) | holds |
| 42 | Batch 66, "Done when: (a) to (d) are each corrected" | the rule covers every place; #664's Done when agrees | holds |
| 43 | Single, "#661: `cabd_load()` numbers the dams" | as 5 and 8 | holds |

### #664's body

| # | first words | source read | verdict |
|---|---|---|---|
| 44 | "If we do it: … If we never do" | #660, `access_columns.md` | holds |
| 45 | "The batches and their order are in … move 50", and the split rule | the file's Moves, and "How to use this file" | holds |
| 46 | Batch 65: why here, Touches, decided, done when, member | lines 434 and 1470 to 1480 | holds |
| 47 | Batch 66, "Why here: one research file and one pointer" | #664's own Touches and Done when | **wrong** (first finding, the second copy of 25) |
| 48 | Batch 66, Touches and "the file says what the code does" | lines 1486 and 1497 | holds |
| 49 | Batch 66, "Done when: the four stale statements", and member | lines 1498 and 1499 | holds |

### The copies of (a) to (d) in the tracked files

Found by searching for each statement in several wordings (settled, tolerance and the fresh issue, record thresholds, every line on which groups hold kokanee), then reading each hit.

| # | place | states | covered by batch 66 as written |
|---|---|---|---|
| 50 | `research/access_columns.md`, "Which schemas are settled" | (a) | yes |
| 51 | `research/access_columns.md:46` | (b) | yes |
| 52 | `research/access_columns.md:50-52` and `:76` | (c) | yes |
| 53 | `research/access_columns.md:74-76` | (d) | yes |
| 54 | `RUNBOOK.md:554-555` | (b) | yes |
| 55 | `CLAUDE.md:974` | (a) | yes |
| 56 | `CLAUDE.md:979` | (b) | yes |
| 57 | `CLAUDE.md:977` | (c) and (d) | yes |
| 58 | `CLAUDE.md:665` | (c) | yes |
| 59 | `CLAUDE.md:1209` | rests on (d) | **no** (second finding) |
| 60 | `RUNBOOK.md:548` | the general rule behind (a), naming no schema | not stale |
| 61 | `RUNBOOK.md:429`, `CLAUDE.md:851`, `research/bcfp_segmentation_parity.md:97` | name the rounding family of (b), promise no fix | not stale |
| 62 | `RUNBOOK.md:723-726` | chinook's threshold of 5 "matching bcfishpass": true of the `bcfishpass` bundle, does not name `default` | not stale |
| 63 | `research/habitat_discharge_models.md:22` | kokanee in KOTL and PARS only, inside a design dated 2026-10-02 | dated record |
| 64 | `research/kokanee_presence.md:7`, `research/species_presence.md:50` | the four old kokanee cells, as dated history | dated record |
| 65 | `NEWS.md:726` | (a), in a past release's entry | dated record |

## Also checked

- **Parser.** `free` gives #656, #657 and #664; `lanes` prints four `UNORDERED` clashes (17 with 50 on `CLAUDE.md`; 48, 49 and 50 on `RUNBOOK.md`), as `progress.md` records.
- **Private text.** The added lines were searched for addresses, home paths, remote-login commands, email addresses, credentials and ports: none found.
