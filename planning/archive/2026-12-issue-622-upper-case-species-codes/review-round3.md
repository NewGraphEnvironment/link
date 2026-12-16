## Checklist read

- code-check-python.md: in full.
- code-check-r.md: no section bodies read in full; its heading lines were searched for this diff's shapes (roxygen, case, locale, tests, `match`, `NULL`, factor) and the index read. The rest not read.
- code-check-shell.md: none read (the diff changes no script).
- code-check-spatial.md: none read (the diff touches no spatial code).
- code-check.md: the prose of the 14 H3s under "## Mechanisms" (table rows skipped), and "Documentation Staleness". The other headings not read.
- index, diff and changed files read from file (source files also read in the repository).

## Mechanism

A sentence in a record states a fact carried over from somewhere else (the plan's wording, the Plan agent's report, the pattern of most cases, a neighbouring case) instead of one read off the artifact it is about. Rounds 1 and 2 were this: a test run described by the plan's four names, and `access` behaviour described by analogy with the mapping-code measurement. The code, roxygen, `.Rd` files and test names are not affected. What is left is three sentences in planning records, none with a runtime effect.

## Findings

- **[severity: fragile]** planning/active/findings.md:16 says `lnk_pipeline_mapping_code.R:202-213` "builds `has_barriers_<sp>_dnstr` and `spawning_<sp>` from `sp` as given" (marked "probed"). At the park commit and on `origin/main` the names are built at line 185 and lines 200-201; lines 202-213 are comments and the `spawning_pos` / `spawning_zero` block, which build neither. On the branch they are lines 186 and 201-202. The range is the one in `review-plan.md:8`, copied over.
  - **Rule:** none
- **[severity: fragile]** planning/active/findings.md:12 says "Scripts under `data-raw/logs/` call `is_present(tolower(...))` already". Three of the four calls do. `data-raw/logs/presence_check_516/scale.R:38` calls `p$is_present("ko")`, a lower-case literal. The conclusion (none depends on the unfolded behaviour) holds.
  - **Rule:** none
- **[severity: fragile]** planning/active/task_plan.md:22, a ticked box, says the listed assertions, "and on an absent species" among them, "fail on the unfolded function". The absent-species assertion, `is_present("ST")` is `FALSE`, passes on the unfolded function, as it must. The unfolded failures are the `"BT"`, mixed-vector, factor and upper-case-column assertions (four), plus two in the mapping-code file.
  - **Rule:** none

## Claim-by-claim

Roxygen and `.Rd`

| claim | verdict |
|---|---|
| `lnk_mapping_code()` residence sets are lower-case codes, resolved as in `lnk_pipeline_mapping_code()` | holds (`.lnk_species_residence()` lower-cases) |
| `species_resident` / `species_anadromous` / `species_spawn_only` are lower-case codes; defaults as stated | holds (measured: upper case gives wrong codes) |
| `present` / `absent` carry the table's column spelling | holds (`names(raw_present)`) |
| "lower case in every bundled table" | holds: 4 base tables, and both overlays' `column` values |
| `is_present` ignores the case of `sp` and of the columns | holds (code; 157 pass) |
| example `is_present("BT")` is `TRUE` on ADMS of `default_extrabreaks` | holds (`bt = t`); block is `\dontrun` |
| `.lnk_presence_fn()`: both forms fold, a hand-made `is_present` is its own | holds |
| the three `.Rd` files are what roxygen writes | holds: `roxygenise()` in a scratch worktree left it clean |

Comments and test names

| claim | verdict |
|---|---|
| "Both forms answer alike whatever the case of the code asked" | holds (5 codes; 21 pass) |
| "is_present folds the case of a species code" / "a table's own upper-case column too" | holds |
| "present / absent keep the table's spelling" | holds |
| "is_present keeps its answers for empty and missing codes" | holds (`NULL`, `character(0)`, `NA`) |

task_plan.md

| claim | verdict |
|---|---|
| `lnk_pipeline_access()` calls `is_present` three times | holds (lines 175, 218, 239) |
| fold both sides; upper-case column keeps answering `TRUE` for `"BT"` | holds |
| upper-case `species_resident` with an object: `""` before, `ACCESS` after, same as `presence = NULL` | holds, measured (the output is bare `ACCESS` on most rows) |
| both mapping-code functions build names from the sets as given | holds in effect (`lnk_mapping_code()` lower-cases its own habitat columns, then passes the sets on as given) |
| Phase 1 test box, mapping-code box "fails on the unfolded function" | holds (`BT`, `Bt`) |
| Phase 1 test box, presence assertions | one clause false (finding 3) |
| `document()` touches the three `.Rd` files only | holds |
| lint adds nothing over `origin/main` | holds, measured |
| "Touches:" line | copied from the issue body; the diff also changes `R/lnk_mapping_code.R`, `man/lnk_mapping_code.Rd` and `man/lnk_pipeline_mapping_code.Rd`, which the checkboxes name. Not raised |

findings.md

| claim | verdict |
|---|---|
| the three `lnk_pipeline_access.R` lines and what they pass | holds |
| `.lnk_presence_fn()` at 269-272 as of the park; named-logical branch folds | holds |
| `test-lnk_pipeline_access.R:541` hand-made list | holds |
| log scripts call `is_present(tolower(...))` | 3 of 4 (finding 2) |
| `.lnk_presence_species_cols` does not lower-case (`R/utils.R:187-189`) | holds |
| line range 202-213 | wrong (finding 1) |
| `groups` gap, `.lnk_presence_groups()` lower-cases; link#626 filed | holds (issue open, created 2026-12-16 UTC) |
| "Measured at Phase 1": blocked segment reads `ACCESS`; `""` before; NULL path unchanged | holds, measured |
| `lnk_pipeline_access()` upper-case names behave as lower-case with the same `presence` | holds by reading the code |

progress.md

| claim | verdict |
|---|---|
| no plan file moved on main since the park | holds |
| 6 failures on the old line | consistent with the assertions (4 + 2) |
| the filter covers seven test files | holds |
| 496 pass, 0 fail, 0 skip; 5 tibble warnings | not verified (those files include live database tests, not run here); the two permitted files give 157 and 21 pass, 0 fail, 0 skip |
| lint 37 each on the five files | holds: `lint_package()` without `load_all()`, 37 on both trees and identical (with `load_all()` it is 31 on both) |

Copies elsewhere

No other live statement of how `is_present()` treats case: nothing in `RUNBOOK.md`, `CLAUDE.md`, `README.md`, vignettes or `research/`. `planning/backlog.md` (section 55 and the 2026-12-14 verification line) describes the behaviour before this change, dated, as the move's input. The comments at `R/lnk_presence.R` above `.lnk_presence_groups()` and in `R/lnk_pipeline_prepare.R` ("reports lowercase") hold for every bundled table. `NEWS.md` is left to the merge, as decided.
