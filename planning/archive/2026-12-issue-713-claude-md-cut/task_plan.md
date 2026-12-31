# Task: Backlog move 54: `research/recompute_cost.md` re-read, and `CLAUDE.md` cut to its working rules (#713)

A session here should start with the rules it needs, and what a recompute costs should be stated as the
code stands. `CLAUDE.md` holds 339,829 bytes above the shared-conventions marker at the branch point
(`d77b2957`); about 294 KB of them are 119 dated Status sections. Members: #689 (batch 73), #695 (batch 74).

## Decided at the gate

No plan gate ran in this session: these are the plan's own mechanism choices, open to the coordinator's
plan gate.

- **One pull request, both batches.** Of 429 facts in the Status sections that carry a name or number to
  search for, 393 have at least 80 % of those names and numbers in another tracked file already. That match is
  by token, so it sizes the work and settles no single fact.
- **Target: 30,000 bytes or less above the marker**, the size past which the conventions check warns. That
  warning already runs in every capture pass, so no new size test is added here.
- **A ledger is the proof: one line per Status section, and under it one row per fact** (each list item and
  each paragraph that opens in bold). A row reads `kept-at` or `moved-to` with a file, a heading and a short
  string copied word for word from there; or `stale` with the later section, NEWS entry or code line that
  overtook it; or `story` with the archive or NEWS entry that holds it; or `owed` with where the step went. The
  old text stays readable at `git show d77b2957:CLAUDE.md`. (Review: one line per section let a fact wrongly
  called recorded vanish unseen.)
- **A fact holds only if** no later section or NEWS entry changes it and the code it names, if any, still
  does it. Sections are read newest first, since older ones are contradicted without saying so: line 1172
  (every 15 and 20 % position breaks a stream) by line 948, and line 1751 (`crossings.csv` read in the load)
  by #609.
- **Where a fact may live.** `NEWS.md` or an archive is home enough for what happened. A trap or finding that
  still applies has to be in `RUNBOOK.md`, `research/`, a function's help or a comment at the code; if only an
  archive holds it, it moves.
- **`## Exported Functions` goes** to one line pointing at the reference site and `man/`: it is an
  inventory of what the roxygen text already says. `## Open Issues` goes too: all four it lists (#20, #21, #52,
  #75) are closed. So do `## Recently closed`, `## Older closed` and the one-line R&D section, which names a
  private repository.
- **The Working Conventions stay**, each cut to its rule, its reason and how to apply it.
- **Dated logs and archives that cite `CLAUDE.md` are left alone** (`data-raw/logs/`, `planning/archive/`):
  they record what was true then. Living files that cite it are corrected.
- **The third later export is included.** #689 names two `default` builds after 2026-11-03; the published
  root holds three (2026-11-14, 2026-12-09, 2026-12-25), so all three go in.
- **`Bump: patch`.** `RUNBOOK.md` ships with the package and this branch edits it.
- **No owed step is carried out here.** Each is checked and put where it will be done; no schema, folder or
  object is deleted, and nothing is published or run.
- **Notes to other repositories are drafted, not posted.** Several sections record that such a note waits on
  the owner's word, so all of them go to `findings.md` and the pull request lists them. Edits to this
  repository's own issues are made, by adding to the body.
- **One new issue at most**, for steps that fit no open issue: #713 asks for it in so many words. Its body is
  committed in `findings.md` before it is filed.

## Phase 1: Batch 73, `research/recompute_cost.md` re-read against the code (#689)

- [x] Before building: the backlog's members re-check for batch 73, as /planning-init step 4 gives it
- [x] Save the published recompute minutes as evidence: `data-raw/logs/recompute_cost_689/` with a README,
      one script that reads each run's `log_recompute` records from the published export (`RUNBOOK.md` §6d has
      the layout, under `provenance/recompute_id=<id>/`; it needs read credentials; the three run ids are in
      `findings.md`), and its CSV (one row per run and group: run id, config, group, minutes, link and fresh
      version). No host column. The script refuses a run without 241
      distinct finished groups
- [x] Count the rows the chinook access view holds today from the published `default` barriers (the view's
      own source list, `R/lnk_barriers_views.R`), before and after overrides, in the same evidence folder
