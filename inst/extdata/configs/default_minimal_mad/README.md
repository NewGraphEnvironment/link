# default_minimal_mad config

The `default_minimal` bundle with every watershed group on mean annual discharge (MAD) in place of channel width, read from wet's discharge with main stems filled. `config.yaml` declares `extends: default_minimal`, which extends `default`: the first shipped bundle three deep. It holds one file of its own.

| File / key | Role |
|------|------|
| `config.yaml` | Manifest. `extends: default_minimal`; persist schema `fresh_default_minimal_mad`; wet's discharge with main stems filled |
| `parameters_habitat_method.csv` | Every watershed group of `default`'s presence table on `mad`; a byte copy of `default_mad`'s |

The cuts (`break_order`) are `default_minimal`'s; everything else (`parameters_habitat_thresholds.csv`, `rules.yaml`, `dimensions.csv`, `parameters_fresh.csv`, `overrides/`) is inherited from `configs/default/`.

## Why

The knowledge repository's flow thresholds were tuned on a `default_minimal` build, which reads fwapg's discharge unfilled and sizes every stream by channel width. This bundle reads the flows `default_tuned` and `default_mad` classify on (wet's annual pick, with edge 1250 main stems filled along the network) on that same network, so the thresholds can be retuned on the discharge they are used with.

The fill reaches only a group whose classification reads discharge. `default`'s method table puts every group on `cw`, so a child of `default_minimal` that set only the two discharge keys would read wet's discharge unfilled everywhere; on `mad`, the fill reaches every group wet covers, and each run logs its coverage.

## What changes against `default_minimal`

The segments and access are `default_minimal`'s: the cuts read no discharge. Habitat differs as `default_mad`'s differs from `default`'s (`configs/default_mad/README.md`, "What changes against `default`"): streams are sized by the MAD ranges in `default`'s thresholds, a line with no wet value after the fill holds no stream habitat outside known-habitat ranges (each run logs `<schema>.log.discharge_lines` and `discharge_lines_no_flow` per group), and the MAD maxima cap the largest rivers. What reads differently on the minimal network's longer segments is in `configs/default_minimal/README.md`.

Every host that runs this bundle needs wet's table loaded (`data-raw/discharge_wet_load.R`); `lnk_preflight_discharge()` reports it.

## Its name in the vocabulary

The vocabulary names segments, access, gradient and the discharge source, not the size model, so this bundle resolves to `cut-min-2 acc-v11 grad-seg q-wet-fill`: `default_minimal`'s tokens but for the flow token. A `default_minimal` child with `default`'s table and the same two discharge keys would resolve the same four; `<schema>.log.config_name` and `config_hash` tell such builds apart.

## Running it

```bash
bash data-raw/study_area_run.sh --config=default_minimal_mad --schema=fresh_default_minimal_mad ...
LNK_SCHEMA=fresh_default_minimal_mad LNK_RUN_LABEL=<label> Rscript data-raw/wsg_run_one.R BULK default_minimal_mad
```

Until this bundle's own builds cover every group it models, the pre-run gate borrows `default_minimal`'s history with `--history-schema` and `--history-config` (RUNBOOK §8d, "The pre-run gate").
