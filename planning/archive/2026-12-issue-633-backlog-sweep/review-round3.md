# Code check, round 3 (#633, at e2d9aed5)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14 headings, table rows skipped); no heading under `## Rules that stand alone`, `## Security` or `## Spreadsheets and PDFs` read beyond the index (the diff is planning prose: no code, credentials or spreadsheets).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read in full; the diff changes no R, shell or spatial code (all their headings unread).

## The mechanism behind rounds 1 and 2

The Touches lines were derived from the files each batch's described change edits directly (the function, its
test, its contract file, the driver). They were not derived from what reads those files or the contracts and
enumerations they change: the pre-run gate's map that must list every new `R/` and `inst/extdata` file
(round 1), the Rd that roxygen generates from an edited roxygen block (round 1), and a test that builds an
entry under the contract version a batch moves (round 2). By construction the candidate set is therefore,
per batch: (a) every guard test that enumerates files, bundles or exports; (b) every generated file whose
source block or whose family the batch edits (Rd, `NAMESPACE`, the dictionary README); (c) every test or
fixture that hard-codes the contract version, key, fingerprint or column set the batch changes; (d) docs
that state the changed key or contract (RUNBOOK, roxygen). The table below walks it.

## Enumeration

Method: each name below grepped over `tests/`, `man/`, `data-raw/` (not `data-raw/logs/`), `inst/`, `R/`,
`vignettes/`, `_pkgdown.yml`, `NAMESPACE`, `RUNBOOK.md`, `README*`. "Changes" means the batch's described
change would very likely edit it.

### Batch 57 (#626): fold or refuse case in `lnk_presence(groups =)`

