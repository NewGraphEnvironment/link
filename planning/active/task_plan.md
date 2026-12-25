# Task: Backlog sweep 2026-12-25 (#673)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session reads the open issues and parks the report as its plan. The build then writes `planning/backlog.md`, files the umbrella issue, and opens one pull request that closes this issue when it merges.

Sweep: 1 moves, 2 batches, 0 closures, 25/25 placed

## Decided at the gate

- No plan gate in this pane: drafted for the coordinator's plan gate, which passes a sweep plan whose `Sweep:` line counts 0 closures as it passes any clean plan.
- #669 and #668 make one move, 51. #668 is one line in one workflow, too small for a move of its own, and move 51 is the only move that can start.
- #671 gets no batch: PR #672, open with its checks green, fixes it and closes it on merge. It is a line in `## Singles`, as #661 was in the last pass.
- Move 17 (the provincial runs) gains move 51 in `waits on`. #669 leaves "when it lands" open and names both cases; before the runs is the order the owner chose for the Duncan record (#570) and the misc crossings (#612), and it costs nothing, since move 17 also waits on the owner's word for the runs.
- #669's other two questions are settled by its own text: an overlay row with a decided tracker row, and nothing in `observations_link.csv`.
- #203 stays a single, its line corrected: the half it waited on in fresh was released on 2026-12-24.
- Three open batches (23, 25, 34) gain a `Members:` sentence, since the member check reads no prose. No member changes.
- #540, a track member, is built after move 51, for the reason move 17 is: its full and minimal builds must share one `acc` token (review). Its line and its body say so.
- NAZR's tracker row takes the decision `add`, the tracker's own word for a cell marked present (review).
- Model: `sonnet` for move 51 (well specified, tests in place).

## The report

**Read:** 25 open issues (the frozen set, `findings.md`). Three were placed nowhere: #668, #669 and #671, each read in full with its comments (none). #673 is this pass's own issue, named on the `**Verified:**` line. The other 21 are placed: moves 15, 17 and 25 with their umbrellas and members (#500, #491, #502, #490, #510, #537, #201, #83), the singles (#203, #224, #270, #332, #366), and the tracks line (#377, #410, #411, #418, #466, #487, #540, #577).

**Proposed closures:** none. No open issue is done, superseded or disproved.

**Premises against `origin/main` (e1ba81b6, link 0.115.2):**

- #668 holds: the workflow sets no `timeout-minutes`; its last ten runs took 2.4 to 4.8 minutes.
- #669 holds: NAZR's coho cell is unmarked in bcfishpass's copy and in the overlay, and the tracker has no coho row for it. The owner decided the rule and the cell on 2026-12-24; the pull request that writes the rule into the knowledge repository's research is still open.
- #671 holds, and PR #672 fixes it.

**The move and its batches:**

