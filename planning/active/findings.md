# Findings — Backlog move 55: Published files at their new address, two tests that depend on the machine, two lines of documentation (#722)

## Issue context

**If we do it:** link reads the published files at the address they are now served from, a red test suite means a defect on a busy machine too, one written instruction names the right prefix, and a missing one is added. **If we never do:** the reads keep working from the old address, and full test runs on a loaded machine go on failing at random.

Move 55 of link's backlog, [`planning/backlog.md`](../blob/main/planning/backlog.md). Start it with `/planning-init <this issue>`: one phase per batch, one PR. `/gh-pr-merge` ticks the move on merge. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 55, and places it nowhere in the backlog file.

**Waits on:** no other move.

## Batch 75: The published files read at their new address

**Why here:** one address in five places; its one line in `R/lnk_log.R` merges before move 17's pre-run gate or after its runs

**Touches:** `R/lnk_bucket_get.R`, `R/lnk_bucket_log.R`, `R/lnk_log.R`, `man/lnk_bucket_get.Rd`, `man/lnk_bucket_log.Rd`, `data-raw/sync_bcfishpass_csvs.R`, `data-raw/sync_bcfishpass_csvs_verify.py`, `tests/testthat/test-lnk_bucket.R`, `RUNBOOK.md`

#720 (link's anonymous reads of the published bcfishpass files and of the flow manifest name the bucket's S3 address; the
same files are served at `https://fresh-bc.data.a11s.one/`). What the plan has to know:
(1) The address stands in five places, not the four #720 lists: the fifth is `PREFIX` in
`data-raw/sync_bcfishpass_csvs_verify.py`, through which the weekly sync's second job fetches the files again to check what
the first job handed it. Both move together. The two help pages are generated.
(2) On 2026-12-30 the flow manifest, `log.json` and one CSV gave the same ETag and version id at both addresses, and the
manifest and the CSV the same bytes. Two reads in a row of each came from the bucket, not a cache. That does not show that nothing is ever
cached: `log.json` and the CSV carry no `Cache-Control`. Before the sync moves, read the address's cache settings, or see a new
`log.json` there soon after a weekly dump: a cached old copy would record one week's bcfishpass commit beside another week's
file. `data-raw/snapshot_bcfp.sh` reads `log.json` through the same default, to decide whether to skip a load and to stamp it.
(3) #720's second box, read here: yes, two proof scripts compare `log_input.artifact_url`, where a run writes this address, between
two builds, the flow table's row included: `data-raw/logs/rearing_limits_690/proof.R`, which `RUNBOOK.md` §6b names, and
`data-raw/logs/elk_review_700/proof.R`. A copy of either, run on a build from before the change and one from after, fails on the
address though both read the same load. The two scripts are dated records and stay as they are; `RUNBOOK.md`, where it names the first,
gains a sentence: a later copy reads the two addresses as one. The package compares the address nowhere: `.lnk_export_inputs()`
reads that column only for the dams, PSCIS, the observations and the modelled crossings.
`tests/testthat/test-lnk_preflight_discharge.R` matches the path alone.
The flow table's comment, which wet's loader writes, names a manifest address too, and that one is compared
(`.lnk_discharge_wet_load_id()`). This batch does not change it; a move to the new address in wet would make one load read as two.
(4) `R/lnk_log.R` is mapped `any` in `data-raw/pretest_inputs.csv`, so a change to it voids the pre-run gate's record. It merges before move
17's gate or after its runs; if the gate has run by then, that one line is held back as an issue of its own, naming move 55, with (3)'s sentence, and the rest goes ahead (the two bucket
files are mapped `none`, and the gate does not watch the sync scripts).
No test holds the default address today: every call in `tests/testthat/test-lnk_bucket.R` passes its own. The `s3://` paths stay.
Gate: none. Closes when #720's three boxes are met, with the fifth place done too; what (4) holds back is met by the issue filed for it.
Members: #720.

| issue | title |
|---|---|
| #720 | Read the published fresh-bc files at their new address, fresh-bc.data.a11s.one |

## Batch 76: Two tests that depend on the machine they run on

**Why here:** both are test-only fixes to a result that changes with the machine or the database, and batch 75 needs the same full suite run

**Touches:** `tests/testthat/test-study_area_legs.R`, `tests/testthat/test-lnk_barriers_unify.R`

