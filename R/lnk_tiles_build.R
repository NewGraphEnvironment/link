# nolint start: indentation_linter
#' The tiles contract: link's, like the parts' column contract.
#' @noRd
.lnk_tiles_contract_path <- function() {
  system.file("extdata", "tiles_habitat_v1.yaml", package = "link",
              mustWork = TRUE)
}

#' Read and check the tiles contract.
#' @noRd
.lnk_tiles_contract <- function(path = .lnk_tiles_contract_path()) {
  y <- .lnk_yaml_read(path)
  need <- c("version", "layer", "segment_cols", "species_cols", "bands",
            "minzoom", "maxzoom")
  miss <- setdiff(need, names(y))
  if (length(miss) > 0L) {
    stop("tiles contract ", path, " lacks ", paste(miss, collapse = ", "),
         call. = FALSE)
  }
  cols <- .lnk_export_cols()
  bad <- setdiff(c(unlist(y$segment_cols), unlist(y$species_cols)), names(cols))
  if (length(bad) > 0L) {
    stop("tiles contract names columns the export does not hold: ",
         paste(bad, collapse = ", "), call. = FALSE)
  }
  .lnk_validate_identifier(y$layer, "tiles layer")
  order_min <- vapply(y$bands, function(b) as.integer(b$order_min), integer(1))
  minzoom <- vapply(y$bands, function(b) as.integer(b$minzoom), integer(1))
  if (is.unsorted(rev(order_min), strictly = TRUE) ||
      is.unsorted(minzoom) || any(minzoom < y$minzoom) ||
      any(minzoom > y$maxzoom) || min(order_min) > 1L) {
    stop("tiles contract bands must run from the highest stream order down ",
         "to order 1, each within minzoom..maxzoom", call. = FALSE)
  }
  y
}

#' Where a config's tiles sit, relative to the export's root.
#' @noRd
.lnk_tiles_key <- function(config, contract = .lnk_tiles_contract()) {
  .lnk_validate_identifier(config, "config")
  sprintf("tiles/v%d/config=%s.pmtiles", as.integer(contract$version), config)
}

#' The columns a tile feature carries for each species.
#' @noRd
.lnk_tiles_species_cols <- function(species, contract = .lnk_tiles_contract()) {
  as.vector(t(outer(tolower(species), unlist(contract$species_cols),
                    paste, sep = "_")))
}

#' One row per segment, species wide: as SQL.
#'
#' Groups a loaded export table's rows for one config by segment key. The
#' segment columns must agree across species (`n_variants` counts the
#' distinct combinations, which a caller refuses above 1); each species'
#' columns come from its own row, NULL where the species has none (not
#' modelled in that group). Flags become 0 or 1.
#' @noRd
.lnk_tiles_pivot_sql <- function(conn, table, config, species,
                                 contract = .lnk_tiles_contract()) {
  .lnk_validate_identifier(table, "table")
  stopifnot(is.character(species), length(species) > 0L,
            !anyDuplicated(species))
  if (!all(grepl("^[A-Z]+$", species))) {
    stop("species codes must be upper-case letters", call. = FALSE)
  }
  key <- c("blue_line_key", "downstream_route_measure")
  seg <- union(setdiff(unlist(contract$segment_cols), key), "linear_feature_id")
  types <- .lnk_export_cols()
  seg_sel <- sprintf("min(t.%s) AS %s", seg, seg)
  variants <- sprintf("count(DISTINCT (%s)) AS n_variants",
                      paste0("t.", seg, collapse = ", "))
  sp_sel <- unlist(lapply(species, function(sp) {
    vapply(unlist(contract$species_cols), function(col) {
      v <- if (identical(unname(types[[col]]), "logical")) {
        sprintf("(t.%s)::int", col)
      } else {
        sprintf("t.%s", col)
      }
      sprintf("max(%s) FILTER (WHERE t.species = %s) AS %s_%s", v,
              DBI::dbQuoteLiteral(conn, sp), tolower(sp), col)
    }, character(1))
  }))
  sprintf(
"(SELECT t.blue_line_key, t.downstream_route_measure,
        %s
   FROM %s t
  WHERE t.config = %s AND t.species IN (%s)
  GROUP BY t.blue_line_key, t.downstream_route_measure)",
    paste(c(seg_sel, variants, sp_sel), collapse = ",\n        "),
    .lnk_quote_table(conn, table), DBI::dbQuoteLiteral(conn, config),
    paste(DBI::dbQuoteLiteral(conn, species), collapse = ", "))
}

