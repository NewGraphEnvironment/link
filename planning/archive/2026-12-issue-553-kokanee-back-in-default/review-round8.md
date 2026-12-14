# Code-check round 8: the merge of origin/main (v0.108.2) into #553 (6eb7de61)

## Checklist read

- `code-check-python.md`: read in full (the branch's `decide.py` scripts are untouched by the merge).
- `code-check.md`: the prose of every H3 under `## Mechanisms` (evidence tables skimmed), with "A fix lands in one of two callers that share a harness" (its merge paragraph: grep the other side's added lines for the invariant's old form), "Written data outlives the fix", "One fact derived twice" and "A guard's scope, escape hatches, and remedies" applied below.
- `code-check-r.md`, by heading: "testthat counts an uncaught error under `error`, not `failed`", "`load_all()` refuses an installed dependency below the `Imports:` floor" (fresh 0.60.1 taken from a scratch library), "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "Inserting a helper between a roxygen block and its function rebinds `@export`", "`R CMD build` ships every top-level directory not in `.Rbuildignore`".
- `code-check-shell.md`, by heading: "`git diff a..b` compares TIPS" (every set below is from the merge base, `git diff $B <side>`), "Git plumbing calls whose default answers a different question" (`git show --cc` read for the hand hunks), "A verification command can be shadowed by a shell function or alias" (it was: this shell's `diff` is a function over `git diff`; every comparison below used `/usr/bin/diff` or `git diff --quiet`).
- `code-check-spatial.md`: headings scanned; nothing in the merge touches a spatial call.

Index, diff and changed files read from file.

## Enumeration

`B = 5532336b` (merge base). `M` = files main changed (`git diff --name-only $B 6eb7de61^2`), 69. `F` = files the branch changed (`$B 6eb7de61^1`), 67. `M ∪ F` = 133, and `git diff --name-only $B 6eb7de61` lists exactly 133: the merge touched no file outside the union.

### Set 0: one-sided files (130)

| set | size | check | result |
|---|---|---|---|
| M only | 66 | `git diff --quiet 6eb7de61^2 6eb7de61 -- f` | 66 of 66 equal main's copy |
| F only | 64 | `git diff --quiet 6eb7de61^1 6eb7de61 -- f` | 64 of 64 equal the branch's copy |

### Set 1: files in both M and F (3)

Each side's delta from `B` (non-blank `+`/`-` lines, sorted) compared with the delta the merge applies on top of the other parent.

| file | resolution | main's delta reproduced on branch parent | branch's delta reproduced on main parent | verdict |
|---|---|---|---|---|
| `CLAUDE.md` | hand | exact | exact | union, no hunk lost |
| `NEWS.md` | hand | exact | exact | union, no hunk lost |
| `RUNBOOK.md` | auto | exact | exact | union; main's hunk is §2 (the `1200000000` offset sentence), the branch's are §7; no overlap in subject |

### Set 2: branch code, test and bundle files checked against main's changes (20)

Main's R changes: `.lnk_pipeline_load_crossings`, `.lnk_pipeline_apply_fixes`, `.lnk_pipeline_apply_pscis` removed; `.lnk_pipeline_stage_fixes`, `.lnk_pipeline_stage_pscis` added; roxygen-only edits to `lnk_crossings_apply_overrides`, `.lnk_crossings_union`, `lnk_pipeline_break/classify/connect/run/pscis_build`. Paths: `data-raw/pretest_inputs.csv`, `data-raw/exp_gradient_extra_breaks.R`, `crossings.csv`, `user_crossings_misc`, `lnk_override`, the `lnk_deps_` temp-table test. Grep pattern covered all of these plus `crossing_fixes`, `pscis_fixes`, `pscis_modelledcrossings`, `relpersistence`, `pretest`.

| branch file | hits | behaviour relied on changed? |
|---|---|---|
| `R/lnk_pipeline_species.R` | line 4 roxygen names `lnk_pipeline_classify()` / `lnk_pipeline_connect()` | no: main changed only their examples |
| `inst/extdata/configs/default/config.yaml` | `user_modelled_crossing_fixes`, `pscis_modelledcrossings_streams_xref`, `user_crossings_misc` declarations and provenance | no: main left every declaration in place (`user_crossings_misc` stays "declared and loaded", `pretest_inputs.csv`) |
| `tests/testthat/test-lnk_csv_sync.R` | lines 38-41 list the same keys | no: same declarations |
| `tests/testthat/test-lnk_log.R` | line 1141, a comment naming `lnk_pipeline_run()` | no |
| `tests/testthat/test-lnk_config.R` | none | n/a |
| `tests/testthat/test-lnk_pipeline_species.R` | none | n/a |
| `tests/testthat/test-lnk_vocabulary.R` | none | n/a |
| `inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv` | none | n/a |
| `inst/extdata/configs/default/species_modelled.csv` | none | n/a |
| `inst/extdata/configs/default/wsg_species_presence_review.csv` | none | n/a |
| `inst/extdata/configs/default_mad/README.md` | none | n/a |
| `inst/extdata/vocabulary.csv` | none | n/a |
| `data-raw/logs/kokanee_return_516/build.sh` | none; it runs `wsg_run_one.R`, whose `lnk_pipeline_run()` calls the crossings step | no |
| `data-raw/logs/kokanee_return_516/compare.R`, `same_seg_lines.R` | none | n/a |
| `data-raw/logs/presence_check_516/kokanee_rule.R`, `scale.R`, `decide.py` | none | n/a |
| `data-raw/logs/presence_literature_590/ranges_eleven.R`, `decide.py` | none | n/a |

Reverse direction (main's added lines against the branch's invariant, "default pauses KO", `acc-v9`): main's added lines hold no `acc-v9`, `acc-v10`, `KO`, `paus`, `kokanee`, `species_modelled` or `vocabulary` outside its own review files. Main's tests that read `lnk_config("default")` (`test-lnk_pipeline_load.R` lines 219, 237, 262) call the load, prepare and break, which are species-agnostic; on the merged tree ADMS resolves to `BT CH CO PK SK RB` (no KO) and BULK gains KO, which the load-only BULK test does not read. Main's `test-pretest.R` #604 test reads only the four bundles' crossing override files, which the branch did not touch.

### Set 3: generated and checksummed artifacts

| artifact | changed by | check on the merged tree | verdict |
|---|---|---|---|
| `man/*.Rd` (6: five from main, `lnk_pipeline_species.Rd` from the branch) | both, disjoint | `roxygen2::roxygenise()` on a `git archive` of 6eb7de61 (fresh 0.60.1 from a scratch library), `/usr/bin/diff -r` against the committed `man/` | identical |
| `NAMESPACE` | neither | same run | identical |
| `default/config.yaml` provenance checksums | branch | sha256 of `species_modelled.csv` (`aae0f5f1…`) and `overrides/wsg_species_presence_overlay.csv` (`7df0c6a3…`) equal the recorded checksums; main changed nothing under `inst/` | consistent |
| `inst/extdata/vocabulary.csv` | branch | equal to the branch's copy; `next` fields: merged 2 (`acc-v10` introduced, `acc-v9` retired), main 0, so the 0.108.2 release filled nothing the branch needs | consistent; the fill at 0.109.0 is still owed |
| `configs/README.md`, `rules.yaml` | neither | not in M or F | unchanged |
| `DESCRIPTION` | main (0.108.1 → 0.108.2) | merged reads 0.108.2 | consistent with NEWS's top released heading |

Executed on the merged tree (DB-gated tests forced to skip; git-gated tests skip in an archive): 105 test files, 1,766 `test_that()` blocks, 0 with `failed > 0 | error`, 273 skipped. The three tests that sit across the two sides ran rather than skipped: `test-pretest.R` "the crossing override files map to crossings, misc to none (#604)" (36 expectations), `test-lnk_config.R` "no shipped bundle pauses a species since kokanee's return (#516)" (15), `test-lnk_vocabulary.R` "each shipped config resolves to its tokens" (4); all pass. `lnk_vocabulary_resolve(lnk_config("default"))` gives `cut-full-top-5 acc-v10 grad-seg q-fwapg`, `species_paused` empty. One live test (`test-snapshot_bcfp_lib.R`, `cabd_live`) connects to the local fwapg by its own helper and made and dropped its own scratch schema.

### Set 4: the two hand resolutions (`git show --cc 6eb7de61`)

| file | lost | duplicated | ordering |
|---|---|---|---|
| `NEWS.md` | nothing (Set 1) | no: one `# link (development version)` (line 1), one `# link 0.108.2` (line 10), then 0.108.1 (line 20) | right: the unreleased branch entry sits above 0.108.2, with a blank line added between them, so `/gh-pr-merge` renames line 1 to `# link 0.109.0` over DESCRIPTION's 0.108.2 |
| `CLAUDE.md` | nothing (Set 1) | no: `Status (2026-12-12)` occurs once | right: 2026-12-13 (#553) above 2026-12-12 (#609) above 2026-12-07, newest first |

## Clean

No lost hunk, no wrong release ordering, no stale generated or checksummed artifact, and no branch code reading behaviour main changed. Outside this review's scope and not a defect of the merge: an untracked `review-round6.md` sits in this archive directory in the working tree.
