## Checklist read

- code-check-python.md: in full (no rule applies: the diff holds no Python).
- code-check.md: the prose of every H3 under `## Mechanisms` (fourteen), from `mech.txt`, table rows and evidence blocks skipped; no other heading.
- code-check-shell.md: "On a fork, `main` may track upstream by design — comparing it answers nothing" and "`gh` CLI" (the batch prescribes `gh api` compares); the other headings not read.
- code-check-r.md: no heading read; no R code in the diff (all headings not read).
- code-check-spatial.md: no heading read; no spatial code in the diff (all headings not read).

index, diff and changed files read from file

## The mechanism behind rounds 3 and 4

Both defects stated a property of a set from one member's probe or code path. Round 3 measured each
fork's default branch and wrote the result as the fork's state, though fwapg's PRs go to `newgraph` and
bcfishobs carries `nge-setup`. Round 4's fix named "the branch link's builds check out" for both forks,
which fits only fwapg, because only fwapg has a checkout a run reads. The shared assumption is that what
holds on the route you probed (one branch, one driver, one fork) holds for the whole set the sentence
names. Round 5 found the same shape once more, in the sentence round 4's fix added: "`fwapg_sha` is the
HEAD of the dispatcher's fwapg checkout" holds for `study_area_run.sh` runs only.

## Enumeration

Candidate set by construction: every sentence and table cell this branch added to `planning/backlog.md`
(the `**Verified:**` paragraph, move 42's Moves row, batch 56's Order row, the `### 56.` section), every
sentence of #627's body, and each copy in `task_plan.md` / `findings.md` of a fact 2f86887b or 925a0e19
changed (task_plan.md:43, :90; findings.md:56, :97, :107). Copies identical to a backlog row are counted
once and checked for identity (rows 44 to 46). All probes were run on 2026-12-15 (UTC 2026-12-16).

