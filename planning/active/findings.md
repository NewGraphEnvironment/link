# Findings — Backlog move 35: The publish test's flake, and research/species_presence.md under the limit (#585)

## Issue context

**If we do it:** a red publish test means the publish refusal broke, not the stub storage, and `research/species_presence.md` is a current statement under the research check's limits before kokanee's return adds to it. **If we never do:** a comparison run can show one failure that belongs to neither side, and the research file is flagged on every pass.

Backlog move 35 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 35.

### Batch 45: The publish test's flake

**Why here:** cheap, and a test that guards PUBLISH should fail only when PUBLISH does.
**Touches:** `tests/testthat/test-lnk_publish.R`, `tests/testthat/fixtures/publish_488/aws`
**Decided at the gate:** nothing to decide. Run the file in a loop with the stub's log kept and find whether the failing run's first publish reached the stub; a cause in the publish driver is a defect, said so before it is fixed.

| issue | title |
|---|---|
| #575 | test-lnk_publish.R: 'refuses to fill a published tiles key' flaked once against the stub S3 |

### Batch 46: `research/species_presence.md` under the limit

**Why here:** one research check; before move 29 adds kokanee's story to the file, so move 29 waits on this move.
**Touches:** `research/species_presence.md`, `research/README.md`, `data-raw/wsg_species_presence_map.R`, `data-raw/logs/presence_range_515/README.md`, and the repo's CLAUDE.md status blocks
**Decided at the gate:** nothing to decide. Revise each finding in place and delete what a later one superseded; `data-raw/wsg_species_presence_map.R`, `data-raw/logs/presence_range_515/README.md` and the CLAUDE.md status blocks cite its sections by heading, so each citation follows its heading.

| issue | title |
|---|---|
| #582 | Consolidate `research/species_presence.md` |

## Exploration (2026-12-05, at `ea11aec8`)

### Batch 45

- #575: on 2026-12-03 at `143ab167`, the first publish of "PUBLISH refuses to fill a published tiles key under another contract" exited 1 once (4 expectations failed), then passed 105 of 105 over three reruns. Cause unknown; the issue suggests a stub start-up race or a port or temp-path collision.
- The test (`tests/testthat/test-lnk_publish.R` lines 401-416) asserts `expect_equal(run_publish(root)$status, 0L)` with no `info`, so the failing run's output was discarded. The tiles test at line 345 already passes `info = r$out`.
- `run_publish()` (lines 216-225) runs `data-raw/habitat_publish.R` in a child `Rscript` with `LNK_PUBLISH_JOBS = "2"`; `.lnk_publish_run()` (`R/lnk_publish.R` lines 148-165) starts a `parallel::makePSOCKcluster(n)` for any `jobs > 1`. A PSOCK cluster listens on a random port; under other R work (the flake came during a fresh-against-fresh comparison run) a port or start-up race is a candidate, untested.
- `stub_aws()` (lines 87-98) keeps the bucket in a `withr::local_tempdir()` with `bin/aws` (a Python stub, `fixtures/publish_488/aws`) on `PATH`; the stub logs each call to `log.jsonl` under a lock.
- `R/lnk_publish.R` maps `none` in `data-raw/pretest_inputs.csv` (row 99); tests and `research/` are outside `PRETEST_LINK_PATHS`, so neither batch voids a pre-run gate record unless a fix lands elsewhere in `R/`.

### Batch 46

- `research_check.sh research/species_presence.md`: `words=3093 sections=0 verified=2026-11-29 FLAG words`.
- Sections: What a presence cell decides; The rule; What it found; What the check does not count; Measures before a record counts; The first review (2026-11-01); The second review (2026-11-23); The six cells left to the literature (2026-11-29); The tracker; Lifts are a separate threshold.
- Heading citations outside the archive: `CLAUDE.md` line 127 ("The six cells left to the literature"), 493 ("The first review"), 517 ("Measures before a record counts"); `data-raw/wsg_species_presence_map.R` line 19 ("The first review"); `data-raw/logs/presence_range_515/README.md` line 7 ("The six cells left to the literature"). File-only citations: `RUNBOOK.md` line 846, `NEWS.md` line 80, `research/README.md` line 50.
- Superseded statements spotted: the first review's DV VICT removal (reversed by the second review); "TURN ST waits for the Mackenzie literature" (TURN ST `keep`, #515); "held, CT in CLRH and DUNC" (`keep`, #515); "deferred, the kokanee and rainbow cells" (rainbow decided by the second review); "eight BT cells resting on DV records and two CT cells waited" (second review); the Measures section's "Not yet done", in part (#515 read the generalized ranges layer).
- **Not superseded (corrected after the Plan review, `review-plan.md` B1):** "Okanagan and Similkameen steelhead and the four Yukon cells wait for the literature" still holds. OKAN ST, SIML ST, ATLL CH, KUSR CH, TESR CM, TUTR ST are `keep`, #402, 2026-11-01, their stories "left unmarked until the literature review; it may add this cell"; the Mackenzie salmon stories say the same. #515 settled only RB in CRYL, UFRT, TUTR, ST in TURN, and CT in CLRH and DUNC.
- Tracker decision counts at `ea11aec8`: `add` 121 (#402); `keep` 80 (#402) + 6 (#515); `remove` 9 (#402) + 2 (#497); `pending` 138 (#516). The current flag count is a check-run measurement: `data-raw/logs/presence_check_542/stamp.txt` (2026-12-04), 223 flagged.

### Batch 45, after the Plan review

- "4 expectations failed" means the first publish exited non-zero and the second then passed: the refusal the test asserts needs a live manifest (`R/lnk_tiles_build.R` 535-551, `data-raw/habitat_publish.R` 190-199). So the first publish failed at or before its manifest put, transiently.
- The three pre-pool aws calls run in-process (`R/lnk_publish.R` 153-154; `habitat_publish.R` 175, 190, 219); the pool starts only at the puts (272). The PSOCK master port is `11000 + 1000 * ((runif + time/300) %% 1)` unless `R_PARALLEL_PORT` is set (`parallel:::initDefaultClusterOptions`, probed).
- Nine asserted publish statuses lack their output: lines 258, 386, 405, 430 and 278, 290, 394, 413, 437 (probed by grep).

## Errors Encountered

| Error | Resolution |
|-------|------------|
