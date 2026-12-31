# Backlog sweep of 2026-12-30 (#721)

`planning/backlog.md` places the 31 issues that were open at the freeze in a move, a batch, a single or a track. The pass adds one move and three batches, and closes nothing.

## Outcome

- **Move 55, #722:** the published files read at their new address (batch 75, #720), two tests that depend on the machine they run on (batch 76, #707 and #715), and two lines of documentation (batch 77, #718 and #719). It waits on nothing. Its line in `R/lnk_log.R` merges before move 17's pre-run gate or after its runs; if the gate has run by then, that line becomes an issue of its own.
- **Corrected:** move 17's row and batch 25, for the operator's word on the province-wide runs and two new merge orders (#717 and batch 75), and the publish track.
- **Filed for the next pass to place:** #723, to re-read `research/observation_breaks.md`.

The plan was parked and built at link 0.127.0, with nothing moved on main in between. The review ran three rounds and found four defects. The plan had said that nothing compares the address a run logs for the flow manifest; two proof scripts do. It had also said that no script under `data-raw/` reads that column, and both are dated proofs under `data-raw/logs/`. The first correction then left a copy of the claim in the plan's own report, so the third round listed every sentence the pass wrote or changed and checked each one.

## Measurement

- The third round's set: 463 pieces of text, 361 distinct. One was false, a line of the plan's report saying that no track item edits a file of move 55; two edit `RUNBOOK.md`, in other sections.

Closed by: the pull request for branch 721-backlog-sweep-2026-12-30
