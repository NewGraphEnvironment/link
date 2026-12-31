# Naming link's outputs: what a token covers

**Verified:** 2026-11-23 · **Issues:** #414, #415, #420, #460, #462, #463, #501 (consumers: a downstream tuning archive) · **Produced by:** reading the seven config bundles under `inst/extdata/configs/` and the code paths below; the specs in `inst/extdata/vocabulary.csv` are written by `lnk_vocabulary_resolve()`'s helpers · **Status:** four axes; ten live tokens; `default_extrabreaks` and `default_rearbreaks` have none and refuse

## The question

Config names say how a config was made, and their contents move under a fixed name. A
tuning that stores runs on several networks needs names that say what each one is and stay
true. #414 proposed three axes, each an input choice: how streams were cut, how gradient
was measured and where flow came from. Its first test was to describe today's configs in
tokens. If that needed a new token per config, the axes were wrong.

## What the first test found

**`break_order` and `observation_breaks` do not fix where streams are cut.** Two more
things move cuts:

- **Gradient classes.** `pipeline: gradient_classes` sets the gradients streams are broken
  at (`.lnk_resolve_classes()`; bcfishpass's 15 / 20 / 25 / 30 % when absent).
  `default_extrabreaks` adds seven classes at spawning and rearing ceilings,
  `default_rearbreaks` four.
- **Access rules.** Since #326, a gradient position cuts a stream only where a modelled
  species' access changes, after that species' observation lifts
  (`.lnk_pipeline_prep_minimal()`). So each species' `access_gradient_max`, its
  `observation_*` lift parameters, which species the rules model and the presence table
  all move segments. Moving one species from 30 % to 18 % adds cuts wherever 18 % is
  first reached.

The access inputs differ between the shipped configs:

| Input | `bcfishpass` | `default` |
|---|---|---|
| Species the rules model | BT CH CM CO PK SK ST WCT | adds GR, KO, RB |
| BT lifts on | BT, the salmon and ST, records from 1900 | BT, and DV where it is pooled into BT, any date; also two salmon records since 1990 (#535) |
| RB lifts | none | one record counting as RB (RB, and ST, SST and WST where RB is present, #501) |
| Presence table | bcfishpass's | bcfishpass's copy plus link's overlay: a few cells of link's own, then the presence reviews (#402 on 2026-11-01, #501 on 2026-11-23) |

`default_extrabreaks` and `default_rearbreaks` are `extends: ~` copies of an older
`default`. They carry no RB lift rule and bcfishpass's presence table, and leave
`observation_breaks` out (so every observation cuts), because they predate #396.

**`cabd_additions_barriers` does not move cuts.** In #367 it changed only DAM tokens in
the mapping code; segments were identical.

## The axes

So access is its own axis, and the cut axis keeps naming the method:

| Axis | Prefix | Covers | Spec |
|---|---|---|---|
| cut | `cut-` | break sources in order; `observation_breaks` when observations are a source; gradient classes (name and value); whether the run has the definite-barrier, control and habitat-classification files | canonical string |
| acc | `acc-` | species the rules model; each species' access gradient and observation lifts (`parameters_fresh.csv`); the presence table; which records make code 2 (`pipeline: observation_upstream`, resolved, since #401) | sha256 of the parsed values |
| grad | `grad-` | how a segment's gradient is measured | `gradient=segment` (built); `gradient=parent;parent_cut=<cut>` (`grad-parent`); `gradient=fwa_segment` (`grad-fwa`, no link build) |
| flow | `q-` | `discharge_source` and `discharge_fill` | canonical string |

Every bundle but two resolves to live tokens (`lnk_vocabulary_resolve()`, 2026-12-30; no bundle
builds `grad-fwa`). A token's number moves with its definition, so ask the function, not this table:

| Config | cut | acc | grad | flow |
|---|---|---|---|---|
| `default`, `default_xing` | `cut-full-top-5` | `acc-v11` | `grad-seg` | `q-fwapg` |
| `default_mad`, `default_tuned`, `default_tuned_xing` | `cut-full-top-5` | `acc-v11` | `grad-seg` | `q-wet-fill` |
| `default_tuned_parent`, `default_tuned_review` | `cut-full-top-5` | `acc-v11` | `grad-parent-2` | `q-wet-fill` |
| `default_parent` | `cut-full-top-5` | `acc-v11` | `grad-parent-2` | `q-fwapg` |
| `default_minimal` | `cut-min-2` | `acc-v11` | `grad-seg` | `q-fwapg` |
| `default_minimal_mad` | `cut-min-2` | `acc-v11` | `grad-seg` | `q-wet-fill` |
| `bcfishpass` | `cut-full-ssf-all-4` | `acc-bcfp-6` | `grad-seg` | `q-fwapg` |
| `default_extrabreaks`, `default_rearbreaks` | none | none | `grad-seg` | `q-fwapg` |

The two stale bundles get no rows (operator, 2026-10-29). A build of either refuses until
someone names it.

`acc-bcfp` is named for its source, because bcfishpass is the one rule set defined outside
us. link's own access rules are numbered revisions (`acc-v1`, `acc-v2`, `acc-v3`), not named
after the company (operator, 2026-10-29).

**A cut token is keyed by its source set, then its qualifiers:**
`cut-<source set>[-<qualifier>...]`. `full` cuts at observations, access-gradient positions, falls, user-definite barriers, habitat end points and crossings, and `min` at gradient barriers
where a modelled species' access changes, falls and user-definite barriers (#415). The pattern leaves room for a
barriers-only set and a no-cut FWA set, named when built. `top`, `all` and `ssf` say how the
observation and subsurface sources are read. RUNBOOK §6b holds both tables.

**The first code change that needed new tokens** was #399 (link 0.72.0): the access walk
stopped counting a record at a segment's start as upstream of it, which moves code 2 with
no change to any spec. `acc-v1` and `acc-bcfp` were retired for `acc-v2` and `acc-bcfp-2`
with the same specs, and `.lnk_vocabulary_match()` returns the live row of a shared spec.

**The first bundle key on the `acc` axis** came with #401 (link 0.73.0):
`pipeline: observation_upstream:` (`province` or `group_gated`) decides which records make
code 2, so its resolved value is hashed into the `acc` digest (absent and `group_gated` hash
alike). `acc-v2` and `acc-bcfp-2` were retired for `acc-v3` and `acc-bcfp-3`, which carry new
specs; nothing else in the digest moved.

**Presence edits move the `acc` axis** as the spec intends: `acc-bcfp-4` replaced `acc-bcfp-3` when the weekly sync pulled two bcfishpass presence cells (#429, link 0.74.0), and `acc-v4` replaced `acc-v3` when #402's review edited 121 of `default`'s cells (link 0.75.0).

**Three gradient readings are named.** `grad-seg` is each segment's own gradient, as fresh
computes it on the cut network. `grad-parent` (#444) reads the gradient of the `cut-min`
segment a full segment lies in; `default_parent` builds it (#463), and on four groups it holds
`default`'s segments and access exactly (`data-raw/logs/grad_parent_463/README.md`). `grad-fwa` (#460) reads the
gradient of the Freshwater Atlas segment a segment lies on
(`whse_basemapping.fwa_stream_networks_sp.gradient` by `linear_feature_id`; no link segment
crosses an FWA segment boundary: 0 of BULK's 42,458 in `fresh_default`, 2026-11-12). No link
build writes `grad-fwa`: it names a consumer's setup, so a tuning archive can file it.

**Builds older than the vocabulary are filed by run id, not given tokens** (#420). A token names a
method, and before 0.70.0 the methods moved under the same names: `default` at 0.66.0 cut at every
observation and at every gradient class whatever a species' access did, before #326 and #396, so
naming those builds would take a new token on every axis for outputs nothing builds any more. Their
`log` rows carry no tokens (NULL) and stay identified by `run_id` and the stamps beside it.

**A consumer's own discharge read is its input, not a `q-` token.** The flow axis names where a
link build's `mad_m3s` came from. A consumer that reads discharge itself, after the build, records
that read in its own archive.

## What stays out of tokens

- **Results.** Habitat thresholds, width against flow, and habitat rules change flags, not
  segments, and a tuning chooses them.
- **Data vintage.** Observation records, the weekly bcfishpass correction CSVs (definite
  barriers, crossings fixes, habitat classification), FWA and the discharge loads identify
  one build. `<schema>.log` and `log_input` carry them. So two outputs with the same
  tokens were made the same way, not necessarily from the same data.
- **`observation_exclusions.csv`.** It moves lifts, but it is a list of corrections to
  records, which a reviewer extends one record at a time, as the bcfishpass CSVs are
  extended. Putting it in `acc` would mint a token per review.

## How the acc digest is built

`.lnk_vocabulary_spec_acc()` hashes the modelled species, the seven access columns of
`parameters_fresh`, the presence table's species columns, and the two access rules held
in code. Before hashing, it writes each value as R reads it from the CSV, keeps `NA` apart
from an empty cell, and sorts columns by name and rows in C order. So a reordered file, a
change of quoting, or an edited `notes` column digests the same.

It never folds values: no trimming, and `t` is not `TRUE`. The readers of these tables
test values exactly. `.lnk_wsg_species_present()` counts a species present only on `t`,
so a cell spelled `TRUE` drops the species from the model, and the digest has to change
with it (code-check round 1 found the folding version letting that through). The sorts
are radix, so a host's collation cannot move the digest: under a Czech collation `CH`
sorts after `GR`.

The tests in `tests/testthat/test-lnk_vocabulary.R` hold each of those.
