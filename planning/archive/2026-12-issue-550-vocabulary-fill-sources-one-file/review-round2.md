# Review round 2 (#550)

## Findings

Clean. No real issues.

- Refusal-test regexes: "first heading" and "already tagged" each match only their own check's message. "bump the version" appears in both the DESCRIPTION message and the tag message, but the notbumped fixture is untagged and its NEWS heading also reads 9.9.8, so with the DESCRIPTION check removed the NEWS check fires ("first heading", no match) and the test fails. The tagged fixture passes the DESCRIPTION and NEWS checks, so only the tag check can produce "already tagged". Each case still discriminates its own check.
- Claims checked against the code: .lnk_vocabulary_fill, _read_path and _version_ok use base R and utils only (utils::read.csv, readBin, regmatches). The file's one digest:: call (line 328) is inside a function body, and the only top-level assignments are c() vectors. data-raw/vocabulary_version_fill.R is not in PRETEST_LINK_PATHS (data-raw/pretest.R:109-111). The script uses git (system2) and base R only. test-lnk_vocabulary.R passes (133, 0 failures) under NOT_CRAN=true.

## Checklist read

code-check.md (Restore the bug and prove the guard fires; A guard's scope, escape hatches, and remedies), code-check-r.md (`data-raw/` script must load the source tree), code-check-shell.md (A failed `cd`; `a && b || c`).
