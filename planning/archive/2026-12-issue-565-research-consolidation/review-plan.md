# Plan review for #565 (backlog move 30, batch 39: #554, #555), 2026-12-02

Blockers raised: 0
Owner forks: 0

The Plan agent read the plan against both research files, their outside citations and `research_check.sh`. Each finding was probed (cheap greps) before folding.

| # | category | finding | verdict |
|---|---|---|---|
| 1 | Gap | `data-raw/study_area_buckets.R:139` cites "Equal packing was right", a bold sentence the plan's trim could cut | confirmed by grep; folded: the phrase survives word for word |
| 2 | Gap | more outside citations: `data-raw/logs/provincial_361/README.md:6` (10-23 title), `RUNBOOK.md:3668` (network-path fact), `data-raw/logs/loadall_260/README.md:96` (the 110 min recompute) | confirmed; folded into the must-survive list |
| 3 | Ordering | citation grep came last; it should bound the edit | folded: grep first, recorded in findings, re-run as acceptance |
| 4 | Scope | "Narrowed hypotheses": H1/H3 excluded only by inference; raw-vs-minimal note is the misdiagnosis | folded: one Ruled OUT item for H1/H3, note deleted |
| 5 | Scope | "Next steps" item 3 never ran, so Ruled out #4 is FINA-only | folded: clause added to Ruled out #4 |
| 6 | Gap | "Verdict + implications" and "The fix" hold the same superseded forward-looking text | folded: past tense, pointer to Status line |
| 7 | Gap | dangling references (H1/H3, Narrowed hypotheses, `/tmp/blk_proof.png`) | folded: path replaced; mechanical grep added |
| 8 | Scope (offered to owner) | archive or reduce the historical file instead of consolidating | decided as mechanism: #555 asks for a trim, not a rewrite or archive |
| 9 | Scope | 2,700 buys one run; restatements in "What a run does" and line 27 not listed | folded: target 2,500, restatements cut, shrink rule written into the file |
| 10 | Scope | 2,400 target for the historical file is fine | holds |
| 11 | Assumption | table lines cost no words | verified; Moved topics rows used for moved phrases |
| 12 | Assumption | line rule's current state is in the driver | verified |
| 13 | Gap | `NEWS.md` on main has no development heading | confirmed (`# link 0.102.0` first); folded: step opens one |
| 14 | Assumption | `**Verified:**` lines count | folded: keep them short |
| 15 | Acceptance | make checks mechanical | folded: two greps; word-diff named as judgement |
| 16 | Release (offered to owner) | patch bump for research-only | decided by move 24's precedent, stated in the PR body |

## Files the plan names

planning/active/task_plan.md
planning/active/findings.md
research/study_area_run.md
research/accessible_km_divergence.md
research/README.md
research/blk359209845_bt_accessible_km.png
research/study_area_scope_and_funders.md
data-raw/study_area_run.sh
data-raw/study_area_buckets.R
data-raw/study_area_packing.R
data-raw/logs/packing_259/README.md
data-raw/logs/provincial_361/README.md
data-raw/logs/loadall_260/README.md
CLAUDE.md
NEWS.md
RUNBOOK.md