| # | location | claim | evidence measured | verdict |
|---|---|---|---|---|
| 1 | backlog.md:162 (Verified) | 2026-12-15 against 30 open issues | `gh issue list --state open` gives 32 now; the 2 created after #625 (17:08Z) are #626 and #627; #620, #601 and #598 closed before 17:08Z, so 30 when the pass ran (#625 included) | holds |
| 2 | Verified | one open issue the file did not place, #623 | `backlog_moves.sh unplaced` on the base file (98975d2b) with today's open list prints #627, #626, #625, #623: #623 alone besides the pass's own issue and the two filed later | holds |
| 3 | Verified | #623's comments carried none | `gh issue view 623`: 0 comments | holds |
| 4 | Verified | `origin/main` 98975d2b, link 0.111.0 | `git rev-parse origin/main` = 98975d2b…; DESCRIPTION `Version: 0.111.0` | holds |
| 5 | Verified | research file's `**Verified:**` line reads 2026-10-13 | research/upstream_input_provenance.md:5; `research_check.sh` prints `verified=2026-10-13` | holds |
| 6 | Verified | table says `bcfishobs_sha` pins bcfishobs code | research file:149 | holds |
| 7 | Verified | `R/lnk_stamp.R` sets the field to NA since #451 | R/lnk_stamp.R:140 `bcfishobs_sha = NA_character_`, :47 "retired … (link#451)" | holds |
| 8 | Verified | `R/lnk_log.R` logs `bcfp_date_completed` (0.82.0, #446) beside `bcfp_model_version` and `bcfp_pin_source`; bcfishpass row omits it | R/lnk_log.R:358, :359, :363; NEWS 0.82.0 bullet names #446; research file:145 | holds |
| 9 | Verified | fwapg `main` 0 ahead, 1 behind; the file says 5 behind | `compare/main...NewGraphEnvironment:fwapg:main`: behind, ahead=0, behind=1; research file:14 | holds |
| 10 | Verified | each fork's default branch "read level with its upstream" | fwapg `main` is 1 behind and the same parenthetical says so; bcfishobs `master` identical | holds (loose word, corrected in place) |
| 11 | Verified | bcfishobs `master` identical | `compare/main...NewGraphEnvironment:bcfishobs:master`: identical | holds |
| 12 | Verified | `newgraph` is the base branch of fwapg's PRs, 313 ahead | `pulls?state=all`: 22, all closed, all base `newgraph`, 0 open; compare: diverged, ahead=313 | holds |
| 13 | Verified | bcfishobs `nge-setup` 4 ahead | compare: ahead, ahead=4, behind=0 | holds |
| 14 | Verified | the file's "zero local commits" does not allow for those | research file:17 | holds |
| 15 | Verified | outside waits (crate's snapshot contract, move 15; fwapg's default-walk decision, #366; fresh's `id_segment` move, #203) all still open | crate#66 OPEN; fwapg#36 OPEN (backlog.md:1161 names it as #366's wait); fresh#322 "Backlog move 5: id_segment identity at assignment" OPEN; no other external issue named in an open move's batch section is one link waits on | holds |
| 16 | Verified | open work found by the five searches: crate's snapshot contract and receipt issues, fwapg's issue on dropping frozen tables; none a prerequisite | crate receipt 6 hits, snapshot 4 (crate#66); fwapg `load` 7 (fwapg#31 is the frozen-tables one); bcfishobs `is:open` returned bcfishobs#1, #2 and fresh `provenance` returned fresh#275, which go unnamed. The sentence gives a selection without claiming it is exhaustive, and no hit is a prerequisite | holds |
| 17 | Verified | research check flags 2 files: this one on age, the 2026-05-11 parity record on sections | `research_check.sh` (bb480a78): FLAG age for this file, FLAG sections for `provincial_parity_2026_05_11.md`; every other file OK | holds |
| 18 | Verified | #623 filed by the last pass | #623 created 2026-12-15T04:03Z, while #620 (the last pass, created 2026-12-14) was open; backlog.md:156 records that pass filing one research issue | holds |
| 19 | Verified | the parity file is historical, left by move 24 | backlog.md:221 move 24 done (PR #538) | holds |
| 20 | Verified | pass's own issue #625; one umbrella for move 42; #626 filed after the report | #625 OPEN; #627 is move 42's umbrella; #626 created 04:09:55Z, #627 at 04:10:43Z, the pass commit at 04:10:56Z | holds |
| 21 | Moves row backlog.md:236 | `- [ ] 42`, #627, batch 56, 1 issue, open, lane N, no waits, sonnet | `backlog_moves.sh list`: `open 42 #627 56 … open N — sonnet`; 7 cells, matching the 7-column header (line 194); `lanes`: FREE with 15, 17, 25, 38, 40 and 41; no other row uses lane N | holds |
| 22 | Moves row | placed so the free moves stay above move 40 | row order 41, 42, 40; `free` lists #608, #622, #627 | holds |
| 23 | Order row backlog.md:309 | #627, batch title, #623, 1 issue, no gate, likely | 7 cells against the 7-column header (`# tracking batch issues gate headless why here`) | holds |
| 24 | Order row | the eight code files read | each path exists (`ls`); `cabd_load()` is at data-raw/snapshot_bcfp_lib.sh:249 | holds |
| 25 | Order row | no code moves | Touches holds `research/` files only | holds |
| 26 | §56 | "Carried by move 42, #627" | Moves row 21 | holds |
| 27 | §56 Touches | research file and `research/README.md` | README.md:61 holds the file's row | holds |
| 28 | §56 | #623 flags the file on age; Verified 2026-10-13 | rows 5, 17 | holds |
| 29 | §56 | the file already names hosts in its provenance lines | research file:8 names one host; :146 names roles, not hosts | holds (one host, which is enough for the instruction) |
| 30 | §56 (a) | `R/lnk_stamp.R` sets `bcfishobs_sha` to NA (#451) | row 7 | holds |
| 31 | §56 (b) | bcfishpass row omits `bcfp_date_completed` (0.82.0, #446) | row 8 | holds |
| 32 | §56 (c) | file gives `api` inputs "load time and row count only"; `R/lnk_artifact.R` records `content_md5` for them (#465); runs copy it as `artifact_content_md5` | research file:92, :148; R/lnk_artifact.R:36-38, :263-269 (loader rows, `kind == "api"` only); R/lnk_log.R:466, :976, :993; NEWS 0.80.0 names `content_md5` | holds |
| 33 | §56 (d) | `fwapg_load_capture.sh` shipped in 0.82.0, not yet run on a real load | NEWS 0.82.0 bullet for #270 "Not yet run…"; #270 OPEN | holds |
| 34 | §56 (e) | Related list predates #273's change detection in `R/lnk_preflight_vintage.R` | research file:164 lists #273 as work to do; #273 CLOSED; R/lnk_preflight_vintage.R:64-106 compares `live_etag`; NEWS 0.82.0 bullet for #273 | holds |
| 35 | §56 (f) | `R/lnk_pipeline_break.R` no longer carries `fwa_obstacles_sp` | research file:137-139 says it does; `grep -c 'obstacles\|obstructions' R/lnk_pipeline_break.R` = 0 | holds |
| 36 | §56 (g) | file gives fwapg 0 ahead and 5 behind and says both forks carry zero local commits | research file:14, :17 | holds |
| 37 | §56 (g) | fwapg `main` 0/1; `newgraph` base of all 22 closed PRs, 313 ahead, 1 behind | row 12; compare `newgraph`: behind=1 | holds |
| 38 | §56 (g) | bcfishobs `master` identical to upstream `main` (the command given); `nge-setup` 4 ahead | rows 11, 13; upstream default is `main`; the fork has no `main` (`compare/main...…:bcfishobs:main` 404) | holds |
| 39 | §56 (g) | "`fwapg_sha` is the HEAD of the dispatcher's fwapg checkout (`data-raw/study_area_run.sh`)" | `.lnk_fwapg_sha()` (R/lnk_log.R:1773-1777) returns `FWAPG_GIT_SHA`, else the HEAD of `FWAPG_DIR` or `~/Projects/repo/fwapg` **on the host running**. `study_area_run.sh:1181-1196` exports the dispatcher's HEAD to every host, but `data-raw/wsg_run_one.R` and `data-raw/habitat_variants_build.R` set no `FWAPG_GIT_SHA` (`grep` empty), so a standalone run stamps its own host's checkout. The research file's own wording (line 146, "the checkout's HEAD **at run time** (the dispatcher's, on cyphers)") is the accurate one | **false** (holds for driver runs only) |
| 40 | §56 (g) | no run reads a bcfishobs checkout (item (a)) | data-raw/study_area_run.sh:1202-1207; R/lnk_stamp.R:47-49; `.lnk_checkout_sha()` roxygen in R/lnk_log.R | holds |
| 41 | §56 | no gate; nothing in the file decides a rule | the file is descriptive; no code reads it | holds |
| 42 | §56 | done when (a) to (g) are corrected and the check reads the file OK | `research_check.sh` flags only `age` (sections=1, words=1027), so a corrected re-date clears it | holds |
| 43 | §56 | no open move touches either file; moves 17 and 40 edit other `research/` files | `lanes`: FREE 42 against every open move; batch 25 touches `research/study_area_run.md`, batch 54 `research/bcfp_table_map.md`; no other open batch touches `research/` | holds |
| 44 | #627 body, batch section | same text as backlog §56 | whitespace-normalized `cmp` of the Why-here text: backlog, task_plan.md:90, findings.md:97 and #627 are byte-identical (2301 bytes each) | holds (so row 39's defect sits in all four) |
| 45 | #627 "If we do it / never" | file says what pins each input as the code does; `bcfishobs_sha`, which 0.82.0 retired; flagged at every pass | rows 7, 17; NEWS 0.82.0 bullet for #451 | holds |
| 46 | #627 | move 42 of the backlog (#625's pass); `/planning-init`; overflow rule; no gate; member #623 with its title | row 21; #623 title "Re-verify `research/upstream_input_provenance.md`" matches | holds |
| 47 | findings.md:56 | copy of the Verified paragraph | normalized compare: identical to backlog's but for the trailing "#626 … next pass" clause, added after | holds |
| 48 | task_plan.md:43 (the report, changed by 2f86887b) | default branches level, fwapg `main` 1 behind; `newgraph` the base of its PRs, 313 ahead; `nge-setup` 4 ahead, against "zero local commits" | rows 9 to 14 | holds (loose "level", as row 10) |
| 49 | findings.md:107 | fork divergence figures; "a compare of `main` on both returns 404" | rows 9 to 13; bcfishobs `main`…`:main` returns 404 (the clause is about bcfishobs; fwapg's `main` compare works) | holds |
| 50 | findings.md:107 | "Batch 56's (g) states these and where `fwapg_sha` comes from" | inherits row 39: the "where" it states is the driver route only | **false** (as row 39) |

50 rows: 2 false (one defect, rows 39 and 50), 48 hold.

Checked and not a finding: findings.md:70, :74 and :80, the drafted edits written before the umbrella
existed, carry the placeholder `#99901` where the applied backlog has #627. They are outside the
candidate set (no fix commit changed them), and the applied rows (backlog.md:236, :309, :1137) carry #627.

## Findings

- **[severity: fragile]** planning/backlog.md:1154 (batch 56, item (g)); the same sentence at planning/active/task_plan.md:90, planning/active/findings.md:97 and in umbrella #627's "Why here", and restated at planning/active/findings.md:107: "`fwapg_sha` is the HEAD of the dispatcher's fwapg checkout (`data-raw/study_area_run.sh`)". This holds only for runs driven by `study_area_run.sh`, which exports the dispatcher's HEAD as `FWAPG_GIT_SHA` to every host (study_area_run.sh:1181-1196). The field itself is `.lnk_fwapg_sha()` (R/lnk_log.R:1773): `FWAPG_GIT_SHA`, else the HEAD of `FWAPG_DIR` or `~/Projects/repo/fwapg` on the host doing the run. So a standalone `data-raw/wsg_run_one.R` or `habitat_variants_build.R` run, neither of which sets the variable, stamps its own host's checkout and has no dispatcher. The research file's current row (line 146: "the checkout's HEAD **at run time** (the dispatcher's, on cyphers)") is already the accurate statement. A build session told by (g) what `fwapg_sha` is could narrow that row to the driver route while correcting the fork section. This is the third instance of the rounds' shared mechanism: one route stated as the whole set. Fix: "`fwapg_sha` is `FWAPG_GIT_SHA`, else the HEAD of the running host's fwapg checkout (`.lnk_fwapg_sha()`, `R/lnk_log.R`); `data-raw/study_area_run.sh` exports the dispatcher's to every host". Carry the same words to all four identical copies and findings.md:107.
  - **Rule:** code-check.md "A proxy is not the property"
