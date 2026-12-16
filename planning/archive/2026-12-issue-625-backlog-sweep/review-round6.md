## Checklist read

- code-check-python.md: in full (no rule applies: the diff holds no Python).
- code-check.md: the prose of every H3 under `## Mechanisms` (fourteen), table rows skipped; no other heading.
- code-check-shell.md: "On a fork, `main` may track upstream by design — comparing it answers nothing" and "`gh` CLI" (the batch prescribes `gh api` compares); the other headings not read.
- code-check-r.md: no heading read; no R code in the diff (all headings not read).
- code-check-spatial.md: no heading read; no spatial code in the diff (all headings not read).

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/active/findings.md:122 (the "Errors Encountered" row 112789cb added) — its resolution says "the passage is named for the owner in the PR body". No PR exists yet, so this is an owed step stated as done, and nothing carries it to the step that would do it: task_plan.md:126's `/gh-pr-push` box names only `Closes #625`, and task_plan.md has no `## Open decisions` heading. The rule the row cites (soul `skills/code-check/SKILL.md:257`, "A sentence found short of its source again after one rewording") says to list the passages once for the owner "under the plan's open decisions or in an issue the session files after the loop"; a PR body is neither. A session running `/gh-pr-push` from the plan's boxes opens the PR without the list, and the owner never sees the three-times-cut passage. Fix: add the list to the `/gh-pr-push` box in task_plan.md (or under an `## Open decisions` heading, as the cited rule and the resume instruction prefer), and word the row as owed until it is done.
  - **Rule:** code-check.md "A wrapper's exit is not the work" (a step recorded as done that has not happened); none more specific.

## Enumeration

Candidate set by construction: every sentence and table cell `git diff 98975d2b...HEAD -- planning/backlog.md` adds (the `**Verified:**` paragraph, move 42's Moves row, batch 56's Order row, the `### 56.` section), every sentence of #627's body (fetched now with `gh issue view 627`), and each copy in task_plan.md / findings.md of a fact 2f86887b, 925a0e19 or 112789cb changed (task_plan.md:38-43, :90; findings.md:56, :97, :107, :122). All probes re-run 2026-12-15/16 against origin/main = 98975d2b (fetched; unchanged since the park).

