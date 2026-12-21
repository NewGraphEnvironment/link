#' Which crossings are human-made barriers, as rules (link#341)
#'
#' A bundle's `parameters_barrier_rules.csv` says which crossings count as
#' human-made barriers: the barrier-below marks of the access walk
#' (`has_barriers_*`, `dam_dnstr_ind`, the mapping code's second token), the
#' anthropogenic rows of the persisted `barriers` table and the per-crossing
#' totals' below-barrier km. A human-made barrier blocks no species: access is
#' decided by natural barriers alone.
#'
#' Rows sharing a `rule_id` are ANDed into one rule, different `rule_id`s are
#' ORed, a NULL value matches only `is_null`, and row order means nothing.
#' `applies_to` scopes a row to crossing sources. `column_name` is read from a
#' source in `.lnk_barrier_rule_sources`: the crossing row itself, the
#' crossing's PSCIS assessment, the bundle's own field assessment
#' (`overrides/crossing_assessments_link.csv`, link#557), or the correction of
#' its status in `overrides/user_pscis_barrier_status.csv` (link#630). Which assessment
#' wins where both exist is written in rules: an `is_null` row on the field
#' assessment ANDed with a rule on the province's says "the province's where
#' we have none". `species` accepts only `*` and `outcome` only
#' `barrier`: the columns exist so a later rule that blocks a species adds rows,
#' not a redesign.
#'
#' A bundle that declares no table runs the built-in rule `status`
#' (`barrier_status` in BARRIER, POTENTIAL), what link counted before rules
#' existed; `default` and `bcfishpass` declare it as their one row.
#'
#' @param cfg A config from [lnk_config()].
#' @param loaded Named list from [lnk_load_overrides()].
#' @return The rule rows, checked for shape (no database read), with `value`
#'   as text.
#' @noRd
.lnk_barrier_rules <- function(cfg, loaded) {
  r <- loaded$parameters_barrier_rules
  if (is.null(r)) return(.lnk_barrier_rules_builtin)
  miss <- setdiff(names(.lnk_barrier_rules_builtin), names(r))
  if (length(miss) > 0L) {
    stop("parameters_barrier_rules lacks column(s): ",
         paste(miss, collapse = ", "), call. = FALSE)
  }
  r <- as.data.frame(lapply(r, function(x) trimws(as.character(x))),
                     stringsAsFactors = FALSE)
  r[is.na(r)] <- NA_character_
  if (nrow(r) == 0L) {
    stop("parameters_barrier_rules has no rows: a bundle with no rules ",
         "would count no crossing as a barrier; leave the file out to run ",
         "the built-in rule", call. = FALSE)
  }
  id_ok <- !is.na(r$rule_id) & grepl("^[A-Za-z][A-Za-z0-9_]*$", r$rule_id)
  if (!all(id_ok)) {
    stop("parameters_barrier_rules: rule_id must start with a letter and hold ",
         "letters, digits or '_': ", paste(r$rule_id[!id_ok], collapse = ", "),
         call. = FALSE)
  }
  bad <- function(ok, what, x) {
    if (!all(ok)) {
      stop("parameters_barrier_rules: ", what, ": ",
           paste(unique(x[!ok]), collapse = ", "), call. = FALSE)
    }
  }
  bad(r$source_table %in% names(.lnk_barrier_rule_sources),
      "unknown source_table", r$source_table)
  bad(r$operator %in% .lnk_barrier_rule_operators, "unknown operator",
      r$operator)
  bad(!is.na(r$species) & r$species == "*",
      "species must be '*' (no rule blocks a species yet)", r$species)
  bad(!is.na(r$outcome) & r$outcome == "barrier",
      "outcome must be 'barrier' (no rule blocks a species yet)", r$outcome)
  bad(!is.na(r$column_name) & grepl("^[a-z_][a-z0-9_]*$", r$column_name),
      "column_name must be a lower-case name", r$column_name)
  scope <- strsplit(ifelse(is.na(r$applies_to), "", r$applies_to), ";",
                    fixed = TRUE)
  scope_ok <- vapply(scope, function(v) {
    v <- trimws(v)
    length(v) > 0L && (identical(v, "*") || all(v %in% .lnk_crossing_sources))
  }, logical(1))
  bad(scope_ok, "applies_to must be '*' or of PSCIS, CABD, MODELLED_CROSSINGS",
      r$applies_to)
  # pscis_assessment is a LEFT JOIN that matches PSCIS crossings only, so its
  # columns read NULL on every other crossing: scoped wider, an is_null row
  # would make every dam and modelled crossing a barrier.
  pa_scope <- vapply(scope, function(v) identical(trimws(v), "PSCIS"), logical(1))
  bad(r$source_table != "pscis_assessment" | pa_scope,
      "a pscis_assessment row must have applies_to PSCIS", r$rule_id)
  # field_assessment joins PSCIS and modelled crossings only: a dam never
  # joins, so scoped to CABD or `*` an is_null row would catch every dam.
  fa_scope <- vapply(scope, function(v) {
    v <- trimws(v)
    length(v) > 0L && all(v %in% c("PSCIS", "MODELLED_CROSSINGS"))
  }, logical(1))
  bad(r$source_table != "field_assessment" | fa_scope,
      "a field_assessment row must have applies_to PSCIS and/or MODELLED_CROSSINGS",
      r$rule_id)
  if (any(r$source_table == "field_assessment") &&
      is.null(loaded[["crossing_assessments_link"]])) {
    stop("parameters_barrier_rules: a rule reads field_assessment but the ",
         "bundle declares no crossing_assessments_link file: ",
         paste(unique(r$rule_id[r$source_table == "field_assessment"]),
               collapse = ", "), call. = FALSE)
  }
  # status_correction joins PSCIS crossings only, as pscis_assessment does.
  bad(r$source_table != "status_correction" | pa_scope,
      "a status_correction row must have applies_to PSCIS", r$rule_id)
  if (any(r$source_table == "status_correction") &&
      is.null(loaded[["user_pscis_barrier_status"]])) {
    stop("parameters_barrier_rules: a rule reads status_correction but the ",
         "bundle declares no user_pscis_barrier_status file: ",
         paste(unique(r$rule_id[r$source_table == "status_correction"]),
               collapse = ", "), call. = FALSE)
  }
  # The table's own checks, so a bad row stops before a run opens.
  .lnk_crossing_assessments_link(loaded)
  needs_value <- !r$operator %in% c("is_null", "not_null")
  bad(!needs_value | (!is.na(r$value) & nzchar(r$value)),
      "a value is needed for operator", r$operator)
  r
}

