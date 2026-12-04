# Task: Backlog sweep 2026-12-04 (#579)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 3 moves, 4 batches, 0 closures, 45/45 placed

## Decided at the gate

No plan gate in this pane: the session was dispatched by a running coordinator (`GATE=coordinator`), so this plan is parked for the coordinator's plan gate, which never passes a sweep plan: the owner's yes to this report is the go. The mechanism choices below were made while planning (mechanism is decided in the plan):

- New moves are numbered in the order to take them (33, 34, 35) and batches continue the file's sequence (43 to 46); stand-in numbers in this plan and the file are `#9001`, `#9002`, `#9003` (the umbrellas of moves 33 to 35) and `#9004` (the research issue), numeric because `backlog_moves.sh` refuses a non-numeric umbrella; step 7 replaces them with the real numbers.
- #577 (the province's tiles PUBLISH) carries `track:habitat-map` and `track:wedzin-webmap`, so it is placed on the tracks line, not in a move.
- #132 leaves `## Singles`: the fresh release it waited on has shipped (fresh v0.59.0, 2026-12-03), and it shares #573's pin, files and known-habitat table.
- The research issue is placed in move 35 at filing, as the backlog rule for issues filed after a pass allows ("join ... when they are filed"), not left for the next pass as move 30's research issues were: it is one file and one check, and move 29 should wait on it.
- Batch 44's range rule reaches the habitat gate through `.lnk_habitat_gate_overlay(cfg, loaded)`, which every caller of `lnk_habitat_gate()` already uses, so no caller changes and batch 44 does not touch `data-raw/habitat_variants_build.R` (move 12's file).
- Three singles whose blockers moved are reworded, none closed: #213 (unblocked since #212 closed 2026-11-23, its compare still unbuilt), #203 (fresh's two id_segment issues closed; its open id_segment-at-assignment move holds fresh's half), #169 (#204, which it pulled against, closed 2026-11-27; it still waits on the infrastructure snapshot).
- The flagged 2026-05-11 parity record (on sections) stays as it is: a historical dated file, as every pass since move 24 has left it. No issue.

## Open decisions

