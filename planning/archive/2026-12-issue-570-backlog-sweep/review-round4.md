## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14 sections, table rows skipped); "A fix lands in one of two callers that share a harness", "A guard's scope, escape hatches, and remedies", "Verification that reads its own output" and "One fact derived twice" read closely. No standalone rule read (the diff is planning text and runs nothing); every other heading unread.
- code-check-r.md: no heading read (the diff writes no R; the scripts its steps name, `data-raw/wsg_species_presence_check.R`, `data-raw/observations_link_check.R`, `data-raw/regen_provenance.R` (by grep) and `R/lnk_aggregate.R`, were read on `origin/main` directly); all headings unread.
- code-check-shell.md: no heading read; the diff runs no shell (all headings unread).
- code-check-spatial.md: no heading read; nothing spatial in the diff (all headings unread).

## Round 3's fixes, checked

1. `--evidence=data-raw/logs/presence_check_402/evidence` (backlog lines 749-750, #572 "Why here"): correct against `origin/main:data-raw/wsg_species_presence_check.R`. `--evidence` is in `known` (line 49), `dir_evidence <- arg("evidence", file.path(dir_out, "evidence"))` (line 67), the script reads `hist_zones.csv` (lines 117-121) and `stamp.txt` (the stamp's `evidence:` line) from it and writes nothing there; both files exist on `origin/main`. Outputs go only to `--out`; `--seed-tracker` is absent, so the tracker is not written (the hand edit of DUNC's story stands, and the parenthetical holds either way: the row is `keep`, tracker line 63). The parenthetical "the script stops without it" is true (line 119).
2. "February 2009 by their estimate" (backlog line 743): matches #572 "The sighting" and #570 answer 1. No copy in `planning/backlog.md`, #572, #542, #571, #502 or #553 still says "about 15 years ago" or that the details are awaited. The tracker story (line 63, "about 15 years ago") is on move 32's Touches line and edited by hand there.
3. #542's "First row" section now says the details were given at #570's gate and that #572 carries them and puts the species code to its plan gate: agrees with #572 and the backlog.

Remaining stale copies are in accepted history only: `task_plan.md` lines 35, 40, 84 and 106 (the report, its umbrella drafts and the backlog draft) and `findings.md` line 13 (the read-time log), none of which a move's plan reads (`/planning-init #572` reads #572 and #542); `CLAUDE.md`'s #552 "Owed" line is accepted as stated.

## Batch 42 and batch 41 steps, against origin/main

- The species-code premise: `species_pooling.csv` folds only `CCT`, `ACT` and `CT/RB` into CT, never WCT; `default`'s presence copy marks DUNC `ct` and `wct` present (no overlay row for DUNC); `presence_check_402/cells.csv` reads DUNC CT `present_unsupported` with 0 counting records and DUNC WCT 9. So "a WCT row leaves DUNC CT with no counting record" holds.
- Checksums written directly: `config.yaml` lines 298-302 carry `checksum` and `shape_checksum` for `overrides/observations_link.csv`; `shape_checksum` is the header's, so it does not move with a row, and writing it is a no-op, not a defect.
- A row moves no token: RUNBOOK §6b "What gets no token" names `observations_link.csv`, and §7 "Link's own records" says so; no `vocabulary.csv` edit is owed.
- Batch 41: `R/lnk_aggregate.R` holds `ref.linear_feature_id = p.ref_lfid AND` in `upstream_where` and `lnk_agg_pts` picks the highest start then the lowest id; fresh releases v0.57.2, v0.57.3 and v0.58.0 exist (v0.58.0 latest); DESCRIPTION pins `fresh (>= 0.57.0)` and `@v0.57.0`.
- Parser: `next` prints `/planning-init #571`; `tick` on a copy ticks move 31 (batch 41) and move 32 (batch 42) cleanly; `lanes` prints no UNKNOWN; move 17 waits on 31 and 32, move 29 on 31 and 32, move 32 on 31.

Not findings, noted for the move: `data-raw/observations_link_check.R` needs `--config=default` (batch 42 writes "run on it" without it; the script stops at once with its own usage line, so nothing runs wrong), and it connects through `lnk_db_conn()` (`PG*`), while the presence check hard-codes the local docker fwapg and reads `fresh_default.barriers` for its measures, so both should be run on a host whose `PG*` names that database and whose `fresh_default` holds a provincial build.

## Clean

No issues found.

index, diff and changed files read from file
