# Enumeration ending the code-check loop for #566 (2026-12-04)

Round 3 found a defect inside round 2's fix (a presigned URL with no expiry),
so a quiet round could not end the loop (`/code-check` step 3). The mechanism
round 3 named: a sentence about an artifact was written from text one step
away from it (the plan, the plan review, a summary, a step's name) and kept
that text's scope. The candidate set is therefore every claim this branch
makes about an artifact: each sentence it wrote, in the evidence README, the
RUNBOOK bullet, the CLAUDE.md block, and the bodies of #566 and #577. Each
one is listed below with the artifact it was read from after round 3's fixes.
`ok` means read from the artifact.

## data-raw/logs/tiles_trial_566/README.md

| claim | artifact | verdict |
|---|---|---|
| m4, 2026-12-04 UTC, link `9950ec6e` (0.103.0), fresh 0.57.1, tippecanoe v2.79.0, GDAL 3.13.3 | the manifest's `build`, `packageVersion("fresh")`, `tippecanoe --version`, `ogrinfo --version` | ok |
| source run `20261103_163715-269b585a`, link 0.78.2, `acc-v5`, both groups | `fresh_default.log`, newest rows for BULK and MORR | ok |
| owner narrowed #566 at the plan gate, 2026-12-03 | this session's gate answer | ok |
| Files list (7 entries) | `ls data-raw/logs/tiles_trial_566` | ok |
| 2.8 min export and tiles; 7 parts, 9 provenance and bundle files | build.log "built 7 parts, 1 tiles and 9 provenance/bundle files in 2.8 mins" | ok |
| tiles step 0.3 min (load, GeoJSONSeq, tippecanoe) | build.log; the timer wraps `lnk_tiles_build()` (habitat_publish.R) | ok (round 1 relabel) |
| 71,339 segments, BULK 42,458, MORR 28,881 | `fresh_default.streams` counts; the manifest's `features` | ok |
| 20.1 MB, 20,123,118 bytes | the manifest; `head-object` | ok |
| read back at z14 71,339, missing 0 | check.txt | ok |
| 0 species columns differ, 7 species by 5 columns | check.txt (35 rows, "differences in all: 0") | ok |
| largest tile 62 KB (z8), 6,148 tiles at z14 | stats.txt (61,954 B at z8; z14 6148) | ok |
| PUBLISH 0.2 min, empty prefix | publish.log; `list-object-versions` before it gave 0 | ok |
| downloaded md5 equal to the manifest | readback.txt | ok |
| tiles carry `<sp>_access` 0/1/2; the export reads `streams_access`; the published root predates the column | check.txt values; `lnk_scenario_export.R`; the published manifest's `exported_by` 0.82.0 | ok |
| CM modelled in BULK only, MORR `cm_*` absent, never 0 | check.txt (MORR NA=28881 on every `cm_*`) | ok |
| matching the database does not test the model | what check.R compares | ok |
| dependency map and holders cover the province; per-group parts BULK and MORR only | trial manifest: `barrier_holders` 241, dependency map 2,211 rows over 208 groups, 4 per-group parts | ok |
| `lnk_downstream_load()` against this manifest would come up short; `id` reads `habitat/fwa/v1` | the manifest's `id`; the per-group parts list | ok |
| presigned URL reads it; unsigned read 403 | readback.txt | ok |
| CORS rule allows GET and HEAD from any origin | `get-bucket-cors` | ok (round 2 fix) |
| a presigned URL expires, seven days at most | SigV4 presign limit (604,800 s) | ok (round 3 fix) |
| #548's public read will cover `habitat/` only | RUNBOOK §6d, "Not yet" | ok |
| no noncurrent-expiry rule covers `habitat-trial/`; `aws s3 rm --recursive` leaves versions | `get-bucket-lifecycle-configuration` (literal prefixes; none matches) | ok |

## RUNBOOK §6d, "A trial of a few groups goes to a prefix of its own"

| claim | artifact | verdict |
|---|---|---|
| a tiles entry names every part of its config as its sources | `.lnk_manifest_tiles_stale()` | ok |
| BUILD `--configs --wsgs --tiles` into an empty root; PUBLISH with `--target=` | habitat_publish.R; this run | ok |
| an empty target has no live manifest, so nothing is compared or replaced | habitat_publish.R (head-object 404 skips the live block) | ok |
| a host whose builds are older than the published root's cannot BUILD `--tiles` into a copy of it | `.lnk_manifest_regressions()` (an older `date_start` under another run id) | ok |
| such a prefix is outside the noncurrent-expiry rule for `habitat/` | lifecycle rules | ok |
| BULK and MORR: 2.8 min, 20.1 MB, 0.2 min | build.log, publish.log | ok |

## CLAUDE.md, the 2026-12-04 block

| claim | artifact | verdict |
|---|---|---|
| narrowed at its plan gate (owner, 2026-12-03) | the gate answer | ok |
| the BUILD and PUBLISH commands, the worktree at `9950ec6e`, no code changed | build.log, publish.log, `git diff --stat` (no `R/`) | ok |
| 2.8 / 0.2 min, 71,339 segments, 20.1 MB, with `<sp>_access`; every segment matches; md5 equal | evidence files | ok |
| Owed: #577; webmap told the key; presigned URL expires; CORS present | #577; the bucket's CORS | ok (rounds 2 and 3 fixes) |
| published root is a scheduled cloud run of 241 groups, newer than m4's builds | the published manifest's runs; `fresh_default.log` | ok |
| the driver's BUILD always exports first; the regression judgement refuses older builds | habitat_publish.R; `.lnk_manifest_regressions()` | ok (round 1 fix) |
| `lnk_tiles_build()` tiles any catalog's parts; no driver mode adds tiles without exporting | `lnk_tiles_build()`; habitat_publish.R | ok |
| a subset of groups cannot be tiled into the published root | `.lnk_manifest_tiles_stale()` | ok |
| a build logged before `streams_md5` is reported "no digest", not refused; a moved `config_hash` ships no `config/` files | `.lnk_export_streams_digest()`; `lnk_scenario_export.R` bundle reason | ok (round 1 fix) |
| only named prefixes have a noncurrent rule; `transition-to-standard-ia` covers the bucket | lifecycle rules | ok |

## #566's body (rewritten)

| claim | artifact | verdict |
|---|---|---|
| a map can read the trial over HTTP, with a signed request while the prefix is private | readback.txt | ok (tightened during this enumeration) |
| scope, target, and #577 named | the gate answer; #577 | ok |
| the published root is a scheduled cloud run, 0.82.0, before `access`, newer than m4's builds | as above | ok |
| a tiles entry names every part of its config | `.lnk_manifest_tiles_stale()` | ok |
| BUILD and PUBLISH commands; no code change | the logs | ok |
| the three Done-when checks | check.txt, readback.txt, the published manifest | ok (all three hold) |
| Then: presigned URL expires; CORS present; delete every version | the bucket | ok (rounds 2 and 3 fixes) |

## #577's body (filed)

| claim | artifact | verdict |
|---|---|---|
| the published root (exported 2026-11-14) predates `access` | the published manifest | ok |
| about 30 min and 7 GB for a province tiles build | data-raw/logs/tiles_335/README.md | ok |
| the lifecycle exclusion is for `habitat/fwa/v1/tiles/`; top-level `tiles/` is another prefix | the bucket's listing and its `noncurrent-30d-tiles` rule | ok (round 3 fix) |
| older builds cannot BUILD `--tiles` into it; the export's regression judgement refuses, and PUBLISH again, short of `--replace` | `.lnk_manifest_regressions()`; habitat_publish.R | ok (round 3 fix, tightened here) |
| `lnk_tiles_build()` tiles any catalog's parts; no driver mode adds tiles without exporting | as above | ok |
| "#502's provincial builds, or the next scheduled run, would carry it" | conditional; cannot be read from this repo | not checkable, worded as a condition |

Nothing in the set sits above its artifact after round 3's fixes and the two
tightenings made here, so the loop ends on this enumeration: 52 claims.
