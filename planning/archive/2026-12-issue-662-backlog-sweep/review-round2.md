# Code check, round 2: #662's backlog sweep

Reviewed at c278addf against origin/main 750690a8.

## Checklist read

**This round's prepared inputs were incomplete.** Its folder held the diff and `code-check-python.md`; its index was a 0-byte file, and the full changed files and the texts of `code-check.md`, `code-check-r.md`, `code-check-shell.md` and `code-check-spatial.md` were not there. Used in their place: round 1's index and texts (its `code-check-python.md` is byte-identical to this round's), and the changed files as they stand in the checkout, which was clean at the reviewed commit. The diff supplied equals `git diff origin/main...HEAD`.

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (tables skipped; a few very long lines read only to their first 600 characters), plus "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it" and "A link to a repo-hosted artifact must be *tracked*, not merely present"; the other 22 not read past the index.
- `code-check-shell.md`: "`gh` CLI", most of it; the other 76 not read past the index.
- `code-check-r.md`: "`R CMD build` ships every top-level directory not in `.Rbuildignore`" and "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", the second in part; the other 135 not read past the index.
- `code-check-spatial.md`: "An ogr2ogr load's column order depends on whether it was the database's first"; the other 100 not read past the index.
- The diff was read in full. Of `planning/backlog.md`: the changed parts, the 2026-12-23 `**Verified:**` block, the Moves and Order tables, batches 25 and 63 to 66, and the Singles; not the whole file.

Index (round 1's copy), diff, and changed files (from the checkout) read from file.

## Findings

- **[severity: fragile]** planning/backlog.md:1497 (batch 66's sentence on `CLAUDE.md`, and its Done when at 1498) — **this is text round 1's fix added.** It says `CLAUDE.md`'s 2026-10-20 status carries (a) and (b) too, and has only those two corrected there. The other two stale statements are in `CLAUDE.md` as well, as present-tense facts:
  - `CLAUDE.md:977`, in that same 2026-10-20 status, carries (c) and (d): "Most KO records upstream of the Peace rows sit in groups the presence table lists without KO (PCEA 63, FINA 27, FINL 22, …)" and "clears KO's threshold of 5". `default`'s overlay now marks kokanee present in PCEA, FINA and FINL, and its `parameters_fresh.csv` holds 2.
  - `CLAUDE.md:665`, in the later 2026-10-31 status on the presence check, carries (c): "`default` needs 5 records since 1990 to lift a natural barrier for CH, CM, CO, PK, SK, ST, GR and KO … not changed (#427)". All eight hold 2.

  A session that takes move 50 and follows the batch meets its Done when and leaves both lines in the file every session loads, one of them in the status it has just corrected. #664's body has the same limit ("corrected on the same two points"), so both need the change. Enumerated by claim over the tracked files, leaving out `planning/`, committed logs and `NEWS.md`: beyond the places the batch already names, (a) to (d) are stated as current only on these two lines. Three other mentions of the closed tolerance issue (`RUNBOOK.md:429`, `CLAUDE.md:851`, `research/bcfp_segmentation_parity.md:97`) only name the defect family and promise no fix.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked, nothing wrong

- **Move 50.** `link_0.48.0.tar.gz` is 7,396,008 bytes, added by 01686c904 (v0.48.0); no tracked file outside `planning/` names it; `.gitignore` has no pattern for it. All four stale statements are in `research/access_columns.md`, and `RUNBOOK.md` §3 points at the closed issue as a possible fix. fresh closed that issue as not planned on 2026-12-03. The overlay has 129 kokanee rows, all present.
- **Move 49.** The NAMESPACE at fresh v0.62.0 (2026-12-23) exports the three functions, v0.61.3's does not, and v0.63.0's still does. Its notes say no existing function changes in 0.62.0, and that default output is unchanged in 0.63.0. #654 names v0.62.0 as the floor and tag. #657 no longer says waiting.
- **Move 17.** Batch 25, #502 and #510 agree that PR #663 comes first and that each host's reload follows its release. The Moves cell names only the operator's word; that is the choice recorded at the gate, and batch 25 and #502 both carry the pull request.
- **PR #663.** Open and mergeable, three checks passed, lists #661 as what it closes, and numbers the rows by `cabd_id`.
- **GitHub bodies against the file.** Touches are equal for batches 64, 65 and 66. Batch 25's differ only by the older path #502 quotes to say it was narrowed.
- **Parser.** `next` gives #656; `free` gives #656, #657 and #664; all six open or waiting moves tick on a copy; no move waits on a pull request by its state cell. Of the frozen 29, and of today's 30 open issues, only #662 is unplaced. `lanes` now prints four `UNORDERED` clashes: the three on `RUNBOOK.md` that `progress.md` records, and 17 with 50 on `CLAUDE.md`, which round 1's fix added. None is a wait.
- **`progress.md` and "Decided at the gate".** Main has not moved from 750690a8; fresh's two releases, the four issue edits, the replaced bullets and round 1's three rewordings match their sources. How many options the owner was shown has no source here and was not checked.
- **Private text.** The added lines were searched for addresses, home paths, remote-login commands, email addresses, credentials and ports: none found.

## Outside this diff

- Batch 66 (a) asks for a check of the unfinished `default` run of 2026-12-16 only. #636 also records a province-wide `default` run about a week before it that finished every group, so 2026-11-03 may not be the last full rebuild. Neither issue says which schema either run wrote to. It does not change the correction, only the date the re-read should look for.