- [x] Re-read each section against `R/lnk_pipeline_access.R`, `R/lnk_access.R`, `R/lnk_barriers_views.R` and
      `data-raw/wsg_recompute_one.R`, and correct what moved:
  - the provincial share is measured: a table of the seven provincial recomputes with date, config, link and
    fresh version, width, segments where recorded and minutes summed: 597 (2026-10-17, `-j4`), 839
    (2026-10-23, `-j8`), 126.8 (2026-11-02, `default_minimal`, another network), 156.2 (2026-11-03), 128.5
    (2026-11-14), 181.2 (2026-12-09) and 166.0 (2026-12-25). The first four come from
    `research/study_area_run.md`, the last three from this script
  - the table's limits, beside it: `default`'s segments halved between the second run and the fourth (11.39 M
    to 5.55 M); the first two differ in width; the last three ran on a cloud host and not the dispatcher; some
    ran beside modelling legs. So no single change is credited with the fall
  - the upstream observation walk asks for distinct species since 0.73.0, and a recompute does not walk
    observations at all (`observations = NULL`)
  - the row counts: the copies one holder per position (0.93.0) removed were 1,864 rows on `fresh_default` at
    0.78.2 (`research/barrier_rules.md`, "Copies of one barrier"), about 0.03 % of the chinook view, so their
    cost was small. Today's size of the view is given beside it (first count: 7,245,550 rows before overrides in the
    2026-12-25 export), and not as the measure of the copies
  - "What would fix it" becomes what was done; the 2026-10 measurements stay, each with its date
- [x] Fold the two issue-headed sections into the current statement where that reads better, and add no
      new issue-headed section
- [x] Date the `**Verified:**` line, add #689 to its issues, and correct the row in `research/README.md`
- [x] The research check reads `research/recompute_cost.md` as OK
- [x] (Found at the build) A fourth later run, 2026-12-30 at link 0.127.0, was published the day this was
      built, so the table has eight runs; `RUNBOOK.md` §3 listed the observation walk among the array walks
      too, and is corrected

## Phase 2: Batch 74, `CLAUDE.md` cut to its working rules (#695)

- [x] Before building: the backlog's members re-check for batch 74, as /planning-init step 4 gives it

### 2a. The ledger, before anything is cut

- [x] `planning/active/claude_md_ledger.md`: a line for each of the 119 Status sections at `d77b2957`, with
      its line number, and a row for each fact under it as "Decided at the gate" sets out. Newest section
      first. Read each named destination; a shared issue number is not enough
- [x] A check script kept in scratch: every heading has one line, each section's row count equals its count of
      list items and bold-led paragraphs at the base (590 and 305 in all by a first count), and every copied
      string is found in the file its row names
- [x] The same for each non-Status section above the marker that is cut or shortened
- [x] Known homes for the sections with no NEWS line or no archive of their own number: the cleaning
      scripts (NEWS 0.123.0 to 0.125.0), #463 (`data-raw/logs/grad_parent_463/`), #260
      (`planning/archive/2026-10-issue-377-recompute-loadall-260/`), #468, #533, #534 and #328 (their
      archives), and the fresh 0.37.0 section (`RUNBOOK.md` §7, about line 2524)

### 2b. Owed steps, each placed before its section goes

- [x] List all of them. 77 paragraphs and list items open with "Owed", none of them after line 1034, where
      older sections word open work differently: search too for `Open:`, `follow-up`, `not filed`, `unfiled`,
      `drafted`, `still open`, `not done`, `unmeasured` and `waits on` (with "Owed", 103 lines in all). Look
      up the state of every issue number found, since many are closed. Mark each step: done, already in an open
      issue, to be added to one, or a machine's own scratch
- [x] The steps before the next provincial run (the gate, the re-models, fresh in each library, the
      table migrations, the snapshots) are in #502 and #510: check each against those bodies and add what is
      missing there. The steps on the published tiles go to #577, the run-speed measurements to #377
- [x] A line about one machine's scratch (schemas, worktrees, libraries) goes to that machine's own notes, in
      the shared memory folder each session here loads. Check what is still there on the machine the build
      runs on; for another machine, write the list and say it was not checked. The ledger says only "machine
      note". Many such notes exist already: read them first
- [x] Objects under the trial prefix of the bucket are no machine's scratch: their deletion, on the owner's
      word, goes to #577 or the new issue
- [x] "Tell another repository" lines: read the peer issue first and mark the done ones done. Draft the rest in
      `findings.md`; post none
- [x] What fits no open issue goes into one new issue, its body committed in `findings.md` first. The unfiled
      drafts that wait on the owner's word stay unfiled, and the pull request lists them

