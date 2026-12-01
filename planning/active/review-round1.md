# Code check, round 1: #549 backlog sweep (2026-12-01)

## Checklist read

- code-check.md: the prose of every H3 under `## Mechanisms` (all 14: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), table rows skipped; plus "Documentation Staleness". Not read: the other stand-alone, Security and Spreadsheets headings (about 25): the diff is planning Markdown only and uses none of their tools or shapes.
- code-check-r.md: none read (no R in the diff); all headings skipped.
- code-check-shell.md: none read (no shell in the diff; the parser was only run); all headings skipped.
- code-check-spatial.md: none read; all headings skipped.

Checks run: `backlog_moves.sh list`, `next`, `free`, `lanes`, `prwaits` on `planning/backlog.md` (all rc 0; `next` gives #550, `free` gives #550 and #551, no UNKNOWN); `unplaced` over the live open list prints #549 (exempt), #554 and #555 (research issues, which step 7 says the pass does not place). #550 to #555 read with `gh issue view` and compared with the task_plan drafts (all six match). The cited code lines (`vocabulary_version_fill.R:54`, `R/lnk_vocabulary.R:57`, `:99`, `:328`, `R/lnk_wsg_downstream_check.R:699`, `data-raw/study_area_wsgs.R:54`, `data-raw/habitat_variants_build.R:771`, `:835`), the 0.99.0 release commit's file list, `closure_line_rule.csv`, the titles and labels of #545, #546, #542, #516, #540, #548, #480, #332, #335, #490, and move 23's parked plan (it does edit `tests/testthat/test-lnk_vocabulary.R`) all agree with the text. No private host, tunnel, private repository name or personal name was found in the changed files or the six issue bodies.

## Findings

- **[severity: fragile]** planning/backlog.md:668 — The rewritten single says #335 comes "after the public read of `habitat/` (#548, on the publish track)". #335 carries the `in-flight` label (added 2026-12-01T01:00Z, before this pass's read) with a claim comment naming branch `335-webmap-of-published-habitat-pmtiles-per`, whose parked plan builds and publishes the tiles now and leaves only browser reads (and an optional viewer page) to #548. The line as rewritten tells a reader (or the coordinator) that in-flight work is blocked behind #548, which its own plan contradicts; the pass's findings do not mention the claim. Something like "tiles now (in flight); a browser reads them once #548 opens `habitat/`" would match it.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: fragile]** planning/backlog.md:80 (move 23's `waits on` `22, 24, 26`) and the batch 35 section at :603 — The 23-waits-on-26 order rests on move 23's parked plan editing `tests/testthat/test-lnk_vocabulary.R`, but batch 32's Touches line does not name that file, so `backlog_moves.sh lanes` prints `FREE 23 26`. The wait is recorded only by hand; the next pass, which derives `waits on` changes from `lanes`, has nothing that reproduces it and nothing that flags its removal. Either add the file to batch 32's Touches (the review's G1 already found the omission) or say in the batch 35 section that the wait comes from move 23's plan, not from a lane clash.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** issue #554 body (filed by this pass), "Move 17 (#502) edits this file: consolidate before it, or inside it" — Move 27 (#551, batch 36) also names `research/study_area_run.md` in its Touches, is `open` and is offered by `free` now, and move 17 waits on it. #554 is unplaced by design, so nothing orders it against move 27; a session taking it beside move 27 edits the same file. The body should name move 27 too.
  - **Rule:** none

- **[severity: fragile]** planning/backlog.md:92 (tracks line) — "#548 and move 12 also carry `track:wedzin-webmap`" reads as the full list, but #335 and #490 carry that label too (checked with `gh issue view`). A reader using this line to find the webmap track's members misses two.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
