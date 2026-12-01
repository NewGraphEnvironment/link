# A second BT lift rule, counted province-wide (link#520, #535)

The candidate: BT also lifts a natural barrier where two or more salmon or
steelhead records since 1990 sit upstream (rule `salmon`: CH;CM;CO;PK;SK;ST,
threshold 2, floor 1990-01-01, buffer 20 m, control applied). Its values are
steelhead's own rule cell for cell, so the positions it lifts for BT are the
positions steelhead's own observation rule lifts.

Run 2026-12-01 on m4's local fwapg, under `default`, from a frozen worktree at
link `153f6154` (0.99.0), fresh 0.57.0, observations loaded version
`1795714122218` (`zz535.run`). 241 of the 241 groups `lnk_wsg_resolve()` gives
`default`, none failed, 69 to 125 s a group (median 85) at `--jobs=4`
(`run/count_seconds.csv`, `run/count_all.log`).

| file | what |
|---|---|
| `count.R` | per group, prepare's steps up to the lifts into `w535_<wsg>`, the lifts with and without the candidate, and the natural barriers the group holds, collected into `zz535` |
| `analyze.R` | the three counts and the km the added lifts open; `--validate=` checks the km estimator against a build; `--only=` measures a subset of lifts |
| `records.R` | the records under each lift that opens a BT-blocking position: salmon or steelhead, steelhead life stage, rainbow trout and char around them |
| `validate_ADMS.csv` | the estimator against `fresh_535_before`'s ADMS build |
| `proof/build_before_ADMS.log` | that build |
| `run/` | the province-wide results (below) |

## Checks

- On ADMS and BULK the driver gives what #479 measured at 0.93.0 on another
  host: ADMS 34 own BT lifts and 2 added, BULK 200 and 0. A threshold-99
  candidate adds 0 lifts in ADMS, a threshold-1 candidate 13.
- Every held position has one holder: 7,245,091 positions held per group and
  7,245,091 distinct.
- Every added lift's candidate evidence is two or more distinct records.
- The km estimator gives ADMS 1,225.52 km open to BT under S_before (rows ADMS
  holds), against 1,226.64 km of BT accessible km from `lnk_rollup_wsg()` on the
  ADMS build (-0.09 %).

## Results (`run/candidate_totals.csv`, `run/candidate_province.csv`)

| count | lifts |
|---|---|
| 1. every lift the candidate adds for BT, at the group holding it | 963 |
| 2. of those, at a position that blocks BT (gradient 25 % or 30 %, or a falls) | 334 |
| 3. of those, opening stream in BT-present groups that nothing else blocks | 123, in 20 groups |

They open **1,626 km** of FWA stream line to BT (distinct segments, network km,
not habitat): LNIC 351, JERV 333, PARK 220, SQAM 218, COWN 173, BRKS 102,
KITR 92, then 13 groups under 42 km each.

What the 123 rest on (`run/count2_lifts.csv`, `run/added_lifts_records.csv`):

| rests on | lifts | km opened, alone (`--only=`) |
|---|---|---|
| two or more salmon records | 102 | 1,402 |
| ... and the lift resting on adult or spawning steelhead (by life stage or activity) | +1 | 1,443 |
| ... and the lifts resting on juvenile, other or unstaged steelhead | +20 | 1,626 |

- 105 of the 123 positions are already lifted for a salmon species by its own
  rule: salmon already pass there in `default`.
- 22 of the 123 have any bull trout or char record (BT, DV, their aliases and
  hybrids, excluded records included) upstream in the raw records.
- 36 of the 123 are falls; 13 of those rest on exactly two records (12 of them
  two salmon records), the case the first presence review does not count.
- 402 distinct steelhead records sit under the 123 lifts (a record above nested
  lifts counts once), 6 of them adult or spawning by their life stage or
  activity. The 21 lifts not resting on salmon stand on 28 of them, 3 adult or
  spawning (`run/steelhead_records_distinct.csv`). The per-lift columns of
  `count2_lifts.csv` count (lift, record) pairs. A summer- or winter-run code
  (SST, WST) names a run, not a life stage, so it does not count as adult.
  Province-wide, 1,586 of 17,309 steelhead records are adult or spawning
  (`run/context_stage_mix.csv`).
  The bundle excludes 35 steelhead records as data errors, 20 of whose notes
  name rainbow trout or residents (`run/context_steelhead_exclusions.csv`).

The one lift resting on adult steelhead is on Shakan Creek (LNIC, 41 km).

Per-lift km in `count2_lifts.csv` overlap where lifts nest on one stream, so
they do not sum to the totals.

## Proof build (`proof/`)

Run decisions, stated before launch: config `default`; persist schemas
`fresh_535_before` (the frozen tree at `153f6154`, no lift file) and
`fresh_535_after` (a worktree at `09a1367d`, the salmon rule declared; its
`notes` cell was reworded after, the rule columns are the same); working
prefixes `w535b_` and `w535a_`, working schemas kept; groups ADMS and the five
where the salmon rule opens the most km (JERV, LNIC, COWN, PARK, SQAM; no lift
opens water across a group boundary), with no downstream closure;
`mapping_code = TRUE`, `habitat_gate = FALSE`, dams as `build.R` passes them.
`proof/build.R` is `barrier_copies_386/build.R` recognizing the recompute's
post-condition in its 0.99.0 wording; ADMS and LNIC end on it (their downstream
groups are not in the schemas), as `build.R` expects. JERV's first "after"
attempt hit the 20 min statement bound and its retry finished in 3.3 min
(`build_after.log`).

`proof/diff.R`, every check passing (`diff.log`):

- BT gains 73 lifts, every added evidence row under rule `salmon`; no lift or
  evidence row of any species is lost, and no other species' lifts move
  (`overrides_moved.csv`, `evidence_added.csv`).
- 10 lines are re-cut; on them no other species' accessible km moves
  (`recut_lines.csv`), and their habitat moves as segmentation moves where a
  gradient test reads, by up to 1,047 m a species
  (`recut_habitat_other_species.csv`). On every segment identical in both builds, no other
  species' access, habitat or mapping code moves; BT's access moves on 5,237.
- BT accessible km after less before (`lnk_rollup_wsg()`): ADMS 0, COWN 172.96,
  JERV 333.09, LNIC 310.16, PARK 130.62, SQAM 126.27; 1,073.10 km in all,
  against the estimator's 1,073.19 km from each group's own barriers
  (`bt_accessible_km.csv`).
- `fresh_535_after.log_parameters_barrier_lifts` holds one row for its
  `config_hash`.

## Usage

```
Rscript count.R <code dir> default <out dir> all --jobs=4
Rscript analyze.R run
Rscript analyze.R <out> --validate=ADMS:fresh_535_before
Rscript records.R run
Rscript analyze.R run/subset_salmon --only=run/only_salmon.csv
Rscript proof/build.R <code dir> default <persist schema> <prefix> <run_uid> ADMS,JERV,LNIC,COWN,PARK,SQAM
Rscript proof/diff.R proof fresh_535_before fresh_535_after ADMS,JERV,LNIC,COWN,PARK,SQAM
```
