# Accessible km with and without the species recorded upstream

**Verified:** 2027-01-01, every section read against the code; nothing was built or measured again, so each table keeps its own date and build ("Which builds the numbers come from") · **Issues:** #403 (from #396), #399, #401, #470 (#398 and #400), #423, #723 · **Produced by:** `data-raw/logs/known_suspected_403/` (its README indexes it): `rollup.R`, `parity_pieces.sql`; after #399, `data-raw/logs/record_at_start_399/`; after #401, `data-raw/logs/obs_province_401/` · **Status:** the split ships in `lnk_rollup_wsg()`'s default; the first tables below are a baseline taken before #399, "After #399" and "After #401" have the same groups after each, and those tables are all older than the record rule of link 0.84.0; "What has moved these numbers since" sets later builds beside them

## The rule

`lnk_rollup_wsg()` splits `accessible_km` (`access_<sp> IN (1, 2)`) in two:

- **`accessible_observed_km`:** `access_<sp> = 2`, accessible with a record of the species upstream.
- **`accessible_unobserved_km`:** `access_<sp> = 1`, accessible with no record upstream.

Both sum over the rows `accessible_km` sums, so the pair adds to it within 0.01 km, the
rounding of two columns. All three are NA together where a group has no access build.
`lnk_habitat_validate()`'s `summary` carries all three.

What the columns report is whatever the access walk wrote. Since #399 the walk's same-line
measure test counts a record as upstream of a segment only when it lies at least 1 m above
the segment's start, as in bcfishpass (`RUNBOOK.md` §2c). The tables up to "After #399" were taken before it, when
the walk also counted a record within 1 m of the start.

## Which builds the numbers come from

Versions alone do not tell a before from an after, so each has its commit:

| tables | builds | built |
|---|---|---|
| the baseline, "Against bcfishpass" | `default` at `71ccc2ce`, its change column against `43e34096`; `bcfishpass` at `71ccc2ce` (all link 0.69.1); summed by the rollup at `735349e0` (0.71.0) | 2026-10-28 |
| "After #399" | `804276e6` before, `9a84317d` after (both 0.71.1) | 2026-10-30 |
| "After #401" | `47bb3dfa` before, `ff6e7ea2` after (both 0.72.0) | 2026-10-30 and 31 |
| "What has moved these numbers since", LKEL | `5b649456`, #501's branch on `b89d3150` (0.89.0); `data-raw/logs/rb_return_501/km.csv`, state `ship` | 2026-11-23 |
| the same, BULK, and GR in PARS | `7ddccb74`, scored at `3eda2d94` (both 0.105.0); `data-raw/logs/default_tuned_480/summary.csv` | 2026-12-04 |
| the same, BT in ELKR and PARS | `d5ac3acd` (0.127.0); `data-raw/logs/bull_trout_default_697/` | 2026-12-30 |

## How much of the accessible network has a record upstream

Five groups under `default`, after #396 (`top_per_species`). The change column is the
observed km against the same groups built with every observation as a break.

