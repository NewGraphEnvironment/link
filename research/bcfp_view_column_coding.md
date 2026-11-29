# `fresh.streams_vw_bcfp` column coding — the parity predicates

**Verified:** 2026-11-29 · **Issues:** #223 (where the coding was found), #203, #189, #130 ·
**Produced by:** read-only queries of the local `fresh.streams_vw_bcfp` and of link's persisted `fresh_default` tables; `model/01_access/sql/load_streams_access.sql` and `model/02_habitat_linear/sql/load_habitat_linear.sql` in a local bcfishpass checkout (`7f444f1b`, not the pinned reference build); the predicates in `data-raw/parity_crosssection.R`, `data-raw/habitat_diff_segments.R` and `R/lnk_compare_rollup.R`. Not re-checked: the 2026-07 figures "+42 % ST / +24 % CO" and "2.6–8.7 % under", which came from a measurement since replaced by the parity tables in `research/bcfishpass_parity.md`.

The view is bcfishpass's `streams_vw`, loaded into the local database; it is the tunnel-free parity
reference. It is the bcfishpass view's schema, not a run state, so what follows holds for any build.

## The predicate that matters

`spawning_<sp>`, `rearing_<sp>` and `access_<sp>` are integer codes, not booleans. The presence
predicate is:

```sql
WHERE spawning_<sp> IN (1, 2)
```

What the codes mean, from the loading SQL:

| column | code | meaning |
|---|---|---|
| `access_<sp>` | -9 | species not present in the group |
| | 0 | a natural barrier downstream |
| | 1 | accessible, no fish observation upstream |
| | 2 | accessible, a fish observation upstream |
| `spawning_<sp>`, `rearing_<sp>` | 0 | not habitat |
| | 1 | modelled |
| | 2 | modelled and confirmed by `user_habitat_classification` |
| | 3 | confirmed by `user_habitat_classification` only, not modelled |
| | -1 | known not habitat |
| | -9 | the species is not present in the group: in the local copy the `spawning_st = -9` rows are exactly the `access_st = -9` rows (2,290,988); the SQL that writes it was not read |
| | -4, -5 | special exclusions; `load_habitat_linear.sql` defines them, and neither appears in the local copy of `spawning_st` or `rearing_ch` |

Counts in the local copy for `spawning_st`: -9 2,290,988; -1 33; 0 1,834,985; 1 138,276; 2 6,941; 3 1,160.
Access for BT holds -9, 0, 1 and 2 only.

Both obvious alternatives are wrong, in opposite directions:

| predicate | effect |
|---|---|
| `= 1` | under-counts: drops code 2 (modelled and confirmed) |
| `> 0` | over-counts: includes code 3, habitat confirmed only by the classification file and not modelled |
| `IN (1,2)` | the modelled set, with its confirmed members; what every parity script uses |

Where the predicate is used: `parity_crosssection.R` (`access_`, `spawning_` and `rearing_<sp> IN (1,2)`),
`habitat_diff_segments.R`, `lnk_compare_rollup()` (`access IN (1, 2)`).

Technique worth keeping: a divergence far outside the plausible range is more likely the measurement
than the model. An early link-against-bcfishpass gap of tens of percent was the `= 1` predicate.

## Accessibility

`barriers_<group>_dnstr = ''` is an empty string in a `character varying` column, not a `text[]`
(bcfishpass's own `streams` table stores `array[]::text[]`; this view stores text). In the local copy,
`barriers_bt_dnstr = ''` and `access_bt IN (1,2)` select the same 1,453,010 rows.

Group columns, because species share one:

| species | column |
|---|---|
| CH, CM, CO, PK, SK | `barriers_ch_cm_co_pk_sk_dnstr` |
| BT | `barriers_bt_dnstr` |
| ST | `barriers_st_dnstr` |
| WCT | `barriers_wct_dnstr` |
| CT, DV, RB | `barriers_ct_dv_rb_dnstr` |

The view also carries `barriers_anthropogenic_dnstr`, `barriers_pscis_dnstr`, `barriers_dams_dnstr`,
`barriers_dams_hydro_dnstr` and `access_salmon`.

## Shape gotchas

- **No `rearing_cm` or `rearing_pk`:** chum and pink do not rear in freshwater. Spawning and access
  columns exist for BT, CH, CM, CO, PK, SK, ST and WCT; rearing columns for BT, CH, CO, SK, ST and WCT.
  The view has no CT, DV, RB, GR or KO habitat columns.
- **link's side differs:** `streams_habitat_<sp>` holds boolean `spawning` and `rearing`;
  `streams_access.access_<sp>` is the integer.
- **Length lives on `streams`** (`length_metre`), not on `streams_access` or `streams_habitat_<sp>`.
- **Join on the full key `(id_segment, watershed_group_code)`:** `id_segment` is not unique across groups
  in a consolidated persist schema, so a bare join fans out (#203).

## Harness

`data-raw/parity_crosssection.R` (link's `lnk_rollup_wsg()` against this view with `IN (1,2)`) and
`lnk_compare_rollup()`.

Known parked departure: BULK sockeye spawning and rearing (#130, from fresh#190: two qualifying rearing
lakes on one drainage). Species link does not model but bcfishpass does: exclude them, do not assert on
them (residence from `dimensions.csv`, #189).
