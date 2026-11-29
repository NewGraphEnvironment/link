# bcfp parity: `streams_mapping_code`

**Verified:** 2026-11-29 (the compare function, its join, species rule and output re-read in `R/lnk_compare_mapping_code.R`; the token format and the barrier rules in `R/lnk_pipeline_mapping_code.R`, `R/lnk_mapping_code_rules.R` and `parameters_mapping_code_rules.csv`; the bcfishpass side at `smnorris/bcfishpass@620dbe4` (`load_streams_mapping_code.sql`, `load_streams_access.sql`). The match percentages are not restated here: the 2026-05 figures this file once carried were superseded and are in `provincial_parity_2026_05_25.md` and `bcfishpass_parity.md`. The diagnostic recipe was not re-run) · **Issues:** #124, #135, #152, #154, #175, #187, #197 · **Produced by:** `R/lnk_compare_mapping_code.R`, `data-raw/wsg_compare.R` (`wsg_compare_mapping_code()`), `data-raw/study_area_compare.R`

How the per-segment, per-species `mapping_code_<sp>` that link persists is compared with bcfishpass's, and how a disagreement is diagnosed. How the codes are built is `RUNBOOK.md` §4.

## The code being compared

`mapping_code_<sp>` is a semicolon-token compound, `{ACCESS|SPAWN|REAR|""};{NONE|DAM|MODELLED|ASSESSED|REMEDIATED}[;INTERMITTENT]`: the species' habitat label, the most relevant human-made barrier downstream and an intermittent-stream flag. bcfishpass builds it in `load_streams_mapping_code.sql` for eight species (`mapping_code_bt`, `_ch`, `_cm`, `_co`, `_pk`, `_sk`, `_st`, `_wct`) and a `mapping_code_salmon` aggregate that link has no counterpart for. Token 1 is `ACCESS` when the species' barriers are all upstream and neither spawning nor rearing is above zero, `SPAWN` where spawning is above zero (it wins over rearing, and fires whether or not the segment is accessible), `REAR` where rearing alone is above zero. Token 2 is set only on an accessible segment.

**The barrier token is rules.** Since 0.95.0 link's second token comes from a bundle's `parameters_mapping_code_rules.csv`, rows in `precedence` order per residence, first match wins (`default` and `bcfishpass` declare the same file; a bundle that declares none reads the package copy):

| residence | precedence order |
|---|---|
| resident | `REMEDIATED` (`any_remed`), `DAM` (`any_dam_resident`: the next barrier down is a dam), `ASSESSED` (`any_anth & any_pscis & !any_dam_resident`), `MODELLED` (`any_anth & !any_pscis & !any_dam_resident`), `NONE` |
| anadromous | `REMEDIATED`, `DAM` (`any_dam_anadr`: any dam downstream), `ASSESSED` (`any_pscis`), `MODELLED` (`any_anth`), `NONE` |

These are the two `case` chains of `load_streams_mapping_code.sql` (`mcbi_r` and `mcbi_a`), and the shipped rows of both bundles are identical (checked). The five aliases are read from `streams_access`: `any_anth` is `has_barriers_anthropogenic_dnstr`, `any_pscis` `has_barriers_pscis_dnstr`, `any_dam_resident` `dam_dnstr_ind`, `any_dam_anadr` `has_barriers_dams_dnstr`, `any_remed` `remediated_dnstr_ind`; a missing column or an NA cell reads FALSE, except that `any_dam_resident` falls back to `has_barriers_dams_dnstr` and `any_remed` to `has_remediated_dnstr` where `dam_dnstr_ind` or `remediated_dnstr_ind` is absent (`R/lnk_mapping_code_rules.R`). Which species read which chain follows the bundle's `residence` column of `dimensions.csv`.

## How the comparison is made

`lnk_compare_mapping_code(conn, aoi, cfg)` diffs link's persisted `<persist_schema>.streams_mapping_code` against the reference for one group and returns one row per species: `wsg`, `species`, `total_segs`, `match_pct`, `n_diffs`, `top_pattern` (the commonest `link | reference` mismatch) and `top_pattern_count`. It reads only.

