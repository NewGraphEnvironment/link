# bcfishpass config

Reproduces bcfishpass output exactly for regression. All five watershed groups (ADMS, BULK, BABL, ELKR, DEAD) are within 5% of bcfishpass when this config drives the pipeline. ADMS/BULK/BABL/ELKR are the numerical-parity set; DEAD is the end-to-end test for the `barriers_definite_control` override filter (see `research/bcfishpass_comparison.md`).

## What is in here

| File | Role |
|------|------|
| `config.yaml` | Manifest — points at everything below, plus pipeline parameters |
| `rules.yaml` | Built rules YAML (consumed by `frs_habitat_classify()`). Regenerate from `dimensions.csv` via `lnk_rules_build()` |
| `dimensions.csv` | Source of `rules.yaml` — species × habitat biology encoded for bcfishpass-match |
| `parameters_fresh.csv` | Per-species fresh overrides (spawn_gradient_min, observation_threshold, etc.) |
| `parameters_habitat_thresholds.csv` | Per-species gradient / channel-width / MAD / lake-area thresholds and edge types. Vendored from fresh (= bcfishpass `parameters/example_newgraph` + fresh's edge-type columns); provenance in `config.yaml`. **Frozen parity input** — not touched by the csv-sync workflow, so it changes only when someone changes it on purpose. |
| `parameters_habitat_method.csv` | Per-watershed-group habitat size model, `cw` (channel width) or `mad` (mean annual discharge), handed to fresh by classify. All `cw`; a frozen copy of bcfishpass `parameters/example_newgraph`, not csv-synced, so moving a group to `mad` is a reviewed edit (update its `checksum` in `config.yaml`). Columns in `configs/dictionary_parameters_habitat_method.csv`. |
| `overrides/` | Synced from `smnorris/bcfishpass/data/` — expert-curated corrections + confirmed habitat + observation exclusions. Redistributed under `LICENSE-bcfishpass` at the repo root. |

The bundle is consumed via `lnk_config("bcfishpass")` (manifest only — paths + provenance) and `lnk_load_overrides(cfg)` (canonical-shape tibbles). `user_habitat_classification` routes through `crate::crt_ingest()` for variant-stable ingest; the rest fall through to local CSV reads.

## What NOT to do here

- Do not hand-edit `rules.yaml` — edit `dimensions.csv` and run `lnk_rules_build()`
- Do not tune `parameters_habitat_thresholds.csv` here — it is the parity reference. `default_tuned`'s values come from knowledge's published table (`data-raw/thresholds_knowledge_fill.R`).
- Do not hand-edit files under `overrides/` — they are synced from bcfishpass upstream; file your correction there instead (see [smnorris/bcfishpass](https://github.com/smnorris/bcfishpass))

## Regenerating rules.yaml

```r
link::lnk_rules_build(
  csv = system.file("extdata", "configs", "bcfishpass", "dimensions.csv",
                    package = "link"),
  to = "inst/extdata/configs/bcfishpass/rules.yaml",
  edge_types = "explicit"
)
```

See `data-raw/build_rules.R` for the canonical invocation.

## See also

- `research/bcfishpass_comparison.md` — pipeline DAG and per-WSG results
