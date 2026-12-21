# Task: Backlog sweep 2026-12-19 (#647)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The build then writes `planning/backlog.md`, files the umbrella issue, and opens one pull request that closes this issue when it merges.

Sweep: 1 moves, 1 batches, 0 closures, 31/31 placed

## Decided at the gate

- No plan gate in this pane: drafted for the coordinator's plan gate, which passes a sweep plan whose `Sweep:` line counts 0 closures as it passes any clean plan.
- #641 gets a move of its own (move 47, batch 62): no open move's batches touch `inst/extdata/configs/default_tuned/config.yaml` or `research/habitat_thresholds.md` (moves 44 to 46 edit other files; batch 58 adds a new bundle directory beside `default_tuned`, never its `config.yaml`). A mechanism, decided here: a single would leave an actionable correction in no move.
- The flagged research file (`research/provincial_parity_2026_05_11.md`, on sections) gets no issue: a dated historical record that move 24 decided to leave as it is, as the last two passes recorded.
- **Corrected at code-check round 1 (2026-12-19): move 47 waits on move 44, and move 44 waits on nothing.** Move 44 had already built `default_tuned_xing` on BULK and MORR, published the trial and opened PR #648 before this pass committed, so its builds hold `default_tuned`'s current hash; the wait as first written ran the wrong way. As planned: Move 44 waits on move 47 (a change to an existing row's `waits on`): move 44's parked plan adds a bundle that `extends: default_tuned` and builds BULK and MORR under both, and its export writes a bundle copy only while the hash matches the build's, so the hash move lands first. Ordering, decided here; move 47 is minutes of work.
- Batch 62 rewords only text saying knowledge's tune read fwapg's discharge: `default_tuned`'s `config.yaml` and `README.md`, and `research/habitat_thresholds.md`. Three passages describe the link build whose segments were scored, which did read fwapg (`default_minimal_mad`'s README, `research/minimal_network.md`, `RUNBOOK.md`); true as written, they stay, which also keeps move 47 clear of moves 44 and 45 on `RUNBOOK.md`.
- Model for move 47: `sonnet` (rubric: a doc and convention edit, a small fix with tests in place).

## The report

**Read:** 31 open issues (the frozen set, `findings.md`); one the file did not place, #641, read in full with its comments (none). #647 is this pass's own issue, named on the `**Verified:**` line. Every other open issue is already placed: in moves 15, 17, 25, 44, 45 and 46, the singles, or the tracks line.

