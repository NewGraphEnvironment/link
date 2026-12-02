# A closure run models the groups one level of the line rule names (link#546, #551)

**Verified:** 2026-12-02 UTC, m4's local fwapg, link `0f4d1e67` (the run) · **Issues:** #546, #551 · **Produced by:** `pick.R`, `data-raw/study_area_run.sh`, `data-raw/study_area_verify.sql`

## The focal set

`pick.R` (output `pick.csv`) resolved every modelled group under `default` into an empty schema: 241 groups, 201 whose closure's one level of the line rule adds at least one group, 3 of those touching none of the 124 `working_<wsg>` schemas this database held (the driver drops `working_<wsg>` whatever made it). NECL was taken: its closure is NECL, the line rule adds BELA, and BELA's own line rule reads ATNA, outside the run, so the run shows a check that passes (NECL) and one recorded as an override (BELA). TSAY's added KITL reads only TSAY, so it would not show the override.

The primitives were reloaded first (`snapshot_bcfp.sh --with-bcfp-views --force`, 23:37 to 23:55 UTC 2026-12-01): the vintage gate refused because two sources' ETags had moved.

## Control and branch, no spend

- `control_preflight_main.log`: `--preflight-only --focal=NECL` into the empty `zz551_closure` at `origin/main` (`7e254fd8`) refuses at the line-rule check, naming BELA.
- `branch_preflight.log`: the same at this branch passes with no `LNK_GUARD_DOWNSTREAM_NOTE`, listing BELA as added (read by NECL, on the dispatcher) and checking NECL alone.

## The run

`run.log` and `data-raw/logs/study_area_run/20261201_235559_*`, run_uid `20261201_235559-7ba053a8`, dispatcher only, `--pretest-note`, no `LNK_GUARD_DOWNSTREAM_NOTE`: exit 0 in about 11.6 min.

- `20261201_235559_line_added.tsv` names BELA, added by NECL, on the dispatcher; `run_wsgs.tsv` lists both.
- The recompute (`20261201_235559_recompute.log`): NECL `downstream check pass`, BELA `downstream check override`.
- `log_recompute.tsv`: both rows closed (`date_end` set), `link_dirty` false, at `0f4d1e67`; BELA's notes carry `guard(override)` naming ATNA and link#546, NECL's are empty.
- The compare covered NECL only (`20261201_235559_compare.csv`, 1 group).
- `verify.log`: `study_area_verify.sql -v schema=zz551_closure -v run_uid=20261201_235559-7ba053a8 -v expected_n=2` passes, and its NOTE names exactly BELA as recomputed unchecked.

The run's summary did not name BELA as unchecked: the report read the per-job recompute directory, which the finish deletes once the recompute passes. It now reads `<TS>_recompute.log`; run on this run's log it names BELA.

## Guards

`mutations.txt`: each guard's defect restored in a separate worktree turns its test red (8 of 8).

## Left on this Mac

Scratch schema `zz551_closure`, to drop after the merge. The run left no `working_<wsg>` schema.
