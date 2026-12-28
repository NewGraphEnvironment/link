# Task: default_tuned leaves the Bulkley and Morice main stems out of chinook, coho and steelhead rearing: flow ceilings no fish record set (#690)

`default_tuned` and `default_tuned_parent` stop chinook, coho and steelhead rearing at an upper mean annual discharge (100, 40 and 60 m³/s) that no fish record set, so the review map shows no rearing for them on the Bulkley River, and none for coho and steelhead on the lower Morice. The limits come from `default`'s table; the published rules carry none.

The owner decided on 2026-12-28 (the issue's "Decisions"): clear `rear_mad_max` for the three species in the tuned configs, rebuild, export and regrade MORR, BULK, PINE and SETN, then make the review set and its tiles again.

## Decided at the gate

No plan gate in this pane: parked for the coordinator's plan gate. The owner's decisions are in the issue; these are mechanisms, decided while planning on 2026-12-28, with the measurements in `findings.md`.

- **Cleared means 9999,** the open value the other species' `*_mad_max` cells hold, and above any river here. fresh would read an empty cell as open too; 9999 keeps one form in the table.
- **The fill script writes it, from a named list.** `data-raw/thresholds_knowledge_fill.R` gains `open_cells`, three cells each with its reason, beside `keep_cells`. A hand edit would be undone by the next fill.
- **Only `default_tuned`'s table changes.** `default_tuned_parent` and `default_tuned_xing` inherit it. `default`, `default_mad`, the minimal bundles and `bcfishpass` keep their limits, and so does westslope cutthroat everywhere.
- **Rebuild the four groups, not the 49 of the last chain.** The limit is read at classify, after segments, access and barriers are settled, so the other 45 groups' barrier rows in `fresh_default_tuned` still hold. Three runs of four groups, about 2 hours, against about 5.5. `default_tuned` has to be one of them: the parent table is refused when its two networks were built from different code or config, and this changes `default_tuned`'s config.
- **Same inputs as the build it replaces,** so a difference is the limit's. No primitive is reloaded and wet's table stays its 2026-10-24 load, which the grades also require.
- **PINE is the control.** None of the three species is modelled there, so nothing in it may move.
- **The grades are made in the knowledge repository by its own script,** from a branch there with its own pull request for the page that says what link draws.
- **Phases 1 to 4 do not wait on #694. Phase 5 does:** the review set is published only after #694 merges.

Every R command runs with `R_LIBS` naming a library that holds link's pinned fresh (0.62.0). Its path is in the machine's own notes and stays out of committed files and logs.

## Phase 1: Clear the limits

Changed by the review: an existing test that breaks is named, and how to build the rules without rewriting them.

- [x] Tests first. `test-thresholds_knowledge_fill.R`: the three cells read 9999, WCT's stays 40, the changed-cell list gains the three, an `open_cells` entry whose base is already open refuses as stale, and one a fitted row also fills refuses. `run_fill()` gains a base argument for the stale case, and "rows that are not fitted leave default's value", which compares CO's whole row with `default`'s, leaves out that one cell. `test-lnk_config.R`: the expected differences from `default` gain `CH,rear_mad_max,100,9999`, `CO,rear_mad_max,40,9999` and `ST,rear_mad_max,60,9999`; `default_tuned_parent` and `default_tuned_xing` read the same table; `default` and `default_mad` keep 100, 40 and 60
- [x] `open_cells` in `data-raw/thresholds_knowledge_fill.R`, then run it. Only the three cells of `default_tuned/parameters_habitat_thresholds.csv` change
- [x] Build the rules to a temporary file with `lnk_rules_build()` and compare: `rules.yaml`'s body must not move, so it is not rewritten. Do not run `data-raw/build_rules.R`, which rewrites four rules files in place
- [x] `default_tuned/config.yaml`: the description, the provenance source, `synced`, and both checksums by hand
- [x] `default_tuned/README.md`: its "MAD maxima" sentence, and what opens them; the comment above the `test-lnk_config.R` list, which says only fitted cells differ
- [x] No output token moves (`test-lnk_vocabulary.R` holds that); `config_hash` moves for `default_tuned`, `default_tuned_parent` and `default_tuned_xing` only. Record the hashes of every bundle before and after
- [x] `data-raw/logs/rearing_limits_690/`: `run.sh`, `proof.R`, `publish.sh`, `check_export.R`, adapted from `data-raw/logs/tuned_parent_540/` (Phases 2 and 3 say how). All of those name `zz540_minimal`, which is gone: read `zz690_kept`
- [x] `devtools::test()` file by file in parallel, lintr on the changed files, then `/code-check branch`. This comes before any build, because every build, grade and receipt records the commit it was made from

## Phase 2: Rebuild the four groups, and measure

Changed by the review: `init` comes first, `keep` checks another schema, the comparison is by position, and each proof has a folder of its own.

- [x] Before anything: `fresh_default_tuned` and `fresh_default_tuned_parent` still exist with their 2026-12-25 and 2026-12-26 builds; wet's table comment still reads built 2026-10-24; free disk is at least 100 GB; no other session is building these groups; the input check passes. If the input check refuses on age alone, run with `--preflight-note` naming this comparison, never a reload
- [x] `run.sh before`: copy the four groups' `streams`, `streams_access`, every `streams_habitat_<sp>`, `streams_mapping_code`, `barriers`, `barrier_overrides` and `log` from both schemas into `zz690_before`, and `streams_parent` from `fresh_default_tuned`, the only one that has it. Check the counts
- [x] `run.sh init minimal tuned keep parents parent`, from a clean detached worktree at the Phase 1 commit, detached from the session, one run at a time (two builds of a group share a working schema):
  - `init`: as #540's. `fresh_default_minimal_mad` does not exist, and the driver records `--pretest-note` in a run's schema before it creates one, so without this the first run stops
  - `minimal`: `default_minimal_mad`, the four, exact list, with the written reason for its downstream check (about 36 min)
  - `tuned`: `default_tuned`, the four, exact list, into the schema that holds the other 45, `--keep-working` (about 40 min)
  - `keep`: copy the four working `streams` tables, which alone hold the discharge used, to `zz690_kept`, checked against `fresh_default_tuned.streams` (#540's step checks the minimal schema)
  - `parents`: `streams_parent` for the four, then `--verify`
  - `parent`: `default_tuned_parent`, the four, exact list, into the schema that holds the seeded barriers (about 38 min)
- [x] `study_area_verify.sql` passes for each run, given `-v schema=`, `-v run_uid=` and `-v expected_n=4` (it reads `fresh` otherwise), and no downstream check of `tuned` or `parent` was overridden
- [x] `proof.R`, old build against new, for `default_tuned` and for `default_tuned_parent`, the two run at the same time, each in about a minute and each writing to its own subfolder. Rows are matched by stream and measures, never by a segment or run id, which each build numbers afresh. It stops on:
  - any segment, gradient, access or barrier that differs, or any parent row whose `gradient_minimal`, `length_minimal`, `overlap_m` or `straddle_m` does
  - any habitat flag that differs for a species other than chinook, coho and steelhead, or in PINE at all; any spawning flag that differs
  - any rearing lost, printing the segments and their cluster. It could happen without a fault: a tributary cluster that joins a main-stem piece is then tested from a lower point. The review simulated it on these groups and found none. If one appears, explain it before going on
  - a gain that is neither on a segment above the old limit nor in a cluster, within the 10 km connectivity reach, that holds one
- [x] It writes km before and after per species and group, km gained per named river with its range of discharge, and km above the old limit still not drawn, with why. Expected from the estimate: Bulkley about 165 km for all three; Morice about 90 for coho and steelhead; and in Seton the Fraser about 65 for all three and the Bridge 25 to 43
- [x] Show the proof can fail: three altered copies (one gain moved to a small stream far from any, one rearing segment lost, one PINE flag flipped) each fail their own check

## Phase 3: Export

- [x] `publish.sh seed build check`: copy the live export, export the four groups of `default_tuned_parent` into it, then compare the parts with the database both ways and every other config's entries with the live manifest
- [x] `publish.sh publish`, refused if the live manifest moved since the copy, then `readback`. The owner's decision covers it. If the harness refuses the upload, report it, hand over the one command and stop there: Phase 4's `STAGE=export` reads the published parts. Do not go round it
- [x] Go straight on to Phase 4: until the grades follow, `lnk_review_build()` refuses the pair, by design

## Phase 4: Grade the new build

Changed by the review: the grading script is given a view of the new run alone, and the last set is kept to compare with.

- [x] Make `zz690_grade`, a schema of views on `fresh_default_tuned_parent`: `log` and `log_recompute` filtered to the new run, and `streams`, `streams_access`, each `streams_habitat_<sp>` and the two logged-parameter tables (`log_parameters_habitat_thresholds`, `log_dimensions`) as they are. The schema keeps the last run's log rows, and the script refuses a group logged twice or a second run. Delete no log row, and do not drop and seed the schema again: the seed refuses groups built under the old config. Where something will not read a view, make that one a table copy
- [x] In a checkout of the knowledge repository that holds the published curves and grade tables: first copy `data/publish/` aside, since a run empties it. Then a new branch from its main. The checkout holds two untracked logs that main now tracks: compare them with main's and remove them only if they are the same bytes
- [x] There: `STAGE=known` with no `SCHEMA` set (it reads the same variable and wants its own default), then `SCHEMA=zz690_grade` on `scripts/0326-review-grade.R` with `LINK_REPO` naming a link checkout that holds the build's commit, then `STAGE=published` and `STAGE=export`
- [x] The key table now reads `published` for chinook, coho and steelhead rearing, with no difference in words, and the other eleven keys read as before. The grades themselves should not move: they come from size, slope and distance, none of which changed. Compare them with the last set row for row and say so
- [x] `PUBLISH=TRUE`, with the same `SCHEMA`, then `STAGE=readback`
- [x] There, in its own pull request: the two logs, and `research/review_grades.md` (the run, the km link draws, and the table of what link draws of each rule). The merge stays with the owner

## Phase 5: The review set and its tiles, after #694 merges

Changed by the review: the set's proof needs one check moved, and the last set is fetched before it is replaced.

- [x] Wait for #694's merge. If it has not merged when Phase 4 ends, push, write in `progress.md` that this phase waits on it, and stop there
- [x] Merge main in. Add the sentence the owner asked for beside the limits the map shows, in `inst/extdata/review_tiles_v1.yaml`, and beside the limits in `review_segment_v1.yaml`'s header: rearing drawn on a large river is the whole channel line, the chinook records there are from river margins, and coho and steelhead have not been looked at there. Before writing the last clause, read whether the knowledge repository has since published its count of catches on large rivers; if it has, say what it found instead. `test-lnk_review_tiles.R` counts three limits in two places; both become four
- [x] `/code-check` that change and commit it, so the tree is clean, then build the review set into a directory outside the checkout and prove it with a copy of `data-raw/logs/review_segment_332/proof.R` in this issue's evidence folder, writing to a subfolder. One check there wants the km of #540's table and would fail on any new build: point it at Phase 2's km. Its row counts should hold
- [x] Download the published `segments.parquet` first, because publishing replaces it. Against it: the same 1,711,228 rows and 199,189 segments, `habitat_default` unchanged, `habitat_tuned` changed only for the three keys, by the km of Phase 2
- [x] Publish the review set; read back by sha256 and refused unsigned
- [x] Build, prove and publish the tiles with #694's own command and proof, and check that their receipt names this review set. That proof was not written when this was planned: read it for numbers of the old build

## Phase 6: Docs

- [x] `data-raw/logs/rearing_limits_690/README.md`: the question, the answer, the runs, km before and after, the rivers, the limits
- [x] `research/habitat_thresholds.md`: the three cells and why they are open. It is over the length the research check allows, so take out as much as goes in. `research/minimal_network.md`: the `default_tuned_parent` km that moved
- [x] RUNBOOK §6d and §7 where they describe the bundle or how to rebuild the review set: the four-group rebuild order, and that a threshold change needs no new downstream groups
- [x] CLAUDE.md status block
- [ ] PR body: `Bump: minor`, km before and after, and the rivers the issue did not name

## Owed at the end (reported, done after merge)

- [ ] Tell the knowledge repository's review-map umbrella the new run, that its three rows on flow limits no longer hold, and that the set and tiles are remade
- [ ] The pre-run gate before the next provincial run (`inst/extdata/` changed)
- [ ] The crossing-rule trial maps of `default_tuned` and `default_tuned_xing`, and the change tiles for BULK and MORR, still show the old limits; rebuild them only on the owner's word
- [ ] Drop `zz690_before`, `zz690_kept`, `zz690_grade`, the build worktree and the export copy, on the owner's word

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

- The limit is the only thing that changed: `proof.R`, with PINE as the control and three altered copies it fails on.
- The published export equals the database, and no other config's entry moved: `check_export.R`.
- The review set and tiles come from this build: their receipts name its run, and each file reads back as sent and is refused unsigned.
