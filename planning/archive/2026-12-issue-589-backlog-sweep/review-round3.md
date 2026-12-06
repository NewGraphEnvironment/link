# /code-check round 3, #589 backlog sweep (branch 589-backlog-sweep-2026-12-06, HEAD b9fdccee + review-round2.md)

## Checklist read

- code-check-python.md: in full (no Python in the diff; no rule applies).
- code-check.md: the prose of every H3 under `## Mechanisms` (`|` rows skipped); "One fact derived twice" and "A guard's scope, escape hatches, and remedies" read closely, as the two round 1 named. Standalone rules: "Documentation Staleness" by index line. Security and Spreadsheets/PDFs sections unread (no code, credentials or spreadsheets in the diff).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading names a tool, shape or pattern this diff uses (Markdown planning text and GitHub issue bodies), so every heading unread.

## The mechanism behind round 1's findings

Each round 1 finding was a sentence written from a **description of an artifact rather than the artifact, at a moment earlier than the sentence's own**:

- "126 of the 137 groups the review left pending" restated the knowledge repository's count (taken over the `absent_recorded` KO cells of link's `measures.csv` at v0.95.1) in link's terms ("pending rows") without counting link's review CSV, which holds 138 pending KO rows.
- "`default_mad/README.md`'s GR line false after this batch" was written from the plan-time reading of #580, before #583's `## Decisions` (answer 2: keep 0.2), and not re-read against them.
- "46 open issues" was the frozen set, not re-read against issues filed during the build (#590).

So the reach is: every number or count the new text states, every claim attributed to another repository's file or to an issue, and every claim about what batch 43 will make true or false (which must be read against #583's Decisions, answered after the batch text was drafted). Each is measured below.

## Enumeration (each claim, its source, measured verdict)

