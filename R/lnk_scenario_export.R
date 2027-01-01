# Habitat export: per-config Parquet + manifest, keyed by FWA position (#308).
#
# Mirrors NewGraphEnvironment/wet#7's discharge publish: long-form rows, one
# part per FWA top-level drainage, Hive keys in the path (config, species), a
# manifest.json carrying each part's md5 and the link log rows that produced
# it. Readers go through the manifest (lnk_catalog()), and lnk_db_load() puts
# the rows in fwapg.

# nolint start: indentation_linter
#' Dataset ID of the habitat segment export.
#' @noRd
.lnk_export_dataset <- function() "habitat/fwa/v1/segment"

#' Where crate keeps the export's column contract (#333).
#' @noRd
.lnk_export_spec_path <- function() {
  "extdata/schemas/nge/habitat/fwa/v1/segment.yaml"
}

#' The column contract of the export, registered in crate (#333).
#'
#' `nge/habitat/fwa/v1/segment`, read from the installed crate; link kept it
#' in its own package, in crate's shape, until link#333 moved it.
#' @return The parsed YAML.
#' @noRd
.lnk_export_spec <- function() {
  # Asked here, not by the Imports floor: only the export and its readers
  # need it, and a floor would stop modelling on a host with an older crate
  # (load_all() refuses a dependency below it; review round 2).
  p <- system.file(.lnk_export_spec_path(), package = "crate")
  # 0.26.0 added mapping_code_barrier (link#630).
  if (utils::packageVersion("crate") < "0.26.0" || !nzchar(p)) {
    stop("crate ", as.character(utils::packageVersion("crate")),
         " does not register the habitat export's columns as this link writes ",
         "them (", .lnk_export_spec_path(), "); install crate 0.26.0 or later",
         call. = FALSE)
  }
  .lnk_yaml_read(p)
}

#' Where a manifest cites the contract: crate's file at its release tag.
#'
#' A crate installed from an unreleased commit (a `.9000` version) has no
#' tag to cite, so the export refuses it rather than cite a URL that 404s.
#' @noRd
.lnk_export_spec_url <- function(ver = utils::packageVersion("crate")) {
  ver <- as.character(ver)
  if (!grepl("^[0-9]+\\.[0-9]+\\.[0-9]+$", ver)) {
    stop("crate ", ver, " is not a released version, so the manifest could ",
         "not cite its column contract at a tag; install a released crate",
         call. = FALSE)
  }
  sprintf("https://github.com/NewGraphEnvironment/crate/blob/v%s/inst/%s",
          ver, .lnk_export_spec_path())
}

#' An md5 over the contract's column names and types, in order.
#'
#' What a reader compares to know two exports hold the same columns, whatever
#' the YAML's notes say.
#' @noRd
.lnk_export_contract_md5 <- function(cols = .lnk_export_cols()) {
  digest::digest(paste(names(cols), cols, sep = ":", collapse = ","),
                 algo = "md5", serialize = FALSE)
}

#' Column names and types of the export, in file order.
#' @noRd
.lnk_export_cols <- function(spec = .lnk_export_spec()) {
  cols <- spec$canonical$cols
  stats::setNames(vapply(cols, function(x) x$type, character(1)),
                  vapply(cols, function(x) x$name, character(1)))
}

#' Check a part's rows against the contract: exact names, order and types.
#'
#' A check, not a repair: a column the query returns with the wrong type is a
#' defect in the query, and coercing it here would hide that.
#' @noRd
.lnk_export_conform <- function(df, cols = .lnk_export_cols()) {
  if (!identical(names(df), names(cols))) {
    stop("export rows do not match the column contract.\n",
         "  expected: ", paste(names(cols), collapse = ", "), "\n",
         "  got:      ", paste(names(df), collapse = ", "), call. = FALSE)
  }
  is_type <- list(
    integer = is.integer, double = is.double,
    string = is.character, logical = is.logical
  )
  bad <- names(cols)[!vapply(names(cols), function(n) {
    isTRUE(is_type[[cols[[n]]]](df[[n]]))
  }, logical(1))]
  if (length(bad) > 0L) {
    stop("export columns of the wrong type: ",
         paste(sprintf("%s (want %s, got %s)", bad, cols[bad],
                       vapply(df[bad], function(x) class(x)[1], character(1))),
               collapse = "; "), call. = FALSE)
  }
  key_na <- vapply(c("blue_line_key", "downstream_route_measure",
                     "upstream_route_measure", "watershed_group_code"),
                   function(n) anyNA(df[[n]]), logical(1))
  if (any(key_na)) {
    stop("export key columns hold NA: ",
         paste(names(key_na)[key_na], collapse = ", "), call. = FALSE)
  }
  flags <- c("accessible", "spawning", "rearing", "lake_rearing",
             "wetland_rearing")
  flag_na <- vapply(flags, function(n) anyNA(df[[n]]), logical(1))
  if (any(flag_na)) {
    stop("export flags hold NA (a species with no habitat must read FALSE): ",
         paste(flags[flag_na], collapse = ", "), call. = FALSE)
  }
  invisible(df)
}

#' Drop RPostgres' `pq_*` classes so a frame writes as plain R types.
#' @noRd
.lnk_df_plain <- function(df) {
  for (n in names(df)) {
    cl <- class(df[[n]])
    if (any(startsWith(cl, "pq_"))) {
      df[[n]] <- unclass(df[[n]])
      attr(df[[n]], "class") <- setdiff(cl, cl[startsWith(cl, "pq_")])
      if (length(class(df[[n]])) == 0L || identical(class(df[[n]]), "")) {
        df[[n]] <- as.vector(df[[n]])
      }
    }
  }
  df
}

#' Threshold casts from the logged text snapshot: blank and NA read NULL.
#' @noRd
.lnk_export_num <- function(col) {
  sprintf("nullif(btrim(%s), '')::double precision", col)
}

