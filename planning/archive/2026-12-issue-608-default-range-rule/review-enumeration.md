# Enumeration after round 2 (#608)

Round 2 found defects inside round 1's fixes (a copy of a claim the fix missed; minutes
changed to one source without naming it), so the loop ends on an enumeration, not a quiet
round. Mechanism: one fact (a build time, "alone", "under a metre", a token claim) stated in
several files, each fix reaching some copies.

Set, by construction: every line the branch added under `NEWS.md`, `CLAUDE.md`, `RUNBOOK.md`,
`inst/`, `tests/`, `planning/active/findings.md` and `data-raw/logs/known_habitat_603/`
(README, scripts) that carries a digit or a quantifier (every, each, only, all, alone, none,
no, nothing, identical, equal, exactly): 90 lines listed by
`git diff -U0 98975d2b -- <those paths> | grep '^+' | grep -E '[0-9]|every|each|only|all |alone|none|no |nothing|identical|equal|exactly'`,
less assignments and expectations in code. Each claim was checked against its source:

| claim | where | source | verdict |
|---|---|---|---|
| inherited by five bundles (tuned, parent, minimal, mad, minimal_mad) | CLAUDE.md, NEWS | `vocabulary.txt` range_mode column; `extends:` chain | holds |
| BABL 123.9 / 121.8 min, MORR 4.7 / 4.6 | README, CLAUDE.md, findings | `stamps.csv` (`log` minutes); logs within 0.1 min | holds, source named |
| 5.7 to 6.9 min before kokanee | README, NEWS, CLAUDE.md, findings | `../known_habitat_573/` logs (round 2 checked) | holds |
| the KO step ran 30 min and was cancelled; only active session | README, NEWS, CLAUDE.md, findings | `run_1.log` (TIMEOUT line, samples of the last 10 min, `n_active` 1, fwapg only) | holds as reworded |
| "alone on the database" | run_2.sh | none | removed |
| spawning deltas BABL PK +1.077, SK +1.089; MORR CO +2.471, SK +0.470; accessible and rearing 0 | README, NEWS, CLAUDE.md | `km_main.csv`, `km_branch.csv` | holds |
| equal to #584's `contain_round` arm | README, CLAUDE.md | `../known_habitat_573/km_default_arms.csv` | holds |
| 96.641 / 97.730 of 97.76; 0.03 straddling; 0.89 km segment; 100.467 union, about 2.7 in BABR | README, NEWS, config comment, default README | `babl_sk_*.csv`, #584's overlap arm | holds |
| two BABL segments 0.09 and 0.34 m outside; all moved 0.09 to 0.41 m | README, NEWS | `moved_main_vs_branch.csv` (length less summed overlap) | holds (round 2's 0.36 was low) |
| 28 table-groups, six differ; 15 segment-species, all to spawning, each matched rounded and not exactly | README | `cmp_main_vs_branch.csv`, `moved_main_vs_branch.csv` | holds |
| tokens equal for every bundle with a row | README, CLAUDE.md | `vocabulary.txt` | holds as reworded |
| `cut-full-top-5 acc-v10 grad-seg q-fwapg` on every row; seeds from the 2026-11-03 run at 0.78.2 `acc-v5`; identical seeds | README | `stamps.csv`, `seeds.csv`, run logs (418,179 and 1,536 rows both arms) | holds |
| a child writing `~` goes back to `contain` | RUNBOOK, CLAUDE.md, NEWS, config comment, tests | `R/lnk_config.R:271-273`; `test-lnk_config.R` | holds |
| `default` sets no trigger | RUNBOOK, CLAUDE.md | `test-lnk_config.R` (NULL) | holds |
| NEWS "so BABL fails a run" | NEWS | one attempt | reworded to "failed its build" |

## After round 3

Round 3 found the set above was built by a case-sensitive word filter and left out
`planning/`, so it missed a host disk figure in `task_plan.md` (round 1's fix had reached
only the logs) and "only spawning moves" in NEWS and CLAUDE.md, which the mapping-code
change contradicts. Rebuilt by construction, with no word filter:

- **Host specs, whole diff:** every added line of every file the branch changes, searched
  for a size in GB/TB, `df -h` output or a disk device: the `task_plan.md` figure and round
  3's quote of it, both redacted; nothing else.
- **Claims, every added prose sentence:** all added lines of `NEWS.md`, `CLAUDE.md`,
  `RUNBOOK.md`, `inst/extdata/configs/default/README.md`, `known_habitat_603/README.md` and
  `vocabulary.txt`; every added comment line in `config.yaml`, the four test files and the
  move's scripts; every line this session added to `findings.md` and `progress.md` since the
  park (`228d9cec`): 168 lines, each read against its source. Two more failed and were fixed
  (the README bullet's bold lead and `progress.md`, "only spawning moves"); the rest hold.
  Left out, with reason: `task_plan.md` (the parked plan, reviewed by the Plan review before
  the park; only its checkboxes and decisions moved here) and the `review-*.md` files (the
  reviewers' own records).
