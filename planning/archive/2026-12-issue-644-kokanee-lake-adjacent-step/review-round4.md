# /code-check round 4: branch 644 against merge-base 2ad13844, focus a67d66c3..b95312df

## Checklist read

- code-check-python.md: in full (no Python in this diff; nothing applies).
- code-check.md: the prose of every H3 under `## Mechanisms` that this diff's shape reaches, table rows skipped: "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "A wrapper's exit is not the work", "One fact derived twice". Not read in full: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "Restore the bug and prove the guard fires", "A shared working tree…", "Zero-length, empty, and unset…", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently" (8; index lines only). No standalone, security or spreadsheet heading applies.
- code-check-r.md: by heading, the index lines of all 136; full text read for none beyond the index (the R in this diff is two short evidence scripts reading CSVs with base R; checked against "`trace(exit =)` also fires when the function raises…", "`identical()` on two reader results…", "Postgres row order…" from their index lines; the trace one is an accepted tradeoff, README item 6).
- code-check-shell.md: index lines only (no shell changed since a67d66c3; `phase4_run.sh` was read in full as the source of the Phase 4 claims).
- code-check-spatial.md: index lines only; nothing applies.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** data-raw/logs/kokanee_connect_636/README.md:27 — "Fourteen builds under `default` through `data-raw/wsg_run_one.R`, one at a time, by `phase4_run.sh`" is above its source. `phase4_run.sh` sends TAKL through `data-raw/logs/kokanee_connect_636/build_whole.R` (`[ "$wsg" = TAKL ] && driver=$HERE/build_whole.R`), which writes its own working schema `zz644k_takl` and starts no stall sampler. 13 of the 14 builds went through `wsg_run_one.R`, not 14. The same sentence's population is restated at README:61 (item 6: "during a whole `wsg_run_one.R` build (`kotl_inplace.csv`, `phase4_trace.csv`)"), and `phase4_trace.csv` holds TAKL's 24 rows from the `build_whole.R` run. Round 3 saw TAKL's driver for item 6 (its enumeration row at review-round3.md:91) and called it holds; the new sentence at line 27 makes the count explicit and so makes it false. Name TAKL's driver and why (`working_takl` on the host is not this move's) in the Phase 4 paragraph, and widen item 6 to "a whole build (`wsg_run_one.R`, or `build_whole.R` for TAKL)".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/logs/kokanee_connect_636/README.md:61 — item 6 says to read a trace row "with its build's exit status (`phase4_builds.csv`)", and names `kotl_inplace.csv` as one of the two trace files; `phase4_builds.csv` has no row for KOTL's v0.60.1 build (it holds the 14 `phase4_run.sh` builds; KOTL's before is Phase 1's). The README's KOTL before numbers (27.07, 21.05) do have a committed success signal, the closed `log` row in `log_minutes.csv` (`date_end` set; a failed run leaves it NULL), so the numbers stand; the pointer just sends a reader to a file that cannot answer for one of the two traces it names. Name `log_minutes.csv`'s closed row as KOTL before's status, or scope the parenthesis to `phase4_trace.csv`.
  - **Rule:** code-check.md "A wrapper's exit is not the work"

## Enumeration

Set: every claim the Phase 4 additions make (README:19, README:25–52, NEWS:4, CLAUDE.md:22, CLAUDE.md:48, planning/backlog.md:290, `phase4_table.R`, `log_minutes.sql`), plus each round-3 claim whose text or source changed since a67d66c3 (the "21 to 146 min" range in four places, README:3's build commit, README:23's T source, README:19's "8 and 5 s", README:61 item 6). 44 claims.

| claim (short) | file:line | source checked | verdict |
|---|---|---|---|
| BABL whole build at the fix 6.99 min | README:19, :33; NEWS:4; CLAUDE:22 | `log_minutes.csv` zz644_after BABL 6.99 | holds |
| KOTL whole build at the fix 6.05 min | README:19, :32; NEWS:4; CLAUDE:22 | `log_minutes.csv` zz644_after KOTL 6.05 | holds |
| BABL at v0.60.1 135.94 min | README:33; NEWS:4; CLAUDE:22 | `log_minutes.csv` zz644_before BABL 135.94 | holds |
| KOTL at v0.60.1 27.07 min | README:23, :32; NEWS:4; CLAUDE:22 | `log_minutes.csv` zz644_before KOTL 27.07 | holds |
| KOTL v0.60.1 statement 21.05 min | README:23, :32 | `kotl_inplace.csv` spawn_insert 21.049 | holds |
| BABL v0.60.1 statement 126.69 / 126.7 min | README:33, :52 | `phase4_trace.csv` BABL 0.60.1 spawn_insert 126.686 | holds |
| KOTL at the fix statement 1.6 s | README:32 | `phase4_trace.csv` 0.027 min = 1.62 s | holds |
| BABL at the fix statement 6.5 s | README:33 | 0.109 min = 6.54 s | holds |
| 11 others' build minutes (UNRS 4.64 … BULL 4.47), each row | README:40–50 | `log_minutes.csv`; `Rscript phase4_table.R` reprints all 11 rows identically | holds (11 of 11) |
| 11 others' statement seconds (1.7 … 2.8), each row | README:40–50 | `phase4_trace.csv` KO spawn_insert, one per group | holds (11 of 11) |
| 11 others 2.76 to 8.77 min | NEWS:4; CLAUDE:22 | min STUL 2.76, max REVL 8.77 | holds |
| the 11 are the rest of the 13 the 2026-12-16 run lost | README:36; NEWS:4; CLAUDE:22 | #636 body lists 13; set minus KOTL, BABL equals the 11 built | holds |
| "Fourteen builds" | README:27 | `phase4_builds.csv` 14 rows | holds |
| … "through `data-raw/wsg_run_one.R`" | README:27 | `phase4_run.sh`: TAKL through `build_whole.R` | **fails** (13 of 14) |
| "one at a time" | README:27 | each `started_utc` equals the previous `ended_utc` | holds |
| "by `phase4_run.sh`" | README:27 | script writes the CSV; header and run order match | holds |
| "with the trace loaded" | README:27 | `R_PROFILE_USER=$HERE/trace_profile.R` on every build; 13 groups present in `phase4_trace.csv` (BABL both arms) | holds |
| no other client session active at any build's start | README:27 | `active_other_at_start` 0 in 14 of 14 | holds |
| host 1-minute load 6.4 to 9.7 | README:27 | `load1_at_start` min 6.43, max 9.70 | holds |
| exit status 0 for all | README:27 | `rc` 0 in 14 of 14 | holds |
| build minutes are each build's `log` row | README:27 | `log_minutes.sql` reads both schemas' `log`; 15 rows, each group/arm once | holds |
| "The fix" is fresh `9c47113c`, DESCRIPTION 0.61.2 | README:27 | fresh checkout `show 9c47113c:DESCRIPTION` Version 0.61.2; `fresh_sha` in `log_minutes.csv` and `fresh_git_sha` in `phase4_trace.csv` | holds (R/ differs from `fc5c1fde` by a comment only) |
| from a library holding fresh alone | README:27 | not recorded in a committed file | unverifiable; not flagged |
| link `0cb3621c`, except KOTL before `fdfaf941` | README:27 | `log_minutes.csv` `link_sha`: 14 rows `0cb3621c`, KOTL before `fdfaf941`; both ancestors of HEAD | holds |
| `R/` and `inst/` the same at both | README:27 | `git diff --stat fdfaf941 0cb3621c -- R inst` empty; whole diff is evidence and planning files only | holds |
| both builds at the fix within KOTL 9.6, BABL 13.8 min | README:35 | 6.05 < 9.6, 6.99 < 13.8 | holds |
| every persisted table of BABL and KOTL equal | README:35; CLAUDE:22 | `digest_compare.csv` 27 rows, `equal` TRUE in 27; `digest.R` covers every base table carrying `watershed_group_code` but `log*`; `lnk_persist_init()`'s tables all digested where they hold rows; merge `all = TRUE` would show a one-sided table | holds |
| 27 table-group digests | README:35 | 27 data rows | holds |
| the `log` tables left out | README:35 | `digest.R` `NOT LIKE 'log%%'` | holds |
| 11 others built under the provincial run's 60 min bound | README:36 | `bound_min` 60 for all after rows; #636 body: 2026-12-16 run at 60 min | holds |
| BABL before here: no other client at its start | README:52 | `active_other_at_start` 0 | holds |
| … against 145.7 min in its capture beside other sessions | README:52 | `capture_entry.csv` BABL default KO spawn_insert 145.684; the KOTL and BABL bcfishpass captures started 3 min after it (`active_other` 2) | holds |
| Phase 4's whole builds take 6.99 (BABL) and 6.05 (KOTL) | README:19 | `log_minutes.csv` | holds |
| statement now takes 8 and 5 s (BABL, KOTL) | README:19 | `equivalence` MATERIALIZED 7.8 s and 5.0 s (round 3) | holds; in-build at the fix is 6.5 and 1.6 s, the sentence names the standalone runs |
| "21 to 146 min in KOTL, SHUL and BABL" | NEWS:4; RUNBOOK:2448; CLAUDE:22; README answer | `kotl_inplace.csv` 21.049 … `capture_entry.csv` 145.684; new BABL in-build 126.686 inside the range | holds (round 3's re-check owed: done) |
| T = 27.07 min (KOTL in place) | README:23 | now `log_minutes.csv` 27.07 (was `zz644_before.log` only) | holds |
| link at `e3c160b7` for the builds | README:3 | `build_pre_connect.csv`; Phase 4's commits named at README:27 | holds for Phases 1–3; Phase 4 names its own |
| item 6: trace during a whole `wsg_run_one.R` build (`phase4_trace.csv`) | README:61 | TAKL's rows came from `build_whole.R` | **fails** for TAKL (finding 1) |
| item 6: read a row with its build's exit status (`phase4_builds.csv`) | README:61 | no KOTL-before row in `phase4_builds.csv`; closed `log` row in `log_minutes.csv` | **incomplete** (finding 2) |
| Superseded note: the cause was fresh's query plan | CLAUDE:48 | README "The answer", `plans/` | holds |
| Superseded note: BABL builds in 6.99 min at the fix | CLAUDE:48 | `log_minutes.csv` | holds |
| move 45 waiting on fresh's release, then Phase 5 pin | backlog:290 | `**waiting** on` form as rows 15, 17, 25; release not out | holds |
| `phase4_table.R` picks the right rows | phase4_table.R | arm from `fresh_version` (trace) and schema (log); `stopifnot` on rc, duplicate (wsg, arm) in both, and exactly one match per cell; output equals README tables byte for byte | holds |
| `log_minutes.sql` minutes = `date_end - date_start` | log_minutes.sql | matches `log_minutes.csv` | holds |