| group | species | accessible km | observed km | observed share | change from #396 (km) |
|---|---|---|---|---|---|
| BULK | BT | 7661.08 | 534.41 | 7.0 % | +0.04 |
| BULK | CH | 5164.47 | 458.90 | 8.9 % | +0.64 |
| BULK | CO | 5164.47 | 657.14 | 12.7 % | +1.15 |
| BULK | PK | 5164.47 | 292.63 | 5.7 % | +0.05 |
| BULK | RB | 8077.12 | 1415.63 | 17.5 % | +0.49 |
| BULK | SK | 5164.47 | 314.48 | 6.1 % | +0.04 |
| BULK | ST | 6553.47 | 523.85 | 8.0 % | +0.30 |
| ELKR | BT | 4320.75 | 835.08 | 19.3 % | +2.29 |
| ELKR | GR | 2421.17 | 8.45 | 0.3 % | 0 |
| ELKR | RB | 3980.17 | 385.40 | 9.7 % | 0 |
| ELKR | WCT | 3760.33 | 1531.48 | 40.7 % | 0 |
| LKEL | BT | 405.00 | 54.17 | 13.4 % | 0 |
| LKEL | CH | 332.03 | 64.18 | 19.3 % | 0 |
| LKEL | CM | 332.03 | 49.09 | 14.8 % | 0 |
| LKEL | CO | 332.03 | 138.36 | 41.7 % | +0.25 |
| LKEL | PK | 332.03 | 59.01 | 17.8 % | 0 |
| LKEL | RB | 407.36 | 104.48 | 25.6 % | 0 |
| LKEL | ST | 370.19 | 64.37 | 17.4 % | 0 |
| PARS | BT | 6882.15 | 842.81 | 12.2 % | 0 |
| PARS | GR | 4441.86 | 596.01 | 13.4 % | 0 |
| PARS | KO | 4441.86 | 197.78 | 4.5 % | 0 |
| PARS | RB | 6665.23 | 879.02 | 13.2 % | 0 |
| UPCE | BT | 5578.70 | 473.27 | 8.5 % | +0.53 |
| UPCE | GR | 3973.44 | 508.23 | 12.8 % | +0.34 |
| UPCE | RB | 5907.29 | 889.42 | 15.1 % | 0 |

Most accessible water has no record of the species upstream: 0.3 % (ELKR grayling) to
42 % (LKEL coho). Accessible km did not move with #396. Observed km only rose, by at most
2.29 km, which fits #396's finding that a segment's code can rise only where its start
moves down.

## Against bcfishpass

link's `bcfishpass` builds of BULK and PARS, against the reference view's own `access_<sp>`
codes (`parity_bcfp.csv`). Accessible km agree within 1.3 km. Observed km do not:

| group | species | link observed km | bcfishpass observed km | link minus bcfishpass |
|---|---|---|---|---|
| BULK | BT | 534.37 | 519.91 | 14.46 |
| BULK | CH | 458.26 | 452.80 | 5.46 |
| BULK | CO | 654.56 | 626.79 | 27.77 |
| BULK | PK | 292.58 | 288.44 | 4.14 |
| BULK | SK | 314.44 | 312.53 | 1.91 |
| PARS | BT | 845.01 | 815.31 | 29.70 |

**One mechanism accounts for all of it** (`parity_pieces.csv`). Every disagreeing piece is
code 2 in link and code 1 in bcfishpass, never the reverse. Every piece lies on a link
segment that starts within 1 m of a record of the species on the same line. That is the
segment above a record. Link's walk counted the record as upstream of it, and bcfishpass
does not. Each species' piece total equals its gap above, to rounding. #399 removed it:
link's walk's same-line measure test now counts a record only when it lies at least 1 m above a segment's
start, as bcfishpass's does.

**Steelhead is not comparable against this reference.** bcfishpass's view gives BULK
steelhead the same observed km as sockeye (312.53), against link's 523.55. At the
reference build, bcfishpass coded steelhead's code 2 from sockeye records
(`model/01_access/sql/load_streams_access.sql`, the `access_st` case tests `'SK'`, at
`smnorris/bcfishpass@620dbe43`). Upstream fixed it on 2026-10-23
(`smnorris/bcfishpass@3bd2824c`; their issue 938). The view read here predates the fix, and so
does the one read after #399, so steelhead's observed km have not been compared with a
reference that has it.

## After #399

Since #399 the walk's same-line measure test counts a record as upstream of a segment only at least 1 m above its
start, so the segment starting at each species' highest record on a line normally reads 1
(RUNBOOK §2c has the other records the walk counts and when a top does not cut).
The same groups
were built before and after the change on one database, in both configs
(`data-raw/logs/record_at_start_399/`; its builds reproduce the tables above to the
hundredth of a km).

**Only that code moved.** Every segment and segment start is the same in both builds, and
the one change is code 2 to 1 on a segment with a record of the species within 1 m of its
start. Accessible km, barrier flags, mapping codes and habitat do not move
(`pre_post_diff.csv`).

