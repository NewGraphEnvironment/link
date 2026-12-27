# The export reads a filled discharge once per group (link#681)

Before: `.lnk_export_rows()` joined the filled discharge inline, once per species and group, and on some plans the fill's
lookups ran again for every segment. After: `lnk_scenario_export()` reads each group's filled discharge into an indexed,
analyzed temp table once per source, and every species joins that. Run 2026-12-27 UTC on `fresh_default_tuned` (built at
`ec033c70`, wet's discharge, filled), before at `c12c3732`, after on this branch, server settings as they are
(`random_page_cost` 1.1).

| Check | Result | File |
|---|---|---|
| Rows before against after: CHWK 9 species, BBAR 7, SETN 9, UBTN 3, and ZYMO 8 on the scratch copy | 36 of 36 `identical()` | `rows.csv` |
| Seconds per species after, each making its own temp table: CHWK, BBAR | 1.3 to 3.0, the first read of CHWK the longest | `timing.csv` |
| A group the `streams` statistics lack (ZYMO, 23,859 segments, estimated at 1) | the old SQL passed a 60 s limit; after, 1.4 to 1.6 s per species | `stats_copy.txt`, `plan_before.txt`, `timing.csv` |
| One whole export of CHWK and BBAR | its parts hold the same rows | `rows.csv` (`part_identical`) |

- **The temp table alone was not enough.** On the scratch copy it left ZYMO at 36.4 s (BT) and 35.3 s (CH; `stats_copy.txt`): expecting one
  segment, the planner also looped over the group's habitat, access and mapping-code rows once per segment, which grows
  with the square of the group. The filled query therefore runs with nested loops off, and puts the caller's setting back.
- **One staged table per group:** the server's own log of that whole export showed one made for each group and both
  dropped. It was read during the run and not kept; `test-lnk_scenario_export.R` counts the reads.
- **The before side ran under `random_page_cost=4`,** because the old SQL can stall without it. The setting changes the
  plan, not the rows. SETN and UBTN ran side by side with their before rows, so their seconds are upper bounds.
- **The fill itself is small here:** wet's discharge values nearly every main stem, so 0 to 3 rows of a group are filled.

`rows.R` writes the rows and seconds of one side, `stats_copy.R` makes and drops the scratch copy, `whole.R` runs the
export, and `compare.R` compares them (SETN and UBTN were compared with the same `identical()` and added to `rows.csv`).