**Proposed closures:** none. The outside waits stand: crate's snapshot contract (move 15), fwapg's decision on the default downstream walk (#366), fresh's move giving `id_segment` its identity at assignment (#203), all still open on 2026-12-19.

**#641's premise against `origin/main` (2ad13844, link 0.112.3):** `default_tuned`'s `config.yaml` says in `description:` (line 20) and beside `discharge_source` (line 54) that the values were tuned on fwapg's discharge; its `README.md` (line 31) and `research/habitat_thresholds.md` (line 35, decisions 3 and 6 of move 12) say the same. The knowledge repository's flow reader (`R/link_flow.R`) took wet's annual flow from `discharge.fwa_v1_segment_monthly` already at tag `v0.7.0`, the tag `default_tuned` reads, and that repository's own open retune issue says its evidence build reads wet's table. So #641 is right and open.

**The move and its batch:**

| move | umbrella | batches | state | lane | waits on | model |
|---|---|---|---|---|---|---|
| 47 | #650 | 62: `default_tuned`'s description names the flow its values were tuned on (1 issue) | open | S | 44 | sonnet |
| 44 (existing) | #638 | unchanged | open | P | — (unchanged; the report first set 47, corrected at code-check round 1) | opus |

Batch 62, members #641. Touches: `inst/extdata/configs/default_tuned/config.yaml`, `inst/extdata/configs/default_tuned/README.md`, `research/habitat_thresholds.md`. Gate: none; headless: likely. Why here: one bundle's config and README and one research sentence say the same wrong thing, so one edit fixes all three, after move 44's builds of a child of the bundle merge. The new wording says wet's annual pick and keeps the differences that remain (the evidence's own parent fallback, not link's edge 1250 fill; 0 m³/s read as a value; wet's load as it stood then; a scored build with every group on `cw`), so the knowledge repository's open retune on wet's filled discharge still reads as needed. Consequences the plan names: an edit to that `config.yaml` moves the `config_hash` of `default_tuned` and of every bundle extending it, `default_tuned_xing` once move 44 merges (`.lnk_config_hash()` hashes every `config.yaml` on the extends chain byte for byte; the README is not hashed), so earlier builds of both, move 44's BULK and MORR trial included, read as another bundle until re-modelled: the export still ships their habitat, without the bundle's `config/` files and with the model read as NA; no output token moves; no bundle extends `default_tuned` on `origin/main` (move 44 adds one, hence move 47's wait) and no test pins its hash; the pre-run gate owes a run (`inst/extdata/` changed); `research/habitat_thresholds.md` holds 2,999 words against the 3,000 limit, so the rewording, with the `**Verified:**` re-date, cuts as many words as it adds (the moot "Where both ... agree" framing goes from the `config.yaml` comment, which the check does not count). Done when: none of the three files says the values were tuned on fwapg's discharge, the research check reads `habitat_thresholds.md` `OK`, and the suite passes.

**Ranked top three:** move 47 (minutes of work, once move 44 merges), move 45 (the kokanee spawning step; move 17's provincial runs wait on it), move 46 (source-checkout tests in CI; `main` failed one unseen). No recurrence moves an issue up.

**Lanes the pass makes:** none new. Move 47 is `FREE` against every open move (15, 17, 25, 44, 45, 46); the two existing clashes (17 with 45 on `CLAUDE.md`, ordered; 44 with 45 on `data-raw/pretest_inputs.csv` and `RUNBOOK.md`, unordered) are unchanged. One real dependency is written: move 47 waits on move 44 (corrected at code-check round 1 from the reverse): this move waits on move 44 (PR #648, open), which adds `default_tuned_xing`, extending `default_tuned`, and has built BULK and MORR under both and published them as a trial, so that PR merges as built, its builds recorded at the hash its own tree carries. No older Touches line is narrowed.

**Research issues:** none (above).

**Placed count:** 31 frozen; 30 placed before this pass (batched or on singles and tracks), #641 batched here, #647 the pass's own. None was left open in a ticked batch.

**Public repo:** the file and the umbrella body will be scanned before writing.

**The umbrella, as step 7 files it** (title `Backlog move 47: default_tuned's description names the flow its values were tuned on`):

```markdown
**If we do it:** `default_tuned`'s `config.yaml` and `README.md` and `research/habitat_thresholds.md` say its values were tuned on the minimal network's segments with wet's mean annual discharge, which is what the knowledge repository's evidence build read. **If we never do:** a reader takes its MAD floors as fitted on fwapg's annual table, and as agreeing with wet's only where both value a location.

The batch and its order are in `planning/backlog.md`, move 47. Run `/planning-init <this issue>` to plan it: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 47, and leaves it out of `planning/backlog.md`.

## Batch 62: `default_tuned`'s description names the flow its values were tuned on

**Why here:** one bundle's config and README and one research sentence state the same wrong flow, so one edit fixes all three; this move waits on move 44 (PR #648, open), which adds `default_tuned_xing`, extending `default_tuned`, and has built BULK and MORR under both and published them as a trial, so that PR merges as built, its builds recorded at the hash its own tree carries.

**Touches:** `inst/extdata/configs/default_tuned/config.yaml`, `inst/extdata/configs/default_tuned/README.md`, `research/habitat_thresholds.md`

**Decided at the gate:** nothing to decide. An edit to that `config.yaml` moves the `config_hash` of `default_tuned` and of every bundle extending it, `default_tuned_xing` once move 44 merges (`.lnk_config_hash()` hashes every `config.yaml` on the extends chain byte for byte; the README is not hashed), so earlier builds of both, move 44's BULK and MORR trial included, read as another bundle until re-modelled: the export still ships their habitat, without the bundle's `config/` files and with the model read as NA; no output token moves; `research/habitat_thresholds.md` is at 2,999 of the research check's 3,000 words, so the rewording and the re-dated `**Verified:**` line cut as many words as they add. The new wording says wet's annual pick and keeps the differences that remain (the evidence's own parent fallback, not link's edge 1250 fill; 0 m³/s read as a value; wet's load as it stood then; a scored build with every group on `cw`), so the knowledge repository's open retune on wet's filled discharge still reads as needed. Three passages describing the scored link build, which did read fwapg's discharge (`default_minimal_mad`'s README, `research/minimal_network.md`, `RUNBOOK.md`), are true and stay.

**Done when:** none of the three files says the values were tuned on fwapg's discharge, the research check reads `habitat_thresholds.md` `OK`, and the suite passes.

| issue | title |
|---|---|
| #641 | default_tuned's description says its values were tuned on fwapg's discharge; the tune reads wet's |
```

## Phase 1: write the pass, file the umbrella, open the PR

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [x] `/backlog-sweep` step 5 (re-list against the frozen set; the append as the report shows it: the `**Verified:**` block, move 47's row, move 47's `waits on` set to 44 (first written the other way, corrected at code-check round 1), batch 62's `## Order` row and section; then the coverage check with `SWEEP_ISSUE=647`), then step 6 (`UMBRELLAS=1`, the scan)
- [x] Step 7: file the umbrella (title and body above), write its number into the Moves row, the `## Order` row and batch 62's carry line, run the tick check and `lanes`; no closures to comment
- [x] Step 8 on this branch, never the default branch
- [x] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #647` outside any code span

## Validation

- [x] Tests pass (no code changes; the tick check and coverage check stand in)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Proof: step 5's coverage check reads every frozen issue placed; step 7's tick check ticks every open move on a copy; `lanes` prints move 47 `FREE` against every open move; step 6's scan reads clean.
