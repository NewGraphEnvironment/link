# The author's enumeration of the branch's sentences (#638)

**It did not end the review; round 5's did** (`review-round5.md`, "Enumeration": 172 sentences, taken from the diff by script, each checked against its source by a reader who had not written them: 161 hold, 7 make no claim, 4 were wrong and are corrected). This one passed sentences that rounds 4 and 5 found wrong: how long stale mapping codes stay, the user-definite barriers at a crossing that counts, what a barrier token names, and where the km leaving `ASSESSED` goes. Reading each sentence against what it names was not enough when its author did it.

The four corrected sentences, each against its source again:

| sentence | source | why it holds now |
|---|---|---|
| `CLAUDE.md`, what a token names | `parameters_mapping_code_rules.csv` | `ASSESSED` is `any_pscis`; `DAM` is `any_dam_resident` (the next barrier) or `any_dam_anadr` (any dam) |
| evidence README, leaving `ASSESSED` for `MODELLED` | the same rules; `measure/same.csv` | `MODELLED` needs a barrier below with no assessed one counting, and every barrier that is not a PSCIS crossing is equal in both builds, so it was there before |
| `research/barrier_rules.md`, the 55 % | `measure/tokens_moved.csv` | 796.5 of 1,446.0 BT km; the place is no longer stated |
| `measure.R`, when it exits 1 | the script | the dam mark, the one no crossing rule can move, now fails the run |