| config | group-species | observed km lost | per group-species | share of observed km |
|---|---|---|---|---|
| `default` | 25 | 346.6 | 0.02 to 73.5 | 0 to 5.4 %, median 1.8 % |
| `bcfishpass` | 7 | 93.6 | 1.9 to 29.7 | 0.6 to 4.2 %, median 1.9 % |

The largest losses are BULK RB (73.5 km, 5.2 %), ELKR WCT (54.3 km), PARS RB (41.2 km) and
BULK CO (29.0 km). In BULK, where both configs were built, each species loses nearly the same
under both (BT 14.5 and 14.5 km, CO 29.0 and 27.8): #403's expectation that `default` would
move more did not hold there.

**Against bcfishpass the observed km now agree.** link minus bcfishpass is 0.00 km for BULK
BT, CH, CO, PK and SK and for PARS BT, from 1.91 to 29.70 km before (`parity_bcfp.csv`).
This reference is a newer bcfishpass build than the one above (`v0.7.15-50-g620dbe4`), and
it still predates the steelhead fix, so steelhead stays apart. No disagreeing piece needed a
record from another group, which is where #401 would show.

## After #401

Since #401 code 2 counts a record of the species in any group upstream, not only the
segment's own group's. `bcfishpass` keeps bcfishpass's gate: a record of any species from the
segment's own group must also be upstream (RUNBOOK §2c, "Which records count"). The same groups
plus LNTH, a main stem below five other groups' records, were built before and after on one
database (`data-raw/logs/obs_province_401/`), and `bcfishpass` added UPCE.

**Only code 1 to 2 moved,** and only on pieces with a record of the species from another group
upstream and none from their own. Segments, accessible km, barrier flags, mapping codes and
habitat do not move (`pre_post_diff.csv`).

| config | group-species | moved | observed km gained | largest |
|---|---|---|---|---|
| `default` | 31 | 14 | 25.98 | LNTH BT 12.25 km (3.6 %) |
| `bcfishpass` | 8 | 1 | 0.05 | UPCE BT |

The rest of `default`'s gain is UPCE BT, GR and RB (3.1 km each, at most 0.7 %), LNTH CH, CO
and RB (1.2 to 1.4 km) and 0.06 km for each of BULK's seven species. LKEL, PARS and ELKR did not
move. The tables above therefore hold after #401 to within those km.

**Against bcfishpass the observed km still agree,** and UPCE BT now does too: 0.00 km for BULK
BT, CH, CO, PK and SK, PARS BT and UPCE BT, whose −0.05 km before #401 was two pieces where
bcfishpass read 2 from a record in another group (`parity_bcfp.csv`, `parity_pieces.csv`).
Steelhead stays apart, as above.

## What has moved these numbers since

**Later builds under `default`** reported observed km for some of these rows. Here they are beside the "After #401"
build (`data-raw/logs/obs_province_401/rollup.csv`); "Which builds the numbers come from" has each one's commit:

| group | species | accessible km | observed km |
|---|---|---|---|
| BULK | BT | 7,661.08, the same | 519.97 → 1,238.23 |
| BULK | CH | 5,164.47, the same | 452.86 → 443.18 |
| BULK | CO | 5,164.47, the same | 628.18 → 562.82 |
| BULK | ST | 6,553.47, the same | 513.44 → 448.37 |
| ELKR | BT | 4,320.75, the same | 809.31 → 828.42 |
| LKEL | BT | 405.00, the same | 54.14, the same |
| LKEL | CH | 332.03, the same | 63.33 → 53.66 |
| LKEL | CM | 332.03, the same | 48.22 → 32.17 |
| LKEL | CO | 332.03 → 332.02 | 132.59 → 100.44 |
| LKEL | PK | 332.03, the same | 56.77 → 22.70 |
| LKEL | RB | 407.36 → 407.57 | 98.84 → 108.63 |
| LKEL | ST | 370.19, the same | 63.18 → 30.11 |
| PARS | BT | 6,882.15, the same | 815.31 → 953.72 |
| PARS | GR | 4,441.86 → 4,608.68 | 590.11 → 369.82 |

