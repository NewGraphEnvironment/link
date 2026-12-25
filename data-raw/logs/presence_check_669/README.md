# Presence check after coho in the Nazko (link#669)

**Question.** Does marking coho (`CO`) present in NAZR flag only that cell, and leave its decided tracker row as written?

**Run.** 2026-12-25, link 0.115.3 at `8e37e3a8` (the branch's commit holding the cell), `default`, local fwapg:

- `wsg_species_presence_check.R --seed-tracker --out=data-raw/logs/presence_check_669
  --evidence=data-raw/logs/presence_check_402/evidence`. The two paths in `stamp.txt` were made relative to the repository afterwards.

## Numbers

| | |
|---|---|
| cells flagged | 96: 84 `absent_recorded`, 12 `present_unsupported` |
| against `presence_check_516/after/` (95 flagged) | NAZR `CO` added, none gone |
| NAZR `CO` | `present_unsupported`: no record of `CO` in the group |
| tracker | 0 rows added, 0 refreshed; the file is unchanged |

The run also lists 261 tracker rows as no longer flagged: 248 decided `add` and 12 decided `remove`, whose flags carrying out the decision answered, and one decided `keep`, `MESI` `SK`, whose one counting record has since been excluded (`observation_exclusions_link.csv`).

The check reads the Province's observations and link's own records, not DFO's counts, which is why the cell flags. The rule it was marked by is in `research/species_presence.md`.
