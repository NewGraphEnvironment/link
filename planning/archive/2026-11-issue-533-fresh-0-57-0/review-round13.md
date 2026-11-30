# Review round 13: terminal check of round 12's candidate set at cb2a68a1

HEAD `cb2a68a112073bf3c3c93b02a47f5e8b9be3ca9b`. Since round 12's base (e232c909) only three files moved: `tests/testthat/test-yaml_locale.R` (comments only, +2 lines above `yaml_reader_refs()`, +1 inside it), `review-enumeration.md` (rows SYMBOL_SUB and SLOT), and `review-round12.md` (new). The PR #541 body was edited ("Also:" line). Probes ran on R 4.5.2 with lines 86-119 of the test file (the whole of `yaml_reader_refs()`) sourced alone into a scratch session.

## Checklist read

- `code-check.md` (38 H3s): the prose of all 14 H3s under `## Mechanisms`, table rows skipped; closest reads on "A guard that fails toward pass" (its paragraph on a comment stating a property being an unexecuted claim) and "One fact derived twice". 24 stand-alone, Security, and Spreadsheets/PDFs H3s not read (none names a shape this diff uses: the diff is comments and a PR body line).
- `code-check-r.md` (134 H3s): by index line only; the diff changes no R code, and the probes use only `parse()`/`getParseData()`/`str2lang()`, whose relevant entries ("`deparse()` re-encodes non-ASCII…", "`vapply(..., USE.NAMES = FALSE)`…") rounds 11-12 read and nothing here touches. 134 not read in full.
- `code-check-shell.md` (75 H3s): index only; no shell in the diff. 75 not read in full.
- `code-check-spatial.md` (99 H3s): index only; nothing spatial. 99 not read in full.

index read from file; diff built from git

## Enumeration

### 1. Round 12's tables, re-walked at HEAD

