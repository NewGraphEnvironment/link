## Outcome

`lnk_scenario_rollup()` writes one CSV of an export's spawning and rearing km (config, group, species, access code, barrier token, waterbody, crossing rules) beside its tiles, so a page reads its numbers from one file. The manifest lists it, any export into the root drops it, `habitat_publish.R --rollup` writes it and PUBLISH guards it as it does change tiles. The parts carry no waterbody, so that alone is read from the Freshwater Atlas, through the rules `lnk_rollup_wsg()` uses; everything else is summed from the md5-checked parts. Published to the crossing-rule trial on the owner's answer at the plan gate. What was learned: a refusal has to be tried on the whole population before it ships. The review's first fix refused any line whose waterbody has no polygon, passed on five groups, and would have stopped every province root, because the atlas itself has no polygon for 12 keys.

## Measurement

- 1,078 rows for three configs and two groups, 9 of them zero rows; 126 kB, written in 2 s.
- 2,373 comparisons with the schemas the parts came from and with #630's token measurement: 0 differ; largest difference from the schemas 2.7 mm. Seven hand-edited copies each fail.
- Atlas lines whose waterbody key has no polygon: 0 of 56,186 in the five groups first measured, 19 (12 keys, in CHWK, OKAN, REVL and SHUL) over all 246 groups. The check now lets those 12 through and refuses any other.
- No segment of the province-wide `default` build (241 groups, 5,546,370 segments, 9 species) would stop a table.
- Four review rounds: 4, 2, 1 and 3 findings; round 2's was inside round 1's fix, so the loop ended on an enumeration of 35 refusals and 26 rows of claims.

## Evidence

`data-raw/logs/tiles_rollup_631/`

## Owed

- Tell the Wedzin Kwa webmap the table's key and columns
- Ask the owner whether the three trial schemas and the trial root can be dropped: they were kept for this table's check
- Say in the PR that the new `data-raw/pretest_inputs.csv` rows void the pre-run gate's record, so this merges before move 17's gate or after its runs
- The published province root has no barrier token in its parts, so it gets a table once the next provincial run is exported, before its bundle changes

Closed by: the pull request for branch 656-backlog-move-48-a-roll-up-table-beside-t
