# habitat_score

The inputs for scoring habitat variants against fish observations. Two scripts use these
files:

- `data-raw/habitat_variants_build.R` models every variant on one shared segmentation.
- `data-raw/habitat_variants_score.R` scores the variants against the base.

Everything species-specific is here, and neither script names a species. Both take
`--variants`, `--roles`, `--prefix` and `--out` explicitly; there are no defaults.

## What the harness builds (since #480)

Per-threshold ladders are retired. `default_tuned`'s numbers come from knowledge's
published thresholds table (`data-raw/thresholds_knowledge_fill.R`), so link keeps no
calibration of its own, and both scripts refuse a variants row with a `column` (one
threshold cell stepped out from the base). What they still build and score:

- **Bundle variants** (#480): a shipped bundle classified on the base's segmentation and
  compared with it species by species. `variants_480.csv` with `wsg_roles_480.csv`
  (`default` against `default_tuned`).
- **Model-only variants** (#300): the base with some groups on `mad`. `variants_300.csv`,
  `variants_305.csv` (#300's, filled) and `variants_331_model.csv`, with
  `wsg_roles_300.csv` and `wsg_roles_331.csv`. Their base is `default_tuned` on `cw`, which
  since #480 puts every group on `mad`, so the score stops on them at HEAD: build them from a
  commit before #480, as the ladders below.
- **Structure variants** (#364, #327): a rule change through `dims` or fixed `*_river_*`
  cells. `variants_327.csv` and the structure rows of `variants_364.csv`, with their roles
  files. #364's rows equal the base at HEAD (its rules moved into `default`), so the build
  stops on them: build them from link `b26d406f`, as below.

The ladder inputs (`variants.csv` and `wsg_roles.csv` for #284, `variants_302.csv` and
`wsg_roles_302.csv`, `variants_331.csv`, and the near-river ladder rows of
`variants_364.csv`) are in git history before #480; their outputs stay under
`data-raw/logs/habitat_score_*`, and the rule they were scored by is in
`research/habitat_scoring.md`, "Scoring design". Build one from a commit before #480.

## The variants file

One row per variant. The row with an empty `step_from` is the base. Its `equals_bundle`
names the bundle it is, and both scripts take that bundle as `--base`, stopping when the
two disagree. Until #480 a ladder row changed one cell of the base's
`parameters_habitat_thresholds.csv`; the columns that described a ladder step (`column`,
`value`, `flag`, `obs_stage`) are kept in the file's shape and left empty.

| column | meaning |
|---|---|
| `variant` | name, and the persist schema suffix (`<prefix><variant>`) |
| `species_code` | the species a model-only or structure variant changes (empty for the base and a bundle variant) |
| `column` | empty: a ladder step's threshold column until #480, now refused |
| `value` | empty (a ladder step's value until #480) |
| `flag` | empty (the flag a ladder step moved until #480) |
| `obs_stage` | empty (the stage a ladder step's band counted until #480) |
| `step_from` | the base, for every row but the base itself |
| `equals_bundle` | on the base, the `--base` bundle; on a bundle variant, the shipped bundle it classifies with |
| `model` | optional (#302): `cw` (empty) or `mad`. A `mad` variant's bundle also carries a `parameters_habitat_method.csv` with every WSG holding a role for its species on `mad` |
| `set` | optional (#302): further cells the variant fixes, `col=value;col=value`. `*_mad_*` and, from #364, `*_river_*` cells only |
| `dims` | optional (#364): cells of the variant species' row in the base's `dimensions.csv`, `col=value;col=value`. The bundle carries its own `dimensions.csv` and a `rules.yaml` rebuilt from it, and `built.csv` records the sha of each |

### Structure variants (#364)

A row with an empty `column`, on `cw`, that is not the base changes the rules (`dims`) and/or fixes cells (`set`). It must step from the base, name its species, and leave `value`, `flag`, `obs_stage` and `equals_bundle` empty; no row may step from it, and one that changes nothing stops the build. The score compares it with the base in both flags: `structure_bands.csv` and `structure_bands_pooled.csv` give the `added` and `removed` bands against the habitat both keep, with the locations expected at the core's rate. A flag whose scored groups hold `user_habitat_classification` reaches for the species is skipped and named, since those reaches would sit in the core. Capture and cost are in `summary.csv`, `totals.csv` and `habitat_change.csv`, as for every variant.

The inputs for #364 are the structure rows of `variants_364.csv` and `wsg_roles_364.csv`. They build only on `default` as it stood before #364 changed it (link `b26d406f`); afterwards they equal the base. A variant also gets its own `rules.yaml` when a threshold the builder bakes in moves (`rear_lake_ha_min`, or `rear_gradient_max` on a `gradient` door).

### Model-only variants (#300)

A row with an empty `column` that is not the base changes the habitat model and nothing
else. It must be on `mad`, step from the base, name its species, and leave `value`,
`flag`, `obs_stage`, `equals_bundle` and `set` empty. No row may step from it. Its bundle carries the base's thresholds unchanged and a method
table putting every WSG with a role for its species on `mad`, so spawning and rearing
switch together, as a real switch would.

The score compares it with the base in both flags: the core is
the habitat both keep, the `removed` band is what only `cw` keeps and the `added` band
what only `mad` keeps. Each band is read against the core within stream-order classes
(1, 2, 3, 4+, merged upward while a class's core holds fewer than 10 locations), and the
decision of record is on the size-adjusted ratio. The outputs are `model_bands.csv`,
`model_bands_pooled.csv`, `model_size.csv`, `model_reason.csv` and `model_verdict.csv`.

### Bundle variants (#480)

A row that names only `equals_bundle` (a shipped bundle) and steps from the base, with
every other cell empty, classifies every species each scored group models with that
bundle's own thresholds, rules, method table and discharge, on the base's segmentation.
The bundle must model the base's species, read the base's override files (its thresholds
and method table aside) and resolve to the base's `cut`, `acc` and `grad` tokens, or the
build stops: otherwise its segments or access would differ from the base's. No row may
step from it, and `--step=bundles` writes nothing for it (the bundle ships).

The score compares it with the base once per species with a role, through the
model-only path above: `added` is what only the bundle keeps, `removed` what only the
base keeps, each read against the core within stream-order classes. The model it is
labelled with is the one its method table puts every scored group on; a table splitting
them stops the score. A flag whose scored groups hold `user_habitat_classification`
reaches for the species is skipped and written to `model_skipped.csv`, since those
reaches would sit in the core. The inputs for #480 are `variants_480.csv` and
`wsg_roles_480.csv`: `default` against `default_tuned`, and against `default_mad` (every
group on `mad` at `default`'s thresholds, which parts the model switch from the filled
rows), on #331's nine BT groups, plus
PARS for GR, BULK and MORR for CH and ST, and MORR for CO. Its BT rows keep #331's roles; the rows
it adds are `in_sample`: knowledge's table does not say which groups its tuning held out.

`habitat_variants_build.R --step=bundles` writes the variant bundles to `--out` and stops,
touching no schema. It is how a harness change is checked against a committed build's
bundles. The rule
is in `research/habitat_discharge_models.md`, "`cw` against `mad`".

The inputs for #300 are `variants_300.csv` and `wsg_roles_300.csv` (#302's roles plus KO,
in-sample only).

**Discharge fill (#305).** The discharge a variant was classified on is the one its bundle
fills (`pipeline: discharge_fill`). Before each variant classifies, the build rewrites
`mad_m3s` on the working streams to that state, and `built.csv` records it per variant ×
WSG. A row from before #305 has no column and was built raw. The score takes each
variant's fill from `built.csv`, not from its bundle, and stops when a variant's rows
disagree. `model_fill.csv` splits `model_reason.csv` by `mad_m3s_source`. So a base built
under one fill state can score variants under the other, without a base rebuild.

`variants_305.csv` holds #300's four `mad` variants, renamed `*_fill`. They are built with
`--step=variants --prefix=score300_` on #300's working schemas, into new variant schemas
(#300's are kept), with #300's `base_habitat_digest.csv` copied into `--out`. The diff
against #300 is then the fill alone, on the same segmentation.

**Discharge source, and a variant's own fill (#331).** Two optional columns,
`discharge_source` (`fwapg` or `wet`) and `discharge_fill` (`TRUE` or `FALSE`), are
written into a variant bundle's `pipeline:`. Empty inherits the base bundle's; the base row
leaves both empty. The build rejoins `mad_m3s` from the variant's source and fill before
it classifies, and `built.csv` records both (a row from before #331 read `fwapg`). So one
segmentation scores both sources and both fill states.

A second scoring run gets its own `--prefix`; its working networks are then
`working_<prefix><wsg>` (#284's, under `score284_`, stay `working_score_<wsg>`).

The inputs for #327 (the order-1 exception in `default`, and CH's near-river pair at `both` beside it) are `variants_327.csv` and `wsg_roles_327.csv`; evidence in `data-raw/logs/order1_327/`. A variant pass writes its group's row into the variant schema's `log` (link#476): the validator reads the near-river pairs, fill and source a group was classified on from it.

The inputs for #697 (`default`'s bull trout rearing gradient, 0.1049 → 0.1349) are `variants_697.csv` and `wsg_roles_697.csv`: `default` against `default_before`, the bundle beside its evidence that holds the old value. They are built as two bases, PARS alone and the Columbia groups, so build and score each half with its own `--wsgs`, `--prefix` and `--out`. The held-out groups are five of #284's, a second look at the same fish records. Evidence in `data-raw/logs/bull_trout_default_697/`.

## The roles file

One row per WSG × species: `held_out` WSGs decide a verdict; `in_sample` WSGs (among the
groups the values were calibrated on) are reported beside it.

**Where a pass's time goes (#404).** The build writes `variant_timing.csv` into `--out`:
seconds per step for every variant × WSG pass (classify, connect, the working digest,
persist, the access copy and `ANALYZE`, the gate, the persisted digests), which sum to the
minutes its "done in" line prints, plus the discharge join before the pass and the base
run's model and recompute per WSG as rows outside that total (`in_total`). Each row carries
the group's segment count and the 1-minute load average when the pass started. The score
does not read it; `data-raw/logs/variant_cost_404/analyze.R` does.
