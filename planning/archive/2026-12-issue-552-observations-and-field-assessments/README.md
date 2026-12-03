## Outcome

Backlog move 28 (#552) landed both batches header-only, by the owner's plan-gate answers (all six "a" but decision 6, "b"). Batch 37 (#542): `default`'s `overrides/observations_link.csv` holds link's own fish records; `.lnk_observation_source()` places each counting row on the Freshwater Atlas by line and measure and reads it beside `bcfishobs.observations` as one relation, so it feeds the observation tables (breaks, code 2, lifts and their evidence) and the presence check as a provincial record does; a held provincial key counts nowhere, an unknown one is refused. Batch 40 (#557): `default`'s `overrides/crossing_assessments_link.csv` is the barrier-rule source `field_assessment`, and `default` rules crossings by `dam_status`, `status_unassessed` and `field_assessment` in place of `status`. A headless build ran out of budget after the code, docs and DUNC/ADMS proof; a second session committed BULK's builds, traced the stand-ins, and ran Phase 3. Its seven-round `/code-check branch` found three real code defects, each fixed with a test: one field row could rule two crossings (BULK holds two modelled crossings with two PSCIS crossings matched to each, a snap and an xref row); a link record whose measure fell in FWA's millimetre gap between segments was refused as on no segment, which would have stopped every group's prepare; a ten-digit crossing id (link's own id for a modelled crossing, copied) would have joined nothing. Every other finding was prose stated wider than the committed evidence, and the rounds ended on an enumeration of every fact-stating sentence the branch wrote. Learned: a link record's presence measures leave its 50k-code, zone and lake measures NULL, because the source's waterbody columns are not filled (documented, not changed).

## Measurement

- With both tables empty, DUNC, ADMS and BULK built under `default` and `bcfishpass` digest equal to `main` (0.102.0) in every persisted table but the log tables: 57 of 57 and 48 of 48, at `8c51bddd` and again at `cb619924` after the review's code fixes. The three rules mark exactly the crossings `status` did (DUNC 1,606 of 1,740, ADMS 3,541 of 3,615, BULK 4,907 of 5,578, 0 disagreeing). No token moves.
- ADMS, two CH stand-ins above GRADIENT-13602: 7 lifts, 28 evidence rows (14 joining a barrier already lifted below), code 2 on 182 segments on 8 lines below and on the lifted segment.
- BULK, one PASSABLE stand-in on modelled crossing 1800041: one barrier row removed; no segment, access value or mark moved (PSCIS 57793 below on the same line); 57793's below-next-barrier totals grow (BT rearing 5.812 to 8.257 km).
- The review: seven rounds (1, 1b, 2 to 7), eight reviewer agents, past the usual five. The three code defects came from rounds 1, 2 and 6; every other finding was a claim.

## Evidence

`data-raw/logs/observations_link_542/` and `data-raw/logs/field_assessments_557/` (each README opens with its environment; `env_stamp.csv` holds every proof build's own log row).

## Owed

- The pre-run gate before the next provincial run: `R/`, `inst/extdata/` and `data-raw/pretest_inputs.csv` changed.
- `config_hash` moves for `default`, `default_tuned`, `default_parent` and `default_minimal` (two declared files): earlier builds read as another bundle in `recompute_readers_check.R` and the export until re-modelled, which the next provincial run does.
- The Duncan cutthroat row (decision 4): one reviewed row once the owner gives its date and place, then `data-raw/wsg_species_presence_check.R` run again so the Duncan cell's story rests on it.
- The first field assessment rows (`default` reads them through the three rules from this release, decision 6).
- Tell the knowledge repository that link ships a table of its own records and how a judged record enters it.
- Drop the proof builds' scratch schemas (`zz552_*`) and worktrees on the host that ran them.

Closed by: the pull request for branch 552-backlog-move-28-a-link-owned-table-of-fi
