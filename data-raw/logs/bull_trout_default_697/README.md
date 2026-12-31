# bull_trout_default_697: `default`'s bull trout rearing gradient at 13.49 % (link#712, #697)

`default`'s BT `rear_gradient_max` 0.1049 → 0.1349, on the owner's answer at the plan gate
(2026-12-31 UTC): professional judgement from field experience with bull trout in British
Columbia, with link's held-out check against fish records (`research/habitat_scoring.md`, step 5).
Read in `research/habitat_baselines.md`.

## The config change

- `config_check.R` → `config_before.csv`, `config_after.csv`: all 13 shipped bundles verify clean,
  output tokens equal, `config_hash` moved in the ten that hash `default`'s manifest and in the two frozen bundles whose description changed, the value in
  the six that read its thresholds file.
- `rules_check.R` → `rules_check.log`: `default`, `default_tuned` and the top-level sample rebuild
  to the committed rules bodies.
- `data-raw/thresholds_knowledge_fill.R`, run for `default_tuned` and (with
  `--underpowered=WCT_rear`) for `default_tuned_review`, wrote both committed files byte for byte.

## The measured builds

Two bases on m4 (local docker fwapg, link 0.127.0 at `d5ac3acd`, fresh 0.62.0), run side by side
from one detached worktree; in each, `default` and `default_before` (this directory's bundle:
`default` with the old value) are classified on one segmentation (`variants_697.csv`,
`wsg_roles_697.csv` in `data-raw/habitat_score/`).

- `pars/`: PARS, prefix `score712p_`, 7 groups modelled, 38.7 min.
- `columbia/`: ELKR, BULL, REVL, UARL, CLRH (held out) and KOTL (in sample), prefix `score712c_`,
  14 groups modelled, 81.7 min.
- Each holds `build.log`, `score.log`, the stamps, `built.csv`, `variant_timing.csv`,
  `base_recompute.csv` (access unchanged in every focal group) and the score's tables. The
  `BLOCKED` lines in the build logs are warn-mode downstream checks while a base is modelled; the
  focal groups settled in error mode.
- `km.R` → `km.csv`: only BT rearing moves, +825.1 km over the seven groups (10,593.6 to
  11,418.7, +7.8 %).
- `trace.sql` → `trace.csv`, `trace_other.csv`: every changed flag. All are BT rearing gains:
  640.4 km with a gradient in (0.1049, 0.1349], 184.4 km under it that the change joins to
  spawning, and 0.3 km on a lake, reservoir or wetland line. None is lost, none unclassed.
- Scored against `default`, so `default_before`'s `removed` band is what the move adds.
  `model_verdict.csv`, held out, all stages: 491.8 km, 38 locations found; 80.2 expected at the
  core's pooled rate (0.47), 36.8 at its rate in streams of the same order (1.03). 25 of the 38
  are in UARL (`model_bands.csv`). In sample: PARS 8 found, 15.0 and 5.9 expected; KOTL 4 found,
  14.3 and 6.9 expected, too few to read by order.

## The vignette's `default` side

- `pars_480/`: `default_bt1349` (`default` as at `3eda2d94` with the new value) classified on
  #480's PARS base at that commit under fresh 0.58.0, into `score480_default_bt1349`. The
  harness first re-classified `default` there and got #480's digest (`d598f10f`), which is what
  licenses comparing it with #480's `default_tuned`. `inst/vignette-data/pars_tuned.*` read it.
- To run it again: a detached worktree at `3eda2d94`, with `pars_480/` copied in at this same path
  (that commit predates it) and #480's `data-raw/logs/default_tuned_480/base_habitat_digest.csv`
  copied into it, since the harness reads the digest from `--out`; then, with fresh 0.58.0 in the
  library, `Rscript data-raw/habitat_variants_build.R --base=default --step=variants --wsgs=PARS
  --only=default_bt1349 --variants=<pars_480>/variants.csv
  --roles=data-raw/habitat_score/wsg_roles_480.csv --prefix=score480_ --out=<pars_480>`.
- Against the later base: `lnk_rollup_wsg()` gives PARS BT 1,682.66 km of spawning and 2,778.29 of
  rearing on both.

`NOTICE` lines and blank lines are stripped from the copied logs.
