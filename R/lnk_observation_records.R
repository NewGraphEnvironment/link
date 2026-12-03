#' Which fish records count, as which species (the record rule)
#'
#' One rule decides which bcfishobs records a build reads, and as which model
#' species, wherever records are read: the observation breaks, code 2 of the
#' access walk ("accessible, a record of the species upstream") and the
#' barrier lifts (link#470; #400, #398, #425). For each watershed group in
#' `wsgs`, each species the group's presence row marks present, and each code
#' records are filed under that counts as it:
#'
#' - **Codes.** The species' own code always counts. Where the bundle declares
#'   a pooling tracker (`species_pooling.csv`), [lnk_species_pooling()]
#'   adds what it pools: another species' records (DV as BT where the tracker
#'   says the two names mean one species) and alias codes that are no species
#'   column (`SST` and `WST` as ST, `CCT` as CT, `BT/DV` as BT where DV pools
#'   into BT). A bundle with no tracker counts each species' own code only,
#'   as bcfishpass does: its `load_observations.sql` tests the recorded code
#'   against the presence table's codes, so alias records never reach
#'   `bcfishpass.observations` (`smnorris/bcfishpass@3bd2824`).
#' - **Dates.** `pipeline: observation_record_date:` `any` (when absent) counts
#'   every record whatever its date. `lift_floor` holds each target species'
#'   records to its own lift floor (`parameters_fresh.csv`
#'   `observation_date_min`): a record on or after the floor counts, an
#'   undated one does not; a species with no floor counts every record,
#'   undated included.
#' - **Year limits.** A tracker row's `obs_year_max` limits that pooled code
#'   to records dated in or before the year; an undated record does not meet
#'   it.
#'
#' Presence is the record's own group's, as before: a record counts only as a
#' species its own group marks present.
#'
#' @param cfg A config from [lnk_config()].
#' @param loaded Named list from [lnk_load_overrides()].
#' @param wsgs Character vector of watershed group codes.
#' @return Data frame, one row per group, target species and recorded code:
#'   `watershed_group_code`, `species_obs` (the recorded code),
#'   `species_code` (the model species it counts as), `date_min` (Date, NA
#'   for no floor) and `year_max` (integer, NA for no limit).
#' @noRd
.lnk_observation_species_map <- function(cfg, loaded, wsgs) {
  pres <- loaded$wsg_species_presence
  if (is.null(pres)) {
    stop("loaded$wsg_species_presence is required for the record rule",
         call. = FALSE)
  }
  empty <- data.frame(watershed_group_code = character(0),
                      species_obs = character(0), species_code = character(0),
                      date_min = as.Date(character(0)),
                      year_max = integer(0), stringsAsFactors = FALSE)
  wsgs <- intersect(unique(toupper(trimws(wsgs))),
                    toupper(trimws(pres$watershed_group_code)))
  if (length(wsgs) == 0L) return(empty)

  if (!is.null(loaded$species_pooling)) {
    sp_all <- toupper(.lnk_presence_species_cols(pres))
    p <- lnk_species_pooling(loaded, aoi = wsgs, species = sp_all)
    m <- data.frame(watershed_group_code = p$watershed_group_code,
                    species_obs = p$obs_species,
                    species_code = p$species_code,
                    year_max = as.integer(p$obs_year_max),
                    stringsAsFactors = FALSE)
  } else {
    rows <- lapply(wsgs, function(w) {
      row <- pres[toupper(trimws(pres$watershed_group_code)) == w, ,
                  drop = FALSE]
      sp <- toupper(.lnk_wsg_species_present(row))
      if (length(sp) == 0L) return(NULL)
      data.frame(watershed_group_code = w, species_obs = sp,
                 species_code = sp, year_max = NA_integer_,
                 stringsAsFactors = FALSE)
    })
    m <- do.call(rbind, rows)
    if (is.null(m)) return(empty)
  }

  # Every lift rule is read here too, so its refusals (a mixed floor under
  # lift_floor among them) reach every reader of the record rule, the
  # vocabulary's included, before a run opens (link#236).
  if (!is.null(loaded$parameters_fresh)) .lnk_lift_rules(cfg, loaded)
  # So are the bundle's own records' checks (link#542): a bad row stops every
  # group before a run opens, not each group in prepare.
  .lnk_observations_link(loaded)

  m$date_min <- as.Date(NA)
  if (identical(.lnk_observation_record_date(cfg), "lift_floor")) {
    pf <- loaded$parameters_fresh
    if (is.null(pf) || !all(c("species_code", "observation_date_min") %in%
                            names(pf))) {
      stop("observation_record_date: lift_floor needs parameters_fresh ",
           "with species_code and observation_date_min", call. = FALSE)
    }
    key <- toupper(trimws(pf$species_code))
    floor <- .lnk_date_col(pf$observation_date_min,
                           "parameters_fresh observation_date_min")
    # first row per species, as the pipeline reads parameters_fresh
    m$date_min <- floor[match(m$species_code, key)]
  }
  m <- m[, c("watershed_group_code", "species_obs", "species_code",
             "date_min", "year_max")]
  m <- m[order(m$watershed_group_code, m$species_code, m$species_obs,
               method = "radix"), , drop = FALSE]
  rownames(m) <- NULL
  m
}