- **Reference.** By default the local snapshot `fresh.streams_vw_bcfp`, loaded by `data-raw/snapshot_bcfp.sh` from bcfishpass's published output, so the compare is one local join on `conn`. Passing `conn_ref`, a connection to the live bcfishpass database, diffs against `bcfishpass.streams_mapping_code` instead (the older path, kept for compatibility).
- **Join.** link's `id_segment` is a local surrogate and bcfishpass's is `segmented_stream_id`, so segments join on `blue_line_key` and the segment-start `downstream_route_measure` rounded to 3 decimals (robust to float drift, deterministic where both sides share the segmentation). link's position columns come from `<persist_schema>.streams` joined on the full key `(id_segment, watershed_group_code)`: `id_segment` alone fans a group out across every group sharing the id. The join is an inner join on exact keys, so a piece with no counterpart drops out and a finer link segmentation lowers the joined count rather than the match; before the break positions were aligned (`bcfp_segmentation_parity.md`) PARS BT joined 43,600 of link's 97,538 segments.
- **Species compared.** The `mapping_code_<sp>` columns present on the reference and active on link's side in the group (at least one non-empty token), because link writes `""` for a species the group does not model where the reference writes NULL. A reference with no rows for the group returns NA statistics with a warning; a non-empty reference with no overlapping keys stops with an alignment error.
- **Callers.** `lnk_compare_run(mapping_code = TRUE)` calls it after the pipeline (`bcfishpass_comparison.md`); `data-raw/study_area_compare.R` runs it per group for a study-area run, through `wsg_compare_mapping_code()` in `data-raw/wsg_compare.R`.

The per-species views that carry `mapping_code` into QGIS are built by `data-raw/build_species_views.R` (`<schema>.streams_<sp>_vw`, and with `--bcfp` the sibling `streams_<sp>_bcfp_vw` in bcfishpass's shape); the persisted tables behind them are `streams_access`, `streams_mapping_code` and the `streams_habitat_long_vw` view (`RUNBOOK.md` §1).

## Where it stands

A run's compare is read from the parity records, not here: `provincial_parity_2026_05_25.md` is the first tunnel-free study-area score (50 groups, median 99.66 % after the recompute), and `bcfishpass_parity.md` carries the latest closure's agreement (17 groups, moved -0.06 to +0.05 points between 0.66.6 and the gate that followed it). Two input facts about the reference matter when reading any disagreement:

- **`remediated_dnstr_ind`.** bcfishpass's clause once required `pscis_status = 'REMEDIATED' AND pscis_status = 'PASSABLE'`, which is never true, so the reference emitted `DAM`, `MODELLED` or `ASSESSED` where link correctly emitted `REMEDIATED`. It was corrected upstream in May 2026 (bcfishpass issue 891, one-line fix 892); the clause at the pinned commit reads `pscis_status = 'REMEDIATED' AND barrier_status = 'PASSABLE'`. A reference loaded before the correction still shows the old pattern.
- **Cross-group downstream barriers.** `dam_dnstr_ind` is computed province-wide in bcfishpass. link reads the persisted barriers of downstream groups (`<persist_schema>.barriers`, unified across groups), so a group below Peace dams carries them; before that table existed PARS BT matched 60.64 % and afterwards 98.63 %, the change that closed the cross-group gap.

## Diagnosing a group's disagreement

1. **Pull the pattern distribution.** `lnk_compare_mapping_code()` gives each species' commonest mismatch; the full list is the grouped counts of `link | reference` pairs from the joined frame.
2. **Group the patterns by what differs.**
   - Token 2 only (`ACCESS;NONE | ACCESS;MODELLED`): the barrier source differs.
   - Token 2 stronger on the reference (`ACCESS;NONE | ACCESS;DAM`, `ACCESS;ASSESSED | ACCESS;DAM`): link is missing a barrier downstream.
   - Token 1 only (`ACCESS | SPAWN`, `REAR | SPAWN`): habitat classification differs at the segment (break position, eligibility).
   - Link has a token and the reference is empty (or the reverse): one side sees the species blocked or absent.
3. **Match the theme to a cause.**

   | Theme | Likely cause |
   |---|---|
   | link `NONE` or `ASSESSED`, reference `DAM` | a dam downstream of another group is not in link's barriers, or the dams table differs |
   | link `ASSESSED`, reference `MODELLED` | PSCIS and modelled crossings sit at different network positions (the crossing pick, `research/crossing_snap.md`) |
   | token 1 `ACCESS` against `SPAWN` or `REAR` | habitat classification differs per segment, usually where the two networks break differently |
   | token 1 empty on one side | blocked-or-absent: presence expansion (`lnk_presence()`) or a barrier-filter difference |
4. **Check the suspected cause on both sides.** For a dam theme, count `dam_dnstr_ind` on each side's `streams_access`, read the `barriers_dams_dnstr` arrays, and look the dam ids up in `barriers_dams` for their groups: ids in another group than the one tested are a cross-group case.
5. **Fix it or record it.** A cause inside link's scope becomes an issue and a patch; a limit of the method is noted for that family of groups and the compare carries on. Join rows on position, never on `id_segment`, when comparing by hand.

## Open

The integer `access_<sp>` codes are a sibling parity surface with no document of their own; comparing them separates access logic from habitat logic. A token-by-token breakdown (token 1 against token 2 mismatches) would sharpen the match percentage; the function reports only the commonest mismatch.
