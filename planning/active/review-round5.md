# Code-check round 5 (enumeration), #533 (fresh 0.57.0 pin, `.lnk_yaml_read()`), 2026-11-29

## Checklist read

- **code-check.md** (14 read, 24 not read): the prose of every H3 under `## Mechanisms` ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice"); table rows skipped.
- **code-check-r.md** (6 read, 128 not read): "Tests that silently do not run"; "A `skip_if_not()` skips only its own `test_that()` block"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included"; "A library call that dispatches on a global option is not a pure function"; "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file"; "`tryCatch(warning = )` DISCARDS the value the expression produced".
- **code-check-shell.md** (0 read, 75 not read): no shell changed since round 2 (`git diff --stat 9cf968ac..HEAD`: CLAUDE.md, NEWS.md, the test, review files).
- **code-check-spatial.md** (0 read, 99 not read): no spatial tool in the diff.

Method: a detached worktree of HEAD (`d5c8911e`) and a scratch directory. `yaml_reader_refs()` was extracted from the test file by parsing and run on generated one-line files under `en_US.UTF-8` and `LC_ALL=C`. The whole test file was run in the worktree (`load_all()` + `test_file()`, `NOT_CRAN=true`) under both locales: 6 blocks, 0 failed, 0 errors, 0 warnings. Mutants were planted in the worktree's `R/` one at a time and removed (table 3). The worktree is removed.

## Findings

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:83 (`yaml_reader_refs()`, the `is_sym` / `hit` lines): a symbol's value is taken from its source text with backticks stripped, not from the parser, so a backtick-quoted name written with an escape escapes the scan. R resolves escapes inside backticks: `` yaml::`read\x5fyaml`(p) `` evaluates to `yaml::read_yaml` (probed: it reads a YAML file), and `` `read\x5fyaml` `` alone is the same symbol. The scan misses both; a mutant `R/zz_b.R` holding `` zz_b <- function(p) yaml::`read\x5fyaml`(p) `` leaves the scan block green. This is outside the comment's stated exclusions (comments, run-time assembly) and inside its claim ("quoted (`` yaml::`read_yaml` ``)"). It is the same mechanism as rounds 2-4: round 3 moved strings from text to parsed value and left symbols on text. Remedy: take each `SYMBOL` / `SYMBOL_FUNCTION_CALL` value from the parser, `as.character(str2lang(text))`, as strings already are.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:86-91 (the per-string check): the check applied to a string's parsed value (`all.names()`) is weaker than the check applied to the file, so code held in a string reaches a reader in ways the file-level scan would catch but the string-level one does not. Probed misses: `eval(str2lang("yaml::'read_yaml'(p)"))` (`::` keeps a string right-hand side as a string, which `all.names()` does not return), `eval(str2lang("get('read_yaml')(p)"))`, a code string nested in a code string `eval(str2lang("eval(str2lang('yaml::read_yaml(p)'))"))`, and `eval(str2lang("function(p = yaml::read_yaml) p"))` (`all.names()` does not walk a `function` call's formals pairlist; probed `all.names(quote(function(p = yaml::read_yaml) p))` is `"function" "p"`). A mutant `R/zz_s.R` holding `eval(str2lang("yaml::\"read_yaml\"(p)"))` leaves the scan block green. The comment says a string counts "when its value, parsed as R, names a reader", and each of these values, parsed as R, names one. Remedy, one predicate in both places: run the same token scan on the string's value (`getParseData(parse(text = v, keep.source = TRUE))`), recursing into its `STR_CONST` tokens with a depth bound. A prototype doing that plus finding 1 (scratch, not committed) catches every row of the current fixture plus the six new rows, still leaves the comment, the sentence string, `x@read_yaml`, `f(read_yaml = 1)` and `function(read_yaml)` uncaught, returns no hit on today's 83 `R/` files under both locales, and takes 0.75 s.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

No other finding. With both remedies the scan's population is "every name the parser gives a symbol, in the source and, recursively, in the parsed value of every string literal", and the only uncovered forms are the two the comment excludes; table 1 is the enumeration that shows it.

## Table 1: the population, from R's grammar (re-run at HEAD)

Tokens of R 4.5's `getParseData()` that carry a name: `SYMBOL`, `SYMBOL_FUNCTION_CALL`, `SYMBOL_PACKAGE`, `SYMBOL_FORMALS`, `SYMBOL_SUB`, `SLOT`, `STR_CONST`, `COMMENT`. Readers: `read_yaml`, `yaml.load_file` (the yaml 2.3.12 exports that open a connection).

