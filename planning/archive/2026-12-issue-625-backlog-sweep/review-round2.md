## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every `## Mechanisms` H3 read through "A fix lands in one of two callers that share a harness" (tables skipped); the remaining Mechanisms H3s ("Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice") checked from their index lines only. No `## Rules that stand alone` or `## Security` heading names a shape a planning-only diff uses; 0 read.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: 0 headings read; the diff adds no R, shell or spatial code (planning markdown only).
- index, diff and changed files read from file.

## What was verified (independently of round 1)

- Parser: `backlog_moves.sh list` parses move 42 (`open 42 #627 … N — sonnet`); `free` lists #608, #622, #627 on lanes E, M, N; `next` still names #608; `lanes` prints move 42 `FREE` with 15, 17, 25, 38, 40, 41, and the only `CLASH` lines (17/40, 25/40, 38/40) predate this diff and are covered by `waits on`; `tick #627` on a scratch copy reads `TICKED move 42 (#627): batches 56` and changes 2 lines.
- Frozen set: 30 numbers in `findings.md`; `gh issue list --state open` today is exactly the frozen set plus #626 and #627, so no frozen issue closed (progress.md's step-5 claim holds). The placed-count categories check out: #491 in batch 23 (#500), #490 and #510 in batch 25 (#502), #201 and #83 in batch 34 (#537; also named in ticked batch 16, but as split out to move 25, so not left open in a ticked batch), #603 in 51, #611 in 54, #615 in 55, #623 in 56; the five singles and nine track issues are each named in their sections.
- Issue numbers: #451 (bcfishobs checkout commit retired), #446 (bcfp reference pin), #465 (input snapshots), #270 (load.sh capture, open), #273 (vintage gate change detection), #623, #625, #626, #627, #366 and #203 each name what the sentence says. #623 has 0 comments and was created in the same minute as #622, the last pass's umbrella; #626 was created 2026-12-16T04:09Z, after the park commit. #627's body's batch paragraph equals batch 56's prose byte for byte (bar the trailing newline).
- Code at 98975d2b (link 0.111.0, still origin/main's tip): `R/lnk_stamp.R:140` `bcfishobs_sha = NA_character_`; `R/lnk_log.R` defines `bcfp_model_version`, `bcfp_pin_source`, `bcfp_date_completed` and copies `a.content_md5` into `artifact_content_md5`; `R/lnk_artifact.R` declares `content_md5` for the `api` primitives (#465); `grep -c obstacles R/lnk_pipeline_break.R` is 0; the five other named files exist and `cabd_load()` is in `data-raw/snapshot_bcfp_lib.sh`. NEWS places #451, #446, #273 and #270 ("Not yet run against a real load") under 0.82.0.
- Research file: stale statements (a) to (g) are each present (bcfishobs row; bcfishpass row naming no `bcfp_date_completed`; "load time and row count only"; FWA `loader` rows "are link#270"; Related list #270/#273 as future work; the `R/lnk_pipeline_break.R:25` line; fwapg "0 ahead, 5 behind"); `**Verified:**` reads 2026-10-13.
- Forks: fwapg's default branch is `main` (parent smnorris/fwapg `main`), compare 0 ahead, 1 behind; bcfishobs's default is `master`, parent `main`, the batch's exact `gh api … compare/main...NewGraphEnvironment:bcfishobs:master` reads identical.
- Outside waits: crate#66 open; #366 waits on fwapg#36 ("Decide the default downstream walk"), open; fresh#322 (`id_segment` at assignment) open.
- The Verified paragraph's five searches, re-run: crate receipt (6 issues) and snapshot (#66 among 4), fwapg load (#31 is the frozen-tables loader issue), bcfishobs (2 open, neither on provenance), fresh provenance (#275, on pipeline cost records, not input provenance). The paragraph's reading of them holds.
- Open moves' Touches: no open or waiting move names `research/upstream_input_provenance.md` or `research/README.md`; move 17 (batch 25) names `research/study_area_run.md` and move 40 (batch 54) `research/bcfp_table_map.md`, as the text says.
- Internal consistency: the Moves row, Order row, batch section, umbrella #627 and task_plan.md agree on move 42, batch 56, #623, lane N, no waits, `sonnet`, headless `likely`, no gate, the eight read-only files and the (a)-(g) list.
- Public text: no host, tunnel, port, local env file or private repo in any added line.

## Clean
No issues found.

index, diff and changed files read from file
