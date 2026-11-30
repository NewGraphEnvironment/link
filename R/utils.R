# Internal utilities — not exported
# These are the building blocks every lnk_* function uses.

#' Null-coalescing operator
#' @noRd
`%||%` <- function(x, y) if (is.null(x)) y else x # nolint: object_name_linter.

#' Read a YAML file as UTF-8, whatever the session's locale
#'
#' `yaml::read_yaml()` reads through a connection that converts to the native
#' encoding, so under `LC_CTYPE=C` a file holding a non-ASCII byte (the
#' bundles' rules and manifests hold em-dashes) reads as NULL or a truncated
#' list, with only a warning (link#511). Reading the lines as UTF-8 and
#' parsing them is fresh's form for its own rules read. Every YAML read in
#' `R/` goes through here; `test-yaml_locale.R` refuses a bare one.
#'
#' @param path Path to a YAML file.
#' @return The parsed YAML.
#' @noRd
.lnk_yaml_read <- function(path) {
  yaml::yaml.load(readLines(path, encoding = "UTF-8", warn = FALSE),
                  error.label = path)
}

#' Quote a literal string for SQL (doubles single-quotes)
#' @noRd
.lnk_quote_literal <- function(x) {
  if (!is.character(x) || length(x) != 1L) {
    stop("x must be a single string", call. = FALSE)
  }
  paste0("'", gsub("'", "''", x, fixed = TRUE), "'")
}

#' Execute SQL statement with error context
#' @noRd
.lnk_db_execute <- function(conn, sql) {
  tryCatch(
    DBI::dbExecute(conn, sql),
    error = function(e) {
      stop(
        "SQL execution failed:\n",
        conditionMessage(e), "\n",
        "Statement: ", substr(sql, 1, 200),
        call. = FALSE
      )
    }
  )
}

#' The statement a `statement_timeout` cancelled, from a calling handler
#'
#' fresh executes SQL with a bare `DBI::dbExecute()`, so the cancel's error
#' says only "canceling statement due to statement timeout" (link#371). In a
#' `withCallingHandlers()` handler the stack has not unwound yet, and DBI's
#' generics hold the SQL as `statement` (link's [.lnk_db_execute()] as `sql`),
#' so walking `frames` innermost-first finds it. An error re-thrown on its way
#' out (`DBI::dbWithTransaction()` rolls back and re-stops) has lost those
#' frames, but one from [.lnk_db_execute()] carries `Statement: <sql>` in its
#' message, which is read first.
#'
#' @param e The condition.
#' @param frames `sys.frames()` taken inside the handler.
#' @param width Characters kept of the whitespace-squished statement.
#' @return NULL when `e` is not a statement-timeout cancel; otherwise the
#'   statement, or `"<statement not found>"`.
#' @noRd
.lnk_timeout_statement <- function(e, frames, width = 160L) {
  if (!grepl("statement timeout", conditionMessage(e), fixed = TRUE)) {
    return(NULL)
  }
  squish <- function(v) {
    s <- gsub("[[:space:]]+", " ", trimws(v))
    if (nchar(s) > width) s <- paste0(substr(s, 1L, width - 3L), "...")
    s
  }
  in_msg <- regmatches(conditionMessage(e),
                       regexpr("Statement: .*", conditionMessage(e)))
  if (length(in_msg) == 1L && nzchar(trimws(sub("^Statement: ", "", in_msg)))) {
    return(squish(sub("^Statement: ", "", in_msg)))
  }
  for (f in rev(frames)) {
    for (nm in c("statement", "sql")) {
      # A binding may be an unforced promise; forcing it must not raise here.
      v <- tryCatch(get0(nm, envir = f, inherits = FALSE), error = function(err) NULL)
      if (is.character(v) && length(v) == 1L && !is.na(v) && nzchar(trimws(v))) {
        return(squish(v))
      }
    }
  }
  "<statement not found>"
}

#' Check if a table exists (schema-aware)
#' @noRd
.lnk_table_exists <- function(conn, table) {
  parts <- .lnk_parse_table(table)
  DBI::dbExistsTable(conn, DBI::Id(schema = parts$schema, table = parts$table))
}

#' Parse schema-qualified table name into schema + table
#' @noRd
.lnk_parse_table <- function(table) {
  parts <- strsplit(table, "\\.")[[1]]
  if (length(parts) == 2) {
    list(schema = parts[1], table = parts[2])
  } else if (length(parts) == 1) {
    list(schema = "public", table = parts[1])
  } else {
    stop("Invalid table name: '", table, "'. Expected 'schema.table' or 'table'.",
         call. = FALSE)
  }
}

#' Validate SQL identifier (guard against injection)
#' Allowlist approach: only alphanumeric, underscores, and dots (for schema.table)
#' @noRd
.lnk_validate_identifier <- function(x, label = "identifier") {
  if (!is.character(x) || length(x) != 1 || nchar(x) == 0) {
    stop(label, " must be a non-empty string.", call. = FALSE)
  }
  if (!grepl("^[a-zA-Z_][a-zA-Z0-9_.]*$", x)) {
    stop(label, " contains disallowed characters: '", x, "'.", call. = FALSE)
  }
  invisible(x)
}

