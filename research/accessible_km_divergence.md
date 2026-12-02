# accessible_km divergence — high-threshold species (BT / ST / CT-DV-RB)

**Verified:** 2026-12-02 (historical record; consolidated: forward-looking sections the fix superseded were cut, and no query was re-run) · **Issues:** #221, #223 (the defect, closed), #326 · **Produced by:** read-only queries on the local database and a FINA / PARS / PCEA comparison, 2026-07-02 to 07-03
**Status:** HISTORICAL. The mechanism it found (`gradient_barriers_minimal` reduced the break source, so segments spanned barriers) was fixed by #223 and refined by #326; accessible km now sit within 0.11 % of bcfishpass on 17 pairs. What is known now: `research/bcfp_segmentation_parity.md` (how bcfishpass and link break streams, with the 2026-07-03 history row), `research/bcfishpass_parity.md` (accessible km by group) and `RUNBOOK.md` (the break source). The evidence below stays: the ruled-out list ("Ruled OUT") and the committed figure `research/blk359209845_bt_accessible_km.png` (blue line 359209845, FINA BT: the `[3835, 7998]` reach link kept whole and accessible while bcfishpass blocked it). Line numbers, paths and table names are as of 2026-07.

This file exists because link-versus-bcfishpass divergences have burned tens of hours in misdiagnosis after misdiagnosis. Its value is what was decisively ruled out, with reproducible evidence, so no one re-chases it.

## Summary

- **Symptom:** link's `accessible_km` for BT exceeded bcfishpass's in every group, up to +40 % (PCEA) and +23.6 % (FINA). The gap scaled with the species' `access_gradient_max` (CO 0.15 at most 0.27 %, ST 0.20 minor, BT 0.25 material), was spread over many blue lines (PCEA: about 2,020 km over 1,676 `blue_line_key`) and sat in steep reaches.
- **Verdict:** segmentation granularity, not barrier placement or access logic ("Resolved"). bcfishpass splits the same network finer at gradient-barrier boundaries and blocks the tail above each barrier; link kept that tail inside a coarser accessible segment.
- **Cause:** one code path, `gradient_barriers_minimal` ("Root cause"), fixed by #223 and #326.

## Resolved (2026-07-03): segmentation-granularity length apportionment

Link and bcfishpass agree on BT accessibility at 99.99 % of co-located segment starts. The aggregate gap is entirely bcfishpass sub-segmenting the same network finer at gradient-barrier boundaries and blocking the above-barrier tail that link kept whole inside a coarser accessible segment. It was a measurement-granularity difference.

### The decisive test: a per-segment confusion matrix

Both `fresh.streams` joined to `fresh.streams_access` (link) and `fresh.streams_vw_bcfp` (the bcfishpass reference) live on `:5432`, so they join on the FWA position key `(blue_line_key, round(downstream_route_measure, 3))`, the key `lnk_compare_mapping_code()` uses (`R/lnk_compare_mapping_code.R:229`). `access_bt IN (1,2)` is link-accessible; `barriers_bt_dnstr = ''` is bcfishpass-accessible.

**Link-weighted (FINA):** 26,089 of 26,094 link segments find a co-located bcfishpass start (99.98 %; 11,731 of 11,733 km). Count match is 99.98 % and km match 99.99 %; `link_only` (link-accessible, bcfishpass-blocked) is 0 km. At shared positions the access decision is identical.

**Reference-weighted, all three groups** (`ref LEFT JOIN link`; bcfishpass segments with no co-located link start are its finer-only pieces):

| WSG | agg gap `link_bt−ref_bt` | bcfp extra-seg n | extra-seg km | of which **blocked** |
|---|---:|---:|---:|---:|
| FINA | 7521−6085 = **+1436** | 2589 | 1438 | **1438** (100%) |
| PARS | 7057−6823 = **+234** | 540 | 245 | 238 (97%) |
| PCEA | 7023−5003 = **+2020** | 4258 | 2021 | **2021** (100%) |

The over-credit equals bcfishpass's finer-only blocked km to rounding, in 3 of 3 groups. Those pieces are the steep reach above a gradient barrier; link has no break there.

### Why 99.57 % mapping-code parity coexists with +23.6 % accessible km

`lnk_compare_mapping_code()` is an inner merge on position (`:229-232`) and `match_pct = n_match/n_total` is weighted by segment count (`:276`). The inner join drops bcfishpass's finer-only segments, exactly the 1,438 km that diverge, so parity never sees them. `accessible_km` sums both full segmentations independently, so it does. Both metrics are right; they measure different populations. The count-weighted inner-join metric is blind to segmentation granularity at gradient boundaries for high-threshold species.

