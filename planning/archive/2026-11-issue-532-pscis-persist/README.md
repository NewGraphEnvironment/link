## Outcome

Backlog move 20 (#532), one member: #529. `.lnk_pipeline_pscis_build()` now records `match_source` (`snap` for a row the pick placed, `xref` for one the bundle's xref CSV placed) on the working `pscis` table, and `lnk_persist_init()` / `lnk_persist_write()` keep it per group as `<schema>.pscis` (key `stream_crossing_id, watershed_group_code`; no `run_uid`, no geometry, not in the export: the owner's answers at the plan gate, 2026-11-29). It joins consolidate's and the partial drop's core persist lists, and `study_area_verify.sql -v pscis_from=` (default 0.96.0) checks every PSCIS barrier has a placement row at its line and measure and no assessment sits in two groups. What the review taught: the code was right after one fix (round 1, a refusal that ran after other tables had been replaced), and the rest of five rounds found prose carried from the plan or a reading rather than measured (an example of two QUES assessments placed in ALBN, which are not in this database's PSCIS at all; a promise of one row per CSV entry; a host and a schema-drop that did not happen). The loop ended on an enumeration of all 104 prose sentences the branch writes.

## Measurement

ATNA, ADMS and BULK under `default`, built at origin/main and at the branch on fresh 0.56.0 from a scratch library: 42 of 42 table-group digests of every persisted base table but the logs identical, so nothing already persisted moves. The persisted `pscis` equals the working table in each group (4, 69 and 1,564 rows). BULK's placement is mostly the CSV's (1,462 xref, 102 snap); ADMS's is all snap; ATNA holds the both-ids xref row (203324) and one filed under BELA in the CSV (203322). The verify script judged 3 groups and passed; each new negative case failed on its own check, and each check, turned off alone, let its case pass. The round 1 fix was re-proved by re-persisting BULK and recomputing (42 of 42 again; a re-persist alone moves the habitat flags the recompute settles).

## Evidence

`data-raw/logs/pscis_persist_529/` (its README indexes it).

## Owed

- The pre-run gate runs again before the next provincial run (`R/` and the drivers changed).
- Persisted groups gain `pscis` rows only when re-modelled: the next provincial run fills every group.
- `lnk_persist_init()` on every persist schema that receives a consolidate outside a driver run: a source initialised at this release refuses into a destination without the table.
- Tell the knowledge repository's PSCIS gradient check that the placement is persisted, so its stand-in can read it after that run.
- Drop the Phase 4 scratch schemas and worktree.

Closed by: the pull request for branch 532-backlog-move-20-the-pscis-placement-in-t
