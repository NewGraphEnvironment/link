# An outlet-drop rule for assessed crossings, on BULK and MORR (link#630)

**Verified:** 2026-12-19 · **Issues:** #630 (batch 58 of #638) · **Produced by:** `measure.R`, `check_tiles.R` and the scripts in `rule_proof/` (this directory), `data-raw/habitat_publish.R` BUILD and PUBLISH; `readback.txt` by hand

The bundle `default_tuned_xing` is `default_tuned` with one change: an assessed PSCIS crossing is a human-made barrier where its outlet drop is 0.5 m or more and passable where it is less, whatever the province's result says. Our own assessments, a reviewer's correction and a remediated crossing's passable state stand over the drop, and a crossing with no measured drop keeps the province's result. The finding is in [`research/barrier_rules.md`](../../../research/barrier_rules.md).

## Measurement

`default_tuned` against the scenario, built at one commit from the same inputs.

- **Barriers:** 870 PSCIS crossings leave the barrier set on BULK and MORR and none joins: BULK 1,051 → 260, MORR 94 → 15. Of the 870 the province calls 726 `BARRIER` and 144 `POTENTIAL`; 375 have a drop of 0. What stays is 155 crossings by their drop (140, 15) and 120 by a reviewer's correction, all BULK. Over the 13 groups both schemas hold, 1,158 leave and 1 joins (PSCIS 3231 in LSKE, drop 0.6 m, result `UNKNOWN`).
- **What is equal:** segments, every habitat table, access, barrier lifts and their evidence, crossing placements, every barrier that is not a PSCIS crossing, and the mapping code's first and third tokens (`measure/same.csv`, the five groups both modelled; barriers and lifts over all 13).
- **What the script works out for itself:** the PSCIS barriers each bundle should hold, from the assessment, its status and the correction (1,523 and 366, none different), and the mark for a PSCIS barrier downstream on all 71,402 BULK and MORR segments (14,794 and 7,624 marked, none different).
- **Segments with a human-made barrier below:** BULK 22,066 → 18,880 of 42,534, MORR 5,482 → 4,926 of 28,868.

Accessible km by barrier token, `default_tuned` → scenario, both groups:

| species | `ASSESSED` | `MODELLED` | `DAM` | `REMEDIATED` | `NONE` |
|---|---:|---:|---:|---:|---:|
| BT | 2,766 → 1,320 | 2,425 → 3,221 | 83 → 91 | 0 → 6 | 7,213 → 7,848 |
| CH | 1,709 → 794 | 1,327 → 1,794 | 121 → 121 | 0 → 6 | 5,345 → 5,786 |
| CM | 1,434 → 750 | 912 → 1,260 | 120 → 120 | 0 → 6 | 2,698 → 3,028 |
| CO | 1,709 → 794 | 1,327 → 1,794 | 121 → 121 | 0 → 6 | 5,345 → 5,786 |
| KO | 1,464 → 758 | 915 → 1,287 | 49 → 54 | 0 → 6 | 2,663 → 2,985 |
| PK | 1,709 → 794 | 1,327 → 1,794 | 121 → 121 | 0 → 6 | 5,345 → 5,786 |
| RB | 3,198 → 1,360 | 2,472 → 3,389 | 91 → 99 | 0 → 6 | 7,219 → 8,127 |
| SK | 1,709 → 794 | 1,327 → 1,794 | 121 → 121 | 0 → 6 | 5,345 → 5,786 |
| ST | 2,349 → 1,098 | 1,870 → 2,490 | 145 → 145 | 0 → 6 | 6,270 → 6,894 |

Every segment that moves read `ASSESSED` before:

| species | segments whose token moves | km | of accessible km |
|---|---:|---:|---:|
| BT | 4,284 | 1,446 | 11.6 % |
| CH | 2,623 | 915 | 10.8 % |
| CM | 1,976 | 684 | 13.2 % |
| CO | 2,623 | 915 | 10.8 % |
| KO | 2,036 | 706 | 13.9 % |
| PK | 2,623 | 915 | 10.8 % |
| RB | 5,668 | 1,839 | 14.2 % |
| SK | 2,623 | 915 | 10.8 % |
| ST | 3,755 | 1,250 | 11.8 % |