#' The built-in rule: the source's own status
#' @noRd
.lnk_barrier_rules_builtin <- data.frame(
  rule_id = "status", applies_to = "*", source_table = "crossings",
  column_name = "barrier_status", operator = "in", value = "BARRIER;POTENTIAL",
  species = "*", outcome = "barrier", date = NA_character_,
  source = "link (built in)", notes = NA_character_,
  stringsAsFactors = FALSE)

#' @noRd
.lnk_barrier_rule_operators <- c("in", "=", ">", ">=", "<", "<=", "is_null",
                                 "not_null")

#' @noRd
.lnk_crossing_sources <- c("PSCIS", "CABD", "MODELLED_CROSSINGS")

#' Where a barrier rule reads its column
#'
#' `table(schema, args)` gives the relation the column list is read from and
#' joined (`args$pscis_table` the province's view); `alias` names it in the
#' rules' query; `join` joins it (`%s`) to the crossings alias `c`; `derived`
#' adds columns computed from it; `prepare(conn, schema, args)`, when set,
#' builds the relation first.
#' @noRd
.lnk_barrier_rule_sources <- list(
  crossings = list(
    table = function(schema, args) paste0(schema, ".crossings"),
    alias = "c", join = NULL, derived = NULL, prepare = NULL),
  pscis_assessment = list(
    table = function(schema, args) args$pscis_table, alias = "pa",
    join = paste0(
      "LEFT JOIN %s pa ON c.crossing_source = 'PSCIS' ",
      "AND c.aggregated_crossings_id = pa.stream_crossing_id::text"),
    # The culvert's slope times its length, as the severity thresholds link
    # shipped until 0.93.0 (`thresholds_default.csv`) computed it.
    derived = c(slope_length = "(pa.culvert_slope * pa.length_or_width)"),
    prepare = NULL),
  # The bundle's own field assessments (link#557), staged by
  # lnk_pipeline_load() and resolved to crossings by
  # .lnk_crossing_assessments_link_join().
  field_assessment = list(
    table = function(schema, args) {
      paste0(schema, ".crossing_assessments_link_join")
    },
    alias = "fa",
    join = paste0(
      "LEFT JOIN %s fa ON fa.crossing_source = c.crossing_source ",
      "AND fa.aggregated_crossings_id = c.aggregated_crossings_id"),
    derived = c(slope_length = "(fa.culvert_slope * fa.length_or_width)"),
    prepare = function(conn, schema, args) {
      .lnk_crossing_assessments_link_join(conn, schema)
    }),
  # A reviewer's correction of a PSCIS crossing's status (link#630): the rows
  # lnk_pipeline_load() stages from user_pscis_barrier_status.csv. The
  # crossing's own barrier_status already holds the corrected value; this
  # source says that it was corrected, so a rule on a measurement can yield.
  status_correction = list(
    table = function(schema, args) paste0(schema, ".pscis_fixes"),
    alias = "sc",
    join = paste0(
      "LEFT JOIN %s sc ON c.crossing_source = 'PSCIS' ",
      "AND c.aggregated_crossings_id = sc.aggregated_crossings_id"),
    derived = NULL,
    prepare = function(conn, schema, args) {
      .lnk_status_correction_prepare(conn, schema)
    })
)


