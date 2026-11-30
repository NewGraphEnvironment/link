#' Roll up per-(WSG, species) length metrics from persisted state
#'
#' Reusable, predicate-driven roll-up over link's persisted per-species
#' tables. For each species it joins `<schema>.streams` (length + edge
#' type) to `<schema>.streams_habitat_<sp>` (spawning / rearing flags)
#' and **left-joins** `<schema>.streams_access` (per-species
#' `access_<sp>` code) on the full PK `(id_segment,
#' watershed_group_code)` (#203), exposes the three species-varying
#' inputs under **generic aliases** — `access` (int: -9 absent / 0
#' blocked / 1 modelled / 2 observed), `spawning`, `rearing` (bool) —
#' then aggregates by `(watershed_group_code, species_code)`.
#'
#' The `streams_access` join is a LEFT join: access is optional metadata
#' for a length roll-up. When a segment has no `streams_access` row
#' (access not yet built for the WSG), `access` is `NULL` and
#' `accessible_km` is `NA` (a filtered sum over no rows) — build it via
#' `lnk_pipeline_run(mapping_code = TRUE)` (or the unconditional access
#' phase). Length is never dropped by a missing access row, so the
#' habitat metrics (`spawning_km`, `rearing_km`) are unaffected.
#'
#' Each row also carries `waterbody` (`"lake"`, `"wetland"` or `"stream"`):
#' the polygon the line sits in, by `waterbody_key` against the polygon
#' tables fresh's lake and wetland rules read. Lakes and reservoirs
#' (`fwa_lakes_poly`, `fwa_manmade_waterbodies_poly`) are `"lake"`,
#' wetlands (`fwa_wetlands_poly`) `"wetland"`, and river polygons or no
#' polygon `"stream"`. The three partition the network. A lake's
#' centreline km and its polygon hectares describe the same water and are
#' never added together.
#'
#' Each row also carries `connection` (bool): a line in a lake polygon on
#' FWA edge type 1450 ("connection"), the connector lines that join each
#' tributary mouth to the lake's main-flow line. fresh keeps them in
#' `rearing`, where they connect inlet rearing to the lake, but they trace
#' a join rather than a flow path, so habitat km leave them out and state
#' them apart. The default `rearing_km` is every line flagged `rearing`
#' except connection lines, and `rearing_lake_connection_km` carries those
#' (0 where there are none), so the two sum to the flag total (to
#' rounding; `rearing_km` is `NA`, not 0, in a group whose only rearing is
#' connection lines). [lnk_compare_rollup()] reads the same split, and there
#' `rearing_stream_km + rearing_lake_km + rearing_wetland_km` equals
#' `rearing_km`; see the examples.
#'
#' Because the per-species columns are aliased to fixed names, the
#' `metrics` SQL is written **once**, species-agnostic — mirroring
#' `fresh::frs_aggregate()`'s `metrics` / `where` shape. Adding a species
#' is a `species` vector edit, not a query edit.
#'
#' This is a **flat per-WSG `GROUP BY`** — it sums whole-WSG length by
#' `(watershed_group_code, species_code)`. It is distinct from
#' [lnk_aggregate()] / [fresh::frs_aggregate()], which roll habitat up the
#' network *upstream of individual crossings* (point-based traversal). Use
#' this for WSG totals; use those for per-crossing upstream summaries.
#'
#' `accessible_km` sums `access IN (1, 2)` — link's per-species access
#' model on `streams_access`, the number validated against the
#' tunnel-free bcfp reference in `data-raw/parity_crosssection.R`
#' (accessible + spawning + rearing, 8 species x 11 WSGs). It
#' deliberately does **not** use the
#' `accessible` boolean on `streams_habitat_<sp>`, which carries
#' different (pre-gating) semantics and diverges from the access model
#' (MORR coho: 3424 km vs the validated 3330 km).
#'
#' The default also splits `accessible_km` in two by the access code:
#' `accessible_observed_km` (`access = 2`, the species recorded upstream of
#' the segment) and `accessible_unobserved_km` (`access = 1`, accessible
#' with no record upstream). Both sum over the same rows as `accessible_km`,
#' so all three are `NA` together where access is not built, a part is 0
#' where accessible rows exist but none carry its code, and
#' `accessible_observed_km + accessible_unobserved_km` equals
#' `accessible_km` to the 0.01 km each column is rounded to. bcfishpass
#' reports the same split as `length_naturallyaccessible_obsrvd_<sp>` and
#' `length_naturallyaccessible_model_<sp>`. Which records count, and where
#' code 2 ends relative to a species' top record, are the access walk's rules
#' (see `RUNBOOK.md`), not this function's.
#'
#' @param conn A [DBI::DBIConnection-class] object (from [lnk_db_conn()]).
#' @param aoi Watershed group code (e.g. `"MORR"`). Uppercase 3-5 letters.
#' @param species Character vector of species codes (e.g. `c("CO","BT")`).
#'   Each must name existing `<schema>.streams_habitat_<sp>` and
#'   `<schema>.streams_access.access_<sp>`. Restricted to alpha
#'   characters — interpolated into identifiers, so validated to make
#'   SQL injection structurally impossible.
#' @param schema Persist schema holding `streams`, `streams_access`,
#'   `streams_habitat_<sp>`. Default `"fresh"`. Validated against the SQL
#'   identifier whitelist.
#' @param metrics Named character vector: names are output columns,
#'   values are SQL aggregate expressions over the generic aliases
#'   `length_metre`, `edge_type`, `waterbody`, `connection`, `access`,
#'   `spawning`, `rearing`. Default emits
#'   `accessible_km`, its split `accessible_observed_km` (access 2) and
#'   `accessible_unobserved_km` (access 1), `spawning_km`, `rearing_km`
#'   (lines flagged `rearing`,
#'   lake connection lines left out) and `rearing_lake_connection_km` (the
#'   connection lines flagged `rearing`). Raw SQL — trusted caller input,
#'   like `frs_aggregate()`.
#' @param where Character or `NULL`. Optional SQL predicate applied to the
#'   per-species rows before aggregation (aliases available). Default
#'   `NULL`.
#'
#' @return A data.frame with one row per `(wsg, species)` and one column
#'   per metric. Columns: `wsg`, `species`, then `names(metrics)`.
#'
#' @examples
#' \dontrun{
#' conn <- lnk_db_conn()
#' # Coho accessible / spawning / rearing km for Morice, from persisted state.
#' lnk_rollup_wsg(conn, aoi = "MORR", species = "CO")
#'
#' # Rearing km by the polygon the line sits in (stream / lake / wetland);
#' # lake connection lines are in none of them, as in the default.
#' lnk_rollup_wsg(conn, aoi = "MORR", species = "CO",
#'   metrics = c(
#'     rearing_stream_km =
#'       "sum(length_metre) FILTER (WHERE rearing AND waterbody = 'stream') / 1000",
#'     rearing_lake_km = paste(
#'       "sum(length_metre) FILTER (WHERE rearing AND waterbody = 'lake'",
#'       "AND NOT connection) / 1000"),
#'     rearing_wetland_km =
#'       "sum(length_metre) FILTER (WHERE rearing AND waterbody = 'wetland') / 1000"))
#'
#' # Spawning and rearing km split by whether the species is recorded
#' # upstream (access 2) or not (access 1).
#' lnk_rollup_wsg(conn, aoi = "MORR", species = "CO",
#'   metrics = c(
#'     spawning_observed_km =
#'       "sum(length_metre) FILTER (WHERE spawning AND access = 2) / 1000",
#'     spawning_unobserved_km =
#'       "sum(length_metre) FILTER (WHERE spawning AND access = 1) / 1000",
#'     rearing_observed_km = paste(
#'       "sum(length_metre) FILTER (WHERE rearing AND NOT connection",
#'       "AND access = 2) / 1000"),
#'     rearing_unobserved_km = paste(
#'       "sum(length_metre) FILTER (WHERE rearing AND NOT connection",
#'       "AND access = 1) / 1000")))
#'
#' # Custom metric: count accessible segments per species.
#' lnk_rollup_wsg(conn, aoi = "MORR", species = c("CO", "BT"),
#'   metrics = c(n_accessible = "COUNT(*) FILTER (WHERE access IN (1, 2))"))
#' }
#'
#' @family compare
#' @seealso [lnk_compare_rollup()], [lnk_aggregate()],
#'   [fresh::frs_aggregate()]
#' @export
# nolint start: indentation_linter
lnk_rollup_wsg <- function(conn, aoi, species,
                           schema = "fresh",
                           metrics = c(
                             accessible_km =
                               "round(sum(length_metre) FILTER (WHERE access IN (1, 2))::numeric / 1000, 2)", # nolint: line_length_linter
                             accessible_observed_km =
                               "round(sum(CASE WHEN access = 2 THEN length_metre ELSE 0 END) FILTER (WHERE access IN (1, 2))::numeric / 1000, 2)", # nolint: line_length_linter
                             accessible_unobserved_km =
                               "round(sum(CASE WHEN access = 1 THEN length_metre ELSE 0 END) FILTER (WHERE access IN (1, 2))::numeric / 1000, 2)", # nolint: line_length_linter
                             spawning_km =
                               "round(sum(length_metre) FILTER (WHERE spawning)::numeric / 1000, 2)", # nolint: line_length_linter
                             rearing_km =
                               "round(sum(length_metre) FILTER (WHERE rearing AND NOT connection)::numeric / 1000, 2)", # nolint: line_length_linter
                             rearing_lake_connection_km =
                               "round(COALESCE(sum(length_metre) FILTER (WHERE rearing AND connection), 0)::numeric / 1000, 2)" # nolint: line_length_linter
                           ),
                           where = NULL) {
  stopifnot(
    inherits(conn, "DBIConnection"),
    is.character(aoi), length(aoi) == 1L, nzchar(aoi),
    grepl("^[A-Z]{3,5}$", aoi),
    is.character(species), length(species) >= 1L, all(nzchar(species)),
    # Species suffix is interpolated into `streams_habitat_<sp>` and
    # `access_<sp>`; alpha-only makes injection structurally impossible.
    all(grepl("^[A-Za-z]+$", species)),
    is.character(schema), length(schema) == 1L,
    grepl("^[a-z_][a-z0-9_]*$", schema),
    is.character(metrics), length(metrics) >= 1L,
    !is.null(names(metrics)), all(nzchar(names(metrics))),
    is.null(where) || (is.character(where) && length(where) == 1L)
  )

  sql <- .lnk_rollup_wsg_sql(
    conn = conn, aoi = aoi, species = species,
    schema = schema, metrics = metrics, where = where)
  DBI::dbGetQuery(conn, sql)
}