#' The species map as a SQL `VALUES` list
#'
#' Columns `(watershed_group_code, species_obs, species_code, date_min,
#' year_max)`, each value typed so an all-NULL column still casts.
#' @noRd
.lnk_obs_species_values <- function(map) {
  lit <- function(x) vapply(x, .lnk_quote_literal, character(1))
  ds <- format(map$date_min, "%Y-%m-%d")
  ds[is.na(map$date_min)] <- ""
  d <- ifelse(is.na(map$date_min), "NULL::date", paste0(lit(ds), "::date"))
  y <- ifelse(is.na(map$year_max), "NULL::integer",
              paste0(as.integer(map$year_max), "::integer"))
  paste(sprintf("(%s, %s, %s, %s, %s)", lit(map$watershed_group_code),
                lit(map$species_obs), lit(map$species_code), d, y),
        collapse = ", ")
}


#' Build an observation table under the record rule
#'
#' One row per record and model species it counts as: `species_code` is the
#' model species, `species_code_recorded` the code the record is filed under.
#' A record counting as two species (DV where DV pools into BT and DV is
#' present) has two rows with one `observation_key`; every reader keys on the
#' species or counts distinct keys.
#' @noRd
.lnk_observation_table_build <- function(conn, to, observations, map,
                                         where = "", excl_filter = "") {
  .lnk_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", to))
  if (nrow(map) == 0L) {
    .lnk_db_execute(conn, sprintf(
      "CREATE TABLE %s AS SELECT o.*, o.species_code AS species_code_model
       FROM %s o WHERE FALSE", to, observations))
  } else {
    .lnk_db_execute(conn, sprintf(
      "CREATE TABLE %s AS
       SELECT o.*, m.species_code AS species_code_model
       FROM %s o
       JOIN (VALUES %s) m (watershed_group_code, species_obs, species_code,
                           date_min, year_max)
         ON m.watershed_group_code = o.watershed_group_code
        AND m.species_obs = o.species_code
       WHERE (m.date_min IS NULL OR o.observation_date >= m.date_min)
         AND (m.year_max IS NULL
              OR extract(year FROM o.observation_date) <= m.year_max)
       %s
       %s",
      to, observations, .lnk_obs_species_values(map), where,
      excl_filter))
  }
  .lnk_db_execute(conn, sprintf(
    "ALTER TABLE %s RENAME COLUMN species_code TO species_code_recorded", to))
  .lnk_db_execute(conn, sprintf(
    "ALTER TABLE %s RENAME COLUMN species_code_model TO species_code", to))
  invisible(NULL)
}


#' Which dates a record needs to count
#'
#' The bundle's `pipeline: observation_record_date:` value, `any` when absent
#' (see `.lnk_observation_species_map()`).
#' @noRd
.lnk_observation_record_date <- function(cfg) {
  v <- cfg$pipeline[["observation_record_date"]] %||% "any"
  .lnk_record_date_check(v, paste0("cfg '", cfg$name %||% "", "'"))
}

#' Validate an observation_record_date value
#' @noRd
.lnk_record_date_check <- function(v, what = "observation_record_date") {
  ok <- c("any", "lift_floor")
  if (!is.character(v) || length(v) != 1L || is.na(v) || !v %in% ok) {
    stop(what, ": observation_record_date must be one of ",
         paste(ok, collapse = ", "), call. = FALSE)
  }
  v
}


#' The alias codes a bundle's tracker counts as a species, per group
#'
#' The rows of the record rule whose recorded code is no species column of
#' the presence table (`SST` as ST, `CCT` as CT, `BT/DV` as BT where DV pools
#' into BT), resolved as if every species were present, so a check of an
#' absent cell reads aliases as a present one would. Empty without a tracker.
#' An alias code can count as several species in a group (`SST` as ST and as
#' RB in `default`, link#501): one row per target, and a reader keys on the
#' record and the species it reads as.
#' @return Data frame `watershed_group_code`, `species_obs`, `species_code`,
#'   `obs_year_max`, with attribute `wsgs`: the groups it was resolved for,
#'   which `.lnk_record_aliases_everywhere()` reads as "every group".
#' @noRd
.lnk_record_aliases <- function(loaded, wsgs, regions = NULL) {
  wsgs <- unique(toupper(trimws(wsgs)))
  empty <- data.frame(watershed_group_code = character(0),
                      species_obs = character(0), species_code = character(0),
                      obs_year_max = integer(0), stringsAsFactors = FALSE)
  attr(empty, "wsgs") <- wsgs
  pres <- loaded$wsg_species_presence
  if (is.null(loaded$species_pooling) || is.null(pres)) return(empty)
  cols <- .lnk_presence_species_cols(pres)
  sp_all <- toupper(cols)
  all_present <- pres
  for (cc in cols) all_present[[cc]] <- "t"
  loaded$wsg_species_presence <- all_present
  p <- lnk_species_pooling(loaded, aoi = wsgs, species = sp_all,
                           regions = regions)
  p <- p[!p$obs_species %in% sp_all, , drop = FALSE]
  if (nrow(p) == 0L) return(empty)
  out <- data.frame(watershed_group_code = p$watershed_group_code,
                    species_obs = p$obs_species, species_code = p$species_code,
                    obs_year_max = as.integer(p$obs_year_max),
                    stringsAsFactors = FALSE)
  attr(out, "wsgs") <- wsgs
  out
}


#' The alias codes and the species they count as in every group
#'
#' For data with no group (the historical distribution zones): an alias is
#' folded there as a species only where it counts as that species in every
#' group the aliases were resolved for (the tracker's province rows), never
#' through a regional row such as `BT/DV`'s. "Every group" is the `wsgs`
#' attribute `.lnk_record_aliases()` sets, not the groups that happen to list
#' an alias: with only regional rows those would all be one region. An alias
#' counting as two species everywhere (`SST` as ST and RB) gives two rows.
#' @param aliases Data frame from `.lnk_record_aliases()`.
#' @return Data frame `species_obs`, `species_code`, one row per pair.
#' @noRd
.lnk_record_aliases_everywhere <- function(aliases) {
  pairs <- unique(aliases[, c("species_obs", "species_code")])
  all_wsgs <- attr(aliases, "wsgs")
  if (is.null(all_wsgs)) {
    stop(".lnk_record_aliases_everywhere() needs the wsgs attribute ",
         ".lnk_record_aliases() sets", call. = FALSE)
  }
  keep <- vapply(seq_len(nrow(pairs)), function(i) {
    hit <- aliases$species_obs == pairs$species_obs[i] &
      aliases$species_code == pairs$species_code[i]
    all(all_wsgs %in% aliases$watershed_group_code[hit])
  }, logical(1))
  out <- pairs[keep, , drop = FALSE]
  out <- out[order(out$species_obs, out$species_code, method = "radix"), ,
             drop = FALSE]
  rownames(out) <- NULL
  out
}


#' The record rule alone, as a digest for the cut spec
#'
#' Which codes count as which species, with their date floors and year
#' limits, resolved as if every species were present in every group, so the
#' digest moves with the tracker, its species groups, the region lookup,
#' `pipeline: observation_record_date` and the lift floors, and not with the
#' presence table (which the acc spec carries). It decides which records cut
#' streams where observations are a break source (link#470).
#' @noRd
.lnk_record_rule_digest <- function(cfg, loaded) {
  pres <- loaded$wsg_species_presence
  if (is.null(pres)) {
    stop("the record rule needs wsg_species_presence", call. = FALSE)
  }
  for (cc in .lnk_presence_species_cols(pres)) pres[[cc]] <- "t"
  loaded$wsg_species_presence <- pres
  m <- .lnk_observation_species_map(cfg, loaded, pres$watershed_group_code)
  paste0("sha256:", digest::digest(.lnk_vocabulary_canonical(m),
                                   algo = "sha256", serialize = FALSE))
}


#' The columns of a bundle's own fish records (link#542)
#' @noRd
.lnk_observations_link_cols <- c(
  "observation_key", "species_code", "observation_date", "blue_line_key",
  "downstream_route_measure", "watershed_group_code", "utm_zone",
  "utm_easting", "utm_northing", "life_stage", "activity", "source",
  "source_ref", "observer", "observation_key_province", "reviewer_name",
  "review_date", "notes")

#' A bundle's own fish records, checked (link#542)
#'
#' `overrides/observations_link.csv`: records the provincial database does
#' not hold (our surveys, colleagues' data, the literature), each with its
#' source. A record counts as a bcfishobs record does, under the same record
#' rule, presence cell and exclusions, once `.lnk_observation_source()` has
#' placed it on the Freshwater Atlas. These checks need no database, and run
#' from the record rule, so a bad row stops every reader before a run opens:
#'
#' - every column of `.lnk_observations_link_cols`, read as text;
#' - `observation_key` is link's own, `lnk_` and six digits (no 10-character
#'   hexadecimal provincial key can equal it), and unique;
#' - `species_code` is a presence column or a code the pooling tracker names;
#' - `observation_date` and `review_date` are ISO dates or empty;
#' - `blue_line_key` a whole number, `downstream_route_measure` a number of 0
#'   or more, `watershed_group_code` four capital letters;
#' - `utm_zone`, `utm_easting`, `utm_northing` whole numbers or empty;
#' - `source` is `link survey:`, `colleague:` or `literature:` and a short
#'   identifier, and `source_ref` is filled;
#' - `observation_key_province` is empty or a 10-character hexadecimal key,
#'   named by one row at most. Set, the provincial table holds the record and
#'   the row stops counting.
#'
#' @param loaded Named list from [lnk_load_overrides()].
#' @return The rows, typed (`observation_date` and `review_date` as Date, the
#'   line, measure and UTM columns as numbers, empty text as `NA`); a 0-row
#'   frame when the bundle declares no file or the file holds a header only.
#' @noRd
.lnk_observations_link <- function(loaded) {
  cols <- .lnk_observations_link_cols
  t <- loaded[["observations_link"]]
  if (is.null(t)) t <- as.data.frame(
    stats::setNames(rep(list(character(0)), length(cols)), cols),
    stringsAsFactors = FALSE)
  miss <- setdiff(cols, names(t))
  if (length(miss) > 0L) {
    stop("observations_link lacks column(s): ", paste(miss, collapse = ", "),
         call. = FALSE)
  }
  t <- as.data.frame(lapply(t[, cols, drop = FALSE], function(x) {
    x <- trimws(as.character(x))
    x[!is.na(x) & !nzchar(x)] <- NA_character_
    x
  }), stringsAsFactors = FALSE)
  bad <- function(ok, what) {
    ok[is.na(ok)] <- FALSE
    if (!all(ok)) {
      stop("observations_link: ", what, ": ",
           paste(unique(ifelse(is.na(t$observation_key[!ok]), "<no key>",
                               t$observation_key[!ok])), collapse = ", "),
           call. = FALSE)
    }
  }
  key <- t$observation_key
  bad(!is.na(key) & grepl("^lnk_[0-9]{6}$", key),
      "observation_key must be 'lnk_' and six digits")
  dup <- unique(key[duplicated(key)])
  if (length(dup) > 0L) {
    stop("observations_link: duplicate observation_key: ",
         paste(dup, collapse = ", "), call. = FALSE)
  }
  pres <- loaded$wsg_species_presence
  codes <- if (is.null(pres)) character(0) else
    toupper(.lnk_presence_species_cols(pres))
  pool <- loaded$species_pooling
  if (!is.null(pool)) {
    codes <- c(codes, toupper(trimws(as.character(pool$species_obs))),
               toupper(trimws(as.character(pool$species_code))))
  }
  bad(!is.na(t$species_code) & t$species_code %in% codes,
      "species_code is neither a presence column nor a code the pooling tracker names")
  iso <- function(x) is.na(x) | (grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", x) &
                                   !is.na(as.Date(x, optional = TRUE)))
  bad(iso(t$observation_date), "observation_date must be YYYY-MM-DD or empty")
  bad(iso(t$review_date), "review_date must be YYYY-MM-DD or empty")
  whole <- function(x) grepl("^[0-9]+$", x)
  num <- function(x) grepl("^[0-9]+(\\.[0-9]+)?$", x)
  bad(!is.na(t$blue_line_key) & whole(t$blue_line_key),
      "blue_line_key must be a whole number")
  bad(!is.na(t$downstream_route_measure) & num(t$downstream_route_measure),
      "downstream_route_measure must be a number of 0 or more")
  bad(!is.na(t$watershed_group_code) &
        grepl("^[A-Z]{4}$", t$watershed_group_code),
      "watershed_group_code must be four capital letters")
  for (c in c("utm_zone", "utm_easting", "utm_northing")) {
    bad(is.na(t[[c]]) | whole(t[[c]]),
        paste0(c, " must be a whole number or empty"))
  }
  bad(!is.na(t$source) &
        grepl("^(link survey|colleague|literature):[[:space:]]*[^[:space:]]",
              t$source),
      "source must be 'link survey:', 'colleague:' or 'literature:' and an identifier")
  bad(!is.na(t$source_ref), "source_ref is required")
  kp <- t$observation_key_province
  bad(is.na(kp) | grepl("^[0-9a-f]{10}$", kp),
      "observation_key_province must be empty or a 10-character hexadecimal key")
  dkp <- unique(kp[!is.na(kp) & duplicated(kp)])
  if (length(dkp) > 0L) {
    stop("observations_link: observation_key_province named by two rows: ",
         paste(dkp, collapse = ", "), call. = FALSE)
  }
  t$observation_date <- as.Date(t$observation_date)
  t$review_date <- as.Date(t$review_date)
  for (c in c("blue_line_key", "utm_zone", "utm_easting", "utm_northing")) {
    t[[c]] <- as.integer(t[[c]])
  }
  t$downstream_route_measure <- as.numeric(t$downstream_route_measure)
  rownames(t) <- NULL
  t
}


#' The relation the record rule reads: the provincial records and the bundle's
#' own (link#542)
#'
#' With no link row that counts (no file, a header only, or every row naming
#' a provincial key) this is `observations` itself, so the SQL of a bundle
#' without rows is what it was. Otherwise the counting rows are placed on the
#' Freshwater Atlas and staged in `<schema>.observations_link`, created
#' `LIKE` the source table (writing only the columns it holds), and the
#' relation is `(SELECT * FROM <observations> UNION ALL SELECT * FROM
#' <schema>.observations_link)`.
#'
#' A row is placed from its line and measure: the segment whose half-open
#' interval `[downstream, top)` holds the measure, the lower one where two
#' overlap (as gradient positions are, #367), where `top` is the segment's
#' upstream measure or, across FWA's millimetre gap before the next segment,
#' that segment's start; `linear_feature_id`, `wscode` and `localcode` are
#' that segment's, and the point is its measure on the segment (clamped to
#' its end in the gap), with Z, as the source's `geometry(PointZ, 3005)`.
#' Refused, with every offending key: a row on no segment or with no point, a
#' row whose group is not its
#' segment's, a link key the source table holds, and a row naming an
#' `observation_key_province` the source table does not hold (a typo, or a
#' host loaded before the record, would otherwise count it nowhere).
#'
#' @param conn DBI connection.
#' @param schema Schema to stage the rows in (`pg_temp` for a session's own).
#' @param observations The provincial records table.
#' @param loaded Named list from [lnk_load_overrides()].
#' @return The relation, as text to interpolate where a table name goes.
#' @noRd
.lnk_observation_source <- function(conn, schema, observations, loaded) {
  .lnk_validate_identifier(schema, "schema")
  .lnk_validate_identifier(observations, "observations table")
  rows <- .lnk_observations_link(loaded)
  if (nrow(rows) == 0L) return(observations)
  lit <- function(x) paste(vapply(x, .lnk_quote_literal, character(1)),
                           collapse = ", ")
  held <- function(keys) {
    if (length(keys) == 0L) return(character(0))
    DBI::dbGetQuery(conn, sprintf(
      "SELECT DISTINCT observation_key FROM %s WHERE observation_key IN (%s)",
      observations, lit(keys)))$observation_key
  }
  kp <- rows$observation_key_province[!is.na(rows$observation_key_province)]
  gone <- setdiff(kp, held(kp))
  if (length(gone) > 0L) {
    stop("observations_link: observation_key_province not in ", observations,
         " (a typo, or a host loaded before the record): ",
         paste(gone, collapse = ", "), call. = FALSE)
  }
  clash <- held(rows$observation_key)
  if (length(clash) > 0L) {
    stop("observations_link: observation_key already in ", observations, ": ",
         paste(clash, collapse = ", "), call. = FALSE)
  }
  rows <- rows[is.na(rows$observation_key_province), , drop = FALSE]
  if (nrow(rows) == 0L) return(observations)

  stage <- paste0(schema, ".observations_link")
  raw <- paste0(schema, ".observations_link_rows")
  .lnk_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", raw))
  DBI::dbWriteTable(conn, DBI::Id(schema = schema,
                                  table = "observations_link_rows"),
                    rows, temporary = identical(schema, "pg_temp"))
  placed <- sprintf(
    "SELECT r.*, s.linear_feature_id AS seg_lfid,
            s.watershed_group_code AS seg_wsg, s.wscode_ltree AS seg_wscode,
            s.localcode_ltree AS seg_localcode,
            ST_Force3DZ(ST_GeometryN(ST_LocateAlong(s.geom,
              LEAST(r.downstream_route_measure, s.upstream_route_measure)), 1))
              AS seg_geom
       FROM %s r
       LEFT JOIN LATERAL (
         SELECT * FROM (
           SELECT s.*, GREATEST(s.upstream_route_measure,
                    lead(s.downstream_route_measure) OVER (
                      ORDER BY s.downstream_route_measure,
                               s.linear_feature_id)) AS seg_top
             FROM whse_basemapping.fwa_stream_networks_sp s
            WHERE s.blue_line_key = r.blue_line_key) s
          WHERE r.downstream_route_measure >= s.downstream_route_measure
            AND r.downstream_route_measure < s.seg_top
          ORDER BY s.downstream_route_measure, s.linear_feature_id
          LIMIT 1) s ON true", raw)
  chk <- DBI::dbGetQuery(conn, sprintf(
    "SELECT observation_key, watershed_group_code, seg_wsg,
            seg_geom IS NULL AS no_point FROM (%s) p",
    placed))
  off <- chk$observation_key[is.na(chk$seg_wsg) | chk$no_point]
  if (length(off) > 0L) {
    stop("observations_link: on no Freshwater Atlas segment (its line and ",
         "measure): ", paste(off, collapse = ", "), call. = FALSE)
  }
  wrong <- chk$observation_key[chk$seg_wsg != chk$watershed_group_code]
  if (length(wrong) > 0L) {
    stop("observations_link: watershed_group_code is not its segment's: ",
         paste(wrong, collapse = ", "), call. = FALSE)
  }
  have <- DBI::dbGetQuery(conn, sprintf(
    "SELECT a.attname FROM pg_attribute a
      WHERE a.attrelid = %s::regclass AND a.attnum > 0 AND NOT a.attisdropped",
    DBI::dbQuoteString(conn, observations)))$attname
  expr <- c(
    observation_key = "p.observation_key",
    species_code = "p.species_code",
    observation_date = "p.observation_date",
    source = "p.source",
    source_ref = "p.source_ref",
    utm_zone = "p.utm_zone",
    utm_easting = "p.utm_easting",
    utm_northing = "p.utm_northing",
    activity = "p.activity",
    life_stage = "p.life_stage",
    linear_feature_id = "p.seg_lfid",
    wscode = "p.seg_wscode",
    localcode = "p.seg_localcode",
    blue_line_key = "p.blue_line_key",
    watershed_group_code = "p.watershed_group_code",
    downstream_route_measure = "p.downstream_route_measure",
    match_type = "'link: placed by line and measure'",
    geom = "p.seg_geom")
  expr <- expr[names(expr) %in% have]
  .lnk_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", stage))
  .lnk_db_execute(conn, sprintf("CREATE TABLE %s (LIKE %s)", stage,
                                observations))
  .lnk_db_execute(conn, sprintf(
    "INSERT INTO %s (%s) SELECT %s FROM (%s) p", stage,
    paste(names(expr), collapse = ", "), paste(expr, collapse = ", "),
    placed))
  .lnk_db_execute(conn, sprintf("DROP TABLE %s", raw))
  sprintf("(SELECT * FROM %s UNION ALL SELECT * FROM %s)", observations, stage)
}
