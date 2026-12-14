# Task: Backlog sweep 2026-12-13 (#612)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. This plan is the sweep's report; the owner's yes to it is the go.

Sweep: 1 moves, 1 batches, 0 closures, 34/34 placed

This plan, its decisions and the report below, is the one the owner read (2026-12-13). Moves 29 and 39 merged after the go and before the
build, so where it calls either open, parked or in flight, or quotes a draft edit, `planning/backlog.md` as
written and the last bullet of the decisions supersede it.

## Decided at the gate

No plan gate in this pane: the session was dispatched by the coordinator (`dispatch:link_sweep-612`), so the
coordinator puts this report to the owner, and the owner's yes is the go. Each decision below is a mechanism the
sweep decides and names; the one ordering only the owner can set (move 17 behind move 40) was put to the owner and is answered below.

- #611 joins a new move 40, not move 39, though its files match move 39's: its body names move 39 as where it was
  found, and an issue from a move joins another one, so a pass run before move 39 merges cannot fold it back and
  have move 39's merge tick it undone.
- #611's own two options (a misc branch in the union, or the file out of the bundles) are move 40's plan gate,
  not this sweep's: the sweep places the issue and decides nothing in it.
- Move 40 waits on moves 29, 37, 38 and 39, the four moves open at the read that it clashes with (`lanes` on the draft:
  `findings.md`, "Lanes"). The open moves keep their places, as the sweep's default has it.
- Move 25 (dams and barrier ingredients, waiting on the owner) waits on move 40: both edit
  `R/lnk_barriers_unify.R`, and a move behind an owner's read would otherwise hold move 40 indefinitely.
- No move open at the read fits #611: move 39 is the move it came from, move 25 waits on the owner, and moves 29, 37 and 38
  change presence, a bundle and a range rule. So the pass adds a move.
- #611 is the misc-branch issue move 39's parked plan says it files (its Phase 4). At the read the plan was to
  comment that on #609; move 39's build filed #611 itself, so the comment is dropped (last bullet below).
- Lane L (move 39's), model `opus`: multi-file code with a real design choice (the rubric's default clause).
- The research check flags one file, `research/provincial_parity_2026_05_11.md` (sections). Four earlier passes
  left it as a historical record move 24 left as it is; this pass does the same and proposes no issue.
- No closures: no open issue's premise was disproved, superseded or left with no consequence by this read.
- Move 17's provincial runs wait on move 40 (#611's choice) as well as on move 39: **(a)**, answered by the owner at
  the plan gate on #612 (2026-12-13). Move 17's `waits on` gains 40, and through it moves 29, 37 and 38.
- Since the park (resumed 2026-12-13), moves 29 (PR 613) and 39 (PR 614) merged: #516, #553, #590, #604, #605 and
  #609 closed. They are `GO-CLOSED` at step 5. Move 39 filed #611 itself during its build (its Phase 4), so #611 is that
  issue and nothing was filed twice; Phase 3's comment on #609 (now closed) is not needed. Move 40 keeps 29 and 39 in `waits on` (ticked,
  so they hold nothing) and the Verified block says move 39 has merged rather than "parked".

## The report

### Proposed closures

None.

### Moves and batches

