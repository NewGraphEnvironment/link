# Task: Backlog move 55: Published files at their new address, two tests that depend on the machine, two lines of documentation (#722)

**If we do it:** link reads the published files at the address they are now served from, a red test suite means a defect on a busy machine too, one written instruction names the right prefix, and a missing one is added. **If we never do:** the reads keep working from the old address, and full test runs on a loaded machine go on failing at random.

Three batches, one phase each, one pull request: batch 75 (#720), batch 76 (#707, #715), batch 77 (#718, #719).

## Decided at the gate

No plan gate in the pane: drafted for the coordinator's plan gate (2026-12-30). Choices of mechanism made while planning, each open to the review:

- **The new address keeps the key paths**, and `prefix` stays an argument, so the S3 address still works for anyone who passes it (#720).
- **The sync may move now.** #720's one open question was whether the new address could serve a week-old `log.json` or CSV, which carry no `Cache-Control`. Its cache settings, read 2026-12-30, turn caching off for every path, and six reads in a row each came from the bucket. No cache-busting is added.
- **A test holds the default address in all five places**, so the two prefixes of the weekly sync cannot drift from the package's default.
- **#707's order comes from the stubs** in every test of the file whose result rests on sleeps, not only the three the issue names.
- **#715 takes the stand-in**, its first way: the fallback stays.

## Phase 1: Read the published files at their new address (batch 75, #720)

The Plan review changed: the proof now reaches the verify script's own fetch, and the held-back case says what to undo.

- [x] Before building: the backlog's members re-check for batch 75, as /planning-init step 4 gives it
- [x] Before the line in `R/lnk_log.R`: check whether move 17 (#502) has started (its claim, a branch, an open pull request). Not started, or its runs finished: edit the line. Its pre-run gate passed and its runs not finished, or that cannot be told: hold the line back and do the rest. Holding back means no manifest expectation in the test and no manifest wording in NEWS, and drafting the issue's body in `findings.md` (naming move 55, with the sentence in #720 about two addresses being one source). The repo files no issue before its body is approved, so name the draft in the pull request and leave #720 and #722 out of its close list until it is filed. Read at planning (2026-12-30): not started
- [x] Failing tests first, in `tests/testthat/test-lnk_bucket.R`: the default URL of `lnk_bucket_get()` and `lnk_bucket_log()`, the manifest of `.lnk_discharge_wet_manifest()`, and, in a `test_that` of its own that skips where `data-raw/` is absent, the prefixes in both sync scripts equal to the package's default
- [x] Point `R/lnk_bucket_get.R`, `R/lnk_bucket_log.R`, `R/lnk_log.R`, `data-raw/sync_bcfishpass_csvs.R` and `data-raw/sync_bcfishpass_csvs_verify.py` at `https://fresh-bc.data.a11s.one/`, keys unchanged; `devtools::document()` for the two help pages (roxygen 7.3.3, so no other page moves)
- [x] `RUNBOOK.md` §6b, where it names `data-raw/logs/rearing_limits_690/proof.R`: a later copy of that proof reads the two addresses as one. The two dated proof scripts stay as they are
- [x] NEWS, under a new `# link (development version)` heading with `DESCRIPTION` left alone: the new default, and that the old address still works
- [x] Prove it: `data-raw/sync_bcfishpass_csvs.R --dry-run` runs through with the tree left clean; then the verify script's own `fetch(key, None)`, loaded by `importlib` under `python3 -I -B`, returns for `log.json` and each copy the same bytes as the S3 address

## Phase 2: Two tests that depend on the machine they run on (batch 76, #707 and #715)

The Plan review changed: the schema-name check joins the #715 commit, the mid-run tests wait for a phase row and not a report row, the deferred test gains an order assertion, a fourth sleep-ordered test joins, and each broken copy is paired with its test.

- [x] Before building: the backlog's members re-check for batch 76, as /planning-init step 4 gives it
- [x] Reproduce #707 on the unchanged file, without relying on load: a temporary delay (about 6 s) in the stubbed consolidate, which should fail the burn and kept-report lines
- [x] `tests/testthat/test-study_area_legs.R`, the waiting itself:
  - `run.sh` redirects its own stdout and stderr to a file in `stub/` as its first line, and `run_legs()` reads `out` from that file, so a leg can see what the driver has printed
  - a wait function written into `run.sh` above the `leg()` lines (`body` is too late), bounded on `$SECONDS` (about 40 s, under `run_legs()`'s 60 s), which always returns 0, so the leg still writes its `leg_end` line and the assertion fails rather than hangs
  - the consolidate stub (`#!/bin/bash`, 3.2 on macOS) gains a knob to wait for events, since `.sleep` cannot say "until both legs ended"
- [x] By test:
  - a host that ends early: the dispatcher and the long leg wait for that host's line in `burn_times`
  - a consolidate with no outcome keeps its host: the other leg ends after `end ip-a` in `cons_calls`
  - legs ending during another host's copy: the two later legs end after that copy has started, and the copy ends after both have ended
  - a bucket that overlaps the dispatcher's: the dispatcher leg ends once the driver has said it deferred the host, or has started copying it
  - a burn mid-run lists no host still modelling: the long leg waits for the refused host's `burn` row in `T0_phases.tsv` (`$2 == "burn" && $3 == "a"`), then copies. Not for the kept report's row: the report is appended one host at a time, so a copy taken at the first row can miss the second
  - a deferred host is not reported kept: `b`'s leg ends after the driver has deferred `a` or started copying it; the dispatcher waits for `b`'s `burn` row, then copies; and the test adds that `a`'s copy starts after the dispatcher's `leg_end`
  - a driver killed during a copy: `cons_ip-a.mode` is `die`; the kill is sent once the copy has started, and the copy and the other leg end only after it is sent
- [x] Prove #707: the file passes while the machine is loaded (load bounded by a timeout, stopped by its process ids) and with the temporary delay in place
- [x] Prove each rewritten test still fails on a broken copy of `data-raw/study_area_legs.sh` (`LNK_TEST_LEGS_LIB`), with zero skips (a wrong path skips every test) and the failing expectation recorded:

  | test | broken copy |
  |---|---|
  | a host that ends early | consolidates only after every leg |
  | legs ending during a copy | a returned pid kept pending (runs to the 60 s timeout in any test, so run only this one) |
  | overlapping bucket; deferred not reported kept | no deferral |
  | a burn mid-run | `ended` dropped from both `burn_cyphers` calls |
  | deferred not reported kept | a leg marked done when it ends, not when finished |
  | driver killed | no `CONSOLIDATING` mark |

- [x] #715, `tests/testthat/test-lnk_barriers_unify.R`: a test that creates, in a `local_test_schema()` schema, a `fwa_locatealong(blue_line_key integer, downstream_route_measure double precision)` returning `TABLE(geom geometry)` with no row; then `dbBegin`, with `withr::defer(DBI::dbRollback(conn))` registered after the schema helper so it runs before the drop, and `SET LOCAL search_path` to the schema ahead of `current_setting('search_path')`. It asserts the stand-in is the one called (no row in the middle of a segment, where the real one answers), and holds each gap measure to its segment's end: 1153.64 on 360611439 to `linear_feature_id` 139051606, and 900.63 on 360656798 to 139054311. The existing test keeps its real-function checks and no longer skips when `FWA_LocateAlong()` answers in the gap: a point on its own line at the gap, the function's own point mid-segment
- [x] In the same commit, `tests/testthat/test-schema_names.R`: add `CREATE (?:OR REPLACE )?FUNCTION` to `sn_verb`, with a refused case. Without it the meta-test that fixes each per-run name finds the new one unrefused and fails
- [x] Prove #715: the stand-in test fails with the fallback arm removed from `.lnk_sql_locate()` and without the search path set, and both tests pass against the local database

## Phase 3: Two lines of documentation (batch 77, #718 and #719)

- [x] Before building: the backlog's members re-check for batch 77, as /planning-init step 4 gives it
- [x] `RUNBOOK.md` §6d, "Not yet": the grant is on `habitat/fwa/v1/`, not `habitat/`, and the two tuned configs in that prefix (`config=default_tuned_parent`, `config=default_tuned_review`) need a decision before it (#718). Read the prefix or its manifest first to see both are still there
- [x] `CLAUDE.md`, "Working Conventions" (above the conventions marker): when the `gq` tag in `Remotes:` moves, open the matching change in fresh, whose test of link's suite installs both packages at once and takes one tag (#719)

## Validation

- [x] The full suite passes here (0 failed; findings, "Validation"). The `source-tests` job on the pull request is read after the push
- [x] `lintr` adds no lint on the changed files
- [x] `/code-check` clean (once over the branch: three rounds, `review-verdict.md`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
- [x] Before the pull request: the move 17 check of Phase 1 read again (if the answer has changed, revert the `R/lnk_log.R` line with its expectation and NEWS wording, and hold it back as above). The body says that the change to `R/lnk_log.R` voids the pre-run gate's record, so it merges before move 17's gate or after its runs (or that the line was held back), and says `Bump: patch`

How each change is proved is in its phase. The pull request closes #720, #707, #715, #718, #719 and #722, less the two named in Phase 1 where the line is held back.