| Form | HEAD | Verdict |
|---|---|---|
| `yaml::read_yaml(p)`, `read_yaml(p)`, `yaml:::read_yaml(p)`, `lapply(ps, yaml::read_yaml)`, `do.call(yaml.load_file, …)`, formal default in source | caught | caught |
| `` yaml::`read_yaml` ``, `yaml::"read_yaml"`, `yaml::'yaml.load_file'` | caught | caught |
| `` yaml::`read\x5fyaml`(p) ``, `` `read\x5fyaml` `` (backtick escape; `\u` in backticks is a parse error, loud) | missed | **gap, finding 1** |
| `get("read_yaml")`, `match.fun(r"(yaml.load_file)")`, `"read\x5fyaml"` | caught | caught |
| `eval(str2lang("yaml::read_yaml(p)"))`, `r"(yaml::read_yaml(p))"`, `"\\(p) yaml::read_yaml(p)"` | caught | caught |
| `eval(str2lang("yaml::'read_yaml'(p)"))`, `"get('read_yaml')(p)"` in a code string, a code string in a code string, `"function(p = yaml::read_yaml) p"` | missed | **gap, finding 2** |
| `get(paste0("read_", "yaml"))`, a file read in | missed | inside the stated exclusion |
| comment | missed | inside the stated exclusion |
| `x@read_yaml` (`SLOT`), `f(read_yaml = 1)` (`SYMBOL_SUB`), `function(read_yaml) 1` (`SYMBOL_FORMALS`), `read_yaml::x` (`SYMBOL_PACKAGE`) | missed | not a reference to the reader; correct |
| `'read_yaml in a sentence'` | missed | value does not parse to a name; correct |

Files R CMD INSTALL and `load_all()` source: `R/*.{R,r,S,s,q}` and `R/unix/`, `R/windows/` (now both; mutant `R/windows/zz.R` fails the scan block), in `Collate:` order where present. DESCRIPTION has no `Collate:`; there is no `R/sysdata.rda` and no `data/`. Nothing else is sourced.

## Table 2: round 4's fix (`d5c8911e`)

| Question | Probe | Verdict |
|---|---|---|
| Can the per-string `parse()` or `all.names()` error on a `STR_CONST`? | values `""`, `"   "`, `"#"`, `"NULL"`, `"\x80"`, `"\xff\xfe"`, `"é"`, 3,000 `(`, 20,000 `-`, 3,000-deep `f(`, `"function(x) x"`, `"x[,1]"`, `` "`a b`" ``, `"\\"`: no error under UTF-8 or C (a parse failure becomes NULL, and `as.list(NULL)` gives `{`) | holds |
| Can it warn? | `"1.5L"` and `"1e999L"` make `parse()` warn ("integer literal … contains decimal"); a test warning, not a failure. No `R/` string does (0 warnings over `R/`) | holds |
| Scan on today's `R/` | 83 files, 0 hits, 0 warnings, under `en_US.UTF-8` and `LC_ALL=C` | holds |
| `OS_subdirs = c("unix", "windows")` | mutant `R/windows/zz.R` fails the scan block on macOS | holds |
| The comment's claim against the code | "quoted" covers backtick escapes only in name; "parsed as R, names a reader" is checked with `all.names()` only | **findings 1 and 2** |

## Table 3: mutants in the worktree's `R/` (whole test file, `NOT_CRAN=true`)

| Mutant | Scan block |
|---|---|
| `R/windows/zz.R`: `yaml::read_yaml(p)` | failed 1 |
| `R/zz_b.R`: `` yaml::`read\x5fyaml`(p) `` | failed 0 (finding 1) |
| `R/zz_s.R`: `eval(str2lang("yaml::\"read_yaml\"(p)"))` | failed 0 (finding 2) |

## Table 4: prose and evidence claims (re-checked where touched since round 4)

| Claim | Evidence | Verdict |
|---|---|---|
| five of seven `config.yaml` truncated under C (NEWS, CLAUDE.md) | `read_yaml()` under `LC_ALL=C`: bcfishpass 2/8 keys, default 2/8, default_extrabreaks 2/8, default_rearbreaks 7/8, default_tuned 5/6; default_minimal and default_parent identical | holds |
| bundles' `rules.yaml` NULL | 4 `rules.yaml` in `inst/extdata/configs/` (round 4 probed NULL) | holds as recorded |
| README "after is this branch (`4fd70c74`)" | `git diff 4fd70c74..HEAD -- R/ inst/` empty; only DESCRIPTION's version moved | holds |
| `error.label =` in `.lnk_yaml_read()` | yaml 2.3.12 puts the path in the parse error; the test block passes | holds |
| Other rows of round 4's Enumeration 3 | files unchanged since round 4 | holds as recorded |
| Private text | the diff adds "this Mac" and no host name, path or credential; the `m1`/`m4` mentions in CLAUDE.md are older status blocks, not this diff | holds |

index, diff and changed files read from file
