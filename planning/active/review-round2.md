# Code check, round 2 (#633, at 024f1d98)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14 headings, table rows skipped); no other heading read (none applies to a planning-document diff).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read; the diff changes no R, shell or spatial code (all their headings unread).

## Checks run on the round-1 fixes

- The reworded sentence ("the export's parts carry one long `access` column and the tiles `<sp>_access`, and neither a mapping code") is true: `R/lnk_scenario_export.R` writes one part row per segment and species with `%s AS access` (line 231) and no mapping-code column; `inst/extdata/tiles_habitat_v1.yaml` lists `access` under `species_cols`, named `<species>_access` in the tiles, and no mapping code. Its grammar reads as an ellipsis ("neither [carries] a mapping code") and its meaning holds.
- No copy of the old wording survives: `grep '<sp>_access'` over `planning/backlog.md`, `planning/active/*.md` and the bodies of #637 and #638 finds only the reworded sentences, findings.md:157 (a true statement about the tiles alone) and review-round1.md (quoting on purpose). No `#9043`/`#9044` remain outside task_plan.md:183's description and findings.md:45's note.
- #638's body carries the same Touches lines and the same reworded sentences as batches 58 and 59.
- The new bundle directory needs no new pretest map row: `^inst/extdata/configs/{config}/...` rows cover `config.yaml`, `parameters_barrier_rules.csv` and `README.md` for any bundle (`test-pretest.R:297`). `R/lnk_tiles_rollup.R` and `inst/extdata/tiles_habitat_v2.yaml` do need rows (`test-pretest.R:36`, `:297`), now covered by `data-raw/pretest_inputs.csv` in both Touches lines.
- Batch 57's `R/lnk_presence.R:161`/`:162` citations sit in `.lnk_presence_groups()` (line 153), below `lnk_presence()` (line 77), so an edit to `lnk_presence()` does move them, as the text says.
- Moves rows 43 and 44 and Order rows 57 to 59 have 7 cells each.

## Findings

- **[severity: fragile]** planning/backlog.md:647 — commit 024f1d98 added `data-raw/pretest_inputs.csv` to the **Touches:** line of batch 22 ("Publish in parallel, and the public read"), a batch an earlier pass wrote and move 14 carried and ticked (merged in PR #506). Neither the commit message nor round 1 asked for it, PR #506's file list holds no `data-raw/pretest_inputs.csv` (nor `R/lnk_scenario_export.R`), and the repo's rule is that an earlier pass's text is history and is not edited. It looks like collateral of the edit that added the file to batches 58 and 59 (both lines start `data-raw/habitat_publish.R`, ...). It misstates what move 14 touched to anyone reading the done batch for precedent. Revert line 647 to origin/main's `` `data-raw/habitat_publish.R`, `R/lnk_scenario_export.R`, `RUNBOOK.md` ``.
  - **Rule:** none

- **[severity: fragile]** planning/backlog.md:1209 (batch 58's **Touches:**), task_plan.md batch 58, umbrella #638 batch 58 — `tests/testthat/test-lnk_publish.R` is missing from batch 58, which moves the tiles contract to v2. `.lnk_manifest_tiles_contract_stale()` (`R/lnk_tiles_build.R:571`) checks only entries whose key starts with the current contract's `tiles/v<n>/` and skips the rest; `test-lnk_publish.R:376-398` builds a `tiles/v1/config=default.pmtiles` entry and expects a zeroed fingerprint to be refused "under another tiles contract", which under a v2 contract is skipped, so that test fails in batch 58's phase (its `publish_tree_tiles()` helper at :407 also writes `tiles/v1/`). The file is listed in batch 59, in the same move, so the move's file set (and its lane) is right; a plan that takes one phase per batch would still meet a red test in batch 58 that batch 58 does not name. Add `tests/testthat/test-lnk_publish.R` to batch 58's Touches (backlog.md, task_plan.md, #638).
  - **Rule:** none

index, diff and changed files read from file
