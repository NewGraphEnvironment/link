# Task: Habitat map tiles (#566)

**If we do it:** the published habitat root holds one PMTiles file per config under `tiles/v1/`, each listed in the manifest with its sources' md5s and build, so a map reads the published habitat as tiles. **If we never do:** `lnk_tiles_build()` exists and nothing published uses it, so a map has no tiles to read.

Re-scoped at the plan gate (owner, 2026-12-03) to a trial on BULK and MORR, published to a trial prefix; the province publish becomes its own issue.

## Context

As filed, #566 publishes one PMTiles file per config, for the whole province, into `s3://fresh-bc/habitat/fwa/v1/`. The owner wants a trial first: a few watershed groups, to get a handle on the tiles, readable over HTTP from a scratch prefix in the bucket.

What exploration found:
- The published root is a scheduled cloud run of all 241 groups (run ids `cyphersched202611141703-…`), exported 2026-11-14 at link 0.82.0. `access` arrived in 0.85.0 (2026-11-17), so that export has none, and nothing has been published since.
- m4's `fresh_default` holds the 2026-11-03 run (`20261103_163715-269b585a`, link `4dfbfa49`, clean, `acc-v5`, 241 groups). BULK has 42,458 segments and MORR 28,881 (71,339 together, the #335 spike's count). An export of them now carries `access` from `streams_access`.
- No code change is needed: `data-raw/habitat_publish.R` BUILD `--wsgs=BULK,MORR --tiles` into an empty root, then PUBLISH with `--target=` set to another prefix. A build logged before `streams_md5` reads "no digest", which is reported, not refused (`.lnk_export_streams_digest()`).
- A tiles entry must cover every part of its config, so a file covering only a few groups can never go into the published root. The trial stays out of `habitat/`.
- On m4: tippecanoe 2.79.0, GDAL 3.13.3 with the PMTiles driver, 103 GB of free disk, bucket versioning Enabled, and aws credentials that can write.

## Decided at the gate

- **The trial covers BULK and MORR, built locally on m4 from `fresh_default`, and is then published to a trial prefix** (owner, 2026-12-03, at this gate). That bucket write is on the owner's word, given by choosing this option. The province-wide publish into `habitat/fwa/v1` is not part of this work.
- **Trial target: `s3://fresh-bc/habitat-trial/fwa/v1`** (mechanism, decided here). It sits outside `habitat/`, so the published manifest, #548's future public grant and the lifecycle exclusion asked for `habitat/fwa/v1/tiles/` never cover it, and it can be deleted as a whole. Below the prefix it has the published root's layout, so a map uses the same relative keys.
- **Built from a clean worktree at `origin/main`**, never from this branch. PUBLISH refuses an export or tiles built from a dirty tree, and planning files would read dirty. The root sits outside every checkout.
- **#566's body is rewritten as the trial, and the province publish is filed as a new issue** from the draft below. Approving the plan approves that draft.
- No package code changes, so the PR states `Bump: none`.

## Phase 1: Build the trial locally

- [x] `git worktree add --detach ~/Projects/repo/link-566-build origin/main`; the root at `~/Projects/data/link_tiles_trial_566` (new, empty, outside any checkout)
- [x] From the build worktree: `Rscript data-raw/habitat_publish.R --root=<root> --configs=default:fresh_default --wsgs=BULK,MORR --tiles --report=<evidence>/report`, output to `data-raw/logs/tiles_trial_566/build.log`
- [x] Check the manifest's `tiles[]` entry (key `tiles/v1/config=default.pmtiles`, `features` 71,339, its sources equal to the root's parts, `build.link_dirty` false)
- [x] Read it back with GDAL at z14: distinct `(blue_line_key, downstream_route_measure)` against 71,339, with any missing segment shorter than one tile unit; `tippecanoe-decode --stats` for the largest tile
- [x] For each species, count `<sp>_access` (0/1/2) and `_spawning` / `_rearing` per group in the tiles against `fresh_default.streams_access` and `streams_habitat_<sp>` for BULK and MORR; they must be equal