### 2c. What still holds, moved

- [x] Move each fact the ledger is to mark `moved-to`: mechanics to the `RUNBOOK.md` section that covers them,
      findings to the topic file in `research/`, revised in place rather than appended
- [x] No room had to be made: `research/habitat_thresholds.md` (2,987 words) and `research/barrier_rules.md` (2,999)
      took no fact, and `research/species_presence.md` (2,955) took one, in a table cell the 3,000 limit does not count
- [x] No new research file was needed: every moved fact had a topic file or a `RUNBOOK.md` section
- [x] Nothing written names one of our machines, a home path or a private repository: the moved text, the
      ledger, `findings.md`, the issue edits and the pull request body alike

### 2d. The cut

- [x] `CLAUDE.md` above the marker holds: what the package is and the `RUNBOOK.md` and `research/`
      pointers; repository context; the pointer to `planning/backlog.md` for the next move; where a release's
      record goes; architecture and data sources; the database connection; the bcfishpass rebuild cadence and
      version pins; the correctness bar; the config change workflow; the working conventions
- [x] "Where a release's record goes": what changed to `NEWS.md`; measurements and the run's story to the
      issue's archive; a finding to `research/`; mechanics to `RUNBOOK.md`; an owed step to the issue that will
      do it; one machine's scratch to its own notes. `CLAUDE.md` takes only a rule, a command or a one-line
      pointer, and no dated Status section
- [x] The local database section names `docker start fresh-db` for a container that exists and has
      stopped, and `docker compose up -d db` for the first start alone, with why. `RUNBOOK.md` §0 says the same
- [x] "Integration with fresh", the break label convention and "Pipeline for any watershed group": one
      line each where `RUNBOOK.md` or the function help covers them, moved to `RUNBOOK.md` where not
- [x] Pointers into `CLAUDE.md` set right: `RUNBOOK.md` (its opening names it for what has shipped, now
      `NEWS.md`; the correctness bar pointer stays true), `data-raw/cypher_prep.sh` (names a heading that is
      gone), `data-raw/recompute_schedule_sim.R`, `research/observation_breaks.md`,
      `research/provincial_run_runbook.md` (a heading that is gone), `research/recompute_parallel_2026_09_01.md`
      and `research/upstream_input_provenance.md`. The schedule script's new target is
      `research/study_area_run.md`, which holds both re-run times. `planning/backlog.md` line 5 names the Status
      sections as what one past sweep read: it stays. Search again for others
- [x] The text above the marker names no machine of ours, home path or private repository

## Phase 3: Proof and release

- [x] Bring in `origin/main`. A Status section another branch added since `d77b2957` goes through the
      ledger like the rest: move 53 (#712) is being built now, and its plan adds one. Repeat this after the
      last merge of `origin/main`, just before the pull request is ready
- [x] Run the ledger check again over the base and `origin/main`, and put its output in `findings.md`
- [x] The bytes from the marker down equal `origin/main`'s
- [x] Every relative link in `CLAUDE.md`, `RUNBOOK.md` and the touched `research/` files resolves
- [x] A fresh reader takes at least 20 sections, chosen by number and not by us, and judges for each row
      whether the copied string says what the old fact said, and whether each `stale` is. On a miss, every
      row routed for the same reason or to the same file is read again, and a new sample is taken until one is clean
- [x] The fresh reader compares every Working Convention, old against new: the rule, its reason and how to
      apply it are all still there
- [x] The research check flags no file this branch touched, `research/observation_breaks.md` apart: it is flagged
      on age already, and one corrected pointer does not re-verify it
- [x] `NEWS.md` bullet under the development heading, no version changed; the pull request body carries
      `Bump: patch` and the size before and after
- [x] The source-tree tests pass, since both touched scripts and the docs are in the source tree

## Owed at the end (reported, done after merge)

- [ ] The owner's word on each unfiled draft and each note to another repository the pull request lists

## Validation

- [x] Tests pass (118 files, 0 failed)
- [x] `/code-check branch`: six rounds, ended by enumeration (`review-verdict.md`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Phase 1 is proved by the committed script and its CSV, whose sums equal the table's last three rows; Phase 2 by the
ledger check, the fresh reader's sample and the sizes; the cut itself by the unchanged bytes below the
marker. No R code, config or bundle changes, so no model output, token or `config_hash` moves.
