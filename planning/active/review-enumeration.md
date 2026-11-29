# Enumeration that ends the code-check loop (#533, after round 5)

Rounds 2, 3, 4 and 5 each found a gap inside the previous round's fix to the `R/` YAML-reader scan in `tests/testthat/test-yaml_locale.R`. One mechanism throughout: the scan's population (which files, which tokens, which spellings) was taken from a list rather than from what R sources and parses. Round 5's fix replaces the list with one predicate: every name-carrying token is read through the parser (`str2lang()`), and a string's value goes through the same token scan, recursively to depth 5. This file shows by construction that nothing sits outside it. Produced by a script over the parser's own output, 2026-11-29, at the round-5 fix.

## Files

`tools::list_files_with_type("R", "code", OS_subdirs = c("unix", "windows"))` returns 83 files; `R/` holds 83 entries. DESCRIPTION has no `Collate:`. A planted `R/windows/zz.R` (round 4) and `R/zz_plant.r` (round 3) each failed the scan; removed.

## Tokens

Every terminal token type `utils::getParseData()` gives over the 83 files plus a fixture holding the remaining constructs (`function(read_yaml = 1)`, `f(read_yaml = 1)`, `x@read_yaml`, `x$read_yaml`, `yaml:::read_yaml`, `` `read_yaml` ``, `->`, `\(x)`, `|>`, `...`, `..1`, numeric, complex and NULL constants), filtered to text holding a letter, underscore or dot:

| token | example text | verdict |
|---|---|---|
| SYMBOL | `conn`, `read_yaml` (as a value, after `$`) | scanned, by the parser's name |
| SYMBOL_FUNCTION_CALL | `stopifnot`, `read_yaml(` | scanned, by the parser's name |
| STR_CONST | `"lnk_config"` | scanned: its value, and the same scan over it as R code, depth 5 |
| SYMBOL_PACKAGE | `yaml`, `DBI` | a package name, not the reader; the reader after `::` is its own token |
| SYMBOL_SUB | `call.`, `read_yaml =` in a call | an argument's name, not a reference; stated exclusion |
| SYMBOL_FORMALS | `conn`, `function(read_yaml)` | a formal's name, not a reference; stated exclusion (a call to it is a SYMBOL_FUNCTION_CALL, scanned) |
| SLOT | `x@read_yaml` | a slot, not the reader; stated exclusion |
| SPECIAL | `%in%` | an infix operator name; cannot be the yaml reader |
| COMMENT | `#' @importFrom ...` | stated exclusion; an import used bare is a SYMBOL_FUNCTION_CALL, scanned |
| NUM_CONST, NULL_CONST, BREAK, ELSE, FOR, FUNCTION, IF, IN, NEXT, REPEAT, WHILE | `TRUE`, `1L`, `NULL`, keywords | carry no user name |

Not caught, by the test comment's stated design: comments, argument and formal names, slots, and a name or code assembled at run time (`paste0("read", "_yaml")`, a file read in).

## Fixture and mutants

The fixture block holds 13 caught forms and 2 that must not be (a comment, a sentence string); it passes under `LC_ALL=en_US.UTF-8` and `LC_ALL=C` (6 blocks, 0 failed, 0 warnings, 11 s). Round 5's two mutants planted in `R/zz_mut.R` (`` yaml::`read\x5fyaml`(p) `` and `eval(str2lang("yaml::\"read_yaml\"(p)"))`) each failed the scan; removed. Today's `R/` scans empty.