#' Write `<schema>.crossings.barrier_rule_id` from the bundle's barrier rules
#'
#' Every rule a crossing matches, sorted in `C` order and joined with `;`;
#' NULL when none. Called by [lnk_pipeline_crossings()] after the per-row
#' corrections and before [lnk_barriers_emit()] for every bundle, so the
#' pipeline's `crossings` always carries the column and the four barrier-set
#' sites read it through `.lnk_sql_barrier_selected()`.
#'
#' A rule's `column_name` is checked against its source's columns, and its value
#' typed by the column (a number for a numeric column) and quoted through DBI,
#' so a value cannot inject SQL. A PSCIS source holding two assessments for one
#' crossing in the table is refused, and so is a field assessment or a status
#' correction table two of whose rows join one crossing.
#'
#' @param conn DBI connection.
#' @param schema Working schema holding `crossings`.
#' @param rules Rule rows from `.lnk_barrier_rules()`.
#' @param pscis_table The PSCIS assessment view.
#' @return Invisibly, the number of crossings with a rule.
#' @noRd
.lnk_barrier_rules_apply <- function(conn, schema, rules,
                                     pscis_table = "whse_fish.pscis_assessment_svw") {
  .lnk_validate_identifier(schema, "schema")
  .lnk_validate_identifier(pscis_table, "pscis_table")
  used <- unique(rules$source_table)
  args <- list(pscis_table = pscis_table)
  types <- list()
  for (src in used) {
    spec <- .lnk_barrier_rule_sources[[src]]
    if (!is.null(spec$prepare)) spec$prepare(conn, schema, args)
    tbl <- spec$table(schema, args)
    cols <- DBI::dbGetQuery(conn, sprintf(
      "SELECT a.attname AS column_name, format_type(a.atttypid, a.atttypmod) AS type
         FROM pg_attribute a
        WHERE a.attrelid = %s::regclass AND a.attnum > 0 AND NOT a.attisdropped",
      DBI::dbQuoteString(conn, tbl)))
    t <- stats::setNames(cols$type, cols$column_name)
    if (!is.null(spec$derived)) {
      t <- c(t, stats::setNames(rep("numeric", length(spec$derived)),
                                names(spec$derived)))
    }
    types[[src]] <- t
  }
  for (i in seq_len(nrow(rules))) {
    if (!rules$column_name[i] %in% names(types[[rules$source_table[i]]])) {
      stop("parameters_barrier_rules: rule ", rules$rule_id[i], ": ",
           rules$source_table[i], " has no column ", rules$column_name[i],
           call. = FALSE)
    }
  }
  if ("pscis_assessment" %in% used) {
    dup <- DBI::dbGetQuery(conn, sprintf(
      "SELECT pa.stream_crossing_id FROM %s pa
        WHERE pa.stream_crossing_id::text IN (
          SELECT aggregated_crossings_id FROM %s.crossings
           WHERE crossing_source = 'PSCIS')
        GROUP BY 1 HAVING count(*) > 1 LIMIT 1", pscis_table, schema))
    if (nrow(dup) > 0L) {
      stop(pscis_table, " holds more than one assessment for PSCIS crossing ",
           dup[[1]][1], "; a barrier rule cannot tell which to read",
           call. = FALSE)
    }
  }

  cond <- vapply(seq_len(nrow(rules)), function(i) {
    .lnk_sql_barrier_rule_row(conn, rules[i, , drop = FALSE],
                              types[[rules$source_table[i]]])
  }, character(1))
  ids <- sort(unique(rules$rule_id), method = "radix")
  cases <- vapply(ids, function(id) {
    sprintf("CASE WHEN %s THEN %s END",
            paste(sprintf("COALESCE(%s, false)", cond[rules$rule_id == id]),
                  collapse = " AND "),
            DBI::dbQuoteString(conn, id))
  }, character(1))
  joins <- vapply(setdiff(used, "crossings"), function(src) {
    spec <- .lnk_barrier_rule_sources[[src]]
    sprintf(spec$join, spec$table(schema, args))
  }, character(1))

  .lnk_db_execute(conn, sprintf(
    "ALTER TABLE %s.crossings ADD COLUMN IF NOT EXISTS barrier_rule_id text",
    schema))
  .lnk_db_execute(conn, sprintf(
    "UPDATE %1$s.crossings u SET barrier_rule_id = s.ids
       FROM (SELECT c.ctid AS rc,
                    NULLIF(concat_ws(';', %2$s), '') AS ids
               FROM %1$s.crossings c
               %3$s) s
      WHERE u.ctid = s.rc",
    schema, paste(cases, collapse = ", "), paste(joins, collapse = "\n")))
  n <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::int AS n FROM %s.crossings WHERE barrier_rule_id IS NOT NULL",
    schema))$n
  invisible(n)
}


