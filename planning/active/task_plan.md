# Task: Backlog sweep 2026-12-23 (#662)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session reads the open issues and parks the report as its plan. The build then writes `planning/backlog.md`, files the umbrella issues, and opens one pull request that closes this issue when it merges.

Sweep: 2 moves, 3 batches, 0 closures, 29/29 placed

## Decided at the gate

- No plan gate in this pane: drafted for the coordinator's plan gate, which passes a sweep plan whose `Sweep:` line counts 0 closures as it passes any clean plan.
- #661 and #660 make move 50. #661 can stop any run on more than one host, so it waits on nothing; #660 is two lines and rides with its release.
- #658 is a move of its own, 51, though it could have been a third batch of move 50: the fix's release should not wait on a research re-read. It may not wait in move 49 either, which waits on a fresh release.
- Move 17 (the provincial runs) gains move 50 in `waits on`: a real dependency, since its runs use more than one host and each host's reload has to follow the fix. No other existing row changes.
- How #661 is fixed (number the rows by `cabd_id`, rather than leave `ogc_fid` out of the digest) is a mechanism: both change the recorded digest once, as any digest free of the arrival order must, and the issue tested the first. The owner's 2026-11-22 answer on #494 set the column layout, which stays; its reason, that recorded digests stay valid, no longer holds (review).
- Models: `sonnet` for both (well specified, tests in place; a documents re-read).

## Open decisions

1. **What move 50 carries, now that PR #663 fixes #661.** Found at the resume, 2026-12-23: PR #663 (`Closes #661`, opened 15:17Z, checks green) does all of batch 65, the first half of the approved move 50. The pass's search for open work covered the other repositories and not this one.
   - (a) Recommended: file one umbrella, move 50, carrying #660 and #658; #661 is listed as closing through PR #663. The reason #658 had a move of its own was that the fix's release should not wait on it, and the fix now has its own pull request.
   - (b) File two umbrellas, move 50 for #660 alone and move 51 for #658; #661 as in (a).
   - (c) File both umbrellas as approved, batch 65 included, and close PR #663 or fold it into move 50.
   - If not answered: nothing is filed, and the branch stops here.

## The report

**Read:** 29 open issues (the frozen set, `findings.md`). Three were placed nowhere: #658, #660 and #661, each read in full with its comments (none). #662 is this pass's own issue, named on the `**Verified:**` line. The other 25 are placed: moves 15, 17, 25, 48 and 49 with their umbrellas and members (#500, #491, #502, #490, #510, #537, #201, #83, #656, #631, #657, #654), the singles (#203, #224, #270, #332, #366), and the tracks line (#377, #410, #411, #418, #466, #487, #540, #577).

