# The PSCIS placement in the persist schema: proof builds (link#529)

Built 2026-11-29 on m4's local docker fwapg, scratch schemas only (`zz529_main`, `zz529_branch`), kept until the merge and dropped then.

**Question.** Does persisting `<schema>.pscis` move anything already persisted, and does the persisted placement equal the one the build made?

**Answer.** Nothing moves: on ATNA, ADMS and BULK under `default`, every base table but the log tables that both schemas hold digests identical per group (42 of 42 table-group pairs, `digests.csv`). The persisted `pscis` equals the working `pscis` row for row in each group, read right after each build (`pscis_vs_working.tsv`: ATNA 4, ADMS 69, BULK 1,564). Every `xref` row's `stream_crossing_id` is in the bundle's xref CSV, no `snap` row's is, and no `xref` row carries a score (`pscis_summary.csv`: ATNA 2 snap / 2 xref, ADMS 69 / 0, BULK 102 / 1,462). ATNA holds both cases the plan named: 203324 (an xref row setting both ids) and 203322, whose CSV row is filed under BELA.

## Stamps

| | main | branch |
|---|---|---|
| link | `67e164ae` (origin/main, 0.95.1) | `0fcfaeba` (this branch through Phase 3, 0.95.1) |
| `link_dirty` | f | f |
| fresh | 0.56.0, `7566f850` (the `Remotes:` pin) | same |

fresh came from a scratch library holding it alone (`R CMD INSTALL -l` from a worktree of the tag), put first by `R_LIBS`; the shared library held 0.57.0 and was not touched. `FRESH_GIT_SHA` carries the tag's commit into the stamps. fwapg `9d1ed83b`; bcfishpass reference `v0.7.15-51-g3bd2824`; crate 0.21.0; bcfishobs observations 375,962 rows (version `1790057230537`); modelled crossings version `1793134826715`; R 4.5.2, RPostgres 1.4.10. Another session ran link's test suite on the same database during the builds; nothing here is a timing.

## Method

- `run.sh <main|branch> <worktree> <library> <fresh sha>`: each group from a detached worktree by `wsg_run_one.R` under `load_all`, the downstream guard off with a note (the same on both sides, which lack the same downstream groups), the drivers' 30 min statement bound, `LNK_RUN_UID=529_<step>`, then `wsg_recompute_one.R` per group. The steps ran one after the other (both use `working_<wsg>`), groups in the same order. `status_<step>.tsv` has each job's minutes and load; each job's log is `<step>_<WSG>.log` / `<step>_recompute_<WSG>.log`.
- `compare.R`: per base table but the logs and per group, row counts and an md5 over the rows (columns in name order, run stamps out, `C` order), main against branch; then the branch's `pscis` against the CSV. Stops on any difference.
- `verify_branch.txt`: `study_area_verify.sql -v run_uid=529_branch -v schema=zz529_branch -v expected_n=3 -v pscis_from=0.0.0` passes and judges 3 groups. `verify_main.txt`: on main's build (no `pscis` table) it notes the table's absence and passes.
- `negative_branch.txt`: `PSCIS_FROM=0.0.0 HOLDER_FROM=0.0.0 study_area_verify_negative.sh 529_branch zz529_branch`. Every case answers right, the new 6q (pass, 3 judged), 6r, 6s and 6t (fail on their own checks) among them. The harness exits 1 for 6a and 6c, which skip on a one-host run and count as failures by design.
- Each new verify check was then neutralised in turn (its `IF n_ev > 0` read as `IF false`) and the harness run again: 6r, 6s and 6t each go from FAIL to "PASSED, but should have FAILED" with only its own check off, and the others stay right. The file was restored after each.
- After round 1 of the branch review moved `lnk_persist_write()`'s check of the working `pscis` columns ahead of its first DELETE, BULK was persisted again into `zz529_branch` from its working schema with the reordered function. That alone moved BULK's eight `streams_habitat_<sp>` digests, because a re-persist writes the working flags the recompute's habitat gate had settled; after `wsg_recompute_one.R BULK` ran again, `compare.R` passed with 42 of 42 identical.