#' Make `<schema>.pscis_fixes` readable by the barrier rules (link#630)
#'
#' [lnk_pipeline_load()] stages the table only for a group with corrections, so
#' a group with none gets an empty one: no crossing there is corrected. Two
#' rows joining one PSCIS crossing are refused, as the other sources refuse
#' them.
#' @noRd
.lnk_status_correction_prepare <- function(conn, schema) {
  .lnk_validate_identifier(schema, "schema")
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE IF NOT EXISTS %s.pscis_fixes
       (aggregated_crossings_id text, barrier_status text)", schema))
  dup <- DBI::dbGetQuery(conn, sprintf(
    "SELECT pf.aggregated_crossings_id AS id
       FROM %1$s.pscis_fixes pf
       JOIN %1$s.crossings c
         ON c.crossing_source = 'PSCIS'
        AND c.aggregated_crossings_id = pf.aggregated_crossings_id
      GROUP BY 1 HAVING count(*) > 1 ORDER BY 1 LIMIT 1", schema))
  if (nrow(dup) > 0L) {
    stop("user_pscis_barrier_status: two rows correct PSCIS crossing ",
         dup$id[1], "; a barrier rule cannot tell which to read",
         call. = FALSE)
  }
  invisible(NULL)
}


#' SQL for one barrier rule row: its scope AND its condition
#' @noRd
.lnk_sql_barrier_rule_row <- function(conn, row, types) {
  spec <- .lnk_barrier_rule_sources[[row$source_table]]
  col <- row$column_name
  expr <- if (!is.null(spec$derived) && col %in% names(spec$derived)) {
    spec$derived[[col]]
  } else {
    paste0(spec$alias, ".", DBI::dbQuoteIdentifier(conn, col))
  }
  numeric <- grepl("^(integer|bigint|smallint|numeric|double precision|real)",
                   types[[col]])
  lit <- function(v) {
    if (numeric) {
      if (!grepl("^-?[0-9]+(\\.[0-9]+)?([eE][-+]?[0-9]+)?$", v)) {
        stop("parameters_barrier_rules: rule ", row$rule_id, ": ", col,
             " is numeric and '", v, "' is not a number", call. = FALSE)
      }
      paste0(DBI::dbQuoteString(conn, v), "::numeric")
    } else {
      as.character(DBI::dbQuoteString(conn, v))
    }
  }
  cond <- switch(row$operator,
    is_null = sprintf("%s IS NULL", expr),
    not_null = sprintf("%s IS NOT NULL", expr),
    `in` = sprintf("%s IN (%s)", expr, paste(vapply(
      trimws(strsplit(row$value, ";", fixed = TRUE)[[1]]), lit, ""),
      collapse = ", ")),
    sprintf("%s %s %s", expr, row$operator, lit(row$value)))
  scope <- trimws(strsplit(row$applies_to, ";", fixed = TRUE)[[1]])
  if (identical(scope, "*")) {
    sprintf("(%s)", cond)
  } else {
    sprintf("(c.crossing_source IN (%s) AND %s)",
            paste(vapply(scope, function(x) {
              as.character(DBI::dbQuoteString(conn, x))
            }, ""), collapse = ", "), cond)
  }
}


#' SQL predicate: is a crossing row a human-made barrier?
#'
#' `barrier_rule_id IS NOT NULL` where `<schema>.crossings` carries the column,
#' which the pipeline always writes (`.lnk_barrier_rules_apply()`). A caller's
#' own crossings table without it falls back to the built-in rule, the
#' source's own status.
#' @param conn DBI connection.
#' @param schema Schema holding `crossings`.
#' @param alias Optional alias of `crossings` in the calling query.
#' @noRd
.lnk_sql_barrier_selected <- function(conn, schema, alias = NULL) {
  p <- if (is.null(alias)) "" else paste0(alias, ".")
  has <- nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM information_schema.columns
      WHERE table_schema = %s AND table_name = 'crossings'
        AND column_name = 'barrier_rule_id'",
    DBI::dbQuoteString(conn, schema)))) > 0L
  if (has) {
    paste0(p, "barrier_rule_id IS NOT NULL")
  } else {
    paste0(p, "barrier_status IN ('BARRIER', 'POTENTIAL')")
  }
}


