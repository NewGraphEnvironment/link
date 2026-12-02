# Findings — Backlog move 30: Two research files back under the limit (#565)

## Issue context

**If we do it:** `research/study_area_run.md` and `research/accessible_km_divergence.md` state what is known in under 3,000 words each, so move 17's rewrite after the next provincial run starts from a current statement and the research check stops flagging them. **If we never do:** both files are flagged on every pass, and `research/study_area_run.md` keeps growing with each run's record.

Backlog move 30 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 30.

## Batch 39: Two research files back under the limit

**Why here:** one research check and one pass over two files. `research/study_area_run.md` is 3,146 words on `main` and 3,241 on move 27's branch; move 24 cut it from 5,318 and later sections put it back over, so it recurs. Move 27's pull request does not consolidate it, and move 17 waits on the operator, so neither carries it.
**Touches:** `research/study_area_run.md`, `research/accessible_km_divergence.md`
**Decided at the gate:** nothing to decide. Revise each finding in place and delete what a later one superseded; git and the archive READMEs hold the history. Waits on move 27, whose pull request edits `research/study_area_run.md`; move 17 waits on this move.

| issue | title |
|---|---|
| #554 | Consolidate `research/study_area_run.md` |
| #555 | Consolidate `research/accessible_km_divergence.md` |

## Exploration (2026-12-02)

- `research_check.sh` at `db120891`: `study_area_run.md` words=3241 FLAG; `accessible_km_divergence.md` words=3004 FLAG. Limit 3,000 prose words (table lines and fenced code excluded).
- Members #554 and #555 both FREE (`members_check.sh`).
- Section titles of `study_area_run.md` cited from outside it: CLAUDE.md (four run subsections, "How hosts are packed"), NEWS.md, RUNBOOK.md:3769, `data-raw/study_area_packing.R:18`, `data-raw/logs/packing_259/README.md:5`, `research/study_area_scope_and_funders.md:65`; "Hosts against wall clock" is cited as a bullet.
- `accessible_km_divergence.md` is cited only by `research/README.md` (index) and NEWS/backlog prose, not by section.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Measured (2026-12-02)

Baseline 3,241 and 3,004 words (FLAG). After: study_area_run 2,497, accessible_km_divergence 1,782 (OK). Deleted from accessible_km_divergence: Narrowed hypotheses, Next steps, Session log, the raw-versus-minimal note (misdiagnosis ROOT CAUSE corrects), TL;DR restatements; H1/H3 folded into Ruled OUT #5, FINA-only noted in #4. study_area_run: restated closure rule, #347/#348 lessons (in steps 4, 5, 7), run subsections cut to what table rows lack. All cited titles still resolve.
