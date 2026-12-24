# The access columns research file re-read (link#658)

Three reads behind `research/access_columns.md`, run 2026-12-24. `lift.R` and `presence.R` load the source tree
(link 0.115.1 with fresh 0.62.0); `settled.R` reads the database through DBI alone. Each script's header says what it
reads and how to run it.

| script | writes | what it answers |
|---|---|---|
| `settled.R` | `settled.txt`, `settled_groups.csv`, `settled_species.csv` | which persisted schemas of the local fwapg are settled (habitat flags following `streams_access`), and whether each group's newest build logged near-river pairs and thresholds |
| `lift.R` | `lift.csv` | whether the grayling and kokanee barriers of `../access_disagree_349/groups_blocked.csv` lift at `default`'s rules now, through the build's own lift step in scratch `zz658_*` schemas, dropped after |
| `presence.R` | `presence.csv` | which of the groups named `default` and `bcfishpass` mark for grayling and kokanee |

`lift.csv` is what a re-model would do, not what `fresh_default` holds: its `persisted_lift` column is that.
