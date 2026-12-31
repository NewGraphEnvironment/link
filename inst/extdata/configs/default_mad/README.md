# default_mad config

The `default` bundle with every watershed group on mean annual discharge (MAD) in place of channel width. `config.yaml` declares `extends: default`; this bundle holds one file of its own.

| File / key | Role |
|------|------|
| `config.yaml` | Manifest. `extends: default`; persist schema `fresh_default_mad`; wet's discharge with main stems filled |
| `parameters_habitat_method.csv` | Every watershed group of `default`'s presence table on `mad` |

Everything else (`parameters_habitat_thresholds.csv`, `rules.yaml`, `dimensions.csv`, `parameters_fresh.csv`, `overrides/`) is inherited from `configs/default/`.

## What changes against `default`

`default` sizes streams by channel width in every group. This bundle sizes them by the MAD ranges in `default`'s thresholds, which `default` converts from its width minima (spawning 2 m to 0.041 m³/s, rearing 1.5 m to 0.021 m³/s). GR spawning's 0.20 m³/s was converted from its earlier 4 m width and is kept as a placeholder at its 3 m width; CH, CM, CO, PK, SK, ST and WCT carry bcfishpass's, but for CH rearing's 0.5 m³/s minimum, from the literature (link#588), and WCT rearing's maximum, open (link#717). None of those is converted from its width, so for them `mad` judges another size of stream than `cw`. Two things that read only under `mad`:

- **Lines with no flow.** A line with no value in wet's discharge, after the main-stem fill, fails every MAD test and holds no stream habitat. Each run logs, per group, the stream lines whose model reads flow and how many have none (`<schema>.log.discharge_lines` and `discharge_lines_no_flow`).
- **The MAD maxima.** `default` caps CH rearing at 100 m³/s, CO rearing at 40, ST rearing at 60, and WCT spawning at 59.15; a larger river holds none of that habitat under `mad`, where under `cw` the width maxima are open.

A group missing from `parameters_habitat_method.csv` falls back to `cw`; every group of the presence table is listed, and a test refuses a gap.

## Its name in the vocabulary

The vocabulary names segments, access, gradient and the discharge source, not the size model or the thresholds, so this bundle resolves to the same four tokens as `default_tuned` (`cut-full-top-5 acc-v11 grad-seg q-wet-fill`). Anything keyed by tokens alone conflates the two; `<schema>.log.config_name` and `config_hash` tell them apart.
