# Backlog move 40: bcfishpass's misc crossings leave the bundles (#617, #611)

## Outcome

`overrides/user_crossings_misc.csv` is out of the four bundles that declared it, and so out of the five that extend `default`. Every run had loaded it and its rows reached no output. The plan was parked with two paths written; the owner chose to leave the 42 crossings out (2026-12-17, decision 1 b) rather than build them as a fourth crossing source. The gate's map keeps a row for the deleted file, because the pre-run gate reads the deletion as a changed file and refuses an unmapped one. The path not taken is written in full at `2c34747e` (`planning/active/task_plan.md`), with its ids, rules, tokens and proof groups. Where link now differs from bcfishpass for it: `research/bcfp_table_map.md`.

## Measurement

- Main against the branch, nine bundles: specs, tokens, 198 other loaded files, 249 other bundle files and 517 other manifest entries equal; USKE's built tables equal under `default` (49) and `bcfishpass` (45), 129 crossings in each. Only `config_hash` moves.
- Left out: 275.9 km above the 31 culverts and 289.5 km above the 10 natural obstructions read no human-made barrier below in link's 0.78.2 `default` build.
- A wrong turn: the plan's sizes left out the stretch between each crossing and the next cut (259.4 and 282.8 km in place of those two). Round 5 of the code check found it by writing its own query; `misc_reach.R` was corrected and rerun, and round 6 reproduced it by a rule that does not call `fwa_upstream()`.
- The first proof compared only tokens and loaded tables, so a changed rule or pipeline setting would have passed it; round 1 showed that, and the proof was widened and rerun.

## Evidence

`data-raw/logs/crossings_misc_611/`

## Owed

- The pre-run gate before the next provincial run (`inst/extdata/` changes), which re-models at the new `config_hash`; move 17 and move 25 no longer wait on this move

Closed by: the pull request for branch 617-backlog-move-40-the-misc-crossings-in-th
