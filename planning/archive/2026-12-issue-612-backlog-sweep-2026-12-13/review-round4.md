# Code-check round 4: backlog sweep build (#612)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14 of 14): "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies" (read through), "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice". Standalone rules, Security, Spreadsheets and PDFs: headings from the index.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: headings from the index, none in full (the diff is Markdown planning text; no R, shell or spatial code).

index, diff and changed files read from file

## What was checked against the world (read-only)

- `backlog_moves.sh list`, `free`, `lanes`, `unplaced`, `prwaits` on the branch's file: every row parses; `free` names #601 only; each CLASH with 40 (17, 25, 37, 38) is answered by a `waits on`; no cycle among 17, 25, 29, 37, 38, 39, 40.
- Umbrella body against batch 54: Why-here and Touches byte-equal (script). #608's body against batch 51: Touches equal, Why-here differs only in the "where it can" sentence Phase 3 edits.
- Every batch 54 Touches path exists on `origin/main` (81f790bb, the merge-base); the files on `main` that name the misc file (`CLAUDE.md`, `NEWS.md`, `NOTICE.md`, `RUNBOOK.md`, `data-raw/pretest_inputs.csv`, the four declaring `config.yaml`, `research/bcfp_table_map.md`, `test-lnk_csv_sync.R`, `test-lnk_pipeline_load.R`, `test-pretest.R`) are all in it but `NEWS.md` (written at release); `bcfishpass`'s barrier rules apply to `*`, so only `default`'s scopes need the new source, as batch 54 says.
- The misc CSV on `origin/main`: 42 rows / 14 groups / 31-7-2-1-1 subtypes / 26 `POTENTIAL` 16 `BARRIER` in `bcfishpass` and `default`; 26 rows / 11 groups in the two standalone copies; ids from 3 (from 1 in the older copy); eight bundles, four declaring, four `extends: default`.
- Upstream bcfishpass: two open issues on the misc file and the US dam placeholders (the first, 2026-12-09, describes the ten natural obstructions typed as resource-road crossings, as batch 54 says); the fork's placeholder issue.
- Close times, PRs and versions for #516, #553, #590, #604, #605, #609 (UTC 2026-12-14; PR 613 not in v0.108.2, PR 614 in it); #615 and #616 created 02:38Z, after PR 613's merge.
- The second enumeration's set, widened: lines naming the move umbrellas (#502, #537, #553, #601, #608, #609), "parked", "in flight", "provincial run", batches 50 to 54; batch 23 (move 15) and batch 50 (move 37); member issue bodies #490, #510, #389, #598, #603; knowledge#220 (it lists move 17's build, states no order). Nothing beyond what the enumeration names reads stale for this pass's changes (#490's body is stale from earlier passes, not this one).
- Round 3's eight findings: 1, 4, 5, 6, 7, 8 fixed in the file and plan files; 2 deferred to Phase 3 boxes; 3 named in the Verified block (see finding 2 below on the report).

## Findings

- **[severity: fragile]** `planning/active/task_plan.md:138` (Phase 2's code-check box, "before anything is filed") and `:145-148`, `:157` (Phase 3's body-edit box and Phase 4's re-check condition) — the edits to the public bodies of #502, #537 and #608 are the place round 3 found this mechanism outside the repo, yet their new text is drafted nowhere in the branch, so no round has reviewed it, and Phase 4 re-runs `/code-check` "only if Phase 3 changed `planning/backlog.md` beyond the umbrella numbers": a gate keyed to the one file Phase 3 is not meant to change, so the three bodies go out after the last review by construction. Each round so far has found the drafted text wrong against a moved state (#502's "and is not a wait" and its pass-by-pass list, #608's two "where it can" with batch 51's new wording to copy, #537's new wait). Fix: draft the three replacement paragraphs into a file before Phase 3 (or widen Phase 4's condition to "or edited an issue body") and check each against the file as written, as the umbrella body was checked by script.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/active/task_plan.md:151-154` (step 8: "the report names each `GO-NEW` issue left for the next pass") against `planning/active/progress.md:16-17,22` ("no `GO-NEW`"; "#615 and #616 were filed ... after the go: left for the next pass") — #615 and #616 were filed after the build's re-list, so they are not `GO-NEW` in this build's record, and the only box that carries left-for-next-pass issues into the report keys on `GO-NEW`; Phase 4's PR box (`:158`) names only `Closes #612`. Round 3's fix asked for them "in step 8's report and the PR body"; only the Verified block got them. As written, the report and PR body will say the pass placed every issue while `backlog_moves.sh unplaced` fed the open list prints #615 and #616, the file's own "not finished" rule (`planning/backlog.md:154-158`). Fix: in step 8 and the PR box, name #615 and #616 as filed after the re-list and left for the next pass.
  - **Rule:** none

Checked and holding: the Verified block, Moves rows 17/25/40, Order rows 51 and 54, batches 25, 34, 51 and 54, the Closed rows; no host, port, private repository or upstream `owner/repo#N` in the file or the umbrella body (the resume block's local checkout path in `progress.md` follows the repo's archive precedent).
