## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14 headings: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). Rules-that-stand-alone headings not read (none names a tool or shape this merge uses).
- code-check-r.md: by heading, 2 read ("Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "Tests that silently do not run"); the rest not read.
- code-check-shell.md: by heading, 1 read ("`git diff a..b` compares TIPS; a change on `a` shows up as the branch's"); the rest not read.
- code-check-spatial.md: by heading, 0 read (no spatial code in the merge).
- index, diff and changed files read from file.

## What was checked

- **Hand resolutions (NEWS.md, CLAUDE.md).** Merged NEWS.md lines 1-9 are byte-identical to the branch's development block, and lines 10 onward byte-identical to main's whole NEWS.md (`# link 0.108.2` once, then 0.108.1). Merged CLAUDE.md is main's lines 1-18, then the branch's #553 status block (11 lines, identical to the branch's), then main's lines 19 onward unchanged. Nothing lost or duplicated, and the newest status sits first.
- **What main added against the branch's invariants** (`git diff <merge-base> 6eb7de61^2`, added lines): no `acc-v9`, `acc-v10`, `KO`, kokanee, paused-species, CARP or `species_modelled` reference. Lines the branch added that mention 0.108.1 or the crossings CSV are all time-qualified history (planning archive, evidence stamps).
- **Tests on the merged tree** (a `--shared` clone at 6eb7de61 in the scratchpad, `origin/main` set to d3e12b17, fresh 0.60.1 library, `NOT_CRAN=true`): test-pretest.R 37 (1 skip, the fresh-pins check), test-lnk_vocabulary.R 30 (append-only against origin/main ran), test-lnk_config.R 47, test-lnk_csv_sync.R 12, test-dictionaries.R 43, test-lnk_pipeline_load.R 13, test-lnk_pipeline_species.R 9, test-lnk_log.R 111, test-lnk_wsg_deps.R 3: 0 failed, 0 errors. Note: ~/.Renviron's PG* reached the local docker fwapg, so the DB tests ran there; they created and dropped their own `zz_lnk_t*` / `zz_test372_*` schemas, none left behind.
- **Generated files:** `devtools::document()` in the clone left the tree clean, so no man/*.Rd is stale. Main changed no file under `inst/`, so no provenance checksum or `configs/README.md` is stale against the branch's edits. DESCRIPTION is main's 0.108.2, which the release promotes from.
- **Other auto-merged files** (RUNBOOK.md, planning/backlog.md, research/bcfp_table_map.md): main's hunks touch lines the branch did not; contents as on each side.

## Clean
No issues found.
