# Pin the latest fresh before the province-wide builds (#730)

## Outcome

link is pinned to fresh v0.68.1 (from v0.62.0) and crate v0.29.0 (from v0.28.0), and nothing link persists moved. The proof is a before and an after build of the same groups, seven a side, with every persisted table and the run logs compared, and a planted change to show that the comparison can fail. fresh v0.68.1 came out after the plan was approved; it changes one comment under `R/` from v0.68.0, so it was taken in its place. wet stays at v0.4.7 and gq at v0.25.2.

What was learned: the modelling path holds no change that reaches link's calls, but three groups built at once came with stalls in fresh's near-river walk (#487), on both versions alike. The review's findings were nearly all sentences that claimed a wider set than was measured, so it ended on a list of every claim and every check rather than on a quiet round.

## Measurement

- **Builds:** seven on each fresh, in ADMS, BABL, BULK, KOTL and MORR under five bundles. 172 table digests a side, 134 of tables that hold rows, and 31 log columns in each pair: identical.
- **Habitat predicates:** 13 bundles, 564 cases, 44 of them refusals: the same text on both.
- **Pre-run gate:** the same 20 fresh files reach the recompute at both tags, so `data-raw/pretest_inputs.csv` is unchanged, and the gate picks the same 13 groups. The gate itself was not run; it belongs to #502.
- **Stalls:** six of the fourteen first attempts, three on each version, met the 15 minute statement bound in the near-river walk with three groups building at once. Each finished alone in 2.6 to 9.2 minutes. Recorded in #487.
- **Pinned wet:** v0.4.7 loads a part of the published flow manifest with its `area_source` column, 4,316 rows, into a new table. What stops a reload is the old table's columns, at any wet version (#687).
- **Tests:** on the new fresh with the database, 118 files and 11,158 expectations; its one failure and two errors came from the way it was run, and those files pass from the source tree. At the reviewed head, without a database, the fifteen files that read what changed since: 1,346 expectations, 0 failed.
- **Wrong turns:** the comparison first covered 217 "columns" that were 31 in seven pairs, and skipped the logged configuration tables; the review found both. The build script's retry wrote over the first attempts' logs, so their stall samples are lost; it now keeps each failed log.

## Evidence

`data-raw/logs/fresh_pin_730/`, its README first. The review is in `review-round1.md` to `review-round5.md` here.

## Owed

- Drop the fourteen `fresh_pin730_*` schemas, before the merge: the evidence README says they were dropped, and the local database stopped answering before it could be done
- #510's first box and its crate box name the versions this pin sets (fresh 0.68.1, crate 0.29.0)
- #502's plan installs the pins this move sets, and its pre-run gate runs at them
- #687's body says that the pinned loader can do the reload, with the evidence

Closed by: the pull request for branch 730-pin-the-latest-fresh-before-the-province
