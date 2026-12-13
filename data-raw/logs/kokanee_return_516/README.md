# Kokanee back in `default`: two-state builds (link#553, #516, #590)

**Question.** Does bringing kokanee (KO) back, on the presence column #516
decided, and adding chinook in KUSR (#590), move anything but those species and
the segments KO's breaks cut?

**Method.** `build.sh` built three groups under `default` on m4's local fwapg on
2026-12-13, 04:19 to 04:57 UTC, one at a time, from two `git worktree`s into
scratch schemas (dropped after this comparison):

| state | code | schema | tokens |
|---|---|---|---|
| main | `origin/main` `5532336b` (0.108.1) | `zz553_main` | `cut-full-top-5 acc-v9 grad-seg q-fwapg` |
| ship | this branch `ffc49ec4` | `zz553_ship` | `cut-full-top-5 acc-v10 grad-seg q-fwapg` |

- **BRID:** newly KO-present on a record above a barrier with a lake above it;
  KO's 0.15 access gradient is the only one there.
- **KUSR:** chinook added (#590); KO stays absent.
- **KOTL:** KO already marked (a 2026 test value), so the unpause alone; KO's
  gradient is the only one at 0.15 there too.

Single-group builds with `LNK_GUARD_DOWNSTREAM=warn`, so downstream groups'
barriers are absent in both states alike. R from a library holding fresh 0.60.1
alone. `compare.R` writes `km.csv`, `same_seg.csv` (columns that differ on
segments identical in both states, by line, start and length to the mm) and
`lifts.csv`; `same_seg_lines.R` → `same_seg_lines.txt` traces KOTL's non-KO
differences. `build.log` is the run.

## Numbers

| group | segments main / ship | species | accessible km, code 1 + 2 (of it code 2) | spawning / rearing km | KO lifts main / ship |
|---|---|---|---|---|---|
| BRID | 7,589 / 7,688 | KO | 546.2 (93.2) | 6.8 / 26.0 | 0 / 15 |
| KUSR | 21,558 / 21,558 | CH | 1,337.8 (0) | 312.0 / 670.3 | 0 / 0 |
| KOTL | 38,636 / 39,409 | KO | 1,997.9 (504.7) | 166.4 / 568.6 | 55 / 55 |

- **On segments identical in both states, nothing moves but KO in BRID and CH in
  KUSR** (`same_seg.csv`: every other species' access, spawning and rearing
  equal).
- **KUSR keeps its segments:** CH's 0.15 gradient sits where grayling's already
  cut. Its CH code 2 is 0 km: KUSR's one chinook record is from 1989, before
  CH's 1990 floor.
- **KOTL's KO lifts are the same 55 in both states:** a paused species' lifts are
  still built (RUNBOOK §7, "Pausing a species").
- **In KOTL, BT and WCT rearing move on a few identical segments:** BT loses
  rearing on 13 (5.0 km), WCT gains on 3 and loses on 1 (1.4 km). Each sits on a
  line whose segments KO's new cuts split, or joins such a line (three directly,
  one through a line that itself moved; `same_seg_lines.txt`): the split pieces
  take their own gradients, and the rearing clusters along those lines follow.
  BT rearing in KOTL moves from 2,166.7 to 2,161.6 km, BT spawning from 1,027.0
  to 1,029.1 km, and BT accessible km not at all.
- **KOTL took 24.6 min on the branch against 4.8 on main** (one build each, by its `log` row; `build.log` rounds the first to 24.7).
  The cause was not measured.
