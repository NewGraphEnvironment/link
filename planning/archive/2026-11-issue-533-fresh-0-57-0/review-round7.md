# Code-check round 7 (round 6's cut and the enumeration), #533, 2026-11-29

## Checklist read

- **code-check.md** (14 read, 24 not read): every H3 under `## Mechanisms` ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice").
- **code-check-r.md** (5 read, 129 not read): "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file"; "A library call that dispatches on a global option is not a pure function"; "`tryCatch(warning = )` DISCARDS the value the expression produced"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`paste()` with a zero-length argument returns length ONE, not zero".

Method: a detached worktree of HEAD (`61ea0563`) in the session scratchpad (removed after). `yaml_reader_refs()` extracted from the test file by parsing and run on generated files under `LC_ALL=en_US.UTF-8` and `LC_ALL=C` (R 4.5.2), with warnings trapped. Token population taken from R 4.5's `src/main/gram.y` (`%token` list, R-4-5-branch), and the placeholder rule read from its `mkString2`/raw-string code. Whole test file run in the worktree (`load_all()` + `test_file()`, `NOT_CRAN=true`) under both locales; a planted `R/zz_mut.R` run once and removed.

## Findings

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:82-84 (the placeholder comment) and :74 ("a raw string" among the caught forms); planning/active/review-enumeration.md:17 (STR_CONST row, "it cannot be a 9- or 14-character name"): the placeholder is triggered by the length of the token's **source text**, not its value. `gram.y` writes `"[N chars quoted with 'q']"` when `currtext` (a 1,010-byte buffer of the source token) overflows, and a raw string's delimiter dashes are source text with no value. So `r"<500 dashes>(read_yaml)<500 dashes>"` has the value `read_yaml`, reads as a placeholder, and is not caught. Probed under both locales: 400 dashes a side is caught, 493 and 500 a side are not. Planted in `R/` as `zz_b <- function(p) get(r"<500 dashes>(read_yaml)<500 dashes>", asNamespace("yaml"))(p)` (whose body sources as `get("read_yaml", asNamespace("yaml"))(p)`), the "R/ reads YAML only through .lnk_yaml_read()" block reported only the other planted line, a plain `yaml::read_yaml(p)`. This is a false negative on a form the comment says is caught (a raw string whose value is the reader's name), toward pass. Contrived, and nothing in `R/` is near it, so fragile not bug. Ordinary strings cannot reach it: the longest escape (`\U{xxxxxxxx}`, 12 characters) gives at most 108 source characters for a 9-character value. Remedy: treat a STR_CONST placeholder as unreadable rather than "not a name". Either refuse it (fail and name the file and line), or take its value from the parse tree instead of the token text. Then correct the comment and the enumeration row.
  - **Rule:** code-check.md "A guard that fails toward pass" (unreadable as a third state beside pass and fail; a comment stating a property is an unexecuted claim)

No other finding.

## Notes (not findings)

- A string used as an argument name (`list("read_yaml" = 1)`) is caught: `gram.y` keeps `STR_CONST EQ_ASSIGN` as STR_CONST and relabels only the `=` (only `SYMBOL EQ_ASSIGN` becomes SYMBOL_SUB). The comment's exclusion "argument ... names" and the enumeration's SYMBOL_SUB row describe only the symbol form. It fails toward refusing, with the file and line named, so it is not a miss. One clause would make the comment exact.
- `#line N "file"` shifts the reported line (`pd$line1`) while the report keeps the real file's basename. Tokens after it are still found. No directive exists in `R/`.

## Table 1: the predicate, probed (both locales, identical results, 0 warnings, 0 errors from the function)

| Form | Result |
|---|---|
| `` `read\x5fyaml` ``, `"read\x5fyaml"`, `'read\u{005F}yaml'`, `R"[read_yaml]"`, `r"{yaml.load_file}"`, `r'---(read_yaml)---'` | caught |
| `quote(yaml::read_yaml)`, `y ~ read_yaml`, `read_yaml -> z`, `x \|> yaml::read_yaml()`, `\(p) yaml.load_file(p)`, `yaml$"read_yaml"` | caught |
| `...`, `..1`, `` `...` `` | no hit, no error |
| 1,500-character backtick symbol, 5,000-character bare symbol, 1,500-character string, each followed by a reader on the same line | the reader caught; the long token reads NA |
| `` `é` `` and `"é"` before a reader (non-ASCII), under C and UTF-8 | the reader caught, no warning |
| `` `read_yaml` ``, `` `read\U{5f}yaml` ``, `"...\0"` | `parse()` itself refuses (R would not source them either) |
| empty file, comment-only file | `character(0)`, no error |
| raw string, value `read_yaml`, at least ~990 delimiter dashes | **not caught (finding)** |

`str2lang()` on a placeholder always errors (the text starts with `[`), so the placeholder never parses to something; `NA %in% banned` is FALSE (banned holds no NA).

## Table 2: the enumeration against gram.y

| gram.y terminal(s) with text holding a letter, `_` or `.` | In table | Verdict |
|---|---|---|
| SYMBOL, SYMBOL_FUNCTION_CALL | yes | holds |
| STR_CONST | yes | row's "cannot be a 9- or 14-character name" is false for raw strings (finding) |
| SYMBOL_PACKAGE, SYMBOL_SUB, SYMBOL_FORMALS, SLOT, SPECIAL, COMMENT, PLACEHOLDER, LINE_DIRECTIVE | yes | hold (SYMBOL_SUB: the string form is STR_CONST and caught, see note) |
| NUM_CONST, NULL_CONST, FUNCTION, FOR, IN, IF, ELSE, WHILE, NEXT, BREAK, REPEAT | yes | hold |
| INCOMPLETE_STRING, ERROR, END_OF_INPUT | no | only on a file that fails to parse, where `parse()` errors first; not a gap |
| LEFT_ASSIGN, EQ_ASSIGN, RIGHT_ASSIGN, LBB, GT…OR2, NS_GET, NS_GET_INT, EQ_FORMALS, EQ_SUB, PIPE, PIPEBIND, single-character tokens | no | outside the table's own filter, no name |

The table is complete for the predicate. Its fixture-and-mutants paragraph is accurate (9 caught rows, 3 not).

## Table 3: the test file and today's R/

| Locale | Blocks | Failed | Errors | Warnings | `R/` files | Hits |
|---|---|---|---|---|---|---|
| en_US.UTF-8 | 6 | 0 | 0 | 0 | 83 | 0 |
| C | 6 | 0 | 0 | 0 | 83 | 0 |

Mutant check: a plain `yaml::read_yaml(p)` planted in `R/zz_mut.R` failed the `R/` block (`zz_mut.R:1 read_yaml`), and the long raw-string line beside it did not (the finding). Removed; worktree clean before removal.

index, diff and changed files read from file
