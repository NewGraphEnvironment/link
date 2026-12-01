# Plan review for #550 (move 26, batch 35: #545)

Blockers raised: 1
Owner forks: 0

Reviewer: a Plan subagent, read-only, 2026-12-01. Probed and folded as below.

- **Blocker, folded:** the first draft's end-to-end test emptied `R_LIBS*` to hide packages, but `.Library` holds pkgload, fresh and digest and cannot be removed that way, so the test would pass or fail on fresh's version, not on the fix. Phase 1 now asserts what loaded (`loadedNamespaces()` from an `R_PROFILE_USER` finalizer) and proves the restore-the-bug case against `main`'s script. Acceptance reworded to "no non-base namespace loaded".
- **Gap, folded:** `system2` has no cwd (use `withr::local_dir()`); NEWS heading and DESCRIPTION Version must be rewritten together; the tag refusal needs a commit with a git identity; the skip helper lives in the test file.
- **Ordering, folded:** Phase 2's byte comparison names a fallback where this host's fresh is below the floor.
- **Scope, folded:** RUNBOOK edit cut to one clause with the PR body naming it (a later move edits RUNBOOK); `CLAUDE.md` lines 1876, 1880 and the status block's "Owed" line re-read.
- **Assumption, folded:** the static grep guard stays as a cheap check only.
- Confirmed with evidence: `R/lnk_vocabulary.R` runs no call at source time; the three helpers use base and `utils` only; the script is not in `PRETEST_LINK_PATHS`; `git tag -l` in a repo with no commits is fine.

## Files the plan names

data-raw/vocabulary_version_fill.R
R/lnk_vocabulary.R
tests/testthat/test-lnk_vocabulary.R
tests/testthat/test-driver_config.R
data-raw/pretest.R
CLAUDE.md
RUNBOOK.md
NEWS.md
DESCRIPTION
planning/backlog.md
