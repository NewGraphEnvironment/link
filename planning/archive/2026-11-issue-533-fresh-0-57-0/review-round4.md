# Code-check round 4 (terminal), #533 (fresh 0.57.0 pin, `.lnk_yaml_read()`), 2026-11-29

## Checklist read

- **code-check.md** (14 read, 24 not read): the prose of every H3 under `## Mechanisms` ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice"); table rows and evidence blocks skipped.
- **code-check-r.md** (7 read, 127 not read): "Tests that silently do not run"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included"; "A `skip_if_not()` skips only its own `test_that()` block"; "A library call that dispatches on a global option is not a pure function"; "`paste()` with a zero-length argument returns length ONE, not zero" (re-read from round 3's list).
- **code-check-shell.md** (0 read, 75 not read): round 3's fix touched no shell; `run.sh` is unchanged since round 2, whose review read its headings.
- **code-check-spatial.md** (0 read, 99 not read): the diff uses no spatial tool.

Method: every row below was re-run by probe, not by reading, in a detached worktree of HEAD (`0f808328`) and in the scratchpad: the test's own `yaml_reader_refs()` was extracted from `tests/testthat/test-yaml_locale.R` by parsing and evaluated on generated files, under `en_US.UTF-8` and under `LC_ALL=C`. The test file itself was run in the worktree (`load_all()` + `test_file()`, `NOT_CRAN=true`): 6 blocks, 0 failed, 0 errors; with a mutant `R/zz_mut.r` holding `yaml::"read_yaml"("x")` the scan block failed (1) and nothing else did. The worktree is removed.

## Findings

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:96-98: the comment says the scan reads "Every file R CMD INSTALL and load_all() source: .R, .r, .S, .s, .q, and R/unix, R/windows", but `tools::list_files_with_type(<R>, "code")` adds only the running platform's subdirectory (`OS_subdirs = .OStype()`). Probed on a scratch `R/` holding `unix/u.R` and `windows/w.R`: on macOS it returns `unix/u.R` and not `windows/w.R`. `pkgload::find_code()` (1.5.0) makes the same call, so `load_all()` agrees with the scan per platform, but a reader in `R/windows/` is loaded on Windows and never scanned on macOS or Linux, which is where this source-tree-only test runs. No `R/windows/` exists today, so nothing escapes yet. This is round 3's finding 2 again, one axis over: the population was again taken from the comment's list. `tools::list_files_with_type(file.path(root, "R"), "code", OS_subdirs = c("unix", "windows"))` returns both (probed) and makes the comment true.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:68-75 (`yaml_reader_refs()` comment): R code held in a string and parsed at run time escapes the scan, and the comment does not disclose it. Probed at HEAD: `eval(str2lang("yaml::read_yaml(p)"))` and `eval(parse(text = "yaml::read_yaml(p)"))` give no hit (the string's value is a call, not the bare name), while the comment says "a reference is caught however it is written" and lists only comments and "a name pasted together at run time" as out of scope. A code string is fixed when the file is parsed, like round 3's `yaml::"read_yaml"`, so it falls in neither disclosed exclusion. No R/ code does this today; R/'s only `parse(text =)` (`lnk_mapping_code_rules.R:111`) evaluates rule CSV text under a grammar that admits only five aliases, `&`, `|`, `!`, `(` and `TRUE`, so it cannot reach a reader. Either name it in the comment ("nor R code held in a string and parsed at run time, `str2lang()`, `parse(text =)`"), or, for each `STR_CONST` value that parses as R, scan its `all.names()` too (and a fixture line for it).
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

## Review of round 3's fix (commit `0f808328`)

| Question | Probe | Verdict |
|---|---|---|
| Can the string parse in `yaml_reader_refs()` error on a token R/ could hold? | A `STR_CONST` token is text R already parsed, so `parse(text = getParseText(...))` re-parses valid R. Probed: 5,000-char string, `\x5f` and `y` escapes, `"\x80"`, UTF-8 literal, multi-line string, `r"---(...)---"`, `R"[...]"`, single quotes; all parse, under UTF-8 and C. Only a file R itself refuses (`"\0"`) errors, and it errors in `parse(f)` first, which is loud | holds |
| All 83 `R/` files under the new scan | `character(0)`, no error or warning, under `en_US.UTF-8` and `LC_ALL=C` (50 of the files hold non-ASCII bytes) | holds |
| Empty, blank, whitespace-only, comment-only files (`getParseData()` NULL or no strings) | no error, no hit; `getParseText(pd, integer(0))` is `character(0)` | holds |
| `getParseData()` truncation claim (comment) | a 5,000-char string through `getParseText()` parses; the placeholder text would not | holds |
| `vapply(..., "", USE.NAMES = FALSE)` | one string per `STR_CONST`; no dimnames are read | holds |
| `tools::list_files_with_type()` population | `.R .r .S .s .q` (`tools:::.make_file_exts("code")`), alphanumeric first character, current OS subdir only | **finding 1** |
| Fixture now 8 hits; mutation | `R/zz_mut.r` with `yaml::"read_yaml"("x")` fails the scan block in the worktree | holds |
| New false-positive direction: a string whose value is exactly a banned name now counts (`r"(read_yaml)"` was "not a reference" in round 3) | caught; errs toward refusal, and the comment says so ("A string whose value is the name counts") | holds |
| NEWS:7 / CLAUDE.md:27 "NULL ... five of seven ... truncated" | below, Enumeration 3 | holds |

