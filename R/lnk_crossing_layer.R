# nolint start: indentation_linter
# The crossing layer (link#711): each assessed crossing two builds placed, with
# its outlet drop, the province's result and whether each build counts it as a
# human-made barrier. The two builds are of one set of watershed groups, one
# under a bundle that takes the province's result and one under a bundle that
# takes the outlet drop. What decides each crossing is worked out here from the
# crossing's own values and held against the barriers each build persisted, so
# the layer cannot say one thing and the builds another.

#' The crossing layer's column contract.
#' @noRd
.lnk_crossing_layer_contract <- function(
    path = system.file("extdata", "crossing_layer_v1.yaml", package = "link",
                       mustWork = TRUE)) {
  y <- .lnk_yaml_read(path)
  miss <- setdiff(c("version", "files", "cols"), names(y))
  if (length(miss) > 0L) {
    stop("crossing layer contract ", path, " lacks ",
         paste(miss, collapse = ", "), call. = FALSE)
  }
  y$path <- path
  y
}

#' Stop with every problem found, if any.
#' @noRd
.lnk_crossing_layer_refuse <- function(bad) {
  if (length(bad) == 0L) return(invisible(NULL))
  stop("no crossing layer from these builds: ", paste(bad, collapse = "; "),
       call. = FALSE)
}

#' Name up to five of the crossings at fault, after their count.
#' @noRd
.lnk_crossing_layer_some <- function(id, why) {
  if (length(id) == 0L) return(character(0))
  sprintf("%d %s (%s%s)", length(id), why, paste(utils::head(id, 5L),
                                                 collapse = ", "),
          if (length(id) > 5L) ", ..." else "")
}

#' What the two bundles say of a PSCIS crossing.
#'
#' The layer's `decided_by` holds for the rule sets named here and no other, so
#' another set is refused. So is a bundle with a field assessment of ours: that
#' decides over the drop and the correction in both builds, and the layer has no
#' column for it.
#' @param cfg,cfg_rule Configs from [lnk_config()].
#' @return A list: `cutoff`, metres, and `corrections`, a data frame of
#'   `stream_crossing_id`, `watershed_group_code` and `correction`.
#' @noRd
.lnk_crossing_layer_rules <- function(cfg, cfg_rule) {
  ld <- lapply(list(cfg, cfg_rule), function(x) {
    suppressWarnings(lnk_load_overrides(x))
  })
  want <- list(
    c("field_assessment", "status_unassessed"),
    c("field_assessment", "outlet_drop", "status_corrected",
      "status_unmeasured"))
  bad <- character(0)
  rules <- list()
  for (i in 1:2) {
    nm <- list(cfg, cfg_rule)[[i]]$name
    r <- .lnk_barrier_rules(list(cfg, cfg_rule)[[i]], ld[[i]])
    on <- strsplit(r$applies_to, ";", fixed = TRUE)
    r <- r[vapply(on, function(x) any(trimws(x) %in% c("PSCIS", "*")),
                  logical(1)), ]
    if (!setequal(r$rule_id, want[[i]])) {
      bad <- c(bad, sprintf("%s decides a PSCIS crossing by %s, not by %s", nm,
                            paste(sort(unique(r$rule_id)), collapse = ", "),
                            paste(want[[i]], collapse = ", ")))
    }
    n <- NROW(ld[[i]]$crossing_assessments_link)
    if (n > 0L) {
      bad <- c(bad, sprintf(
        "%s holds %d field assessment(s) of ours, which the layer has no column for",
        nm, n))
    }
    rules[[i]] <- r
  }
  fixes <- lapply(ld, function(x) x$user_pscis_barrier_status)
  if (is.null(fixes[[1]]) || !identical(fixes[[1]], fixes[[2]])) {
    bad <- c(bad, "the two bundles do not read one file of status corrections")
  }
  .lnk_crossing_layer_refuse(bad)
  r <- rules[[2]]
  drop <- r[r$column_name == "outlet_drop" & r$rule_id == "outlet_drop", ]
  cutoff <- suppressWarnings(as.numeric(drop$value))
  if (nrow(drop) != 1L || !identical(drop$operator, ">=") || is.na(cutoff)) {
    .lnk_crossing_layer_refuse(paste(
      cfg_rule$name, "has no single outlet_drop rule of the form >= metres"))
  }
  f <- fixes[[1]]
  out <- data.frame(
    stream_crossing_id = as.integer(f$stream_crossing_id),
    watershed_group_code = as.character(f$watershed_group_code),
    correction = as.character(f$user_barrier_status), stringsAsFactors = FALSE)
  if (anyNA(out) || anyDuplicated(out$stream_crossing_id)) {
    .lnk_crossing_layer_refuse(
      "a status correction is blank, or a crossing has two")
  }
  list(cutoff = cutoff, corrections = out)
}

