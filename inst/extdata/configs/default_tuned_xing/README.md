# default_tuned_xing config

The `default_tuned` bundle with one change: which assessed crossings count as human-made barriers. An outlet drop of 0.5 m or more makes a PSCIS crossing a barrier and a smaller drop makes it passable, whatever the province's result says. `config.yaml` declares `extends: default_tuned`, which extends `default`.

| File / key | Role |
|------|------|
| `config.yaml` | Manifest. `extends: default_tuned`; persist schema `fresh_default_tuned_xing` |
| `parameters_barrier_rules.csv` | Which crossings are human-made barriers, as rules; replaces `default`'s whole. `default_xing` holds a byte copy, which a test holds equal: change both together |

Everything else is inherited.

## Which source decides a crossing

Each crossing is decided by the first of these that applies:

| Crossing | Decided by | Rule |
|---|---|---|
| PSCIS or modelled, assessed by our crews | our result (`overrides/crossing_assessments_link.csv`) | `field_assessment` |
| PSCIS, its status corrected by a reviewer | the correction (`overrides/user_pscis_barrier_status.csv`) | `status_corrected` |
| PSCIS, remediated | its own status where no drop is recorded; passable where one is, since the drop was measured before the fix | `status_unmeasured` |
| PSCIS, with a measured outlet drop | 0.5 m or more is a barrier, less (0 included) is passable | `outlet_drop` |
| PSCIS, with no measured drop | the province's result | `status_unmeasured` |
| Modelled | its own status | `status_modelled` |
| Dam | its own status | `dam_status` |

The rules hold no order: each `is_null` row says which sources must be silent for its rule to apply.

## What changes against `default_tuned`

Which crossings count as barriers never changes access, so segments, access, spawning and rearing are `default_tuned`'s, and the bundle resolves to the same four output tokens (`cut-full-top-5 acc-v11 grad-seg q-wet-fill`); `<schema>.log.config_name` and `config_hash` tell the builds apart. What moves is the barrier marked below a segment (`has_barriers_*`, the mapping code's second token) and the per-crossing totals. The measured change on BULK and MORR is in [`research/barrier_rules.md`](../../../../research/barrier_rules.md).

## Running it

```bash
bash data-raw/study_area_run.sh --config=default_tuned_xing --schema=fresh_default_tuned_xing ...
```

Every host that runs it needs wet's discharge table (`data-raw/discharge_wet_load.R`), as `default_tuned` does. `data-raw/barriers_seed.R` takes its line-rule groups from a `default_xing` build, which holds the same barrier rules, and refuses one of `default` or `default_tuned`, whose rules differ; with no `default_xing` build a run models those groups itself.
