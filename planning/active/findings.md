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


