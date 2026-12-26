# Progress — Draw knowledge's tuned thresholds on the parent gradient (#540)

## Session 2026-12-25

- Plan-mode exploration — phases approved by user
- Created branch `540-draw-knowledge-s-tuned-thresholds-on-the` off origin/main
- Scaffolded PWF baseline from issue #540 with approved phases
- Next: start Phase 1

## Phase 1, 2026-12-25

- Completed: the bundle, both guard fixes, tests, RUNBOOK (`d01759d7`); code-check round 1, 3 documentation findings, all
  fixed, no code bug (`76cb8c63`, with `run.sh` and `proof.R` in `data-raw/logs/tuned_parent_540/`)
- Plan review: 9 findings, none a blocker, folded into the plan (`review-plan.md`)
- Running: the primitives reload (`snapshot_bcfp.sh --with-bcfp-views --force`), on its last table at 18:40 UTC
- Next: rounds 2 and 3 of `/code-check branch`; live-database tests once the reload ends; then Phase 2 (vintage
  pre-flight, commit the `bcfp_baselines.csv` row, build worktree) and Phase 3 with `run.sh`, one step at a time:
  init, minimal, keep, tuned, parents, seed, parent
- Frozen from the end of the review to the publish: `R/`, `inst/`, `DESCRIPTION`
- Reload finished (exit 0); vintage pre-flight passes; ledger row committed (`d92d4d7b`). Live tests pass (findings)
- Code-check round 2: 3 findings, all in `run.sh` and `proof.R`, none in the package; fixed: kept tables indexed, BT's
  near-river population read from each rule's own terms, an interrupted `run.sh` stops its driver (tested on a stub)
- Code-check round 3: 2 findings, neither inside an earlier fix; 22 restated facts listed against their source, the two
  the only failures. Fixed: the driver runs under `run.sh`'s own bash; the README's vocabulary call. Code frozen here

## Phases 2 and 3, 2026-12-25

- Build worktree at `ec033c70`; schemas created; pre-flight passes. `run.sh` steps minimal to parent launched 19:27 UTC as
  one chain that stops at the first failure
- `publish.sh` and `check_export.R` written for Phase 5 (an export's dependency map always covers the province, so four
  groups do not shrink what `default`'s readers use)
- `minimal` 36 min, `tuned` 255 min (49 groups), `parents` built and verified, all exit 0. `seed` stalled on a query plan
  and was restarted 2026-12-26 00:51 UTC with nested loops off, failed at its bound
  on ZYMO, and was restarted 01:12 UTC on fresh statistics and `random_page_cost=4` (findings, Errors); `parent` follows it

## Phases 4, 5 and 6, 2026-12-26

- Proof passes on the four groups; the export check passes and fails on four altered manifests; published 02:06 UTC and
  read back, 2,974 of 2,974 entries at their md5 (`6c9c4b0e`)
- Evidence README, research, RUNBOOK, NEWS and CLAUDE.md written
- Next: a `/code-check branch` round over everything since round 3, the verdict, archive, PR
- Tests on the final tree (`a40020b8`): offline 3,698 pass, live 4,912 pass, 4 skip, 0 fail
- Code-check round 4: 6 findings, none in the package or the published data; 4 and 6 sit inside the seed and `version_id`
  fixes. All fixed: the verdict is dropped when the root changes, the check covers 21 columns and the barrier parts, and
  each sentence names what it was measured over
- Next: round 5, an enumeration (a finding sat inside a fix): every sentence written since round 3 against its source,
  and the two scripts' changes; then the verdict (step 4b, `INSIDE=yes`), `/planning-archive`, `/gh-pr-push` (`Bump: minor`)
- Round 4 fixes: `008717d9`. Offline tests on it: 3,698 pass, 0 fail
- Code-check round 5, the enumeration: 124 statements written since round 3, each against its source: 120 right, 4 with a
  false part (wording only, one inside a round 4 fix), all fixed; the round 4 script changes hold on stubs
- Next: the verdict, `/planning-archive`, `/gh-pr-push` (`Bump: minor`)