# ---------------------------------------------------------------------------
# Internal helpers
# ---------------------------------------------------------------------------

#' Build the per-(WSG, species) roll-up SQL.
#'
#' Split out from [lnk_rollup_wsg()] so the query text is unit-testable
#' without a live connection (arg validation happens in the exported fn).
#'
#' @noRd
.lnk_rollup_wsg_sql <- function(conn, aoi, species, schema, metrics, where) {
  aoi_lit <- DBI::dbQuoteLiteral(conn, aoi)

  per_species <- paste(vapply(species, function(sp) {
    sp_lit <- DBI::dbQuoteLiteral(conn, toupper(sp))
    sprintf(
      "SELECT %s AS species_code, s.watershed_group_code,
              s.length_metre, s.edge_type, %s AS waterbody,
              %s AS connection,
              a.access_%s AS access, h.spawning, h.rearing
         FROM %s.streams s
         JOIN %s.streams_habitat_%s h
           ON s.id_segment = h.id_segment
          AND s.watershed_group_code = h.watershed_group_code
         LEFT JOIN %s.streams_access a
           ON s.id_segment = a.id_segment
          AND s.watershed_group_code = a.watershed_group_code
         %s
        WHERE s.watershed_group_code = %s",
      sp_lit, .lnk_sql_waterbody_class(), .lnk_sql_lake_connection(),
      tolower(sp),
      schema, schema, tolower(sp), schema, .lnk_sql_waterbody_join(), aoi_lit)
  }, character(1)), collapse = "\n      UNION ALL\n      ")

  cols_metric <- paste(
    sprintf("%s AS %s", unname(metrics), names(metrics)),
    collapse = ",\n         ")

  where_clause <- if (!is.null(where)) paste("\n     WHERE", where) else ""

  sprintf(
    "SELECT watershed_group_code AS wsg,
         species_code AS species,
         %s
    FROM (
      %s
    ) per_species%s
    GROUP BY watershed_group_code, species_code
    ORDER BY species_code",
    cols_metric, per_species, where_clause)
}
# nolint end: indentation_linter


