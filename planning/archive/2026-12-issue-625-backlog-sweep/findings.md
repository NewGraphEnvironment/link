# Findings — Backlog sweep 2026-12-15 (#625)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## Frozen set

#83
#201
#203
#224
#270
#332
#366
#377
#410
#411
#418
#466
#487
#490
#491
#500
#502
#510
#537
#540
#577
#603
#608
#611
#615
#616
#617
#622
#623
#625

## Edits to `planning/backlog.md`

Drafted at the read against `origin/main` 98975d2b, with the Plan review's corrections folded in. `#99901` is
the umbrella's stand-in number; step 7 writes the filed number in its place.

1. A new `**Verified:**` paragraph, directly above the line opening "How to use this file":

**Verified:** 2026-12-15 against 30 open issues · **Produced by:** a read of the one open issue the file
did not place (#623) and its comments (none carried any); its premise against `origin/main` (98975d2b, link
0.111.0): `research/upstream_input_provenance.md`'s `**Verified:**` line reads 2026-10-13, and its table under
"What pins each input today" still says `bcfishobs_sha` pins the bcfishobs code, while `R/lnk_stamp.R` has set
that field to `NA` since #451 retired it, and `R/lnk_log.R` logs `bcfp_date_completed` (0.82.0, #446) beside
`bcfp_model_version` and `bcfp_pin_source`, which the table's bcfishpass row does not name; each fork's default branch read level with its upstream (fwapg `main` 0 commits ahead and 1 behind, where the file says 5 behind; bcfishobs `master` identical), while fwapg's `newgraph`, the base branch of its pull requests, read 313 ahead and bcfishobs's `nge-setup` 4 ahead, which the file's "zero local commits" does not allow for; the outside waits re-read: crate's snapshot contract (move 15), fwapg's decision on the default
downstream walk (#366) and fresh's move giving `id_segment` its identity at assignment (#203), all still open;
open work in crate, fwapg, bcfishobs and fresh on provenance and loading (`repo:NewGraphEnvironment/crate is:open
receipt`, `... snapshot`, `repo:NewGraphEnvironment/fwapg is:open load`, `repo:NewGraphEnvironment/bcfishobs
is:open`, `repo:NewGraphEnvironment/fresh is:open provenance`): crate's snapshot contract and its receipt
issues, and in fwapg an issue on dropping frozen tables from its loader, which could change the loader's URL
shapes the file tabulates, none of them a prerequisite for re-reading the file; the research check (2 files
flagged: `upstream_input_provenance.md` on age, whose issue #623 the last pass filed, and the 2026-05-11 parity
record on sections, a historical file move 24 left as it is) · the pass's own issue, #625 · one umbrella filed,
for move 42

2. A Moves row, directly below move 41's row (`| - [ ] 41 | #622 |`), so the free moves stay above move 40,
   which waits on move 38:

| - [ ] 42 | #99901 | 56: `research/upstream_input_provenance.md` re-read against the code (1 issue) | open | N | — | sonnet |

3. An `## Order` row, directly below batch 55's row (`| 55 | #622 |`):

| 56 | #99901 | `research/upstream_input_provenance.md` re-read against the code: #623 | 1 | — | likely | one research file read against the code that stamps and records each input (`R/lnk_stamp.R`, `R/lnk_log.R`, `R/lnk_artifact.R`, `R/lnk_preflight_vintage.R`, `data-raw/snapshot_bcfp.sh`, `data-raw/snapshot_bcfp_lib.sh`, `data-raw/artifact_record.R`, `data-raw/fwapg_load_capture.sh`), and its forks re-probed; no code moves |

4. A batch section, directly above `## Singles`:

### 56. `research/upstream_input_provenance.md` re-read against the code

- [ ] Carried by move 42, #99901

**Touches:** `research/upstream_input_provenance.md`, `research/README.md`

#623 (the research check flags the file on age: its `**Verified:**` line reads 2026-10-13). Re-read each
section against `origin/main` and the code it describes, all read only: `R/lnk_stamp.R`, `R/lnk_log.R`,
`R/lnk_artifact.R`, `R/lnk_preflight_vintage.R`, `data-raw/snapshot_bcfp.sh`, `data-raw/snapshot_bcfp_lib.sh`
(`cabd_load()`), `data-raw/artifact_record.R` and `data-raw/fwapg_load_capture.sh`. Revise each statement in
place (`research/README.md`'s row only if the file's scope moves), date the line per section, and read the new
text for host names before it is committed (the file already names hosts in its provenance lines). Stale at the
read (2026-12-15, against 98975d2b), each to be corrected and not only re-dated: (a) the bcfishobs row, since
`R/lnk_stamp.R` sets `bcfishobs_sha` to `NA` (#451 retired it); (b) the bcfishpass row, which does not name
`bcfp_date_completed` (0.82.0, #446); (c) the snapshot-primitives row, which gives the `api` inputs "load time
and row count only" while `R/lnk_artifact.R` records a `content_md5` for them (#465) and runs copy it as
`artifact_content_md5`; (d) the FWA row, since #270's wrapper `data-raw/fwapg_load_capture.sh` shipped in
0.82.0 and has not yet run against a real load; (e) the Related list, since #273's change detection shipped in
`R/lnk_preflight_vintage.R`; (f) the line saying `R/lnk_pipeline_break.R` still carries `fwa_obstacles_sp`,
which it no longer does; (g) the fork section, which gives fwapg as 0 ahead and 5 behind and says both forks carry zero local commits. At the read fwapg's default `main` was 0 ahead and 1 behind its upstream's `main`, and its `newgraph`, the base branch of all 22 of its closed pull requests, 313 ahead and 1 behind; bcfishobs's default `master` was identical to its upstream's `main` (`gh api repos/smnorris/bcfishobs/compare/main...NewGraphEnvironment:bcfishobs:master`), and its `nge-setup` 4 ahead. No gate: the file says what the code does, and nothing in it decides a rule. Done when (a)
to (g) are each corrected and the research check reads the file `OK`. No open move touches either file (moves
17 and 40 edit other files under `research/`).

## What the read measured

- Unplaced at the read: #623 and #625 (this pass), from `backlog_moves.sh unplaced`.
- #623's premise, against `origin/main` 98975d2b: `R/lnk_stamp.R:140` sets `bcfishobs_sha = NA_character_`
  (retired, #451); `R/lnk_log.R` defines `bcfp_pin_source` and `bcfp_date_completed`; the research file's
  table still reads "bcfishobs (the code) | `bcfishobs_sha` | yes since link#264".
- Fork divergence, 2026-12-15 (GitHub compare API): fwapg's default `main` 0 ahead, 1 behind its upstream's `main`; bcfishobs's default `master` identical to its upstream's `main` (a compare of `main` on both returns 404: compare `smnorris/bcfishobs` `main` with the fork's `master`). The working branches are not level (code-check round 3, confirmed by probe): fwapg's `newgraph`, the base branch of all 22 closed fwapg pull requests, 313 ahead and 1 behind upstream `main`; bcfishobs's `nge-setup` 4 ahead, 0 behind. Batch 56's (g) states only these measured compares: two rewordings that told the build which branch to compare, or where `fwapg_sha` comes from, each held for one route or one fork only (code-check rounds 4 and 5), so both were cut.
- The stale claims in `research/upstream_input_provenance.md`, (a) to (g) in batch 56, found by the Plan review
  and confirmed by probe: `R/lnk_stamp.R:140`; `R/lnk_log.R:363`; `R/lnk_artifact.R:36-38`;
  `data-raw/fwapg_load_capture.sh` present; `R/lnk_preflight_vintage.R` present;
  `grep -c obstacles_sp R/lnk_pipeline_break.R` is 0; the fork compares above.
- Outside waits re-read 2026-12-15: crate's table snapshot contract issue, fwapg's default-walk decision
  issue and fresh's `id_segment` move, all open.
- Research check: `upstream_input_provenance.md` FLAG age (verified 2026-10-13);
  `provincial_parity_2026_05_11.md` FLAG sections (historical, left as every pass has).
- Lanes over the draft: no new `CLASH` or `UNKNOWN`; move 42 `FREE` with 15, 17, 25, 38, 40, 41.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Batch 56's (g) found short of its source three times (code-check rounds 3, 4 and 5): a default-branch-only fork compare, then "the branch link's builds check out" for both forks, then `fwapg_sha` as the dispatcher's checkout | Cut to the measured compares (`skills/code-check`: a sentence found short again after one rewording is cut, not reworded); the passage is owed to the owner in the PR body, at the `/gh-pr-push` box in `task_plan.md` |