#' Quote a SQL identifier
#' @noRd
.lnk_quote_id <- function(conn, x) {
  DBI::dbQuoteIdentifier(conn, x)
}

#' Quote a schema-qualified table name for SQL interpolation
#' @noRd
.lnk_quote_table <- function(conn, table) {
  parts <- .lnk_parse_table(table)
  id <- DBI::Id(schema = parts$schema, table = parts$table)
  as.character(DBI::dbQuoteIdentifier(conn, id))
}

#' Build WHERE clause from named list of filters
#' Column names are validated and quoted. Requires conn for proper SQL quoting.
#' @noRd
.lnk_build_where <- function(conn, filters) {
  if (is.null(filters) || length(filters) == 0) {
    return("")
  }
  clauses <- vapply(names(filters), function(col) {
    .lnk_validate_identifier(col, "filter column name")
    quoted_col <- DBI::dbQuoteIdentifier(conn, col)
    val <- filters[[col]]
    if (length(val) != 1) {
      stop("Filter for column '", col, "' must be a scalar, not length ",
           length(val), ".", call. = FALSE)
    }
    if (is.character(val)) {
      paste0(quoted_col, " = ", DBI::dbQuoteLiteral(conn, val))
    } else if (is.numeric(val)) {
      if (is.nan(val) || is.infinite(val)) {
        stop("Column '", col, "' has non-finite numeric value.", call. = FALSE)
      }
      paste0(quoted_col, " = ", DBI::dbQuoteLiteral(conn, val))
    } else if (is.logical(val)) {
      paste0(quoted_col, " = ", DBI::dbQuoteLiteral(conn, val))
    } else {
      stop("Unsupported filter type for column '", col, "'.", call. = FALSE)
    }
  }, character(1))
  paste("WHERE", paste(clauses, collapse = " AND "))
}

#' Get column names from a table
#' @noRd
.lnk_table_columns <- function(conn, table) {
  .lnk_validate_identifier(table, "table name")
  parts <- .lnk_parse_table(table)
  id <- DBI::Id(schema = parts$schema, table = parts$table)
  sql <- paste("SELECT * FROM", DBI::dbQuoteIdentifier(conn, id), "LIMIT 0")
  res <- DBI::dbSendQuery(conn, sql)
  on.exit(DBI::dbClearResult(res))
  DBI::dbColumnInfo(res)$name
}


# The species columns of a wsg_species_presence frame: everything but the key
# and `notes`. One definition, shared by every reader of the table (#290).
.lnk_presence_species_cols <- function(x) {
  setdiff(names(x), c("watershed_group_code", "notes"))
}

#' Species codes flagged present in a wsg_species_presence row.
#'
#' Treats every column except `watershed_group_code` and `notes` as a
#' species presence flag. Returns uppercased codes for cells equal to
#' the literal string `"t"`.
#'
#' Driven by the CSV header rather than a hardcoded vector so adding a
#' new species column (e.g. `ko`) propagates to every callsite without
#' a code edit. See link#106.
#' @noRd
.lnk_wsg_species_present <- function(row) {
  spp_cols <- .lnk_presence_species_cols(row)
  present <- vapply(spp_cols,
    function(x) identical(row[[x]], "t"), logical(1))
  toupper(spp_cols[present])
}


#' Persistent table names derived from `cfg$pipeline$schema`.
#'
#' Returns a list with the persistent table name for `streams` and a
#' constructor function `habitat_for(species)` that returns the
#' `streams_habitat_<sp>` name for a given species code (lowercased).
#' Per-WSG staging tables use a separate `working_<wsg>` schema and are
#' not surfaced here — this helper only exposes the persistent province-
#' wide targets.
#'
#' @noRd
.lnk_table_names <- function(cfg) {
  if (!inherits(cfg, "lnk_config")) {
    stop("cfg must be an lnk_config object", call. = FALSE)
  }
  schema <- cfg$pipeline$schema
  if (!is.character(schema) || length(schema) != 1L || !nzchar(schema)) {
    stop("cfg$pipeline$schema must be a non-empty string. Add it to ",
         "the bundle's config.yaml under `pipeline:`. See link#112.",
         call. = FALSE)
  }
  list(
    schema      = schema,
    streams     = paste0(schema, ".streams"),
    habitat_for = function(sp) {
      if (!is.character(sp) || length(sp) != 1L || !nzchar(sp)) {
        stop("sp must be a single non-empty species code", call. = FALSE)
      }
      paste0(schema, ".streams_habitat_", tolower(sp))
    }
  )
}


#' Per-WSG working schema name (`working_<wsg>`).
#'
#' Per-WSG staging tables (`working_<wsg>.streams`, `.streams_habitat`,
#' `.streams_breaks`) live here. Keeps each WSG's run-state isolated so
#' parallel workers and re-runs don't collide.
#'
#' @noRd
.lnk_working_schema <- function(aoi) {
  if (!is.character(aoi) || length(aoi) != 1L || !nzchar(aoi)) {
    stop("aoi must be a single non-empty WSG code", call. = FALSE)
  }
  paste0("working_", tolower(aoi))
}