#' Which polygon a stream line sits in: lake, wetland or stream
#'
#' One rule for every rollup (#310). A line is assigned by its
#' `waterbody_key` against the polygon tables fresh's L / W rules read:
#' `fwa_lakes_poly` and `fwa_manmade_waterbodies_poly` (reservoirs) are
#' `"lake"`, `fwa_wetlands_poly` `"wetland"`, anything else (river
#' polygons, no polygon) `"stream"`. Not edge type, and not
#' `fwa_waterbodies`, which has no row for about 23,000 km of lines in
#' lake, wetland and reservoir polygons (province-wide, 2026-10-07). The
#' three tables share no key, so the join cannot fan out. Expects the
#' streams table aliased `s`; the join adds `wb`.
#'
#' @noRd
.lnk_sql_waterbody_join <- function() {
  paste("LEFT JOIN (",
        "SELECT DISTINCT waterbody_key, 'lake' AS waterbody",
        "FROM whse_basemapping.fwa_lakes_poly",
        "UNION ALL SELECT DISTINCT waterbody_key, 'lake'",
        "FROM whse_basemapping.fwa_manmade_waterbodies_poly",
        "UNION ALL SELECT DISTINCT waterbody_key, 'wetland'",
        "FROM whse_basemapping.fwa_wetlands_poly",
        ") wb ON wb.waterbody_key = s.waterbody_key")
}

