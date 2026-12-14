## Outcome

link gains change tiles: `lnk_tiles_diff_build(from, to)` writes `tiles/diff/v1/<to>~<from>.pmtiles`, layer `habitat_change`. Per segment and species, `<sp>_spawning` and `<sp>_rearing` read +1, -1 or 0, with `n_gained` and `n_lost`. It has its own contract (`inst/extdata/tiles_habitat_diff_v1.yaml`, fingerprint pinned with its refusal causes) and a `tiles_diff[]` manifest list that export, catalog and PUBLISH carry. BULK and MORR were built under `default` and `default_tuned` at one commit into scratch schemas, exported with both configs' tiles and the change tiles, read back with no differences, and published (by the owner, past the dirty-build refusal) to the trial prefix. The review ran nine rounds. Rounds 1 to 4 found code defects, two of them inside earlier fixes. Their mechanism was one fact kept in two hand-written forms: positional vectors paired into SQL, a refusal list beside its check, a manifest step beside its copy. Rounds 5 to 9 found the same mechanism in the evidence prose: numbers copied by hand from logs and tables. That ended on an enumeration of about 150 claims against their sources.

## Measurement

71,399 segments (BULK 42,531, MORR 28,868) in each config, none differing; 13,715 changed under `default_tuned`. Rearing goes down for each species that rears (BT −2,537 km net, ST −1,954), and spawning goes up only for BT and CM. BUILD 3.0 min, PUBLISH 0.4 min, read back 0 cells differing. Wrong turns kept: the plan assumed the `default_tuned` run would model BULK and MORR alone, but closure mode models the closure, so the seed's targets are the closure. The `default` build was stamped dirty by its own run logs written into the worktree root. KISP, KLUM and LSKE first hit the 30 min statement bound in the near-river walk (#487's shape), then took 4.8 to 7.2 min re-run. Details: `findings.md`; the evidence README.

## Evidence

`data-raw/logs/tiles_tuned_593/` (its README indexes it).

## Owed

- Tell the Wedzin Kwa webmap (infrastructure repository; not edited here) the three keys
  and what each layer is.
- Drop `zz593_*` schemas, the build worktree and the scratch roots on the owner's word.
- When the trial ends, delete every object version under `habitat-trial/`.

Closed by: the pull request for branch 593-habitat-map-tiles-default-against-the-tu
