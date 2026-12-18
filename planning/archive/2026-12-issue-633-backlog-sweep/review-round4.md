# Code check, round 4 (#633, at 78484188): terminal check of round 3's enumeration

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14 headings, `|` table rows and evidence blocks
  skipped). No heading under `## Rules that stand alone`, `## Security` or `## Spreadsheets and PDFs` read
  beyond the index: the diff is planning prose, with no code, credentials or spreadsheets.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read in full. The diff changes no R,
  shell or spatial code, so no heading names a tool, shape or pattern it uses (all their headings unread).

## 1. Round 3's "changes: yes" rows against the Touches lines now

Every row round 3 marked as a file the batch would change is in that batch's `**Touches:**` line in
`planning/backlog.md`:

- Batch 57 (line 1189): `R/lnk_presence.R`, `man/lnk_presence.Rd`, `dictionary_presence_groups.csv`,
  `inst/extdata/configs/README.md`, `test-lnk_presence.R`. All present.
- Batch 58 (line 1209): the new bundle dir, `test-lnk_config.R`, `test-lnk_barrier_rules.R`,
  `test-lnk_vocabulary.R`, `R/lnk_scenario_export.R`, `helper-export.R`, `test-lnk_scenario_export.R`,
  `R/lnk_tiles_build.R`, the new `tiles_habitat_v2.yaml`, `pretest_inputs.csv`, `test-lnk_tiles_build.R`,
  `test-lnk_publish.R`, `man/lnk_tiles_build.Rd`, `RUNBOOK.md`, `data-raw/habitat_publish.R`,
  `R/lnk_publish.R`, `research/barrier_rules.md`. All present.
- Batch 59 (line 1236): the new function, test and Rd, `NAMESPACE`, `pretest_inputs.csv`, all seven
  `@family export` Rd (`lnk_catalog`, `lnk_db_load`, `lnk_downstream_files`, `lnk_downstream_load`,
  `lnk_scenario_export`, `lnk_tiles_build`, `lnk_tiles_diff_build`), `R/lnk_scenario_export.R`,
  `R/lnk_catalog.R`, `R/lnk_publish.R`, `test-lnk_publish.R`, `data-raw/habitat_publish.R`, `RUNBOOK.md`.
  All present.

## 2. Completeness of round 3's enumeration

Grepped over `tests/`, `man/`, `data-raw/` (not `logs/`), `inst/`, `R/`, `vignettes/`, `_pkgdown.yml`,
`NAMESPACE`, `RUNBOOK.md`, `README*`, `research/`:

- **(a) functions and contracts.** The export contract is crate's (`.lnk_export_spec()`), so a new column is a
  crate change plus `R/lnk_scenario_export.R` (version check, part SQL); `lnk_db_load()` and
  `.lnk_catalog_cols()` read `.lnk_export_cols()` generically. The change-tiles fingerprint
  (`.lnk_tiles_diff_fingerprint()`) hashes its own contract's SQL through `.lnk_tiles_pivot_sql()`, which
  already handles a non-logical column, so batch 58 need not edit `R/lnk_tiles_diff.R`. The manifest helpers
  live in `R/lnk_publish.R`, `R/lnk_scenario_export.R`, `R/lnk_tiles_build.R` (all listed in move 44).
- **(b) references.** `tiles/v1` and `tiles_habitat_v1.yaml` hits outside logs: `R/lnk_tiles_build.R`,
  `man/lnk_tiles_build.Rd`, `RUNBOOK.md`, `data-raw/habitat_publish.R`, `test-lnk_publish.R`,
  `test-lnk_scenario_export.R`, `test-lnk_tiles_build.R`, the v1 yaml itself: all in batch 58. Line-number
  citations of the edited R files: only `dictionary_presence_groups.csv` (batch 57, listed). Tests pinning the
  export's shape (`helper-export.R:179`, `test-lnk_scenario_export.R:4, :123`) are listed; the others read
  `.lnk_export_cols()`. `_pkgdown.yml` has no reference index. Enumerations naming the latest bundle
  (`default_minimal_mad`, #601): `test-lnk_config.R`, `test-lnk_vocabulary.R`, `RUNBOOK.md` (listed);
  `R/lnk_discharge.R:267` names bundles that *set* `discharge_fill`, which a child of `default_tuned`
  inherits rather than sets; `inst/extdata/configs/default_minimal/README.md` gained a line naming its child
  in #601, but `default_tuned/README.md` names none of its relatives, so neither is a very likely edit.
  Bundle files are covered by the `{config}` rows of `pretest_inputs.csv`.
- **(c) generated files.** `@family export` has exactly seven members (`R/lnk_catalog.R`, `R/lnk_db_load.R`,
  `R/lnk_downstream.R` x2, `R/lnk_scenario_export.R`, `R/lnk_tiles_build.R`, `R/lnk_tiles_diff.R`), all seven
  Rd in batch 59. No `@inheritParams`, `@rdname` or `@describeIn` reaches `lnk_presence` or any export-family
  function. Batch 57 adds no export and keeps `@family pipeline`; batch 58 adds no export (`NAMESPACE`
  unchanged), and `man/lnk_scenario_export.Rd` documents no export column, so it is not a 58 edit.

No file that would very likely change is missing from its batch's line.

## 3. Round 3's fix

- Batch 59's Touches, as the set of backticked paths, is identical in `planning/backlog.md:1236`,
  `planning/active/findings.md:135`, `planning/active/task_plan.md:158` and umbrella #638's body (byte
  compare of the sorted lists); `task_plan.md`'s Phase summary (lines 71 to 73) names the same files.
- `git diff 2646f77f -- planning/backlog.md` removes no line (0 removed, 76 non-empty added); commit 78484188
  changes only batch 59's Touches line in `backlog.md`.
- Moves rows 43, 44 and Order rows 57, 58, 59: 7 cells each (backtick-aware split).
- `backlog_moves.sh lanes`: FREE for every pair of 15, 17, 25, 42, 43, 44; no CLASH or UNKNOWN.
- Every non-new path in the three Touches lines exists; every absent one is marked "a new".

## Clean

No issues found. Round 3's enumeration is closed: every row it marked is in its batch's line, and the gaps
checked on (a), (b) and (c) produced no file a batch would very likely change that its line omits.

index, diff and changed files read from file