#707 (`test-study_area_legs.R` runs the driver over stubs and orders its events by clock time, so a busy machine fails it).
One of its tests failed the same way in two of seven runs under load in October, so this is a recurrence. The order comes from
the stubs instead: a long leg waits, up to a deadline under `run_legs()`'s 60 s limit, for what the early host leaves. In the first
test that is the host's line in `burn_times`. In the other two the early host is refused and never burned, so it is that host's row in
`T0_kept_hosts.tsv`, not the file alone, whose header is written first. #707 names four lines in three tests; the plan reads the file's other tests for an order that rests on sleeps too. The proof is the file passing while the
machine is loaded, and still failing on a broken copy of the library (`LNK_TEST_LEGS_LIB`).
#715 (the test of `.lnk_sql_locate()`'s fallback skips once a database's `FWA_LocateAlong()` returns a point in the gap between
two segments). Of its two ways, the stand-in is the one open now: the fallback can go only once every database link runs on has
that fix, and the one read on 2026-12-30 does not. Tried there in a transaction rolled back: a function of the same name that
returns no row, in a schema put first on the search path, is the one the SQL calls, and the fallback gives the gap the point it
gives today. The schema takes its name from `local_test_schema()`. Test the fallback only at the gap measures: it takes the segment with
the nearest end, so in the middle of a segment it can be far off (168 m at measure 1500 of the test's line), where the real function
always answers.
Gate: none. Closes when each issue's own proposal is met: #707's order comes from the stubs, with a
deadline so the test can fail and cannot hang, and #715's fallback is tested
whatever the database's version. No file the package runs changes.
Members: #707, #715.

| issue | title |
|---|---|
| #707 | test-study_area_legs.R orders events by clock time, and fails on a busy machine |
| #715 | The segment-gap fallback in .lnk_sql_locate() goes untested once fwapg returns those points |

## Batch 77: Two lines of documentation

**Why here:** a sentence or two each, too small for a move of their own

**Touches:** `RUNBOOK.md`, `CLAUDE.md`

#718 (`RUNBOOK.md` §6d, "Not yet": public read is to be granted on `habitat/fwa/v1/`, not `habitat/`, which would take in the
review sets the paragraph above keeps out). The new sentence also says that the two tuned configs in that prefix,
`default_tuned_parent` and `default_tuned_review`, need a decision before the grant. Both were there on 2026-12-30.
#719 (one line: when link's `gq` tag in `Remotes:` moves, open the matching change in fresh, whose test of link's suite installs
both packages at once and takes one tag). `CLAUDE.md` has no working rule on `Remotes:` to put it beside, only dated sections and
the shared conventions, which are generated, so it goes under "Working Conventions".
Gate: none. Closes when the paragraph names `habitat/fwa/v1/` and says the two tuned configs need a decision first, and the `gq`
line is in.
Members: #718, #719.

| issue | title |
|---|---|
| #718 | RUNBOOK: public read on the habitat export should name habitat/fwa/v1/, not habitat/ |
| #719 | Say that fresh's gq tag follows link's |


## Read at planning (2026-12-30)

**Batch 75.**

- The address stands in the five places the issue names, plus the two generated help pages. No test holds the default.
- The new address's cache settings turn caching off for every path. Six reads in a row (`log.json`, one CSV) each came from the bucket. `log.json`, one CSV and the flow manifest gave the same ETag and version id at both addresses, `log.json` and the manifest the same bytes through Python's `urllib`, and `log.json` and the CSV the same through `lnk_bucket_get()`.
- A missing key answers 403 at both addresses, and a listing is refused.
- Nothing in `R/`, the drivers or the tests compares the logged manifest address. `.lnk_input_primitives_run()` joins `provenance.source_artifact` on table and URL, and nothing records an artifact row for the wet table (its row is not in `.lnk_input_primitives()`).

**Batch 76, #707.** Beyond the issue's four lines, three tests rest on sleeps: legs ending during a copy (can pass without exercising the double return), the overlapping bucket (can pass on a library with no deferral), and the driver killed mid-copy (the kill at 2 s must land during the copy). The state record's rows follow `HOST_ARR`, so their order does not depend on timing. `hosts_kept_report()` writes the header, then one row per host, then prints "Recorded in".