#' The export rows of one species in one watershed group.
#'
#' One query: `streams` LEFT JOIN `streams_habitat_<sp>` and `streams_access`
#' on the full persist key, so a group sharing an `id_segment` with another
#' cannot fan out (#203). The species must be one the build modelled: a
#' habitat table with no rows for the group stops, rather than reading FALSE
#' for a species that was never classified there. Discharge is what the run
#' classified on, with the run's logged fill; a filled one is read into a temp
#' table first (`.lnk_export_discharge_stage()`). Ratios use the
#' thresholds the run logged at its `config_hash`, so they agree with the
#' flags; where the run logged none (builds before #282), they are NA.
#' `mapping_code_barrier` is the second token of the persisted
#' `mapping_code_<sp>`, NULL (never `""`) where the code carries none (access
#' is 0) or the build wrote no codes (link#630).
#'
#' @param conn DBI connection.
#' @param schema Persist schema.
#' @param wsg One watershed group code.
#' @param sp One species code.
#' @param run One row of `<schema>.log` (a list or one-row data frame) with
#'   `config_hash` and `discharge_fill`.
#' @param discharge Optional: the temp table this group's filled discharge is
#'   already in, for a caller reading several species. `NULL` makes one here
#'   when the build fills, and drops it after.
#' @return A data frame in the column contract's order, sorted by
#'   `blue_line_key`, `downstream_route_measure`.
#' @noRd
.lnk_export_rows <- function(conn, schema, wsg, sp, run, discharge = NULL) {
  .lnk_validate_identifier(schema, "schema")
  if (!grepl("^[A-Z]{4}$", wsg)) stop("wsg must be a 4-letter code", call. = FALSE)
  if (!grepl("^[A-Z]{2,3}$", sp)) stop("sp must be a species code", call. = FALSE)

  hab <- sprintf("%s.streams_habitat_%s", schema, tolower(sp))
  if (!.lnk_table_exists(conn, hab) || nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM %s WHERE watershed_group_code = $1 LIMIT 1", hab),
    params = list(wsg))) == 0L) {
    stop(sprintf("%s %s: the build logged %s but %s has no rows for it",
                 schema, wsg, sp, hab), call. = FALSE)
  }
  acc_tbl <- paste0(schema, ".streams_access")
  acc_col <- sprintf("has_barriers_%s_dnstr", tolower(sp))
  code_col <- sprintf("access_%s", tolower(sp))
  acc_cols <- if (.lnk_table_exists(conn, acc_tbl)) {
    .lnk_table_columns(conn, acc_tbl)
  } else {
    character(0)
  }
  has_acc <- acc_col %in% acc_cols
  has_code <- code_col %in% acc_cols
  map_tbl <- paste0(schema, ".streams_mapping_code")
  map_col <- sprintf("mapping_code_%s", tolower(sp))
  has_map <- .lnk_table_exists(conn, map_tbl) &&
    map_col %in% .lnk_table_columns(conn, map_tbl)
  has_thr <- .lnk_table_exists(
    conn, paste0(schema, ".log_parameters_habitat_thresholds"))
  has_fresh <- .lnk_table_exists(conn, paste0(schema, ".log_parameters_fresh"))

  hash <- DBI::dbQuoteLiteral(conn, as.character(run$config_hash[[1]]))
  spq <- DBI::dbQuoteLiteral(conn, sp)
  thr_cols <- c("spawn_gradient_max", "spawn_channel_width_min",
                "spawn_mad_min", "rear_gradient_max",
                "rear_channel_width_min", "rear_mad_min")
  thr <- if (has_thr) {
    sprintf("SELECT %s FROM %s.log_parameters_habitat_thresholds
              WHERE config_hash = %s AND species_code = %s",
            paste(sprintf("%s AS %s", .lnk_export_num(thr_cols), thr_cols),
                  collapse = ", "),
            schema, hash, spq)
  } else {
    sprintf("SELECT %s",
            paste(sprintf("NULL::double precision AS %s", thr_cols),
                  collapse = ", "))
  }
  acc <- if (has_fresh) {
    sprintf("SELECT %s AS access_gradient_max FROM %s.log_parameters_fresh
              WHERE config_hash = %s AND species_code = %s",
            .lnk_export_num("access_gradient_max"), schema, hash, spq)
  } else {
    "SELECT NULL::double precision AS access_gradient_max"
  }
  flag <- function(f) sprintf("coalesce(h.%s, false) AS %s", f, f)
  ratio <- function(num, den, as) {
    sprintf("%s / nullif(%s, 0) AS %s", num, den, as)
  }
  source <- .lnk_export_discharge_source(run$discharge_source[[1]])
  if (!.lnk_export_discharge_filled(run)) {
    discharge <- .lnk_discharge_sql(wsg = wsg, fill = FALSE, source = source)
  } else if (is.null(discharge)) {
    discharge <- .lnk_export_discharge_stage(conn, wsg, source)
    on.exit(.lnk_export_discharge_drop(conn, discharge), add = TRUE)
  }
  if (.lnk_export_discharge_filled(run)) {
    # What is left are equality joins within one group. Where the statistics
    # lack the group the planner expects 1 segment and loops over the whole
    # group once per segment (35 s on 23,859 segments, growing with the
    # square; link#681). Not for an unfilled build: its join is to the whole
    # discharge table, which a hash would read in full for every query.
    nestloop <- DBI::dbGetQuery(conn, "SHOW enable_nestloop")[[1]]
    DBI::dbExecute(conn, "SET enable_nestloop = off")
    on.exit(try(DBI::dbExecute(conn, paste("SET enable_nestloop =", nestloop)),
                silent = TRUE), add = TRUE)
  }

  sql <- sprintf(
    "WITH thr AS (%s), acc AS (%s)
     SELECT s.blue_line_key::integer AS blue_line_key,
            s.downstream_route_measure::double precision
              AS downstream_route_measure,
            s.upstream_route_measure::double precision
              AS upstream_route_measure,
            s.linear_feature_id::integer AS linear_feature_id,
            s.watershed_group_code::text AS watershed_group_code,
            s.stream_order::integer AS stream_order,
            s.edge_type::integer AS edge_type,
            s.length_metre::double precision AS length_metre,
            s.gradient::double precision AS gradient,
            s.channel_width::double precision AS channel_width,
            s.channel_width_source::text AS channel_width_source,
            d.mad_m3s::double precision AS mad_m3s,
            d.mad_m3s_source::text AS mad_m3s_source,
            %s, %s, %s, %s, %s,
            %s AS has_barriers_dnstr,
            %s AS access,
            %s AS mapping_code_barrier,
            %s,
            %s, %s, %s,
            %s, %s, %s
       FROM %s.streams s
       LEFT JOIN %s h ON h.id_segment = s.id_segment
        AND h.watershed_group_code = s.watershed_group_code
       %s
       %s
       LEFT JOIN %s d ON d.linear_feature_id = s.linear_feature_id
       LEFT JOIN thr ON true
       LEFT JOIN acc ON true
      WHERE s.watershed_group_code = %s
      ORDER BY s.blue_line_key, s.downstream_route_measure",
    thr, acc,
    flag("accessible"), flag("spawning"), flag("rearing"),
    flag("lake_rearing"), flag("wetland_rearing"),
    if (has_acc) paste0("a.", acc_col) else "NULL::boolean",
    if (has_code) sprintf("a.%s::integer", code_col) else "NULL::integer",
    if (has_map) {
      sprintf("nullif(split_part(m.%s, ';', 2), '')", map_col)
    } else {
      "NULL::text"
    },
    ratio("s.gradient", "acc.access_gradient_max", "accessible_ratio_gradient"),
    ratio("s.channel_width", "thr.spawn_channel_width_min", "spawning_ratio_cw"),
    ratio("d.mad_m3s", "thr.spawn_mad_min", "spawning_ratio_mad"),
    ratio("s.gradient", "thr.spawn_gradient_max", "spawning_ratio_gradient"),
    ratio("s.channel_width", "thr.rear_channel_width_min", "rearing_ratio_cw"),
    ratio("d.mad_m3s", "thr.rear_mad_min", "rearing_ratio_mad"),
    ratio("s.gradient", "thr.rear_gradient_max", "rearing_ratio_gradient"),
    schema, hab,
    if (has_acc || has_code) {
      sprintf("LEFT JOIN %s a ON a.id_segment = s.id_segment
                AND a.watershed_group_code = s.watershed_group_code", acc_tbl)
    } else {
      ""
    },
    if (has_map) {
      sprintf("LEFT JOIN %s m ON m.id_segment = s.id_segment
                AND m.watershed_group_code = s.watershed_group_code", map_tbl)
    } else {
      ""
    },
    discharge,
    DBI::dbQuoteLiteral(conn, wsg))

  out <- .lnk_df_plain(DBI::dbGetQuery(conn, sql))
  n <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::integer AS n FROM %s.streams
      WHERE watershed_group_code = %s",
    schema, DBI::dbQuoteLiteral(conn, wsg)))$n
  if (nrow(out) != n) {
    stop(sprintf(
      "%s %s %s: %d export rows for %d segments (a join fanned out)",
      schema, wsg, sp, nrow(out), n), call. = FALSE)
  }
  .lnk_export_conform(out)
}

#' Whether the build an export reads filled its discharge
#' @noRd
.lnk_export_discharge_filled <- function(run) {
  isTRUE(as.logical(run$discharge_fill[[1]]))
}

#' Read one group's filled discharge into a temp table, for the export to join
#'
#' Joined inline, the fill's per-line lookups can be planned once per segment,
#' each time scanning the whole discharge table: over 31 min for one group and
#' species, where this takes seconds on any plan (link#681). It is what
#' `.lnk_discharge_join()` and `.lnk_discharge_coverage()` do for the same
#' reason. Every species of the group joins the one table, so the export makes
#' it once per source and group. A line the source holds twice stays twice:
#' `.lnk_export_rows()` refuses the fan-out.
#'
#' @param conn DBI connection.
#' @param wsg One watershed group code.
#' @param source A discharge source (`.lnk_discharge_sources()`).
#' @return The temp table's name, qualified with `pg_temp`.
#' @noRd
.lnk_export_discharge_stage <- function(conn, wsg, source) {
  name <- sprintf("zz_lnk_export_discharge_%s_%s", source, tolower(wsg))
  tbl <- paste0("pg_temp.", name)
  .lnk_db_execute(conn, sprintf(
    "CREATE TEMP TABLE %s AS
     SELECT d.linear_feature_id, d.mad_m3s, d.mad_m3s_source FROM %s d",
    name, .lnk_discharge_sql(wsg = wsg, fill = TRUE, source = source)))
  ok <- FALSE
  on.exit(if (!ok) .lnk_export_discharge_drop(conn, tbl), add = TRUE)
  .lnk_db_execute(conn, sprintf("CREATE INDEX ON %s (linear_feature_id)", tbl))
  .lnk_db_execute(conn, sprintf("ANALYZE %s", tbl))
  ok <- TRUE
  tbl
}

#' Drop the export's temp tables. Runs from `on.exit()`, so a connection that
#' has failed does not replace the error that ended the export.
#' @noRd
.lnk_export_discharge_drop <- function(conn, tables) {
  for (t in tables) {
    try(DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", t)),
        silent = TRUE)
  }
  invisible(NULL)
}

#' Parse a Postgres text[] as RPostgres returns it (`"{BT,CH}"`).
#' @noRd
.lnk_pg_array <- function(x) {
  x <- as.character(x)
  if (length(x) == 0L || is.na(x) || !nzchar(x) || identical(x, "{}")) {
    return(character(0))
  }
  v <- strsplit(gsub("^\\{|\\}$", "", x), ",", fixed = TRUE)[[1]]
  gsub('^"|"$', "", v)
}

