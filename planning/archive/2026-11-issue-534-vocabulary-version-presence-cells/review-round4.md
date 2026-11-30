# Code-check round 4: closing enumeration (#534)

## Checklist read

- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (tables skipped). Under
  "Rules that stand alone": "A preview flag is only safe if it previews", "An assertion that
  matches an interpolated value cannot see the claim around it". Other headings not read: about 30.
- `code-check-r.md`: "Read-back shape must match write-back shape", "`strsplit()` drops a
  trailing empty field", "CSV whitespace: `trim_ws` and `strip.white`…", "`expect_gt()` and
  friends take no `info` argument", "A `data-raw/` script must load the source tree…", "Under
  `R CMD check`, tests run from a temp dir…", "`system2(stdout = TRUE)` warns…", "`identical()`
  on two reader results tests the reader". 8 read, about 150 not.
- `code-check-shell.md`: "awk `==` compares version strings as numbers", "`grep -c` prints the
  count AND exits 1", "A failed `git fetch` leaves the comparison…stale", "macOS `/usr/bin/awk`
  aborts…", "`a && b || c`…". 5 read, about 90 not.
- `code-check-spatial.md`: "bcdata: `filter()` translates the calls inside it…", "The BC WFS
  caps an un-paged `GetFeature`…", "`sf::st_make_valid()` rewrites geometry that was already
  valid". 3 read, about 95 not.

Index, diff and changed files read from file.

## How the set was built

(a) parsed from the diff: every `stop(` on an added line of `R/lnk_vocabulary.R` and
`data-raw/vocabulary_version_fill.R` (8), every `expect_*` on an added or changed line of
`tests/testthat/test-lnk_vocabulary.R` (26, `grep -o 'expect_[a-z_]*'` over `+` lines), and the
checks the docs tell a person to run (2). (b) every changed sentence stating a fact in the files
named, plus a repo grep for the old rule (`version bump`, `introduced (the`, `bump` near
vocabulary) outside `planning/` (history, exempt). **Candidate set: 36 guards and checks + 31
claims (grouped below) = 67 members.**

Mutations ran in a detached worktree at 02472e6d (removed after), one test file each,
`NOT_CRAN=true`; baseline 27 tests, 0 fail, 0 skip.

## (a) Guards, assertions, refusals

