# Task: Backlog sweep 2026-12-14 (#620)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 1 moves, 1 batches, 0 closures, 31/31 placed

## Decided at the gate

No plan gate in this pane: a running coordinator dispatched this park (the coordinator's plan gate), and a sweep plan goes to the owner, whose yes to the report below is the go. Decided in the plan, as mechanism (each with its reason):

- #615 gets a move of its own (move 41, batch 55): no open move touches its files, and the `lanes` check reads it free beside every open move. Its row sits between move 38's and move 40's, since rows are in the order to take them and the ranking below puts it above move 40.
- #616 joins the speed track rather than a move: it is a measurement of provincial-run minutes (a step-timed KOTL rebuild, then the next provincial run's per-group minutes), which is what the speed track carries, and it shares no files with any move. The build attaches it with `umbrella.sh attach`, which labels it `track:speed` and adds it to that track's umbrella table.
- Batch 55's gate is `—`: folding case or refusing an upper-case code is a mechanism, so move 41's own plan decides it and names it; a refusal goes to the owner, and the build is then not headless (added after the go, code-check round 6).
- One research issue is filed for `research/upstream_input_provenance.md` (flagged on age). The 2026-05-11 parity record, flagged on sections, is the historical file move 24 left as it is, as every pass since has said; no issue for it.

## The report

*Corrected after the go (code-check rounds 1 to 3, `review-round1.md` to `review-round3.md`): three passages below read as first drafted. "Every reader in the package passes lower-case codes" holds only for the package's own runs: `lnk_pipeline_access()`, `lnk_pipeline_mapping_code()` and `lnk_mapping_code()` are exported and pass species to `is_present()` as given. The clause saying mapping code lower-cases its species before it asks was cut. A refusal goes to the owner, and the umbrella says so. The filed text, #622 and batch 55 of `planning/backlog.md`, carries the corrections.*

### Proposed closures

None. Every outside wait the file names was re-read and is still open: crate's self-describing snapshot contract (move 15), fwapg's decision on the default downstream walk (#366), and fresh's move giving `id_segment` its identity at assignment (#203). No premise of an open issue was found moved by `origin/main` (c53bfc39, link 0.109.0).

### Moves and batches

**Move 41 (new), batch 55: upper-case species codes in `lnk_presence()`** (1 issue: #615). Model: `sonnet` (well-specified work with tests in place: one function and its test). Order table `headless`: `likely` (gate `—`).

- **Members:** #615 (`lnk_presence()$is_present()` returns `FALSE` for upper-case species codes, silently).
- **Why here:** `is_present` is `function(sp) sp %in% present` (`R/lnk_presence.R:126`), with `present` the presence table's species column names (lower case in every bundled table), so `"BT"` reads `FALSE` with no warning. Every reader in the package passes lower-case codes: three calls in `R/lnk_pipeline_access.R` (`:175`, `:218`, `:239`), and mapping code through `.lnk_presence_fn()` (`R/lnk_pipeline_mapping_code.R:269-279`), so no persisted output and no token moves. The issue's options: fold case (`tolower(sp)`) or refuse a code that is not lower case. Mapping code's named-logical presence already folds (#351), and a test holds it equal to `lnk_presence()`, so a refusal edits that reader and its test too.
- **Touches:** `R/lnk_presence.R`, `tests/testthat/test-lnk_presence.R`, `man/lnk_presence.Rd`, `R/lnk_pipeline_mapping_code.R`, `tests/testthat/test-lnk_pipeline_mapping_code.R`.
- **Gate:** `—` (a mechanism the move's plan decides). Should that plan choose to refuse, it changes what an exported function does for outside callers (an error where they got `FALSE`), so that plan puts it to the owner then, and the `likely` headless note no longer holds.
- **Done when:** `is_present()` given an upper-case code answers or refuses, a test pins it, and the roxygen `@return` bullet and example say which.

**#616 on the speed track** (not a move). KOTL's `default` build took 24.7 min on move 29's branch against 4.8 on main, one build each, no step timed (`data-raw/logs/kokanee_return_516/README.md`). The track's line in the file gains it; the build attaches it to the track's umbrella (in the skills repository), which labels #616 `track:speed` and adds a row there. That attach happens before this sweep's PR merges, and closing the PR would not undo it; a re-run skips a member already listed. Its second half reads move 17's provincial-run minutes, which is no wait.

No existing move changes, and no existing row's `waits on` or model changes.

### Ranked top three

1. **Move 37 (#601)**, a minimal-network bundle on wet's discharge with the fill: the first open move, and moves 38, 40 and 17 wait on it.
2. **Move 38 (#608)**, `default`'s known-habitat range rule: moves 40 and 17 wait on it.
3. **Move 41 (#615)**, new: free of every open move's files, cheap, and can run beside move 37 in its own lane.

No recurrence promotes anything this pass.

### Lanes the pass makes

`lanes` over the draft (`BACKLOG_ROOT` set to the repo root, run again after the review widened batch 55's Touches) prints `FREE` for move 41 against every other move (15, 17, 25, 37, 38, 40), and no `LANES-NEW` line: no new `CLASH`, no `UNKNOWN`. Move 41 takes a lane of its own (`M`). The clashes it prints (17/40, 25/40, 37/38, 37/40, 38/40) are all in the current file already, each with its `waits on` set. No older batch's Touches line is narrowed.

### Research issue (filed by step 7 on the go; the pass does not place it)

**Title:** Re-verify `research/upstream_input_provenance.md`

**Body:**

> **If we do it:** `research/upstream_input_provenance.md` says what pins each upstream input as the code does today, with a current `**Verified:**` date, and stops being flagged at every backlog pass. **If we never do:** the file keeps telling a reader that `bcfishobs_sha` pins the bcfishobs code, which 0.82.0 retired, and is flagged on age at every pass.
>
> The research check flags it on `age`: its `**Verified:**` line reads 2026-10-13, more than 60 days ago (`research_check.sh`, 2026-12-14; 1,027 prose words, 1 section counted). Since then 0.82.0 (#474, #451) retired `bcfishobs_sha` for the observations' loaded version, added `log.bcfp_date_completed` and one bcfp pin rule, and 0.88.0 changed how `cabd.dams` loads, so the table under "What pins each input today" reads stale in at least its bcfishobs row. Re-read each section against `origin/main` and the code it describes (`R/lnk_log.R`, `R/lnk_artifact.R`, `data-raw/snapshot_bcfp.sh`), correct what moved, and date the line.

### Umbrella (filed by step 7 on the go)

**Title:** Backlog move 41: Upper-case species codes in `lnk_presence()`

**Body:**

> **If we do it:** a caller that passes upper-case species codes to `lnk_presence()$is_present()` gets an answer or an error, never a silent `FALSE`. **If we never do:** a script that writes `is_present("BT")` reads every species as absent and goes on, as one evidence script did during move 29.
>
> This is move 41 of `planning/backlog.md` (#620's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.
>
> When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 41, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.
>
> ## Batch 55: Upper-case species codes in `lnk_presence()`
>
> **Why here:** #615 (`lnk_presence()`'s `is_present(sp)` is `sp %in% present`, where `present` holds the presence table's species column names, lower case in every bundled table, so `is_present("BT")` returns `FALSE` with no warning, as one evidence script read every species absent during move 29). The issue's two options: fold case inside `is_present()` (`tolower(sp)`), or refuse a code that is not lower case. A mechanism, so the plan decides it and names it; the issue calls folding the smaller change, and mapping code's other presence form already folds (`.lnk_presence_fn()`'s named-logical branch, from #351), which a test holds equal to `lnk_presence()`, so a refusal edits that reader and its test too. Every reader in the package passes lower-case codes (three calls in `R/lnk_pipeline_access.R`, and mapping code, which lower-cases its species before it asks), so no persisted output and no token moves. Done when: `is_present()` given an upper-case code answers or refuses, a test pins it, and the roxygen `@return` bullet and example say which. No open move touches these files.
>
> **Touches:** `R/lnk_presence.R`, `tests/testthat/test-lnk_presence.R`, `man/lnk_presence.Rd`, `R/lnk_pipeline_mapping_code.R`, `tests/testthat/test-lnk_pipeline_mapping_code.R`
>
> **Decided at the gate:** nothing yet; the plan picks fold or refuse.
>
> | issue | title |
> |---|---|
> | #615 | lnk_presence()$is_present() returns FALSE for upper-case species codes, silently |

### Placed count

The frozen set holds 31 open issues. Placed: 6 move umbrellas (#500, #502, #537, #601, #608, #617); 9 batched (#83, #201, #490, #491, #510, #598, #603, #611, and #615 in batch 55); 5 singles (#203, #224, #270, #332, #366); 10 on tracks (#377, #410, #411, #418, #466, #487, #540, #577, #593, and #616 on the speed track); and #620, this pass's own issue, named on the `**Verified:**` line. No issue step 1 read as unplaced is one a ticked batch names (#83, #201 and #270 sit in ticked batches 16 and 9, and earlier passes placed them in batch 34 and the singles).

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Set up the pass on the build machine

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty

## Phase 2: Write the pass and scan it

- [x] `/backlog-sweep` step 5 (re-list, apply each `GO-CLOSED` / `GO-NEW` / `GO-MERGED` as a fact; write the Verified block, the move 41 row between moves 38 and 40, the Order row 55, the batch 55 section and the speed track line as drafted in `findings.md`; coverage check with `SWEEP_ISSUE=620`), then step 6 (one umbrella body drafted after the go, `UMBRELLAS=1`, then the public scan); run `public_leak_scan` on the research issue's body too, from a file not named `umbrella_*.md`
- [x] `/code-check` on the staged `planning/backlog.md` and the two drafted bodies, before anything is filed: a fix after the filing would mean editing the filed issue too

## Phase 3: File and place

- [x] Step 7: file the move 41 umbrella (the file names it, in place of the stand-in), file the research issue, and attach #616 to the speed track (`umbrella.sh attach <the speed track's umbrella> link#616 speed`, the umbrella found by `umbrella.sh list`); no closure is agreed, so no closure comment; the tick check, `lanes` and the model check over the written file

## Phase 4: Commit

- [x] Step 8 on this branch, never the default branch (no answer ledger: that step is for the skills repository only); commit subject "Backlog pass: 1 move, 1 batch, 0 closures", with a body and the `Co-Authored-By` trailer

## Phase 5: Review and ship

- [x] `/code-check branch` after the last edit to `planning/backlog.md` (step 7's umbrella numbers included)
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #620` outside any code span (no agreed closures)

## Validation

- [ ] Tests pass (no code changes: the pass edits `planning/backlog.md` only)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: step 5's coverage check reads every frozen issue placed; step 6's scan reads the file and the umbrella clean; step 7's tick check ticks every open move on a copy, and `lanes` and the model check run on the written file.