The accessible totals moved by less than 0.1 % but for GR in PARS (+3.8 %); the observed ones moved both ways. UPCE, and the
baseline's species not listed, have no later observed km in these logs. Everything released between two builds is in the difference, so no one change is measured alone.

What changed in `default`'s access rules (the `acc` tokens of `inst/extdata/vocabulary.csv`) after the last table, where
it reaches these groups:

| link | token | change | here |
|---|---|---|---|
| 0.75.0 | `acc-v4` | species presence reviewed against the records (#402) | adds CM in BULK and SK in LKEL, rows the baseline lacks |
| 0.76.0 | `acc-v5` | kokanee and rainbow trout paused (#432) | no RB or KO rows until they return, below |
| 0.84.0 | `acc-v6` | the record rule (#470; #398, #400, #427) | see after the table |
| 0.91.0 | `acc-v7` | rainbow trout back, steelhead records counting as it (#497) | RB rows again; steelhead records make its code 2 and lift barriers for it |
| 0.93.0 | `acc-v8` | a barrier control applies by position, whatever group it is filed under (#386) | can move accessible km near a group's edge |
| 0.100.0 | `acc-v9` | two or more salmon records since 1990 also lift a barrier for bull trout (#520) | can add to BT's accessible km |
| 0.109.0 | `acc-v10` | kokanee back, on a presence rule of its own (#516) | KO in all five groups; the baseline has it in PARS alone |

`acc-v11` (0.116.0) marks coho present in NAZR and reaches none of them.

**The record rule** says which records make code 2 and which lift a barrier. A salmon, steelhead, grayling or kokanee
record dated before 1990, or undated, no longer counts for those species, which takes observed km away (a steelhead one
counts as rainbow trout all the same, since 0.91.0); alias codes count as their species, and DV records as BT where the two
names mean one species (BULK, ELKR, PARS and UPCE, not LKEL), which add some. Salmon, steelhead, grayling and kokanee lift
a barrier on 2 records where they needed 5.

**The `default` build of 2026-11-03** (run `20261103_163715-269b585a`, link 0.78.2, all 241 groups) has #399, #401 and
the first two rows of the table: the two added species, and neither rainbow trout nor kokanee. So its RB and KO rows
cannot be compared with the baseline's, and its other rows are older than the record rule.

## What bcfishpass tabulates

`aw_linear_summary()` (`db/schema.sql`, `smnorris/bcfishpass@620dbe43`) reports two splits
per assessment watershed:

- **`length_naturallyaccessible_obsrvd_<sp>` / `_model_<sp>`:** `access_<sp>` 2 and 1. This
  is the split link now reports.
- **`length_spawningrearing_obsrvd_<sp>` / `_model_<sp>`:** habitat codes 2 and 3 against 1.
  Code 2 is set where the model says habitat and the user habitat classification confirms it,
  and code 3 where only the classification does
  (`model/02_habitat_linear/sql/load_habitat_linear.sql`). That is habitat confirmed by the
  classification, modelled or not, against model-only habitat. Spawning and rearing are
  combined, except for CM and PK, which read spawning only. It is not about fish recorded
  upstream.

Both come with `_access_a` (no dam or PSCIS barrier downstream) and `_access_b` (no
anthropogenic barrier downstream) variants.

## In the export since

`lnk_scenario_export()` carries the access code itself as its `access` column (0, 1 or 2) since link
0.85.0 (#423), so the split can be made from the published habitat per segment.

## Not done, and not filed

- **A habitat split by the user habitat classification,** matching bcfishpass's
  `spawningrearing_obsrvd`. link matches the classification at gate time and persists no flag
  (`R/lnk_habitat_gate.R`), so this needs that flag first.
- **Spawning and rearing by access code** need no new code. `lnk_rollup_wsg()`'s examples show
  them through `metrics =`. bcfishpass has no such split.