#' The newest build of each group in a schema, checked to be the bundle's.
#' @return A data frame, one row per group, ordered by group.
#' @noRd
.lnk_crossing_layer_builds <- function(conn, schema, cfg, groups,
                                       pscis_table) {
  arr <- paste0("{", paste(groups, collapse = ","), "}")
  b <- DBI::dbGetQuery(conn, sprintf(
    "SELECT DISTINCT ON (l.watershed_group_code)
            l.watershed_group_code::text AS watershed_group_code,
            l.run_id::text AS run_id, l.run_uid, l.config_name, l.config_hash,
            l.link_sha, l.link_dirty, l.date_end IS NOT NULL AS finished,
            (SELECT max(i.artifact_content_md5) FROM %1$s.log_input i
              WHERE i.run_id = l.run_id AND i.table_name = $2) AS pscis_md5
       FROM %1$s.log l
      WHERE l.watershed_group_code = ANY($1)
      ORDER BY l.watershed_group_code, l.date_start DESC", schema),
    params = list(arr, pscis_table))
  b <- b[order(b$watershed_group_code, method = "radix"), ]
  hash <- .lnk_config_hash(cfg)
  gone <- setdiff(groups, b$watershed_group_code)
  who <- function(x) paste(b$watershed_group_code[x], collapse = ", ")
  bad <- character(0)
  say <- function(x, why) {
    if (any(x)) bad <<- c(bad, sprintf("%s: %s %s", schema, who(x), why))
  }
  if (length(gone) > 0L) {
    bad <- c(bad, sprintf("%s holds no build of %s", schema,
                          paste(gone, collapse = ", ")))
  }
  say(!b$finished, "did not finish")
  say(!(b$config_name %in% cfg$name & b$config_hash %in% hash),
      paste("was not built under", cfg$name, "as it is now"))
  say(!b$link_dirty %in% FALSE, "was built from a tree with uncommitted changes")
  say(is.na(b$pscis_md5), paste("logged no content hash of", pscis_table))
  list(builds = b, bad = bad)
}

#' What decides each crossing under the outlet-drop rule, and which way.
#'
#' @param x A data frame of `outlet_drop`, `province_result`,
#'   `province_status`, `correction` and `main_flow` (logical).
#' @param cutoff Metres.
#' @return `x` with `decided_by`, and `province` and `rule`: whether each
#'   build's barriers should hold the crossing.
#' @noRd
.lnk_crossing_layer_decide <- function(x, cutoff) {
  counts <- c("BARRIER", "POTENTIAL")
  corrected <- !is.na(x$correction)
  measured <- !is.na(x$outlet_drop)
  # the statuses the rule's outlet_drop rows name
  open <- x$province_status %in% c("ASSESSED", "DESIGN")
  status <- ifelse(corrected, x$correction, x$province_result) %in% counts
  x$decided_by <- ifelse(corrected, "status_corrected",
                  ifelse(!measured, "status_unmeasured",
                  ifelse(open, "outlet_drop", "remediated")))
  over <- measured & x$outlet_drop >= cutoff
  x$province <- status & x$main_flow
  x$rule <- x$main_flow & ifelse(x$decided_by == "outlet_drop", over,
                          ifelse(x$decided_by == "remediated", FALSE, status))
  x
}

#' Read every PSCIS crossing the two builds placed, with what decides it.
#' @return A data frame in the contract's columns, and `lon`, `lat`.
#' @noRd
.lnk_crossing_layer_read <- function(conn, schema, schema_rule, groups, rules,
                                     pscis_table) {
  arr <- list(paste0("{", paste(groups, collapse = ","), "}"))
  x <- DBI::dbGetQuery(conn, sprintf(
    "SELECT p.stream_crossing_id::int AS stream_crossing_id,
            p.watershed_group_code::text AS watershed_group_code,
            p.blue_line_key::int AS blue_line_key,
            p.downstream_route_measure::float8 AS downstream_route_measure,
            v.stream_crossing_id IS NOT NULL AS known,
            v.outlet_drop::float8 AS outlet_drop,
            v.current_barrier_result_code::text AS province_result,
            v.current_pscis_status::text AS province_status,
            l.watershed_key = p.blue_line_key AS main_flow,
            ST_X(g.pt) AS lon, ST_Y(g.pt) AS lat
       FROM %1$s.pscis p
       LEFT JOIN %2$s v ON v.stream_crossing_id = p.stream_crossing_id
       LEFT JOIN (SELECT blue_line_key, min(watershed_key) AS watershed_key
                    FROM %1$s.streams WHERE watershed_group_code = ANY($1)
                   GROUP BY blue_line_key
                  HAVING min(watershed_key) = max(watershed_key)) l
         ON l.blue_line_key = p.blue_line_key
      CROSS JOIN LATERAL (SELECT ST_Transform(%3$s, 4326) AS pt) g
      WHERE p.watershed_group_code = ANY($1)
      ORDER BY p.stream_crossing_id, p.watershed_group_code",
    schema, pscis_table,
    .lnk_sql_locate("p.blue_line_key", "p.downstream_route_measure")),
    params = arr)
  if (nrow(x) == 0L) {
    .lnk_crossing_layer_refuse(paste(schema, "placed no PSCIS crossing"))
  }
  moved <- DBI::dbGetQuery(conn, sprintf(
    "SELECT DISTINCT coalesce(a.stream_crossing_id, b.stream_crossing_id) AS id
       FROM (SELECT * FROM %s.pscis WHERE watershed_group_code = ANY($1)) a
       FULL JOIN (SELECT * FROM %s.pscis WHERE watershed_group_code = ANY($1)) b
         ON a.stream_crossing_id = b.stream_crossing_id
        AND a.watershed_group_code = b.watershed_group_code
        AND a.blue_line_key = b.blue_line_key
        AND a.downstream_route_measure = b.downstream_route_measure
      WHERE a.stream_crossing_id IS NULL OR b.stream_crossing_id IS NULL
      ORDER BY 1", schema, schema_rule), params = arr)$id
  held <- lapply(c(schema, schema_rule), function(s) {
    DBI::dbGetQuery(conn, sprintf(
      "SELECT DISTINCT id_barrier || ' ' || watershed_group_code AS k
         FROM %s.barriers
        WHERE barrier_source = 'PSCIS' AND watershed_group_code = ANY($1)
        ORDER BY 1", s), params = arr)$k
  })
  key <- paste(x$stream_crossing_id, x$watershed_group_code)
  f <- rules$corrections
  # a build applies a correction in the group the file names, and in no other
  x$correction <- f$correction[match(key, paste(f$stream_crossing_id,
                                                f$watershed_group_code))]
  some <- .lnk_crossing_layer_some
  id <- x$stream_crossing_id
  .lnk_crossing_layer_refuse(c(
    some(unique(id[duplicated(id)]), "crossings placed twice"),
    some(moved, "crossings the two builds place differently"),
    some(id[!x$known], paste("placed crossings not in", pscis_table)),
    some(id[is.na(x$main_flow)],
         "crossings on a line the build has no single main stem for"),
    some(id[is.na(x$lon) | is.na(x$lat)], "crossings with no point"),
    some(setdiff(unlist(held), key), "PSCIS barriers with no placement"),
    some(id[!is.na(x$outlet_drop) &
              !x$province_status %in% c("ASSESSED", "DESIGN", "REMEDIATED")],
         "measured crossings of a status the rule does not name")))
  x <- .lnk_crossing_layer_decide(x, rules$cutoff)
  x$barrier_province <- as.integer(key %in% held[[1]])
  x$barrier_rule <- as.integer(key %in% held[[2]])
  .lnk_crossing_layer_refuse(c(
    some(id[x$province != (x$barrier_province == 1L)], paste(
      "crossings", schema, "does not hold as their result and correction say")),
    some(id[x$rule != (x$barrier_rule == 1L)], paste(
      "crossings", schema_rule, "does not hold as their drop, result and",
      "correction say"))))
  x$change <- c("stops", "same", "starts")[x$barrier_rule - x$barrier_province +
                                             2L]
  x$main_flow <- as.integer(x$main_flow)
  x
}

#' Each value as JSON text, NA as null.
#' @noRd
.lnk_crossing_layer_json <- function(v, type) {
  out <- switch(type,
    integer = sprintf("%d", as.integer(v)),
    number = sprintf("%.15g", as.numeric(v)),
    string = vapply(as.character(v), function(s) {
      as.character(jsonlite::toJSON(s, auto_unbox = TRUE))
    }, character(1), USE.NAMES = FALSE),
    stop("unknown column type in the contract: ", type, call. = FALSE))
  ifelse(is.na(v), "null", out)
}

#' Write the layer, one feature a line, and read it back against its rows.
#' @noRd
.lnk_crossing_layer_write <- function(x, path, ct) {
  cols <- vapply(ct$cols, function(k) k$name, character(1))
  void <- cols[!vapply(ct$cols, function(k) isTRUE(k$nullable), logical(1))]
  bad <- void[vapply(void, function(k) anyNA(x[[k]]), logical(1))]
  if (length(bad) > 0L) {
    .lnk_crossing_layer_refuse(paste("blank values in", paste(bad, collapse = ", ")))
  }
  props <- vapply(ct$cols, function(k) {
    sprintf("\"%s\":%s", k$name, .lnk_crossing_layer_json(x[[k$name]], k$type))
  }, character(nrow(x)))
  props <- matrix(props, nrow = nrow(x))
  f <- sprintf(paste0("{\"type\":\"Feature\",\"geometry\":{\"type\":\"Point\",",
                      "\"coordinates\":[%.7f,%.7f]},\"properties\":{%s}}"),
               x$lon, x$lat, apply(props, 1L, paste, collapse = ","))
  con <- file(path, "wb")
  on.exit(close(con), add = TRUE)
  writeLines(c("{\"type\":\"FeatureCollection\",\"features\":[",
               paste0(f, c(rep(",", length(f) - 1L), "")), "]}"),
             con, useBytes = TRUE)
  flush(con)
  g <- jsonlite::fromJSON(path, simplifyVector = FALSE)$features
  same <- length(g) == nrow(x) && all(vapply(seq_along(g), function(i) {
    p <- g[[i]]$properties
    xy <- unlist(g[[i]]$geometry$coordinates)
    identical(names(p), cols) &&
      max(abs(xy - c(x$lon[i], x$lat[i]))) < 1e-7 &&
      all(vapply(cols, function(k) {
        a <- p[[k]]
        b <- x[[k]][i]
        if (is.null(a) || is.na(b)) return(is.null(a) && is.na(b))
        if (is.numeric(b)) abs(a - b) < 1e-9 else identical(a, as.character(b))
      }, logical(1)))
  }, logical(1)))
  if (!same) {
    stop("the crossing layer read back is not the rows it was written from",
         call. = FALSE)
  }
  invisible(path)
}

#' Build the crossing layer from two builds of the same groups.
#'
#' @param conn A connection to the database holding both builds, the PSCIS
#'   assessments they read and the Freshwater Atlas.
#' @param dir Directory to write into, made if absent. A layer already there is
#'   replaced; its receipt goes first, so a build that fails part way leaves
#'   none.
#' @param schema,schema_rule The persist schemas: the build that takes the
#'   province's result, and the one that takes the outlet drop.
#' @param config,config_rule Their bundles.
#' @param groups Watershed groups, held by both.
#' @param pscis_table The PSCIS assessments.
#' @return Invisibly, a list: `dir`, `recipe_id`, `receipt_sha256` and
#'   `summary`, the counts the receipt holds.
#' @noRd
.lnk_crossing_layer_build <- function(conn, dir, schema, schema_rule,
                                      config = "default",
                                      config_rule = "default_xing",
                                      groups = c("BULK", "MORR"),
                                      pscis_table = "whse_fish.pscis_assessment_svw") {
  stopifnot(inherits(conn, "DBIConnection"), is.character(dir),
            length(dir) == 1L, nzchar(dir), is.character(groups),
            length(groups) > 0L, all(grepl("^[A-Z]{4}$", groups)),
            !anyDuplicated(groups), schema != schema_rule)
  .lnk_validate_identifier(schema, "schema")
  .lnk_validate_identifier(schema_rule, "schema_rule")
  .lnk_validate_identifier(pscis_table, "pscis_table")
  code <- .lnk_pkg_git_state("link")
  if (is.na(code$dirty) || !grepl("^[0-9a-f]{40}$", code$sha)) {
    stop("could not read link's commit and whether its tree is clean, which ",
         "the receipt records", call. = FALSE)
  }
  ct <- .lnk_crossing_layer_contract()
  .lnk_review_receipt_free(dir, "crossing_layer")
  groups <- sort(groups, method = "radix")
  cfg <- lnk_config(config)
  cfg_rule <- lnk_config(config_rule)
  rules <- .lnk_crossing_layer_rules(cfg, cfg_rule)
  a <- .lnk_crossing_layer_builds(conn, schema, cfg, groups, pscis_table)
  b <- .lnk_crossing_layer_builds(conn, schema_rule, cfg_rule, groups,
                                  pscis_table)
  .lnk_crossing_layer_refuse(c(a$bad, b$bad))
  md5 <- .lnk_table_content_md5(conn, pscis_table)
  if (!all(c(a$builds$pscis_md5, b$builds$pscis_md5) %in% md5)) {
    .lnk_crossing_layer_refuse(paste(
      pscis_table, "is not the load both builds read"))
  }
  x <- .lnk_crossing_layer_read(conn, schema, schema_rule, groups, rules,
                                pscis_table)

  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  receipt <- file.path(dir, "receipt.json")
  if (file.exists(receipt) && !file.remove(receipt)) {
    stop("could not remove the old ", receipt, call. = FALSE)
  }
  .lnk_crossing_layer_write(x, file.path(dir, ct$files$crossings), ct)

  summary <- c(
    list(rows = nrow(x), barrier_province = sum(x$barrier_province),
         barrier_rule = sum(x$barrier_rule), stops = sum(x$change == "stops"),
         starts = sum(x$change == "starts")),
    stats::setNames(lapply(groups, function(g) sum(x$watershed_group_code == g)),
                    paste0("rows_", groups)),
    stats::setNames(lapply(groups, function(g) {
      sum(x$watershed_group_code == g & x$change == "stops")
    }), paste0("stops_", groups)))
  if (!identical(.lnk_pkg_git_state("link")$sha, code$sha)) {
    stop("link's checkout moved during the build; build it again",
         call. = FALSE)
  }
  side <- function(b, cfg) {
    list(config = cfg$name, config_hash = .lnk_config_hash(cfg),
         run_uid = I(sort(unique(b$run_uid), method = "radix")),
         link_sha = I(sort(unique(b$link_sha), method = "radix")))
  }
  ids <- function(b) list(version_id = paste(b$run_id, collapse = ";"))
  sha <- crate::crt_receipt_write(
    dir,
    output = list(name = "crossing_layer"),
    recipe = list(
      code = list(link = list(
        commit = code$sha, dirty = code$dirty,
        version = as.character(utils::packageVersion("link")))),
      config = list(
        files = c("inst/extdata/crossing_layer_v1.yaml" = ct$path),
        settings = list(groups = I(groups), outlet_drop_min = rules$cutoff,
                        province = side(a$builds, cfg),
                        rule = side(b$builds, cfg_rule))),
      inputs = list(
        build_province = ids(a$builds), build_rule = ids(b$builds),
        pscis_assessment_svw = list(version_id = paste0("md5:", md5)),
        fwa_stream_networks_sp = list(
          none = "the database's Freshwater Atlas has no version"))),
    result = list(parts = ct$files$crossings, summary = summary),
    context = list(toolchain = list(PostGIS = .lnk_review_postgis(conn))),
    lockfile = NULL, publish = TRUE)
  invisible(list(dir = dir,
                 recipe_id = crate::crt_receipt_read(dir)$recipe$recipe_id,
                 receipt_sha256 = sha, summary = summary))
}

#' What a publish sends, for the crossing layer (see `.lnk_review_output()`).
#' @noRd
.lnk_crossing_layer_output <- function(ct = .lnk_crossing_layer_contract()) {
  list(name = "crossing_layer", label = "a crossing layer's",
       types = stats::setNames("application/geo+json", ct$files$crossings))
}
# nolint end: indentation_linter
