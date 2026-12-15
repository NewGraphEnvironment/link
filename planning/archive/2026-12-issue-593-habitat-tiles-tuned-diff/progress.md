# Progress — Habitat map tiles: default against the tuned config on BULK and MORR, with a diff layer (#593)

## Session 2026-12-06

- Plan-mode exploration — phases approved by user
- Created branch `593-habitat-map-tiles-default-against-the-tu` off origin/main
- Scaffolded PWF baseline from issue #593 with approved phases
- Next: start Phase 1

## Phase 1 started, 2026-12-06 (UTC 2026-12-07 00:1x)

- Build worktree `../link-593-build` detached at `a3e0b879` (0.106.1 plus the citation bot's commit).
- Schemas `zz593_default`, `zz593_default_tuned` created first (a `--pretest-note` row needs the schema).
- Preflight (`--focal=BULK,MORR --config=default`): closure 5 (LSKE, KLUM, KISP, BULK, MORR), line rule adds 8
  (LKEL, LNAR, MSKE, NASR, UNAR, USKE, WORC, ZYMO).
- Tried seeding the 8 from `zz480_default` (`barriers_seed.R`): refused, their builds are not `default` as it is
  now (`config_hash` moved since 0.105.0). So the `default` run models all 13.
- Running (background): `study_area_run.sh --focal=BULK,MORR --config=default --schema=zz593_default
  --pretest-note=...`, log `../link-593-build/run_default.log` (last line `exit=<n>`).
- Next: when it exits 0, seed the 8 line-rule groups plus LSKE, KLUM, KISP into `zz593_default_tuned` from
  `zz593_default`, then run `default_tuned` (decisions block should read no groups added); meanwhile Phase 2 code.

## Phase 2 code, 2026-12-06

- `inst/extdata/tiles_habitat_diff_v1.yaml`, `R/lnk_tiles_diff.R` (`lnk_tiles_diff_build()`, pinned fingerprint
  `dcc87462…`), manifest `tiles_diff` list (set, stale, contract, lost/redefined, carry on re-export, unlink),
  `lnk_catalog()` attribute, `.lnk_publish_refusals()`, `habitat_publish.R` BUILD `--tiles-diff=<to>~<from>` and
  PUBLISH put/version/delete/read-back; v1 tiles fingerprint unchanged (shared `.lnk_tiles_bands_check()`,
  `.lnk_tippecanoe_args(name =)`).
- Tests: `test-lnk_tiles_diff.R` (82 pass, live ones on local fwapg with tippecanoe), PUBLISH stub case in
  `test-lnk_publish.R` (123 pass); tiles_build 101, scenario_export 225, catalog 23, pretest 152 pass.
- Gate map rows for the two new files (`none`).
- Next: RUNBOOK §6d and NEWS; the `default` build is still modelling (prep done 00:17 UTC).

## Phase 1 paused, 2026-12-07 00:3x UTC

- Stopped the `default` run (only LSKE had started; `working_lske` is not one #584 uses). #584's session
  (`link-584-e5`) is building BULK, MORR, ADMS, BABL, ELKR under `bcfishpass` with `LNK_KEEP_WORKING=1` and counts
  rows in `working_<wsg>` after each build, so a run of ours on BULK or MORR would overwrite them. Messaged it for a
  window; nothing touching BULK or MORR starts until it answers.
- The build worktree is at 0.107.1 (with #583), not 0.106.1 as the plan first said; the GR rows are identical in
  both configs there (findings).
- Next: relaunch the same `default` command (`--focal=BULK,MORR`) when #584 gives the window; docs meanwhile.

## /code-check branch, 2026-12-07 UTC

- Round 1 (00:25): 3 findings, all fixed in `4adb62a8`: access NULL on both sides passed the same-access guard (now
  `same_absent` refuses); a later contract version's change tiles key was not protected past REPLACE (now
  `attr(, "later")`, version-aware remedies); refusal causes outside the fingerprint (now `.lnk_tiles_diff_refusals`,
  fingerprint re-pinned `69879ee3…`).
- Round 2 (00:34): 3 findings, two inside round 1's fixes (sprintf over formats with no placeholder warned on every
  call; `rep(each =)` paired the wrong species with two same columns), plus no test of the refusal decision. All
  fixed; the fingerprint did not move (one same column gives the same SQL).
- Inside-a-fix found, so the loop ends only on an enumeration. Next: round 3, asking for the mechanism.
- Build: `default` into `zz593_default` running since 00:26 UTC (`../link-593-build/run_default2.log`); #584's
  session holds off BULK and MORR until told both runs are past them.
- Round 3 (00:42): named the mechanism (one fact in two hand-kept forms, the guard comparing only what both hold)
  and enumerated its reach; 2 findings (a repeated `--tiles-diff` key, contract wording on "groups both configs
  hold"), fixed in `a1d24c58`, fingerprint re-pinned `a4127d4c…`.
- Round 4 (00:51): no code defect; round 3's enumeration re-walked at HEAD, every row holds; 16 key/name merges
  walked, all hold. One RUNBOOK sentence (tokens alone do not make two builds pass) fixed.
- Verdict deferred: Phase 3 adds evidence and status text outside `planning/`, so a closing round 5 reviews those
  and this fix, then `review_verdict.sh` records `enumeration`, 5 rounds, inside-a-fix yes.
- Build (01:06 UTC): LSKE TIMEOUT at the 30 min statement bound in `frs_near_river_walk` (#487's shape, beside
  #584's BABL build loading the database); the run went on to KLUM. Owed after the run: re-model LSKE under its
  run_uid (longer bound), then `study_area_run.sh --recompute-only --run-uid=<uid>` over the run.

## Phase 3, 2026-12-07 to 2026-12-14
- Completed: `default` recovered (KISP, KLUM, LSKE re-modelled, recompute over 13 groups);
  `default_tuned` seeded and built (43 min); segments identical; BUILD 3.0 min; read back 0
  differences; owner ran PUBLISH with the override (the default build's run logs in the
  worktree root stamped it dirty); read back from the bucket; PUBLISH's summary lines name the
  change tiles (pinned, fails on the old driver); evidence README.
- Commits: c1012216, 5d676f91, 70f3674b, 27783a08, 141db713, 90317f88, and this one.
- Next: /code-check round 5 over Phase 3 (check.R, the driver's summary lines, the README),
  then the verdict (enumeration, 5 rounds, inside-a-fix yes), archive, CLAUDE.md status, PR.
