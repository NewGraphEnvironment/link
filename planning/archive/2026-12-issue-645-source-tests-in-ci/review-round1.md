# Code review, round 1 (branch 645, net diff against origin/main)

## Checklist read
- code-check.md: the H3 prose under `## Mechanisms` (guard that fails toward pass; a wrapper's exit is not the work; proxy is not the property), plus the index lines for CI/test headings; the other headings not read (not named by this diff).
- code-check-r.md: headings read for testthat skips, `as.data.frame()` of results, `table()`/`grepl` use, `devtools::test()` (about 6 headings in full; the rest, over 100, not read).
- code-check-shell.md: headings read for GitHub Actions `run:` steps, `shell: Rscript {0}`, `git rev-parse` (about 4 in full; the rest not read).
- code-check-spatial.md, code-check-python.md: not applicable (no spatial or Python code in the diff); not read beyond the index.
- Changed files: `.github/workflows/R-CMD-check.yaml` in full; `NEWS.md` top; `tests/testthat/test-driver_config.R` top lines; the touched parts of `CLAUDE.md` (via diff); `tests/testthat/test-lnk_vocabulary.R` (`vocab_base`, the append-only test); the shared flows workflow at `v1` for the concurrency shape; `planning/active/progress.md` skimmed. Net diff touches no file under `inst/` (0 files).
- index, diff and changed files read from file.

## Checks made
- Skip extraction (`t$results` walk, `expectation_skip`, `table()` -> `Freq` renamed after the `Freq > 0` filter) is consistent; the empty-skips path sets `absent <- FALSE` so the later `any(absent)` is safe.
- The append-only test is pinned by name in `as.data.frame(res)` with `nrow == 1`, `!skipped`, `nb >= 1`; a skip for want of `origin/main` is therefore caught twice (this check and the `absent` regex) and an upstream `git rev-parse --verify` step runs before it.
- Failure gating (`failed > 0 | error`) runs after the append-only check and the stop propagates a non-zero exit under `shell: Rscript {0}`.
- The measured skip reasons (database, CI, tippecanoe, fwapg, `LNK_FWAPG_CURRENT`, fresh checkout beside link, collation) match none of the `absent` alternatives, as intended; the sibling-checkout skip is deliberately outside it.
- Concurrency group equals the shared workflow's for pull requests (unique per run, so `cancel-in-progress` never fires there, same as the shared job); for pushes the group is shared with `cancel-in-progress: false`, so runs queue and a pending one is replaced. This is a behaviour difference from the shared job, not a defect for an advisory job.
- CLAUDE.md / NEWS.md claims agree with the workflow (regex words, advisory status, `PG*` unset).

## Clean
No issues found.