## Enumeration 1: every way R/ source can reach a locale-unsafe yaml reader (re-run at HEAD)

Readers that open a file through a connection, from yaml 2.3.12's exports (`as.yaml`, `read_yaml`, `verbatim_logical`, `write_yaml`, `yaml.load`, `yaml.load_file`): `read_yaml` and `yaml.load_file`. The name set stays complete.

| Form | Caught at HEAD? | Verdict |
|---|---|---|
| `yaml::read_yaml(p)`, `read_yaml(p)`, `yaml:::read_yaml(p)`, `'yaml'::read_yaml(p)` | yes | caught |
| `yaml::"read_yaml"(p)`, `yaml::'read_yaml'(p)` (R3 finding 1) | yes | caught |
| ``yaml::`read_yaml`(p)``, ``yaml:::`yaml.load_file`(p)``, bare `` `read_yaml` `` | yes | caught |
| ``` `::`(yaml, read_yaml)(p) ```, ``` `::`("yaml", "read_yaml")(p) ``` (new row: `::` as a function) | yes | caught |
| `lapply(ps, yaml::read_yaml)`, `Map(...)`, `do.call(yaml::read_yaml, ...)` | yes | caught |
| formal default, `\(p)` lambda, `(yaml::read_yaml)(p)`, both pipe forms | yes | caught |
| alias `f <- yaml::read_yaml`, `yaml::read_yaml -> g`, `read_yaml <- ...` | yes | caught |
| `asNamespace("yaml")$read_yaml(p)`, `yaml$read_yaml(p)`, `ns$"read_yaml"(p)`, `ns[["read_yaml"]](p)` (new rows) | yes | caught |
| `get("read_yaml")`, `match.fun("read_yaml")`, `getFromNamespace("read_yaml", "yaml")`, `getExportedValue("yaml", "read_yaml")`, `do.call("read_yaml", ...)` | yes (R3 out of scope, now caught) | caught |
| `"read\x5fyaml"`, `"read_yaml"` (new rows: escaped spellings) | yes | caught |
| `r"(read_yaml)"`, `R"[read_yaml]"`, `as.name("read_yaml")`, `quote(read_yaml)`, `~ read_yaml` | yes (non-executing hits; err toward refusal) | caught |
| `get(sprintf("%s", "read_yaml"))` | yes (the literal is a string) | caught |
| `get(paste0("read_", "yaml"))` | no | disclosed out of scope ("a name pasted together at run time"), accepted |
| `eval(str2lang("yaml::read_yaml(p)"))`, `eval(parse(text = "yaml::read_yaml(p)"))` (new rows) | no | **gap, finding 2** |
| a comment | no | not a reference; disclosed |
| `x@read_yaml` (`SLOT`), `f(read_yaml = 1)` (`SYMBOL_SUB`), `function(read_yaml)` (`SYMBOL_FORMALS`) (new rows: the other name-bearing tokens) | no | not a reference to the reader; correct |
| `yaml::yaml.load(readLines(file(p, encoding = "UTF-8")))`, `yaml::yaml.load(readLines(p))` | no | not a named reader; round 3 noted, not a finding |
| a reader in `R/*.r`, `.S`, `.s`, `.q`, `R/unix/` (R3 finding 2) | yes on macOS (mutant `.r` fails the test) | caught |
| a reader in `R/windows/` | no on macOS/Linux | **gap, finding 1** |
| `R/sysdata.rda` or `data/*.R` holding a closure (new row: other files `load_all()` loads) | not scannable | none exists in this repo (no `R/sysdata.rda`, no `data/`); outside "R/ source". Noted, not a finding |
| R/ launching another R script (`system2("Rscript", ...)`, `callr`) (new row) | n/a | R/'s `system2()` calls run `aws`, `git`, `sysctl` only. None |
| R/ evaluating code text from data (`parse(text = when)` in `lnk_mapping_code_rules.R`) (new row) | n/a | the grammar walker admits five aliases and `& \| ! ( TRUE`; cannot name a reader |
| through a dependency: fresh `.frs_load_rules()` | n/a | `yaml.load(readLines(path, encoding = "UTF-8"))` at 0.57.0 (namespace probe); fresh has no bare reader |
| through a dependency: crate | n/a | link calls only `crt_ingest`; crate 0.21.0's bare reader is in `crt_receipt_keys`, which link does not call. Accepted out of scope |
| `keep.parse.data = FALSE` (parse data NULL) | n/a | the scan returns empty with no error, but the fixture block's 8 expected hits then fail: loud |
| under `R CMD check` (no `R/` beside `tests/`) | skipped | disclosed ("Source-tree only") |

