# Code-check round 6 (round 5's fix and the enumeration), #533, 2026-11-29

## Checklist read

- **code-check.md** (14 read, 24 not read): the prose of every H3 under `## Mechanisms` ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice"); table rows skipped.
- **code-check-r.md** (8 read, 126 not read): "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file"; "A library call that dispatches on a global option is not a pure function"; "`tryCatch(warning = )` DISCARDS the value the expression produced"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "Tests that silently do not run"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included"; "A `skip_if_not()` skips only its own `test_that()` block"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent".
- **code-check-shell.md** (0 read, 75 not read): the fix holds no shell.
- **code-check-spatial.md** (0 read, 99 not read): no spatial tool.

Method: a detached worktree of HEAD (`fec8b2cf`) in a scratch directory; `yaml_reader_refs_text()` and `yaml_reader_refs()` extracted from the test file by parsing and run on generated files under `LC_ALL=en_US.UTF-8`, `C` and `C.UTF-8` (R 4.5.2, pkgload 1.5.0). The whole test file run in the worktree (`load_all()` + `test_file()`, `NOT_CRAN=true`) under both locales: 6 blocks, 0 failed, 0 errors, 0 warnings. Today's `R/` scans empty in 0.76 s under both. The worktree is removed.

## Findings

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:88-92 (the `value[is_str]` vapply) and the comment above it ("getParseText() gives the token whole"): for a string literal of 1,000 characters or more, `getParseData()` gives a placeholder and `getParseText()` rebuilds the token by slicing the source line with `substr()`, which counts characters, at `col1`/`col2`, which count bytes. Probed: on `x <- 'é'; z <- '<1000 a>'` under en_US.UTF-8, `col2` of `'é'` is 9 (bytes) and the rebuilt long token starts one character late, losing its opening quote. The `str2lang(t)` that follows has no `tryCatch`, so the test errors with a parse error at `<text>` that names neither the file nor YAML. Under UTF-8 a long string literal with a non-ASCII character before it on its first line, or inside it on its last line, errors the R/ scan block this way (two probes: "unexpected INCOMPLETE_STRING", "unexpected ')'"); the same input under `LC_ALL=C` slices correctly (bytes both sides). It fails loud, not toward pass, and R CMD check's non-ASCII-in-code warning keeps such a line out of `R/` today, so this is a false comment plus a confusing error rather than a miss. Remedy: slice the source by bytes (or take a long string's value from the parse tree) rather than trusting `getParseText()`, or narrow the comment to ASCII lines.
  - **Rule:** code-check-r.md "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file"

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:96-103 (the recursive `parse(text = value[i])`): whether a string's value parses as R depends on the session's `LC_CTYPE`, so the scan's verdict on fixed, ASCII-only source changes with the locale it runs in. Probed: `z <- eval(str2lang('\u00e9 <- 1; yaml::read_yaml(p)'))` and `z <- eval(parse(text = 'f <- function(p) { \u00e9 <- p; yaml::read_yaml(\u00e9) }'))` are caught under en_US.UTF-8 and C.UTF-8 and missed under `LC_ALL=C`, where the value's non-ASCII identifier is a parse error the `tryCatch` turns into "not code". The property the test guards (what `R/` names) does not depend on locale, and the round-5 record cites `LC_ALL=C` runs as evidence; CI and the hosts run UTF-8, where it is caught, and the form needs a `\u`-escaped identifier inside code held in a string, so nothing in `R/` is near it. Remedy: parse the values under a fixed UTF-8 `LC_CTYPE` (`withr::local_locale(c(LC_CTYPE = "en_US.UTF-8"))` around the recursive parse), or say in the comment that the string half is judged in the session's locale.
  - **Rule:** code-check-r.md "A library call that dispatches on a global option is not a pure function"

No other finding.

## Table 1: the enumeration, re-derived

Token population from R 4.5's grammar (`gram.y` `%token` list) plus literal tokens, then probed through `getParseData()`:

| Token | Emitted by getParseData | Name-carrying | In enumeration | Verdict (probed) |
|---|---|---|---|---|
| SYMBOL, SYMBOL_FUNCTION_CALL | yes | yes | yes | scanned; backtick escapes, `?read_yaml`, `~ read_yaml`, `->`, `=`, `\(p)`, `|>`, `x$read_yaml`, `yaml:::read_yaml` all caught |
| STR_CONST | yes | yes | yes | scanned; findings 1 and 2 are its two locale edges |
| SYMBOL_PACKAGE, SYMBOL_SUB, SYMBOL_FORMALS, SLOT, SPECIAL, COMMENT | yes | yes | yes | verdicts hold (`f(read_yaml = _)` not caught: SYMBOL_SUB, stated exclusion) |
| PLACEHOLDER (`_`) | yes | text is `_` (an underscore, inside the enumeration's own filter) | **no** | carries no user name; no change |
| LINE_DIRECTIVE (`#line N "file"`) | yes | text holds letters | **no** | comment-like; tokens after it are still scanned (probed at top level and inside a code string, both caught); no change |
| PIPEBIND, NS_GET_INT, RIGHT_ASSIGN, EQ_ASSIGN, `'?'`, `'\\'`, `'@'`, `'~'` | yes where enabled | no | partly | carry no name |
| NUM_CONST, NULL_CONST, keywords | yes | no | yes | hold |

The enumeration is incomplete by two token types (PLACEHOLDER, LINE_DIRECTIVE): its population came from `R/` plus a fixture list, not the grammar. Neither can name the reader, so no verdict or code changes.

Files: `tools::list_files_with_type(R, "code", OS_subdirs = c("unix","windows"))` gives 83 = the 83 entries of `R/` (no subdirectories, no `sysdata.rda`). `R CMD INSTALL` (`tools:::.install_package_code_files`) and `pkgload::load_all()` (`pkgload:::find_code`, 1.5.0) both list with `list_files_with_type(..., "code")` (`.R .r .S .s .q`), narrowed or ordered by `Collate`/`Collate.<OS>`; DESCRIPTION has none. The scan's set is a superset of both. Holds.

## Table 2: round 5's predicate

| Question | Probe | Verdict |
|---|---|---|
| `str2lang()` on SYMBOL text | `..1`, `...`, a 5,000-char backtick symbol, keywords in backticks: no error; fallback to text never reached | holds |
| `str2lang()` on STR_CONST text (no tryCatch) | short strings, raw strings, `\x`/`\u` escapes, CRLF files, tabs, multi-line long strings: no error; long string after/containing non-ASCII under UTF-8: error | **finding 1** |
| Empty, blank, comment-only, `NULL`-only files; no strings; no symbols | 0 hits, no error (`getParseData()` is never NULL for a parsed file) | holds |
| Warnings | `'1.5L; ...'` value: suppressed; 0 warnings over `R/` and every probe | holds |
| Depth bound | code nested 1-5 string levels caught, 6-8 not; a value equal to `read_yaml` caught at 6 string levels (checked directly at depth 5), not at 7; cost under 2 ms at depth 8 | honoured; matches "to a depth of 5" |
| Unbounded or slow | each level parses a substring of its parent's value, so work is at most about 6x the source; `R/` 0.76 s | holds |
| Code strings with `\r`, `\r\n` | not caught; `parse(text =)` refuses them with either `keep.source`, so they cannot run | correct |
| Today's `R/`, both locales | 0 hits | holds |
| Comment vs code | "getParseText() gives the token whole" false on non-ASCII lines (finding 1); otherwise every claimed form probed caught, every excluded form not caught | finding 1 |

index, diff and changed files read from file
