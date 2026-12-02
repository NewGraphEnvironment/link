# Review round 3 (#550)

Clean. No real findings.

Probes run (in a `git archive` copy under $TMPDIR, removed afterwards):
- Script run against the shipped vocabulary.csv with two rows set to `next` (quoted cells, `introduced` and `retired`): `FILLED 3 9.9.9`, and the output is byte-identical (`cmp`) to `.lnk_vocabulary_fill()` run through `pkgload::load_all()` on the same input.
- Run from a subdirectory: refuses loudly (`cannot open compressed file 'DESCRIPTION'`), no write; same behaviour as before the change.
- `R/lnk_vocabulary.R` has no top-level code beyond function definitions and roxygen; its one `digest::` call is inside another function body, so `source()` needs only base R and utils. `%||%` is not used by the sourced file.
- Tests: all three skip (not fail) when `data-raw/` or `R/` is absent (R CMD check); the throwaway profile is a `local_tempfile`, the namespace-list path is a tempfile in the parent's session tempdir, and the repo is a `local_tempdir` — nothing is left behind. Missing hook output would fail loudly (`readLines` on an absent file).
- Not covered by the tests: CRLF in the real file (the fill function's own tests cover it, and the byte comparison above matches the `load_all()` path).

## Checklist read
code-check.md (mechanisms: a guard that fails toward pass, verification that reads its own output, a wrapper's exit is not the work), code-check-r.md (a `data-raw/` script must load the source tree; `on.exit()` at top level; `R CMD check` tests against the installed package), code-check-shell.md (cd failures, tempdir cleanup).