### Why the gap scales with `access_gradient_max`

A higher threshold admits steeper terrain, so more accessible segments abut a gradient barrier and more boundary sub-segments exist. CO (0.15) reaches little steep terrain (at most 0.27 %); BT (0.25) reaches more (material). A control on USKE agrees: only 6.4 % of link's BT-accessible km lies above 0.25, so link was not leaking broadly; mean bcfishpass extra-segment length is about 555 m on FINA.

### Reproduce (one query, `:5432`, no tunnel)

```bash
PGPASSWORD=postgres psql -h localhost -p 5432 -U postgres -d fwapg -P pager=off -c "
WITH link AS (
  SELECT s.watershed_group_code AS wsg, s.blue_line_key AS blk,
         round(s.downstream_route_measure::numeric,3) AS drm,
         s.length_metre AS len, (a.access_bt IN (1,2)) AS link_acc
  FROM fresh.streams s JOIN fresh.streams_access a
    ON s.id_segment=a.id_segment AND s.watershed_group_code=a.watershed_group_code
  WHERE s.watershed_group_code IN ('FINA','PARS','PCEA')),
ref AS (
  SELECT watershed_group_code AS wsg, blue_line_key AS blk,
         round(downstream_route_measure::numeric,3) AS drm,
         length_metre AS len, (barriers_bt_dnstr='') AS ref_acc
  FROM fresh.streams_vw_bcfp WHERE watershed_group_code IN ('FINA','PARS','PCEA'))
SELECT r.wsg,
  round((sum(r.len) FILTER (WHERE NOT r.ref_acc AND l.blk IS NULL)/1000.0)::numeric,0) AS unmatched_blk_km,
  count(*) FILTER (WHERE l.blk IS NULL) AS unmatched_n
FROM ref r LEFT JOIN link l ON l.wsg=r.wsg AND l.blk=r.blk AND l.drm=r.drm
GROUP BY r.wsg ORDER BY r.wsg;"
```

Gotcha: `round(<double>/1000.0, n)` fails (`round(double,int) does not exist`); wrap the whole expression `(expr)::numeric` inside `round`.

### Verdict and implications (as decided in July 2026)

