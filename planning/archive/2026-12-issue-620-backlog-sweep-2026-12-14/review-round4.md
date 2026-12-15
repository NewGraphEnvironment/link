# Code-check round 4: backlog pass for #620 (the cut to batch 55's "own runs" sentence)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (table rows skipped). No standalone-rule heading names a tool or shape this diff uses (planning markdown and two issue bodies); none read beyond the index.
- `code-check-r.md`: "Cross-function consistency for label/string normalization" (the diff's subject is a case-folding mismatch between `is_present()` and `.lnk_presence_fn()`). About 150 other headings not read: the diff adds no R code.
- `code-check-shell.md`: no heading read; the diff adds no shell (about 110 unread).
- `code-check-spatial.md`: no heading read; nothing spatial (about 110 unread).

index, diff and changed files read from file

## Task 1: the cut

The remaining sentence, in batch 55 (`planning/backlog.md:1108-1109`) and the umbrella's "Why here": "The package's own runs pass lower-case codes, so no persisted output and no token moves."

Every caller on `origin/main` (49f183f2; `git log HEAD..origin/main` empty, so the same tree round 3 read), from `git grep -n 'lnk_presence(\|is_present\|\.lnk_presence_fn(\|lnk_pipeline_access(\|lnk_access(\|lnk_mapping_code(\|lnk_mapping_code_persist\|\.mc_persist\b\|presence *=' origin/main -- R/ data-raw/ ':(exclude)data-raw/logs'`:

| route | builds `lnk_presence()` at | reaches `is_present()` through | species case at the call |
|---|---|---|---|
| model run, access | `R/lnk_pipeline_run.R:316` | `lnk_pipeline_access()` (`run.R:378`), its calls at `lnk_pipeline_access.R:175, 218, 239` | `run.R:373` `sp_set <- tolower(active_species)` names `barriers_per_sp` |
| model run, mapping code | same `pres` | `.lnk_mapping_code_persist()` (`run.R:424`) → `lnk_mapping_code()` → `lnk_pipeline_mapping_code()` → `.lnk_presence_fn()` returns `is_present` (`lnk_pipeline_mapping_code.R:271-272`), called as `present_fn(sp)` | `lnk_mapping_code.R:242` `tolower(species)`; `.lnk_species_residence()` (`:320`) `unique(tolower(species))` and returns subsets of it |
| recompute, access | `data-raw/wsg_recompute_one.R:80` | `lnk_access()` (`:200`) → `lnk_pipeline_access()` (`lnk_access.R:200, 213`) | `lnk_access.R:129` `sp_set <- tolower(species)` |
| recompute, mapping code | same `pres` | `.mc_persist` = `.lnk_mapping_code_persist` (`:135`, called `:224`) | as the model run's mapping code |
| variants build | `data-raw/habitat_variants_build.R:911` | `lnk_access()` (`:906`) | `lnk_access.R:129` |
| minimal-network prep | `R/lnk_pipeline_prepare.R:741` | none: reads `pres$present` | `tolower(sp) %in% pres$present` (`:745`) |
| presence check | `R/lnk_presence_check.R:226` | none: reads `$present` | `toupper()` of the result, not a lookup |

Every route that reaches `is_present()` hands it lower-case codes, and every persisting route is among them, so the sentence holds for each route and its "so no persisted output" follows. It names no route, so it can no longer be short by one. The Verified paragraph's parenthetical (`backlog.md:150-151`) names the **readers**, not the routes: the three `is_present()` calls in `R/lnk_pipeline_access.R` and mapping code through `.lnk_presence_fn()`, which are every call site of `is_present()` in `R/` (grep above), so it is complete.

Evidence scripts under `data-raw/logs/` that read `is_present()` pass `tolower()`ed or literal lower-case codes (`recompute_cost_261/predictors.R:165`, `walk_prefilter.R:83`, `walks.R:90`, `presence_check_516/scale.R:38`) and persist nothing; the batch's own "one evidence script read every species absent" is the move 29 case the issue cites, not a run of the package, and the two sentences do not conflict.

## Task 3: the parser

- `list`: move 41 parses as `open 41 #99041 55: … open M — sonnet`, between 38/39 and 40; 7 cells (awk `NF-2`), as move 40's row.
- Order row 55: 7 cells, as row 54.
- `lanes`: 41 is FREE against 15, 17, 25, 37, 38 and 40; the CLASH lines are all between other moves and unchanged in kind.
- `unplaced` with the 31 numbers in `backlog_frozen.txt` on stdin: prints `#620` only, rc 0.

## Findings

Clean. No wrong or overstated claim, no broken table, no private fact (the diff and both bodies name other repositories in words; no host, port, tunnel or private repository number).

## Enumeration

Rows of round 3's table whose claim text changed since round 3, re-executed; then the rest.

| id | where | claim now | verdict | evidence |
|---|---|---|---|---|
| B9′ | batch 55 (`backlog.md:1108-1109`) | "The package's own runs pass lower-case codes, so no persisted output and no token moves." (round 3's B9 with its parenthetical cut, merged with B10) | holds | Task 1 table: model run (`run.R:373`, `lnk_mapping_code.R:242`), recompute and variants build (`lnk_access.R:129`), mapping code (`.lnk_species_residence()` `tolower`); no route reaches `is_present()` with caller case |
| U4′ | umbrella "Why here" | identical to batch 55 | holds | word-level diff of the two texts: no difference (only a trailing newline) |

Every other row of round 3's enumeration (V1-V15, M1, O1, T1-T3, B1-B8, B11-B15, C1, U1-U3, U5-U7, R1-R6): claim text unchanged in the current diff and `changed` file, and evidence unchanged:

- `origin/main` has not moved (`git log HEAD..origin/main` empty; tip 49f183f2, 2026-12-14 17:50 UTC), so every `file:line` citation (V3-V8, B3, B7, B11-B13, R1-R6) reads the same tree.
- #615 and #616 OPEN with 0 comments (V2); #593 CLOSED (V14, T3, C1).
- crate#66, link#366, fwapg#36 and fresh#322 all OPEN (V9).
- The eight fresh and knowledge searches each return 0; the positive control (`repo:NewGraphEnvironment/knowledge is:open presence`) returns 7, as in round 3 (V10).
- O1's "own runs pass lower case" rests on the same evidence as B9′ and holds; V7 holds as above (readers, complete).
- M1, O1 and B15 re-checked by the parser (Task 3).