Spawning and rearing km whose token is `ASSESSED`. Rearing leaves lake connection lines out, as link's `rearing_km` does (#319). The totals do not move:

| species | habitat | `ASSESSED` km | all km | lake connection lines, left out |
|---|---|---:|---:|---:|
| BT | spawning | 321.4 → 173.7 | 2,999.4 |  |
| BT | rearing | 126.2 → 81.1 | 2,306.1 | 423.5 |
| CH | spawning | 41.9 → 30.5 | 1,484.0 |  |
| CH | rearing | 93.6 → 38.9 | 2,156.4 | 360.6 |
| CM | spawning | 368.3 → 198.5 | 2,018.7 |  |
| CO | spawning | 112.4 → 74.4 | 1,963.9 |  |
| CO | rearing | 223.6 → 118.9 | 2,901.4 | 404.3 |
| KO | spawning | 1.3 → 1.3 | 27.1 |  |
| KO | rearing | 4.4 → 4.4 | 26.7 | 37.8 |
| PK | spawning | 58.2 → 42.7 | 1,609.9 |  |
| RB | spawning | 338.7 → 166.8 | 2,732.7 |  |
| RB | rearing | 790.0 → 352.2 | 4,860.8 | 439.3 |
| SK | spawning | 5.4 → 5.2 | 246.5 |  |
| SK | rearing | 12.7 → 0.0 | 137.1 | 334.4 |
| ST | spawning | 55.7 → 37.3 | 1,531.3 |  |
| ST | rearing | 101.0 → 46.6 | 2,180.6 | 377.7 |

`ASSESSED` says an assessed crossing counts somewhere below, whether or not it is the next barrier down. So a segment leaving `ASSESSED` for `MODELLED` was already above that modelled crossing, and it may have been the nearer of the two.

## The trial

At `s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1` (private), `default`, `default_tuned` and the scenario: parts, `manifest.json` and one version 2 tiles file each (`inst/extdata/tiles_habitat_v2.yaml`), which adds `<sp>_mapping_code_barrier`. #593's trial at `habitat-trial/fwa/v1` is untouched.

| | |
|---|---:|
| segments in each file | 71,402 |
| cells read back at z14 against the database, per file | 584,882 for access and each habitat flag, 274,585 tokens: 0 differ |
| accessible segments with no token; blocked ones with a token | 0; 0 |
| each tiles file | 21.5 MB |
| export and tiles | 2.9 min |
| publish | 0.4 min |
| downloaded files against the manifest's md5 | 169 of 169 equal |

## The builds

From a clean detached worktree at `62271aba`, fresh 0.60.1, one config at a time on one host's local fwapg, each group bounded at 90 min a statement. No group hit the bound.

| config | schema | run | groups | minutes |
|---|---|---|---|---:|
| `default` | `zz638_default` | `20261219_194124-448f1a86` | 13 | 73.2 |
| `default_tuned_xing` | `zz638_default_tuned_xing` | `20261219_205454-1d693165` | 13 | 98.9 |
| `default_tuned` | `zz638_default_tuned` | `20261219_223647-096d7f12` | 5, with 8 line-rule groups seeded from `zz638_default` | 43.8 |

The 13 are the closure of BULK and MORR (with KISP, KLUM, LSKE) and the 8 groups the line rule adds. The scenario models all 13 because `barriers_seed.R` refuses a seed across bundles whose barrier rules differ. The export ran at `6921a152`; between the two commits no file a build reads changed.

## Files

- `rule_proof/`: before the builds, the rules on real BULK and MORR crossings (#480's working tables). `rule_proof.R` applies each bundle's rules with one tree's code; `proof_compare.R` sets main's output beside this branch's in `proof_counts.csv` (14,366 crossing rows of `default` and `default_tuned`, none with another rule). `bundles_state.R` writes each bundle's tokens and `config_hash` from a tree: `bundles_main.csv`, `bundles_branch.csv`.
- `measure/`: `measure.R`'s outputs; its header says what each file holds.
- `builds/`: each run's phases, groups, line-rule groups and comparison with bcfishpass.
- `build.log`, `report/`, `publish.log`: the driver's BUILD and PUBLISH.
- `tiles_check.txt`, `readback.txt`: the tiles against the database, and the published files against the manifest.
