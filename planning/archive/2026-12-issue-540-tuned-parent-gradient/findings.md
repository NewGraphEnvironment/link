# Findings — Draw knowledge's tuned thresholds on the parent gradient (#540)

## Issue context

**If we do it:** a few target watershed groups have a link build that draws knowledge's tuned habitat definitions the way link draws habitat, on the full network read through the minimal network's slope, and its habitat export, so knowledge can grade on it and the habitat layers for review can be cut from it. **If we never do:** the tuned definitions are drawn nowhere on the network link draws until a province-wide build, and the review of them waits on every provincial run.

Member of NewGraphEnvironment/knowledge#301 (publish the tuned habitat definitions for review on a web map, then release when ready), whose review starts on a few target groups rather than the province.

## Problem

- `default_tuned` takes its thresholds from `knowledge/thresholds/v1` (#480, landed).
- `default_parent` (#463, 0.81.0) reads each full segment's slope from its minimal parent, the way knowledge tuned. It was proved on BULK, SETN, MORK and COTR, and its province-wide build is #490.
- No bundle draws the tuned thresholds on the parent gradient, and the parent-gradient guard refuses every group today: the persisted builds are at `acc-v5` while the bundles have moved on (#490, "Before this build").

## Proposed

- [ ] Decide at the gate how the tuned thresholds meet the parent gradient: a bundle that extends `default_parent` with `default_tuned`'s thresholds file, or a gradient setting on `default_tuned`. A naming decision, recorded in the vocabulary.
- [ ] For the target groups, MORR, BULK, PINE and SETN (chosen with knowledge on 2026-12-24), the full and minimal builds at one link commit, one fresh and one `acc`, their downstream groups, and `streams_parent`, as #463's guard requires.
- [ ] The build, its provenance verified, and its habitat export under its own config in `habitat/fwa/v1`.

#480 and #531, which this waited on, are closed (2026-12-22), and the target groups, MORR, BULK, PINE and SETN, were chosen with knowledge on 2026-12-24 (NewGraphEnvironment/knowledge#301, "Decided (2026-12-24)"): it waits on nothing outside link, and is built after move 51 of `planning/backlog.md` (#669), which changes the `acc` token its full and minimal builds must share. The province-wide version comes at knowledge#301's release, after #490.

## Decisions

- 2026-12-25: this build starts as soon as move 51 (#674) has merged. The province-wide runs (#502) keep waiting; the review map does not need them.

Relates to #463, #480, #490, #531, #332.

## Exploration, 2026-12-25

- **A new child bundle needs no new vocabulary token.** `extends: default_tuned` with parents from
  `default_minimal_mad` resolves to `cut-full-top-5 acc-v11 grad-parent-2 q-wet-fill`, all live (probed).
- **The parents must come from `default_minimal_mad`, not `default_minimal`.** The guard requires both
  networks to share the flow token, and `default_tuned` reads wet's filled discharge.
- **The parent table cannot be built for any group today.** `data-raw/streams_parent.R:88` accepts only
  `cut-min`, retired for `cut-min-2` at 0.93.0.
- **`data-raw/barriers_seed.R` would refuse the new bundle,** because its `gradient` key differs. Barrier
  rows never read segment gradient, so that key can be exempt.
- **Size:** the full network needs 49 groups (the four, 7 downstream, 38 the line rule adds). They took
  190 min at the last provincial run; the four alone took 25.
- **Two primitives are stale here** (fish observations, modelled crossings), so a run is refused until the
  snapshot is reloaded. The installed fresh (0.61.2) is below link's 0.62.0 floor.
- **#462's "near-river distance costs nothing" does not carry over.** It was measured with chinook's pair on
  1050/1150 lines only. `default_tuned` applies near-river pairs to more lines and species, so it is measured again.

## For the hand-off, the record and the PR, 2026-12-25

- **No vocabulary row is added.** "Recorded in the vocabulary" is met by the existing `grad-parent-2` row.
- **A build persists only its own bundle's near-river pairs,** and drops `mad_m3s` with its working schema, so another
  bundle's distances on that network cannot be computed later unless the run used `--keep-working`. `run.sh` keeps the
  minimal build's four working tables for this. For RUNBOOK §6b or `research/minimal_network.md`.
- **The export of `default_tuned_parent` cannot feed a one-group run:** the groups below the four are marked
  `not_exported`, and `lnk_downstream_load()` refuses. Say so in the hand-off.
- **`fresh_default_minimal_mad`'s four groups carry access, gated habitat and mapping codes that miss downstream
  barriers.** Only their cuts and slopes are to be read. Say so in the hand-off.
- **PUBLISH puts every segment part of every config in the manifest again, changed or not**
  (`data-raw/habitat_publish.R:311-316`): this publish re-uploads all 140 of `default`'s parts (1.04 GB) with the same
  bytes and new version ids. The plan said `default`'s files are not touched; their content is not, their versions are.
- **If the export's columns change, the scheduled provincial publish of `default` stops** until this config is exported
  again or removed.
- **The live root is newer than `CLAUDE.md` says:** exported 2026-12-25T16:11:50Z by link 0.115.3 (run
  `20261225_090537-5117538f`, 241 groups, `cut-full-top-5 acc-v10`), not the 2026-11-14 export. Correct it in Phase 6.
- **`data-raw/barriers_seed.R` has no test file.** The `gradient` exemption is proved by round 1's trace of every reader
  (`review-round1.md`) and by the seed run.
- **The driver's pre-flight needs fresh's recorded sha,** so fresh goes in with pak from its tag; `R CMD INSTALL` from a
  checkout records none.
- **Tests:** the 55 test files that use no database take about 4 min on six workers (3,698 pass, 0 fail). The live files
  ran after it on three workers, files sharing a schema on one (12 min): 4,899 pass, 5 skip, one stale test, below. Lints on the changed files: none new against `origin/main`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Live test "guard fails loud and names the dams" failed after the 2026-12-25 reload | CABD renamed Site C to The John Horgan Dam (`957546a9-…`, still a barrier, code 1); the test matches the id now. No package code keys on the name |
| The `seed` step sat 31 min on its first export query (BBAR, BT) with nothing written; rerun with `enable_nestloop=off`, it hit a 10 min bound on ZYMO, BT | `.lnk_export_rows()` joins `.lnk_discharge_sql(fill = TRUE)` inline, and the planner can run it once per segment, each time scanning the national wet table for the group's coverage. Two causes: `streams`' statistics predated the 49th group, so ZYMO read as 1 segment (23,859 held); and with fresh statistics CHWK, LKEL, LPCE, MFRA and TWAC (31 of 193 queries) still plan that way. `enable_nestloop=off` was the wrong setting: slow in every group, and it cannot stop a lookup the planner has no other path for. I had passed it on a plan check that looked for a hash join anywhere, not for the per-segment lookup. Fixed: `ANALYZE` the source schema, then `random_page_cost=4`: 27 of 27 groups in 1.1 to 2.2 s, rows digest equal under both settings in the 26 that finished in both. `R/` is frozen, so the fix there is owed: read the discharge into a temp table first, as `.lnk_discharge_join()` does |
