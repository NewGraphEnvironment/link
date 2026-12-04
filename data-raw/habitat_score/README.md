# habitat_score

The inputs for scoring habitat-threshold variants against fish observations (#284 step 5,
the MAD ranges of #302, `cw` against `mad` in #300, and the through-wetland door and the
near-river pair in #364).
The rule and the reasoning behind it are in `research/habitat_scoring.md`, under
"Scoring design". Two scripts use these files:

- `data-raw/habitat_variants_build.R` models every variant on one shared segmentation.
- `data-raw/habitat_variants_score.R` scores the variants and applies the rule.

Everything species-specific is here, and neither script names a species.

## `variants.csv`

One row per variant. The row with an empty `step_from` is the base. Its `equals_bundle`
names the bundle it is, and both scripts take that bundle as `--base` (default `default`;
#300's is `default_tuned`), stopping when the two disagree. Every other row changes
exactly one cell of the base's `parameters_habitat_thresholds.csv`, except a model-only
row (below).

| column | meaning |
|---|---|
| `variant` | name, and the persist schema suffix (`score284_<variant>`) |
| `species_code` | the row of the thresholds table to change |
| `column` | the threshold column to change |
| `value` | the new value |
| `flag` | which `streams_habitat_<sp>` flag the step moves: `spawning` or `rearing` |
| `obs_stage` | which observations count in the band: `any`, `spawn` or `rear` (the stage the threshold was calibrated on) |
| `step_from` | the neighbour nearer `default` in the ladder; the band is the difference between the two |
| `equals_bundle` | a shipped bundle whose thresholds this variant must equal byte for byte (checked at build) |
| `model` | optional (#302): `cw` (empty) or `mad`. A `mad` variant's bundle also carries a `parameters_habitat_method.csv` with every WSG holding a role for its species on `mad` |
| `set` | optional (#302): further cells the variant fixes, `col=value;col=value`, held constant along a ladder (a MAD rung's open maximum; the spawning range a clustered rearing ladder needs). `*_mad_*` and, from #364, `*_river_*` cells only |
| `dims` | optional (#364): cells of the variant species' row in the base's `dimensions.csv`, `col=value;col=value`. The bundle carries its own `dimensions.csv` and a `rules.yaml` rebuilt from it, and `built.csv` records the sha of each. Held constant along a ladder, like `set` |

### Structure variants and near-river ladders (#364)

A row with an empty `column`, on `cw`, that is not the base changes the rules (`dims`) and/or fixes cells (`set`) without being a ladder step. It must step from the base, name its species, and leave `value`, `flag`, `obs_stage` and `equals_bundle` empty; no row may step from it, and one that changes nothing stops the build. The score compares it with the base in both flags: `structure_bands.csv` and `structure_bands_pooled.csv` give the `added` and `removed` bands against the habitat both keep, with the locations expected at the core's rate. A flag whose scored groups hold `user_habitat_classification` reaches for the species is skipped and named, since those reaches would sit in the core. Capture and cost are in `summary.csv`, `totals.csv` and `habitat_change.csv`, as for every variant.

A near-river ladder's first step, where the base's cell is NA, is an anchor like a model change (`take (anchor: near-river pair)`), and its core leaves the base out. The inputs for #364 are `variants_364.csv` and `wsg_roles_364.csv`. They build only on `default` as it stood before #364 changed it (link `b26d406f`); afterwards the structure rows equal the base. A variant also gets its own `rules.yaml` when a threshold the builder bakes in moves (`rear_lake_ha_min`, or `rear_gradient_max` on a `gradient` door), so such a ladder classifies with the rules its value gives.

### MAD ladders (#302)

A species with no MAD range has no "current value" to walk out from: under `mad` it has no
stream habitat at all. (That was true of BT, GR, KO and RB in `default` until #307 gave it
width-converted ranges. #302's ladders are built on `--base=default` and step each
`*_mad_max` to 9999, which now equals the base. From #307 to #331 the build stopped with
"variant … equals default"; since #331 it drops that cell, below. They reproduce their
committed bundles byte for byte only at v0.58.0, `8cb4822`.) So a MAD ladder starts with an **anchor**, a rung that steps from the
`cw` base straight to `mad` at the tightest candidate. The score marks it
`take (anchor: model change)`, reports its bands both ways (what `mad` keeps that `cw` drops,
and the reverse) and decides nothing with them. The walk then scores the loosening rungs
beyond it as #284 did. The core is the habitat every ranged rung keeps: the `cw` base is
left out of it, because it tests a width floor (and fails NULL widths) that no `mad` rung
tests, so a core cut by it would differ from the bands on an axis no step is about.

A `mad` variant's `set` may name only `*_mad_min` / `*_mad_max` cells, so the rungs carry
`default`'s gradient cutoffs and every band differs from its neighbour in discharge alone. (`default_tuned`'s BT
`rear_gradient_max` 0.1349 was scored on its own, in #284.) The score checks that every
`set` cell holds its value, that a ladder holds `set` fixed past its anchor, that each step
reads the same species, column, flag and stage as its `step_from`, and that each bundle's
method table puts its WSGs on the variant's `model`.

### Model-only variants (#300)

A row with an empty `column` that is not the base changes the habitat model and nothing
else. It must be on `mad`, step from the base, name its species, and leave `value`,
`flag`, `obs_stage`, `equals_bundle` and `set` empty. No row may step from it. Its bundle carries the base's thresholds unchanged and a method
table putting every WSG with a role for its species on `mad`, so spawning and rearing
switch together, as a real switch would.

It is not a ladder step. The score compares it with the base in both flags: the core is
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
`wsg_roles_480.csv`: `default` against `default_tuned` on #331's nine BT groups, plus
PARS for GR and BULK and MORR for CH, CO and ST. Its BT rows keep #331's roles; the rows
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

**A `set` cell the base already carries is dropped (#331)**, with a message. #302's rungs
fix `*_mad_max = 9999`, which `default` has carried since #307, so before #331 the build
stopped on them. A rung whose own `column` cell equals the base still stops the build.

A second scoring run gets its own `--prefix`; its working networks are then
`working_<prefix><wsg>` (#284's, under `score284_`, stay `working_score_<wsg>`).

The inputs for #302 are `variants_302.csv` and `wsg_roles_302.csv`.

The inputs for #327 (the order-1 exception in `default`, and CH's near-river pair at `both` beside it) are `variants_327.csv` and `wsg_roles_327.csv`; evidence in `data-raw/logs/order1_327/`. A variant pass writes its group's row into the variant schema's `log` (link#476): the validator reads the near-river pairs, fill and source a group was classified on from it.

## `wsg_roles.csv`

One row per WSG × species: `held_out` WSGs decide the rule; `in_sample` WSGs (among the
WSGs the step-1 percentiles came from) are reported beside it.

**Where a pass's time goes (#404).** The build writes `variant_timing.csv` into `--out`:
seconds per step for every variant × WSG pass (classify, connect, the working digest,
persist, the access copy and `ANALYZE`, the gate, the persisted digests), which sum to the
minutes its "done in" line prints, plus the discharge join before the pass and the base
run's model and recompute per WSG as rows outside that total (`in_total`). Each row carries
the group's segment count and the 1-minute load average when the pass started. The score
does not read it; `data-raw/logs/variant_cost_404/analyze.R` does.
