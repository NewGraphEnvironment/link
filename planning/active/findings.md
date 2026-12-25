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

## Errors Encountered

| Error | Resolution |
|-------|------------|