| round 12 row | at HEAD | verdict |
|---|---|---|
| DESCRIPTION:33, :45; NEWS.md:1-10; CLAUDE.md:20, :22, :24, :26-31, :896, :1000; RUNBOOK.md:2006-2011, :2060-2062, :2497-2501 | unchanged since e232c909 (`git diff e232c909 HEAD --stat` touches none) | holds |
| test-yaml_locale.R:1-66 (header, four locale tests) | unchanged | holds |
| test-yaml_locale.R:68-77 (what counts, by token) | unchanged text, now :68-77 | holds |
| test-yaml_locale.R:77-79 old "adds no report to a clean file" | replaced, now :77-81 | the replacement is finding 1 (narrower than round 12's, see below) |
| test-yaml_locale.R:79-83 stated exclusions | now :81-85 | holds (see "Not caught" check below) |
| test-yaml_locale.R:84-94 token scan | now :86-96, code unchanged | holds |
| test-yaml_locale.R:95-97 parser claim (only a call's head) | now :97-100 | holds |
| test-yaml_locale.R:97-99 old "collecting symbols adds no report to a clean file" | replaced, now :100-102 | correct (probes below) |
| test-yaml_locale.R:100-116 tree walk and report | now :103-119, code unchanged | holds |
| test-yaml_locale.R:118-129, :131-165 | now :121-132, :134-168, unchanged; fixture's lines 11, 12, 16 still the placeholders | holds |
| review-enumeration.md:17 STR_CONST row | unchanged | holds |
| review-enumeration.md:19 SYMBOL_SUB, :21 SLOT | gained "(round 12: the tree walk still collects it, so with a long string in the same file it reports that file's placeholders, a refusal)" | correct (probes `argname_long`, `slot_long`) |
| review-enumeration.md other rows, :30-40 | unchanged | holds / accepted history |
| Version strings `0.97.0` / `0.98.0` | `git grep` outside `planning/archive`: none | holds |
| PR #541 body "Also:" line | now "NEWS (under the development heading; the merge releases it as a minor version)" | correct: names no version, matches `Bump: minor`, true whichever of #541 and #544 (open, MERGEABLE) merges first |
| PR #541 body, rest (Summary "files 0.93.0 deleted", Notes' parser correction, test plan, "9 rounds"/"nine rounds") | unchanged | holds / accepted (test-plan counts and round count per the brief) |
| "development version" copies | NEWS.md:1 only in the branch's own text | holds |
| Parser-claim copies | test-yaml_locale.R:97-100, :73; review-enumeration.md:17; PR Notes | hold |

### 2. Probes of the changed sentences (`yaml_reader_refs()` as committed)

Each temp file is one line plus, where marked, a line holding a 1,200-character single-quoted string.

| file | reported | what the comments say |
|---|---|---|
| `v <- x@read_yaml` + long | `:2 [1200 chars quoted …]` | :79-81 and :100-102: a slot reports the file's placeholders. Matches |
| `v <- f(read_yaml = 1)` + long | `:2 [1200 chars quoted …]` | same, for a symbol argument name. Matches |
| `v <- function(read_yaml) 1` + long | nothing | formal names are not collected and not named among the side-effect positions. Matches |
| `v <- function(read_yaml = 1) 1` + long; `v <- \(read_yaml) 1` + long | nothing | same. Matches |
| `v <- 1` + long (clean) | nothing | Matches |
| `v <- x@read_yaml` alone; `v <- f(read_yaml = 1)` alone | nothing | "Not caught, by design" (:82). Matches |
| `v <- yaml::read_yaml('p')` | `:1 read_yaml` | Matches |
| `v <- yaml::read_yaml('p')` + long | `:1 read_yaml`, `:2 [1200 chars quoted …]` | :78-79 "A reader's name the token scan already reports adds nothing new": the tree check adds the `:2` line (finding 1) |
| `v <- x$read_yaml` + long | `:1 read_yaml`, `:2 [1200 …]` | same as the line above |
| `v <- x@"read_yaml"` + long; `v <- f("read_yaml" = 1)` + long | `:1 "read_yaml"`, `:2 [1200 …]` | STR_CONST hits; same as the line above |

So the excluded positions whose name the tree walk collects are exactly the two :80 and :100-101 name (slot, symbol argument name); formals are not collected, and every other position probed is already a token hit. "(a refusal, never a miss)" holds: the tree check only ever adds lines.

The header's "Not caught, by design: comments, symbol argument and formal names, slots (`x@read_yaml`)…" (:81-82) does not contradict the new sentence in a way that misleads: the sentence just before it says what such a name does with a long string in the file, and in no probe is the slot or argument name itself reported, so "not caught" stays true of the name.

### 3. Other copies of the old claim

`git grep -n -i -E "no report to a clean|adds no report|clean file"` over tracked files, archived round files excluded: one hit, `planning/archive/2026-11-issue-473-backlog-move-5/review-round4.md:17` (an unrelated `.part` download file). No copy remains outside this move's round files. In those, `review-round8.md:20` says argument-name tags "cannot add a report", which later rounds superseded; history, accepted.

## Findings

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:78-79 — "A reader's name the token scan already reports adds nothing new" is false at the level the preceding sentence describes (lines reported). Probed: a file holding `v <- yaml::read_yaml('p')` and a 1,200-character string reports `:1 read_yaml` and `:2 [1200 chars quoted with ''']`; without the tree check it would report only `:1`. The same holds for `x$read_yaml`, `x@"read_yaml"` and `f("read_yaml" = 1)`. What is true is that the file already fails, so the tree check adds no refusal; its report gains the file's placeholders. Round 12's fix narrowed the old claim ("adds no report to a clean file") correctly for the excluded positions but dropped the "clean file" qualifier from the other half, so the half that was true became imprecise. No run is wrong; a reader chasing a reported `[N chars quoted …]` line in a file that also calls `read_yaml()` will find nothing about it in the long string. Suggested wording: "A reader's name the token scan already reports adds no new refusal, though the report also lists the file's placeholders; one only in a position it excludes …".
  - **Rule:** code-check.md "A guard that fails toward pass" ("A comment stating a property is an unexecuted claim … execute it over the population it quantifies over")

## Not findings

- test-yaml_locale.R:100-102 ("usually already a token hit; as a slot or a symbol argument name it is not, and then the file's placeholders are reported (a refusal, never a miss)") matches every probe; its "usually" is exactly the two positions named.
- PR #541's head on GitHub is still `c5a0a306` (`CONFLICTING`), as rounds 11-12 noted; the body describes the local merged tree.
