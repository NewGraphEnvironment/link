# Findings — re-read of upstream_input_provenance.md (#627)

## Issue context

**If we do it:** `research/upstream_input_provenance.md` says what pins each upstream input as the code does today, with a current `**Verified:**` date, and the research check stops flagging it at every backlog pass. **If we never do:** the file keeps telling a reader that `bcfishobs_sha` pins the bcfishobs code, which 0.82.0 retired, and is flagged on age at every pass.

This is move 42 of `planning/backlog.md` (#625's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 42, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 56: `research/upstream_input_provenance.md` re-read against the code

**Why here:** #623 (the research check flags the file on age: its `**Verified:**` line reads 2026-10-13). Re-read each section against `origin/main` and the code it describes, all read only: `R/lnk_stamp.R`, `R/lnk_log.R`, `R/lnk_artifact.R`, `R/lnk_preflight_vintage.R`, `data-raw/snapshot_bcfp.sh`, `data-raw/snapshot_bcfp_lib.sh` (`cabd_load()`), `data-raw/artifact_record.R` and `data-raw/fwapg_load_capture.sh`. Revise each statement in place (`research/README.md`'s row only if the file's scope moves), date the line per section, and read the new text for host names before it is committed (the file already names hosts in its provenance lines). Stale at the read (2026-12-15, against 98975d2b), each to be corrected and not only re-dated: (a) the bcfishobs row, since `R/lnk_stamp.R` sets `bcfishobs_sha` to `NA` (#451 retired it); (b) the bcfishpass row, which does not name `bcfp_date_completed` (0.82.0, #446); (c) the snapshot-primitives row, which gives the `api` inputs "load time and row count only" while `R/lnk_artifact.R` records a `content_md5` for them (#465) and runs copy it as `artifact_content_md5`; (d) the FWA row, since #270's wrapper `data-raw/fwapg_load_capture.sh` shipped in 0.82.0 and has not yet run against a real load; (e) the Related list, since #273's change detection shipped in `R/lnk_preflight_vintage.R`; (f) the line saying `R/lnk_pipeline_break.R` still carries `fwa_obstacles_sp`, which it no longer does; (g) the fork section, which gives fwapg as 0 ahead and 5 behind and says both forks carry zero local commits. At the read fwapg's default `main` was 0 ahead and 1 behind its upstream's `main`, and its `newgraph`, the base branch of all 22 of its closed pull requests, 313 ahead and 1 behind; bcfishobs's default `master` was identical to its upstream's `main` (`gh api repos/smnorris/bcfishobs/compare/main...NewGraphEnvironment:bcfishobs:master`), and its `nge-setup` 4 ahead. No gate: the file says what the code does, and nothing in it decides a rule. Done when (a) to (g) are each corrected and the research check reads the file `OK`. No open move touches either file (moves 17 and 40 edit other files under `research/`).

**Touches:** `research/upstream_input_provenance.md`, `research/README.md` (its row only if the file's scope moves)

**Decided at the gate:** nothing; the batch has no gate.

| issue | title |
|---|---|
| #623 | Re-verify `research/upstream_input_provenance.md` |



## Claim by evidence (2026-12-19, against 60fd67d5, link 0.112.3)

| claim in the research file | checked against |
|---|---|
| fork table | `gh api repos/smnorris/<repo>/compare/main...<owner>:<branch>` for the four branches |
| 10 of 11 recorded `fwapg_sha` not in upstream `main` | the same compare per SHA found under `data-raw/logs/`; only `e6e1eb0` reads `behind` |
| object headers, `?versionId=`, `AccessDenied`, `log.json` 404 | `curl` against the public bucket |
| URL table, discharge row included | `HEAD` of each filled cell; `load.sh` on fwapg `main` |
| vintages; 252 objects with a version id | `HEAD` of the 246 per-group objects and the six whole-table files |
| GDAL sends `?versionId=` on every GET | `CPL_CURL_VERBOSE=YES ogrinfo`, GDAL 3.13.3 (1 HEAD, 3 GET; bad id 404) |
| unpinned load noted on the row | `artifact_head()` in `data-raw/snapshot_bcfp.sh` |
| probe keeps an earlier probe naming another version | the `ON CONFLICT` clause in `lnk_artifact_record()` |
| change detection on ETag; FWA not in the gate | `lnk_preflight_vintage()`, `.lnk_vintage_primitives()` |
| PSCIS and CABD send no version header | response headers of the CABD query and one WFS `GetFeature` |
| catalogue stamps | `package_search?q=pscis` |
| `content_md5` for `api` loader rows; column order | `lnk_artifact_record()`, `.lnk_table_content_md5()`, `cabd_load()`, `wfs_load()` |
| bcfp pin rule | `.lnk_bcfp_log_current()`, `study_area_run.sh` pre-flight |
| observations named by version id, required per finished group | `data-raw/study_area_verify.sql` |
| FWA wrapper not run against a real load | `NEWS.md` 0.82.0, #270 open, no trace under `data-raw/logs/fwapg_load/` |

## Found beyond the issue's list

- The fork counts were the smaller error: `fwapg_sha` "resolvable only because the fork is 0-ahead" was wrong, since builds stamp commits from branches upstream does not hold.
- The URL table lacked `fwa_stream_networks_discharge`, a primitive since #286.
- "Two consequences" introduced a list of one.

## Seen and left (code, out of scope)

- `lnk_artifact_record()`'s roxygen says "A probe never overwrites a `loader` row". Its `ON CONFLICT` clause replaces an FWA `loader` row when the row count changed, from a probe as well as a loader. Draft an issue for the owner; no R change here.
