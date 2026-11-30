# Code-check round 6 — merge 31cf7a66 (origin/main 0.97.0 into #534): enumeration

## Checklist read

- `code-check.md`: the 14 H3s under `## Mechanisms`, prose read in full (table rows skipped), plus "Documentation Staleness". The other 24 H3s not read (Rules that stand alone, Security, Spreadsheets and PDFs: none match a pattern this merge uses).
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" read in full (the method below uses merge-base diffs). 74 of 75 H3s not read.
- `code-check-r.md`: 0 of 134 H3s read in full (the merge changes no R code; the three files are Markdown).
- `code-check-spatial.md`: 0 of 99 H3s read.
- index, diff and changed files read from file.

## Method

- P1 = `31cf7a66^1` (branch), P2 = `31cf7a66^2` (origin/main), B = `bcd902c7` (merge base).
- For each of NEWS.md, CLAUDE.md, planning/backlog.md: the `-U0` +/- lines of `git diff P1 M` were compared, as a sorted set, with the +/- lines of `git diff B P2`; and the +/- lines of `git diff P2 M` with those of `git diff B P1`. All six comparisons are **identical sets** (NEWS 11 = 11, CLAUDE 17 = 17, backlog 4 = 4; and each file's P2->M equals B->P1). So no line in the merge was written by hand: every line that differs from P1 is a verbatim line of main's change, and every line of the branch's change survives. The only choices made by hand are *where* main's two inserted blocks sit (rows marked "placement").
- Backlog parser: `soul/skills/_shared/backlog_moves.sh` (soul `66899935`) read (row grammar: first cell `- [ ] N`/`- [x] N`, NF 6/8/9, all rows the header's width); `list`, `next`, `free`, `lanes` and `unplaced` run read-only on the merged file (`lanes` with TMPDIR in the scratchpad).

## Enumeration (every line of `git diff 31cf7a66^1 31cf7a66` in the three files)

| file:line (merged) | change | origin | verdict |
|---|---|---|---|
| NEWS.md:6 | + `# link 0.97.0` | P2 verbatim; placement by hand: after the `# link (development version)` section (NEWS:1-4), before `# link 0.96.0` (NEWS:17) | correct: release order newest-first; `/gh-pr-merge` promotes line 1 to the next version above it |
| NEWS.md:7 | + blank | P2 verbatim | ok |
| NEWS.md:8 | + 0.97.0 lead paragraph (#511, move 21) | P2 verbatim | ok, matches DESCRIPTION 0.97.0 |
| NEWS.md:9 | + blank | P2 verbatim | ok |
| NEWS.md:10 | + bullet `lake_rearing` gains reservoir lines | P2 verbatim | ok |
| NEWS.md:11 | + bullet No token moves | P2 verbatim | ok; consistent with vocabulary.csv (no row names 0.97.0) |
| NEWS.md:12 | + bullet YAML read as UTF-8 | P2 verbatim | ok; the branch's R/ adds no `read_yaml()` call (`grep read_yaml R/` hits roxygen only) |
| NEWS.md:13 | + bullet stricter rules files | P2 verbatim | ok |
| NEWS.md:14 | + bullet `.lnk_discharge_join()` | P2 verbatim | ok |
| NEWS.md:15 | + bullet Owed after merge | P2 verbatim | ok |
| NEWS.md:16 | + blank | P2 verbatim | ok; one blank line before `# link 0.96.0` |
| CLAUDE.md:31 | + `## Status (2026-11-29) — fresh 0.57.0 … (#533)` | P2 verbatim; placement by hand: below the #534 block (CLAUDE:20-29), above #532's (CLAUDE:44) | correct: #534 lands after #533, so newest-first holds |
| CLAUDE.md:32 | + blank | P2 verbatim | ok |
| CLAUDE.md:33 | + move 21 lead paragraph | P2 verbatim | ok; names no release number and no PR #544 |
| CLAUDE.md:34 | + blank | P2 verbatim | ok |
| CLAUDE.md:35 | + Owed (fresh at the tag, gate, move 17 re-model) | P2 verbatim | ok; not falsified by #534 (move 17 still waits on 22) |
| CLAUDE.md:36 | + blank | P2 verbatim | ok |
| CLAUDE.md:37 | + `**Facts not worth re-deriving:**` | P2 verbatim | ok |
| CLAUDE.md:38 | + fact: `read_yaml()` under `LC_CTYPE=C` | P2 verbatim | ok; "`data-raw/` still reads with `read_yaml()`" stays true: the branch's `data-raw/vocabulary_version_fill.R` reads no YAML |
| CLAUDE.md:39 | + fact: `as.yaml()` under C | P2 verbatim | ok |
| CLAUDE.md:40 | + fact: `.lnk_discharge_join()` ADD COLUMN | P2 verbatim | ok |
| CLAUDE.md:41 | + fact: SK reservoir only in OKAN | P2 verbatim | ok |
| CLAUDE.md:42 | + fact: fresh 0.57.0 refuses empty rule keys | P2 verbatim | ok |
| CLAUDE.md:43 | + blank | P2 verbatim | ok |
| CLAUDE.md (P1:894) | - old "`lake_rearing` bucket reads `fwa_lakes_poly` only" | P2 verbatim removal | ok |
| CLAUDE.md:907 | + "Superseded 2026-11-29 (#511): …" | P2 verbatim | ok |
| CLAUDE.md (P1:998) | - old "`frs_col_join()` types … `text`" | P2 verbatim removal | ok |
| CLAUDE.md:1011 | + "Superseded 2026-11-29 (#511): …" | P2 verbatim | ok |
| planning/backlog.md (P1:68) | - `\| - [ ] 21 \| #533 \| … \| open \| D \| — \| opus \|` | P2 verbatim removal | ok |
| planning/backlog.md:68 | + `\| - [x] 21 \| #533 \| 29: fresh 0.57.0 (1 issue) \| done: …/pull/541 \| D \| — \| opus \|` | P2 verbatim | ok: 9 `\|`-fields like every row; parser reads it `done 21 #533` |
| planning/backlog.md (P1:524) | - `- [ ] Carried by move 21, #533` | P2 verbatim removal | ok |
| planning/backlog.md:524 | + `- [x] Carried by move 21, #533 (merged in …/pull/541)` | P2 verbatim | ok: batch 29 ticked, agrees with row 21's PR |

Hand-written lines: **0**. Reordered lines: **0** (only the two inserted blocks' positions were chosen).

## Parser and row checks on the merged backlog

- Every Moves row has 9 `|`-fields (25 rows); every `## Order` row has 8 (36 rows). No `BAD` row: `list` exits 0.
- `next` -> `/planning-init #531`; `free` -> `#531 lane A model opus`, `#534 lane E model opus`; identical to `free` on P2's file.
- `lanes` for 22: CLASH 12/22 and 22/23 on `inst/extdata/vocabulary.csv`, CLASH 17/22 on `CLAUDE.md`, FREE with 15, 19, 25. Move 21 is done and drops out.
- Row 21 (batches "29") <-> section 29 ticked with PR 541; Order row 29 unchanged. Row 22 (batches "30, 31", "2 issues") <-> sections 30 and 31 both `- [ ] Carried by move 22, #534`; Order rows 30 (#523, 1) and 31 (#515, 1) sum to 2.
- `grep` for `#544` and `0.98` in non-archive Markdown and in main's added lines: none. No text on either side names a release for #544.

## Findings

- **[severity: fragile]** planning/backlog.md:541 and :545 — batch 31's heading still reads "Kokanee and six presence cells" and its `**Touches:**` line still lists `inst/extdata/configs/default/species_modelled.csv` and `species_pooling.csv`, the kokanee files, while row 22 (line 69), Order row 31 (line 120) and the section's own body say #516 left the batch and only #515 remains. Not introduced by the merge (byte-identical on P1). It matters to a script, not only a reader: `backlog_moves.sh lanes` reads the `**Touches:**` paths, so a later move placed for #516 (which will touch those two files) would report a spurious CLASH with move 22 while 22 is open. Today it produces none (no other open move lists them).
  - **Rule:** code-check.md "Written data outlives the fix" (when a derived value changes, enumerate every artifact quoting it).

Otherwise the merge resolution is clean: every changed line is a verbatim line of one parent's change, and both inserted blocks sit in the right order.
