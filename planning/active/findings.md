# Findings — Backlog sweep 2026-12-04 (#579)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## Frozen set

#2
#20
#21
#52
#83
#115
#130
#132
#133
#169
#201
#203
#213
#224
#270
#322
#332
#342
#343
#346
#366
#377
#387
#389
#390
#410
#411
#418
#466
#480
#487
#490
#491
#500
#502
#510
#516
#537
#540
#553
#566
#573
#575
#577
#579
#580

## Read on 2026-12-04 (steps 0 to 4)

- `origin/main` at b424bbdf (link 0.105.0); 46 open issues, the same at the re-list; 5 unplaced (#580, #579, #577, #575, #573).
- Research check: `species_presence.md` FLAG words (3,093 prose words; `wc -w` reads 3,867, counting tables); the 2026-05-11 parity record FLAG sections (historical, left as every pass since move 24 has).
- fresh's range-rule issue and its backlog move both closed 2026-12-03 with fresh v0.59.0 (overlay `range_mode`; exported `frs_habitat_connect(known =)`, which also closes the classify trigger #132 waited on). v0.60.0 (2026-12-04) adds a unique key on the tables fresh writes. v0.60.1 (2026-12-04 17:33 UTC) adds a fresh test pinning the four internals link calls (found by code-check round 1; the pass first called v0.60.0 the latest). link pins v0.58.0.
- fresh's configurable-column-name issue (#133's blocker) is still open; fresh's id_segment-at-assignment move (half of #203) is still open; fwapg's downstream-walk decision (#366's blocker) is still open.
- The knowledge repository's grayling baseline issue closed 2026-12-04; its FISS-workbook read for grayling and its baselines-steering issue are open.
- `default_tuned` carries its own whole `parameters_habitat_thresholds.csv`; `default_minimal` and `default_parent` carry none, so they inherit `default`'s. No test or R file pins GR's 0.0349.
- The stub S3 for #575's test is the Python script `tests/testthat/fixtures/publish_488/aws`, which `stub_aws()` in `tests/testthat/test-lnk_publish.R` copies into place.
- #566 carries an in-flight claim on its own branch (2026-12-04).
- The draft file lives at `<git dir>/backlog_draft.md` on the planning host only; the plan's "What the file gains" is the record a build on any host writes from.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The pass called fresh v0.60.0 the latest and said `config_hash` moved for three bundles (code-check round 1) | v0.60.1 shipped 2026-12-04 17:33 UTC; `.lnk_config_files()` hashes every `config.yaml` on the extends chain, so all four move |
| The round-1 fix described move 12 as in flight; it had merged 35 s earlier (code-check round 2) | `git merge origin/main`, conflict in the Moves table resolved to main's ticked row 12; the in-flight sentences dropped; #343, #322, #389 placed as singles |

## Found at the park's capture (2026-12-04, after the review)

- Move 12 (#480) has been in flight since 2026-12-04 00:54 UTC on branch `480-backlog-move-12-thresholds-from-knowledg` (on origin, no PR yet), so it is not free. The review's proposal that move 12 wait on move 33 was dropped: the PARS vignette's table prints "the values in force for this run", its cached run, which move 12's batch 19 rebuilds, so batch 43 does not touch the vignette. *Corrected 2026-12-05 by code-check round 1:* they do share files: move 12's branch on origin also edits `README.md`, `RUNBOOK.md`, `tests/testthat/test-lnk_config.R` and `research/habitat_discharge.md`, which its backlog Touches lines do not list, so `lanes` printed them free. The owner kept move 33 free; batches 43 and 44 name the files. The resume block's diff list still names the vignette; a change there needs nothing from this plan.
