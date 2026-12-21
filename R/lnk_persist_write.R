#' Persist per-WSG output into the province-wide habitat tables
#'
#' The write half of the persist family, beside [lnk_persist_init()], which
#' creates the tables (named `lnk_pipeline_persist()` before 0.95.0,
#' link#177).
#'
#' Copies the per-WSG staging tables (`<schema>.streams`,
#' `<schema>.streams_habitat`) from the working schema into the
#' persistent province-wide tables (`<persist_schema>.streams`,
#' `<persist_schema>.streams_habitat_<sp>`, one per species), and, where
#' the working schema holds them, its barriers, overrides, access,
#' mapping-code and near-river tables and its PSCIS placement
#' (`<persist_schema>.pscis`, with `match_source` `snap` or `xref`). Wide-per-
#' species pivot — fresh's long-format `streams_habitat` (one row per
#' segment-species) becomes one row per segment in each per-species
#' table.
#'
#' Idempotent: each call DELETEs all rows for the given AOI before
#' INSERTing the fresh ones, so re-running a WSG cleanly replaces its
#' data without affecting other WSGs.
#'
#' Column projection is driven by `cols_streams` + `cols_habitat` (named
#' vectors at the top of `R/lnk_persist_init.R`) — single source of
#' truth shared with [lnk_persist_init()].
#'
#' Call after [lnk_pipeline_connect()] in the per-WSG orchestrator,
#' before computing any rollup queries that should reflect the final
#' per-species classification.
#'
#' @param conn DBI connection.
#' @param aoi Watershed group code (e.g. `"LRDO"`).
#' @param cfg An `lnk_config` object with `cfg$pipeline$schema` set.
#' @param species Character vector of species codes to persist. Should
#'   match what `lnk_persist_init()` was called with — typically
#'   [lnk_pipeline_species()] output for the AOI. Empty for a group where
#'   only species the bundle pauses are present: no habitat table is
#'   written, and the other tables are replaced as usual.
#' @param schema Working schema (per-WSG staging). Default
#'   `paste0("working_", tolower(aoi))`.
#'
#' @return `conn` invisibly.
#' @export
lnk_persist_write <- function(conn, aoi, cfg, species,
                              schema = paste0("working_", tolower(aoi))) {
  if (!is.character(aoi) || length(aoi) != 1L || !nzchar(aoi)) {
    stop("aoi must be a single non-empty WSG code", call. = FALSE)
  }
  if (!inherits(cfg, "lnk_config")) {
    stop("cfg must be an lnk_config object", call. = FALSE)
  }
  # Empty is a group where only paused species are present (#432): its
  # streams, barriers, overrides, access and mapping-code rows are replaced
  # and no habitat table is written.
  if (!is.character(species)) {
    stop("species must be a character vector", call. = FALSE)
  }

  tn <- .lnk_table_names(cfg)
  aoi_lit <- .lnk_quote_literal(aoi)

  # The working pscis table's columns (link#529), read before any table is
  # touched: one missing a placement column other than match_source is refused
  # here, before this function deletes anything, since nothing wraps its
  # statements in one transaction. No rows: the working schema has no pscis.
  pscis_have <- DBI::dbGetQuery(conn, sprintf(
    "SELECT column_name FROM information_schema.columns
      WHERE table_schema = %s AND table_name = 'pscis';",
    DBI::dbQuoteString(conn, schema)
  ))$column_name
  pscis_cols <- names(cols_pscis)
  pscis_missing <- if (length(pscis_have) > 0L) {
    setdiff(pscis_cols, c(pscis_have, "match_source"))
  } else character(0)
  if (length(pscis_missing) > 0L) {
    stop(sprintf(
      "%s.pscis lacks the placement column(s) %s; rebuild the group",
      schema, paste(pscis_missing, collapse = ", ")), call. = FALSE)
  }

  # ----- streams -----
  streams_cols <- paste(names(cols_streams), collapse = ", ")
  .lnk_db_execute(conn, sprintf(
    "DELETE FROM %s WHERE watershed_group_code = %s",
    tn$streams, aoi_lit))
  .lnk_db_execute(conn, sprintf(
    "INSERT INTO %s (%s) SELECT %s FROM %s.streams",
    tn$streams, streams_cols, streams_cols, schema))

  # ----- per-species streams_habitat_<sp> -----
  # Long-format working schema has `species_code` column; persistent
  # wide-per-species tables don't. Drop species_code from the SELECT
  # projection.
  habitat_cols <- paste(names(cols_habitat), collapse = ", ")
  for (sp in species) {
    sp_table <- tn$habitat_for(sp)
    sp_lit <- .lnk_quote_literal(sp)
    .lnk_db_execute(conn, sprintf(
      "DELETE FROM %s WHERE watershed_group_code = %s",
      sp_table, aoi_lit))
    .lnk_db_execute(conn, sprintf(
      "INSERT INTO %s (%s)
       SELECT %s FROM %s.streams_habitat WHERE species_code = %s",
      sp_table, habitat_cols, habitat_cols, schema, sp_lit))
  }

  # ----- barriers -----
  # Unified province-wide barriers (link#152). Per-WSG slice copied
  # from working <schema>.barriers (built by lnk_barriers_unify) into
  # <persist_schema>.barriers via the same DELETE-WHERE-WSG + INSERT
  # idiom. Cross-WSG dnstr queries (e.g. PARS BT through dams in
  # PCEA/UPCE) resolve correctly once all WSGs have written their
  # slice.
  #
  # Probe for <schema>.barriers — only copy if lnk_barriers_unify has
  # produced it. Older orchestrators that don't yet call unify keep
  # the existing streams-only persistence behaviour.
  barriers_present <- nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM information_schema.tables
      WHERE table_schema = %s AND table_name = 'barriers'
      LIMIT 1;",
    DBI::dbQuoteString(conn, schema)
  ))) > 0L
  if (barriers_present) {
    barriers_table <- paste0(tn$schema, ".barriers")
    barriers_cols <- paste(names(cols_barriers), collapse = ", ")
    .lnk_db_execute(conn, sprintf(
      "DELETE FROM %s WHERE watershed_group_code = %s",
      barriers_table, aoi_lit))
    .lnk_db_execute(conn, sprintf(
      "INSERT INTO %s (%s) SELECT %s FROM %s.barriers",
      barriers_table, barriers_cols, barriers_cols, schema))
  }

  # ----- pscis (link#529) -----
  # Where link placed each PSCIS assessment: <schema>.pscis, built by
  # .lnk_pipeline_pscis_build(), copied by the same DELETE-WHERE-WSG +
  # INSERT idiom, only when the working table exists. Its columns were read
  # from the catalog at the top: a working table built before match_source
  # existed (a kept base the variants harness re-persists) gets match_source
  # NULL.
  if (length(pscis_have) > 0L) {
    pscis_table <- paste0(tn$schema, ".pscis")
    pscis_select <- ifelse(
      pscis_cols == "match_source" & !pscis_cols %in% pscis_have,
      "NULL::text AS match_source", pscis_cols)
    .lnk_db_execute(conn, sprintf(
      "DELETE FROM %s WHERE watershed_group_code = %s",
      pscis_table, aoi_lit))
    .lnk_db_execute(conn, sprintf(
      "INSERT INTO %s (%s)
       SELECT %s
       FROM %s.pscis
       WHERE watershed_group_code = %s",
      pscis_table, paste(pscis_cols, collapse = ", "),
      paste(pscis_select, collapse = ", "), schema, aoi_lit))
  }

  # ----- barrier_overrides (link#200) -----
  # Per-(segment x species) observation/habitat skip list. Working
  # <schema>.barrier_overrides (built by lnk_barrier_overrides in
  # lnk_pipeline_prepare) carries (blue_line_key, downstream_route_measure,
  # species_code) only — add the AOI as watershed_group_code in the SELECT.
  # Persisted province-wide so barriers_<sp>_access can anti-join it for
  # natural barriers in any WSG a downstream walk crosses. Probe-gated like
  # barriers above.
  overrides_present <- nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM information_schema.tables
      WHERE table_schema = %s AND table_name = 'barrier_overrides'
      LIMIT 1;",
    DBI::dbQuoteString(conn, schema)
  ))) > 0L
  # An override or evidence row persists only beside a natural barrier row this
  # group holds (link#386): the working tables cover the whole of every line
  # the group touches, and a gradient barrier on a segment another group owns
  # is held by that group alone (lnk_barriers_unify()), so its lift is too.
  # Matched by line and within 1 m, because overrides sit at a barrier's
  # rounded measure: never by the owner of the rounded position, which can fall
  # on the neighbour's side of a group boundary.
  held_filter <- if (barriers_present) .lnk_sql_override_held(schema, "o")
  if (overrides_present) {
    overrides_table <- paste0(tn$schema, ".barrier_overrides")
    overrides_cols <- paste(names(cols_barrier_overrides), collapse = ", ")
    # SELECT projection: WSG is the literal AOI (working table lacks it);
    # the other three come straight from the working override table.
    overrides_select <- vapply(names(cols_barrier_overrides), function(col) {
      if (col == "watershed_group_code") paste0(aoi_lit, "::varchar(4)")
      else col
    }, character(1))
    .lnk_db_execute(conn, sprintf(
      "DELETE FROM %s WHERE watershed_group_code = %s",
      overrides_table, aoi_lit))
    .lnk_db_execute(conn, sprintf(
      "INSERT INTO %s (%s) SELECT %s FROM %s.barrier_overrides o %s",
      overrides_table, overrides_cols,
      paste(overrides_select, collapse = ", "), schema, held_filter %||% ""))
  }

  # ----- barrier_override_evidence (link#434) -----
  # What each lift rests on: the working table lnk_barrier_overrides wrote
  # beside barrier_overrides, with the AOI added. Probe-gated the same way.
  evidence_present <- nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM information_schema.tables
      WHERE table_schema = %s AND table_name = 'barrier_override_evidence'
      LIMIT 1;",
    DBI::dbQuoteString(conn, schema)
  ))) > 0L
  if (evidence_present) {
    evidence_table <- paste0(tn$schema, ".barrier_override_evidence")
    evidence_cols <- names(cols_barrier_override_evidence)
    evidence_select <- vapply(evidence_cols, function(col) {
      if (col == "watershed_group_code") paste0(aoi_lit, "::varchar(4)")
      else col
    }, character(1))
    .lnk_db_execute(conn, sprintf(
      "DELETE FROM %s WHERE watershed_group_code = %s",
      evidence_table, aoi_lit))
    .lnk_db_execute(conn, sprintf(
      "INSERT INTO %s (%s) SELECT %s FROM %s.barrier_override_evidence o %s",
      evidence_table, paste(evidence_cols, collapse = ", "),
      paste(evidence_select, collapse = ", "), schema, held_filter %||% ""))
  }

  # ----- streams_access (link#187) -----
  # Per-segment per-species access. Working `<schema>.streams_access` is
  # built by lnk_pipeline_access; persist phase copies the per-WSG slice
  # into <persist_schema>.streams_access. Gated by presence — operators
  # who don't run the mapping_code path won't have the working table
  # and we skip cleanly.
  #
  # JOIN to working.streams for watershed_group_code: lnk_pipeline_access
  # writes scalar projection via dbWriteTable which doesn't include the
  # WSG column. Join-back is the simplest way to keep the persist
  # DELETE-WHERE-WSG idiom working without modifying lnk_pipeline_access.
  access_present <- nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM information_schema.tables
      WHERE table_schema = %s AND table_name = 'streams_access'
      LIMIT 1;",
    DBI::dbQuoteString(conn, schema)
  ))) > 0L
  if (access_present) {
    access_table <- paste0(tn$schema, ".streams_access")
    # MUST mirror the DDL column set in lnk_persist_init exactly:
    # base + per-source flags (#196) + per-species. Missing the source
    # flags here was the v0.40.3 bug — DDL had the columns but the INSERT
    # projection didn't populate them, so they stayed NULL and
    # lnk_pipeline_mapping_code's second token defaulted to NONE.
    access_cols_v <- c(cols_streams_access_base,
                       .lnk_cols_streams_access_source_flags(),
                       .lnk_cols_streams_access_per_sp(species))
    access_cols <- paste(names(access_cols_v), collapse = ", ")
    # SELECT projection: pull watershed_group_code from streams (JOIN),
    # everything else from streams_access (a.*-minus-id_segment).
    select_cols <- vapply(names(access_cols_v), function(col) {
      if (col == "watershed_group_code") "s.watershed_group_code"
      else if (col == "id_segment") "a.id_segment"
      else paste0("a.", col)
    }, character(1))
    select_clause <- paste(select_cols, collapse = ", ")
    .lnk_db_execute(conn, sprintf(
      "DELETE FROM %s WHERE watershed_group_code = %s",
      access_table, aoi_lit))
    .lnk_db_execute(conn, sprintf(
      "INSERT INTO %s (%s)
       SELECT %s FROM %s.streams_access a
       JOIN %s.streams s USING (id_segment)
       WHERE s.watershed_group_code = %s",
      access_table, access_cols, select_clause,
      schema, schema, aoi_lit))
  }

  # ----- streams_mapping_code (link#187) -----
  # Same JOIN-back pattern: lnk_pipeline_mapping_code's output has only
  # id_segment + mapping_code_<sp> cols; WSG comes from streams.
  mapping_present <- nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM information_schema.tables
      WHERE table_schema = %s AND table_name = 'streams_mapping_code'
      LIMIT 1;",
    DBI::dbQuoteString(conn, schema)
  ))) > 0L
  if (mapping_present) {
    mapping_table <- paste0(tn$schema, ".streams_mapping_code")
    mapping_cols_v <- c(cols_streams_mapping_code_base,
                        .lnk_cols_streams_mapping_code_per_sp(species))
    mapping_cols <- paste(names(mapping_cols_v), collapse = ", ")
    select_cols <- vapply(names(mapping_cols_v), function(col) {
      if (col == "watershed_group_code") "s.watershed_group_code"
      else if (col == "id_segment") "m.id_segment"
      else paste0("m.", col)
    }, character(1))
    select_clause <- paste(select_cols, collapse = ", ")
    .lnk_db_execute(conn, sprintf(
      "DELETE FROM %s WHERE watershed_group_code = %s",
      mapping_table, aoi_lit))
    .lnk_db_execute(conn, sprintf(
      "INSERT INTO %s (%s)
       SELECT %s FROM %s.streams_mapping_code m
       JOIN %s.streams s USING (id_segment)
       WHERE s.watershed_group_code = %s",
      mapping_table, mapping_cols, select_clause,
      schema, schema, aoi_lit))
  }

  # ----- streams_near_river (#364) -----
  # fresh's classify writes <schema>.streams_habitat_near_river when a rule
  # has a near_river pair, and keeps it (lnk_pipeline_classify() drops a
  # stale one before classify, so it is this build's). The table has no
  # species key, and classify walks only the pairs of the species it
  # classified, so the WSG's rows are replaced pair by pair: a
  # species-subset build keeps the other species' distances. The pairs
  # replaced are every one these species' rules read under either size
  # model (fresh's resolver), not only those the walk returned rows for: a
  # pair that found no river here must still clear the rows an earlier build
  # left, which a re-model may have keyed to other segments, and a group
  # that changed model must clear the other model's pairs. Pairs the walk
  # holds are added too (a classify given another thresholds or method
  # table). Clearing a pair nothing walked this time is harmless: the walk
  # is species-agnostic, so a pair another species also reads comes back
  # from the working rows, and a pair no rule reads is read by nothing.
  near_table <- paste0(tn$schema, ".streams_near_river")
  near_present <- nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM information_schema.tables
      WHERE table_schema = %s AND table_name = 'streams_habitat_near_river'
      LIMIT 1;",
    DBI::dbQuoteString(conn, schema)
  ))) > 0L
  near_sets <- .lnk_near_river_pair_sets(cfg, species, schema, near_present)
  if (length(near_sets) > 0L) {
    .lnk_db_execute(conn, sprintf(
      "DELETE FROM %1$s p
        WHERE p.watershed_group_code = %2$s
          AND (p.measure, p.threshold, p.distance_max) IN (%3$s)",
      near_table, aoi_lit, paste(near_sets, collapse = " UNION ")))
  }
  if (near_present) {
    near_cols <- paste(names(cols_streams_near_river), collapse = ", ")
    .lnk_db_execute(conn, sprintf(
      "INSERT INTO %s (%s)
       SELECT %s FROM %s.streams_habitat_near_river
       WHERE watershed_group_code = %s",
      near_table, near_cols, near_cols, schema, aoi_lit))
  }

  invisible(conn)
}

