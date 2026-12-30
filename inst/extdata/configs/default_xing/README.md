# default_xing config

The `default` bundle with one change: which assessed crossings count as human-made barriers. An outlet drop of 0.5 m or more makes a PSCIS crossing a barrier and a smaller drop makes it passable, whatever the province's result says. `config.yaml` declares `extends: default`.

| File / key | Role |
|------|------|
| `config.yaml` | Manifest. `extends: default`; persist schema `fresh_default_xing` |
| `parameters_barrier_rules.csv` | Which crossings are human-made barriers, as rules; replaces `default`'s whole. A byte copy of `default_tuned_xing`'s, which a test holds equal: change both together |

Everything else is inherited. Which source decides a crossing (our own assessment, a reviewer's correction, the drop, the province's result) is set out in [`default_tuned_xing`'s README](../default_tuned_xing/README.md).

## What changes against `default`

Which crossings count as barriers never changes access, so segments, access, spawning and rearing are `default`'s, and the bundle resolves to the same four output tokens (`cut-full-top-5 acc-v11 grad-seg q-fwapg`); `<schema>.log.config_name` and `config_hash` tell the builds apart. What moves is the barrier marked below a segment (`has_barriers_*`, the mapping code's second token) and the per-crossing totals. The measured change on BULK and MORR is in [`research/barrier_rules.md`](../../../../research/barrier_rules.md).

## Running it

```bash
bash data-raw/study_area_run.sh --config=default_xing --schema=fresh_default_xing ...
```

`data-raw/barriers_seed.R` refuses to seed it from a `default` build, because its barrier rules differ, so a run models its line-rule groups itself. Its own build can then seed `default_tuned_xing`, whose barrier rows are the same.