**Proposed closures:** none. No open issue is done, superseded or disproved: one pull request has merged since the last pass, that pass's own. The outside waits stand on 2026-12-23: crate's table snapshot contract (move 15), the operator's word (move 17), the owner's read of the dam issue's draft (move 25), a fresh release with the three exports (move 49), fwapg's decision on the default downstream walk (#366), fresh's move giving `id_segment` its identity at assignment (#203).

**Premises against `origin/main` (750690a8, link 0.114.1):**

- #661 holds: four requests for the snapshot script's own URL at one moment returned the same 2,593 dams in two orders; `cabd_load()` numbers them as they arrive and the digest hashes that number.
- #660 holds: the file is tracked and nothing names it. `R CMD build` leaves it out of a build by itself, so only `.gitignore` changes.
- #658 holds, with two more stale statements than it lists: kokanee's presence (three groups in the file, 129 now), and `RUNBOOK.md` §3 pointing at the same closed tolerance issue.

**The moves and their batches:**

| move | batches | state | lane | waits on | model |
|---|---|---|---|---|---|
| 50 | 65: one digest for `cabd.dams` whatever order the API answers in (#661); 66: the built package out of the repository (#660) | open | V | — | sonnet |
| 51 | 67: `research/access_columns.md` re-read against the code (#658) | open | W | — | sonnet |

No batch has a gate; headless `likely` for all three. Touches, done-when and why here are in the append (`findings.md`).

**Ranked top three:** move 50 (a recurrence: the second cause of the same refusal, and the scheduled provincial runs are held until it is released); move 48 (claimed, its plan parked); move 51 (free, short). Move 17 follows move 50.

**Lanes the pass makes:** six new clashes. 17 with 50 on `CLAUDE.md` is `ordered`, since move 17 waits on 50. Five are on `RUNBOOK.md`, all `UNORDERED`: 48 with 50, 48 with 51, 49 with 50, 49 with 51, 50 with 51. Each edits other sections, and none needs another's merged code, so none waits; the second to merge brings main in. No older Touches line is narrowed.

**Research check:** `research/access_columns.md` (age) is #658, placed here. The 2026-05-11 parity record (sections) gets no issue: a dated historical record, left as every pass since move 24 has left it. No research issue is filed.

**Placed count:** 29 frozen; 25 placed before this pass, #658, #660 and #661 batched here, #662 the pass's own. None was left open in a ticked batch.

**Public repo:** the file and the umbrella bodies are scanned before writing.

**The umbrellas, as step 7 files them.** Title `Backlog move 50: One digest for the dams, and a built package out of the repository`:

```markdown
**If we do it:** a pipeline run on more than one host starts again, and a clone of link no longer checks out a 7.4 MB built package. **If we never do:** any run on two or more hosts can stop at the host pre-flight before a group is modelled, whenever the dams API answers two hosts in different orders.

The batches and their order are in `planning/backlog.md`, move 50. Run `/planning-init <this issue>` to plan it: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 50, and places it nowhere in `planning/backlog.md`.

## Batch 65: One digest for `cabd.dams` whatever order the API answers in

**Why here:** it can stop any run on more than one host, the scheduled ones included, so it goes first. It is the second way hosts holding the same dams read as different; the first was #494's column order. Seen again on 2026-12-23: four requests at one moment, the same 2,593 dams, two orders.

**Touches:** `data-raw/snapshot_bcfp_lib.sh`, `tests/testthat/test-snapshot_bcfp_lib.R`, `RUNBOOK.md`, `research/upstream_input_provenance.md`, `CLAUDE.md`

**Decided at the gate:** nothing to decide. The fix is the one #661 tested: number the rebuilt table by `cabd_id`. The recorded digest changes once, at each host's first load with it, so every host of a run loads with the new version, and an export of an earlier build can no longer snapshot that build's dams from the reloaded table. The owner's answers on #494 (fix it in the loader; the column layout) stand; its reason for that layout, that recorded digests stay valid, no longer holds once the arrival order varies. The plan says what a repeated or missing `cabd_id` does.

**Done when:** the same response in two orders gives one digest, the new test fails on the old rebuild, a repeated or missing `cabd_id` does what the plan says, with a test, `RUNBOOK.md`, `CLAUDE.md` and `research/upstream_input_provenance.md` say what numbers the rows, and the suite passes with the database tests run against a local database.

| issue | title |
|---|---|
| #661 | cabd.dams digest differs between hosts holding the same dams when the CABD API's order varies |

## Batch 66: The built package out of the repository

**Why here:** one file and one ignore line, riding with batch 65's release.

**Touches:** `link_0.48.0.tar.gz`, `.gitignore`

**Decided at the gate:** nothing to decide. History is not rewritten, as #660 says; `.Rbuildignore` needs nothing, since `R CMD build` leaves a package's own earlier builds out.

**Done when:** the file is out of the tree, and a package built at the root does not show in `git status`.

| issue | title |
|---|---|
| #660 | A built package, link_0.48.0.tar.gz, is tracked at the repo root |
```

Title `Backlog move 51: research/access_columns.md re-read against the code`:

```markdown
**If we do it:** `research/access_columns.md` says which column answers "is this segment accessible" as the code and the persisted schemas stand. **If we never do:** it keeps telling a reader that `fresh_default` is not settled and that a tolerance in fresh is coming, and every backlog pass flags it.

The batch and its order are in `planning/backlog.md`, move 51. Run `/planning-init <this issue>` to plan it: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 51, and places it nowhere in `planning/backlog.md`.

## Batch 67: `research/access_columns.md` re-read against the code

**Why here:** one research file, kept apart from move 50 so that its release does not wait on a re-read. No code moves.

**Touches:** `research/access_columns.md`, `research/README.md`, `RUNBOOK.md`

**Decided at the gate:** nothing to decide: the file says what the code does.

**Done when:** the four stale statements `planning/backlog.md` lists under batch 67 are each corrected, `RUNBOOK.md` §3 no longer points at the closed tolerance issue as a fix that could come, and the research check reads the file `OK`.

| issue | title |
|---|---|
| #658 | Re-verify `research/access_columns.md` |
```

## Phase 1: write the pass, file the umbrellas, open the PR

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [ ] `/backlog-sweep` step 5: merge `origin/main` first (move 48 may have merged and ticked its row), re-list against the frozen set, and read fresh's releases again (where the three exports are out, write move 49 `open`, correct the `**Verified:**` clause, and drop "(waiting)" from #657's title and its "**Waiting** on" sentence). Where move 48 has merged, correct the clause saying it is claimed and put #656 and #631 under `## Closed and transferred`. Then the append from `findings.md`: the `**Verified:**` block, the two Moves rows, move 17's `waits on`, the three `## Order` rows, the sentence in batch 25, the three batch sections before `## Singles`; then the coverage check with `SWEEP_ISSUE=662`
- [ ] Step 6 (`UMBRELLAS=2`, the scan)
- [ ] Step 7: file the two umbrellas (titles and bodies above), write their numbers into the Moves rows, the `## Order` rows and the carry lines, run the tick check, `lanes` and the model check; no closures to comment
- [ ] Also in step 7, edit two issue bodies (review). #502: "Waiting on the operator's word for the runs, and on nothing else: every move named below had merged by 2026-12-22." becomes "Waiting on the operator's word for the runs, and on move 50; every other move named below had merged by 2026-12-22.", and its batch 25 paragraph gains at its end "The 2026-12-23 pass (#662) adds move 50 (#661, the dams numbered by `cabd_id`: without it a run on more than one host can stop at the host pre-flight)." #510: its third box ends "so its `cabd.dams` is in the one column layout and numbered by `cabd_id`; only after the release that carries #661"
- [ ] Step 8 on this branch, never the default branch
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #662` outside any code span

## Validation

- [ ] Tests pass (no code changes; the tick check and coverage check stand in)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Proof: step 5's coverage check reads every frozen issue placed; step 7's tick check ticks every open move on a copy; `lanes` prints `RUNBOOK.md` clashes and the ordered `CLAUDE.md` clash of moves 17 and 50, nothing else; step 6's scan reads clean. Coverage, ticks and lanes were run on the draft in this session with stand-in umbrella numbers, and read so.