#' The columns of a bundle's own field assessments (link#557)
#'
#' The measurement columns carry the province's names
#' (`whse_fish.pscis_assessment_svw`), so a rule written for
#' `pscis_assessment` reads ours by changing its `source_table`.
#' @noRd
.lnk_crossing_assessments_link_cols <- c(
  "stream_crossing_id", "modelled_crossing_id", "assessment_date",
  "barrier_result_code", "crossing_type_code", "crossing_subtype_code",
  "diameter_or_span", "length_or_width", "outlet_drop", "culvert_slope",
  "stream_width_ratio", "final_score", "assessor", "source", "source_ref",
  "reviewer_name", "review_date", "notes")

#' @noRd
.lnk_crossing_assessments_link_num <- c(
  "diameter_or_span", "length_or_width", "outlet_drop", "culvert_slope",
  "stream_width_ratio", "final_score")

#' A bundle's own field assessments of crossings, checked (link#557)
#'
#' `overrides/crossing_assessments_link.csv`: one row per crossing, its current
#' field assessment by our crews (an earlier one lives in git history). The
#' key is `stream_crossing_id` where the row has one, and then that alone;
#' otherwise `modelled_crossing_id`. Checks that need no database, run from
#' `.lnk_barrier_rules()` so a bad row stops before a run opens: every column;
#' an id (a whole number under 1,000,000,000, so not link's own id for a
#' modelled crossing) on each row, unique per key; `barrier_result_code`
#' one of the province's codes; `assessment_date` an ISO date and
#' `review_date` one or empty; each measurement a number or empty;
#' `source_ref` filled.
#'
#' @param loaded Named list from [lnk_load_overrides()].
#' @return The rows typed (ids integer, dates Date, measurements numeric,
#'   empty text `NA`), or `NULL` when the bundle declares no file.
#' @noRd
.lnk_crossing_assessments_link <- function(loaded) {
  t <- loaded[["crossing_assessments_link"]]
  if (is.null(t)) return(NULL)
  cols <- .lnk_crossing_assessments_link_cols
  miss <- setdiff(cols, names(t))
  if (length(miss) > 0L) {
    stop("crossing_assessments_link lacks column(s): ",
         paste(miss, collapse = ", "), call. = FALSE)
  }
  t <- as.data.frame(lapply(t[, cols, drop = FALSE], function(x) {
    x <- trimws(as.character(x))
    x[!is.na(x) & !nzchar(x)] <- NA_character_
    x
  }), stringsAsFactors = FALSE)
  id <- ifelse(!is.na(t$stream_crossing_id),
               paste0("stream_crossing_id ", t$stream_crossing_id),
               ifelse(!is.na(t$modelled_crossing_id),
                      paste0("modelled_crossing_id ", t$modelled_crossing_id),
                      paste0("row ", seq_len(nrow(t)))))
  bad <- function(ok, what) {
    ok[is.na(ok)] <- FALSE
    if (!all(ok)) {
      stop("crossing_assessments_link: ", what, ": ",
           paste(unique(id[!ok]), collapse = ", "), call. = FALSE)
    }
  }
  whole <- function(x) is.na(x) | grepl("^[0-9]+$", x)
  bad(!is.na(t$stream_crossing_id) | !is.na(t$modelled_crossing_id),
      "a row needs a stream_crossing_id or a modelled_crossing_id")
  bad(whole(t$stream_crossing_id) & whole(t$modelled_crossing_id),
      "crossing ids must be whole numbers")
  # 10 digits or more is no crossing's own id: link's aggregated id for a
  # modelled crossing adds 1,000,000,000 (a copied id would join nothing), and
  # past 2^31 the integer cast below gives NA
  short <- function(x) is.na(x) | nchar(sub("^0+", "", x)) <= 9L
  bad(short(t$stream_crossing_id) & short(t$modelled_crossing_id),
      paste("a crossing id of 1,000,000,000 or more is not a crossing's own",
            "id (a modelled crossing's id in link's crossings adds",
            "1,000,000,000): give the PSCIS or modelled crossing's own id"))
  key <- ifelse(!is.na(t$stream_crossing_id), paste0("s", t$stream_crossing_id),
                paste0("m", t$modelled_crossing_id))
  dup <- unique(id[duplicated(key) | duplicated(key, fromLast = TRUE)])
  if (length(dup) > 0L) {
    stop("crossing_assessments_link: two rows for one crossing: ",
         paste(dup, collapse = ", "), call. = FALSE)
  }
  bad(t$barrier_result_code %in% c("BARRIER", "POTENTIAL", "PASSABLE",
                                   "UNKNOWN"),
      "barrier_result_code must be BARRIER, POTENTIAL, PASSABLE or UNKNOWN")
  iso <- function(x) grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", x) &
    !is.na(as.Date(x, optional = TRUE))
  bad(!is.na(t$assessment_date) & iso(t$assessment_date),
      "assessment_date must be YYYY-MM-DD")
  bad(is.na(t$review_date) | iso(t$review_date),
      "review_date must be YYYY-MM-DD or empty")
  for (c in .lnk_crossing_assessments_link_num) {
    bad(is.na(t[[c]]) | grepl("^-?[0-9]+(\\.[0-9]+)?$", t[[c]]),
        paste0(c, " must be a number or empty"))
  }
  bad(!is.na(t$source_ref), "source_ref is required")
  for (c in c("stream_crossing_id", "modelled_crossing_id")) {
    t[[c]] <- as.integer(t[[c]])
  }
  for (c in .lnk_crossing_assessments_link_num) t[[c]] <- as.numeric(t[[c]])
  t$assessment_date <- as.Date(t$assessment_date)
  t$review_date <- as.Date(t$review_date)
  rownames(t) <- NULL
  t
}


