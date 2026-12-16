## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of `## Mechanisms` read through "A guard that fails toward pass", "A fixture that cannot reach the failure mode" and the opening of "A proxy is not the property" (tables skipped); the remaining Mechanisms H3s ("Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "One fact derived twice" and the rest) checked against the diff from their index lines only. No `## Rules that stand alone` or `## Security` heading names a shape a planning-only diff uses.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read; the diff adds no R, shell or spatial code (planning markdown only).
- index, diff and changed files read from file.

## What was verified

- Parser: `backlog_moves.sh list` parses every Moves row, move 42 included (`open 42 #627 56: … N — sonnet`); `lanes` prints move 42 `FREE` against 15, 17, 25, 38, 40, 41 and no new `CLASH` or `UNKNOWN`; lane N is used by no other row; `tick #627` on a copy reads `TICKED move 42 (#627): batches 56` and changes exactly the two expected lines; `next` and `free` still name #608 first; `unplaced` over 623, 625, 626, 627 prints only #626 (accepted, left for the next pass) and #625 (this pass, provenance only).
- Code claims at `origin/main` 98975d2b (the branch's merge base): `R/lnk_stamp.R:140` is `bcfishobs_sha = NA_character_`; `R/lnk_log.R:358-363` defines `bcfp_model_version`, `bcfp_pin_source`, `bcfp_date_completed`; `R/lnk_artifact.R` declares `content_md5` for the `api` primitives (#465), and `R/lnk_log.R:466` carries `artifact_content_md5`; `R/lnk_preflight_vintage.R`, `data-raw/fwapg_load_capture.sh`, `data-raw/snapshot_bcfp.sh`, `data-raw/snapshot_bcfp_lib.sh` (`cabd_load()` at line 249) and `data-raw/artifact_record.R` all exist; `grep -c obstacles_sp R/lnk_pipeline_break.R` is 0. NEWS.md places #451, #446, #273 and #270 (with "Not yet run against a real load") in 0.82.0.
- Stale statements (a)-(g) are present in `research/upstream_input_provenance.md`: line 149 (bcfishobs row), line 145 (bcfishpass row without `bcfp_date_completed`), line 148 and line 92 ("load time and row count only"), line 147 (FWA `loader` rows "are link#270"), lines 163-164 (Related list), lines 139-141 (`R/lnk_pipeline_break.R:25` "still carries the wrong name"), line 14 (fwapg "0 ahead, 5 behind"); `**Verified:**` reads 2026-10-13. `research/README.md` has the file's row (line 61).
- Forks (GitHub compare API, 2026-12-15): fwapg `ahead 0 behind 1`; bcfishobs default branch `master`, parent `smnorris/bcfishobs` `main`, compare `identical`.
- Issues: #627 open, title "Backlog move 42: `research/upstream_input_provenance.md` re-read against the code", body carries no `#99901`; #623 open; #625 open; #626 created 2026-12-16T04:09Z, after the park commit 4c89c90e (2026-12-15T18:53Z), so "filed after the report" holds. Outside waits open: crate#66 (snapshot contract), fwapg#31 (drop frozen tables from load.sh), fresh#322 (`id_segment` at assignment), link#366, link#203.
- Placed count: frozen set lists 30 numbers; 6 umbrellas + 9 batched + 5 singles + 9 tracks + #625 = 30.
- Public text: crate, fwapg, bcfishobs, fresh and link are all PUBLIC; the added lines name no host, tunnel, port, local env file or private repo.

## Clean
No issues found.

Note, not a finding: #626 ("`lnk_presence(groups =)` ignores upper-case species codes silently") reads as the same defect family as #615 in batch 55 (move 41); the next pass may fold it there. The pass leaves it unplaced by the accepted decision.