#' Host identifier for provenance records.
#'
#' Returns `LNK_HOST_ALIAS` when set (the per-host alias convention — each
#' host sets it in `~/.Renviron`, e.g. `LNK_HOST_ALIAS=m4`), else the raw
#' node name. Centralising this is why `data-raw/logs/bcfp_baselines.csv`
#' historically mixed aliases (`m4`) with raw node names
#' (`runnervmmklqx`): the driver scripts honoured the env var and the R
#' helpers did not.
#'
#' @return A single non-empty string.
#' @noRd
.lnk_host <- function() {
  alias <- Sys.getenv("LNK_HOST_ALIAS", unset = "")
  if (nzchar(alias)) {
    return(alias)
  }
  node <- unname(Sys.info()[["nodename"]])
  if (is.null(node) || is.na(node) || !nzchar(node)) "unknown" else node
}


#' Which WSGs are already persisted in `<persist_schema>.streams`?
#'
#' Sibling of [.lnk_wsg_persisted()], which answers the same question for a
#' single WSG. Returns the whole set, for recording the cross-WSG state a
#' run starts from — link's per-WSG accumulation means a WSG's downstream
#' barrier tokens depend on which *other* WSGs were persisted first
#' (RUNBOOK §5), so the set is genuine provenance.
#'
#' Uses a recursive loose index scan rather than `SELECT DISTINCT`: the
#' persist table is province-wide (tens of millions of rows post-#223) and
#' a plain DISTINCT is a full HashAggregate. The recursion walks the
#' existing `watershed_group_code` btree one value at a time — ~250 index
#' probes instead of a full scan.
#'
#' @param conn DBI connection.
#' @param cfg An `lnk_config` object.
#' @return Sorted character vector; `character(0)` when the table is absent.
#' @noRd
.lnk_wsg_persisted_all <- function(conn, cfg) {
  if (!inherits(conn, "DBIConnection")) {
    stop("conn must be a DBI connection", call. = FALSE)
  }
  if (!inherits(cfg, "lnk_config")) {
    stop("cfg must be an lnk_config object", call. = FALSE)
  }

  tn <- .lnk_table_names(cfg)
  schema_lit <- DBI::dbQuoteLiteral(conn, tn$schema)

  # nolint start: indentation_linter
  has_table <- nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM information_schema.tables
      WHERE table_schema = %s AND table_name = 'streams' LIMIT 1",
    schema_lit))) > 0L
  if (!has_table) {
    return(character(0))
  }

  res <- DBI::dbGetQuery(conn, sprintf(
    "WITH RECURSIVE t AS (
       (SELECT watershed_group_code AS w FROM %1$s ORDER BY 1 LIMIT 1)
       UNION ALL
       SELECT (SELECT watershed_group_code FROM %1$s
                WHERE watershed_group_code > t.w ORDER BY 1 LIMIT 1)
         FROM t WHERE t.w IS NOT NULL)
     SELECT w FROM t WHERE w IS NOT NULL ORDER BY 1",
    tn$streams))
  # nolint end: indentation_linter

  if (is.null(res) || nrow(res) == 0L) character(0) else as.character(res$w)
}


#' Has the modelling pipeline persisted rows for this WSG?
#'
#' Probes `<persist_schema>.streams` for `watershed_group_code = aoi`.
#' Returns `TRUE` when the table exists and has at least one row for
#' the WSG; `FALSE` when the table is absent OR has no rows for the
#' WSG. PG state is the authoritative resume check;
#' RDS files are diagnostic side-artifacts.
#'
#' Cheap: information_schema probe + one LIMIT 1 query.
#'
#' @param conn DBI connection to the local pipeline database.
#' @param cfg An `lnk_config` object — provides `<persist_schema>` via
#'   `.lnk_table_names(cfg)$schema`.
#' @param aoi Watershed group code.
#' @return `TRUE` if persisted, `FALSE` otherwise.
#' @noRd
.lnk_wsg_persisted <- function(conn, cfg, aoi) {
  if (!inherits(conn, "DBIConnection")) {
    stop("conn must be a DBI connection", call. = FALSE)
  }
  if (!inherits(cfg, "lnk_config")) {
    stop("cfg must be an lnk_config object", call. = FALSE)
  }
  if (!is.character(aoi) || length(aoi) != 1L || !nzchar(aoi)) {
    stop("aoi must be a single non-empty WSG code", call. = FALSE)
  }

  tn <- .lnk_table_names(cfg)
  schema_lit <- DBI::dbQuoteLiteral(conn, tn$schema)

  # nolint start: indentation_linter
  has_table <- nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM information_schema.tables
      WHERE table_schema = %s AND table_name = 'streams' LIMIT 1",
    schema_lit))) > 0L
  if (!has_table) {
    return(FALSE)
  }

  aoi_lit <- DBI::dbQuoteLiteral(conn, aoi)
  nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM %s WHERE watershed_group_code = %s LIMIT 1",
    tn$streams, aoi_lit))) > 0L
  # nolint end: indentation_linter
}