| # | Claim (where) | Source measured | Verdict |
|---|---|---|---|
| 1 | "against 46 open issues" (backlog **Verified**) | `gh issue list --state open`: 48 open now; #590 (10:38Z) and #591 (10:49Z) filed after step 5's re-list | holds for the frozen set; #591 was filed after the build commit and touches only `data-raw/habitat_variants_build.R`, whose one Touches line is done batch 17, so it collides with no open batch (next sweep's) |
| 2 | #588's comments "none carried any" | #588 `comments: 0` | holds |
| 3 | `origin/main` ea11aec8, link 0.106.0 | `git rev-parse origin/main`; DESCRIPTION | holds |
| 4 | `default` CH `rear_mad_min` 0.28; `default_tuned` 0.75; `bcfishpass` keeps 0.28 | the three thresholds CSVs | holds |
| 5 | every group in `default`'s method table on `cw`, so the floor moves nothing under `default`, `default_minimal`, `default_parent` | `default` method table all `cw`; `default_minimal` and `default_parent` carry no method or thresholds file; fresh 0.57.1 `.frs_habitat_models()` sets a group absent from the table to `cw` (so the 58 unlisted groups are `cw` too) | holds |
| 6 | `default_mad` puts every group on `mad`; reads `default`'s thresholds | its own method table (all `mad`), no thresholds file | holds |
| 7 | test and `research/habitat_thresholds.md` print 0.28 beside 0.75 and GR's rearing gradient | `test-lnk_config.R:464`, `:471`; `research/habitat_thresholds.md:21`, `:28` | holds |
| 8 | chinook evidence merged 2026-12-06, cd0208c4; grayling 2026-12-04, d0dd22a0 | knowledge commits API: both two-parent merges (PR #367, PR #341) at those dates; #588's cited 8a71b558 and #580's cited a6211b35 are ancestors; `inst/method/baselines.csv` at each merge gives CH `rear_mad_min` 0.5, GR 0.0549 and 3 | holds |
| 9 | kokanee review merged 2026-12-06 (16d874fb), adds `research/kokanee_sockeye.md`, a rule offered for link's review; move 29's outside wait met | 16d874fb is PR #363's merge ("closes #304"); the file exists there and not at its first parent; knowledge#304 closed 05:35Z | holds |
| 10 | open knowledge work on chinook's flow thresholds: a retune on wet's discharge and a full-network tune, both open; they move `default_tuned`'s fitted cells | knowledge#348 (open, wet discharge retune of BT/CH/CO/ST MAD floors) and #349 (open, "tune every key" on the full network); both publish `data/thresholds.csv`, which the fill reads | holds; note only: #349 is not returned by either search the line names (`is:open chinook`, `wet discharge`), it is found by `full network`. The claim is true; its named producer is imprecise. Not reported as a finding |
| 11 | research check: 2 files flagged | round 1 ran it; `research/provincial_parity_2026_05_11.md` exists; earlier passes' lines say the same | holds |
| 12 | Moves row 33 "(2 issues)", Order row 43 "2" | #580, #588 | holds |
| 13 | #588: 0.28 to 0.5, stream-type floor vs ocean-type California model; "each of CH's six values"; other five stay | #588's body (six-row table); knowledge baselines.csv at cd0208c4 (six CH rows) | holds |
| 14 | `default_tuned` keeps fitted 0.75, which the fill copies over `default`'s | `data-raw/thresholds_knowledge_fill.R` copies `fitted` components; knowledge `data/thresholds.csv` at v0.7.0 (md5 `fe1447…` equals the script's pin) has `CH_rear_v1 fitted rear_mad_min 0.75` and `GR_rear_v1 fitted rear_gradient_max 0.0549` | holds; also supports #583's "its GR rearing gradient 0.0549 and its CH rearing floor 0.75 are knowledge's fitted cells, its GR spawning width 4 is copied from `default`" |
| 15 | evidence at the merge commit, not the branch commit the issue names | #588 links 8a71b558 ("at knowledge's branch commit") | holds |
| 16 | `research/habitat_discharge.md`'s sentence calling 0.28 documented | `research/habitat_discharge.md:21` | holds |
| 17 | GR's rearing-gradient row leaves the test's table once both bundles read 0.0549 | the test builds `diffs` from every cell where the bundles differ and `expect_identical`s it to `want`; #583 answer 1 sets 0.0549 | holds (true after batch 43 under the Decisions) |
| 18 | `default_mad/README.md`: CH carries bcfishpass's floor, GR 0.20 converted from 4 m, both stale after the batch | `default_mad/README.md:14`; #583 answers 2 (keep 0.2) and 3 (0.5) | holds as reworded (stale, not false) |
| 19 | `research/habitat_thresholds.md` 23 prose words under the limit (2,977 of 3,000) | round 1's research check run (words=2977) | holds |
| 20 | 367 km added in PARS, 0 found against 48 expected | `research/habitat_thresholds.md:72` | holds |
| 21 | batch 38: 126 of the 137 pending `absent_recorded` rows, at link 0.95.1, 11 undecided; CARP the 138th, outside the count | review CSV KO rows at v0.95.1 and HEAD are the same 138 (137 `absent_recorded`, 1 `present_unsupported`, all pending; group lists identical); `kokanee_sockeye.md:15-16`, `:133`, `:151-153` | holds in all four copies (backlog, #553 gate line, `task_plan.md`, `findings.md`) |
| 22 | two choices left to link: SK above a barrier (1b), introduced kokanee (4) | #516's Decisions questions 1(b) and 4; `kokanee_sockeye.md:20`, `:59-64`, `:125` | holds |
| 23 | that repository's open library work (duplicates merged, scans OCRed) | knowledge#352, #353, #357 open | holds |
| 24 | #583: grayling stops at 3.49 % where the catch rate holds to 5.49 %; chinook's 0.28 floor from an ocean-type northern California model | #580 and #588 bodies | holds |
| 25 | #583: values reach `default`, `default_minimal`, `default_parent`, `default_mad`; `default_tuned` and `default_mad` on `mad`, GR spawning sized by `spawn_mad_min` 0.2 | bundle files as in rows 5, 6 | holds |
| 26 | #583 and backlog Touches lists | compared line by line | identical; every path exists bar the two new log directories |
| 27 | #553: "last 138 rows"; waits on 33, 34, 35, "all but 33, 34 and 35 are done" | review CSV; Moves rows 12, 23, 26, 27, 28, 31, 32 ticked; 33, 34, 35 not | holds |
| 28 | #583 comment: move 33's plan parked before the fold, covers #580 alone | `origin/583-backlog-move-33-grayling-s-default-thres` (a8b4bd19): `task_plan.md` names no #588 or chinook | holds |
| 29 | `task_plan.md` placed count 12 + 7 + 17 + 9 + 1 = 46 | round 1's arithmetic; frozen set | holds |
| 30 | move 17 waits on 33 ("moves 17, 29 and 34 wait on it") | Moves row 17's `waits on` lists 33 | holds |
| 31 | the PARS vignette prints its cached run's values (unchanged context in backlog; restated in #583's body) | `vignettes/pars-habitat-connectivity.Rmd:93-118` hard-codes GR 0.0349 and 4 m as "the values in force for this run"; the cache is not rebuilt by batch 43 | holds while the cache stands |

Parser checks: `backlog_moves.sh next` prints `/planning-init #583`; `lanes` prints only the pairs the report names; rows 33 and 29 parse.

Public text: no private host, path, client or private repository in the changed backlog lines, the PWF files, the #583 and #553 bodies, or the #583 comment.

## Clean

No issues found.

index, diff and changed files read from file
