## Outcome

The owner narrowed #566 at its plan gate from the province-wide tiles publish to a trial: BULK and MORR, built on m4 from `fresh_default` with `habitat_publish.R` BUILD `--wsgs=BULK,MORR --tiles` from a clean worktree at `origin/main` (`9950ec6e`, 0.103.0), then published to `s3://fresh-bc/habitat-trial/fwa/v1`, a prefix outside the published root. No code changed. Exploration showed the published root is a scheduled cloud run exported 2026-11-14 by 0.82.0 (before `access`), newer than m4's 2026-11-03 builds, so the driver's BUILD `--tiles` into a copy of it would be refused; and a tiles entry names every part of its config, so a few groups' tiles can only live in a root of their own. The province publish is #577. The code review took three rounds and ended on an enumeration of 52 claims: each round found prose written from the plan or its review rather than read from the artifact (CORS was already set on the bucket; a presigned URL expires; the lifecycle exclusion's prefix is `habitat/fwa/v1/tiles/`, not the top-level `tiles/`).

## Measurement

BUILD 2.8 min (7 parts, 9 provenance and bundle files; the tiles step 0.3 min); 71,339 segments in 20.1 MB; read back at z14 every segment present and every species column (7 species, 5 columns) equal to `fresh_default`; largest tile 62 KB (z8). PUBLISH 0.2 min to an empty prefix; the downloaded file's md5 equals its manifest entry; a presigned GDAL read works and an unsigned read is 403. The trial's tiles carry `<sp>_access`, which the published root cannot. Details: `data-raw/logs/tiles_trial_566/README.md`.

## Evidence

`data-raw/logs/tiles_trial_566/`

## Owed

- [ ] Tell the Wedzin Kwa webmap (infrastructure repository) the trial's key and contract; a browser reads the private prefix only through a presigned URL, which expires in seven days at most (the bucket's CORS rule already allows GET and HEAD from any origin, code-check round 2)
- [ ] Delete `s3://fresh-bc/habitat-trial/` when the owner ends the trial: every object version (a pass over `list-object-versions`), since no noncurrent-expiry rule covers that prefix and `aws s3 rm --recursive` leaves the versions
- [ ] Drop the `link-566-build` worktree and the trial root on m4

Closed by: the pull request for branch 566-habitat-map-tiles
