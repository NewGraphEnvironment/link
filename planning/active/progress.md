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