- It was not a defect in placement or access logic: barriers land identically (Ruled OUT #4) and access agrees at 99.99 % of shared positions.
- It was an accuracy gap in the product: link labelled about 1,438 km (FINA) and 2,021 km (PCEA) of above-barrier steep reach as BT-accessible because its segments spanned the barrier. For salmon (0.15) the gap was at most 0.27 %.
- It was a link issue, not fresh's: the missing break was in link's segmentation of the access path. Filed as #223.
- #221 shipped the salmon-group `accessible_km` first and unblocked BT and ST once the segmentation fix landed (#223, #326; see Status).

---

## Root cause (code level, 2026-07-03)

The segmentation difference came from one link code path. Link breaks and reclassifies like bcfishpass (it does not clip), but the break source feeding the access segmentation was the downstream-most reduction of the barrier set, not the full set, so the interior break points were missing.

### The path (as of 2026-07)

1. `lnk_pipeline_run.R:220`: the access phase runs `lnk_pipeline_access()` over the coarse `<schema>.streams` segmentation, deciding each segment from `<schema>.barriers_<sp>_access`.
2. That segmentation is built from break sources assembled in `lnk_pipeline_prepare.R` and `_break.R`, one of them `gradient_barriers_minimal`.
3. `lnk_pipeline_prepare.R:574-592` (`.lnk_pipeline_prep_minimal`) built, per model, `barriers_<model>` (raw gradient barriers in the model's classes plus falls) and ran `fresh::frs_barriers_minimal()` on it, unioning the results into `gradient_barriers_minimal`.
4. `frs_barriers_minimal.R:120-134` deleted any barrier with another barrier downstream of it on the same flow path (`fwa_upstream()`), keeping the downstream-most point per path. That is right for the access decision, since a barrier above another is redundant for blocking, and wrong for segmentation.

A segment could therefore span a gradient barrier. Its start sat below the barrier, so `frs_network_features(direction = "downstream")` in `lnk_pipeline_access.R:156-165` found no barrier downstream of the start, `has_barriers_<sp>_dnstr` was FALSE (`:356`) and `access_<sp>` was 1 (`:364`) for the whole segment, blocked tail included.

The author already knew this for orphans: `lnk_pipeline_prepare.R:606-611` says not to run the minimal reduction on the orphan set, because orphans are segmentation positions and every detected position should split the network. The per-species gradient and falls sets feeding `gradient_barriers_minimal` are segmentation positions too, and the reduction had been left on them.

### Evidence on blue line 359209845 (FINA, BT): the figure's segment

| set | what | n on this blue line |
|---|---|---:|
| `working_fina.barriers_bt` | prep, pre-minimal: gradient ≥ 2500 ∪ falls | **16** (incl. frontier 3834.78) |
| `barriers_bt_min` (→ `gradient_barriers_minimal`) | `frs_barriers_minimal` reduction | **0** |
| `barriers_bt_access` (view) | the access-decision set | **16** (incl. frontier 3834.78) |

- The minimal set was empty here because two BT barriers on the parent main stem (blue line 359572348, wscode `200.948755`, measures 1684183.02 and 1706109.93) are topologically downstream of the confluence per `fwa_upstream()`. No break existed anywhere on 359209845, so its top segment `[3391, 7998]` (4,607 m) stayed one accessible unit.
- The access set already held the frontier at 3834.78. Breaking the stream at 3835 gives a segment `[3835, 7998]` whose reference measure is the barrier, so `has_barriers_bt_dnstr` is TRUE and it is blocked. Only the segmentation had to change: the fix breaks at the full per-species barrier positions and lets the access trace reclassify (no clipping, no barrier moved).

The figure `research/blk359209845_bt_accessible_km.png` shows:

| | segment | length | label |
|---|---|---:|---|
| **link** | `[3391, 7998]` | 4607 m | `access_bt = 1` (accessible), whole |
| **bcfishpass** | `[3391, 3835]` | 444 m | accessible |
| **bcfishpass** | `[3835, 7998]` | **4163 m** | **blocked** |

The over-credit on this one blue line is 4,163 m; over FINA it is the +1,438 km of the confusion matrix. The figure is a schematic linear diagram plus a map, link against bcfishpass, committed as a file because gists do not reliably serve binary PNGs.

---

## Environment

Two separate Postgres instances, with no SQL join across them:

| role | conn | creds | db |
|---|---|---|---|
| link / fresh local | `localhost:5432` | `postgres` / `postgres` | `fwapg` |
| bcfishpass reference | the reference tunnel | a reference user | `bcfishpass` |

The tunnel was intermittent. FWA input was byte-identical between the two (USKE: 23,458 streams, 9,436,876 m on both), and FINA gradient-barrier class counts matched to 0.2 % or better.

### Table map (as of 2026-07)

**link, raw gradient barriers** (per working schema, single group, no `wsg` column): `working_<wsg>.gradient_barriers_raw` holds `(blue_line_key, downstream_route_measure, gradient_class, label, source, wscode_ltree, localcode_ltree)`, with `gradient_class` ×10000 (0.25 is `2500`); `working_<wsg>.gradient_barriers_minimal` is the island-reduced set.

**link, assembled per-species barriers** (persist, province-wide): `fresh.barriers_<sp>_unified` (view: `barrier_source`, `barrier_subtype`, `passability`, `blocks_species text[]`, `blue_line_key`, `watershed_key`, `downstream_route_measure`, `watershed_group_code`, `geom`) and `fresh.barriers_<sp>_access`.

**link, km inputs** (persist): `fresh.streams` (`length_metre`; key `(id_segment, watershed_group_code)`, #203), `fresh.streams_access` (`access_<sp>`: −9 absent, 0 blocked, 1 modelled, 2 observed) and `fresh.streams_vw_bcfp` (the tunnel-free bcfishpass reference; `barriers_<group>_dnstr` as a comma-joined varchar, accessible when `= ''`).

**bcfishpass, raw gradient:** `bcfishpass.gradient_barriers` holds `(blue_line_key, downstream_route_measure, wscode_ltree, localcode_ltree, watershed_group_code, gradient_class)`, with `gradient_class` ×100 (0.25 is `25`) in classes 5, 7, 10, 12, 15, 20, 25, 30.

**bcfishpass, assembled and components:** `barriers_gradient` (`barrier_type = 'GRADIENT_NN'`), `barriers_bt`, `barriers_ch_cm_co_pk_sk`, `barriers_st`, `barriers_ct_dv_rb`, `barriers_wct`, and the sources `barriers_falls`, `barriers_subsurfaceflow`, `barriers_user_definite`. `bcfishpass.streams` stores `barriers_<group>_dnstr` as `array[]::text[]`, a different type from `streams_vw_bcfp`'s varchar. Fuller map: `research/bcfp_table_map.md`.

### Species, barrier group and gradient cutoff

`inst/extdata/configs/bcfishpass/parameters_fresh.csv` (`access_gradient_max`): CH, CM, CO, PK and SK 0.15 (`barriers_ch_cm_co_pk_sk_dnstr`); ST 0.20 (`barriers_st_dnstr`); WCT 0.20 (`barriers_wct_dnstr`); BT 0.25 (`barriers_bt_dnstr`); CT, DV and RB 0.25 (`barriers_ct_dv_rb_dnstr`). On the bcfishpass side `model_access_bt.sql` blocks BT on `GRADIENT_25 ∪ GRADIENT_30`, `model_access_ch_cm_co_pk_sk.sql` on `GRADIENT_15/20/25/30`, and `model_access_ct_dv_rb.sql` on `GRADIENT_25/30`.

---

## Ruled OUT (with evidence: do not re-chase)

**1. Gradient-barrier detection method.** fresh `.frs_break_find_multiclass` (`fresh/R/frs_break.R`) is a faithful port of bcfishpass `gradient_barriers_load.sql` (`smnorris/bcfishpass@f4ae29d`): the same 100 m upstream window, the same per-FWA-vertex `ST_LocateAlong` Z-delta on `whse_basemapping.fwa_stream_networks_sp`, the same `blue_line_key = watershed_key` main-stem filter, the same island grouping, `min_length = 0`.

**2. FWA input.** Byte-identical between `:5432` and the reference tunnel (USKE 23,458 streams, 9,436,876 m).

**3. Gradient cutoff value.** BT 0.25 and above on both sides (link `access_gradient_max = 0.25`; bcfishpass `GRADIENT_25 ∪ GRADIENT_30`).

**4. Raw gradient-barrier placement** (2026-07-02; FINA only: the same check on PCEA and USKE never ran). Class-by-class raw counts, FINA (link ×10000 against bcfishpass ×100):

| gradient | link n | bcfp n | Δ |
|---|---|---|---|
| 0.15 | 13110 | 13085 | +25 |
| 0.20 | 13263 | 13241 | +22 |
| 0.25 | 13117 | 13101 | +16 |
| 0.30 | 10390 | 10382 | +8 |

Positional diff of the ≥ 0.25 set (blue line, measure rounded to the metre): link 23,507, bcfishpass 23,483, common 23,483, bcfishpass-only 0, link-only 24 (0.1 %). Link's raw barriers are a strict positional superset of bcfishpass's. The 24 extra would make link more restrictive, the opposite of the over-credit, so placement cannot be the cause.

```bash
PGPASSWORD=postgres psql -h localhost -p 5432 -U postgres -d fwapg -At -F',' \
  -c "SELECT blue_line_key, round(downstream_route_measure::numeric)
      FROM working_fina.gradient_barriers_raw WHERE gradient_class >= 2500" \
  | sort > /tmp/fina_link_ge25.sorted
PGPASSWORD=postgres psql -h localhost -p <tunnel port> -U <reference user> -d bcfishpass -At -F',' \
  -c "SELECT blue_line_key, round(downstream_route_measure::numeric)
      FROM bcfishpass.gradient_barriers
      WHERE watershed_group_code='FINA' AND gradient_class >= 25" \
  | sort > /tmp/fina_bcfp_ge25.sorted
comm -12 /tmp/fina_link_ge25.sorted /tmp/fina_bcfp_ge25.sorted | wc -l  # common
comm -23 /tmp/fina_link_ge25.sorted /tmp/fina_bcfp_ge25.sorted | wc -l  # link-only
comm -13 /tmp/fina_link_ge25.sorted /tmp/fina_bcfp_ge25.sorted | wc -l  # bcfp-only
```

**5. Barrier-set composition and the access trace** (never tested directly). Two candidates were open after #4: the assembled barrier set (falls, subsurface flow and user-definite barriers present on one side only) and the trace or observation-and-habitat exclusion. The confusion matrix makes both unlikely as the cause (neither was run): `link_only` is 0 km, access agrees at 99.99 % of shared positions, and the over-credit equals bcfishpass's finer-only blocked km in 3 of 3 groups.

---

## Gotchas

- **Cross-database:** `:5432` and the reference tunnel are separate instances. Export CSV, `sort` and `comm`, or stage one side into the other. A `bcfishpass_ref` schema exists on `:5432`; check its vintage before trusting it as the reference.
- **`comm` needs lexically sorted input.** psql `ORDER BY blk, drm` sorts numerically; pipe through `sort` or `comm` silently misreports.
- **Measure float:** round to the metre to absorb sub-metre differences between the two databases before comparing positions.
- **`gradient_class` encoding differs:** link ×10000, bcfishpass ×100; link `>= 2500` corresponds to bcfishpass `gradient_class in (25, 30)`.
- **#203 join discipline:** `id_segment` is not globally unique in the consolidated `fresh` persist; join on `(id_segment, watershed_group_code)`.
