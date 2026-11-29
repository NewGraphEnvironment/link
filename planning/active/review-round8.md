# Code-check round 8 (round 7's placeholder fix and its enumeration row), #533, 2026-11-29

## Checklist read

- **code-check.md** (14 read, 24 not read): every H3 under `## Mechanisms` ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice").
- **code-check-r.md** (4 read, 130 not read): "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`paste()` with a zero-length argument returns length ONE, not zero"; "A library call that dispatches on a global option is not a pure function"; "`unlist()` prefixes a `split()` group's name, so reassembling by name silently yields all-NA".

Method: a detached worktree of HEAD (`7612bebf`) in the session scratchpad, removed after. `yaml_reader_refs()` extracted from the test file by parsing and run on R/'s 83 files and on generated files, R 4.5.2, under `LC_ALL=en_US.UTF-8` and `LC_ALL=C`. Compared, per R/ file, every STR_CONST token's value against `tree_strings()`'s output. Whole test file run (`load_all()` + `test_file()`, `NOT_CRAN=true`) under both locales; one mutant planted in `R/zz_mut.R`, run, removed.

## Findings

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:96-104 (`tree_strings()`) against the comment at :73-79 and planning/active/review-enumeration.md:17 (STR_CONST row, "a string argument name included ... its value is read from the parse tree"): `tree_strings()` walks a call's elements but never its tags (`names()`), and a string used as an argument name lives in the tree only as a tag. Measured on R/: `lnk_pipeline_prepare.R` has 146 STR_CONST tokens but 143 strings in the tree, the four missing being the names in `.lnk_classes_bcfp <- c("1500" = 0.15, ...)` (lines 158-161). So a long string argument name whose value is a reader's name is a placeholder that is neither a token hit nor reported: `c(r"<600 dashes>(read_yaml)<600 dashes>" = 1)`, `list(...)` and the same inside a formal's default all return `character(0)` under both locales, while the short form `c("read_yaml" = 1)` is caught. Planted in `R/` as `zz_a <- function(p) { f <- c(r"<600 dashes>(read_yaml)<600 dashes>" = 1); get(names(f), asNamespace("yaml"))(p) }` beside a plain `yaml::read_yaml(p)`, the "R/ reads YAML only through .lnk_yaml_read()" block reported only the plain line (`zz_mut.R:2 read_yaml`). This is round 7's raw-string false negative again, in the one string position the tree walk does not visit, toward pass, on a form the comment names as caught (a string used as an argument name) combined with the mechanism it says covers long strings. Contrived and absent from R/, so fragile not bug. Remedy: also collect `names(e)` of calls (not of the formals pairlist) in `tree_strings()`. That over-collects symbol tags (`list(read_yaml = 1)`, a stated exclusion), which only reports a file's placeholders, toward refusal; or read each placeholder's source text from the srcfile instead of the tree. Then re-check the comment's "a short one is already a hit" sentence against the new population.
  - **Rule:** code-check.md "A guard that fails toward pass" (also "A fixture that cannot reach the failure mode": the fixture's argument-name row is short, the long row is not a tag)

No other finding.

## Notes (not findings)

- **Depth.** `tree_strings()` recurses about three R frames per tree level, so a file nested about 1,000 levels deep (a 1,000-term `a + a + ...` chain; 900 passes) now errors "evaluation nested too deeply" where the token scan alone did not. It fails loud, not toward pass, and R/'s deepest file is 21 levels.
- **Claim 2 otherwise holds.** Apart from argument-name tags (which the tree loses, so they cannot add a report), every string the tree holds came from a STR_CONST whose short form `str2lang()` reads to the same value, plus `NA_character_` constants (NUM_CONST; NA, never banned). `x@"read_yaml"` is a STR_CONST token and already a hit, so a slot string adds nothing new. No file with no reader reference was reported in any probe.
- **Forms probed and caught as placeholders** (both locales, no warnings): a long raw reader string in a formal's default, an empty-argument call `x[, ...]`, `->`, `\(p)`, `for`/`if`/`else`, `::`, `:::`, `$`, `@`, string on the left of `<-`, the pipe. `missing(x)` inside the `lapply()` handled every empty argument in R/ and the probes without error.

## Today's R/ and the test

| Locale | Test blocks | Failed | Errors | Warnings | R/ files | Hits | Placeholders | Scan time |
|---|---|---|---|---|---|---|---|---|
| en_US.UTF-8 | 6 | 0 | 0 | 0 | 83 | 0 | 21 | 0.31 s |
| C | 6 | 0 | 0 | 0 | 83 | 0 | 21 | 0.30 s |

The comment describes what the code does except as in the finding (argument-name strings in their long form).

index, diff and changed files read from file