**Batch 76, #715.** The local database still has the gap (`FWA_LocateAlong(360611439, 1153.64)` returns no row). The function is `whse_basemapping.fwa_locatealong(blue_line_key integer, downstream_route_measure double precision)`, returning `TABLE(geom geometry)`, and the search path is `public, whse_basemapping, usgs, hydrosheds`; the stand-in matches that signature and keeps the rest of the path.

**Batch 77.** No accepted-skip reason in `data-raw/source_tests_run.R` names the gap, so removing that skip needs no change there.

## Phase 1, as built (2026-12-30 Vancouver)

- **Move 17 (#502), read before the `R/lnk_log.R` line:** claimed, its branch holds only the parked baseline, five decisions open and unanswered, no box ticked, no gate run since. Its plan expects #720's line to merge before its runs or be held to the end. The line is edited, not held.
- **Members re-check, batch 75:** `FREE #720`.
- **The verify script's `fetch()`** returns the same bytes as the S3 address for `log.json` and all 14 copies (15 keys, 0 differ).
- **`data-raw/sync_bcfishpass_csvs.R --dry-run`:** every copy clean, no drift, tree unchanged.
- **The sync-script test** fails when either script's prefix is put back to the S3 address, each on its own expectation.
- **The only logged address that comes from a link default** is the manifest on wet's flow-table row (`.lnk_input_primitives_run()`), which the RUNBOOK sentence names.

## Phase 2, #707, as built

- **Members re-check, batch 76:** `FREE #707`, `FREE #715`.
- **Reproduced first** on the unchanged file with a 6 s delay in the stubbed consolidate: lines 147, 148, 243 and 292 failed (the issue's four).
- **After:** 85 expectations pass in about 30 s; also with the same delay (about 3 min), and with twice as many busy loops running as the machine has cores.
- **Each broken copy of `study_area_legs.sh`, zero skips:**

  | broken copy | failed on |
  |---|---|
  | consolidates only after every leg | a host that ends early: a's burn before the dispatcher's and b's `leg_end` |
  | a returned pid kept pending (its test alone) | legs ending during a copy: exit status (the 60 s timeout) |
  | no deferral | overlapping bucket: the message and the start order; deferred host: the start order |
  | `ended` dropped from both `burn_cyphers` calls | burn mid-run: the kept report's workspace |
  | a leg marked done when it ends | deferred host: the kept report's workspace |
  | no `CONSOLIDATING` mark | driver killed: `groups_measured` and the message |

## Phase 2, #715, as built

- The gap test no longer skips; a second test puts a stand-in `fwa_locatealong()` first on the search path, in a transaction rolled back.
- The stand-in test fails with the fallback arm removed (with the older test's gap expectations, since this database has the gap) and with the search path not set (the stand-in check). Both pass as written, and no schema is left.
- `test-schema_names.R` rejected the new name until `CREATE FUNCTION` was a verb, as the plan review said it would.

## Phase 3, as built

- **Members re-check, batch 77:** `FREE #718`, `FREE #719`.
- **The manifest at `habitat/fwa/v1/`** lists `default`, `default_tuned_parent` and `default_tuned_review`.
- **Anonymous reads:** the new address and the S3 address both answer 403 for the export's manifest, the review set's receipt and the review tiles' `keys.json`, and 200 for `bcfishpass/log.json`. The new address serves nothing the old one refused, on these four keys.
- **#719's claim** is what fresh's `link-tests.yaml` says of itself: pak takes one reference per `Remotes:` package.

## Validation

- **Full suite** (`data-raw/source_tests_run.R`, this checkout installed into a scratch library, at `013e3a5d`): 2011 tests, 0 failed, 0 errors, 5 skipped. The script exits non-zero here on two skip reasons it does not list, both this machine's: `test-pretest.R` asks for a `.git` directory and this checkout is a linked worktree, and `test-lnk_fwapg_gate.R` reads the local database's fwapg migration. The branch changes neither file. The pull request's `source-tests` job is the run that counts.
- **Lint** on the changed R files: no lint the base did not have (122 against 129). One entry reads as added, the object-name lint on the `S3_PREFIX` line whose value changed.
- **After round 1:** the overlapping-bucket test's dispatcher leg waits a further second, so a library that announces the deferral and copies at once still fails it (proved on that broken copy). The first rewrite had lost that.
