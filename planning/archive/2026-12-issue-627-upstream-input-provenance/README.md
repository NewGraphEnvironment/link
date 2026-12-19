## Outcome

`research/upstream_input_provenance.md` now says what pins each upstream input as the code does at link 0.112.3, dated per section, and the research check reads it `OK` (move 42, batch 56). The issue listed seven stale statements. The larger error was one it listed only as a count: the file said `fwapg_sha` resolves against upstream because the fork is 0 ahead, while builds stamp commits from branches upstream does not hold. See [`research/upstream_input_provenance.md`](../../../research/upstream_input_provenance.md).

What kept going wrong while writing it: a statement true of one caller, mode, recorder, input or config written as true of all. The Plan review and four `/code-check` rounds each found instances. The loop ended by numbering every claim in the file, not on a quiet round.

Found and not fixed here, because this move changes no code: `data-raw/fwapg_load_capture.sh` writes a trace holding the database URL, password included, to a path git does not ignore. No trace is tracked. An issue is drafted for the owner.

## Measurement

- 10 of the 11 `fwapg_sha` values found under `data-raw/logs/` are in the fork and not in upstream `main`.
- The store's observations and modelled-crossings objects moved between reads (2026-10-13 to 2026-12-19); the FWA objects link records did not, and all 252 returned a version id.
- Claim enumeration (round 4): 157 claims, 147 held, 7 not checkable read-only, 3 false and then fixed.

Closed by: the pull request for branch 627-backlog-move-42-research-upstream-input
