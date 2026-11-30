# Review round 12: terminal enumeration of the merge (a5d183aa, 533f436d, 1a7e52b9, e232c909)

## Checklist read

- `code-check.md` (38 H3s): every H3 under `## Mechanisms` by its prose (14). Read in full: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "One fact derived twice", "Verification that reads its own output" (first part), "Written data outlives the fix" (first part), "The probe is broken before the world is" (first part), "A proxy is not the property" (first half), "A guard's scope, escape hatches, and remedies" (first half). The other six mechanisms by heading and lead only; the 24 stand-alone H3s not read.
- `code-check-r.md` (134 H3s): read in full "Tests that silently do not run", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`expect_gt()` and friends take no `info` argument", "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included", "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file", "A `skip_if_not()` skips only its own `test_that()` block", "`expect_false(identical(x, y))` cannot fail when the two are different types", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "testthat counts an uncaught error under `error`, not `failed`" (9). 125 not read beyond the index.
- `code-check-shell.md` (75 H3s): index only; the diff carries no shell. "`git diff a..b` compares TIPS" read by index line: this round's `git diff bcd902c7 HEAD` is a deliberate tip-to-tip compare (what the branch adds over main's tip). 75 not read in full.
- `code-check-spatial.md` (99 H3s): index only; nothing spatial in the diff. 99 not read in full.

index read from file; diff built from git

## Enumeration

### 1. Lines `git diff bcd902c7 HEAD` adds or changes in the six files

| file:line | content | verdict |
|---|---|---|
| DESCRIPTION:33 | `fresh (>= 0.57.0)` | correct |
| DESCRIPTION:45 | `NewGraphEnvironment/fresh@v0.57.0` | correct (tag exists upstream, `cc56d676`) |
| NEWS.md:1 | `# link (development version)` | correct (accepted shape) |
| NEWS.md:3 | headline: pins fresh 0.57.0, reservoirs, UTF-8 YAML, no token moves | correct |
| NEWS.md:5 | reservoir lines in `lake_rearing`; 132 rows, 5 reservoirs; NARC BT and RB +235.65 ha | correct (matches CLAUDE.md:22, `data-raw/logs/fresh_pin_511/`) |
| NEWS.md:6 | no token moves; told apart by `log.fresh_version` / `fresh_sha` | correct |
| NEWS.md:7 | C-locale `read_yaml()`: rules NULL, five of seven manifests truncated, six bundles fail | correct (7 bundles hold `config.yaml`) |
| NEWS.md:8 | stricter rules files refuse nothing; all 28 load | correct (28 tracked `rules*.yaml`, findings.md:42) |
| NEWS.md:9 | `.lnk_discharge_join()` keeps its own columns, for the reset | correct (R/lnk_discharge.R:314-353) |
| NEWS.md:10 | owed after merge | correct |
| CLAUDE.md:20 | status heading, `(#533)` with no release number | correct (e232c909) |
| CLAUDE.md:22 | move 21 lands as one release: #511; mechanics RUNBOOK §7, §8d | correct (§7 at 1711, §8d at 2445) |
| CLAUDE.md:24 | owed | correct |
| CLAUDE.md:26-31 | facts (C-locale reads, `as.yaml()` escapes, discharge join, SK/OKAN, strict rules) | correct |
| CLAUDE.md:896 | superseded line for the lake bucket | correct |
| CLAUDE.md:1000 | superseded line for `frs_col_join()` typing | correct |
| RUNBOOK.md:2006-2011 | prepare adds and resets `mad_m3s` / `mad_m3s_source`; `frs_col_join()` matched rows only | correct (R/lnk_discharge.R:339-351) |
| RUNBOOK.md:2060-2062 | reservoirs in the bucket since fresh 0.57.0 | correct |
| RUNBOOK.md:2497-2501 | "The pin is fresh v0.57.0 since the link release that closed #511 … It was v0.56.0 from link 0.90.0 (#507)" | correct (e232c909); reads in place, nothing dangling |
| test-yaml_locale.R:1-7 | header | correct |
| test-yaml_locale.R:9-66 | four locale tests | correct |
| test-yaml_locale.R:68-77 | comment: what counts, by token | correct (`yaml::"read_yaml"` stays STR_CONST, probed R 4.5.2) |
| test-yaml_locale.R:77-79 | "when any string or name in the tree is a reader's name, every placeholder in the file is reported (a short one is already a token hit, so this adds no report to a clean file)" | **wrong** (finding 2) |
| test-yaml_locale.R:79-83 | stated exclusions | correct as a description of hits; see finding 2 for their side effect |
| test-yaml_locale.R:84-94 | token scan | correct |
| test-yaml_locale.R:95-97 | parser claim: only a call's head turns a string into a name | correct (probed: head `name`; after `::`, `:::`, `$`, `@`, left of `<-` and `=`: `character`) |
| test-yaml_locale.R:97-99 | "A reader-named symbol is already a token hit, so collecting symbols adds no report to a clean file" | **wrong** (finding 2) |
| test-yaml_locale.R:100-116 | tree walk and report | behaves as described apart from finding 2 |
| test-yaml_locale.R:118-129 | R/ scan test | correct (source-tree skip known and stated) |
| test-yaml_locale.R:131-165 | fixture; placeholders on lines 11, 12, 16 | correct |
| review-enumeration.md:1-3, 5-7, 9-11 | intro, files, tokens preamble | accepted history |
| review-enumeration.md:15-16 | SYMBOL, SYMBOL_FUNCTION_CALL | correct |
| review-enumeration.md:17 | STR_CONST row incl. corrected parser claim (1a7e52b9) | correct |
| review-enumeration.md:18 | SYMBOL_PACKAGE | correct |
| review-enumeration.md:19, 21 | SYMBOL_SUB, SLOT: "stated exclusion" | correct for token hits; their tree side effect is finding 2 |
| review-enumeration.md:20, 22-28 | other token rows, exclusions | correct |
| review-enumeration.md:30-40 | fixture, mutants, positions, closing claim | accepted history; :40 correct |