#' One newline-delimited GeoJSON feature per segment: as SQL.
#'
#' Each feature is the segment's line ([.lnk_segment_lines_sql()]) in WGS84,
#' its contract columns as properties (nulls left out, so a species not
#' modelled reads absent), and tippecanoe's per-feature `layer` and `minzoom`
#' from its stream order band. `line_status` and `n_variants` come with each
#' row for the caller to refuse on.
#' @noRd
.lnk_tiles_features_sql <- function(conn, table, config, species,
                                    contract = .lnk_tiles_contract()) {
  props <- c(unlist(contract$segment_cols),
             .lnk_tiles_species_cols(species, contract))
  bands <- contract$bands
  minzoom <- sprintf("CASE %s ELSE %d END",
    paste(vapply(bands, function(b) {
      sprintf("WHEN q.stream_order >= %d THEN %d", as.integer(b$order_min),
              as.integer(b$minzoom))
    }, character(1)), collapse = " "),
    as.integer(bands[[length(bands)]]$minzoom))
  lines <- .lnk_segment_lines_sql(
    .lnk_tiles_pivot_sql(conn, table, config, species, contract))
  sprintf(
"SELECT json_build_object(
         'type', 'Feature',
         'tippecanoe', json_build_object('layer', %s, 'minzoom', %s),
         'properties', (SELECT json_strip_nulls(row_to_json(p))
                          FROM (SELECT %s) p),
         'geometry', ST_AsGeoJSON(ST_Transform(q.geom, 4326), 7)::json
       )::text AS feature,
       q.line_status, q.n_variants
  FROM (%s) q
 ORDER BY q.blue_line_key, q.downstream_route_measure",
    DBI::dbQuoteLiteral(conn, contract$layer), minzoom,
    paste0("q.", props, collapse = ", "), lines)
}
# nolint end: indentation_linter

#' Stream a features query to a newline-delimited GeoJSON file.
#'
#' Writes each `ok` feature with one key per segment, and counts every row's
#' `line_status` and `n_variants`. Refuses (removing the file) when any row
#' has no line or its segment columns differ between species, after reading
#' them all, so the message counts every cause.
#' @return The number of features written.
#' @noRd
.lnk_tiles_features_write <- function(conn, sql, path, chunk = 1e5) {
  out <- file(path, open = "wb")
  ok <- FALSE
  on.exit({
    close(out)
    if (!ok) unlink(path)
  }, add = TRUE)
  res <- DBI::dbSendQuery(conn, sql)
  on.exit(DBI::dbClearResult(res), add = TRUE, after = FALSE)
  status <- integer(0)
  n_written <- 0
  n_variant <- 0
  while (!DBI::dbHasCompleted(res)) {
    x <- DBI::dbFetch(res, n = chunk)
    if (nrow(x) == 0L) next
    st <- table(x$line_status, useNA = "ifany")
    for (nm in names(st)) {
      k <- if (is.na(nm)) "<NA>" else nm
      status[k] <- (if (is.na(status[k])) 0L else status[k]) + st[[nm]]
    }
    n_variant <- n_variant + sum(x$n_variants > 1, na.rm = TRUE)
    keep <- !is.na(x$line_status) & x$line_status == "ok" &
      !is.na(x$n_variants) & x$n_variants == 1
    if (any(keep)) {
      writeLines(enc2utf8(x$feature[keep]), out, useBytes = TRUE)
      n_written <- n_written + sum(keep)
    }
  }
  if (n_variant > 0) {
    stop(format(n_variant, big.mark = ","), " segments carry different segment ",
         "columns for different species: the parts were not built together",
         call. = FALSE)
  }
  .lnk_segment_lines_refuse(status, "segments")
  if (n_written == 0) stop("no segments to tile", call. = FALSE)
  ok <- TRUE
  n_written
}

#' Load one config's parts from a catalog, and name what was loaded.
#'
#' The tiles' sources are the parts [lnk_db_load()] checked by md5 before
#' reading, so the md5s returned are what the table holds; a table loaded
#' some other way could vouch for nothing.
#' @return A data frame of the config's parts: `key`, `species`, `rows`,
#'   `md5`, ordered by key.
#' @noRd
.lnk_tiles_source_load <- function(conn, catalog, config, table, cache_dir) {
  parts <- catalog[catalog$config == config, , drop = FALSE]
  if (nrow(parts) == 0L) {
    stop("catalog has no parts for config ", config, call. = FALSE)
  }
  lnk_db_load(conn, parts, configs = config, table = table,
              cache_dir = cache_dir)
  parts <- parts[order(parts$key), c("key", "species", "rows", "md5")]
  rownames(parts) <- NULL
  parts
}
