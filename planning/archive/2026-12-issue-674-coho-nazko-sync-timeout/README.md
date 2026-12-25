## Outcome

`default` now marks coho present in the Nazko (NAZR), by the rule the owner decided on 2026-12-24 for coho in the upper Fraser: a group comes in on surveys in two or more years, or on one confirmed survey, and a group already in stays. `acc-v11` replaces `acc-v10` for the seven `default`-family bundles and `config_hash` moves for them; no other presence cell, token or bundle moves. The weekly override-CSV sync's job now stops after 20 minutes. The write-up is in [`research/species_presence.md`](../../../research/species_presence.md). No NAZR model build was made, so coho's length there is not yet measured.

## Measurement

- Loaded presence tables before and after, across ten bundles: one cell differs (NAZR `co`) in each of the seven `default`-family bundles, none in `bcfishpass`, `default_extrabreaks` or `default_rearbreaks`.
- The presence check flags 96 cells, the 95 of the run before plus NAZR `CO`, and leaves the tracker unchanged. It flags the cell because it does not read DFO's counts.
- `devtools::test()`: 8521 passed, 0 failed, 11 skipped.
- A wrong turn kept: the run's README first described all 261 tracker rows no longer flagged as cells the reviews had added or removed. 260 were; `MESI` `SK` was kept absent and its record since excluded.

## Evidence

`data-raw/logs/presence_check_669/`

## Owed

- At the release, the version replaces `next` in the two vocabulary rows, before the release commit and tag
- After the release, name its version on the knowledge repository's waiting issue that #669 names
- After the merge, start the weekly CSV sync by hand from main and confirm it ends within 20 minutes. It does what the Wednesday run does, including opening and merging a pull request when only CSV bytes changed; a red exit for shape or review drift is the sync's own result

Closed by: the pull request for branch 674-backlog-move-51-coho-in-the-nazko-and-a
