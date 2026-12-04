# Progress — Habitat map tiles (#566)

## Session 2026-12-03

- Plan-mode exploration — phases approved by user (scope narrowed at the gate to a BULK + MORR trial on a trial prefix)
- Created branch `566-habitat-map-tiles` off origin/main
- Scaffolded PWF baseline from issue #566 with approved phases
- Next: start Phase 1

## Phase 1, 2026-12-03
- Completed: build worktree `link-566-build` at origin/main `9950ec6e` (0.103.0); BUILD `--configs=default:fresh_default --wsgs=BULK,MORR --tiles` in 2.8 min (7 parts, 9 provenance/bundle files, tiles 20.1 MB, 71,339 features in 0.3 min); `check.R`: 71,339 of 71,339 segments read back at z14, every species column equal to `streams_access` / `streams_habitat_<sp>` (0 differences); largest tile 62 KB (z8)
- Next: Phase 2, PUBLISH to the trial prefix

## Phase 2, 2026-12-03
- Completed: `.lnk_publish_refusals()` 0 on the root; trial prefix empty (no objects, no versions); PUBLISH to `s3://fresh-bc/habitat-trial/fwa/v1` in 0.2 min (9 files, 7 parts, 4 per-group parts, the tiles, the dependency map, the manifest); read back: md5 equal, version id recorded, a presigned GDAL read gives the `habitat` layer, an unsigned read is 403
- Next: Phase 3, the record

## Phase 3, 2026-12-04
- Completed: logs redacted (home and temp paths); evidence README; RUNBOOK §6d paragraph on a trial prefix; CLAUDE.md status block; #566's body rewritten as the trial; the province publish filed as #577 (track:habitat-map, track:wedzin-webmap)
- Next: /code-check branch, archive, PR
