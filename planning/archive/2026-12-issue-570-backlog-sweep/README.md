## Outcome

The 2026-12-03 backlog pass placed the two open issues `planning/backlog.md` did not: #564 in move 31 (#571, fresh 0.58.0 and `lnk_aggregate()` without its own segment pick; open, start here) and #542's last ask in move 32 (#572, the first link-owned observation, the Duncan cutthroat row; open, after move 31). Move 17 (the provincial runs) and move 29 (kokanee) now wait on both, in the Moves table, their batch prose and their umbrellas' bodies (#502, #553). Batch 25's Touches line was narrowed from `data-raw/logs/` to the paths its runs write, so new moves stop clashing with it. #548, deleted during the pass, is recorded under "Closed and transferred". The owner answered both open decisions in #570's body: move 17 waits on move 32, and the sighting's date (February 2009, an estimate), place, observer and method went into #572, so move 32 is open. The answer also raised a question for move 32's own gate: the fish was identified as westslope cutthroat (WCT), while the tracker row the sighting was meant to support is DUNC CT, and `default` folds no WCT record into CT.

The review took four rounds, and no round found a defect inside an earlier fix. Rounds 1 to 3 found one mechanism. When the pass changed a fact (an owner answer, a renamed label, a dependency, a step a move must run), the change reached the tables and the new umbrellas, but not every copy: older batch prose, other umbrella bodies and the member issue. Two steps had also been written from a script's usage line rather than its behaviour. `regen_provenance.R` would also move `bcfishpass`'s `config_hash`, and the presence check stops without `--evidence`.

## Owed

- `CLAUDE.md`'s #552 status "Owed" line still says the Duncan row waits on the owner's details; move 32 (on its Touches line) updates it.
- #573, filed after the pass's listing, is placed by the next sweep.

Closed by: the pull request for branch 570-backlog-sweep-2026-12-03
