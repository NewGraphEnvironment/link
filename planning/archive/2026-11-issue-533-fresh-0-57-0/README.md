## Outcome

Backlog move 21 (#533, batch 29, #511) lands as 0.96.0. link pins fresh v0.57.0 (floor and `Remotes:`). Every YAML read in `R/` goes through `.lnk_yaml_read()`, which reads the file as UTF-8 whatever the locale. Under `LC_CTYPE=C`, `yaml::read_yaml()` had read the bundles' rules as NULL and five of their seven manifests as truncated lists. Six bundles failed to load, and `default_rearbreaks` loaded with no species and no error. `.lnk_discharge_join()` keeps its own `ADD COLUMN`, now documented for its per-group reset rather than fresh's old `text` typing (#511's body corrected). The owner answered the plan gate's one question: no output token moves for reservoirs in `lake_rearing`.

Two things were learned beyond the plan:
- The gate map had refused every range spanning 0.93.0 since #341 deleted four files with their `none` rows. The rows were restored, and the pick passes.
- `/code-check branch` ran nine rounds. Rounds 2 to 8 each found a gap inside the previous fix to the test's `R/` YAML-reader scan, every one the same mechanism: a population taken from a list, not from what R loads and parses. The gaps were files outside `.R`, quoted names, both OS directories, escapes, long strings, argument names and symbols. Round 6 found the code-string half still short, and its response cut that half back to a stated exclusion. The loop ended on an enumeration of every parser token type and 27 string positions (`review-enumeration.md`, `review-enumeration-positions.R`).

## Measurement

- **Pin before and after** (NARC and CHWK under `default`, NARC under `bcfishpass`; fresh v0.56.0 against v0.57.0, each in a scratch library alone):
  - Every persisted table's digest outside `lake_rearing` is identical (36 table-group digests), and so are the tokens and the habitat gate's counts.
  - 132 `lake_rearing` rows go FALSE to TRUE on 5 reservoirs: CHWK BT 31 / CO 35 / RB 31 segments, NARC BT 17 / CO 1 / RB 17.
  - Lake hectares: NARC BT and RB +235.65, CHWK BT and RB +57.01.
  - So the owner's "no token moves" holds.
  - Not measured: SK, whose 200 ha floor only OKAN's 231 ha reservoir reaches.
  - CH gains nothing on NARC's 235.6 ha reservoir because it has no access there.
- **Tests per test, branch on 0.57.0 against `origin/main` on 0.56.0:** 1,613 against 1,608 blocks, 0 failed on either. The differences are the new locale tests, and 7 tests that skip on main only because an `R CMD INSTALL` library has no `RemoteSha`.
- **Rules files:** all 28 in the repo load under fresh 0.57.0's stricter validation. Every SK and KO connected-spawning anchor declares `lake_ha_min: 200`, so fresh#251 moves nothing.
- **The plan's first group choice:** NARC was chosen for SK's floor, but SK is absent there. Kept for CH's 100 ha floor and the province's largest reservoir on a stream line (235.6 ha).

## Evidence

`data-raw/logs/fresh_pin_511/` (its README); the gate's pick in `pick_20261129_*/` here; review rounds `review-round*.md`, `review-verdict.md`, `review-enumeration*`.

## Owed

- fresh 0.57.0 at the tag into each host's shared library (m1, any worker, and this Mac, whose copy is main's `a6ef2e89`; `--auto-install` for cloud hosts) and a re-prep, since `load_all()` refuses 0.56.0 at the new floor.
- The full pre-run gate at move 17's launch (`R/`, `DESCRIPTION`'s pin moved).
- The next provincial run (move 17) re-models at fresh 0.57.0: `lake_rearing` and lake hectares rise in groups with reservoirs.

Closed by: the pull request for branch 533-backlog-move-21-fresh-0-57-0