## Enumeration 2: other places the mechanism reaches (re-run; `compare.R`, `digest.R`, `run.sh` unchanged since round 2)

| Place | Verdict |
|---|---|
| `compare.R:131` `moved` on an empty change set | guarded by `if (nrow(chg))`; holds |
| `compare.R:136` `dig_moved` | `paste()` of three columns of a filtered frame, no constant argument; empty gives `character(0)`; holds |
| `compare.R` lake-hectare `UNION ALL` over `hab_tables(s)` | an empty table set gives `""` SQL, which errors (abort); holds |
| `run.sh` quiet loop | two exits, the timeout exits 3 and builds nothing; holds |
| `run.sh` retry then `DONE` on a double failure | `compare.R:35` refuses a group with no successful build; holds |
| `yaml_reader_refs()` population of tokens | `SYMBOL`, `SYMBOL_FUNCTION_CALL`, `STR_CONST`; the other name-bearing tokens (`SLOT`, `SYMBOL_SUB`, `SYMBOL_FORMALS`, `SYMBOL_PACKAGE`) name no reader call; holds |
| `yaml_reader_refs()` population of files | **finding 1** |
| `.lnk_yaml_read()` against `read_yaml()` in a UTF-8 session | identical on all 14 YAML files under `inst/` and `research/` plus crate's export spec; identical on empty, comment-only, BOM, CRLF, no final newline, block scalars. A Latin-1 byte errors loudly where `read_yaml()` silently truncated (`"caf"`): fails toward abort, better |

## Enumeration 3: every counted or quantified claim the diff writes (re-run)

| Claim (where) | Evidence re-derived | Verdict |
|---|---|---|
| rules.yaml read NULL; five of seven config.yaml truncated (NEWS:7, CLAUDE.md:27, R/utils.R, test header) | `read_yaml()` under `LC_CTYPE=C`: all 4 bundle `rules.yaml` NULL; `config.yaml` truncated in bcfishpass, default, default_extrabreaks (2 of 8 keys), default_rearbreaks (7 of 8), default_tuned (5 of 6); default_minimal and default_parent identical (ASCII only) | holds |
| six bundles failed to load, `default_rearbreaks` loaded with no species (NEWS, CLAUDE.md) | `lnk_config()` under C at `origin/main` (`load_all()` of a worktree): 6 errors, `default_rearbreaks` species 0 | holds |
| 36 table-group digests identical outside `lake_rearing` (README, NEWS, CLAUDE.md) | `compare.csv`: 36 rows (27 `default`, 9 `bcfishpass`), `same` all TRUE; 6 `lake_rearing_same` FALSE | holds |
| 132 rows FALSE to TRUE on 5 reservoirs, `default` only | `lake_rearing_changes.csv`: 132 rows, 5 `waterbody_key` (NARC 235.65 and 2.86 ha; CHWK 39.97, 17.04, 4.99 ha) | holds |
| per-species segments and km (README table) | aggregate: CHWK BT 31 / 10.89, CO 35 / 11.96, RB 31 / 10.89; NARC BT 17 / 8.92, CO 1 / 0.21, RB 17 / 8.92 | holds |
| lake ha: NARC BT and RB +235.65, CO +2.86; CHWK BT and RB +57.01, CO +62.01 | `lake_ha.csv` `reservoir_ha` after; CHWK 57.01 = 39.97 + 17.04, CO 62.01 adds 4.99 | holds |
| gate counts unchanged | `gate.csv` equal before and after in all three builds | holds |
| waits 17 and 11 min; builds 1.7 to 2.8 min | `run_*.out` 19:32→19:49, 19:55→20:06; `builds.csv` 1.68 to 2.82 | holds |
| "Every YAML read in `R/` goes through `.lnk_yaml_read()`" (NEWS, CLAUDE.md, roxygen) | scan at HEAD empty; 4 call sites; no other YAML parse in R/ | holds |
| "a test refuses a bare one" | true for every spelling in Enumeration 1 except findings 1 and 2 | holds with findings 1 and 2 |
| test comment: "Every file R CMD INSTALL and load_all() source ... R/unix, R/windows" | current OS subdir only | **finding 1** |
| test comment: "a reference is caught however it is written ... every quoting R allows is covered" | quoting: holds; code held in a string: not caught, not disclosed | **finding 2** |
| round 3's remaining rows (reservoir ranks, SK only in OKAN, CH no access, fresh NEWS, 28 rules files, `lake_ha_min: 200`, stamps) | unchanged since round 3, whose probes recorded them | holds as recorded |

No private host, path or credential in the diff's tracked text beyond the local docker `postgres` login the repo already documents.

index, diff and changed files read from file