#' The waterbody class of a line, as SQL (see .lnk_sql_waterbody_join())
#'
#' @noRd
.lnk_sql_waterbody_class <- function() {
  "COALESCE(wb.waterbody, 'stream')"
}

#' Is a line a lake connection line? As SQL (#317)
#'
#' FWA connection lines (edge 1450, "Construction line, connection") join
#' each tributary mouth to a lake's main-flow line (1200). They trace a
#' join, not a flow path, so a lake's line km would grow with its
#' tributary count: Adams Lake (ADMS) holds 62.8 km of 1200 and 148.8 km
#' of 1450. They stay in fresh's `rearing` flag, where they join inlet
#' rearing to the lake for `cluster_rearing`, and the rollups report them
#' apart (`rearing_lake_connection_km`), out of `rearing_km`. Lake and
#' reservoir polygons only; no 1450 line lies in a wetland polygon
#' (province-wide, 2026-10-08). Connectors only: 1400 ("other flow / inferred connection") is
#' a construction flow line and stays in the km, like 1200 / 1300;
#' 1410 (network connector) does not occur in lake polygons. Never NULL:
#' a NULL edge type would otherwise drop a line from both `NOT connection`
#' and `connection` sums. Expects the streams table aliased `s` and
#' [.lnk_sql_waterbody_join()]'s `wb`.
#'
#' @noRd
.lnk_sql_lake_connection <- function() {
  sprintf("COALESCE(%s = 'lake' AND s.edge_type = 1450, FALSE)",
          .lnk_sql_waterbody_class())
}

#' Lake and reservoir polygons, for lake hectares (#310 decision 5)
#'
#' Reservoirs count as lakes. fresh's rule compiler reads both tables
#' (`.frs_waterbody_tables("L")`), so reservoir lines reach `rearing` and
#' `rearing_lake_km`, and since fresh 0.57.0 its `lake_rearing` bucket reads
#' both too, with the rule's `lake_ha_min` on each (link#511), so lake
#' hectares include reservoirs flagged `lake_rearing`. The two tables'
#' waterbody keys do not overlap.
#'
#' @noRd
.lnk_sql_lake_polys <- function() {
  paste("(SELECT waterbody_key, area_ha FROM whse_basemapping.fwa_lakes_poly",
        "UNION ALL",
        "SELECT waterbody_key, area_ha",
        "FROM whse_basemapping.fwa_manmade_waterbodies_poly)")
}
