# Study areas: funders, and the two scopes that get conflated

**Verified:** 2026-11-29 (the counts below were re-measured on the local fwapg; field scope, model scope and funders were not re-checked, and are as read on 2026-08-31) [Only the 246 and 241 counts were re-measured; the 96/125/119 and 4.49M/2.56M figures were not.] · **Issues:** link#256, link#259 · **Produced by:** reading each project's area-of-interest layer against `whse_basemapping.fwa_watershed_groups_poly` on 2026-08-31; `lnk_wsg_resolve()` over `fresh::frs_wsg_outlets()` on 2026-11-29.

Assembled 2026-08-31 by reading each GIS project's own AOI layer against
`whse_basemapping.fwa_watershed_groups_poly` — "not invented" — which is why it
is worth keeping rather than re-deriving.

**Not to be confused with `research/study_areas.md`, which is GENERATED** by
`data-raw/study_area_buckets.R --write` and will be overwritten. This file is
hand-maintained.

## Only Peace is FWCP

These were called "the 3 FWCP study areas" for a long time. That is wrong, and
the error propagated into `research/`, `NEWS.md` and a planning archive before
it was caught.

**Peace is FWCP. Fraser and Skeena are HCTF** (Habitat Conservation Trust
Foundation, provincial). The names of the projects' own repositories corroborate it (the Peace project's carries `fwcp`, the 2026 Skeena and Fraser proposal's carries `hctf`).

## Two different scopes — do not conflate

This cost an hour on 2026-08-31.

- **FIELD scope** — the WSGs a GIS/Mergin project's AOI covers, i.e. where crews
  collected data. Lives in the GIS project's `project.yml`, in the infrastructure repository, as
  `watershed_groups`.
- **MODEL scope** — the WSGs a report analyses. Lives in each
  `fish_passage_*_reporting` repo as `wsg_code` (`index.Rmd`) or `wsg <- c(...)`.

They legitimately differ. *"We model the entire FWCP Peace but only put the
GIS project's WSGs in the GIS"* — Peace field = 8, model = 16.

| area | funder | field (GIS `project.yml`) | model (reporting repo) |
|---|---|---|---|
| Peace | **FWCP** | 8: CARP CRKD NATR PARA PARS PCEA PINE UPCE | 16: + FINA FINL FIRE FOXR INGR LOMI MESI OSPK TOOD UOMI |
| Fraser | **HCTF** | 10: BOWR COTR FRAN LCHL LSAL MORK NECR TABR UFRA WILL | 8 (reporting repo omits BOWR, COTR — may be stale) |
| Skeena | **HCTF** | *no `project.yml` yet* — a 2023 Skeena Mergin project exists | 5: BULK MORR ZYMO KISP KLUM (stable 2024 and 2025) |
| Columbia / nelson | ? | 3: KOTL LARL SLOC | — |
| hornby_2026 | ? | **not recorded** — no AOI layer to read | — |

## Scope numbers that matter

- **BC has 246 watershed groups; 241 are modelable under the `default` config**
  (`lnk_wsg_resolve()` over `fresh::frs_wsg_outlets()`, 2026-11-29). Scope was decided
  as all modelable groups in #256, which counted 217 on 2026-08-31; the difference from 241
  is not traced here (the presence tables and the species the bundles model have changed
  since).
- As read 2026-08-31 (not re-measured): 96 focal groups (93 persisted plus the Columbia
  trio) gave a closure of 125 and 119 modelable, six dropping on species presence (LEUT,
  LFRT, LKEC, LNRS, MFRT, UFRT, none holding a dam). All-BC was 4.49M source segments
  against 2.56M for that 119, **1.76×**.

## How closure and order are derived

`lnk_wsg_resolve()` → `fresh::frs_wsg_drainage()` (fresh >= 0.33.0).

**Never hand-roll this from `wscode_ltree` ancestry.** A single ltree cannot
order two groups on one stem, and the shallowest code appearing anywhere in a
group can come from a polygon sliver — see `RUNBOOK.md` §8b and §8c.

Buckets are derived, not chosen: `data-raw/study_area_buckets.R` (union-find
over per-WSG closures, then greedy LPT by finish time) writes
`research/study_areas.md`. Measured minutes, not segment counts, are the packing weight when a minutes schema is given ([`study_area_run.md`](study_area_run.md), "How hosts are packed").
