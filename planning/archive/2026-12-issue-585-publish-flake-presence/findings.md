# Findings — Backlog move 35: The publish test's flake, and research/species_presence.md under the limit (#585)

## Issue context

**If we do it:** a red publish test means the publish refusal broke, not the stub storage, and `research/species_presence.md` is a current statement under the research check's limits before kokanee's return adds to it. **If we never do:** a comparison run can show one failure that belongs to neither side, and the research file is flagged on every pass.

Backlog move 35 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 35.

### Batch 45: The publish test's flake

**Why here:** cheap, and a test that guards PUBLISH should fail only when PUBLISH does.
**Touches:** `tests/testthat/test-lnk_publish.R`, `tests/testthat/fixtures/publish_488/aws`
**Decided at the gate:** nothing to decide. Run the file in a loop with the stub's log kept and find whether the failing run's first publish reached the stub; a cause in the publish driver is a defect, said so before it is fixed.

| issue | title |
|---|---|
| #575 | test-lnk_publish.R: 'refuses to fill a published tiles key' flaked once against the stub S3 |

### Batch 46: `research/species_presence.md` under the limit

**Why here:** one research check; before move 29 adds kokanee's story to the file, so move 29 waits on this move.
**Touches:** `research/species_presence.md`, `research/README.md`, `data-raw/wsg_species_presence_map.R`, `data-raw/logs/presence_range_515/README.md`, and the repo's CLAUDE.md status blocks
**Decided at the gate:** nothing to decide. Revise each finding in place and delete what a later one superseded; `data-raw/wsg_species_presence_map.R`, `data-raw/logs/presence_range_515/README.md` and the CLAUDE.md status blocks cite its sections by heading, so each citation follows its heading.

| issue | title |
|---|---|
| #582 | Consolidate `research/species_presence.md` |

## Exploration (2026-12-05, at `ea11aec8`)

### Batch 45

- #575: on 2026-12-03 at `143ab167`, the first publish of "PUBLISH refuses to fill a published tiles key under another contract" exited 1 once (4 expectations failed), then passed 105 of 105 over three reruns. Cause unknown; the issue suggests a stub start-up race or a port or temp-path collision.
- The test (`tests/testthat/test-lnk_publish.R` lines 401-416) asserts `expect_equal(run_publish(root)$status, 0L)` with no `info`, so the failing run's output was discarded. The tiles test at line 345 already passes `info = r$out`.
- `run_publish()` (lines 216-225) runs `data-raw/habitat_publish.R` in a child `Rscript` with `LNK_PUBLISH_JOBS = "2"`; `.lnk_publish_run()` (`R/lnk_publish.R` lines 148-165) starts a `parallel::makePSOCKcluster(n)` for any `jobs > 1`. A PSOCK cluster listens on a random port; under other R work (the flake came during a fresh-against-fresh comparison run) a port or start-up race is a candidate, untested.
- `stub_aws()` (lines 87-98) keeps the bucket in a `withr::local_tempdir()` with `bin/aws` (a Python stub, `fixtures/publish_488/aws`) on `PATH`; the stub logs each call to `log.jsonl` under a lock.
- `R/lnk_publish.R` maps `none` in `data-raw/pretest_inputs.csv` (row 99); tests and `research/` are outside `PRETEST_LINK_PATHS`, so neither batch voids a pre-run gate record unless a fix lands elsewhere in `R/`.

### Batch 46

