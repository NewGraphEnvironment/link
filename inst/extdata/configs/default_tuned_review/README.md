# default_tuned_review config

**For the habitat review map only.** `default_tuned_parent` with the tuned rule for westslope cutthroat (WCT) rearing drawn, so the map can show it beside `default`. The rule rests on six watershed groups, too few to trust, so neither `default_tuned` nor `default_tuned_parent` takes it, and drawing it here does not adopt it. Use one of those two for anything but the map.

`config.yaml` declares `extends: default_tuned_parent`; the bundle holds one file of its own.

| File / key | Value | Role |
|---|---|---|
| `schema` | `fresh_default_tuned_review` | Persist schema |
| `parameters_habitat_thresholds.csv` | `default_tuned`'s but for one cell | Below |

| WCT rearing | here | `default_tuned`, `default_tuned_parent` | published rule |
|---|---:|---:|---|
| gradient maximum | 0.25 | 0.0849 | 0.25 |
| discharge maximum (m³/s) | 9999 (open) | 9999 (open) | none |
| discharge minimum (m³/s) | 0.03 | 0.03 | 0.03 |

The open maximum was this bundle's own until link#717 opened `default`'s, which `default_tuned` takes.

Everything else is inherited, the rules and the output tokens included (`lnk_vocabulary_resolve(lnk_config("default_tuned_review"))`). The config hash is what tells its builds from `default_tuned_parent`'s.

Little is drawn above a 20 % slope, whatever the rule allows: link's access model treats a steeper stretch as a barrier to WCT.

## Running it

It reads the networks, the parent table and the seeded barrier rows a `default_tuned_parent` build reads, so follow [that bundle's steps](../default_tuned_parent/README.md) and build this one last, in its place or after it. A threshold reaches no segment, access code or barrier, so every species but WCT must come out equal to that bundle's build. The build for the review map, and the proof of that: `data-raw/logs/elk_review_700/`.

## When the published table moves

```bash
Rscript data-raw/thresholds_knowledge_fill.R --underpowered=WCT_rear \
  --out=inst/extdata/configs/default_tuned_review/parameters_habitat_thresholds.csv
```

Then update the checksums in `config.yaml` (`lnk_config_verify(lnk_config("default_tuned_review"))` reports the drift until you do). The script refuses once the key is no longer underpowered. If it is then `fitted`, `default_tuned` takes the gradient and the minimum, and has the open maximum from `default`, so this bundle has nothing left to add.