## Phase 2: Publish to the trial prefix

- [x] `.lnk_publish_refusals()` on the root, locally, before any aws call: 0 refusals (added by the plan review)
- [x] `aws s3 ls s3://fresh-bc/habitat-trial/` shows nothing (no live manifest, so nothing is replaced)
- [x] From the build worktree: `LNK_PUBLISH=1 Rscript data-raw/habitat_publish.R --root=<root> --target=s3://fresh-bc/habitat-trial/fwa/v1`, output to `publish.log`. If `.lnk_publish_refusals()` refuses, stop and bring it to the owner (an `LNK_PUBLISH_ALLOW` reason is the owner's to give). If auto mode refuses the command, hand the owner the bare command to run.
- [x] Download the published tiles file and check its md5 against the published manifest's entry; check that the published manifest lists the entry with its sources' md5s, its build and a `version_id`
- [x] Read the tiles through a presigned URL (`aws s3 presign`) with GDAL's `/vsicurl/`: the layer and its feature count at z14 (added by the plan review; "readable over HTTP" means with a signed request while the prefix is private)

## Phase 3: Record and hand off

- [x] `data-raw/logs/tiles_trial_566/README.md`: Measurement (minutes, bytes, features, z14 read-back, access counts) and Evidence; home paths in the logs written as `~`
- [x] RUNBOOK §6d, "The tiles": a short paragraph on a trial (BUILD `--wsgs` into an empty root, PUBLISH to a prefix outside `habitat/`), and why a subset can never go to the published root
- [x] `CLAUDE.md` status block for #566
- [x] Rewrite #566's body as the trial (done when: the trial manifest lists the tiles entry; the downloaded file's md5 matches it) and file the province issue (draft below) with `track:habitat-map` and `track:wedzin-webmap`
- [x] `/code-check branch` (3 rounds and an enumeration of 52 claims); then `/planning-archive`, `/gh-pr-push` (body: `Closes #566`, `Bump: none`)

### Draft: new issue "Habitat map tiles for the province"

> **If we do it:** the published habitat root holds one PMTiles file per config under `tiles/v1/`, listed in the manifest with its sources' md5s and build, so a map reads the province as tiles. **If we never do:** only the BULK and MORR trial (#566) exists, at `s3://fresh-bc/habitat-trial/fwa/v1`.
>
> **Before it:** an export that carries `access` (the published root, exported 2026-11-14, predates it; #502's provincial builds or the next scheduled run); tippecanoe on the host that builds (about 30 min and 7 GB of temporary disk for the province); the lifecycle exclusion for `habitat/fwa/v1/tiles/` from the infrastructure repository (the bucket's top-level `tiles/` is another prefix) (#335's answer 4). A host whose builds are older than the published root's cannot BUILD `--tiles` into it: the export would put older builds in place of newer ones and PUBLISH refuses.
>
> **Done when:** the bucket's manifest lists a tiles entry for each published config; one tiles file read back from the bucket matches its entry's md5.
>
> **Waits on:** the operator's word for the PUBLISH. Relates to #335, #566.

## Owed at the end (reported, done after merge)

- [ ] Tell the Wedzin Kwa webmap (infrastructure repository) the trial's key and contract; a browser reads the private prefix only through a presigned URL, which expires in seven days at most (the bucket's CORS rule already allows GET and HEAD from any origin, code-check round 2)
- [ ] Delete `s3://fresh-bc/habitat-trial/` when the owner ends the trial: every object version (a pass over `list-object-versions`), since no noncurrent-expiry rule covers that prefix and `aws s3 rm --recursive` leaves the versions
- [ ] Drop the `link-566-build` worktree and the trial root on m4

## Validation

- [x] Tests pass (no package code changed; the suite is not re-run unless `/code-check` asks)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each step is proved: the counts in Phase 1 compare the tiles against the database rows the parts came from. Phase 2's read-back compares the bucket's bytes with the manifest. Both results go into the evidence README.