#' SQL: keep an override or evidence row only beside a natural barrier held
#'
#' A `WHERE EXISTS` on `<schema>.barriers` (the rows the group holds, from
#' [lnk_barriers_unify()]): a GRADIENT, FALLS or SUBSURFACE_FLOW row on the same
#' line within 1 m (link#386). User-definite barriers are never lifted.
#' @param schema Working schema holding `barriers`.
#' @param alias Alias of the override or evidence table in the calling query.
#' @noRd
.lnk_sql_override_held <- function(schema, alias) {
  .lnk_validate_identifier(schema, "schema")
  .lnk_validate_identifier(alias, "alias")
  sprintf(
    "WHERE EXISTS (
       SELECT 1 FROM %1$s.barriers hb
        WHERE hb.blue_line_key = %2$s.blue_line_key
          AND abs(hb.downstream_route_measure - %2$s.downstream_route_measure) < 1
          AND hb.barrier_source IN ('GRADIENT', 'FALLS', 'SUBSURFACE_FLOW'))",
    schema, alias)
}

#' The near_river pairs a build owns, as SQL row sets
#'
#' Every pair the build's species' rules read under either size model
#' (fresh's resolver), plus the pairs the working walk holds (a classify given
#' another thresholds or method table). `NULL` when there are none.
#' @noRd
.lnk_near_river_pair_sets <- function(cfg, species, schema, near_present) {
  near_pairs <- .lnk_near_river_pairs(cfg, c("cw", "mad"), species = species)
  # fresh stores both numbers through its own formatter (.frs_sql_num(),
  # "%.10g"), and the predicate matches them as that text; the same
  # formatter here makes each comparison a literal against itself.
  sql_num <- utils::getFromNamespace(".frs_sql_num", "fresh")
  near_vals <- if (nrow(near_pairs) > 0L) {
    paste(sprintf("(%s, %s::double precision, %s::double precision)",
                  vapply(near_pairs$measure, .lnk_quote_literal, ""),
                  vapply(near_pairs$threshold, sql_num, ""),
                  vapply(near_pairs$distance_max, sql_num, "")),
          collapse = ", ")
  }
  c(
    if (!is.null(near_vals)) sprintf("SELECT * FROM (VALUES %s) v", near_vals),
    if (isTRUE(near_present)) sprintf(
      "SELECT DISTINCT measure, threshold, distance_max
         FROM %s.streams_habitat_near_river", schema))
}

#' Clear a group's rows that no species classified here owns
#'
#' `lnk_persist_write()` replaces a group's rows only in the habitat tables
#' of the species it writes, and only for the near_river pairs those species'
#' rules read. After a full build, every other
#' `<persist_schema>.streams_habitat_<sp>` table holding rows for the group,
#' and every other near_river pair, holds them from an earlier build: a species
#' the bundle now pauses (#432), or one no longer marked present. The group's
#' `streams_mapping_code` rows are an earlier build's whatever the species: this
#' build writes its own later, and only under `mapping_code = TRUE`, so a build
#' without codes would leave them for the export to read (link#630). Their
#' `id_segment` keys belong to that build's segmentation. Called by
#' [lnk_pipeline_run()] only, right after its first persist (which replaces the
#' group's streams): the variants harness persists one species at a time and
#' must keep the others.
#' @noRd
.lnk_persist_clear_unmodelled <- function(conn, cfg, aoi, species,
                                          schema = NULL) {
  tn <- .lnk_table_names(cfg)
  tables <- DBI::dbGetQuery(conn, sprintf(
    "SELECT table_name FROM information_schema.tables
      WHERE table_schema = %s AND table_type = 'BASE TABLE'
        AND table_name LIKE 'streams\\_habitat\\_%%' ESCAPE '\\'",
    DBI::dbQuoteString(conn, tn$schema)))$table_name
  sp_tables <- sub("^streams_habitat_", "", tables)
  # Per-species tables only: lowercase letters after the prefix, as
  # lnk_persist_init() names them (streams_habitat_near_river is not one).
  stale <- setdiff(sp_tables[grepl("^[a-z]+$", sp_tables)], tolower(species))
  aoi_lit <- .lnk_quote_literal(aoi)
  for (sp in stale) {
    .lnk_db_execute(conn, sprintf(
      "DELETE FROM %s.streams_habitat_%s WHERE watershed_group_code = %s",
      tn$schema, sp, aoi_lit))
  }

  map_table <- paste0(tn$schema, ".streams_mapping_code")
  if (.lnk_table_exists(conn, map_table)) {
    .lnk_db_execute(conn, sprintf(
      "DELETE FROM %s WHERE watershed_group_code = %s", map_table, aoi_lit))
  }

  near_table <- paste0(tn$schema, ".streams_near_river")
  if (.lnk_table_exists(conn, near_table)) {
    near_present <- !is.null(schema) && .lnk_table_exists(
      conn, paste0(schema, ".streams_habitat_near_river"))
    keep <- .lnk_near_river_pair_sets(cfg, species, schema, near_present)
    .lnk_db_execute(conn, if (length(keep) == 0L) {
      sprintf("DELETE FROM %s WHERE watershed_group_code = %s",
              near_table, aoi_lit)
    } else {
      sprintf(
        "DELETE FROM %1$s p
          WHERE p.watershed_group_code = %2$s
            AND (p.measure, p.threshold, p.distance_max) NOT IN (%3$s)",
        near_table, aoi_lit, paste(keep, collapse = " UNION "))
    })
  }
  invisible(stale)
}