| # | location | claim | evidence measured now | verdict |
|---|---|---|---|---|
| 1 | backlog.md:163 (Verified) | 2026-12-15 against 30 open issues | frozen set (findings.md:13-42) has 30; open now 32 = those 30 + #626, #627 (both created 2026-12-16T04:09Z/04:10Z UTC, after the report) | holds |
| 2 | Verified | one open issue the file did not place, #623 | `backlog_moves.sh unplaced < frozen` on a 98975d2b tree: `#623`, `#625` (#625 is the pass's own) | holds |
| 3 | Verified | its comments (none carried any) | `gh api .../issues/623 --jq .comments`: 0 | holds (vacuously) |
| 4 | Verified | origin/main 98975d2b, link 0.111.0 | `git show 98975d2b:DESCRIPTION`: 0.111.0; `git rev-parse origin/main` = 98975d2b | holds |
| 5 | Verified | research file's Verified line reads 2026-10-13 | `research/upstream_input_provenance.md:5` | holds |
| 6 | Verified | table under "What pins each input today" says `bcfishobs_sha` pins bcfishobs | same file :149 "yes since link#264" | holds |
| 7 | Verified | `R/lnk_stamp.R` sets the field to NA since #451 | `R/lnk_stamp.R:140` `bcfishobs_sha = NA_character_`, :47 "retired… (link#451)"; NEWS 0.82.0 retires it (#451) | holds |
| 8 | Verified | `R/lnk_log.R` logs `bcfp_date_completed` (0.82.0, #446) beside model_version and pin_source | `R/lnk_log.R:358-363`, :1165-1166; NEWS 0.82.0 bullet cites #446 and #266 | holds |
| 9 | Verified | the table's bcfishpass row does not name it | research file :145 names model_version + pin_source only | holds |
| 10 | Verified | each fork's default branch level with upstream; fwapg `main` 0 ahead 1 behind; file says 5 behind | default branches: fwapg `main`, bcfishobs `master`; `compare/main...NewGraphEnvironment:fwapg:main` behind 0/1; research file :14 "0 ahead, 5 behind" ("level" given with its count, judged not a finding in round 5) | holds |
| 11 | Verified | bcfishobs `master` identical | `compare/main...NewGraphEnvironment:bcfishobs:master`: identical 0/0 | holds |
| 12 | Verified | fwapg `newgraph`, the base branch of its pull requests, 313 ahead | `compare/main...:fwapg:newgraph`: diverged 313/1; all 22 PRs (state=all) have base `newgraph` | holds |
| 13 | Verified | bcfishobs `nge-setup` 4 ahead | `compare/main...:bcfishobs:nge-setup`: ahead 4/0 | holds |
| 14 | Verified | the file's "zero local commits" does not allow for that | research file :17 | holds |
| 15 | Verified | crate's snapshot contract (move 15) still open | crate#66 open | holds |
| 16 | Verified | fwapg's default-walk decision (#366) still open | #366 body "Waits on NewGraphEnvironment/fwapg#36"; fwapg#36 open | holds |
| 17 | Verified | fresh's `id_segment` identity move (#203) still open | fresh search `is:open id_segment`: #322 "Backlog move 5: id_segment identity at assignment", open | holds |
| 18 | Verified | the five searches return crate's snapshot contract and receipt issues | re-run: crate `receipt` 6 open, `snapshot` 4 (incl. #66) | holds |
| 19 | Verified | in fwapg, an issue on dropping frozen tables from its loader | `fwapg is:open load`: #31 "drop the frozen whse_basemapping tables from load.sh" | holds |
| 20 | Verified | none of them a prerequisite for re-reading the file | the batch reads link code and the forks only; no search hit changes link's code | holds (the hits named are a selection, as round 5 noted) |
| 21 | Verified | research check: 2 files flagged, provenance on age, 2026-05-11 parity record on sections | `research_check.sh` on a 98975d2b tree and on the branch: exactly those two FLAG lines | holds |
| 22 | Verified | #623 the last pass filed | previous Verified (backlog.md:158-160, #620's pass) "one research issue is filed" for this file; #623 created 2026-12-15T04:03Z | holds |
| 23 | Verified | parity record is historical, move 24 left it | earlier Verified paragraphs say the same; accepted convention | holds |
| 24 | Verified | the pass's own issue, #625 | #625 open, "Backlog sweep 2026-12-15" | holds |
| 25 | Verified | one umbrella filed, for move 42 | #627 open, title "Backlog move 42: …" | holds |
| 26 | Verified | #626, filed after the report, is left for the next pass | #626 created 21:09 MST 12-15, after the park commit 4c89c90e (11:53 MST); `unplaced` lists #626 | holds |
| 27 | backlog.md:236 Moves | 42, #627, batch 56 (1 issue), open, lane N, waits —, sonnet | `backlog_moves.sh list`: `open 42 #627 56 … N — sonnet`; no other row uses N | holds |
| 28 | Moves | row below 41, above 40 | backlog.md:235-237 | holds |
| 29 | backlog.md:309 Order | 56, #627, #623, 1 issue, gate —, headless likely | table header backlog.md:252; batch states no gate | holds |
| 30 | Order | the eight files are the code that stamps and records each input; forks re-probed; no code moves | each file present at 98975d2b (`git cat-file -e`); `.lnk_fwapg_sha()` and bcfp pin in `R/lnk_log.R`, content md5 in `R/lnk_artifact.R`, loader rows in `artifact_record.R`/`fwapg_load_capture.sh`; batch touches only `research/` | holds |
| 31 | backlog.md:1135 | heading `### 56. …` | matches Order and Moves | holds |
| 32 | :1137 | Carried by move 42, #627 | tick on a copy: `TICKED move 42 (#627): batches 56` | holds |
| 33 | :1139 | Touches the two research files | consistent with Order row and #627 | holds |
| 34 | :1141 | #623: flagged on age, Verified 2026-10-13 | row 21 | holds |
| 35 | :1141-1144 | the eight files, read only | all eight exist at 98975d2b | holds |
| 36 | :1144 | `snapshot_bcfp_lib.sh` (`cabd_load()`) | `cabd_load() {` at line 249 | holds |
| 37 | :1146 | the file already names hosts in its provenance lines | research file :8 names a host | holds |
| 38 | (a) | bcfishobs row; `bcfishobs_sha` NA (#451 retired it) | row 7 | holds |
| 39 | (b) | bcfishpass row lacks `bcfp_date_completed` (0.82.0, #446) | rows 8, 9 | holds |
| 40 | (c) | row gives `api` inputs "load time and row count only"; `R/lnk_artifact.R` records `content_md5` for them (#465); runs copy it as `artifact_content_md5` | research :148; `R/lnk_artifact.R:36-38`, :260-268 (loader, kind `api` only); `R/lnk_log.R:466`, :960-993 inserts `a.content_md5` into `log_input.artifact_content_md5`; NEWS 0.80.0 (#465) | holds |
| 41 | (d) | FWA row; `fwapg_load_capture.sh` shipped 0.82.0, not yet run against a real load | research :147 "`loader` rows are link#270"; NEWS 0.82.0 "Not yet run against a real load"; #270 open, last comment 2026-10-13; no log dir for a run | holds |
| 42 | (e) | Related list; #273's change detection shipped in `R/lnk_preflight_vintage.R` | research :164 lists #273 as future; `R/lnk_preflight_vintage.R:161` "(link#273)" ETag compare; NEWS 0.82.0; #273 closed | holds |
| 43 | (f) | a line says `R/lnk_pipeline_break.R` still carries `fwa_obstacles_sp`; it no longer does | research :138; `git show origin/main:R/lnk_pipeline_break.R \| grep -c obstacles_sp` = 0 | holds |
| 44 | (g) | file gives fwapg 0 ahead 5 behind, says both forks carry zero local commits | research :14, :17 | holds |
| 45 | (g) | fwapg default `main` 0 ahead 1 behind upstream `main` | row 10 | holds |
| 46 | (g) | `newgraph`, base of all 22 of its closed PRs, 313 ahead 1 behind | 22 PRs, all `closed`, all base `newgraph`; compare 313/1 | holds |
| 47 | (g) | bcfishobs default `master` identical to upstream `main`, via the command given | command run as written: identical | holds |
| 48 | (g) | `nge-setup` 4 ahead | row 13 | holds |
| 49 | :1154 | no gate: nothing in the file decides a rule | the file describes stamps and probes | holds |
| 50 | :1154-1155 | done when (a)-(g) corrected and the research check reads the file OK | criterion; the check exists and reads FLAG age today | holds |
| 51 | :1155-1156 | no open move touches either file | `lanes`: 42 FREE with 15, 17, 25, 38, 40, 41; Touches of batches 23, 25, 34, 51, 54, 55 name neither file | holds |
| 52 | :1156 | moves 17 and 40 edit other files under `research/` | 17: `research/study_area_run.md`; 40: `research/bcfp_table_map.md`; no other open move names `research/` | holds |
| 53 | #627 title | "Backlog move 42: … re-read against the code" | `gh issue view 627` | holds |
| 54 | #627 | If we do it / never: the file keeps saying `bcfishobs_sha` pins, which 0.82.0 retired | rows 6, 7 | holds |
| 55 | #627 | move 42 of `planning/backlog.md` (#625's pass) | branch backlog.md:236 | holds (lands on main with the PR) |
| 56 | #627 | split-into-issues paragraph | template instruction, no fact | holds |
| 57 | #627 | Why-here paragraph (= rows 34-52) | whitespace-normalised: backlog §56, task_plan.md:90, findings.md:97, #627 all md5 03f154f5…, 2160 bytes | holds |
| 58 | #627 | Touches line | matches backlog | holds |
| 59 | #627 | Decided at the gate: nothing | batch has gate — | holds |
| 60 | #627 | members table: #623, its title | #623 title "Re-verify `research/upstream_input_provenance.md`" | holds |
| 61 | task_plan.md:38 | seven statements stale, (a) to (g) | seven items (a)-(g) in batch 56 | holds |
| 62 | task_plan.md:43 | fork table: defaults level, fwapg `main` 1 behind vs file's 5; `newgraph` 313 ahead; `nge-setup` 4 ahead; vs "zero local commits" | rows 10-14 | holds |
| 63 | task_plan.md:90 | Why-here copy | row 57 | holds |
| 64 | task_plan.md:82-98 | umbrella block = #627 body | `cmp` of task_plan.md:82-98 with the fetched body: identical | holds |
| 65 | findings.md:56 | Verified copy | same as backlog's but for the later "#626" clause (drafted before it) | holds |
| 66 | findings.md:97 | batch copy | row 57 | holds |
| 67 | findings.md:107 | fwapg `main` 0/1; bcfishobs `master` identical; `newgraph` 22 closed PRs, 313/1; `nge-setup` 4/0 | rows 10-13, 46 | holds |
| 68 | findings.md:107 | a compare of `main` on both returns 404 for bcfishobs | `compare/main...NewGraphEnvironment:bcfishobs:main`: HTTP 404 | holds |
| 69 | findings.md:107 | working branches found in code-check round 3, confirmed by probe | review-round3.md's finding; rows 12-13 | holds |
| 70 | findings.md:107 | (g) states only the measured compares; two rewordings (branch to compare; where `fwapg_sha` comes from), each true for one fork or one route, found in rounds 4 and 5, both cut | review-round4.md (fwapg only), review-round5.md row 39 (driver route only); `git show 925a0e19`, `112789cb` remove them; (g) now names only the file's claims and compares | holds |
| 71 | findings.md:122 | (g) short three times: rounds 3, 4, 5, with the three shapes named | review-round3/4/5.md | holds |
| 72 | findings.md:122 | cited rule: a sentence found short again after one rewording is cut, not reworded | soul `skills/code-check/SKILL.md:257` | holds |
| 73 | findings.md:122 | the passage is named for the owner in the PR body | no PR yet; task_plan.md:126 box carries only `Closes #625`; the cited rule names the plan's open decisions or a filed issue, not the PR body | **unverifiable (owed, not carried)** — Finding 1 |
| 74 | all copies | the cuts left no dangling text | (g) ends "…its `nge-setup` 4 ahead. No gate: …"; no copy names `fwapg_sha`, "item (a)" or "the branch link's builds check out" outside review-round*.md; findings.md:111 "the fork compares above" points at :107, which still holds them; seven items match "seven statements"; parentheses balanced in (g) | holds |

74 rows: 73 hold, 1 unverifiable (row 73, Finding 1), 0 false.

Also checked: lanes print no CLASH or UNKNOWN involving 42; the three CLASH lines (17/40, 25/40, 38/40) are identical on a 98975d2b tree, so none is new; `next` names #608; `free` lists #608, #622, #627; the added lines carry no host name, address, local path or private repo reference (grep), and fwapg, bcfishobs, crate and fresh are public.