**Move 40** (new), umbrella to be filed: batch 54, the misc crossings in the union, or out of the bundles (#611).
Lane L, waits on 29, 37, 38, 39, model `opus` (multi-file code with a real design choice). Gate: #611's option 1
(a misc crossing source: a branch in `.lnk_crossings_union()`, an id range clear of the CABD placeholders'
`1200000001` to `1200000005`, the source added to the barrier rules, `default`'s rule scopes, the
`anthropogenic_unified` view and the cut spec, its own proof on the 14 groups and a parity read) or option 2 (the
file out of the four bundles that declare it, `NOTICE.md` and the gate's map), read beside an open upstream
bcfishpass issue that the file's ten natural obstructions are counted there as road crossings and belong in a
natural-barrier table. Headless: `—` (it has a gate).
Why here: one decision on a file every bundle declares and no output reads, after move 39 stops the load
staging it. The full batch section, Order row and Moves row are in `findings.md`, "Draft edits".

Two existing rows change: move 25's `waits on` gains 40, and move 17's gains 40 if the open decision says (a)
(under (b), move 40's gains 17 instead). No other move or batch changes.

### Ranked top three

1. Move 39 (#609): parked, `sonnet`, no gate; it opens move 40 and is one of move 17's last waits.
2. Move 29 (#553): in flight; moves 37, 38 and 40 wait on it.
3. Move 38 (#608): `default`'s range rule moves `config_hash` for the `default` family, so it lands before
   move 17's provincial runs.

No recurrence applies: no open issue names a failure that has happened again since it was filed.

### Lanes the pass makes

`LANES-NEW: CLASH` pairs (files in `findings.md`, "Lanes"): 29, 37, 38 and 39 with 40, each answered by move 40
waiting (the open move keeps its place); 25 and 40, answered by move 25 waiting (it waits on the owner); 17 and 40
(`CLAUDE.md`), answered by the open decision. No lane letter changes. No older Touches line needed narrowing.

### Research issues

None (above).

### Umbrella for move 40, as step 7 files it

Title: `Backlog move 40: The misc crossings in the union, or out of the bundles`

Body:

> **If we do it:** the misc crossings in `overrides/user_crossings_misc.csv` either reach the model as crossings
> or barriers, or leave the bundles, so no bundle declares a file that changes nothing. **If we never do:** four
> bundles declare it and four more inherit it, every run loads it, and its rows reach no output while they read
> to a user as part of the model.
>
> This is move 40 of `planning/backlog.md` (#612's pass). Run `/planning-init <this issue>`: its batches are the
> scope, one phase per batch, one PR.
>
> When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece
> and files each other piece as its own issue naming move 40, and places it nowhere in `planning/backlog.md`: the
> next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.
>
> ## Batch 54: The misc crossings in the union, or out of the bundles
>
> **Why here:** (batch 54's section text, as in `planning/backlog.md`)
>
> **Touches:** (batch 54's Touches line, as in `planning/backlog.md`)
>
> **Decided at the gate:** nothing yet; the gate is #611's option 1 or option 2.
>
> | issue | title |
> |---|---|
> | #611 | .lnk_crossings_union() has no branch for user_crossings_misc, so its rows reach no output |

The build copies batch 54's prose and Touches line into the body word for word from the file it writes.

### Placed count

Frozen set: 34 open issues (`findings.md`, "Frozen set"). Batched 12 (#491, #490, #510, #201, #83, #516, #590,
#598, #603, #604, #605, and #611 this pass), on a track 9 (#377, #410, #411, #418, #487, #466, #540, #593, #577),
single 5 (#203, #366, #224, #332, #270), move umbrellas 7 (#500, #502, #537, #553, #601, #608, #609), this
sweep's own issue 1 (#612), closed 0, transferred 0. None was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Restore the pass's state

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to
  `$GD/backlog_frozen.txt` every time, replacing whatever file is there; refuse when that section is missing or empty

## Phase 2: Write the pass

- [x] `/backlog-sweep` step 5: re-list against the frozen set, apply each `GO-CLOSED` / `GO-NEW` / `GO-MERGED` as
  the step says, then write `findings.md`'s five "Draft edits" into `planning/backlog.md` (move 17's row per the
  answer to the open decision), and run the coverage check with `SWEEP_ISSUE=612`
- [x] `/backlog-sweep` step 6: draft move 40's umbrella body to `$GD/umbrella_40.md` (batch 54's prose and Touches
  copied from the file), `UMBRELLAS=1`, then the public scan of the file and the body; a body the scan makes you
  rewrite is not the one the owner read, so it goes under `## Open decisions` and stops the build before step 7
- [x] `/code-check` on `planning/backlog.md` and the umbrella body, before anything is filed (its fixes land in both)

## Phase 3: File and check

- [x] Step 7: file move 40's umbrella with the body scanned in Phase 2; write its number in place of `#99999`
  in the Moves row, the Order row and batch 54's carry line; run the tick check, `lanes` and the model check
  (no closures to comment on)
- [x] Edit #502's body (move 17's umbrella) with `planning/active/issue_body_edits.py` (drafted after round 4;
  published 2026-12-14 02:59Z, before round 5 ran, which then found all three consistent with the file): the 2026-12-13 pass adds move 40, and through it moves 37 and 38,
  so move 38 lands before the runs (it said "where it can, and is not a wait"); edit #608's body the same way
  (its "where it can" twice); and #537's (move 25's umbrella), which gains a wait on move 40; found by code-check
  round 3 and the second enumeration
- [x] Not needed: move 39 filed #611 itself as its misc-branch issue and merged before the build (PR 614), so the
  comment on #609 is dropped (see the decisions)
- [x] Step 8 on this branch, never on `main`: `prwaits` / `unwait`, then commit `planning/backlog.md`
  ("Backlog pass: 1 move, 1 batch, 0 closures"); no ledger write (only the skills repository keeps an answer ledger); the report names each
  `GO-NEW` issue left for the next pass and each move a `GO-MERGED` PR opened;
  and it names #615 and #616, filed by move 29's build after step 5's re-list, as left for the next pass

## Phase 4: Review and land

- [x] `/code-check` round 5 over the branch after Phase 3, with the three edited bodies and the filed umbrella,
  then the verdict (the loop has had defects inside fixes, so an enumeration ends it)
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #612` outside any code span (no
  agreed closures to add), and naming #615 and #616 as filed after the re-list and left for the next pass

## Validation

- [x] Tests pass (no code changes: `planning/backlog.md` only)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Proof of the pass: the coverage check prints all 34 frozen issues placed; the tick check ticks every open move
on a copy; `lanes` prints no `CLASH` that a `waits on` does not answer and no `UNKNOWN`; the public scan prints
clean on the file and the umbrella body.