| move | batches | state | lane | waits on | model |
|---|---|---|---|---|---|
| 51 | 67: coho in the Nazko (#669); 68: a timeout on the weekly CSV sync (#668) | open | C | — | sonnet |

Neither batch has a gate; headless `likely` for both. Touches, done-when and why here are in the append (`findings.md`).

**Ranked top three:** move 51 (the only free move; move 17's and #540's builds should carry it); PR #672 (a two-host run is refused without it); #540 (on the publish track, free since 2026-12-24, built after move 51). Move 17 needs the owner's word for the runs. No issue records a failure seen again since it was filed.

**The waits:** move 15 on crate's table snapshot contract, still open (waiting since 2026-11-22); move 17 on the operator's word (since 2026-11-22); move 25 on the owner reading the dam issue's draft and filing it (since 2026-11-29). None is met and none names a count to run. #366 still waits on fwapg's decision about the default downstream walk. Met since the last pass: #540's, its target groups chosen on 2026-12-24, and the fresh half of #203.

**Claimed branches:** no open move is claimed.

**Lanes the pass makes:** one new clash, 17 with 51 on `CLAUDE.md`, `ordered`, since move 17 waits on 51. No older Touches line is narrowed.

**Open pull requests no move owns:** PR #672 only; its two files overlap no move.

**Research check:** one file flagged, the 2026-05-11 parity record (sections), a dated historical record left as every pass since move 24 has left it. No research issue is filed.

**For the owner to know, asking nothing:** fresh is at v0.64.1 and link pins v0.62.0. Since v0.64.0 fresh's habitat and near-river tables carry both route measures and match on them. No open issue asks for that pin; if it is wanted in the provincial builds, it goes in before move 17's runs.

**Placed count:** 25 frozen; 21 placed before this pass, #668 and #669 batched here, #671 a single, #673 the pass's own. None was left open in a ticked batch.

**Public repo:** the file and the umbrella body will be scanned before writing.

**The umbrella, as it will be filed.** Title `Backlog move 51: Coho in the Nazko, and a timeout on the weekly CSV sync`:

```markdown
**If we do it:** `default` models coho in the Nazko (NAZR) by the rule the owner decided for the upper Fraser, in time for the province-wide builds, and a stuck run of the weekly override-CSV sync ends in 20 minutes. **If we never do:** coho stays off the map in the Nazko, or the province-wide builds are made without it and owed again, and a stuck sync holds a runner for six hours.

The batches and their order are in `planning/backlog.md`, move 51. Run `/planning-init <this issue>` to plan it: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 51, and places it nowhere in `planning/backlog.md`.

## Batch 67: Coho in the Nazko

**Why here:** one presence cell and one `acc` row, before move 17's provincial builds so they carry it.

**Touches:** `inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv`, `inst/extdata/configs/default/wsg_species_presence_review.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/vocabulary.csv`, `inst/extdata/configs/default_mad/README.md`, `inst/extdata/configs/default_minimal_mad/README.md`, `inst/extdata/configs/default_tuned_xing/README.md`, `tests/testthat/test-lnk_vocabulary.R`, `tests/testthat/test-lnk_log.R`, `tests/testthat/test-lnk_csv_sync.R`, `research/species_presence.md`, `research/habitat_thresholds.md`, `CLAUDE.md`, a new `data-raw/logs/presence_check_669/`

**Decided at the gate:** nothing to decide. The owner decided the rule and the cell on 2026-12-24. The change is an overlay row and a tracker row with decision `add`; DFO's counts do not go into `observations_link.csv`, as #669 says the overlay row is enough.

**Done when:** NAZR `co` reads `t` in the loaded table of `default` and `default_tuned` and no other species cell moves; a run of the presence check with `--seed-tracker`, `--out=data-raw/logs/presence_check_669` and `--evidence=data-raw/logs/presence_check_402/evidence` (without `--out` it overwrites the dated record in `presence_check_402/`) flags the cell `present_unsupported` and leaves its decided row unchanged; the vocabulary resolves for the seven bundles of the `default` family at the new `acc` token and for `bcfishpass` unchanged; `research/species_presence.md` states the rule, and the research check reads it and `research/habitat_thresholds.md` `OK`. After the release, the merging session gives its version on the knowledge issue #669 names.

**Needs:** fresh at link's `DESCRIPTION` pin and a local fwapg holding `fresh_default`, for the presence check.

| issue | title |
|---|---|
| #669 | Mark coho present in the Nazko (NAZR), by the upper Fraser coho rule |

## Batch 68: A timeout on the weekly CSV sync

**Why here:** one line in one workflow, too small for a move of its own.

**Touches:** `.github/workflows/sync-bcfishpass-csvs.yml`

**Decided at the gate:** nothing to decide.

**Done when:** the job carries `timeout-minutes: 20`. After the merge, the merging session starts a run by hand from the default branch and it ends inside 20 minutes; a red exit for shape or review drift is the sync's own result.

| issue | title |
|---|---|
| #668 | Set a timeout on the weekly override-CSV sync workflow |
```

## Phase 1: write the pass, file the umbrella, open the PR

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [x] `/backlog-sweep` step 5: merge `origin/main` first, then re-list against the frozen set. Where PR #672 has merged by then, #671 goes under `## Closed and transferred` (closed by PR #672 and its release) and not into `## Singles`, and the `**Verified:**` clause on it says so; where fwapg's or crate's issue has closed, correct its clause. Then the append from `findings.md`, each block in its place, and the coverage check with `SWEEP_ISSUE=673`
- [x] Step 6: draft the umbrella body above to `$GD/umbrella_51.md`, `UMBRELLAS=1`, and the scan
- [x] Step 7: file the umbrella, write its number into the Moves row, the two `## Order` rows and the two carry lines, then the tick check, `lanes` and the model check; no closures to comment
- [x] Also in step 7, edit three issue bodies. #502: "Waiting on the operator's word for the runs. Every move named below had merged by 2026-12-22, and" becomes "Waiting on the operator's word for the runs, and on move 51. Every other move named below had merged by 2026-12-22, and"; "so each merges before this move's gate or after its runs." becomes "so each merges before this move's gate or after its runs (both merged on 2026-12-24)."; and its batch 25 paragraph gains at its end "The 2026-12-25 pass (#673) adds move 51 (coho in the Nazko, #669, which moves the `acc` token of `default` and the bundles that extend it), so the builds carry it." #510: its first box reads "(0.62.0 since 2026-12-24, #654)" in place of "(0.61.3 on 2026-12-22, and #654 moves it again)". #540: "it waits on nothing." becomes "it waits on nothing outside link, and is built after move 51 of `planning/backlog.md` (#669), which changes the `acc` token its full and minimal builds must share."
- [x] Step 8 on this branch, never the default branch
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #673` outside any code span

## Validation

- [ ] Tests pass (no code changes; the tick check and coverage check stand in)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Proof: step 5's coverage check reads every frozen issue placed; step 7's tick check ticks every open move on a copy; `lanes` prints the ordered `CLAUDE.md` clash of moves 17 and 51 and nothing else; step 6's scan reads clean. Coverage, ticks and lanes were run on the draft in this session with a stand-in umbrella number, and read so.
