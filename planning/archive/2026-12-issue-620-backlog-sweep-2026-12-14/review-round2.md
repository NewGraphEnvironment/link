# Code-check round 2: backlog pass #620 (staged `planning/backlog.md`, two draft issue bodies)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (all fourteen, table rows skipped), and "Documentation Staleness". The other standalone headings and the Security and Spreadsheets sections were not read (none names a tool, shape or pattern this markdown-only diff uses).
- code-check-r.md: no heading read; the diff holds no R code (0 read, every heading skipped).
- code-check-shell.md: no heading read; the diff holds no shell (the parser was run read-only, not edited).
- code-check-spatial.md: no heading read; nothing spatial in the diff.

## What was checked

- Parser: `backlog_moves.sh list` reads the move 41 row with 7 cells (`open 41 #99041 … open M — sonnet`); `lanes` (with `BACKLOG_ROOT`) prints `FREE` for 41 against 15, 17, 25, 37, 38, 40, and no new `CLASH`; `unplaced` over 615, 616, 620, 593 prints only #620. The Order row 55 has 7 cells and no `|` inside a cell.
- GitHub: #615 and #616 open with no comments, bodies matching the added text (#616: the step-timed KOTL rebuild says which step, the provincial run's per-group minutes whether other KO groups slowed; #615: folding is the smaller change). PR #618 merged 2026-12-14T17:47Z closing #593, after the park (17:27Z) and before the resume, so "after the report, before the go" holds; v0.110.0 is its release. #366 and #203 open. The peer searches named in the `**Verified:**` paragraph (fresh and knowledge, issues and PRs, four terms) all return 0.
- Code at `origin/main`: `is_present = function(sp) sp %in% present` (`R/lnk_presence.R:126`); every bundled presence table's species columns are lower case; three `is_present` calls in `R/lnk_pipeline_access.R` (175, 218, 239); `.lnk_presence_fn()`'s named-logical branch folds case; the #351 test holds it equal to `lnk_presence()`; the roxygen `@return` bullet and examples exist; all five Touches files exist. Nothing these premises rest on changed between c53bfc39 and `origin/main` (0.110.0 touched tiles, publish, catalog and export files only).
- Research issue body: NEWS 0.82.0 retires `log.bcfishobs_sha` (#451) and adds `log.bcfp_date_completed` under #474; 0.88.0 changes the `cabd.dams` load (#494, #499); the research file's `**Verified:**` reads 2026-10-13 and its pins table still names `bcfishobs_sha` as the bcfishobs pin.
- Round 1's fixes: the refusal condition reads consistently in batch 55, the Order row and the umbrella body (including its "Decided at the gate" line); the #616 track wording matches #616's body.
- Private references: none in the added lines or either body (no host, home path, private repo name or cross-repo `name#N`).

## Findings

- **[severity: fragile]** planning/backlog.md:1108-1112 (and the same sentences in the umbrella body's "Why here", changed:10) — "mapping code, which lower-cases its species before it asks" is true of the persist path only. `lnk_pipeline_mapping_code()` (exported) hands its species to `.lnk_presence_fn(presence)`'s `is_present` as given: `.lnk_mc_species()` (`R/lnk_mapping_code_rules.R:183-215`) says "Each set passed is used as given" and lower-cases only for its own both-sets check, and `lnk_mapping_code()` (exported) passes its `species_resident` / `species_anadromous` through the same way. The lower-casing that keeps persisted output safe is in `.lnk_mapping_code_persist()` (`sp_set <- tolower(species)`, `R/lnk_mapping_code.R:242`) and `.lnk_species_residence()` (`R/lnk_mapping_code.R:320`), the callers, just as `lnk_pipeline_access()` (exported) asks `is_present()` about whatever names the caller gave `barriers_per_sp`. So "no persisted output and no token moves" holds, but the next sentence understates what a refusal reaches: it changes an error-for-`FALSE` not only in `lnk_presence()` but for any outside caller of `lnk_pipeline_access()`, `lnk_pipeline_mapping_code()` or `lnk_mapping_code()` that passes upper-case species with an `lnk_presence` object (today a silent skip or an empty mapping code). That sentence is what the owner is asked to decide on, so it should name the reach, and the mapping-code clause should say the lowering happens in the persist path's caller, not in mapping code itself.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