### 2. Occurrences in the repo and the PR #541 body

Version strings `0.96.0` / `0.97.0` / `0.98.0` (no bare `0.97` / `0.98` anywhere):

| where | verdict |
|---|---|
| CITATION.cff:12, :37; DESCRIPTION:4; NEWS.md:12, :18; RUNBOOK.md:206, :2284, :3196; data-raw/study_area_verify.sql:104; data-raw/study_area_verify_negative.sh:49, :818; CLAUDE.md:35, :37 | main's 0.96.0 (#532); correct / accepted |
| planning/archive/2026-11-issue-532-pscis-persist/* (README:3, review-plan:10, review-round5:34,38,83,88,89,97, task_plan:17,43,57) | accepted history |
| planning/archive/2026-11-issue-533-fresh-0-57-0/README.md:3, progress.md:60, task_plan.md:45 | accepted history |
| review-round10.md:1, 11, 13, 18, 24; review-round11.md:1, 19-28, 47, 52 | accepted history |
| PR #541 body, "Also:" line: "released by the merge as the next minor version after main's 0.96.0" | **wrong** (finding 1) |

"development version":

| where | verdict |
|---|---|
| NEWS.md:1 | correct (accepted shape) |
| CLAUDE.md:5130 (synced soul convention text) | generated convention, not this branch's; no action |
| review-round10.md:18, review-round11.md:22 | accepted history |

Parser claim (strings becoming names):

| where | verdict |
|---|---|
| test-yaml_locale.R:96-97 | correct |
| test-yaml_locale.R:73 (`yaml::"read_yaml"` as a string literal) | correct |
| review-enumeration.md:17 | correct |
| review-round8.md:21 (placement probe list) | history; holds |
| review-round10.md:21, review-round11.md:30-41 | history; hold |
| review-round1.md:18, review-round5.md:20 | history |
| PR #541 body, Notes: old comment named `::`, `$`, `@`; only a call's head does; `a$"b"` keeps a string; corrected (533f436d) | correct |

## Findings

- **[severity: fragile]** PR #541 body, "Also:" line — "released by the merge as the next minor version after main's 0.96.0". "The next minor version after 0.96.0" is 0.97.0, which holds only if #541 merges before PR #544 (open, `MERGEABLE`, `Bump: minor`, touching CLAUDE.md, NEWS.md and RUNBOOK.md); if #544 merges first, main is no longer at 0.96.0 and this PR releases as 0.98.0. This is the same merge-order dependency round 11 removed from CLAUDE.md:20 and RUNBOOK.md:2497, carried over into the body's rewording. Say "released by the merge as the next minor version" with no anchor version.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:97-99 and :78-79 (and the effect not stated at review-enumeration.md:19, :21) — the comment says "A reader-named symbol is already a token hit, so collecting symbols adds no report to a clean file", and the header says the tree check "adds no report to a clean file". Both are false for the two forms the comment itself excludes: a slot (`x@read_yaml` puts the symbol `read_yaml` in the tree; its token is SLOT, which is not scanned) and a symbol argument name (`f(read_yaml = 1)` puts `read_yaml` in the call's tags, which `tree_strings()` now collects since round 8; its token is SYMBOL_SUB, not scanned). Probed with the file's own `yaml_reader_refs()` (lines 84-116 sourced alone): a file holding `v <- x@read_yaml` plus one 1,200-character string reports `:2 [1200 chars quoted ...]`; the same with `v <- f(read_yaml = 1)` reports the same; `function(read_yaml) 1` and a control file report nothing. So a file that by the stated design names no reader gets every long string reported. It fails toward refusal (the R/ test would go red, loudly), and today's `R/` scans empty, so no run is wrong; the comment's stated property is what is wrong. Either state the side effect ("a reader's name in an excluded position, a slot or an argument name, also reports the file's placeholders") or restrict the tree walk to what is not excluded.
  - **Rule:** code-check.md "A guard that fails toward pass" ("A comment stating a property is an unexecuted claim … execute it over the population it quantifies over")

## Notes (not findings)

- e232c909's two sentences read correctly in place: CLAUDE.md:20 is a complete heading, and CLAUDE.md:22's "lands as one release" needs no number; RUNBOOK.md:2497's "since the link release that closed #511" is grammatical (the PR carries `Closes #511`), and the paragraph's next sentence ("It was v0.56.0 from link 0.90.0 (#507)") still follows.
- The PR body's "9 rounds" (Test plan) and "nine rounds" (Notes) count the branch's `/code-check branch` run, which ended at review-verdict.md; rounds 10-12 review the merge. True as written; the archive now holds 12 round files.
- PR #541's head on GitHub is still `c5a0a306` (`CONFLICTING`), as round 11 noted; the body describes the local merged tree.
