# Issue 712: bull trout's rearing gradient in `default`, 13.49 %

## Outcome

`default`'s bull trout `rear_gradient_max` is 0.1349, from 0.1049, on the owner's answer at the plan gate (2026-12-31 UTC): professional judgement from field experience with bull trout in British Columbia, with link's own held-out check against fish records. The issue had proposed 15 % from the literature, which reads both ways. Six bundles read the value; the `default_tuned` family keeps its fitted 0.1049; no output token moves. The Parsnip article's comparison, the README's example and figure, and the research files were brought to the new value. What was learned: a loosened rearing gradient adds more than its own band, because the new reaches join gentler streams to spawning; and a changed value has to be looked for by what depends on it, not by its number, since three review rounds each found a statement about another artifact that had gone false without printing it.

## Measurement

Under channel width, on PARS and six Columbia groups, each built once with `default` classified at both values on one segmentation:

- **Only bull trout rearing moves:** 10,593.6 to 11,418.7 km (+825.1, +7.8 %); 640.4 km in the new gradient band, 184.4 km of gentler streams it joins to spawning, 0.3 km on a lake, reservoir or wetland line; none lost.
- **Held-out check, five Columbia groups:** 491.8 km added, 38 fish locations found. Against 80.2 expected at the kept habitat's overall rate the ratio is 0.47, under the 0.5 bar; against 36.8 expected in streams of the same order it is 1.03. 25 of the 38 are in one group, UARL. PARS (8 found) and KOTL (4) are in sample and too few to read by order.
- **PARS article:** bull trout rearing 2,663.2 to 2,818.4 km by its own count; `default_tuned` unchanged.
- **Wrong turn:** the notes first said the outside register's test would flag the difference from its proposed 0.15. It skips proposed values, so nothing there does.

The settled result is `research/habitat_baselines.md`.

## Evidence

`data-raw/logs/bull_trout_default_697/` (its README indexes it); inputs `data-raw/habitat_score/*_697.csv`.

## Owed

- The pre-run gate before the next provincial run, since `inst/extdata/` changed; that run re-models every `default`-family group
- The published maps keep `default` at the old value until it is exported again; the habitat review set and its tiles are rebuilt after that export
- Tell the knowledge repository `default` holds 0.1349 and why: its register proposes 0.15, and its tests skip a `proposed` row, so nothing there flags the difference, on the owner's word
- What the value moves under `mad`, from move 17's `default_mad` run
- Drop `score712p_*`, `score712c_*`, their working schemas, `score480_default_bt1349`, and the worktrees, on the owner's word

Closed by: the pull request for branch 712-backlog-move-53-bull-trout-s-rearing-gra
