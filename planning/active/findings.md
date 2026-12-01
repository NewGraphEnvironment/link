# Findings — Backlog move 26 (#550)

## Issue context

Umbrella #550, batch 35, one member #545 (see `task_plan.md`). Issue #545: `data-raw/vocabulary_version_fill.R` calls `pkgload::load_all()` only to reach `.lnk_vocabulary_fill()` and `.lnk_vocabulary_read_path()`; `load_all()` refuses an installed dependency below DESCRIPTION's `Imports:` floor (fresh below 0.57.0 today), so the fill stops after the release bumped DESCRIPTION and NEWS. It stops loudly and commits nothing: fragile, not broken. Options: (1) source `R/lnk_vocabulary.R` alone; (2) keep `load_all()` and document the floor requirement.

## Read at the plan (2026-12-01)

- `R/lnk_vocabulary.R`: top level is functions plus two character vectors (`.lnk_vocabulary_barrier_inputs`, `.lnk_vocabulary_acc_cols`); `utils::read.csv` in `.lnk_vocabulary_read_path()`; `digest::digest` only inside a function body (line ~328). So `source()` needs `utils` only.
- The fill and the reader call `.lnk_vocabulary_version_ok()`, same file. No other link function.
- Existing tests for the internals use `link:::` (installed or `load_all()`), so they do not cover the script; no test runs it.
- `planning/active/` on main held #549's files (the archive step left them; its README exists). Removed in the baseline commit, recoverable from git history.

## Errors Encountered

| Error | Resolution |
|-------|------------|
