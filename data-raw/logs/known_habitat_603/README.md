# `default` matches known habitat by `contain_round` (#603, backlog move 38, #608)

Built 2026-12-16 on m4 into scratch schemas `zz608_main` and `zz608_branch` of the local
fwapg, BABL and MORR under `default`, one group at a time, from two clean worktrees:

| arm | tree | `habitat_range_mode` | schema |
|---|---|---|---|
| main | `98975d2b` (0.111.0) | absent, so `contain` | `zz608_main` |
| branch | `c468d152` (this move's config commit) | `contain_round` | `zz608_branch` |

Both on fresh 0.60.1 (`6e016767`, the pin in force; `R_LIBS` a library holding it alone),
`fwapg_sha` `9d1ed83b`, bcfishpass primitives `v0.7.15-52-gc9c26cd`; tokens
`cut-full-top-5 acc-v10 grad-seg q-fwapg` on every row (`stamps.csv`, read from each
schema's `log`). Each schema was seeded with the barrier and override rows of the nine groups
BABL's and MORR's walks read (BABR, BULK, KISP, KLUM, LKEL, LSKE, MSKE, TAKL, USKE), copied
from this host's `fresh_default`, whose builds of them are the 2026-11-03 provincial run at
0.78.2 (`acc-v5`, `seeds.csv`). They predate `acc-v10` and kokanee's return (#553), so the
absolute km are context for these two scratch builds, not what a provincial run will build;
the result is the difference between the arms, which read identical seeds.

fresh's open move on the overlay's indicator matching could change which rows a range rule
decides; these builds measure the rule on fresh 0.60.1.

## Results

- **Only spawning, and the mapping codes that follow it, move, on exactly the segments the rule adds.** Of 28 table-groups
  (`streams`, `streams_access`, `streams_mapping_code`, each `streams_habitat_<sp>`, keyed on
  line and start measure, geometry by md5; `cmp_main_vs_branch.csv`), six differ: BABL PK and
  SK, MORR CO and SK habitat, and both groups' mapping codes, whose habitat token follows the
  spawning flag (`REAR` or `ACCESS` to `SPAWN`). The 15 segment-species that move
  (`moved_main_vs_branch.csv`) all go from not spawning to spawning, and each matches a listed
  range of its species on measures rounded to the metre and not on exact measures.
- **Spawning km, branch against main** (`km_main.csv`, `km_branch.csv`): BABL PK +1.077,
  SK +1.089; MORR CO +2.471, SK +0.470. Accessible and rearing km do not move for any species
  in either group. These equal #584's `contain_round` arm (`../known_habitat_573/km_default_arms.csv`),
  built at 0.107.1 before `acc-v10` and kokanee.
- **BABL's listed sockeye spawning** (`babl_sk_main.csv`, `babl_sk_branch.csv`): of the
  97.76 km of it on BABL's segments, `contain` credits 96.641 and `contain_round` 97.730. The
  1.089 km added are two segments whose ends lie 0.09 and 0.34 m outside a listed reach. Still
  uncredited: 0.03 km on one segment straddling a reach's end (which only `overlap` would
  credit, with the rest of that 0.89 km segment). The union of BABL's listed ranges is
  100.467 km on BABL's lines, about 2.7 km of it in BABR.
- **The tokens do not move** (`vocabulary.txt`): every bundle with a vocabulary row resolves the same tokens
  at main and the branch (`default_extrabreaks` and `default_rearbreaks` have none at either); only `config_hash` moves for the `default` family.

## BABL under `default` now takes about two hours

BABL took 123.9 min at main and 121.8 at the branch (the `log` minutes in `stamps.csv`; the
run logs print them to 0.1 min of these), against
5.7 to 6.9 min in #584's builds, which ran before kokanee returned to `default` (#553). In the
first attempt (`run_1.log`), under the 30 min statement bound the provincial runs use, fresh's
kokanee connected-waterbody spawning step (`INSERT INTO pg_temp.frs_qual_spawn_ko`,
`.frs_connected_waterbody()` in fresh v0.60.1 `R/frs_habitat.R`) ran 30 min and was cancelled,
so BABL failed; in the stall samples `run_1.log` keeps (its last 10 min; `build.sh` keeps a
failed group's last 15 lines) it is the only active session in the fwapg database. `run_2.sh` built BABL in both arms
under a 180 min bound; `build.sh` keeps no stall sample from a group that finishes, so these
logs do not say how long the step took there. MORR (no kokanee) took 4.7 min at main and 4.6 at the branch.

## Files

- `run.sh` (both arms; its BABL at main failed, `run_1.log`), `run_2.sh` (the rest, BABL
  under 180 min; `run_2.log`), `build.sh` (one group at a time, refuses another session's
  `working_<wsg>`), `seed.R`, `compare.R` (from `../known_habitat_573/`), `measure.R` (from
  there, without its MORR steelhead comparison against bcfishpass), `moved.R`,
  `vocabulary.R`
- `stamps.csv`, `seeds.csv`, `km_main.csv`, `km_branch.csv`, `babl_sk_main.csv`,
  `babl_sk_branch.csv`, `cmp_main_vs_branch.csv`, `moved_main_vs_branch.csv`, `vocabulary.txt`
