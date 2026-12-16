# /code-check branch, round 3 — #608 (base 98975d2b)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, with table rows and evidence blocks skipped. None of the `## Rules that stand alone`, Security or Spreadsheets headings were read (about 25).
- code-check-shell.md: read "`mktemp` template needs enough X's, and a failed `mktemp` leaves an empty var", "A failed `cd` lets every later command run in the directory you were already in", "`a && b || c` runs `c` when any step before the `||` fails" and "`grep -c` prints the count AND exits 1 when it is zero". About 75 headings not read.
- code-check-r.md: read "A `data-raw/` script must load the source tree, not the installed package", "An `information_schema` lookup by the literal table name misses what Postgres resolves" and "Rscript reads a script as it runs, so never edit a script while a run of it is in flight". About 135 headings not read.
- code-check-spatial.md: no heading applies (there is no spatial code in the diff), so none were read.

## The mechanism behind rounds 1 and 2

Every earlier defect is a sentence written from a source other than the committed artifact it describes: a predecessor directory's header (the citation of `schema_groups.csv`), an intended reading ("the sampler starts at 90 min", "alone"), a remembered or rounded figure ("4.7 each", "under a metre"), or a structural guess ("five children"). Each fix then repaired the copy that review had pointed at.

`review-enumeration.md` names the second half of this ("each fix reaching some copies"). Its set, however, is defined by surface features, not by "every added sentence that asserts a fact":

- **By path.** The set leaves out `planning/active/task_plan.md`, `progress.md`, `review-*.md` and `known_habitat_603/vocabulary.txt`. All of these are committed to a public repo, and the `planning/` files are archived with the PR.
- **By a case-sensitive digit/quantifier regex.** The regex misses capitalised quantifiers (`No`, `Only`, `Every`) and `any`, `both`, `never`. It also misses a comment that states what code computes without using a number.

Both gaps hide real defects, listed below.

## Findings

- **[severity: security]** planning/active/task_plan.md:32 says "check `df -h` first" followed by a free-space figure (redacted after this round).
  - This is the measuring host's free disk space, the host spec that round 1 found and removed from `run_1.log` and `run_2.log`.
  - The fix reached the logs only. This copy, added by the branch's baseline commit, is still there.
  - It sits in a public repo's `planning/`, which `/planning-archive` moves into `planning/archive/`. The enumeration cannot see it, because its path set leaves `task_plan.md` out.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (enumerate every copy of a removed fact, not only the place that was fixed).

- **[severity: fragile]** data-raw/logs/known_habitat_603/moved.R:3-5 says the script reports "how much of it lies inside a known range ... (the union of the ranges with that life stage on its line)". The code does not compute a union.
  - It **sums** the overlap with every matching row (`coalesce(sum(greatest(0, least(...) - greatest(...))), 0)`, written out as `known_overlap_m_summed`). There is no `DISTINCT` and no union.
  - Overlapping rows are common in `default`'s `user_habitat_classification`: 3,292 of 8,073 (line, species, stage) keys hold overlapping ranges. On those keys the sum exceeds the union, so "length minus overlap" can go negative.
  - The published "0.09 to 0.41 m" (NEWS.md:4) and "0.09 and 0.34 m" (README.md) still hold. I recomputed each of the 15 moved rows against the single range that contains it under rounding, and got the same values: 0.088 to 0.405 m.
  - The header still states a property the code does not have. The enumeration's regex skips it because the line has no digit or quantifier.
  - **Rule:** code-check.md "A guard that fails toward pass" ("A comment stating a property is an unexecuted claim … execute it over the population it quantifies over").

- **[severity: fragile]** NEWS.md:5 ("only spawning moves, on the segments the rule adds") and CLAUDE.md:22 ("only spawning moves, on the segments matching a known range …") both omit the mapping codes.
  - `streams_mapping_code` also differs between the arms: MORR 12 rows and BABL 2 rows (`cmp_main_vs_branch.csv`). The habitat token moves from `REAR`/`ACCESS` to `SPAWN`.
  - `README.md:26-31` says this. The user-facing NEWS line and the CLAUDE.md status, which are the summaries a reader acts on, do not.
  - The enumeration's row for this claim checks it against `km_main.csv` and `km_branch.csv` only, and those files cannot show a mapping-code change. Its "28 table-groups, six differ" row lists README alone as where the claim appears.
  - **Rule:** code-check.md "A proxy is not the property" (the km CSVs stand in for "what moves").

### Claim-bearing added lines the enumeration misses

The enumeration has no verdict for any of these. Each was checked here:

| line | claim | verdict |
|---|---|---|
| planning/active/task_plan.md:32 | "(30 GB free on 2026-12-15)" | host spec; see finding 1 |
| data-raw/logs/known_habitat_603/moved.R:3-5 | the overlap is "the union of the ranges" | does not hold (the code sums); see finding 2 |
| NEWS.md:5 | "only spawning moves" | incomplete; see finding 3 (the table lists the claim under README and CLAUDE.md only, for km) |
| NEWS.md:6 | "No token moves; `config_hash` moves for the `default` family" | holds (`vocabulary.txt`; `stamps.csv` hashes `6dc31` against `cadf4`); missed because the regex is case-sensitive |
| known_habitat_603/vocabulary.txt:3 | "The tokens are equal at both; only range_mode moves." | holds |
| planning/active/progress.md:83 | "removing the key fails 8 assertions" | holds: 5 assertions in `test-lnk_config.R` (one in each of two single tests, three in the loop), plus one each in the gate, classify and connect tests |
| planning/active/progress.md:85 | "Full suite 0 failed, 8,164 passed" | not verified (the suite was not run, as instructed) |
| known_habitat_603/README.md (opening paragraph) | "one group at a time, from two clean worktrees" | holds (`run_1.log` and `run_2.log` run groups in sequence; `link_dirty` is `f` on every `stamps.csv` row) |

### Defects inside round 2's fixes

None found.

- The minutes are now attributed to `stamps.csv`, with the logs within 0.1 min. This holds: the logs show 123.9, 121.9, 4.7 and 4.7.
- The MORR order is now main 4.7, branch 4.6. This holds.
- "a few decimetres … (0.09 to 0.41 m)" was recomputed and holds.
- The `run_2.sh` header no longer says "alone".
- The token wording ("every bundle with a vocabulary row") matches `vocabulary.txt`.

### Checked and holding

These hold, beyond rounds 1 and 2:

- The 0.09 to 0.41 m range, per moved segment, against `default`'s `user_habitat_classification.csv`.
- The 5.7 to 6.9 min BABL `default` builds in `../known_habitat_573/*.log`.
- `task_plan.md`'s #584 `overlap` arm figures (BABL SK +1.98, PK +1.97, CH/CO/ST +0.89; MORR CO +3.07, SK +1.59, PK +0.62), against `km_default_arms.csv`.
- "about 2.7 km in BABR", against `../known_habitat_573/babl_sk_outside_babl.txt`.
- The `seed.R` header's barriers_seed.R refusal (`data-raw/barriers_seed.R:153-156`). `compare.R` is byte-identical to #584's copy.
- `run_1.log`'s last 15 lines.

index, diff and changed files read from file