| what the batch edits | hit | changes in 57? | in 57's Touches? |
|---|---|---|---|
| `lnk_presence()` body (`R/lnk_presence.R:115`) | `R/lnk_presence.R` | yes | yes |
| its roxygen `groups` bullet | `man/lnk_presence.Rd` | yes | yes |
| (same) family `pipeline` "See also" in 17 Rd | `man/lnk_pipeline_*.Rd` etc. | no (only the name is linked; no new export) | n/a |
| line refs `R/lnk_presence.R:161`, `:162` | `inst/extdata/configs/dictionary_presence_groups.csv` | yes, if lines are added above them | yes |
| (rendered) | `inst/extdata/configs/README.md` (lines 214 to 221) | yes, with the dictionary | yes |
| (checker) | `tests/testthat/test-dictionaries.R:273` | no (checks the refs, holds no number) | n/a |
| a test pinning the fold | `tests/testthat/test-lnk_presence.R` | yes | yes |
| `.lnk_presence_groups()` (bundle path, already lower case) | `R/lnk_pipeline_prepare.R:742`, `R/lnk_pipeline_run.R:317`, `R/lnk_presence_check.R:217`, `R/lnk_vocabulary.R:289` | no (they pass the bundle's lower-cased groups; the acc spec reads `.lnk_presence_groups()`, not the argument) | n/a |
| callers passing `groups =` by hand | none in `R/`, `tests/`, `data-raw/*.R` but `lnk_presence.R`'s default | no | n/a |
| pre-run gate map | `data-raw/pretest_inputs.csv:20` already maps `R/lnk_presence.R` | no (no new file) | n/a |

### Batch 58 (#630): a new bundle, an export column, tiles contract v2, a trial publish

| what the batch edits or adds | hit | changes in 58? | in 58's Touches? |
|---|---|---|---|
| a new bundle (`extends: default_tuned`, own `parameters_barrier_rules.csv`, `config.yaml`, README) | new dir | yes | yes (new) |
| bundle enumerations: `test-lnk_config.R:590, :774, :907, :919`; `test-lnk_barrier_rules.R:223`; `test-lnk_vocabulary.R:273-287` | those files | likely (each lists the `default` family by name) | yes |
| dynamic bundle guards: `test-dictionaries.R` (`bundle_names()`), `test-lnk_log.R:257`, `test-lnk_rules_build.R:1546`, `test-yaml_locale.R:11` | those files | no (they read every bundle dir; the bundle must pass them, no edit) | n/a |
| pre-run gate map rows for the bundle's files | `data-raw/pretest_inputs.csv:106-143` (`{config}` patterns) | no row needed for the bundle | n/a |
| vocabulary: does the new bundle need a token row? | `R/lnk_vocabulary.R:302-308` | no: only rules with `outcome != "barrier"` enter the acc spec, and the dictionary accepts only `barrier` | n/a |
| `inst/extdata/vocabulary.csv` | | no | n/a |
| barrier rule code (`outlet_drop` from `pscis_assessment`, `applies_to` PSCIS only, `R/lnk_barrier_rules.R:77-82, :336`) | `R/lnk_barrier_rules.R` | no (rule rows only, as the text says) | n/a |
| export column (`.lnk_export_cols()` / crate contract) | `R/lnk_scenario_export.R` | yes | yes |
| (fixtures built from the contract) | `tests/testthat/helper-export.R:179`, `test-lnk_scenario_export.R:4, :123` | yes / likely | yes |
| (generic readers of the contract) | `R/lnk_db_load.R:84`, `.lnk_catalog_cols` (`:229`), `R/lnk_tiles_diff.R:20`, `test-lnk_tiles_build.R:196`, `test-lnk_tiles_diff.R:226`, `test-lnk_db_load.R:138` | no (they read `.lnk_export_cols()` and load a missing optional column NULL, as for `access`) | n/a |
| tiles contract v2 (`.lnk_tiles_contract_path()`, `.lnk_tiles_fingerprints`) | `R/lnk_tiles_build.R:5, :60` | yes | yes |
| (new file) | `inst/extdata/tiles_habitat_v2.yaml` | yes | yes (new) |
| (map row for it) | `data-raw/pretest_inputs.csv` | yes | yes |
| tests pinning v1 key, version or fingerprint | `test-lnk_tiles_build.R:9, :32-35, :239`; `test-lnk_scenario_export.R:357-505`; `test-lnk_publish.R:380-459` | yes | yes (all three) |
| `test-lnk_tiles_diff.R:47` ("the v1 tiles fingerprint did not move") | | no (compares current against pinned; holds under v2 once v2's row is added; only its comment names v1) | n/a |
| change tiles (`R/lnk_tiles_diff.R`, its fingerprint over `.lnk_tiles_pivot_sql()`) | | no (pivot already reads a text column with `max()`; the diff passes its own columns) | n/a |
| roxygen naming `tiles/v1/` and `tiles_habitat_v1.yaml` (`R/lnk_tiles_build.R:351-394, :518`) | `man/lnk_tiles_build.Rd` | yes | yes |
| docs naming the key and contract | `RUNBOOK.md:1494, :1765, :1775` | yes | yes |
| publish driver and manifest checks | `data-raw/habitat_publish.R:16`, `R/lnk_publish.R:73-76` | yes | yes |
| crate version check in `.lnk_export_spec()` (if the crate route) | `R/lnk_scenario_export.R:31` | possibly | yes (file listed) |
| `DESCRIPTION` crate floor | `DESCRIPTION:30` | no (the floor stays low on purpose; the version is checked in `.lnk_export_spec()`) | n/a |
| research write-up | `research/barrier_rules.md` | yes | yes |
| README, vignettes, `_pkgdown.yml` | no hit for tiles or the export column | no | n/a |

### Batch 59 (#631): a new exported roll-up function, written beside the tiles with a manifest entry

| what the batch edits or adds | hit | changes in 59? | in 59's Touches? |
|---|---|---|---|
| a new exported function, its test, its Rd | new files | yes | yes (new) |
| `NAMESPACE` | | yes | yes |
| map row for the new `R/` file | `data-raw/pretest_inputs.csv` (every `R/` file has a row; `test-pretest.R`) | yes | yes |
| roxygen `@family` of the new function: its siblings (`lnk_tiles_build`, `lnk_tiles_diff_build`, `lnk_catalog`, `lnk_db_load`, `lnk_scenario_export`, `lnk_downstream_*`) are all `@family export`, so their Rd "Other export" lists regenerate | `man/lnk_catalog.Rd`, `man/lnk_db_load.Rd`, `man/lnk_downstream_files.Rd`, `man/lnk_downstream_load.Rd`, `man/lnk_scenario_export.Rd`, `man/lnk_tiles_build.Rd`, `man/lnk_tiles_diff_build.Rd` | yes (#593's `lnk_tiles_diff_build()` regenerated all six then existing, commit 241cbb0b) | only `man/lnk_catalog.Rd`; `man/lnk_tiles_build.Rd` is in 58 only; the other five absent |
| (if `@family compare` instead, beside `lnk_rollup_wsg()`) | 10 compare-family Rd | yes under that option | none listed |
| manifest writer / reader / regressions | `R/lnk_scenario_export.R`, `R/lnk_catalog.R` + Rd, `R/lnk_publish.R` | yes | yes |
| (their tests) | `test-lnk_publish.R` | yes | yes |
| (carry-forward tests) | `test-lnk_scenario_export.R` or the new test file | possibly (#593 put its manifest tests in its own test file) | not reported |
| `test-lnk_catalog.R` | | possibly (#593 edited `R/lnk_catalog.R` without it) | not reported |
| a published table's own contract file under `inst/extdata/` | | possibly (tiles and change tiles each have one); the map row is already listed | not reported |
| publish driver | `data-raw/habitat_publish.R` | yes | yes |
| docs | `RUNBOOK.md` | yes | yes |
| `lnk_rollup_wsg()` (read back against, not edited) | `R/lnk_rollup_wsg.R` | no | n/a |

### Other checks

- Every non-new Touches path in batches 57 to 59 exists; every path marked "a new" is absent.
- `git diff 2646f77f -- planning/backlog.md` has 0 removed lines and 89 added: the `**Verified:**` paragraph
  dated 2026-12-17 naming #633, two Moves rows, three Order rows and batches 57 to 59. No other batch's
  Touches line differs from origin/main's (batch 22's is restored).
- Moves rows 43 and 44 and Order rows 57 to 59: 7 cells each (backtick-aware split). Umbrellas #637 (move 43)
  and #638 (move 44) match; lanes O and P are new; `backlog_moves.sh lanes` prints FREE for every pair of 15,
  17, 25, 42, 43, 44.
- No `#9043` or `#9044` in `planning/backlog.md` or in the bodies of #637 and #638.
- The batch sections agree with #637's and #638's bodies (Touches lines identical but #638's parenthetical
  "the name is the plan gate's"; #637 omits backlog's sentence on the dictionary line refs, which adds
  nothing a session acts on differently).
- `**Verified:**` facts re-checked: a32f1aa4 is 0.112.2; `intersect(groups[[grp_name]], species_cols)` at
  `R/lnk_presence.R:115` there; #626, #630, #631 carry no comments; `outlet_drop` rows run in
  `data-raw/logs/barrier_rules_341/rules_in_place.csv`; #635 and #636 were filed after the frozen set.
- Public text: no host, port, tunnel, login or private repository in the new lines. `progress.md`'s resume
  block names the checkout path under the home directory, as 49 archived `progress.md` files on main already
  do (the planning skill writes it); not a machine fact.

## Findings

- **[severity: fragile]** planning/backlog.md:1236 (batch 59's **Touches:**), the same line in task_plan.md
  ("its test and Rd ... `R/lnk_catalog.R` and its Rd") and in umbrella #638's batch 59 — the batch adds an
  exported function to the export side, whose siblings (`lnk_tiles_build()`, `lnk_tiles_diff_build()`,
  `lnk_catalog()`, `lnk_db_load()`, `lnk_scenario_export()`, `lnk_downstream_files()`,
  `lnk_downstream_load()`) are all `@family export`, so `devtools::document()` rewrites the "Other export"
  list in each of their Rd files. The line lists `man/lnk_catalog.Rd` only; `man/lnk_db_load.Rd`,
  `man/lnk_downstream_files.Rd`, `man/lnk_downstream_load.Rd`, `man/lnk_scenario_export.Rd` and
  `man/lnk_tiles_diff_build.Rd` are missing, and `man/lnk_tiles_build.Rd` is listed in batch 58 only though
  batch 59 rewrites it again. Precedent: #593's `lnk_tiles_diff_build()` (commit 241cbb0b) changed exactly
  those six sibling Rd files. Same mechanism as rounds 1 and 2 (a generated file read from the edited
  roxygen family, not edited directly). The lanes do not move (no open move names these Rd files, and
  batch 58 is in the same move), so the cost is a plan's file list that omits five generated files and a
  `devtools::document()` diff that looks unplanned. Add the five to batch 59's Touches and
  `man/lnk_tiles_build.Rd` there too (backlog.md, task_plan.md, #638); the `compare` family would instead
  rewrite the ten compare-family Rd, so the line could also say the family is decided at the plan gate.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" (every committed derived artifact) ; code-check.md "A guard's scope, escape hatches, and remedies" (terminate by enumeration)

index, diff and changed files read from file