#' Stage the bundle's field assessments in the working schema (link#557)
#'
#' `<schema>.crossing_assessments_link`, typed, whenever the bundle declares
#' the file, rows or none, so a rule reading `field_assessment` always has a
#' relation to join. Called by [lnk_pipeline_load()]; nothing between it and
#' the rules drops it.
#' @noRd
.lnk_crossing_assessments_link_stage <- function(conn, schema, loaded) {
  t <- .lnk_crossing_assessments_link(loaded)
  if (is.null(t)) return(invisible(FALSE))
  DBI::dbWriteTable(conn, DBI::Id(schema = schema,
                                  table = "crossing_assessments_link"),
                    t, overwrite = TRUE)
  invisible(TRUE)
}


#' Each field assessment row, resolved to the crossing it rules (link#557)
#'
#' `<schema>.crossing_assessments_link_join`: the staged rows with the
#' crossing's `crossing_source` and `aggregated_crossings_id`. A row with a
#' `stream_crossing_id` rules that PSCIS crossing alone. A row with only a
#' `modelled_crossing_id` rules that modelled crossing, or, where the PSCIS
#' build matched a PSCIS crossing to it (`<schema>.pscis`), that PSCIS
#' crossing, which then stands in the modelled one's place in `crossings`.
#' Two rows joining one crossing are refused, and so is one row joining two
#' (where the build matched two PSCIS crossings to its modelled crossing).
#' @noRd
.lnk_crossing_assessments_link_join <- function(conn, schema) {
  .lnk_validate_identifier(schema, "schema")
  fa <- paste0(schema, ".crossing_assessments_link")
  for (tbl in c(fa, paste0(schema, ".pscis"))) {
    ok <- DBI::dbGetQuery(conn, sprintf("SELECT to_regclass(%s) IS NOT NULL AS ok",
                                        DBI::dbQuoteString(conn, tbl)))$ok
    if (!isTRUE(ok)) {
      stop("a barrier rule reads field_assessment but ", tbl, " does not ",
           "exist (lnk_pipeline_load() stages the field assessments, ",
           "lnk_pipeline_crossings() builds pscis)", call. = FALSE)
    }
  }
  to <- paste0(schema, ".crossing_assessments_link_join")
  .lnk_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", to))
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE %1$s AS
     SELECT 'PSCIS'::text AS crossing_source,
            fa.stream_crossing_id::text AS aggregated_crossings_id, fa.*
       FROM %2$s fa
      WHERE fa.stream_crossing_id IS NOT NULL
     UNION ALL
     SELECT 'MODELLED_CROSSINGS'::text,
            (fa.modelled_crossing_id::bigint + 1000000000)::text, fa.*
       FROM %2$s fa
      WHERE fa.stream_crossing_id IS NULL
     UNION ALL
     SELECT 'PSCIS'::text, p.stream_crossing_id::text, fa.*
       FROM %2$s fa
       JOIN %3$s.pscis p ON p.modelled_crossing_id = fa.modelled_crossing_id
      WHERE fa.stream_crossing_id IS NULL",
    to, fa, schema))
  dup <- DBI::dbGetQuery(conn, sprintf(
    "SELECT j.crossing_source, j.aggregated_crossings_id
       FROM %s j
       JOIN %s.crossings c USING (crossing_source, aggregated_crossings_id)
      GROUP BY 1, 2 HAVING count(*) > 1 LIMIT 1", to, schema))
  if (nrow(dup) > 0L) {
    stop("crossing_assessments_link: two rows join ", dup$crossing_source[1],
         " crossing ", dup$aggregated_crossings_id[1],
         "; a barrier rule cannot tell which to read", call. = FALSE)
  }
  # and the converse: the PSCIS build can match two PSCIS crossings to one
  # modelled crossing (an xref row beside a snap), so a row naming only that
  # modelled crossing would rule both
  two <- DBI::dbGetQuery(conn, sprintf(
    "SELECT j.modelled_crossing_id, count(*)::int AS n
       FROM %s j
       JOIN %s.crossings c USING (crossing_source, aggregated_crossings_id)
      WHERE j.stream_crossing_id IS NULL
      GROUP BY 1 HAVING count(*) > 1 ORDER BY 1 LIMIT 1", to, schema))
  if (nrow(two) > 0L) {
    stop("crossing_assessments_link: the row for modelled crossing ",
         two$modelled_crossing_id[1], " joins ", two$n[1], " crossings (the ",
         "PSCIS build matched more than one PSCIS crossing to it); give the ",
         "row the stream_crossing_id it assesses", call. = FALSE)
  }
  invisible(to)
}