1. **Move 33 (grayling's `default` thresholds) goes first, and move 12 waits on it** (an existing row's `waits on` changes). Move 33 is two cells and one measured build, ready now; `README.md` and the PARS vignette (`vignettes/pars-habitat-connectivity.Rmd`, which move 12's batch 19 rebuilds) print GR's values in force, so `lanes` prints `CLASH 33 12`, and the knowledge repository's grayling retune started from the proposed values, a second reason for batch 17 to follow. Recommended: yes. The alternative keeps move 12 first and makes move 33 wait on it.
2. **Move 17 waits on moves 33 and 34** (an existing row's `waits on` changes). Move 33 moves the `default` family's `config_hash` and grayling's habitat, as move 32 did. Move 34: fresh v0.59.0 changes nothing for link until link opts in, but v0.60.0 refuses a table holding duplicate keys, and the owner's choice of known spawning in `default`'s connect can move output. Recommended: yes. The alternative is a pin-only move first (fresh v0.60.0 with `frs_habitat_connect(known = NULL)`, no output change) that move 17 waits on instead, leaving #573's and #132's opt-ins and measurements to land after the provincial runs.
3. **Move 29 (kokanee, waiting) also waits on moves 33, 34 and 35** (an existing row's `waits on` changes): they edit `inst/extdata/configs/default/config.yaml`, `RUNBOOK.md` and `research/species_presence.md`, which move 29 edits too (`lanes` prints the clashes). Recommended: yes; move 29 waits on an outside literature review anyway.
4. **Move 35 carries two unrelated small batches** (the publish test's flake and the research file), one PR on `sonnet`, so the owner holds one more move rather than two. Recommended: yes. The alternative is two one-batch moves.
5. **Move 33 waits, or not, on the knowledge repository's open read of grayling's FISS workbook records**, which could add evidence to the two values. Recommended: no wait (move 33 stays `open: start here`); new evidence would be a later edit. A wait makes move 33 `**waiting**` and undoes decision 1.

## The report

### Proposed closures

None. No open issue's premise is disproved, superseded or of no consequence on today's read. The four new issues each have work left; #132's blocker is gone, so it joins a batch.

### The moves and their batches

**Move 33, `#9001`: grayling's `default` thresholds from the evidence** (1 issue). Model `opus` (the default: a threshold change whose output must be measured on built groups, not a doc edit). Lane E. Waits on nothing; move 12 waits on it (open decision 1).

- **Batch 43. Grayling's `default` thresholds from the evidence:** #580.
  - **Why here:** one thresholds edit and one measured build, before move 17's provincial runs read `default`.
  - **Touches:** `inst/extdata/configs/default/parameters_habitat_thresholds.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `README.md`, `vignettes/pars-habitat-connectivity.Rmd`, a new `data-raw/logs/grayling_default_580/`.
  - **Gate (for the move's own plan):** the owner's yes to the two values (`rear_gradient_max` 0.0349 to 0.0549, `spawn_channel_width_min` 4 to 3; the other four GR values stay); the evidence cited at the knowledge repository's merged commit, not the branch commit the issue names (the knowledge repository's grayling baseline issue closed 2026-12-04); whether `spawn_mad_min`, converted from the old 4 m width (#307), is reconverted from 3 m by `data-raw/query_width_mad_equivalent.R` or kept as #580's placeholder (reconverted, `research/habitat_discharge.md` changes too). Whether to wait on the FISS workbook read is asked at this pass's go (open decision 5).
  - `default_tuned` overrides the whole thresholds file, so the change reaches `default`, `default_minimal` and `default_parent`; `config_hash` moves for those three, and no output token moves (habitat thresholds are in no token spec).

**Move 34, `#9002`: known habitat in classify and connect, at fresh 0.60.0** (2 issues). Model `opus` (multi-file code with real design choices: a config key, a gate rule, a fresh internal replaced). Lane E. Waits on move 33 (both edit `inst/extdata/configs/default/config.yaml`).

- **Batch 44. Known habitat in classify and connect, at fresh 0.60.0:** #573, #132.
  - **Why here:** one fresh pin and one pre-run gate pay for both, and both hand the bundle's known habitat (`user_habitat_classification`) to fresh. fresh v0.59.0 shipped the overlay's `range_mode` (#573) and the exported `frs_habitat_connect(known =)` (#132's shipped shape); v0.60.0, the latest, gives the tables fresh writes a unique key.
  - **Touches:** `DESCRIPTION`, `R/lnk_pipeline_classify.R`, `R/lnk_pipeline_connect.R`, `R/lnk_habitat_gate.R`, `R/lnk_preflight_fresh.R`, `R/lnk_config.R` (the setting's allowed values, checked at load), `tests/testthat/test-lnk_config.R`, `inst/extdata/configs/dictionary_parameters_fresh.csv` (its `cluster_*` rows cite the connect call), `inst/extdata/configs/README.md` (rendered from the dictionaries), `data-raw/pretest_inputs.csv` (fresh's reach at the new pin), `tests/testthat/test-lnk_pipeline_classify.R`, `tests/testthat/test-lnk_pipeline_connect.R`, `tests/testthat/test-lnk_habitat_gate.R`, `tests/testthat/test-lnk_preflight_fresh.R`, `inst/extdata/configs/bcfishpass/config.yaml`, `inst/extdata/configs/default/config.yaml`, `RUNBOOK.md`, a new `data-raw/logs/known_habitat_573/`.
  - **Gate (for the move's own plan):** the pin (0.60.0 once link's working tables are shown to hold no duplicate key, else 0.59.0); each bundle's `range_mode` (`"contain"` when absent, so no bundle moves unasked); which bundles pass known spawning to connect (`bcfishpass` for parity; `default` is the owner's call, since it moves output). `.frs_run_connectivity` leaves `.lnk_fresh_required_internal_formals()`. The range rule reaches the gate through `.lnk_habitat_gate_overlay(cfg, loaded)`, so no caller of `lnk_habitat_gate()` changes.
  - Measurements the issues ask for: BABL sockeye known spawning recovered under each `range_mode` (#573); MORR ST rearing against bcfishpass (#132), measured first as it stands today, since #132's April figure predates the `rear_stream_in_waterbody` fix that `research/dimensions_audit.md` names for a MORR ST under-credit.

**Move 35, `#9003`: the publish test's flake, and `research/species_presence.md` under the limit** (2 issues). Model `sonnet` (a small fix with tests in place, and a research-file consolidation). Lane J. Waits on nothing.

- **Batch 45. The publish test's flake:** #575.
  - **Why here:** cheap; a red publish test should mean the refusal broke, not the stub.
  - **Touches:** `tests/testthat/test-lnk_publish.R`, `tests/testthat/fixtures/publish_488/aws` (the stub S3, a Python script `stub_aws()` copies into place).
  - **Gate:** none. A cause found in the publish driver itself is a defect, said so before it is fixed.
- **Batch 46. `research/species_presence.md` under the limit:** `#9004`.
  - **Why here:** one research check; before move 29 adds kokanee's story to the file.
  - **Touches:** `research/species_presence.md`, `research/README.md`, `data-raw/wsg_species_presence_map.R` (it cites the file's section "The first review").
  - **Gate:** none.

The `## Order` table's `headless` cell: `—` for batches 43 and 44 (each has a gate), `likely` for 45 and 46.

### Ranked top three

1. **Move 33** (grayling's `default`): ready, small, and the provincial runs should read it (open decision 1).
2. **Move 12** (#480): the file's next move today, unchanged.
3. **Move 34** (known habitat at fresh 0.60.0): the pin move 17 would run at, and the first measure of what known spawning in connect and a range rule recover against bcfishpass (MORR ST rearing, BABL sockeye spawning).

No recurrence promotes anything: #575 flaked once, and no failure an open issue names was seen again.

### The lanes the pass makes

`lanes` over the draft prints five new clashes, each settled by a `waits on`:

- `CLASH 33 12: vignettes (a directory over vignettes/pars-habitat-connectivity.Rmd)`: move 12 waits on move 33 (open decision 1). Batch 19's Touches keeps `vignettes/`: it adds a vignette (#342), so it edits across the directory.

- `CLASH 33 34: inst/extdata/configs/default/config.yaml`: move 34 waits on move 33.
- `CLASH 33 29`, `CLASH 34 29` (`config.yaml`, `RUNBOOK.md`, `tests/testthat/test-lnk_config.R`), `CLASH 35 29` (`research/species_presence.md`): move 29 waits on moves 33, 34 and 35 (open decision 3).

No older batch's Touches line is narrowed. Move 17's new waits are prerequisites, not file clashes (open decision 2). Moves 15 and 25 clash with no new batch.

### Research issue (step 1), filed at step 7

Title: `Consolidate research/species_presence.md`

Body:

> **If we do it:** `research/species_presence.md` states what is known about which species each watershed group holds, and how a record counts toward it, in under 3,000 words, so move 29's kokanee section is added to a current statement. **If we never do:** the research check flags it on every pass, and kokanee's return grows it further.
>
> The research check flags it on `words`: 3,867 prose words against 3,000 (`research_check.sh`, 2026-12-04). Revise each finding in place and delete what a later one superseded; git and the archive READMEs hold the history (`planning.md`, "One topic file, revised in place"). Move 29 (#553) edits this file. Placed in move 35, batch 46, by the 2026-12-04 backlog pass (#579): before move 29.

### Umbrella bodies, filed at step 7

**Title:** `Backlog move 33: Grayling's default thresholds from the evidence`, label `umbrella`

> **If we do it:** `default`'s grayling rearing gradient and spawning width rest on the evidence the knowledge repository gathered, each recorded with what it rests on, before the provincial runs read `default`. **If we never do:** they stay as set to get the work started, and rearing stops at 3.49 % where the grayling catch rate holds to 5.49 %.
>
> Backlog move 33 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 33.
>
> ## Batch 43: Grayling's `default` thresholds from the evidence
>
> **Why here:** one thresholds edit and one measured build, before move 17's provincial runs read `default`. `default_tuned` overrides the whole thresholds file, so the change reaches `default`, `default_minimal` and `default_parent`; `config_hash` moves for those three, and no output token moves.
> **Touches:** `inst/extdata/configs/default/parameters_habitat_thresholds.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `README.md`, `vignettes/pars-habitat-connectivity.Rmd`, a new `data-raw/logs/grayling_default_580/`
> **Decided at the gate:** the owner's yes to the two values; the evidence cited at the knowledge repository's merged commit, not the branch commit the issue names; whether `spawn_mad_min`, converted from the old 4 m width (#307), is reconverted from 3 m or kept as #580's placeholder. Whether to wait on that repository's open read of grayling's FISS workbook records was answered at the 2026-12-04 pass's go. `README.md` and the PARS vignette print GR's values in force. Moves 12 and 17 wait on this move.
>
> | issue | title |
> |---|---|
> | #580 | Grayling: adopt a proposed default from the evidence (rearing gradient 5.49 %, spawning width 3 m) |

**Title:** `Backlog move 34: Known habitat in classify and connect, at fresh 0.60.0`, label `umbrella`

> **If we do it:** link passes the bundle's known habitat to fresh as fresh v0.59.0 now allows, in the overlay's range rule and in the connectivity step, so we learn what the Babine sockeye known spawning and the Morice steelhead rearing against bcfishpass recover, and the provincial runs read the latest fresh. **If we never do:** both keep exact containment and fresh's internal connectivity call, and segments a fraction of a metre off a known range, or known spawning that bcfishpass reads as a rearing trigger, are never credited.
>
> Backlog move 34 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 34.
>
> ## Batch 44: Known habitat in classify and connect, at fresh 0.60.0
>
> **Why here:** one fresh pin and one pre-run gate pay for both, and both hand the bundle's `user_habitat_classification` to fresh. fresh v0.59.0 shipped the overlay's `range_mode` and the exported `frs_habitat_connect(known =)`; v0.60.0, the latest, gives the tables fresh writes a unique key.
> **Touches:** `DESCRIPTION`, `R/lnk_pipeline_classify.R`, `R/lnk_pipeline_connect.R`, `R/lnk_habitat_gate.R`, `R/lnk_preflight_fresh.R`, `R/lnk_config.R`, `tests/testthat/test-lnk_config.R`, `inst/extdata/configs/dictionary_parameters_fresh.csv`, `inst/extdata/configs/README.md`, `data-raw/pretest_inputs.csv`, `tests/testthat/test-lnk_pipeline_classify.R`, `tests/testthat/test-lnk_pipeline_connect.R`, `tests/testthat/test-lnk_habitat_gate.R`, `tests/testthat/test-lnk_preflight_fresh.R`, `inst/extdata/configs/bcfishpass/config.yaml`, `inst/extdata/configs/default/config.yaml`, `RUNBOOK.md`, a new `data-raw/logs/known_habitat_573/`
> **Decided at the gate:** the pin (0.60.0 once link's working tables are shown to hold no duplicate key, else 0.59.0); each bundle's `range_mode`, `"contain"` when absent; which bundles pass known spawning to connect (`bcfishpass` for parity; `default` the owner's call, since it moves output). The range rule reaches the habitat gate through `.lnk_habitat_gate_overlay(cfg, loaded)`, so no caller of `lnk_habitat_gate()` changes. MORR ST rearing is measured first as it stands today. Waits on move 33, which also edits `default`'s `config.yaml`; move 17 waits on this move (v0.60.0 refuses duplicate keys, and the known-spawning choice can move output).
>
> | issue | title |
> |---|---|
> | #573 | Opt the known-habitat overlay and habitat gate into fresh's range rules |
> | #132 | Thread known_habitat through lnk_pipeline_classify once fresh ships it |

(The members table carries each issue's title as GitHub holds it at filing; the two above are shortened here only where the title names another repository's issue, and the build copies the live titles with `gh_issue_get`, in backticks where they name one.)

**Title:** `Backlog move 35: The publish test's flake, and research/species_presence.md under the limit`, label `umbrella`

> **If we do it:** a red publish test means the publish refusal broke, not the stub storage, and `research/species_presence.md` is a current statement under the research check's limits before kokanee's return adds to it. **If we never do:** a comparison run can show one failure that belongs to neither side, and the research file is flagged on every pass.
>
> Backlog move 35 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 35.
>
> ## Batch 45: The publish test's flake
>
> **Why here:** cheap, and a test that guards PUBLISH should fail only when PUBLISH does.
> **Touches:** `tests/testthat/test-lnk_publish.R`, `tests/testthat/fixtures/publish_488/aws`
> **Decided at the gate:** nothing to decide. Run the file in a loop with the stub's log kept and find whether the failing run's first publish reached the stub; a cause in the publish driver is a defect, said so before it is fixed.
>
> | issue | title |
> |---|---|
> | #575 | test-lnk_publish.R: 'refuses to fill a published tiles key' flaked once against the stub S3 |
>
> ## Batch 46: `research/species_presence.md` under the limit
>
> **Why here:** one research check; before move 29 adds kokanee's story to the file, so move 29 waits on this move.
> **Touches:** `research/species_presence.md`, `research/README.md`, `data-raw/wsg_species_presence_map.R`
> **Decided at the gate:** nothing to decide. Revise each finding in place and delete what a later one superseded; `data-raw/wsg_species_presence_map.R` cites the section "The first review", so its citation follows the heading.
>
> | issue | title |
> |---|---|
> | #9004 | Consolidate `research/species_presence.md` |

### What the file gains (step 5)

- A `**Verified:**` block after the 2026-12-03 one: "2026-12-04 against 46 open issues", the read of #580, #577, #575 and #573 (no comments on any), each premise against `origin/main` (b424bbdf, link 0.105.0): the pin is fresh v0.58.0 while fresh v0.59.0 ships what #573 and #132 waited on and v0.60.0 is the latest; `lnk_pipeline_connect()` still reaches `.frs_run_connectivity`; `default`'s GR row still 0.0349 and 4; `default_tuned` overrides the whole thresholds file; the stub S3 inside `tests/testthat/test-lnk_publish.R`; #566 in flight on its own branch; the research check (2 flagged: `species_presence.md` at 3,867 words, the 2026-05-11 parity record on sections); the peer searches in words (`repo:NewGraphEnvironment/knowledge is:open grayling`, `repo:NewGraphEnvironment/fresh is:open known habitat`) · the pass's own issue, #579 · three umbrellas for moves 33 to 35 and one research issue.
- Moves rows: move 33 (`open: start here`, lane E, `—`, `opus`) above move 12's row; moves 34 (`open`, E, `33`, `opus`) and 35 (`open`, J, `—`, `sonnet`) after it. Move 12's `waits on` gains `33`; move 17's gains `33, 34`; move 29's gains `33, 34, 35` (open decisions 1 to 3).
- The tracks line: #566 described as the BULK and MORR tiles trial (in flight), #577 added as the province's tiles PUBLISH (waits on an export carrying `access` and on the operator's word), and #577 added to the issues carrying `track:wedzin-webmap`.
- The "What knowledge waits on, placed" line gains "grayling's proposed `default` (#580) in batch 43".
- `## Order` rows 43 to 46 and batch sections 43 to 46, as the umbrella bodies above say, each opening `- [ ] Carried by move <m>, #<umbrella>` with its `**Touches:**` line.
- Batch 25's prose: it waits on moves 31 and 34 (the pin the builds run at; v0.60.0 refuses duplicate keys and move 34's known-spawning choice can move output), and 32 and 33 (`config_hash`). Batch 38's prose: its wait list gains 33, 34 and 35.
- `## Singles` loses #132's line, and #213's, #203's and #169's lines are reworded as "Decided at the gate" says; the `**Verified:**` block names those blockers' states.
- Batch sections 43 to 46 carry the Touches lines above (the draft holds them as written).

### The placed count

Frozen set: 46 open issues, #579 (this pass) exempt, so 45 to place:

- Umbrellas of open or waiting moves, placed by their rows: 5 (#480, #500, #502, #537, #553).
- Batched: 17. New this pass: 4 (#580; #573 and #132; #575). Already in open batches: 13 (#346, #343, #322, #387, #389, #390, #342, #491, #490, #510, #201, #83, #516).
- On a track: 9 (#377, #410, #411, #418, #487, #466, #540, #566, and #577 new this pass).
- Singles: 14 (#203, #115, #366, #169, #133, #213, #224, #130, #332, #52, #21, #20, #2, #270).
- Closed: 0. Transferred: 0. None was left open in a ticked batch. `backlog_moves.sh unplaced` over the draft, fed the frozen set, prints only #579.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phases

### Phase 1: Set up the build
- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [ ] Read the owner's answers to `## Open decisions` (the issue body's last `### Answered at the plan gate` subsection), record them under "Decided at the gate", move them out of `## Open decisions` (the last one out takes the heading), and apply each to the file text and umbrella bodies above

### Phase 2: Write the pass
- [ ] `/backlog-sweep` step 5: re-list against the frozen set (apply each `GO-CLOSED`, leave each `GO-NEW` for the next pass unless it is one of this pass's own titles), then write `planning/backlog.md` as "What the file gains" says, with stand-in umbrella numbers, and run the coverage check with `SWEEP_ISSUE=579`
- [ ] `/backlog-sweep` step 6: draft the three umbrella bodies to `$GD/umbrella_33.md`, `umbrella_34.md`, `umbrella_35.md` after the go stamp (the research issue body beside them as `$GD/research_9004.md`, outside the count), `UMBRELLAS=3`, then the public scan over the file and every draft, and `public_leak_scan` over the research body too, since the step's loop does not read it; reword anything it flags in words

### Phase 3: File
- [ ] Step 7: file the research issue first (its number replaces `#9004` in move 35's body and batch 46), then the three umbrellas with `--body-file` and label `umbrella`, each members table carrying its members' live titles; write the real numbers into the Moves table, the `## Order` rows and the batch carry lines
- [ ] The tick check on a copy, `lanes` again (the four clashes above, each settled by its `waits on`, and nothing else new), and the model check
- [ ] No closures to comment (none proposed)

### Phase 4: Commit and open the PR
- [ ] Step 8 on this branch, never `main`: `prwaits`/`unwait` for any row waiting on a merged PR, commit `Backlog pass: 3 moves, 4 batches, 0 closures`, drop the scratch under the git dir, push the branch (no answer-ledger write: this repo keeps none)
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #579` outside any code span (no other closures)

## Validation

- [ ] `backlog_moves.sh unplaced` over the written file, fed the frozen set, prints nothing but #579
- [ ] `backlog_moves.sh next` names move 33's umbrella (or move 12's, if the owner keeps it first)
- [ ] The public scan reads clean over the file and every umbrella draft
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the coverage check (every frozen issue placed), the tick check on a copy (every open move ticks cleanly), `lanes` (no clash without a `waits on`), the model check, and the public scan; each prints its own line, and the PR body quotes them.