| # | member | reads | claim is about | same set? (check) | verdict |
|---|---|---|---|---|---|
| 1 | reader: `introduced`/`retired` must be x.y.z or `next` (R:76-84) | every cell of both columns, read `strip.white = FALSE` | those two columns | yes. Mutation M2 (loop over `character(0)`) reddens "take a version or next" | ok |
| 2 | fill: version must be one x.y.z string (R:100-104) | the argument | the argument | yes. M7 (drop the format test) reddens "refuses a malformed version" | ok |
| 3 | fill: re-read must equal `before` with only `next` filled (R:129-136) | the written temp file, parsed by the same reader | whole table, every cell | yes. M3 (global `gsub("next")`) is refused by it; M3b (guard off too) reddens the fill test | ok |
| 4 | script: one argument | argv | argv | yes (probe: no arg → rc 1) | ok |
| 5 | script: DESCRIPTION Package is link | cwd's DESCRIPTION | "run from link's root" | yes | ok |
| 6 | script: argument equals DESCRIPTION Version | cwd's DESCRIPTION | "the bump has happened" | yes for a new version (probe: 0.96.0 at 0.95.2 → refused) | ok |
| 7 | script: argument equals NEWS.md's first `# ` heading | NEWS first heading | "a run before the bump refuses rather than filling the old version" | **no**: equal to "bumped" only while NEWS carries a development heading. See finding 1 | **finding** |
| 8 | script: no `next` left after the fill | the filled file | the file | yes (redundant with #3) | ok |
| 9-15 | invariants test, changed lines 20, 21, 27, 31, 39 (5 expects) | `lnk_vocabulary_read()` (source `inst/` under load_all, installed under check) and `utils::packageVersion("link")` (source DESCRIPTION under load_all, installed under check) | the table in the tree under test | yes: both sides from one tree in either mode. M1 (row introduced 0.96.0 at 0.95.2) and M1b (retired 0.97.0) redden line 39; line 27 now reads only version rows, line 31 covers the `next` rows it drops | ok |
| 16-18 | "take a version or next" (lines 58, 59, 67 ×6 inputs) | synthetic files | the reader | yes; M2 reddens line 67 | ok |
| 19-20 | "retired at the coming release reads as retired" (77, 79) | synthetic frame through `.lnk_vocabulary_match()` | resolver's retire rule (`is.na(retired)` at R:375) | yes | ok |
| 21-23 | fill test (91, 97, 103) | synthetic file with `next` in definition, spec and both version columns; CRLF unquoted file | last two fields only; quoting; line endings | yes; M3/M3b and M4 (drop re-quoting) redden it | ok |
| 24-27 | no-next fill (112, 113) and shipped table with injected `next` (122, 126) | a no-next file; the shipped table with one `next` per column | "untouched"; "keeps every other cell" | yes (the injected copy is the round-2 fix; real table holds no `next`, checked) | ok |
| 28-29 | malformed version (134 ×6, 137) | the argument; md5 | refusal leaves file | yes; M7 reddens 134 | ok |
| 30-34 | append-only helper tests (211-233 changed messages, 242, 247, 248, 254) | synthetic base/head frames | the helper | yes; M5 (`back_any` off) reddens "next may become a version" | ok |
| 35 | "only grows against the default branch" (unchanged expect, changed helper) | last-fetched `origin/main` copy vs tree | default branch | accepted tradeoff (last fetch, skipped without git). M8 (a released `0.93.0` set back to `next` in the real file) reddens it | ok |
| 36 | doc: tag check `awk -F, … $NF / $(NF-1) …` | the tag's vocabulary.csv, last two fields per physical line | `introduced`, `retired` | yes while no cell spans lines (probe: 0 multi-line cells in 32 records); a multi-line cell could only add a false count (fails toward refuse). Probes: v0.95.2 → `0`; missing tag → no output; CRLF file with two `next` → `2`; header-only → `EMPTY` | ok |
| 37 | doc: "run the gate at the release commit" | gate's diff of `PRETEST_LINK_PATHS` against `pretest_inputs.csv` | a release that fills `next` | yes: `inst/extdata/` is watched and `^inst/extdata/vocabulary\.csv$` maps `any` (line 191) | ok |

(37 rows because #9-15 etc. group several calls; 36 distinct guard members.)

End-to-end probe of the release path: DESCRIPTION 0.96.0, NEWS heading `# link 0.96.0`, a new
row with `next` in `introduced` (definition holding "next" and a comma) and `grad-parent-2`
retired `next` → `FILLED 2 0.96.0`, only those two cells changed, the tag awk prints `0`, a
second run prints `FILLED 0`.

## (b) Claims

| # | member | what it reads / says | same set? (check) | verdict |
|---|---|---|---|---|
| 1 | CLAUDE.md status: row carries `next`, reader refuses anything else | R:76-84 | yes | ok |
| 2 | CLAUDE.md status: six cells keep the copy's values; no token moves | copy `overrides/wsg_species_presence.csv`, overlay | yes: RB blank in CRYL/UFRT/TUTR, ST blank in TURN, CT `t` in CLRH/DUNC; overlay has no row for the six; `vocabulary.csv` not in the diff | ok |
| 3 | CLAUDE.md status: 138 review rows stay pending | tracker | yes: 138 pending, all KO, issue #516 | ok |
| 4 | CLAUDE.md owed: gate before the next run (`R/` changed) | `R/lnk_vocabulary.R` maps `any` (line 16) | yes | ok |
| 5 | CLAUDE.md fact: exotic over all 35 BC Liard groups; RB present in 15 in the copy | `ranges_liard.csv` | yes: 35 rows (outlet prefix `200.692231`, 35 in `wsg_regions.csv`), core ≤ 0.01, `rb_cell` `t` in 15 | ok |
| 6 | CLAUDE.md fact: McPhail (2007) not in Zotero; the Field Key is | local Zotero database (read-only) | yes: only "Field Key…" (1993) matches | ok |
| 7 | CLAUDE.md fact: bcdata filter values from variables in `local()` | both scripts | yes; matches code-check-spatial "bcdata: `filter()` translates…" | ok |
| 8 | CLAUDE.md line 404 and 425 notes | rule as now written | yes | ok |
| 9 | Working conventions: PR bumps nothing, `Bump: minor`; fill after `/gh-pr-merge` writes DESCRIPTION and NEWS; stage with the release commit | `/gh-pr-merge` steps 2 (`Bump:` line read), 7 (writes NEWS/version), 8 (`git add $BUMP_FILES` by path) | yes: step numbers and staging-by-path match the skill | ok |
| 10 | Working conventions: append-only lets `next` become a version, refuses the reverse | helper, M5, M8 | yes | ok |
| 11 | Working conventions: tag check (see a36) | — | yes | ok |
| 12 | Working conventions: the fill voids a gate record | (a37) | yes | ok |
| 13 | Working conventions: `next` keeps versions apart, not token names | invariants test `anyDuplicated(v$token)` | yes | ok |
| 14 | RUNBOOK §6b "Adding a token" | as #9 | yes | ok |
| 15 | RUNBOOK sync table: `review` PR needs new row and retired one, both `next` | sync script text | yes | ok |
| 16 | RUNBOOK §8d gate sentence | (a37); DESCRIPTION maps `none` (line 182) so "a version bump keeps the record" still holds | yes | ok |
| 17 | NEWS #523 bullet: ceiling in either column | test line 34-40 loops both | yes (M1, M1b) | ok |
| 18 | NEWS #523: a typo in `retired` would have retired a token silently | R:375 `is.na(retired)` = live | yes | ok |
| 19 | NEWS #515 bullet: decisions, KO paused, 138 rows | tracker, `species_modelled.csv` (KO `f`) | yes | ok |
| 20 | roxygen / Rd: `next` before release; release writes it before tagging | R, Rd regenerated (`next` present lines 13-14, 32-33) | yes (enforcement of "tag holds versions only" is the accepted tradeoff) | ok |
| 21 | research header: 121 added, 11 removed, 86 kept, 138 pending; 356 rows | tracker | yes: 121 / 86 / 138 / 11, 356 rows | ok |
| 22 | research: TURN steelhead 0.1 %; CLRH 99.8 %, DUNC 99.9 % WCT core; no other cutthroat | `ranges_six.csv` | queried on a 200 m-simplified polygon, so its set is not the group's. Probe on the full polygon with a 2 km-buffered bbox: TURN ST 0.06 % (rounds to 0.1), CLRH CT/CCT 1 feature, 0 share, DUNC none | ok |
| 23 | research: no rainbow trout in TUTR | same simplified-query caveat | probe: 0 RB features in TUTR's 2 km-buffered bbox | ok |
| 24 | research: TURN's ST records count as RB, which TURN marks present | `species_pooling.csv` RB←ST province row; copy RB `t` in TURN | yes | ok |
| 25 | research: "After it, 138 rows are pending, all kokanee's" | tracker | yes | ok |
| 26 | presence README: Liard groups by outlet prefix; copy without overlay; overlay removes RB in LPRO, UPET | `ranges_liard.R`, overlay | yes: overlay's only RB rows are LPRO and UPET | ok |
| 27 | presence README: generalized layer on the public WFS; watersheds version custom download | not re-probed | not verifiable cheaply; not contradicted | ok (unverified) |
| 28 | sync script PR text | rule | yes | ok |
| 29 | the six review rows (decision `keep`, reviewer, date, issue `#515`) | tracker; copy | yes: each story's stated value equals the copy's cell | ok |
| 30 | `vocabulary_version_fill.R` header: "a run before the bump refuses rather than filling the old version" | guard #7 | **no**: see finding 1 | **finding** |
| 31 | stale copies of the old rule outside `planning/` | grep | none left: only CLAUDE.md 404/425 (both amended) and dated status prose | ok |

## Findings

1. **[fragile]** `data-raw/vocabulary_version_fill.R:14-15` and `:35-39`. The header says
   "a run before the bump refuses rather than filling the old version", and the guard that
   carries it is the NEWS check, which reads NEWS.md's first `# ` heading. That equals "the bump
   has happened" only while the branch's NEWS carries a development heading. A PR that leaves its
   NEWS line to `/gh-pr-merge` (as `origin/main` is between releases: its NEWS now opens
   `# link 0.96.0`) has the last release's heading on top, so before step 7 both checks pass on
   the old version. Probe in a worktree: NEWS opening `# link 0.95.2`, DESCRIPTION 0.95.2, a row
   with `next`, `Rscript data-raw/vocabulary_version_fill.R 0.95.2` → `FILLED 1 0.95.2`, rc 0,
   and all 27 vocabulary tests pass, with `v0.95.2` already a tag. This overlaps the accepted
   tradeoff ("a well-formed but wrong version at or below the package's own is not caught"), but
   the script's header claims this case refuses. Either narrow the header to "when NEWS.md
   carries a development heading", or refuse a version that is already tagged
   (`git tag -l "v<version>"` non-empty): at fill time the release tag does not exist yet, and
   every pre-bump version does.
   - **Rule:** code-check.md "A guard that fails toward pass" ("What the guard reads"; a comment
     worded more narrowly than the code reaches is true only of the case it names).

## Notes (not findings)

- `origin/main` has moved since the branch's merge at c381b043: v0.96.0 (#532) released, NEWS
  now opens `# link 0.96.0`. Main's `vocabulary.csv` is unchanged, so the append-only test still
  passes, but the branch's NEWS development heading sits above 0.95.2 and needs main merged in
  before the PR (feature-workflow.md, "Re-read origin before you open the PR").
- The TUTR row's story says the steelhead records are "misplaced or mislabelled" twice (the new
  sentence and the original one). Style only.

Verdict: 1 finding over a candidate set of 67 (36 guards and checks, 31 claims).
