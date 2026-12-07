# Findings — Habitat map tiles: default against the tuned config on BULK and MORR, with a diff layer (#593)

## Issue context

## Problem

The habitat tiles trial (#566) published one layer for BULK and MORR: `default`, from a 2026-11-03 build (link 0.78.2). The owner wants to see on the map what changes when the thresholds tuned against fish observations are used instead (owner, 2026-12-06): "We want layers of default vs tuned so we can see what changes. Either toggle or symbology that shows the diffs."

A browser map cannot join two tile sources segment by segment, so showing the change through symbology alone is hard. A layer that already carries the change per segment makes it one style rule.

## Decisions (owner, 2026-12-06, at the plan gate)

- **"Tuned" is `default_tuned`:** knowledge's tuned thresholds (BT, CH, CO, GR, ST), with stream size read from mean annual discharge (wet's, main stems filled). Not `default_mad`, which keeps `default`'s thresholds and only changes the size model.
- **`default` is rebuilt too**, at the same commit as `default_tuned`, and its tiles in the trial prefix are replaced. A diff against the 0.78.2 build would mix 32 releases of code changes (0.78.2 to 0.106.0) (access rules, the record rule, lifts) with the config change. On builds at one commit (0.105.0) the two configs cut BULK and MORR into the same 71,399 segments (same `cut-full-top-5 acc-v9` tokens), so a join on `(blue_line_key, downstream_route_measure)` is exact.
- **A diff layer is built:** a third PMTiles file in the trial prefix, one feature per segment, giving per species whether spawning and rearing were gained (+1), lost (-1) or unchanged (0) going from `default` to `default_tuned`, built from both configs' published parts. It is a new published file with its own contract and key, not a change to tiles contract v1.

## Proposed

- [ ] Build BULK and MORR under `default` and `default_tuned` at one clean commit of `main`, each into a persist schema of its own (with the groups each one's barrier walk reads), not into the province schema `fresh_default`.
- [ ] Export both configs into a root seeded from the trial prefix, build both configs' tiles, and PUBLISH to `s3://fresh-bc/habitat-trial/fwa/v1`.
- [ ] The diff layer: its contract, its builder (from the two configs' parts in a catalog, as `lnk_tiles_build()` reads one config's), a manifest entry naming its sources, and PUBLISH carrying it (put, version, never deleted as stale while listed).
- [ ] Read back as #566 did: each tiles file at z14 against its database rows (the diff file against the two schemas' flags), and each downloaded file's md5 against the manifest.
- [ ] Say which grayling values the `default_tuned` build used: backlog move 33 (#583) is changing grayling's thresholds.

## Owed after merge

- Tell the Wedzin Kwa webmap (the infrastructure repository) the three keys and what each layer is.
- When the owner ends the trial, delete every object version under `habitat-trial/` (no noncurrent-expiry rule covers it).

## Not in scope

The province publish (#577); any change to tiles contract v1; changing what `default` or `default_tuned` read.


## Errors Encountered

| Error | Resolution |
|-------|------------|
| `barriers_seed.R` from `zz480_default` refused: line-rule groups' builds not `default` as now (config_hash moved after 0.105.0) | model the 8 under `default` in this run; seed `default_tuned` from `zz593_default` |
