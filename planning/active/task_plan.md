# Task: Backlog sweep 2026-12-01 (#549)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go.

Sweep: 4 moves, 4 batches, 0 closures, 48/48 placed

## Decided at the gate

No plan gate ran in the pane: a coordinator dispatched this park (the coordinator's plan gate), and a sweep plan never passes that gate on its own; the owner's yes to this report is the go. Mechanisms decided in the plan, each named here:

- **The `## Order` table widens to seven columns** with the `headless` cell (`likely` where an open batch has no gate, `—` otherwise; every ticked batch `—`), as step 5's shape has it. Only batch 19 (the PARS vignette, gate "none") and new batch 35 read `likely`.
- **New moves go after move 25 in the Moves table,** the order to take them; move 26 reads `open: start here`.
- **Every new lane clash is ordered in `waits on`** (Plan review, B1): a waiting move behind a free one, the open move first where both are open, and a top-three move ahead of an older open one. Move 29 waits on 12 by the default (29 is not in the top three).
- **`research/provincial_parity_2026_05_11.md` gets no consolidate issue.** The owner answered at move 24's plan gate (2026-11-29): it "may stay flagged `sections`" (`planning/archive/2026-11-issue-536-research-files/task_plan.md`, answers). It is HISTORICAL and not revised.
- **Nothing is folded into move 23 (#535)**, though #542 and #516 share `inst/extdata/vocabulary.csv` with it, against step 3's "joins the open move whose batches touch its files": move 23's build is under way on its own branch and its members are gated, and each move only appends a row to that file. A departure the go approves.
- **No closures are proposed.** Every unplaced issue has an ask still open. #2 and #20 (literature stores, the evidence table: the knowledge repository holds both now) stay singles, as the last two passes kept them; they close only on the owner's word.

- **Owner's answers at the plan gate (issue #549, "Answered at the plan gate, 2026-12-01"):**
  1. File the consolidate issue for `research/accessible_km_divergence.md`, four words over the limit: **(a) file it.**
  2. The 2026-05-11 parity record's header lines: **(b) leave them, as move 24 did; no issue about them.**

## The report

### Changed after the go, by the code-check rounds

The report below is what the owner read at the gate. The three code-check rounds (`review-round1.md` to `review-round3.md`) changed it after the go, and `planning/backlog.md` and the issue bodies are the record: #335's single (claimed, its plan parked); batch 32's Touches gains `tests/testthat/test-lnk_vocabulary.R` (clash 23–26, so move 23 waits on 26 by a lane, not by hand); batch 36's gains `RUNBOOK.md` (clashes 27–28 and 27–29: 28 and 29 wait on 27); batch 37's gains `tests/testthat/test-lnk_vocabulary.R` and `data-raw/snapshot_bcfp.sh` (clashes 26–28 and 15–28: 28 waits on 26, and move 15, waiting on crate, waits on 28); move 29's wait names knowledge#304; the tracks line lists #335 and #490 among the `track:wedzin-webmap` carriers; move 23's release runs the fill only if it writes a vocabulary row ("may be the next"), and since move 23's build was under way, #535's body carries the order (an "Owed at the release" line and the wait in its header). Bodies edited after filing: #535, #550, #551, #552, #553, #554.

### Proposed closures

None.

### The moves and their batches

Four new moves, each one batch of one issue: the four issues share no build-and-verify cost (#542 and #516 share files, ordered below), so folding any two would only make one wait on the other's gate. Move 23 (#535), the one open move whose release runs the vocabulary fill, is already planned, its build under way on its own branch, so nothing is folded into it.

| move | batch | issue | gate | model, and the rubric clause |
|---|---|---|---|---|
| 26 | 35: the vocabulary fill without the Imports floors | #545 | none (a mechanism the plan decides) | `sonnet`: a well-specified small fix with tests in place |
| 27 | 36: closure runs model the groups the line rule reads | #546 | #546's three options; the variants base's order | `opus`: multi-file driver code with a real design choice |
| 28 | 37: a link-owned table of fish observations | #542 | its shape and columns; what it feeds; how a source is cited; the first row's date and place | `fable then opus`: the plan is a stored-data design with an outside consumer; the build is routine |
| 29 | 38: kokanee back in `default` | #516 | #516's four questions | `opus`: as rainbow trout's return (move 16) was |

Move 29 is **waiting** on the knowledge repository's literature review telling kokanee from sockeye records (owner, 2026-11-29, at move 22's gate). The other three are `open`.

Placed on the tracks line, not in a batch (both carry `track:publish`, whose umbrella is in the knowledge repository):

- #540: a few target groups drawn on knowledge's tuned thresholds and the parent gradient. Its wait on move 19 is met (PR #547); it still waits on move 12.
- #548: the public read of `habitat/`, an infrastructure change that waits on the owner's word after the account's budget and anomaly alerts. It also carries `track:wedzin-webmap`, whose umbrella is in a private repository.

`## Singles` changes one line: #335 (the webmap of published habitat) now follows #548's public read, not #334's (closed; its last part split out as #548).

### Ranked top three

1. **Move 26 (#545).** Cheap, and the next token release (move 23's) runs the fill, so it is best fixed first. No recurrence recorded: the fill did not fire at 0.98.0 (`FILLED 0`, #545), and the 0.99.0 release commit (de0bc02a) did not change `inst/extdata/vocabulary.csv`.
2. **Move 27 (#546).** Today every closure run into a schema lacking the line rule's groups needs `LNK_GUARD_DOWNSTREAM_NOTE`; #540's few-group builds and the speed track's rehearsal (#418) both run closures.
3. **Move 28 (#542).** The owner asked for it at move 22's gate (2026-11-29). Its first row waits on the owner's date and place for the Duncan cutthroat sighting.

### The lanes the pass makes

The lane checker (`backlog_moves.sh lanes`) on the draft printed these new clashes:

| pair | shared path | which waits |
|---|---|---|
| 12, 27 | `data-raw/habitat_variants_build.R` | 12 (waiting outside) waits on 27 |
| 12, 28 | `inst/extdata/vocabulary.csv` | 12 waits on 28 |
| 12, 29 | `inst/extdata/vocabulary.csv` | 29 waits on 12 (both wait outside; the default) |
| 17, 26 | `CLAUDE.md` | 17 (waiting outside) waits on 26 |
| 17, 27 | `research/study_area_run.md` | 17 waits on 27 |
| 23, 28 | `inst/extdata/vocabulary.csv` | 28 waits on 23 (23 is in flight) |
| 23, 29 | `inst/extdata/vocabulary.csv` | 29 waits on 23 |
| 26, 29 | `tests/testthat/test-lnk_vocabulary.R` | 29 waits on 26 |
| 28, 29 | `inst/extdata/configs/default/config.yaml`, `R/lnk_observation_records.R`, `RUNBOOK.md`, `research/species_presence.md`, `inst/extdata/vocabulary.csv` | 29 waits on 28 |

Three existing rows change `waits on`:

- move 12 gains 27 and 28 (`3, 11, 16, 22, 23, 24, 27, 28`);
- move 17 gains 26 and 27 (`3, 13, 14, 16, 18, 19, 21, 22, 23, 24, 26, 27`);
- **move 23 (#535, in flight; its build was under way on its own branch when this pass committed, so #535's body carries the order) gains 26** (`22, 24, 26`): move 26 is ranked first, its fix should land before move 23's release runs the fill, and move 23's plan edits `tests/testthat/test-lnk_vocabulary.R`, which batch 35 edits too. Until move 26 merges, `free` no longer offers move 23.

Lanes: 26 `H`, 27 `C`, 28 `E`, 29 `E`. No older batch's Touches line was narrowed; no `UNKNOWN`. `free` on the draft offers moves 26 and 27.

### Research issues proposed (filed at step 7; the pass does not place them)

The research check flagged three files. Duplicate search: no open issue names any of them.

**1. Consolidate `research/study_area_run.md`**

> **If we do it:** `research/study_area_run.md` states what is known about study-area and provincial runs in under 3,000 words, so move 17's rewrite after the next provincial run starts from a current statement. **If we never do:** each run's record keeps growing the file, which the research check flags on every pass, and a reader digs the current answer out of the history.
>
> The research check flags it on `words`: 3,146 prose words against 3,000 (`research_check.sh`, 2026-12-01). Move 24 (#536) cut it from 5,318 words; #531's line-rule section put it back over. Revise each finding in place and delete what a later one superseded; git and the archive READMEs hold the history (`planning.md`, "One topic file, revised in place"). Move 17 (#502) edits this file: consolidate before it, or inside it.

**2. Consolidate `research/accessible_km_divergence.md`**

> **If we do it:** `research/accessible_km_divergence.md` drops under the research check's 3,000-word limit and stops being flagged on every backlog pass. **If we never do:** the file is flagged at every pass for four words over the limit.
>
> The research check flags it on `words`: 3,004 prose words against 3,000 (`research_check.sh`, 2026-12-01). Move 24 (#536) re-verified and dated it on 2026-11-29. A trim of its longest restated passage settles it.

The second is four words over; the owner said file it (decision 1).

### Umbrella drafts (filed at step 7 as shown, changed only where the go changes them)

Each body opens the same way; the numbers in brackets are filled at filing.

**Backlog move 26: The vocabulary fill without the Imports floors**

> **If we do it:** the release step that fills `next` in `inst/extdata/vocabulary.csv` runs on any host that can run git and R, so move 23's release and every token release after it fill their rows with no dependency installed first. **If we never do:** on a release host with a dependency below DESCRIPTION's `Imports:` floors, the fill stops after the release has bumped DESCRIPTION and NEWS, and someone installs the dependency and re-runs it.
>
> Backlog move 26 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 26.
>
> ## Batch 35: The vocabulary fill without the Imports floors
>
> **Why here:** the fill runs at every token release, and move 23's is the next.
> **Touches:** `data-raw/vocabulary_version_fill.R`, `tests/testthat/test-lnk_vocabulary.R`, `CLAUDE.md`
> **Decided at the gate:** nothing for the owner. Sourcing `R/lnk_vocabulary.R` alone, or a Working Conventions line, is a mechanism the plan decides; the two internals the script reaches use base R alone. Moves 17, 23 and 29 wait on this move.
>
> | issue | title |
> |---|---|
> | #545 | The vocabulary fill script needs every Imports floor met on the release host |

**Backlog move 27: Closure runs model the groups the line rule reads**

> **If we do it:** a closure run models, or reads, every group whose barrier rows its recompute's downstream check reads, so a scratch closure build passes with no written override. **If we never do:** every closure run into a schema that lacks those groups needs `LNK_GUARD_DOWNSTREAM_NOTE`, and its focal groups' access is computed without those groups' barriers.
>
> Backlog move 27 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 27.
>
> ## Batch 36: Closure runs model the groups the line rule reads
>
> **Why here:** split from move 19 (#531), so it joins a move of its own; one small closure run into an empty schema proves it.
> **Touches:** `R/lnk_wsg_resolve.R`, `R/lnk_wsg_downstream_check.R`, `R/lnk_downstream.R`, `data-raw/study_area_wsgs.R`, `data-raw/study_area_run.sh`, `data-raw/study_area_lines.sh`, `data-raw/study_area_lines_check.R`, `data-raw/wsg_recompute_one.R`, `data-raw/habitat_variants_build.R`, `research/study_area_run.md`
> **Decided at the gate:** #546's three options (one level, with the override reason written for the added groups and their outputs marked unchecked; the added groups' barriers loaded from a published export at 0.93.0 or later; a walk limited to what the focal groups' paths reach, not measured); the variants base's error-mode check on groups whose lines depend on each other. Moves 12 and 17 wait on this move (`data-raw/habitat_variants_build.R`; `research/study_area_run.md`).
>
> | issue | title |
> |---|---|
> | #546 | Closure runs model the groups the line rule reads (#522's closure half, split from move 19) |

**Backlog move 28: A link-owned table of fish observations**

> **If we do it:** fish records the provincial database does not hold (our surveys, colleagues' data, the literature) count in link the way bcfishobs records do, each with its source. **If we never do:** such a record can only be written into a presence tracker's story, where nothing reads it.
>
> Backlog move 28 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 28.
>
> ## Batch 37: A link-owned table of fish observations
>
> **Why here:** one new bundle file and its reader, before any row is added; the owner asked for it at move 22's gate.
> **Touches:** a new `inst/extdata/configs/default/overrides/observations_link.csv`, `inst/extdata/configs/default/overrides/README.md`, `inst/extdata/configs/default/config.yaml`, `R/lnk_observation_records.R`, `R/lnk_presence_check.R`, `R/lnk_pipeline_prepare.R`, `R/lnk_pipeline_break.R`, `R/lnk_pipeline_access.R`, `R/lnk_vocabulary.R`, `tests/testthat/test-lnk_observation_records.R`, `RUNBOOK.md`, `research/species_presence.md`, `inst/extdata/vocabulary.csv`
> **Decided at the gate:** its shape (a bundle file beside the exclusions, or a dataset loaded beside bcfishobs) and columns; what it feeds (the presence check only, or also the breaks, code 2 and the lifts, which moves the `cut` and `acc` specs with every row); how a source is cited; the first row, the Duncan cutthroat sighting, whose date and place come from the owner. The knowledge repository is building per-stream record sets from the literature and from our own eDNA beside the Province's observations (an open-issue search there for "observations"): the plan decides whether this table reads them or they read it. Waits on move 23, which writes `inst/extdata/vocabulary.csv`; move 12 waits on this move.
>
> | issue | title |
> |---|---|
> | #542 | A link-owned table of fish observations: our surveys, colleagues' data and the literature |

**Backlog move 29: Kokanee back in `default` (waiting)**

> **If we do it:** `default` models kokanee again, on a presence column sourced from its records, and the presence review's last 138 rows are decided. **If we never do:** kokanee stays paused in `default`, with no access, habitat or mapping code anywhere.
>
> Backlog move 29 in `planning/backlog.md`, **waiting** on the knowledge repository's literature review telling kokanee from sockeye records (owner, 2026-11-29, at move 22's gate). Run `/planning-init <this issue>` once that review is in. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 29.
>
> ## Batch 38: Kokanee back in `default`
>
> **Why here:** one record rule, one overlay, one `acc` row, as rainbow trout's return was (move 16).
> **Touches:** `inst/extdata/configs/default/species_modelled.csv`, `inst/extdata/configs/default/species_pooling.csv`, `inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv`, `inst/extdata/configs/default/wsg_species_presence_review.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/dictionary_species_pooling.csv`, `R/lnk_observation_records.R`, `R/lnk_pipeline_species.R`, `R/lnk_presence_measures.R`, `tests/testthat/test-lnk_config.R`, `tests/testthat/test-lnk_vocabulary.R`, `inst/extdata/vocabulary.csv`, `RUNBOOK.md`, `research/species_presence.md`
> **Decided at the gate:** the four questions in #516's body, answered from the review. Waits on moves 12, 23, 26 and 28, which edit its files.
>
> | issue | title |
> |---|---|
> | #516 | Bring kokanee back to default: source its presence column, decide its 138 review rows |

### The placed count

48 open issues frozen (#549 included, named on the `**Verified:**` line). Placed: 18 batched in moves not ticked (14 already, #545, #546, #542 and #516 new), 5 move umbrellas (#480, #500, #502, #535, #537), 16 singles, 8 on the tracks line (#377, #410, #411, #418, #487, #466, and #540 and #548 new), 0 closed or transferred, and the sweep's own issue. None was left open in a ticked batch. `backlog_moves.sh unplaced` on the draft prints nothing for the 47 others.

public repo: the file and the umbrella bodies will be scanned before writing.

### The file, as step 5 will write it

Written from the current `planning/backlog.md` by these edits, each checked on a draft at `<git dir>/backlog_draft.md` (lanes and coverage above):

1. A `**Verified:**` paragraph after the 2026-11-29 one:

   ```
   **Verified:** 2026-12-01 against 48 open issues · **Produced by:** a read of the six open issues the
   file did not place (#548, #546, #545, #542, #540, #516) and their comments (none carried any); each premise
   against `origin/main` (153f6154, link 0.99.0): `vocabulary_version_fill.R` still loads the package to reach two
   internals, closure runs still resolve the outlet closure while the downstream check reads the line rule
   (`.lnk_wsg_line_deps()`), no link-owned observations file exists, and #540's wait on move 19 is met (PR #547);
   the research check (3 files flagged: `study_area_run.md` and `accessible_km_divergence.md` grown past 3,000
   words, and the 2026-05-11 parity record, a historical file move 24 left as it is); open issues in the
   knowledge repository on kokanee and on per-stream record sets (`repo:NewGraphEnvironment/knowledge is:open
   kokanee`, `... observations`) · the pass's own issue, #549 · four umbrellas filed for moves 26 to 29
   ```

   The last clause names the umbrella numbers once filed.
2. Four Moves rows after move 25's, umbrella cells filled at step 7:

   ```
   | - [ ] 26 | #<u26> | 35: the vocabulary fill without the Imports floors (1 issue) | open: start here | H | — | sonnet |
   | - [ ] 27 | #<u27> | 36: closure runs model the groups the line rule reads (1 issue) | open | C | — | opus |
   | - [ ] 28 | #<u28> | 37: a link-owned table of fish observations (1 issue) | open | E | 23 | fable then opus |
   | - [ ] 29 | #<u29> | 38: kokanee back in `default` (1 issue) | **waiting** on the knowledge repository's literature review telling kokanee from sockeye records | E | 12, 23, 26, 28 | opus |
   ```

3. `waits on`: move 12 `3, 11, 16, 22, 23, 24, 27, 28`; move 17 `3, 13, 14, 16, 18, 19, 21, 22, 23, 24, 26, 27`; move 23 `22, 24, 26`.
4. The tracks line: after `provenance (...: #466)`, insert `, publish (`track:publish`; its umbrella is in the knowledge repository: #540, a few target groups drawn on the parent gradient once move 12 lands, and #548, the public read of `habitat/`, which waits on the owner's word after the account's budget and anomaly alerts; #548 and move 12 also carry `track:wedzin-webmap`, whose umbrella is in a private repository; the publish track's other members here, #332, #335, #480 and #490, are placed in their moves and singles)`.
5. The `## Order` table widened to seven columns (`headless` before `why here`), with four rows:

   ```
   | 35 | #<u26> | the vocabulary fill without the Imports floors: #545 | 1 | — | likely | it runs at every token release; move 23's is the next, and waits on it |
   | 36 | #<u27> | closure runs model the groups the line rule reads: #546 | 1 | #546's option; the variants base's order | — | one small closure run into an empty schema proves it |
   | 37 | #<u28> | a link-owned table of fish observations: #542 | 1 | its shape and columns; what it feeds; how a source is cited; the first row's date and place | — | one new bundle file and its reader, before any row is added |
   | 38 | #<u29> | kokanee back in `default`: #516 | 1 | #516's four questions, answered from the literature review | — | one record rule, one overlay, one `acc` row, as rainbow trout's return was |
   ```

6. Batch sections 35 to 38 before `## Singles`, each with its carry line, the Touches line from its umbrella, and a paragraph as its umbrella says it (the text is in `findings.md`, "Batch sections as drafted").
7. `## Singles`: `- #335: a webmap of published habitat; after the public read of `habitat/` (#548, on the publish track).`

## Phase 1: Set up the sweep's state

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s frozen set to `$GD/backlog_frozen.txt` when that file is absent

## Phase 2: Write the pass

- [x] `/backlog-sweep` step 5 (re-list against the frozen set; apply each `GO-CLOSED`, `GO-NEW` and `GO-MERGED` as a fact; write the file as above; coverage check with `SWEEP_ISSUE=549`), then step 6 (draft the four umbrella bodies to `umbrella_<n>.md` in the git dir after the go stamp, `UMBRELLAS=4`; scan the file and the drafts)

## Phase 3: File

- [x] Step 6's rule: a body the scan makes you rewrite is shown to the owner again before it is filed
- [x] Step 7: the Plan review ran before this baseline (`review-plan.md`) and is folded in here; file the four umbrellas and the agreed research issues (the file names the umbrellas), fill their numbers into the Moves table, the `## Order` rows, the batch carry lines and the `**Verified:**` clause; the tick check on a copy, the lanes re-check, the model check. No agreed closures to comment.

## Phase 4: Commit

- [ ] Step 8's `prwaits`/`unwait` (opens any move a merged PR frees), then `/code-check` on the staged `planning/backlog.md`, the last edit to it
- [ ] Step 8's commit and push on this branch, never the default branch
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #549`, outside any code span

## Owed at the end (reported, done after merge)

- [ ] #540's body still says it waits on move 19 (#531), which merged in PR #547: tell the owner, whose issue body it is, at the report

## Validation

- [ ] Tests pass (no code changes; the backlog parser's checks in phases 2 and 3 stand in)
- [ ] `/code-check` clean (once over the branch)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

The pass is proved by its own checks: step 5's coverage check (every frozen issue placed), step 7's tick check on a copy (every open move ticks cleanly), the lanes re-check (only the clashes above, each with its wait), the model check, and step 6's public scan of the file and the umbrella drafts.
