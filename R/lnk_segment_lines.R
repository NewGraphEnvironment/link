# nolint start: indentation_linter
#' Each published segment's line, cut from its FWA feature: as SQL
#'
#' A segment row in the habitat export is one piece of one Freshwater Atlas
#' feature: `linear_feature_id` names the feature, and the row's two measures
#' are positions on that feature's blue line. Its line is the feature's
#' geometry between them, cut on the feature's M axis with
#' `ST_LocateBetween()` and forced 2D. The join is on `linear_feature_id`,
#' never on measure equality: a segment's measures need not equal its
#' feature's (a feature is cut at breaks), and a segment's upstream measure
#' can sit past its feature's by FWA's sub-millimetre gap, which the cut clips
#' (link#335, shared with #332).
#'
#' `ST_LocateBetween()` returns a MULTILINESTRING, one part for every cut the
#' review measured (146,252 in BULK and MORR). The line is its single part,
#' and `line_status` names any row that has none: `no_feature` (the database
#' holds no feature by that id), `parts` (the cut has more than one part) or
#' `not_line` (the cut is not a line, as a zero-length segment gives).
#' `geom` is NULL on every such row, so a caller refuses on
#' [.lnk_segment_lines_refuse()] rather than writing a feature with no line.
#'
#' @param rel SQL text of the relation holding the segment rows, aliased `s`
#'   here: a `schema.table` name (validated) or a parenthesised subquery the
#'   caller built.
#' @param cols SQL text of the columns of `s` to keep.
#' @param fwa The FWA stream network table.
#' @return SQL text selecting `cols`, then `geom` (2D, the FWA table's SRID),
#'   `n_parts` and `line_status`.
#' @noRd
.lnk_segment_lines_sql <- function(rel, cols = "s.*",
                                   fwa = "whse_basemapping.fwa_stream_networks_sp") {
  stopifnot(is.character(rel), length(rel) == 1L, nzchar(rel),
            is.character(cols), length(cols) == 1L, nzchar(cols))
  .lnk_validate_identifier(fwa, "fwa")
  if (!startsWith(trimws(rel), "(")) .lnk_validate_identifier(rel, "rel")
  sprintf(
"SELECT %s,
       CASE WHEN c.status = 'ok' THEN ST_Force2D(ST_GeometryN(c.cut, 1)) END
         AS geom,
       ST_NumGeometries(c.cut) AS n_parts,
       c.status AS line_status
  FROM %s s
  LEFT JOIN %s f ON f.linear_feature_id = s.linear_feature_id
  CROSS JOIN LATERAL (
    SELECT x.cut,
           CASE WHEN f.linear_feature_id IS NULL THEN 'no_feature'
                WHEN ST_NumGeometries(x.cut) IS DISTINCT FROM 1 THEN 'parts'
                WHEN ST_GeometryType(ST_GeometryN(x.cut, 1)) <> 'ST_LineString'
                  THEN 'not_line'
                ELSE 'ok' END AS status
      FROM (SELECT ST_LocateBetween(f.geom, s.downstream_route_measure,
                                    s.upstream_route_measure) AS cut) x
  ) c", cols, rel, fwa)
}

#' Refuse rows the cut gave no line.
#'
#' @param status A `line_status` vector from [.lnk_segment_lines_sql()], or a
#'   named count of its values.
#' @param what Words naming the rows, for the message.
#' @return Invisibly `TRUE` when every row is `ok`; otherwise an error naming
#'   each cause and its count.
#' @noRd
.lnk_segment_lines_refuse <- function(status, what = "segment rows") {
  if (is.character(status)) status <- table(status, useNA = "ifany")
  status <- status[names(status) != "ok" | is.na(names(status))]
  status <- status[status > 0]
  if (length(status) == 0L) return(invisible(TRUE))
  nm <- ifelse(is.na(names(status)), "<NA>", names(status))
  stop(sprintf("%s with no line from their FWA feature: %s. A row with no ",
               what, paste(sprintf("%s %s", format(as.numeric(status),
                                                   big.mark = ",", trim = TRUE),
                                   nm), collapse = ", ")),
       "feature means this database's FWA lacks one the build had; a cut ",
       "with several parts or none is not one segment's line",
       call. = FALSE)
}
# nolint end: indentation_linter