#' The log row each exported group was built by.
#'
#' The latest row per group (`date_start`, then `run_id`) is the build the
#' persist holds. A group is exportable only when that row names `config` and
#' finished (`date_end` set): without it there is no `config_hash`, so no
#' record of the thresholds or the bundle that produced the flags. A NULL
#' `run_uid` (a single-group run outside a dispatch) is accepted.
#'
#' @param wsgs `NULL` for every exportable group the schema holds (others are
#'   named in a message), or the groups to export (any that fails stops).
#' @param strict With named `wsgs`, `FALSE` skips a group this schema cannot
#'   export instead of stopping (another schema of the config may hold its
#'   build); the caller checks that every named group was exported somewhere.
#' @return The log rows, one per group, sorted by group.
#' @noRd
.lnk_export_runs <- function(conn, schema, config, wsgs = NULL,
                             strict = TRUE) {
  .lnk_validate_identifier(schema, "schema")
  if (!.lnk_table_exists(conn, paste0(schema, ".log"))) {
    stop(schema, " has no log table: nothing records which build it holds",
         call. = FALSE)
  }
  held <- DBI::dbGetQuery(conn, sprintf(
    "SELECT DISTINCT watershed_group_code::text AS wsg FROM %s.streams",
    schema))$wsg
  log <- .lnk_df_plain(DBI::dbGetQuery(conn, sprintf(
    "SELECT DISTINCT ON (watershed_group_code) *
       FROM %s.log
      ORDER BY watershed_group_code, date_start DESC, run_id DESC", schema)))
  log$watershed_group_code <- as.character(log$watershed_group_code)
  # A log written before a column existed (e.g. `discharge_fill`, #305) reads
  # it as NA, which is what an older build means by it.
  for (n in setdiff(names(cols_log), names(log))) log[[n]] <- rep(NA, nrow(log))

  why <- vapply(held, function(w) {
    r <- log[log$watershed_group_code == w, , drop = FALSE]
    if (nrow(r) == 0L) return("no log row")
    if (!identical(r$config_name[[1]], config)) {
      return(sprintf("latest build is config '%s'", r$config_name[[1]]))
    }
    if (is.na(r$date_end[[1]])) return("latest build did not finish")
    if (is.na(r$config_hash[[1]])) return("latest build logged no config_hash")
    sp <- r$schema_persist[[1]]
    if (!is.null(sp) && !is.na(sp) && !identical(sp, schema)) {
      return(sprintf("latest build logged schema '%s'", sp))
    }
    ""
  }, character(1))

  if (is.null(wsgs)) {
    skip <- why[nzchar(why)]
    if (length(skip) > 0L) {
      message(sprintf(
        "%s: %d of %d groups not exported (%s)", schema, length(skip),
        length(held),
        paste(sprintf("%s: %s", names(skip), skip)[seq_len(min(5L, length(skip)))],
              collapse = "; ")),
        if (length(skip) > 5L) "; ..." else "")
    }
    wsgs <- names(why)[!nzchar(why)]
  } else if (!strict) {
    wsgs <- intersect(wsgs, names(why)[!nzchar(why)])
  } else {
    absent <- setdiff(wsgs, held)
    bad <- why[intersect(wsgs, held)]
    bad <- bad[nzchar(bad)]
    if (length(absent) > 0L || length(bad) > 0L) {
      stop(schema, ": cannot export ",
           paste(c(sprintf("%s (not in streams)", absent),
                   sprintf("%s (%s)", names(bad), bad)), collapse = ", "),
           call. = FALSE)
    }
  }
  if (length(wsgs) == 0L && strict) {
    stop(schema, ": no group has a finished build of config '", config, "'",
         call. = FALSE)
  }
  out <- log[log$watershed_group_code %in% wsgs, , drop = FALSE]
  out <- out[order(out$watershed_group_code), , drop = FALSE]
  skip <- why[nzchar(why) & !names(why) %in% wsgs]
  attr(out, "skipped") <- as.list(skip)
  attr(out, "recompute") <- .lnk_export_recompute(conn, schema, out)
  out
}

#' Finished recomputes of each group after its build.
#'
#' The cross-group recompute rewrites `streams_access`, which is where
#' `has_barriers_dnstr` comes from, and since link#349 settles the habitat flags
#' on it, so it is part of what the export reads.
#' @return `<schema>.log_recompute` rows, or NULL where the table is absent.
#' @noRd
.lnk_export_recompute <- function(conn, schema, runs) {
  if (!.lnk_table_exists(conn, paste0(schema, ".log_recompute"))) return(NULL)
  rc <- .lnk_df_plain(DBI::dbGetQuery(conn, sprintf(
    "SELECT * FROM %s.log_recompute
      WHERE watershed_group_code = ANY($1) AND date_end IS NOT NULL
      ORDER BY watershed_group_code, date_start", schema),
    params = list(paste0("{", paste(runs$watershed_group_code,
                                    collapse = ","), "}"))))
  rc$watershed_group_code <- as.character(rc$watershed_group_code)
  after <- vapply(seq_len(nrow(rc)), function(i) {
    w <- runs$date_start[runs$watershed_group_code == rc$watershed_group_code[i]]
    length(w) == 1L && rc$date_start[i] > w
  }, logical(1))
  rc[after, , drop = FALSE]
}

#' FWA top-level drainage of each group: the first field of its outlet's
#' watershed code, labelled by region (`inst/extdata/wsg_regions.csv`).
#' @noRd
.lnk_wsg_drainage <- function(wsgs) {
  r <- utils::read.csv(.lnk_wsg_regions_path(), stringsAsFactors = FALSE,
                       colClasses = "character")
  missing <- setdiff(wsgs, r$watershed_group_code)
  if (length(missing) > 0L) {
    stop("no outlet in wsg_regions.csv for: ",
         paste(missing, collapse = ", "), call. = FALSE)
  }
  r <- r[match(wsgs, r$watershed_group_code), , drop = FALSE]
  data.frame(watershed_group_code = wsgs,
             code = sub("\\..*$", "", r$wscode_outlet),
             drainage = r$region, stringsAsFactors = FALSE)
}

#' Write a data frame to Parquet through duckdb: zstd, one thread (so the bytes
#' are reproducible), to a temporary file renamed into place.
#' @noRd
.lnk_parquet_write <- function(df, path, order_by = NULL) {
  if (!requireNamespace("duckdb", quietly = TRUE)) {
    stop("writing Parquet needs the duckdb package", call. = FALSE)
  }
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, "SET threads = 1")
  duckdb::duckdb_register(con, "lnk_df", .lnk_df_plain(df))
  tmp <- paste0(path, ".tmp")
  ord <- ""
  if (length(order_by) > 0L) {
    ord <- paste(" ORDER BY", paste(order_by, collapse = ", "))
  }
  DBI::dbExecute(con, sprintf(
    "COPY (SELECT * FROM lnk_df%s) TO %s (FORMAT parquet, COMPRESSION zstd)",
    ord, DBI::dbQuoteString(con, tmp)))
  if (!file.rename(tmp, path)) {
    stop("could not move ", tmp, " into place", call. = FALSE)
  }
  invisible(path)
}

#' Size and md5 of files under `root`, keyed by their path relative to it.
#' @noRd
.lnk_file_entry <- function(root, key) {
  p <- file.path(root, key)
  data.frame(key = key, bytes = as.numeric(file.size(p)),
             md5 = unname(tools::md5sum(p)), stringsAsFactors = FALSE)
}

#' Write once: a file that exists must already hold this record.
#'
#' Provenance and bundle files are evidence and are never overwritten. A new
#' copy is written beside the old and compared; the old bytes are kept when it
#' matches. `same` compares content where bytes are not stable: Parquet's
#' footer names the writer's version, so a duckdb upgrade or another host
#' re-serialises an unchanged record to other bytes.
#' @noRd
.lnk_write_once <- function(path, write, same = NULL) {
  if (!file.exists(path)) {
    write(path)
    return(invisible(path))
  }
  tmp <- paste0(path, ".new")
  on.exit(unlink(tmp), add = TRUE)
  write(tmp)
  if (identical(unname(tools::md5sum(tmp)), unname(tools::md5sum(path))) ||
      (!is.null(same) && isTRUE(same(path, tmp)))) {
    return(invisible(path))
  }
  stop(path, " is already written with different content. Provenance is ",
       "written once; a changed record means a changed build, which needs ",
       "its own run.", call. = FALSE)
}

#' Do two Parquet files hold the same record?
#'
#' Same rows in the same order on every column of the old file, and any
#' column only the new one has is entirely NA: a log column added since the
#' record was written (`.lnk_log_align_columns()`) is not a changed record.
#' @noRd
.lnk_parquet_same <- function(old, new) {
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  rd <- function(f) {
    DBI::dbGetQuery(con, sprintf(
      "SELECT * FROM read_parquet(%s, hive_partitioning = false)",
      DBI::dbQuoteString(con, f)))
  }
  a <- rd(old)
  b <- rd(new)
  if (nrow(a) != nrow(b) || !all(names(a) %in% names(b))) return(FALSE)
  extra <- setdiff(names(b), names(a))
  if (!all(vapply(b[extra], function(x) all(is.na(x)), logical(1)))) {
    return(FALSE)
  }
  isTRUE(all.equal(a, b[names(a)], check.attributes = FALSE))
}

#' Snapshot of `provenance.source_artifact` for the hosts a config's builds
#' ran on, stored by content.
#'
#' The table is upserted as primitives are reloaded, so it is this database's
#' record at export time, not the run's (that is `log_input.artifact_*`,
#' #265). Keyed by the md5 of its bytes, each distinct snapshot is kept and
#' none is ever overwritten.
#' @return One file entry, or NULL where the table is absent.
#' @noRd
.lnk_export_source_artifact <- function(conn, hosts, root) {
  sa <- .lnk_artifact_table()
  if (!.lnk_table_exists(conn, sa)) return(NULL)
  rows <- .lnk_df_plain(DBI::dbGetQuery(conn, sprintf(
    "SELECT * FROM %s WHERE host = ANY($1) ORDER BY host, table_name, url",
    sa), params = list(paste0("{", paste(unique(stats::na.omit(hosts)),
                                         collapse = ","), "}"))))
  dir <- file.path(root, "provenance", "source_artifact")
  tmp <- file.path(dir, ".snapshot.parquet")
  on.exit(unlink(tmp), add = TRUE)
  .lnk_parquet_write(rows, tmp)
  key <- sprintf("provenance/source_artifact/%s.parquet",
                 unname(tools::md5sum(tmp)))
  if (!file.exists(file.path(root, key)) &&
      !file.rename(tmp, file.path(root, key))) {
    stop("could not move the source_artifact snapshot into place",
         call. = FALSE)
  }
  e <- .lnk_file_entry(root, key)
  e$kind <- "provenance"
  e$run_key <- NA_character_
  e
}

#' Provenance key of one build: `run_uid=<uid>/run_id=<id>`, or `run_id=<id>`
#' for a build that belonged to no dispatch.
#'
#' Keyed per build, not per dispatch: a finished build's log row and inputs do
#' not change, while a dispatch's set of rows grows as its other groups close
#' and depends on which schemas an export reads.
#' @noRd
.lnk_run_key <- function(run) {
  uid <- as.character(run$run_uid[[1]])
  id <- as.character(run$run_id[[1]])
  ok <- function(x) grepl("^[A-Za-z0-9_.:+-]+$", x)
  if (!ok(id)) stop("run_id not usable in a path: ", id, call. = FALSE)
  if (is.na(uid) || !nzchar(uid)) return(paste0("run_id=", id))
  if (!ok(uid)) stop("run_uid not usable in a path: ", uid, call. = FALSE)
  paste0("run_uid=", uid, "/run_id=", id)
}

#' Provenance key of a config hash's parameter snapshots.
#' @noRd
.lnk_hash_key <- function(hash) {
  hex <- sub("^sha256:", "", hash)
  if (!grepl("^[A-Za-z0-9]+$", hex)) {
    stop("config_hash not usable in a path: ", hash, call. = FALSE)
  }
  paste0("config_hash=", hex)
}

#' Write each build's evidence, once, under keys that cannot change.
#'
#' Per build (`provenance/<run key>/`): its `log` row and its `log_input`
#' rows. Per config hash (`provenance/config_hash=<hex>/`): the
#' `log_parameters_habitat_thresholds` and `log_parameters_fresh` snapshots
#' the build classified on. A dispatch is the set of builds sharing a
#' `run_uid`, listed in the manifest.
#' @param runs Log rows with `schema_export`.
#' @return A data frame of written files: `key`, `kind`, `run_key`, `bytes`,
#'   `md5`.
#' @noRd
.lnk_export_provenance <- function(conn, runs, root) {
  out <- list()
  put <- function(df, key, run_key) {
    rownames(df) <- NULL
    .lnk_write_once(file.path(root, key), function(p) {
      .lnk_parquet_write(df, p)
    }, same = .lnk_parquet_same)
    e <- .lnk_file_entry(root, key)
    e$kind <- "provenance"
    e$run_key <- run_key
    out[[length(out) + 1L]] <<- e
  }
  for (i in seq_len(nrow(runs))) {
    sch <- runs$schema_export[[i]]
    id <- runs$run_id[[i]]
    k <- .lnk_run_key(runs[i, ])
    put(.lnk_df_plain(DBI::dbGetQuery(conn, sprintf(
      "SELECT * FROM %s.log WHERE run_id = $1", sch), params = list(id))),
      sprintf("provenance/%s/log.parquet", k), k)
    put(.lnk_df_plain(DBI::dbGetQuery(conn, sprintf(
      "SELECT * FROM %s.log_input WHERE run_id = $1 ORDER BY table_name", sch),
      params = list(id))),
      sprintf("provenance/%s/log_input.parquet", k), k)
  }
  hashes <- unique(runs[, c("config_hash", "schema_export")])
  for (h in unique(hashes$config_hash)) {
    k <- .lnk_hash_key(h)
    for (t in c("log_parameters_habitat_thresholds", "log_parameters_fresh")) {
      got <- lapply(hashes$schema_export[hashes$config_hash == h], function(s) {
        if (!.lnk_table_exists(conn, paste0(s, ".", t))) return(NULL)
        .lnk_df_plain(DBI::dbGetQuery(conn, sprintf(
          "SELECT * FROM %s.%s WHERE config_hash = $1 ORDER BY species_code",
          s, t), params = list(h)))
      })
      got <- Filter(function(x) !is.null(x) && nrow(x) > 0L, got)
      if (length(got) == 0L) next
      put(got[[1]], sprintf("provenance/%s/%s.parquet", k, t), k)
    }
  }
  do.call(rbind, out)
}

#' Publish the files a logged `config_hash` was computed over.
#'
#' Possible only where today's bundle hashes the same: the files are then the
#' bytes the run read. Otherwise the bundle moved since the build, and the
#' manifest says so instead of publishing files the run never saw.
#' @return A list: `bundles` (one entry per hash) and `files` (data frame of
#'   written files).
#' @noRd
.lnk_export_bundle <- function(config, hashes, root) {
  cfg <- tryCatch(suppressMessages(lnk_config(config)), error = function(e) NULL)
  current <- if (is.null(cfg)) NA_character_ else .lnk_config_hash(cfg)
  bundles <- list()
  files <- list()
  for (h in hashes) {
    if (is.null(cfg)) {
      bundles[[length(bundles) + 1L]] <- list(
        config_hash = h, prefix = NULL,
        reason = sprintf("link ships no config named '%s'", config))
      next
    }
    if (!identical(h, current)) {
      bundles[[length(bundles) + 1L]] <- list(
        config_hash = h, prefix = NULL,
        reason = sprintf("bundle has changed since the build (now %s)", current))
      next
    }
    prefix <- paste0("config/", sub("^sha256:", "sha256-", h))
    f <- .lnk_config_files(cfg)
    f <- f[f$digest != "MISSING", , drop = FALSE]
    f <- f[order(f$rel, method = "radix"), , drop = FALSE]
    rel_key <- sub("^(extends|fresh|link):", "\\1/", f$rel)
    for (i in seq_len(nrow(f))) {
      key <- paste0(prefix, "/", rel_key[i])
      .lnk_write_once(file.path(root, key), function(p) {
        dir.create(dirname(p), recursive = TRUE, showWarnings = FALSE)
        if (!file.copy(f$path[i], p, overwrite = TRUE)) {
          stop("could not copy ", f$path[i], call. = FALSE)
        }
      })
      e <- .lnk_file_entry(root, key)
      e$kind <- "bundle"
      e$run_key <- NA_character_
      files[[length(files) + 1L]] <- e
    }
    bundles[[length(bundles) + 1L]] <- list(
      config_hash = h, prefix = prefix,
      files = lapply(seq_len(nrow(f)), function(i) {
        list(name = f$rel[i], key = paste0(prefix, "/", rel_key[i]),
             sha256 = f$digest[i])
      }))
  }
  list(bundles = bundles, files = do.call(rbind, files))
}

#' Each build's streams digest against the rows the export reads (#334).
#'
#' The digest a run logged at its finish (`log.streams_md5`) is recomputed
#' over the persisted rows the export is about to publish. A difference means
#' the rows are not that build's (another build or a consolidate replaced
#' them after the log row): the export stops. A build logged before the
#' digest existed reads "no digest", which is reported, not refused.
#' @return Per run row, "match" or "no digest".
#' @noRd
.lnk_export_streams_digest <- function(conn, runs) {
  logged <- if ("streams_md5" %in% names(runs)) {
    as.character(runs$streams_md5)
  } else {
    rep(NA_character_, nrow(runs))
  }
  out <- character(nrow(runs))
  for (i in seq_len(nrow(runs))) {
    if (is.na(logged[i])) {
      out[i] <- "no digest"
      next
    }
    now <- .lnk_streams_md5(conn, runs$schema_export[[i]],
                            runs$watershed_group_code[[i]])
    if (!identical(now, logged[i])) {
      stop(sprintf(paste0(
        "%s %s: the persisted streams are not the ones run %s logged ",
        "(streams_md5 %s now, %s at the run's finish); re-model the group ",
        "or export the build that wrote them"),
        runs$schema_export[[i]], runs$watershed_group_code[[i]],
        runs$run_id[[i]], now, logged[i]), call. = FALSE)
    }
    out[i] <- "match"
  }
  out
}

#' A config's builds summarised by the output vocabulary's four axes.
#'
#' Each run row already carries its own tokens; this names the set, per axis,
#' so a reader of `access` knows which `acc` rule made code 2 without reading
#' every run. Builds logged before #414 carry none and are counted, not
#' guessed.
#' @param runs The config's exported `log` rows.
#' @return A list: `cut`, `acc`, `grad`, `flow` (sorted distinct tokens) and
#'   `untokened` (builds with no token on an axis).
#' @noRd
.lnk_export_tokens <- function(runs) {
  axes <- c(cut = "token_cut", acc = "token_acc", grad = "token_grad",
            flow = "token_flow")
  out <- lapply(axes, function(col) {
    v <- if (col %in% names(runs)) as.character(runs[[col]]) else
      rep(NA_character_, nrow(runs))
    I(sort(unique(v[!is.na(v) & nzchar(v)]), method = "radix"))
  })
  untok <- vapply(axes, function(col) {
    v <- if (col %in% names(runs)) as.character(runs[[col]]) else
      rep(NA_character_, nrow(runs))
    sum(is.na(v) | !nzchar(v))
  }, numeric(1))
  c(out, list(untokened = as.list(untok)))
}

#' Timestamps as ISO 8601 UTC strings, for JSON.
#' @noRd
.lnk_json_rows <- function(df) {
  for (n in names(df)) {
    if (inherits(df[[n]], "POSIXt")) {
      df[[n]] <- ifelse(is.na(df[[n]]), NA_character_,
                        format(df[[n]], "%Y-%m-%dT%H:%M:%OS3Z", tz = "UTC"))
    }
  }
  df
}

#' Write `manifest.json` under `root`, atomically.
#' @noRd
.lnk_manifest_write <- function(root, parts, files, configs,
                                built = Sys.time(), group_parts = NULL,
                                dependencies = NULL, tiles = NULL,
                                tiles_diff = NULL, rollup = NULL) {
  m <- list(
    manifest_version = 1L,
    id = sub("/segment$", "", .lnk_export_dataset()),
    built = format(as.POSIXct(built), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    provenance = list(
      link_version = as.character(utils::packageVersion("link")),
      link_sha = .lnk_pkg_git_sha("link"),
      link_dirty = .lnk_pkg_git_dirty("link")
    ),
    datasets = c(list(list(
      dataset = .lnk_export_dataset(),
      schema = list(package = "crate",
                    version = as.character(utils::packageVersion("crate")),
                    entry = "nge/habitat/fwa/v1/segment",
                    url = .lnk_export_spec_url(),
                    cols = .lnk_export_spec()$canonical$cols)
    )), lapply(names(.lnk_export_group_tables()), function(t) {
      # one part per group: the persisted rows other groups' walks read (#465)
      list(dataset = .lnk_export_group_dataset(t),
           schema = list(package = "link", source = paste0("cols_", t),
                         cols = .lnk_export_group_spec(t)))
    })),
    configs = configs,
    parts = parts,
    group_parts = if (is.null(group_parts)) list() else group_parts,
    dependencies = dependencies,
    # one PMTiles file per config, built after the export (link#335)
    tiles = if (is.null(tiles)) list() else tiles,
    # one PMTiles file per pair of configs, built after the tiles (link#593)
    tiles_diff = if (is.null(tiles_diff)) list() else tiles_diff,
    # one roll-up table over every config, written after the parts (link#631)
    rollup = if (is.null(rollup)) list() else rollup,
    files = files
  )
  path <- file.path(root, "manifest.json")
  tmp <- tempfile(tmpdir = root, fileext = ".json")
  jsonlite::write_json(m, tmp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null", dataframe = "rows")
  if (!file.rename(tmp, path)) {
    unlink(tmp)
    stop("could not move the manifest into place", call. = FALSE)
  }
  invisible(path)
}

#' Publish link's habitat flags per config as Parquet + manifest
#'
#' Writes a local tree, the layout of `s3://fresh-bc/habitat/fwa/v1/`, from
#' persisted link runs: one long-form row per stream segment, config and
#' species, keyed by FWA position, with the flags, the size and gradient
#' values the run tested, and their ratios to the run's thresholds. A
#' `manifest.json` names each part's md5 and the log rows of the builds that
#' produced it; [lnk_catalog()] reads it and [lnk_db_load()] loads the parts
#' into PostgreSQL.
#'
#' ```
#' <root>/manifest.json
#' <root>/segment/config=<config>/species=<sp>/part-<code>.parquet
#' <root>/barriers/config=<config>/part-<group>.parquet
#' <root>/barrier_overrides/config=<config>/part-<group>.parquet
#' <root>/barrier_override_evidence/config=<config>/part-<group>.parquet
#' <root>/dependencies/rule=line.parquet
#' <root>/inputs/<cabd_dams|pscis_assessment>/<content md5>.parquet
#' <root>/provenance/run_uid=<uid>/run_id=<id>/{log,log_input}.parquet
#' <root>/provenance/config_hash=<hex>/log_parameters_*.parquet
#' <root>/config/sha256-<hex>/<bundle files>
#' <root>/tiles/, <root>/rollup/        written after, from the parts
#' ```
#'
#' Rules the export holds to:
#' - **Key.** `(blue_line_key, downstream_route_measure,
#'   upstream_route_measure)`. Break points differ by config, so neither
#'   `linear_feature_id` nor link's per-group `id_segment` is a key; cut a
#'   segment's line from the FWA blue line at its measures.
#' - **Which groups.** A group is exported only when its latest log row is a
#'   finished build of the config; there is no other record of the thresholds
#'   or bundle behind its flags. Provenance is keyed per build; a build outside
#'   a dispatch (`run_uid` NULL) is kept under `provenance/run_id=<run_id>/`.
#' - **Species.** Every segment has a row for every species the config models
#'   in the exported groups; a species with no habitat in a group reads FALSE.
#' - **Discharge.** `mad_m3s` is the discharge the run classified on, with its
#'   logged fill, so `*_ratio_mad` agrees with the flags.
#' - **Ratios.** Use the thresholds the run logged at its `config_hash`. A build
#'   that logged none (before link's #282) has NA ratios for spawning and
#'   rearing.
#' - **What an override rests on.** `barrier_override_evidence` lists, for each
#'   barrier lifted for a species, the fish records (key, recorded code, date
#'   and group) or habitat rows that lifted it, with the rule as applied. A
#'   build from before link 0.84.0 recorded none: its group has no such part,
#'   and a message names it.
#' - **Bundle files.** Published under `config/` only when today's bundle
#'   hashes the same as the build; otherwise the manifest records why not.
#' - **Provenance.** Written once: a provenance file that already exists with
#'   different bytes stops the export.
#' - **Tiles and the roll-up table.** Built from the parts after an export
#'   ([lnk_tiles_build()], [lnk_tiles_diff_build()], [lnk_scenario_rollup()]).
#'   An export drops the tiles of each config it names, and the roll-up table
#'   whichever config it names, since the table covers every config in the
#'   root. Build them again after.
#'
#' @param conn A DBI connection to the database holding the persist schemas.
#' @param configs Named character: names are link config names (as logged in
#'   `<schema>.log.config_name`), values the persist schema holding each. A
#'   config may name several schemas holding different groups.
#' @param root Directory to write. `segment/` and `manifest.json` are replaced;
#'   `provenance/` and `config/` accumulate.
#' @param wsgs Watershed groups to export, or `NULL` for every group with a
#'   finished build of its config (the others are named in a message).
#' @param species Species codes, or `NULL` for every species the config
#'   modelled in the exported groups.
#' @param shared_segmentation If `TRUE`, stop unless every schema exported
#'   holds the same segmentation in the groups they share. Set it when the
#'   configs are variants meant to be compared segment for segment.
#' @param replace An export replaces each config it names. By default it
#'   stops if that would drop a group or species the root already holds for
#'   the config, or put an older build of a group in place of a newer one;
#'   `TRUE` allows it.
#' @return The manifest path, invisibly.
#' @family export
#' @export
#' @examples
#' \dontrun{
#' conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
#'                     user = "postgres", password = "postgres")
#' root <- file.path(tempdir(), "habitat", "fwa", "v1")
#' lnk_scenario_export(conn, c(default = "fresh_default"), root,
#'                     wsgs = "DUNC", species = c("BT", "RB"))
#' cat <- lnk_catalog(file.path(root, "manifest.json"))
#' cat[, c("config", "species", "code", "rows", "md5")]
#' }
lnk_scenario_export <- function(conn, configs, root, wsgs = NULL,
                                species = NULL, shared_segmentation = FALSE,
                                replace = FALSE) {
  stopifnot(
    inherits(conn, "DBIConnection"),
    is.character(configs), length(configs) > 0L,
    !is.null(names(configs)), all(nzchar(names(configs))),
    is.character(root), length(root) == 1L, nzchar(root),
    is.null(wsgs) || is.character(wsgs),
    is.null(species) || is.character(species),
    is.logical(shared_segmentation), length(shared_segmentation) == 1L,
    is.logical(replace), length(replace) == 1L
  )
  for (s in configs) .lnk_validate_identifier(s, "schema")
  if (!is.null(species)) species <- toupper(species)
  if (!requireNamespace("duckdb", quietly = TRUE)) {
    stop("lnk_scenario_export() needs the duckdb package", call. = FALSE)
  }

  # one finished build per group, per schema. Named groups are asked of the
  # schemas of a config that hold them; each must be held by one of them.
  held <- lapply(configs, function(s) {
    .lnk_validate_identifier(s, "schema")
    DBI::dbGetQuery(conn, sprintf(
      "SELECT DISTINCT watershed_group_code::text AS w FROM %s.streams", s))$w
  })
  if (!is.null(wsgs)) {
    for (cf in unique(names(configs))) {
      nowhere <- setdiff(wsgs, unlist(held[names(configs) == cf]))
      if (length(nowhere) > 0L) {
        stop("config '", cf, "': ", paste(nowhere, collapse = ", "),
             " not in streams of ",
             paste(configs[names(configs) == cf], collapse = ", "),
             call. = FALSE)
      }
    }
  }
  # A named group is asked of every schema of its config that holds it, and
  # skipped where that copy is not a finished build of the config (a schema
  # may hold another config's build of it); it must be exported by one.
  runs <- lapply(seq_along(configs), function(i) {
    w <- if (is.null(wsgs)) NULL else intersect(wsgs, held[[i]])
    if (!is.null(wsgs) && length(w) == 0L) return(NULL)
    r <- .lnk_export_runs(conn, configs[[i]], names(configs)[i], w,
                          strict = FALSE)
    r$schema_export <- rep(configs[[i]], nrow(r))
    r$config_export <- rep(names(configs)[i], nrow(r))
    r
  })
  if (!is.null(wsgs)) {
    for (cf in unique(names(configs))) {
      idx <- which(names(configs) == cf)
      got <- unlist(lapply(runs[idx], function(r) r$watershed_group_code))
      miss <- setdiff(wsgs, got)
      if (length(miss) > 0L) {
        why <- unlist(lapply(idx, function(i) {
          sk <- attr(runs[[i]], "skipped")
          sk <- sk[intersect(names(sk), miss)]
          if (length(sk) == 0L) return(NULL)
          sprintf("%s in %s (%s)", names(sk), configs[[i]], unlist(sk))
        }))
        stop("config '", cf, "': cannot export ", paste(why, collapse = ", "),
             call. = FALSE)
      }
    }
  }
  # a config must export something, from one schema or another
  for (cf in unique(names(configs))) {
    n <- sum(vapply(runs[names(configs) == cf], function(r) {
      if (is.null(r)) 0L else nrow(r)
    }, integer(1)))
    if (n == 0L) {
      stop("config '", cf, "': no group has a finished build of it in ",
           paste(configs[names(configs) == cf], collapse = ", "),
           call. = FALSE)
    }
  }
  # every schema's reasons, kept before schemas that exported nothing drop out
  skipped_all <- lapply(stats::setNames(nm = unique(names(configs))),
                        function(cf) {
    idx <- which(names(configs) == cf)
    do.call(rbind, lapply(idx, function(i) {
      sk <- attr(runs[[i]], "skipped")
      if (length(sk) == 0L) return(NULL)
      data.frame(wsg = names(sk), schema = configs[[i]],
                 reason = unlist(sk, use.names = FALSE),
                 stringsAsFactors = FALSE)
    }))
  })
  keep_schema <- vapply(runs, function(r) !is.null(r) && nrow(r) > 0L,
                        logical(1))
  configs <- configs[keep_schema]
  runs <- runs[keep_schema]
  # a group comes from one schema per config
  for (cf in unique(names(configs))) {
    w <- unlist(lapply(runs[names(configs) == cf],
                       function(r) r$watershed_group_code))
    dup <- unique(w[duplicated(w)])
    if (length(dup) > 0L) {
      stop("config '", cf, "': ", paste(dup, collapse = ", "),
           " held by more than one schema", call. = FALSE)
    }
  }
  # a dispatch belongs to one config
  uid <- unique(do.call(rbind, lapply(runs, function(r) {
    r[!is.na(r$run_uid), c("run_uid", "config_export"), drop = FALSE]
  })))
  if (!is.null(uid) && anyDuplicated(uid$run_uid) > 0L) {
    stop("run_uid shared across configs: ",
         paste(unique(uid$run_uid[duplicated(uid$run_uid)]), collapse = ", "),
         call. = FALSE)
  }
  if (isTRUE(shared_segmentation) && length(unique(configs)) > 1L) {
    common <- Reduce(intersect, lapply(runs, function(r) r$watershed_group_code))
    if (length(common) == 0L) {
      stop("shared_segmentation: the schemas share no group", call. = FALSE)
    }
    .lnk_hvb_check_segmentation(conn, unique(unname(configs)), common)
  }

  built <- Sys.time()
  exported_by <- list(
    link_version = as.character(utils::packageVersion("link")),
    link_sha = .lnk_pkg_git_sha("link"),
    link_dirty = .lnk_pkg_git_dirty("link"),
    crate_version = as.character(utils::packageVersion("crate")),
    # names and types in order (#333); before 0.85.0, the md5 of link's YAML
    contract_md5 = .lnk_export_contract_md5())
  dir.create(root, recursive = TRUE, showWarnings = FALSE)
  prev <- .lnk_manifest_previous(root, unique(names(configs)))
  # New parts are written to a staging tree and swapped in only once every
  # config has succeeded, so a failure leaves the published tree as it was.
  stage <- file.path(root, ".staging")
  unlink(stage, recursive = TRUE)
  on.exit(unlink(stage, recursive = TRUE), add = TRUE)

  parts <- list(prev$parts)
  files <- list(prev$files)
  group_parts <- list(prev$group_parts)
  cfg_entries <- prev$configs
  # Each group's filled discharge, read once and kept across the species loop
  # (link#681): `<source> <group>` to its temp table.
  staged <- list()
  on.exit(.lnk_export_discharge_drop(conn, unlist(staged)), add = TRUE)
  for (cf in unique(names(configs))) {
    r_set <- runs[names(configs) == cf]
    r_cf <- do.call(rbind, r_set)
    rc_cf <- do.call(rbind, lapply(r_set, attr, "recompute"))
    skipped <- .lnk_export_skipped(skipped_all[[cf]], r_cf$watershed_group_code,
                                   named = wsgs)
    sp_wsg <- lapply(r_cf$species, .lnk_pg_array)
    if (!is.null(species)) sp_wsg <- lapply(sp_wsg, intersect, species)
    names(sp_wsg) <- r_cf$watershed_group_code
    sp_cf <- sort(unique(unlist(sp_wsg)))
    if (length(sp_cf) == 0L) {
      stop("config '", cf, "': the exported builds modelled none of the ",
           "species asked for", call. = FALSE)
    }
    dr <- .lnk_wsg_drainage(r_cf$watershed_group_code)
    for (sp in sp_cf) {
      for (code in sort(unique(dr$code))) {
        w_code <- sort(dr$watershed_group_code[dr$code == code])
        w_code <- w_code[vapply(w_code, function(w) sp %in% sp_wsg[[w]],
                                logical(1))]
        if (length(w_code) == 0L) next
        rows <- do.call(rbind, lapply(w_code, function(w) {
          run <- r_cf[r_cf$watershed_group_code == w, , drop = FALSE]
          flow <- NULL
          if (.lnk_export_discharge_filled(run)) {
            source <- .lnk_export_discharge_source(run$discharge_source[[1]])
            at <- paste(source, w)
            if (is.null(staged[[at]])) {
              staged[[at]] <<- .lnk_export_discharge_stage(conn, w, source)
            }
            flow <- staged[[at]]
          }
          .lnk_export_rows(conn, run$schema_export[[1]], w, sp, run,
                           discharge = flow)
        }))
        key <- sprintf("segment/config=%s/species=%s/part-%s.parquet",
                       cf, sp, code)
        .lnk_parquet_write(rows, file.path(stage, key),
                           order_by = c("watershed_group_code",
                                        "blue_line_key",
                                        "downstream_route_measure"))
        e <- .lnk_file_entry(stage, key)
        parts[[length(parts) + 1L]] <- data.frame(
          key = key, dataset = .lnk_export_dataset(), config = cf,
          species = sp, code = code,
          drainage = paste(unique(dr$drainage[dr$code == code]),
                           collapse = "; "),
          wsgs = paste(w_code, collapse = ","),
          rows = nrow(rows), bytes = e$bytes, md5 = e$md5,
          stringsAsFactors = FALSE)
      }
    }

    # the rows other groups' downstream walks read, from the same builds (#465)
    holders <- .lnk_export_barrier_holders(conn, unique(r_cf$schema_export))
    for (i in seq_len(nrow(r_cf))) {
      group_parts[[length(group_parts) + 1L]] <- .lnk_export_group_parts(
        conn, r_cf$schema_export[[i]], cf, r_cf$watershed_group_code[[i]],
        r_cf$run_id[[i]], as.character(r_cf$link_version[[i]]), stage)
    }
    no_ev <- setdiff(r_cf$watershed_group_code, unlist(lapply(
      group_parts[-1], function(g) {
        g$wsg[g$config == cf & g$dataset ==
                .lnk_export_group_dataset("barrier_override_evidence")]
      })))
    if (length(no_ev) > 0L) {
      message("config '", cf, "': no records behind the barrier overrides of ",
              paste(sort(no_ev), collapse = ", "), ", whose builds (link ",
              paste(sort(unique(r_cf$link_version[
                r_cf$watershed_group_code %in% no_ev]), na.last = TRUE),
                collapse = ", "), ") did not record them: link does from 0.84.0")
    }

    prov <- .lnk_export_provenance(conn, r_cf, root)
    rc_files <- .lnk_export_recompute_files(rc_cf, root)
    sa_file <- .lnk_export_source_artifact(conn, r_cf$host, root)
    hashes <- unique(r_cf$config_hash)
    bnd <- .lnk_export_bundle(cf, hashes, root)
    # CABD and PSCIS by content where the build's are held now (#465)
    inp <- .lnk_export_inputs(conn, r_cf, root)
    files[[length(files) + 1L]] <- rbind(prov, rc_files, sa_file, bnd$files,
                                         inp$files)

    thr_logged <- vapply(hashes, function(h) {
      any(vapply(unique(r_cf$schema_export), function(s) {
        t <- paste0(s, ".log_parameters_habitat_thresholds")
        .lnk_table_exists(conn, t) && nrow(DBI::dbGetQuery(conn, sprintf(
          "SELECT 1 FROM %s WHERE config_hash = $1 LIMIT 1", t),
          params = list(h))) > 0L
      }, logical(1)))
    }, logical(1))

    d_src <- vapply(r_cf$discharge_source, .lnk_export_discharge_source,
                    character(1), USE.NAMES = FALSE)
    dtbl <- sort(unique(vapply(d_src, .lnk_discharge_tbl, character(1))))
    sa <- .lnk_artifact_table()
    d_art <- if (.lnk_table_exists(conn, sa)) {
      .lnk_json_rows(.lnk_df_plain(DBI::dbGetQuery(conn, sprintf(
        "SELECT * FROM %s WHERE table_name = ANY($1)
          ORDER BY table_name, host, url", sa),
        params = list(paste0("{", paste(dtbl, collapse = ","), "}")))))
    }
    d_wet <- if (any(d_src == "wet")) {
      .lnk_export_wet_load(conn, r_cf[d_src == "wet", , drop = FALSE])
    }
    # the segments exported are the ones the build persisted (#334)
    dig <- .lnk_export_streams_digest(conn, r_cf)
    keep <- setdiff(names(r_cf), c("schema_export", "config_export"))
    run_rows <- .lnk_json_rows(r_cf[, keep, drop = FALSE])
    run_rows$species <- lapply(r_cf$species, function(x) I(.lnk_pg_array(x)))
    run_rows$wsg_upstream <- lapply(r_cf$wsg_upstream,
                                    function(x) I(.lnk_pg_array(x)))
    run_rows$model <- .lnk_export_model(cf, r_cf)
    run_rows$streams_digest <- dig
    run_rows$provenance_key <- vapply(seq_len(nrow(r_cf)), function(i) {
      paste0("provenance/", .lnk_run_key(r_cf[i, ]))
    }, character(1))
    run_rows$parameters_key <- paste0("provenance/",
                                      vapply(r_cf$config_hash, .lnk_hash_key,
                                             character(1), USE.NAMES = FALSE))
    run_rows$inputs <- unname(inp$runs[r_cf$run_id])
    run_rows$recompute_keys <- lapply(r_cf$watershed_group_code, function(w) {
      ids <- if (is.null(rc_cf)) character(0) else
        rc_cf$recompute_id[rc_cf$watershed_group_code == w]
      I(if (length(ids) == 0L) character(0) else
        paste0("provenance/recompute_id=", ids))
    })
    cfg_entries[[cf]] <- list(
      config = cf,
      # when this config's parts were exported; .lnk_manifest_regressions()
      # refuses an older export whose parts differ
      exported = format(built, "%Y-%m-%dT%H:%M:%OS3Z", tz = "UTC"),
      # the link that computed these parts' derived columns; the manifest's
      # top-level provenance names only the last export into the root
      exported_by = exported_by,
      schema_persist = I(unique(r_cf$schema_export)),
      # "held": every group the schemas held (a group outside wsgs and skipped
      # was not held, so no walk read rows of it); "named": the groups asked for
      scope = if (is.null(wsgs)) "held" else "named",
      # groups with rows in the config's barriers or barrier_overrides, which
      # is what a downstream walk reads (held in streams or not)
      barrier_holders = I(holders),
      wsgs = I(r_cf$watershed_group_code),
      species = I(sp_cf),
      skipped = skipped,
      run_uids = I(sort(unique(as.character(stats::na.omit(r_cf$run_uid))))),
      config_hashes = I(unname(hashes)),
      # what the builds are, by the output vocabulary (#414): one token per
      # axis when every build agrees, several listed when they do not.
      # acc names which records made access code 2 (#423).
      tokens = .lnk_export_tokens(r_cf),
      # how many builds' streams digests match the rows exported, and how
      # many logged none (built before #334); a mismatch stops the export
      streams_digest = as.list(table(factor(dig, c("match", "no digest")))),
      thresholds_logged = as.list(thr_logged),
      discharge = list(
        # one table when every build read one source; several otherwise
        table = if (length(dtbl) == 1L) dtbl else I(dtbl),
        source = stats::setNames(as.list(d_src), r_cf$watershed_group_code),
        fill = stats::setNames(as.list(as.logical(r_cf$discharge_fill)),
                               r_cf$watershed_group_code),
        source_artifact = d_art,
        source_artifact_snapshot = if (is.null(sa_file)) NULL else sa_file$key,
        source_artifact_scope = paste(
          "provenance.source_artifact rows of the exporting database at",
          "export time, not a record of the hosts the builds ran on"),
        wet_load = d_wet),
      bundles = bnd$bundles,
      runs = run_rows
    )
  }

  # which groups' per-group parts a one-group run fetches (#465)
  dependencies <- .lnk_export_dependencies(
    conn, stage,
    groups = unique(unlist(lapply(runs, function(r) r$watershed_group_code))),
    schemas = unique(unname(configs)))

  # An export replaces each config it names wholesale: refuse one that would
  # drop a group or species the root holds for it, or put an older build of a
  # group in place of a newer one.
  if (!replace && file.exists(file.path(root, "manifest.json"))) {
    old_m <- jsonlite::fromJSON(file.path(root, "manifest.json"),
                                simplifyVector = FALSE)
    new_m <- list(parts = lapply(parts[-1], as.list),
                  group_parts = lapply(group_parts[-1], as.list),
                  configs = unname(cfg_entries))
    lost <- .lnk_manifest_regressions(old_m, new_m, unique(names(configs)))
    if (length(lost) > 0L) {
      stop("this export would replace what the root holds: ",
           paste(lost, collapse = "; "),
           ". Export them too, or pass replace = TRUE.", call. = FALSE)
    }
  }
  for (cf in unique(names(configs))) {
    dest <- file.path(root, "segment", paste0("config=", cf))
    unlink(dest, recursive = TRUE)
    src <- file.path(stage, "segment", paste0("config=", cf))
    dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
    if (!file.rename(src, dest)) {
      stop("could not move the staged parts of config '", cf, "' into place",
           call. = FALSE)
    }
    .lnk_export_group_swap(root, stage, cf)
    # its tiles were built from the parts just replaced (link#335)
    unlink(Sys.glob(file.path(root, "tiles", "v*",
                              paste0("config=", cf, ".pmtiles"))))
    # and so were the change tiles naming it (link#593)
    .lnk_tiles_diff_unlink(root, cf)
  }
  .lnk_export_dependencies_swap(root, stage)
  # the roll-up table covers every config, so any export makes it stale (#631)
  unlink(Sys.glob(file.path(root, "rollup", "v*")), recursive = TRUE)
  parts <- do.call(rbind, parts)
  parts <- parts[order(parts$key, method = "radix"), , drop = FALSE]
  files <- do.call(rbind, files)
  files <- files[!duplicated(files$key), , drop = FALSE]
  files <- files[order(files$key, method = "radix"), , drop = FALSE]
  group_parts <- do.call(rbind, group_parts)
  group_parts <- group_parts[order(group_parts$key, method = "radix"), ,
                             drop = FALSE]
  cfg_entries <- unname(cfg_entries[order(names(cfg_entries), method = "radix")])
  # a config it names loses its tiles, built from the parts it replaced;
  # BUILD's --tiles makes them again (link#335). The roll-up table is never
  # carried forward: `rollup` is left empty (link#631)
  invisible(.lnk_manifest_write(root, parts, files, cfg_entries, built,
                                group_parts = group_parts,
                                dependencies = dependencies,
                                tiles = prev$tiles,
                                tiles_diff = prev$tiles_diff))
}

#' Groups the export asked for and no schema of the config exported, one
#' reason each (`schema: reason`, joined where several schemas hold the group);
#' a JSON object, `{}` when none. Asked for: every held group under
#' `wsgs = NULL`, the named ones otherwise.
#' @noRd
.lnk_export_skipped <- function(sk, exported, named = NULL) {
  empty <- structure(list(), names = character(0))
  if (is.null(sk) || nrow(sk) == 0L) return(empty)
  sk <- sk[!sk$wsg %in% exported, , drop = FALSE]
  if (!is.null(named)) sk <- sk[sk$wsg %in% named, , drop = FALSE]
  if (nrow(sk) == 0L) return(empty)
  w <- sort(unique(sk$wsg))
  stats::setNames(lapply(w, function(g) {
    x <- sk[sk$wsg == g, , drop = FALSE]
    paste(sprintf("%s: %s", x$schema, x$reason), collapse = "; ")
  }), w)
}

#' (group, species) pairs a manifest's parts hold for a config.
#' @noRd
.lnk_manifest_pairs <- function(parts, config) {
  p <- Filter(function(x) identical(x$config, config), parts)
  unique(unlist(lapply(p, function(x) {
    paste(strsplit(x$wsgs %||% "", ",", fixed = TRUE)[[1]], x$species,
          sep = ":")
  })))
}

#' The build behind each group of a config entry: `run_id` and `date_start`,
#' from the entry's runs (a data frame while exporting, a list once read).
#' @noRd
.lnk_entry_builds <- function(entry) {
  r <- entry$runs
  if (is.null(r) || length(r) == 0L) {
    return(data.frame(wsg = character(0), run_id = character(0),
                      date_start = character(0)))
  }
  if (!is.data.frame(r)) {
    r <- data.frame(
      watershed_group_code = vapply(r, function(x) x$watershed_group_code,
                                    character(1)),
      run_id = vapply(r, function(x) x$run_id, character(1)),
      date_start = vapply(r, function(x) x$date_start %||% NA_character_,
                          character(1)),
      stringsAsFactors = FALSE)
    r$recompute_keys <- lapply(entry$runs, function(x) {
      as.character(unlist(x$recompute_keys))
    })
  }
  out <- data.frame(wsg = as.character(r$watershed_group_code),
                    run_id = as.character(r$run_id),
                    date_start = as.character(r$date_start),
                    stringsAsFactors = FALSE)
  out$recompute_keys <- if (is.null(r$recompute_keys)) {
    rep(list(character(0)), nrow(out))
  } else {
    lapply(r$recompute_keys, function(x) as.character(unlist(x)))
  }
  out
}

#' What replacing `old` with `new` would lose, per config.
#'
#' The one judgement of "does this tree still cover what was there", used by
#' the export (against the root it writes) and by PUBLISH (against the live
#' bucket), so the two cannot disagree. For each config of `old` named in
#' `configs`:
#' - absent from `new`;
#' - a group:species pair `old` holds and `new` does not;
#' - a per-group part (`barriers`, `barrier_overrides`,
#'   `barrier_override_evidence`) `old` holds and `new` does not;
#' - a group whose build in `new` started before the one in `old` (a
#'   different `run_id` with an earlier `date_start`);
#' - a group with the same build in both whose `new` export misses a
#'   recompute `old` had (the recompute rewrites `has_barriers_dnstr`);
#' - an export of the config older than `old`'s (`exported`) whose parts
#'   differ: the same builds read at an earlier state (recompute, discharge
#'   table, export code), which no build identity shows.
#'
#' @param old,new Manifests as lists: `parts` (each with `config`, `species`,
#'   `wsgs`) and `configs` (each with `config` and `runs`).
#' @param configs Configs to judge.
#' @return Character: one line per problem; empty when nothing is lost.
#' @noRd
.lnk_manifest_regressions <- function(old, new, configs) {
  cfg_of <- function(m, cf) {
    Filter(function(x) identical(x$config, cf), m$configs)
  }
  out <- character(0)
  for (cf in configs) {
    o <- cfg_of(old, cf)
    if (length(o) == 0L) next
    n <- cfg_of(new, cf)
    if (length(n) == 0L) {
      out <- c(out, sprintf("config '%s' is dropped", cf))
      next
    }
    lost <- setdiff(.lnk_manifest_pairs(old$parts, cf),
                    .lnk_manifest_pairs(new$parts, cf))
    if (length(lost) > 0L) {
      out <- c(out, sprintf(
        "config '%s' drops %d group:species pair(s) (%s%s)", cf, length(lost),
        paste(utils::head(lost, 5L), collapse = ", "),
        if (length(lost) > 5L) ", ..." else ""))
    }
    # per-group parts (#465); a manifest from before them holds none to lose
    g_lost <- setdiff(.lnk_manifest_group_pairs(old$group_parts, cf),
                      .lnk_manifest_group_pairs(new$group_parts, cf))
    if (length(g_lost) > 0L) {
      out <- c(out, sprintf(
        "config '%s' drops %d per-group part(s) (%s%s)", cf, length(g_lost),
        paste(utils::head(g_lost, 5L), collapse = ", "),
        if (length(g_lost) > 5L) ", ..." else ""))
    }
    ob <- .lnk_entry_builds(o[[1]])
    nb <- .lnk_entry_builds(n[[1]])
    m <- merge(ob, nb, by = "wsg", suffixes = c("_old", "_new"))
    # ISO 8601 UTC strings of one format compare as text
    older <- m$wsg[m$run_id_old != m$run_id_new &
                     !is.na(m$date_start_old) & !is.na(m$date_start_new) &
                     m$date_start_new < m$date_start_old]
    if (length(older) > 0L) {
      out <- c(out, sprintf(
        "config '%s' replaces a newer build with an older one in %s", cf,
        paste(older, collapse = ", ")))
    }
    same <- m[m$run_id_old == m$run_id_new, , drop = FALSE]
    fewer <- same$wsg[vapply(seq_len(nrow(same)), function(i) {
      length(setdiff(same$recompute_keys_old[[i]],
                     same$recompute_keys_new[[i]])) > 0L
    }, logical(1))]
    if (length(fewer) > 0L) {
      out <- c(out, sprintf(
        "config '%s' misses a recompute the other holds in %s", cf,
        paste(fewer, collapse = ", ")))
    }
    md5s <- function(mf) {
      p <- Filter(function(x) identical(x$config, cf), mf$parts)
      sort(vapply(p, function(x) as.character(x$md5 %||% NA), character(1)))
    }
    eo <- o[[1]]$exported %||% NA_character_
    en <- n[[1]]$exported %||% NA_character_
    if (!is.na(eo) && !is.na(en) && en < eo &&
        !identical(md5s(old), md5s(new))) {
      out <- c(out, sprintf(
        "config '%s' was exported at %s, before the %s export it would replace, and its parts differ",
        cf, en, eo))
    }
  }
  out
}

#' Which load of wet's discharge the builds read, against the one exported
#'
#' wet's loader writes the manifest it loaded from, its build time and its
#' commit into the table's comment, and a run copies that comment into
#' `<schema>.log_input` at open (link#331). The export reads `mad_m3s` from
#' the table as it is now, so its values agree with the flags only while
#' those match: `matches` says whether every build logged the load the
#' exporting database carries. The comparison drops the `; subset ...` wet
#' appends to a partial load (`months` / `pick_only`): a host loaded with the
#' annual pick only and one with every month hold the same annual values from
#' the same build. A build from before the comment was logged reads NA, and
#' `matches` is then NA.
#' @noRd
.lnk_export_wet_load <- function(conn, runs) {
  tbl <- .lnk_discharge_tbl("wet")
  logged <- unlist(lapply(unique(runs$schema_export), function(s) {
    t <- paste0(s, ".log_input")
    if (!.lnk_table_exists(conn, t)) return(NA_character_)
    has <- "table_comment" %in% names(DBI::dbGetQuery(conn, sprintf(
      "SELECT * FROM %s LIMIT 0", t)))
    if (!has) return(NA_character_)
    ids <- runs$run_id[runs$schema_export == s]
    got <- DBI::dbGetQuery(conn, sprintf(
      "SELECT run_id, table_comment FROM %s
        WHERE table_name = $1 AND run_id = ANY($2)", t),
      params = list(tbl, paste0("{", paste(ids, collapse = ","), "}")))
    got$table_comment[match(ids, got$run_id)]
  }))
  current <- DBI::dbGetQuery(conn,
    "SELECT obj_description(to_regclass($1), 'pg_class') AS c",
    params = list(tbl))$c
  uniq <- sort(unique(logged), na.last = TRUE)
  build <- .lnk_discharge_wet_load_id
  list(
    table = tbl,
    logged = I(as.list(uniq)),
    current = current,
    matches = if (anyNA(logged) || is.na(current)) NA else
      all(build(logged) == build(current)))
}

#' The discharge source a logged build read (#331)
#'
#' NA (a log row from before `discharge_source` was logged) is `fwapg`, which
#' every such build read.
#' @noRd
.lnk_export_discharge_source <- function(x) {
  if (is.null(x) || length(x) == 0L || is.na(x)) return("fwapg")
  .lnk_discharge_source_check(as.character(x), "log row")
}

#' The habitat model (`cw` or `mad`) each build classified on.
#'
#' Not logged per group; resolvable from the bundle's method table only when
#' today's bundle is the one the build hashed, so NA otherwise.
#' @noRd
.lnk_export_model <- function(config, runs) {
  cfg <- tryCatch(suppressMessages(lnk_config(config)),
                  error = function(e) NULL)
  out <- rep(NA_character_, nrow(runs))
  if (is.null(cfg)) return(out)
  ok <- runs$config_hash == .lnk_config_hash(cfg)
  if (any(ok)) {
    method <- .lnk_habitat_method_read(
      suppressMessages(.lnk_habitat_method_csv(cfg)))
    out[ok] <- .lnk_wsg_model(method, runs$watershed_group_code[ok])
  }
  out
}

#' Write each recompute's log row under `provenance/recompute_id=<id>/`.
#' @noRd
.lnk_export_recompute_files <- function(rc, root) {
  if (is.null(rc) || nrow(rc) == 0L) return(NULL)
  do.call(rbind, lapply(seq_len(nrow(rc)), function(i) {
    id <- rc$recompute_id[i]
    if (!grepl("^[A-Za-z0-9_.:+-]+$", id)) {
      stop("recompute_id not usable in a path: ", id, call. = FALSE)
    }
    k <- paste0("recompute_id=", id)
    key <- sprintf("provenance/%s/log_recompute.parquet", k)
    .lnk_write_once(file.path(root, key), function(p) {
      .lnk_parquet_write(rc[i, , drop = FALSE], p)
    }, same = .lnk_parquet_same)
    e <- .lnk_file_entry(root, key)
    e$kind <- "provenance"
    e$run_key <- k
    e
  }))
}

#' What an existing manifest in `root` keeps for the configs not re-exported.
#'
#' A tree holds every config published to it, and an export replaces only the
#' configs it names. So the previous manifest's parts and entries for the
#' others are carried forward, after checking each part is still on disk with
#' the md5 the manifest records. Provenance and bundle files are kept for all
#' configs: they are written once and never removed.
#' @noRd
.lnk_manifest_previous <- function(root, configs) {
  path <- file.path(root, "manifest.json")
  empty <- list(parts = NULL, files = NULL, group_parts = NULL,
                configs = list(), tiles = NULL, tiles_diff = NULL)
  if (!file.exists(path)) return(empty)
  m <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  keep_parts <- Filter(function(p) !p$config %in% configs, m$parts)
  # One tree, one column contract: parts written under an earlier one (before
  # access, #423, or mapping_code_barrier, #630) cannot sit beside new parts under a manifest naming the new.
  if (length(keep_parts) > 0L) {
    seg <- Filter(function(d) identical(d$dataset, .lnk_export_dataset()),
                  m$datasets)
    was <- if (length(seg)) {
      vapply(seg[[1]]$schema$cols, function(x) paste(x$name, x$type),
             character(1))
    }
    now <- paste(names(.lnk_export_cols()), .lnk_export_cols())
    if (!identical(was, now)) {
      stop("the manifest in ", root, " holds parts of ",
           paste(sort(unique(vapply(keep_parts, function(p) p$config,
                                    character(1)))), collapse = ", "),
           " under an earlier column contract; export ",
           "those configs too, so every part holds the same columns",
           call. = FALSE)
    }
  }
  parts <- if (length(keep_parts) > 0L) {
    do.call(rbind, lapply(keep_parts, function(p) {
      f <- file.path(root, p$key)
      if (!file.exists(f) || !identical(unname(tools::md5sum(f)), p$md5)) {
        stop("the manifest in ", root, " lists ", p$key, ", which is ",
             "missing or changed; re-export config '", p$config,
             "' or start from an empty root", call. = FALSE)
      }
      data.frame(key = p$key, dataset = p$dataset, config = p$config,
                 species = p$species, code = p$code,
                 drainage = p$drainage %||% NA_character_,
                 wsgs = p$wsgs %||% NA_character_, rows = p$rows,
                 bytes = p$bytes, md5 = p$md5, stringsAsFactors = FALSE)
    }))
  }
  files <- if (length(m$files) > 0L) {
    do.call(rbind, lapply(m$files, function(f) {
      data.frame(key = f$key, bytes = f$bytes, md5 = f$md5, kind = f$kind,
                 run_key = f$run_key %||% NA_character_,
                 stringsAsFactors = FALSE)
    }))
  }
  keep_cfg <- Filter(function(x) !x$config %in% configs, m$configs)
  names(keep_cfg) <- vapply(keep_cfg, function(x) x$config, character(1))
  list(parts = parts, files = files,
       group_parts = .lnk_manifest_previous_groups(root, m, configs),
       configs = keep_cfg,
       tiles = .lnk_manifest_previous_tiles(root, m, configs),
       tiles_diff = .lnk_manifest_previous_tiles_diff(root, m, configs))
}

#' The tiles a re-export keeps: those of the configs it does not name.
#'
#' Each must still be on disk with its md5, built from the parts the manifest
#' keeps for its config, and under this link's tiles contract for its key's
#' version; a config the export names loses its tiles,
#' which were built from the parts it replaces (link#335).
#' @noRd
.lnk_manifest_previous_tiles <- function(root, m, configs) {
  keep <- Filter(function(e) !e$config %in% configs, m$tiles)
  for (e in keep) {
    f <- file.path(root, e$key)
    if (!file.exists(f) || !identical(unname(tools::md5sum(f)), e$md5)) {
      stop("the manifest in ", root, " lists ", e$key, ", which is missing ",
           "or changed (", .lnk_tiles_key_remedy(e$config, e$key, "export"),
           ")",
           call. = FALSE)
    }
  }
  stale <- c(.lnk_manifest_tiles_stale(list(parts = m$parts, tiles = keep)),
             .lnk_manifest_tiles_contract_stale(keep))
  if (length(stale) > 0L) {
    stop("the manifest in ", root, ": ", paste(stale, collapse = "; "),
         call. = FALSE)
  }
  if (length(keep) == 0L) NULL else keep
}
# nolint end: indentation_linter
