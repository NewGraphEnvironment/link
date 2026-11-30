# Enumeration that ends the code-check loop (#533, after rounds 5 to 8)

Rounds 2, 3, 4 and 5 each found a gap inside the previous round's fix to the `R/` YAML-reader scan in `tests/testthat/test-yaml_locale.R`. One mechanism throughout: the scan's population (which files, which tokens, which spellings) was taken from a list rather than from what R sources and parses. Round 5's fix replaced the list with one predicate: every name-carrying token read through the parser (`str2lang()`), and a string's value run through the same scan as R code, recursively. Round 6 found that recursive half still short (a long string cut by characters where the parser counts bytes; a code string's parse depending on the locale), so it was cut back to what holds: a string counts when its value is a reader's name, and R code held in a string is a stated exclusion. This file shows by construction that nothing sits outside the predicate as it stands. Produced by a script over the parser's own output, 2026-11-29; round 6 re-derived it from R's grammar and added two rows.

## Files

`tools::list_files_with_type("R", "code", OS_subdirs = c("unix", "windows"))` returns 83 files; `R/` holds 83 entries. DESCRIPTION has no `Collate:`. A planted `R/windows/zz.R` (round 4) and `R/zz_plant.r` (round 3) each failed the scan; removed.

## Tokens

Every terminal token type `utils::getParseData()` gives over the 83 files plus a fixture holding the remaining constructs (`function(read_yaml = 1)`, `f(read_yaml = 1)`, `x@read_yaml`, `x$read_yaml`, `yaml:::read_yaml`, `` `read_yaml` ``, `->`, `\(x)`, `|>`, `...`, `..1`, numeric, complex and NULL constants), filtered to text holding a letter, underscore or dot:

| token | example text | verdict |
|---|---|---|
| SYMBOL | `conn`, `read_yaml` (as a value, after `$`) | scanned, by the parser's name |
| SYMBOL_FUNCTION_CALL | `stopifnot`, `read_yaml(` | scanned, by the parser's name |
| STR_CONST | `"lnk_config"` | scanned by value: counts when the value is a reader's name, a string argument name included. A string whose source overflows gram.y's ~1,010-byte token buffer (round 7: a raw string's delimiter dashes count, so a short value can hide there) reaches the token list as a placeholder; its value is read from the parse tree (string constants, a call's argument names, and symbols, since the parser turns a string at a call's head (`"f"(x)`) into a name; corrected after the review by 533f436d, which found that after `::`, `$`, `@` and on the left of `<-` a string stays a string on R 4.5), and any reader's name in the tree reports every placeholder in the file (`R/` holds 21 placeholders, its long SQL, and scans empty). R code held in a string is a stated exclusion |
| SYMBOL_PACKAGE | `yaml`, `DBI` | a package name, not the reader; the reader after `::` is its own token |
| SYMBOL_SUB | `call.`, `read_yaml =` in a call | an argument's name, not a reference; stated exclusion (round 12: the tree walk still collects it, so with a long string in the same file it reports that file's placeholders, a refusal) |
| SYMBOL_FORMALS | `conn`, `function(read_yaml)` | a formal's name, not a reference; stated exclusion (a call to it is a SYMBOL_FUNCTION_CALL, scanned) |
| SLOT | `x@read_yaml` | a slot, not the reader; stated exclusion (round 12: the tree walk still collects it, so with a long string in the same file it reports that file's placeholders, a refusal) |
| SPECIAL | `%in%` | an infix operator name; cannot be the yaml reader |
| COMMENT | `#' @importFrom ...` | stated exclusion; an import used bare is a SYMBOL_FUNCTION_CALL, scanned |
| PLACEHOLDER | `_` (the pipe placeholder) | cannot name a reader (round 6) |
| LINE_DIRECTIVE | `#line N "file"` | cannot name a reader; tokens after it are still scanned (round 6) |
| NUM_CONST, NULL_CONST, BREAK, ELSE, FOR, FUNCTION, IF, IN, NEXT, REPEAT, WHILE | `TRUE`, `1L`, `NULL`, keywords | carry no user name |

Not caught, by the test comment's stated design: comments, argument and formal names, slots, R code held in a string and evaluated later (`eval(str2lang("yaml::read_yaml(p)"))`), and a name or code assembled at run time (`paste0("read", "_yaml")`, a file read in).

## Fixture and mutants

After the cut, the fixture block holds 9 caught forms and 3 that must not be (a code string, a comment, a sentence string); the test file passes under `LC_ALL=en_US.UTF-8` and `LC_ALL=C` (6 blocks, 0 failed, 0 warnings). Round 5's mutant `` yaml::`read\x5fyaml`(p) `` planted in `R/zz_mut.R` failed the scan before the cut (and its form is a fixture row after it); its code-string mutant is now inside the stated exclusion. A 1,500-character string after a non-ASCII character on one line no longer errors, and a reader on the next line is still found. Today's `R/` scans empty.

Round 7 checked the table against gram.y's `%token` list: complete for the predicate; the only tokens absent are INCOMPLETE_STRING, ERROR and END_OF_INPUT, which appear only when the parse itself fails. Its mutant (`get(r"<500 dashes>(read_yaml)<500 dashes>", ...)` planted in `R/zz_mut.R`) failed the scan after its fix; removed. The fixture now also holds a string argument name and that raw string, and a plain 1,200-character string, both placeholders reported.

## String positions (after round 8)

Round 8 found the tree walk skipped a call's argument names (`c("x" = 1)` keeps "x" only as a tag), so a long raw-string argument name holding `read_yaml` was neither a token hit nor reported. The walk now collects argument names and symbols as well as string constants. `review-enumeration-positions.R` (this directory) places a 600-dash raw string whose value is `read_yaml` in each of 27 positions a string can take in R source, one file each: a value, an argument name, a formal's default, a call's head, after `::`, `:::`, `$` and `@`, both sides of `<-`, `->` and `=`, an `if`, `for` or `while` condition, a function or `\(x)` body, `[` and `[[`, a pipe, a formula, a unary and a binary operator, parentheses, braces, `repeat`, and nested lists and arguments. Under `LC_ALL=en_US.UTF-8` and `LC_ALL=C` all 27 are reported, and `R/` scans empty. Round 8's mutant planted in `R/zz_mut.R` failed the scan; removed. The test file passes under both locales (6 blocks, 0 failed, 0 warnings).

By construction the parse tree holds every string the source wrote as a character constant, a call's tag or a symbol, and the walk visits all three, so a string's value reaches the check in every position.
