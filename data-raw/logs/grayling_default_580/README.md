# grayling_default_580: `default`'s grayling and chinook values from knowledge's register (link#583)

Backlog move 33 (#583): `default`'s GR `rear_gradient_max` 0.0349 → 0.0549 and
`spawn_channel_width_min` 4 → 3 (#580), GR `spawn_mad_min` 0.2 kept, CH `rear_mad_min`
0.28 → 0.5 (#588), all from NewGraphEnvironment/knowledge@cd0208c4 `inst/method/baselines.csv`,
on the owner's answers at the plan gate (2026-12-06).

## The config change

- `thresholds_knowledge_fill.log`: `data-raw/thresholds_knowledge_fill.R` re-run onto the new
  `default` file; `default_tuned` moved only GR `spawn_channel_width_min` 4 → 3.
- `config_check.R` → `config_before.csv` (a `git worktree` of origin/main `ea11aec8`) and
  `config_after.csv` (the branch): `lnk_config_verify()` clean for all eight bundles, output tokens
  unchanged, `config_hash` moved for `default`, `default_mad`, `default_minimal`, `default_parent`
  and `default_tuned` only.
- `rules_check.R` → `rules_check.log`: `default`, `default_tuned` and the top-level sample rebuild
  to the committed rules bodies.

## The measured build

One base on m4 (local docker fwapg, fresh 0.58.0 @ `6b13be42`, link 0.106.0 on this branch;
`stamp_build.txt`, `stamp_score.txt`): `default` over the closure of PARS and TESR's Yukon
groups (TESR, GLAR, SWIR, JENR, UJER) plus one level of the line rule (`closure.txt`,
`line_added.txt`), into `score583_default` (50.7 min), then three variant passes, 61.4 min in all (`build_583.log`,
`variant_timing.csv`). Four
bundles classified on its segmentation (`data-raw/habitat_score/variants_583.csv`): `default`
(the branch), `default_before` (this directory's bundle: the branch's `default` with main's
thresholds file, sha256 `29afa9c2`), `default_mad` (shipped), and `default_mad_before` (this
directory's bundle: `default_mad` with main's thresholds; `build_583_madb.log`, a
`--step=variants` pass whose base re-classify matched the base digest). PARS is the vignette's and README's group; the cheapest groups holding GR and CH outside the Peace
(SWIR's closure 2.8 min, CAMB 3.0, from the 0.78.2 provincial run's minutes) hold few records, so
TESR's closure (11.5 min) was taken for its grayling and chinook records (the move's archived
`findings.md`). The 12 `BLOCKED` lines in the build log are warn-mode downstream checks of closure and line-rule
groups while the base is modelled; the focal
groups re-settled in error mode (`base_recompute.csv`).

- `km.sql` → `km.csv`: spawning and rearing km per focal group and species under the four
  bundles. Under `cw` only GR moves; under `mad` GR and CH rearing move, GR spawning does not.
  PARS reproduces #480's build (`cw` GR rearing 1,481.84 km against 1,482; `mad` 1,588.12 against
  1,588 before and 1,828.18 against `default_tuned`'s 1,828 after).
- `trace.sql` → `trace.csv` (per model, species, flag and class), `trace_wsg.csv` (per group),
  `trace_other.csv` (every segment outside its band): each changed flag classed by the cell that
  should move it (GR rearing gradient in (0.0349, 0.0549]; GR spawning width in [3, 4) on `cw`; CH
  rearing `mad_m3s` in [0.28, 0.5) on `mad`). Every "other" GR stream segment (edges 1000, 1100,
  2000, 2300) passes the rearing size and gradient tests at both values; the GR lake lines (edges
  1200, 1450) rear through the lake rule, which reads neither; every "other" CH segment has flow
  below both minima and lies in a wetland polygon (`ch_other_waterbody.sql` →
  `ch_other_waterbody.csv`, placed back on FWA by line and measure after the schemas were
  dropped). None is decided by a moved cell, so each moved through the connectivity steps.
- Score: `habitat_variants_score.R --base=default` (`score_583.log`): `summary.csv`, `totals.csv`,
  `model_*.csv`, `habitat_change.csv`. Each variant is compared with the base (`default` on this
  branch), so `default_before`'s `removed` band is what the move adds under `cw`. Every role is
  in sample.

Read in `research/habitat_baselines.md`. The `score583_*` and `working_score583_*` schemas were dropped after this
directory was committed. `NOTICE` lines and blank lines are stripped from the copied logs.
