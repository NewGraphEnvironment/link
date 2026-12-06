## Outcome

Backlog move 33 (#583) landed batch 43, #580 and #588 (folded in by the backlog sweep and by
the owner's gate answer). `default`'s GR `rear_gradient_max` 0.0349 → 0.0549 and
`spawn_channel_width_min` 4 → 3, and its CH `rear_mad_min` 0.28 → 0.5, all from the knowledge
repository's baselines register at `cd0208c4`; GR `spawn_mad_min` 0.2 kept as a placeholder.
`default_tuned` re-filled (only GR's spawning width moved there). No output token moves;
`config_hash` moves for the five `default`-family bundles. The owner's gate answer for #588 read
"spawning MAD floor" where #588 moves rearing; asked at the resume, the owner chose rearing.
The register's rows got their own research file, `research/habitat_baselines.md`, because
`research/habitat_thresholds.md` stood at the research check's 3,000-word limit. The review ran
eight rounds: rounds 1 to 3 each found a stale or over-wide copy of a changed fact (the
mechanism: old values found line by line, so split literals and number-free derived claims
such as "width-converted" or "one stream size two ways" slipped through); round 4 found a
defect inside round 3's fix; round 5 enumerated all 103 statements the branch added.

## Measurement

One base build on m4 (PARS and TESR's Yukon closure, 61.4 min) with `default_before` and
`default_mad_before` carrying main's thresholds as bundle variants, so each model has its own
before and after on one segmentation. Under `cw` only GR moves: rearing +934.5 km (694.0 in the
new gradient band), spawning +276.3 km (all in [3, 4)). Under `mad` GR rearing +712.6 km, GR
spawning unchanged, CH rearing −217.1 km (215.0 of the losses in [0.28, 0.5)). PARS reproduced
#480's build to the kilometre. In sample, the GR rearing the move adds holds 3 grayling
locations where 21.8 were expected (size-adjusted 0.14), the spawning 1 where 22.6 (0.04): the
use-rate reading against the loosening holds in the Yukon groups too, and the owner's decision
took knowledge's catch-rate reading over it. Written up in `research/habitat_baselines.md`.

## Evidence

`data-raw/logs/grayling_default_580/` (both issues; one build paid for both).

## Owed

- The pre-run gate before the next provincial run (`inst/extdata/` changed); move 17's re-model moves every `default`-family group to the new `config_hash`
- `README.md`'s PARS rollup re-taken from the README's own code once move 17's provincial `default` run has re-modelled PARS
- The PARS vignette re-cached (`data-raw/wsg_vignette_data.R`): its `default` panel prints GR at 0.0349 and 4 (`vignettes/pars-habitat-connectivity.Rmd`) until then
- Tell the knowledge repository its two proposed GR rows and CH's rearing MAD are in `default` at the release (its register's `link_version` column reads `proposed` for them); drafted in the PR body, sent on the owner's word

Closed by: the pull request for branch 583-backlog-move-33-grayling-s-default-thres