- `research_check.sh research/species_presence.md`: `words=3093 sections=0 verified=2026-11-29 FLAG words`.
- Sections: What a presence cell decides; The rule; What it found; What the check does not count; Measures before a record counts; The first review (2026-11-01); The second review (2026-11-23); The six cells left to the literature (2026-11-29); The tracker; Lifts are a separate threshold.
- Heading citations outside the archive: `CLAUDE.md` line 127 ("The six cells left to the literature"), 493 ("The first review"), 517 ("Measures before a record counts"); `data-raw/wsg_species_presence_map.R` line 19 ("The first review"); `data-raw/logs/presence_range_515/README.md` line 7 ("The six cells left to the literature"). File-only citations: `RUNBOOK.md` line 846, `NEWS.md` line 80, `research/README.md` line 50.
- Superseded statements spotted: the first review's DV VICT removal (reversed by the second review); "TURN ST waits for the Mackenzie literature" (TURN ST `keep`, #515); "held, CT in CLRH and DUNC" (`keep`, #515); "deferred, the kokanee and rainbow cells" (rainbow decided by the second review); "eight BT cells resting on DV records and two CT cells waited" (second review); the Measures section's "Not yet done", in part (#515 read the generalized ranges layer).
- **Not superseded (corrected after the Plan review, `review-plan.md` B1):** "Okanagan and Similkameen steelhead and the four Yukon cells wait for the literature" still holds. OKAN ST, SIML ST, ATLL CH, KUSR CH, TESR CM, TUTR ST are `keep`, #402, 2026-11-01, their stories "left unmarked until the literature review; it may add this cell"; the Mackenzie salmon stories say the same. #515 settled only RB in CRYL, UFRT, TUTR, ST in TURN, and CT in CLRH and DUNC.
- Tracker decision counts at `ea11aec8`: `add` 121 (#402); `keep` 80 (#402) + 6 (#515); `remove` 9 (#402) + 2 (#497); `pending` 138 (#516). The current flag count is a check-run measurement: `data-raw/logs/presence_check_542/stamp.txt` (2026-12-04), 223 flagged.

### Batch 45, after the Plan review

- "4 expectations failed" means the first publish exited non-zero and the second then passed: the refusal the test asserts needs a live manifest (`R/lnk_tiles_build.R` 535-551, `data-raw/habitat_publish.R` 190-199). So the first publish failed at or before its manifest put, transiently.
- The three pre-pool aws calls run in-process (`R/lnk_publish.R` 153-154; `habitat_publish.R` 175, 190, 219); the pool starts only at the puts (272). The PSOCK master port is `11000 + 1000 * ((runif + time/300) %% 1)` unless `R_PARALLEL_PORT` is set (`parallel:::initDefaultClusterOptions`, probed).
- Nine asserted publish statuses lack their output: lines 258, 386, 405, 430 and 278, 290, 394, 413, 437 (probed by grep).

## Batch 46: every claim in the old file, before the rewrite (2026-12-06)

Start: `research_check.sh research/species_presence.md` → `words=3093 sections=0 verified=2026-11-29 FLAG words`.

Counts re-read today: tracker 356 rows (`add` 121: 111 at 2026-11-01, 10 at 2026-11-23; `keep` 80 #402 (76 + 4 at 2026-11-23) + 6 #515; `remove` 9 #402 + 2 #497; `pending` 138 #516). Overlay 136 rows: 119 added, 11 removed (9 #402, 2 #497), 2 kept absent against the copy (LARL GR, UTRE CH), 4 `ko`. Two adds agree with the copy and have no row (QUES ST, VICT DV). The 2026-12-04 check's 223 flags join the tracker as 79 `keep` #402 + 6 `keep` #515 + 138 `pending`.

Stories naming a literature review: OKAN ST, SIML ST, ATLL CH, KUSR CH, TESR CM, TUTR ST ("left unmarked until the literature review"); BEAV CM, LIAR CM, LMUS CM, ULRD CH, ULRD CM ("the literature review may revise it"). Filed as #590 (owner's answer (b)). E-Fauna: no file outside the #402 archive's plan mentions it, so it was not done.

| section | claim | verdict |
|---|---|---|
| header | Verified 2026-11-29, counts, issues, producers | revised: dated 2026-12-06, which counts re-read and which dated; Status no longer "see the three review sections" |
| What a presence cell decides | table shape 246 × 13, `notes` | kept |
| | overlay 136 rows "this review's decisions, LARL GR and the `ko` column" | superseded: 119 added, 11 removed, LARL GR and UTRE CH kept absent, 4 `ko` |
| | modelled species, KO paused; CT/DV marks | kept |
| | read as written / promoted for breaks only | kept |
| | two ways a cell can be wrong | kept |
| The rule | 1950 floor; five-record first answer | kept |
| | five record tests (aliases, exclusions, releases with 74,495 / 75,739, date, pooling) | kept |
| | check reports promotion beside each cell | kept |
| What it found | first-run table (351 of 3,198) | kept as the first run's measurement |
| | 24 present, no record (UDEN, KTSU, releases 8, undated 4, LPRO 90 releases) | kept |
| | 327 absent: 82 / 89 / 156; 238 since 1990; kokanee 137, median 11, 92 of 156, 52 with releases | kept (move 29 builds on them) |
| | 114 promoted, "32 PK, 34 SK, 17 CM, 17 CO, 12 CH, 2 CT" | cut as restating: the table's last column |
| | steelhead 34 unpromoted, 17 single | kept |
| | Mackenzie 29 flags, 7 salmon/steelhead | kept |
| | BT's 8 rest on pooled DV | cut as restating: "Measures" paragraph and the table's BT row |
| What the check does not count | 132,502 records, 157 codes; alias table | kept as the first run's |
| | Since #470 aliases counted; FINA ST, UFRT ST, MFRA BT, VICT DV | kept |
| Measures | operator's first look; measure not judge | kept, shortened |
| | measures table | kept |
| | recall: 67, 36, 21 (10), 6, 46, 21 | kept |
| | flagged cells: 117 / 94; 168: 12 (6), 21, 59, 22 (11/7/4); KO 123 lake, 15; 319 of 351, 32 | kept |
| | KO: 3,374 records, 42 no lake, 15 of 140 (in the table) | kept |
| | "Not yet done": McPhail 2007, Watersheds layer (codes 1, 2, 8 overwritten), E-Fauna, native table | superseded in part: McPhail and Carveth (1993) and the generalized layer read for the six #515 cells; McPhail (2007) not in the library; Watersheds layer not read (custom download), its codes overwritten from the records (#516 cites this); neither layer independent; E-Fauna not done; no native table |
| First review | operator set the rules, batches, provisional, session log path | kept, in the merged section |
| | barrier rule: 216 records, 5 of 37; nearest only; 50; gradient kept 1,004 (613 coho); 36 of 37 under every barrier | kept |
| | elevation: no rule; 19 above 1,400 m: 16 Sustut, KOTL ST, MESI SK, GUIC CH | kept |
| | 168 cells: strong 39, some 55 (six to recheck), one site 50 (17 / 10 listed / 23) | kept |
| | Columbia, Mackenzie, Yukon 20 unmarked; OKAN/SIML ST and four Yukon wait for the literature | kept, naming #590 and the five Mackenzie salmon cells |
| | no records left 4; "TURN ST waits for the Mackenzie literature" | superseded: TURN ST `keep`, #515 |
| | five-record bar dropped | kept |
| | GR LARL, ten WCT unmarked | kept |
| | "eight BT cells resting on DV and two CT cells waited" | superseded: second review (BT added in CHIL, CLWR, EUCH, LKEC, LSAL, MUSK, SALR, STUL; CT FINL, LOMI kept absent) |
| | 24 present without record: removed UDEN six and four stocked (CT THOM, LNTH, DV VICT, GR BULL) | kept, DV VICT revised (re-added 2026-11-23) |
| | kept KTSU, undated BT/DV, UEUT CT, three with none | kept |
| | "held, CT in CLRH and DUNC" | superseded: `keep`, #515 |
| | "deferred, the kokanee and rainbow cells" | superseded for rainbow (second review); kokanee kept as #516 |
| | three misplaced records in `observation_exclusions_link.csv` | kept |
| Second review | ST/SST/WST as RB, never RB as ST; 58 %, 348 | kept |
| | five new cells flagged | cut: a check-run detail the tracker rows now carry |
| | added BT (eight on DV, MFRA on ABT), DV VICT | kept |
| | removed RB LPRO, UPET; LPRO via `ct_dv_rb` | kept |
| | kept absent CT FINL, LOMI, ST FINA, UFRT | kept |
| | "left to the literature (#515)": six cells | superseded: settled by #515 (next row) |
| | kokanee 138 wait (#516) | kept |
| | "223: 79 keep, 138 kokanee and 6 on #515" | superseded: 223 at 2026-12-04 = 85 `keep` (79 #402, 6 #515) + 138 `pending` |
| Six cells | all keep the copy's value, no overlay row, no token | kept |
| | sources, the upper Liard disagreement, CRYL one 1985 lake record | kept |
| | WCT core in CLRH and DUNC | kept |
| | Duncan sighting `lnk_000001`, 780 m, 910 m barrier, DUNC WCT 9 → 10, CT rests on copy and literature, 1913 release | kept, shortened |
| The tracker | 356 rows, columns, the check's refresh rule, overlay carries decisions, `acc` token | kept |
| | not declared under `files:`, why | kept |
| Lifts | threshold 2 / 1, `lift_floor`, `bcfishpass` 5 strict, #427 counts, BT lifts count DV only where pooled | kept |

## Batch 45: the loops, and the cause (2026-12-06, m4)

**Setup.** One run of `test-lnk_publish.R` is 13 child publishes, 28.6 s (`NOT_CRAN=true`, `R_LIBS=~/Projects/repo/.rlib-564-v0580`, since m4's shared library holds fresh below the 0.58.0 floor). The loops ran in a detached worktree of `f38dc732` whose `run_publish()` copies each publish's output, status, stub log and stub listing to `<scratch>/loop-<id>/run-<n>/pub-<k>/` (driver: `loop.sh <id> <deadline>`, counts per run in `counts.tsv`, a `ps` snapshot every tenth run in `ps.txt`). Ollama (pid 1725) listens on `127.0.0.1:11434` on this Mac throughout; other Claude sessions ran beside the loops (load average 2.3 to 4.9).

**Reproduced without forcing, under load, in the first ten runs (loop A: A1 and A2 at once).**

- **A1 run 3, pub-06** ("PUBLISH puts tiles before the manifest..."): `checks:` line at 10:38:23, then `Error in parallel::makePSOCKcluster(n): Cluster setup failed. 2 of 2 workers failed to connect.` at 10:42:23 (two `setup_timeout`s of 120 s). Stub log: `get-bucket-versioning`, `head-object`, `list-objects-v2`, no put. While it hung, `lsof` showed the master on `TCP *:11434 (LISTEN)` beside Ollama's `127.0.0.1:11434 (LISTEN)`, and no worker alive: parallel's random master port (`11000 + 1000 * ((ran1 + time/300) %% 1)`, `parallel:::initDefaultClusterOptions`) came up 11434, the wildcard bind succeeded beside Ollama's specific one, and the workers' connection to `localhost:11434` reached Ollama, the more specific listener.
- **A2 run 5, pub-02** ("a second PUBLISH skips unchanged per-group parts..."), at 10:39:17 while A1's master still held `*:11434`: `Error in serverSocket(port = port): creation of server socket failed: port 11434 cannot be opened`, called from `.lnk_publish_run`. Same three in-process calls, no put, exit 1 at once. One `failed` and one `error` in that run (the test's later expectations then read a manifest the first publish never wrote).

Both are #575's signature: the first publish exits non-zero at pool start-up, after the three in-process calls and before any put, and the next publish (a new random port) passes. Which of the two hit #575's run on 2026-12-03 is not knowable (its output was discarded); both are the one mechanism.

**Loop A's counts (unfixed code at `f38dc732`, A1 and A2 at once, 10:37 to 11:22 UTC, load average 1.7 to 5.7):** A1 84 runs, 1,091 publishes; A2 75 runs, 973 publishes. Four failing publishes in 2,064, every one at pool start-up (the three in-process calls in the stub log, no put):

| loop, run, publish | time (UTC) | error | run's failed / error |
|---|---|---|---|
| A1 3, pub-06 | 10:42:23 | `Cluster setup failed. 2 of 2 workers failed to connect.` after 240 s | 3 / 1 |
| A2 5, pub-02 | 10:39:17 | `creation of server socket failed: port 11434 cannot be opened` | 1 / 1 |
| A2 63, pub-07 | 11:12:35 | `workers failed to connect` after 240 s | 3 / 0 |
| A2 74, pub-02 | 11:21:37 | `workers failed to connect` after 240 s | 1 / 1 |

Only the first two had `lsof` taken while they hung (port 11434); the later two carry the same signature and their port was not recorded. Every other non-zero publish status in the failing runs is a refusal its test expects (a failed put, a missing VersionId, the tiles refusals).

**Loop B (quiet, unfixed) was not run.** The cause was reproduced unforced four times under load and proved deterministically (red 20.4 s, green 0.49 s), so the quiet loop's question (does it happen without load) no longer decides anything. In its place: the same two concurrent loops on the fixed branch (`aa88740c` with the evidence patch), 45 minutes, to check the fix holds where the old code failed about once in 500 publishes (counts below, "Loop F").

**Loop F's counts (fixed code at `aa88740c`, F1 and F2 at once, 17:23 to 18:08 UTC, load average 2.8 to 11.9, with this branch's review agents running beside it):** F1 86 runs, 1,118 publishes; F2 86 runs, 1,118 publishes; 0 failed and 0 error in 2,236 publishes. At loop A's rate (4 in 2,064) about 4.3 failures were expected; zero has a chance of about 1 in 75 if the fix changed nothing. Zero in 2,236 puts the 95 % upper bound on the remaining rate near 3 in 2,236 (about 1 in 745 publishes). The fix's own proof is the deterministic trigger (red 20.4 s, green 0.49 s), not this count.

**The cause is in the publish driver, so it is a defect:** `.lnk_publish_run()` starts its pool on parallel's random port without checking it is free. On a host where anything listens on a port in 11000 to 11999 on `127.0.0.1` (Ollama's default 11434 is one), about one pool start in a thousand stalls four minutes and then fails PUBLISH on macOS (on Linux the wildcard bind beside a `127.0.0.1` listener fails at once, so PUBLISH fails without the stall; round 3 of the review checked this in an ubuntu container); two pools starting at once can also pick one port, and the second fails at once. It fails before the manifest, so nothing published is left half-written, but PUBLISH stops. The test only saw it because the test publishes run the real pool.

**Same exposure outside this batch:** `data-raw/habitat_variants_build.R` line 1110 (`parallel::makeCluster(n, outfile = "")`, `--jobs`) picks its port the same way; filed as its own issue naming move 35, not changed here.

## Errors Encountered

| Error | Resolution |
|-------|------------|
