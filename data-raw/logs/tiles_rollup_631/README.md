# A roll-up table beside the crossing-rule trial's tiles (link#631)

**Verified:** 2026-12-24 · **Issues:** #631 (batch 63 of #656) · **Produced by:** `check.R` (this directory), `data-raw/habitat_publish.R` BUILD `--rollup` and PUBLISH; `readback.txt` by hand

`rollup/v1/habitat_km.csv`: spawning and rearing km for each config, watershed group and species in an export, by access code, barrier token and waterbody, with the crossing rules each build ran under. Written from the published parts of the trial `data-raw/logs/crossing_rule_630/` describes (`default`, `default_tuned`, `default_tuned_xing`; BULK and MORR). Contract: `inst/extdata/rollup_habitat_v1.yaml`.

## Measurement

| | |
|---|---:|
| rows | 1,078 |
| of them zero rows (a modelled species with none of a habitat) | 9 |
| file | 126 kB |
| time to write | 2 s |
| comparisons against the schemas and #630's token measurement | 2,373: 0 differ |
| largest difference from the schemas | 2.7 mm |

The comparisons are every cell of habitat, access code and waterbody and the three totals against `lnk_rollup_wsg()` on each config's own schema, unrounded, held to half a millimetre a row; km per barrier token against each schema's mapping codes, and for `default_tuned` and `default_tuned_xing` against `crossing_rule_630/measure/tokens_km.csv`, held to the half metre its three decimals allow; and each config's scenario against the rule ids written in the script. `lnk_rollup_wsg()` and the table share link's lake and connection rules, so this shows the table applies them as the package does, not that the rules are right.

Seven copies edited by hand each fail the check: a km, an access code, a token and a waterbody changed in one row, the two tuned configs swapped with and without their scenarios, and a species left out (`check.txt`).

Known habitat above a barrier is 0.037 km in each config (MORR sockeye spawning, `access` 0), in a row of its own.

A line whose `waterbody_key` is in no lake, reservoir, wetland or river polygon stops the build, because a part-loaded atlas would count lake km as stream km. The Freshwater Atlas itself has no polygon for 12 keys, on 19 lines in CHWK, OKAN, REVL and SHUL (`keys_no_polygon.txt`, all 246 groups, 2026-12-24). Those pass, as `stream`, which is how `lnk_rollup_wsg()` counts them.

No segment of the province-wide `default` build of 2026-11-03 (241 groups, 5,546,370 segments, 9 species) would stop a table: none has a line the atlas lacks or gives another edge type, a repeated key, a missing length, flag or access code, or an accessible segment with no token (`refusals_province.txt`).

## The trial

At `s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1` (private), beside the tiles #630 published: `rollup/v1/habitat_km.csv`, written and published from a clean worktree at `fe648e06`. The parts, tiles and bundle files there are the same bytes as before; the publish added the table, put the 27 parts and the dependency map again (as every publish does, so they have new version ids) and replaced the manifest, whose `rollup` entry names the table's md5 and version. The downloaded file is byte for byte the one `check.R` passed, and an unsigned request for it is refused (`readback.txt`).

## Files

- `check.R`, `check.txt`: the comparison and its output on the published file.
- `keys_no_polygon.txt`: every waterbody key with a line and no polygon, with its groups, lines and edge types.
- `refusals_province.txt`: the counts behind the sentence above.
- `build.log`, `publish.log`: the driver's BUILD `--rollup` and PUBLISH, with the root's path written `<root>`.
- `readback.txt`: the published file and manifest against the local ones.
