# The 0.5 m outlet-drop rule under both models, on the Bulkley and Morice (#711)

## Outcome

BULK and MORR were built under four configs at one commit: `default` and `default_tuned`, each with the province's crossing barriers and with an outlet drop of 0.5 m or more deciding instead. A new bundle, `default_xing`, carries the rule on `default`. The four are published at a new private address with tiles, the roll-up table and a new crossing layer, and the 2026-12-19 trial is untouched. The rule moves the same crossings and the same segments under either model, and never a segment's access or habitat. What the review taught: a count can be right while the sentence around it names a wider set than was counted (three of the four rounds found one), so check the noun as well as the number.

## Measurement

- 870 of the 1,145 assessed crossings `default` counts as barriers stop being barriers and none starts (BULK 1,051 → 260, MORR 94 → 15), the same 870 as on 2026-12-19.
- The barrier marked below a segment changes on 10.8 to 14.2 % of each species' accessible km, equal under both models.
- `default_tuned`'s rearing on the Bulkley and Morice lines equals the 2026-12-28 build's to the metre.
- Four builds and two seeds took 191 minutes; export, tiles, table and layer 3 minutes; publishing half a minute.
- The settled statement is in [`research/barrier_rules.md`](../../../research/barrier_rules.md), "Outlet drop alone, at 0.5 m".

## Evidence

`data-raw/logs/crossing_rule_711/` (its README has the runs, tables, checks and limits).

## Owed

- Tell the map that reads the trial the new prefix, the four config names, the table and the crossing layer's columns
- The pre-run gate before the next provincial run (`R/` and `inst/extdata/` change)
- Drop the four `zz711_*` schemas, the build worktree and the local export root, on the owner's word

Closed by: the pull request for branch 711-rebuild-the-bulkley-and-morice-under-the
