## Outcome

Backlog move 36 made two `data-raw/` scripts safe to re-run. `habitat_variants_build.R`'s `start_cluster()` now passes `.lnk_free_port()` to `makeCluster()` (#591), the helper PUBLISH's pool has used since 0.107.1, so a pool no longer picks parallel's random port when another program holds it. `query_width_mad_equivalent.R` now refuses to run without `--out=<dir>` (#596, the issue's option 1), before `load_all()` and before any write, so a re-run cannot rewrite #307's committed evidence unasked. Each has a test in `test-driver_config.R`: a parse of the builder requiring a `port` on every cluster start, and a run of the width-to-MAD script from an empty directory (no argument, `--out=`, `--out=x`). Neither script is on the pre-run gate's paths. The local fwapg did not answer all session (both containers `unhealthy`, left alone), so the width-to-MAD script's real run against `fresh_default` and the branch's own `start_cluster()` were not run; the NEWS says so. `/code-check branch` ran three rounds: two Clean (the second killed 15 mutants of the two guards), one NEWS sentence found short of its evidence and reworded.

## Measurement

With a `python3` listener on `127.0.0.1` holding parallel's default port (`setup_timeout` 10 s): the old `start_cluster(2L)`, evaluated from `origin/main`'s script, failed after 20 s with "2 of 2 workers failed to connect"; `makeCluster(2L, outfile = "", port = .lnk_free_port())` against the same held port started both workers in 0.1 s. That confirms the failure mode #585 found behind #575 for this second pool. Not measured: the real `start_cluster()` on the branch, the width-to-MAD script's output against the database (neither could run without it).

## Evidence

`planning/archive/2026-12-issue-600-data-raw-rerun-safe/findings.md` ("Phase 1", "Phase 2", "Phase 3"): the two live-run outputs, the four test files' counts (0 failed; every skip a database skip), and the review rounds in `review-round*.md` with `review-verdict.md`.

## Owed

- Show the owner the drafted follow-up issue about the other `data-raw/` scripts whose `--out` defaults into a committed evidence directory (`findings.md`); file it only on their word.
- The width-to-MAD script's real run into a scratch `--out` against the local fwapg (plan Phase 2, "It still runs"), once the database answers.

Closed by: the pull request for branch 600-backlog-move-36-two-data-raw-scripts-mad
