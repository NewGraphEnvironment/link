# Code-check round 4: #579 backlog pass (closing enumeration)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (all fourteen: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), `|` rows skipped; plus "Documentation Staleness". The other stand-alone, Security and Spreadsheet headings not read (the diff is planning prose and issue text; no tool or pattern they name).
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: no heading read; the diff adds no R, shell or spatial code (all headings unread).

Index, diff and changed files read from file.

## Sources read (2026-12-05)

- `git fetch`: `origin/main` = a3b6bb62, which is the branch's merge base (nothing newer on main).
- `bash research_check.sh` from the repo root: `species_presence.md words=3093 sections=0 verified=2026-11-29 FLAG words`; `provincial_parity_2026_05_11.md ... FLAG sections`; no other FLAG. `research/` unchanged a3b6bb62..HEAD.
- `gh issue list --label track:wedzin-webmap --state all`: 577, 566, 490 open; 335, 334 closed. #480 closed 2026-12-05T19:34:02Z with labels `umbrella, track:habitat-map` only.
- `gh pr view 586`: merged 2026-12-05T19:33:59Z; closes #480, #346, #387, #390, #342; "Relates to #389" (province-wide `default_mad` run owed); "Relates to #343 and #322 ... mark each done by hand once the knowledge issue is filed".
- `gh release list` (fresh): v0.60.1 Latest 2026-12-04T17:33Z, v0.60.0 2026-12-04T05:06Z, v0.59.0 2026-12-03T21:22Z.
- origin/main configs: `default_minimal`, `default_parent`, `default_mad` carry no thresholds file and `extends: default`; `default_tuned` carries its own, described as default's with knowledge's fitted rules filled by `data-raw/thresholds_knowledge_fill.R`; `default_tuned` and `default_mad` method tables 246 `mad` each (default 188 `cw`); GR rows: default `0.0249,4,…,0.2,…,0.0349`, default_tuned `0.0249,4,…,0.2,…,0.0549`; knowledge `v0.7.0` `data/thresholds.csv`: `GR_rear_v1` fitted (gradient 0.0549), `GR_spawn_v1` `no_response` (so width 4 is default's); `default/config.yaml` provenance checksum for `parameters_habitat_thresholds.csv` = sha256 of default's thresholds file (29afa9c2…); `.lnk_config_files()` hashes every `config.yaml` on the extends chain.
- knowledge#345 open ("the workbook second source"). #579 body decisions 1 to 5 as cited.

## Parser checks

- `list`: rc 0; open 33, 34, 35; waiting 15, 17, 25, 29; move 12 `done` with PR #586.
- `next`: `/planning-init #583`. `free`: #583 (lane E), #585 (lane J). `prwaits`: empty.
- `unplaced` fed `gh issue list --state open --limit 1000` (45 issues): prints only `#579`.
- `tick` on scratch copies (outside the repo), each move not ticked: 583 (batch 43), 584 (44), 585 (45, 46), 500 (23), 502 (25), 537 (34), 553 (38): all `TICKED`, rc 0, empty stderr, PR url written into row and batch line(s). Working tree clean after.
- `lanes`: CLASH 33/34 (`default/config.yaml`; 34 waits 33), 33/29, 34/29 (`test-lnk_config.R`, `default/config.yaml`, `RUNBOOK.md`), 35/29 (`research/species_presence.md`); move 29 waits on 33, 34, 35. Every CLASH has a `waits on`.

## Enumeration

### Part 1: round 3's false or stale rows, re-read

| # | round-3 row | fixed text | verdict | evidence |
|---|---|---|---|---|
| 1 | 12 (3,867 words) | backlog Verified: "`species_presence.md` at 3,093 prose words"; batch 46: "3,093 prose words against the check's 3,000"; #582: "3,093 prose words against 3,000 (`research_check.sh`, 2026-12-04)"; task_plan #582 draft and "What the file gains"; findings.md:63 | holds | `research_check.sh` → `words=3093`, `WORDS_MAX` 3000; file unchanged; findings.md keeps 3,867 only as the `wc -w` figure, labelled |
| 2 | 26 (move 12 carries `track:wedzin-webmap`) | tracks line: "#566, #577 and #490 also carry `track:wedzin-webmap`" | holds | label list: 577, 566, 490 open; #480 carries no such label |
| 3 | 30 (move 17: "move 34's pin, fresh v0.60.0 or later") | batch 25: "the fresh pin move 34's gate picks; v0.60.0 and later refuse duplicate keys, and its known-spawning choice can move output" | holds | fresh NEWS/releases: 0.60.0 adds the unique key, 0.60.1 keeps it; the pin is left to batch 44's gate |
| 4 | 30 (batch 44: "v0.60.0 refuses a table holding duplicate keys") | batch 44: "it sets the fresh pin the builds run at (v0.60.0 and later refuse a table holding duplicate keys)" | holds | same |
| 5 | 49 (#584: "the provincial runs read the latest fresh") | #584 and task_plan draft: "the provincial runs read the fresh it pins" | holds | live #584 body |
| 6 | 30/49 residue: the same pin stated in the move's name | moves row 34, batch 44 heading, #584 title and batch heading: "at fresh 0.60.1" | **conditional on the gate** (finding 1) | batch 44 gate and #584: "0.60.1 once … no duplicate key, else 0.59.0"; the order table row 44 says "the pin, 0.60.1 or 0.59.0" |

### Part 2: sentences e95d66f2 changed

| # | where | claim | verdict | evidence |
|---|---|---|---|---|
| 7 | backlog:72 | research check: 2 files flagged, `species_presence.md` at 3,093 prose words, the 2026-05-11 parity record on sections | holds | research_check output, exactly two FLAG lines |
| 8 | backlog:139 | #566, #577 and #490 carry `track:wedzin-webmap`, umbrella in a private repository | holds | label list; repository named in words only |
| 9 | backlog:552-553 | move 17 waits on moves 31 and 34; the pin move 34's gate picks; v0.60.0 and later refuse duplicate keys; move 34's known-spawning choice can move output | holds | `list`: row 17 waits include 31 and 34; fresh 0.60.0/0.60.1; batch 44 gate on `default` |
| 10 | backlog:823 | move 34 sets the fresh pin the builds run at | holds | batch 44 Touches `DESCRIPTION`; gate picks the pin |
| 11 | backlog:843 | #582: 3,093 prose words against the check's 3,000 | holds | research_check |
| 12 | findings.md:63 | 3,093 prose words; `wc -w` 3,867 counting tables | holds | research_check vs `wc -w` (round 3's measurement; file unchanged) |
| 13 | task_plan:92 (#582 draft) | 3,093 prose words against 3,000 | holds | matches live #582 |
| 14 | task_plan:114 (#584 draft opening) | the provincial runs read the fresh it pins | holds | matches live #584 |
| 15 | task_plan:159 | Verified block content, 3,093 prose words | holds | backlog:72 |
| 16 | task_plan:164 | batch 25's prose waits on 31 and 34, the pin move 34's gate picks | holds | backlog:552 |
| 17 | #582 body | under 3,000 words; flagged on `words`, 3,093; move 29 (#553) edits the file; placed in move 35, batch 46, before move 29 | holds | research_check; batch 38 Touches; CLASH 35/29 with 29 waiting on 35 |
| 18 | #584 opening | passes known habitat as fresh v0.59.0 allows; Babine sockeye and Morice steelhead; runs read the fresh it pins | holds | fresh v0.59.0 NEWS; #573, #132 bodies |

### Part 3: sentences eff4ec1c changed in backlog.md and #583/#584

| # | where | claim | verdict | evidence |
|---|---|---|---|---|
| 19 | backlog:78 | merged with origin/main after move 12 landed (PR #586, link 0.106.0, 2026-12-05) | holds | PR #586 merged 2026-12-05T19:33:59Z; origin/main DESCRIPTION 0.106.0 |
| 20 | backlog:79 | `default_tuned`'s thresholds file is now `default`'s with knowledge's fitted cells filled in | holds | default_tuned/config.yaml description and provenance; fill script header |
| 21 | backlog:80 | `default_mad` reads `default`'s; both every group on `mad` | holds | no thresholds file in default_mad; 246 `mad` in both method tables |
| 22 | backlog:113 | move 12 row ticked: batches 17, 18, 19, 7 issues, done PR #586, lane C, waits 3, 11, 16, 22, 23, 24, 27, 28, opus | holds | identical to origin/main's row (d23a1e92); batches 17-19 name #346, #343, #322, #387, #389, #390, #342 (7) |
| 23 | backlog:144 | #346 in batch 17, closed by move 12; #343 as a single | holds | #346 closed 2026-12-05T19:34:02Z by PR #586's `Closes`; #343 open, singles line |
| 24 | backlog:436/453/465 | batches 17, 18, 19 carried by move 12, merged in PR #586 | holds | identical to origin/main's ticks |
| 25 | backlog:789 (Touches) | adds `default_tuned/parameters_habitat_thresholds.csv` and `default_tuned/config.yaml` | holds | both exist at origin/main |
| 26 | backlog:791-793, #583 | the values reach `default`, `default_minimal`, `default_parent` and `default_mad`, which read `default`'s thresholds file | holds | none of the three carries a thresholds file; all `extends: default` |
| 27 | backlog:793-795, #583 | `default_tuned` carries its own copy written by `thresholds_knowledge_fill.R` from `default`'s file with knowledge's fitted cells on top | holds | fill script header and `keep_cells` (BT only) |
| 28 | backlog:795, #583 | its GR rearing gradient is already 0.0549, its spawning width 4, copied from `default` | holds | default_tuned GR row; knowledge `GR_rear_v1` fitted 0.0549, `GR_spawn_v1` `no_response` |
| 29 | backlog:796-797, #583 | `default_tuned` and `default_mad` put every group on `mad`; GR spawning sized by `spawn_mad_min` 0.2, converted from 4 m | holds | method tables; both GR rows `spawn_mad_min` 0.2 (inherited/copied from default, link#307 provenance) |
| 30 | backlog:798-799, #583 | `config_hash` moves for every `default`-family bundle, since each hashes `default`'s `config.yaml`, which holds the thresholds file's checksum | holds | `.lnk_config_files()` chain; default/config.yaml checksum = sha256 of default's thresholds file |
| 31 | backlog:799, #583 | no output token moves | holds | `R/lnk_vocabulary.R`: thresholds in no token spec (round 3 row 37) |
| 32 | backlog:804, #583 | the PARS vignette prints its cached run's values, which move 12 rebuilt (PR #586) | holds | PR #586 summary: the PARS vignette per config rebuilt |
| 33 | backlog:805 | move 17 waits on it, as it waited on move 32 | holds | row 17 waits 32, 33 |
| 34 | backlog batch 43/44 | removed: "Move 12's in-flight branch also edits …" | holds (removal right) | move 12 merged before the branch merged main; no residue in backlog.md |
| 35 | backlog:864, singles | #343: left open in batch 17 by move 12, work moving to knowledge, marked done by hand once the drafted knowledge issue is filed, on the owner's word | holds | PR #586 "Relates to" and "Owed after merge"; #343 open |
| 36 | backlog:865, singles | #322: left open the same way | holds | same; #322 open |
| 37 | backlog:866, singles | #389: `default_mad` written and proved on five groups by move 12; its last item, the province-wide run, rides move 17 on the operator's word | holds | PR #586 summary ("Built on five closures") and "Owed after merge"; #389 open |
| 38 | #583 gate | does not wait on the FISS workbook read (owner, at the go) | holds | #579 decision 5; knowledge#345 open |
| 39 | #584 Why here | v0.59.0 range_mode and `frs_habitat_connect(known =)`; v0.60.0 unique key; v0.60.1, the latest at this pass, a test pinning the four internals | holds | releases; v0.60.1 still Latest |
| 40 | #584 gate | the range rule reaches the gate through `.lnk_habitat_gate_overlay(cfg, loaded)`, so no caller of `lnk_habitat_gate()` changes; waits on move 33 (both edit `default/config.yaml`) | holds | round 3 row 46; CLASH 33/34 |
| 41 | task_plan:44, 104-106 (#583 draft, not changed by eff4ec1c) | "`default_tuned` overrides the whole thresholds file, so the values reach `default`, `default_minimal` and `default_parent` (and `default_mad`, which move 12's branch adds …, once it merges)"; "the PARS vignette … which move 12's batch 19 rebuilds"; task_plan:69 "Move 12 … is already in flight" | **stale** (finding 2) | live #583 and backlog batch 43 replaced this text in eff4ec1c; move 12 merged |
| 42 | private refs | no host, tunnel, port or private repository name in e95d66f2's or eff4ec1c's added lines or in #582-#585 | holds | read of both diffs and the four bodies |

## Findings

- **[severity: low]** planning/backlog.md:115 (moves row 34), planning/backlog.md:807 (batch 44 heading), #584's title and its `## Batch 44` heading (also planning/active/task_plan.md:46, 48, 70, 112, 118) — "at fresh 0.60.1" names the pin as decided in the move's own name, while batch 44's gate (backlog:819) and #584's "Decided at the gate" leave it open: "0.60.1 once link's working tables are shown to hold no duplicate key, else 0.59.0". This is round 3's second finding one place over: e95d66f2 freed batch 25's prose, batch 44's prose and #584's opening from the decided pin but left the title, heading and row; the Order table row 44 (backlog:194) already says it right ("the pin, 0.60.1 or 0.59.0"). Under the 0.59.0 outcome the title is false. Fix: "at fresh 0.59.0 or later" (or "at a new fresh pin") in the row, heading, title and the task_plan copies; or, if the owner reads 0.60.1 as the move's target, say "aiming at fresh 0.60.1".
  - **Rule:** code-check.md, One fact derived twice

- **[severity: low]** planning/active/task_plan.md:44, 104, 106 and 69 — the plan's copy of move 33's batch 43 (in both the batch list and the "Umbrella bodies, filed at step 7" draft) still says "`default_tuned` overrides the whole thresholds file, so the values reach `default`, `default_minimal` and `default_parent` (and `default_mad`, which move 12's branch adds with no thresholds file of its own, once it merges)", "which move 12's batch 19 rebuilds", and (line 69) "Move 12 (#480) … is already in flight". eff4ec1c rewrote this text in backlog batch 43 and the live #583 body after move 12 merged, and e95d66f2 then synced the #582 and #584 drafts in the same section to their live bodies, so the section reads as a mirror of the filed bodies, but the #583 draft was not synced. Lines 27-28 record the supersession, so a careful reader can recover it; the archived plan still quotes a false placement ("once it merges"; `default_tuned` excluded although its file is now regenerated from `default`'s). Fix: sync the #583 draft (and line 44) to the live body as was done for #582/#584, and mark line 69's "already in flight" superseded; or label the drafts section "as first filed, later edited".
  - **Rule:** code-check.md, Written data outlives the fix

No parser failures.
