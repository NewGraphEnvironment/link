# nolint start: indentation_linter
#' The roll-up table's column contract (link#631).
#' @noRd
.lnk_rollup_contract_path <- function() {
  system.file("extdata", "rollup_habitat_v1.yaml", package = "link",
              mustWork = TRUE)
}

#' Read and check the roll-up contract.
#' @noRd
.lnk_rollup_contract <- function(path = .lnk_rollup_contract_path()) {
  y <- .lnk_yaml_read(path)
  need <- c("version", "file", "cols", "habitats", "waterbodies",
            "km_decimals")
  miss <- setdiff(need, names(y))
  if (length(miss) > 0L) {
    stop("roll-up contract ", path, " lacks ", paste(miss, collapse = ", "),
         call. = FALSE)
  }
  y
}

#' Where the roll-up table sits, relative to the export's root.
#' @noRd
.lnk_rollup_key <- function(contract = .lnk_rollup_contract()) {
  sprintf("rollup/v%d/%s", as.integer(contract$version), contract$file)
}

#' Each roll-up contract version's fingerprint, as released.
#'
#' As `.lnk_tiles_fingerprints`: the reference a build is held to, not the
#' running checkout's value. A new contract version adds a row.
#' @noRd
.lnk_rollup_fingerprints <- c(`1` = "583a16b624f8327ab736a123072a0ea9")

#' The released fingerprint of a roll-up contract's version.
#' @noRd
.lnk_rollup_fingerprint_pinned <- function(ct = .lnk_rollup_contract()) {
  v <- as.character(as.integer(ct$version))
  if (!v %in% names(.lnk_rollup_fingerprints)) {
    stop("roll-up contract version ", v, " has no released fingerprint in ",
         ".lnk_rollup_fingerprints", call. = FALSE)
  }
  .lnk_rollup_fingerprints[[v]]
}

#' What a roll-up key's contents are defined by: the contract, both queries and
#' how a barrier scenario is written.
#'
#' The md5 of the contract YAML's bytes, the line lookup's SQL (which water a
#' line lies in), the sums' SQL, and `.lnk_rollup_scenario_text()` of a fixed
#' set of rule ids and of the built-in rule.
#' @noRd
.lnk_rollup_fingerprint <- function(path = .lnk_rollup_contract_path()) {
  ct <- .lnk_rollup_contract(path)
  yaml <- readChar(path, file.size(path), useBytes = TRUE)
  digest::digest(paste(c(yaml, .lnk_rollup_lines_sql(),
                         .lnk_rollup_sums_sql(ct),
                         .lnk_rollup_scenario_text(c("b_1", "a", "B", "a")),
                         .lnk_rollup_scenario_text(NULL)), collapse = "\n"),
                 algo = "md5", serialize = FALSE)
}

#' Which water each Freshwater Atlas line of some groups lies in: as SQL.
#'
#' The published parts carry no waterbody, so it is read from the atlas by
#' `linear_feature_id`, through the rules `lnk_rollup_wsg()` uses. Those read a
#' line with no polygon as `stream`, so `key_no_polygon` names the line's
#' `waterbody_key` where no lake, reservoir, wetland or river polygon of the
#' database holds it (see `.lnk_rollup_keys_no_polygon`). `$1` is the groups, a
#' text array.
#' @noRd
.lnk_rollup_lines_sql <- function() {
  sprintf(
"SELECT s.linear_feature_id::integer AS linear_feature_id,
       s.edge_type::integer AS edge_type,
       CASE WHEN %s THEN 'lake_connection' ELSE %s END AS waterbody,
       CASE WHEN s.waterbody_key <> 0 AND %s = 'stream'
             AND NOT EXISTS (SELECT 1 FROM whse_basemapping.fwa_rivers_poly r
                              WHERE r.waterbody_key = s.waterbody_key)
            THEN s.waterbody_key::integer END AS key_no_polygon
  FROM whse_basemapping.fwa_stream_networks_sp s
  %s
 WHERE s.watershed_group_code = ANY($1)",
    .lnk_sql_lake_connection(), .lnk_sql_waterbody_class(),
    .lnk_sql_waterbody_class(), .lnk_sql_waterbody_join())
}

#' The waterbody keys the Freshwater Atlas has lines for and no polygon.
#'
#' All of them, over the whole atlas (246 groups, 19 lines, in CHWK, OKAN, REVL
#' and SHUL; `data-raw/logs/tiles_rollup_631/keys_no_polygon.txt`). Their lines
#' count as `stream`, as in `lnk_rollup_wsg()`. Any other unmatched key means
#' the database's polygons are not all loaded.
#' @noRd
.lnk_rollup_keys_no_polygon <- c(
  329461753L, 329461935L, 329484659L, 329484750L, 329484782L, 329534421L,
  329707206L, 329725740L, 329725745L, 329725747L, 329725757L, 329725768L)

#' Run the line lookup.
#' @return A data frame: `linear_feature_id`, `edge_type`, `waterbody`,
#'   `key_no_polygon`.
#' @noRd
.lnk_rollup_lines <- function(conn, wsgs) {
  DBI::dbGetQuery(conn, .lnk_rollup_lines_sql(),
                  params = list(paste0("{", paste(wsgs, collapse = ","), "}")))
}

#' One species' km under one config, from `seg` and `line`: as duckdb SQL.
#'
#' One row per group, habitat, access code, barrier token and waterbody that
#' holds km; a group in `seg` with none of a habitat gets one row of 0 km with
#' the other three NULL.
#' @noRd
.lnk_rollup_sums_sql <- function(ct = .lnk_rollup_contract()) {
  hab <- unlist(ct$habitats)
  long <- paste(sprintf(
"SELECT g.watershed_group_code, '%s' AS habitat, g.access,
           g.mapping_code_barrier, l.waterbody, g.length_metre
      FROM seg g JOIN line l ON l.linear_feature_id = g.linear_feature_id
     WHERE g.%s", hab, hab), collapse = "\n    UNION ALL\n    ")
  sprintf(
"WITH held AS (
    %s),
 km AS (
    SELECT watershed_group_code, habitat, access, mapping_code_barrier,
           waterbody, sum(length_metre) / 1000 AS km
      FROM held GROUP BY ALL),
 modelled AS (
    SELECT DISTINCT g.watershed_group_code, h.habitat
      FROM seg g CROSS JOIN (VALUES %s) h(habitat))
SELECT m.watershed_group_code, m.habitat, k.access, k.mapping_code_barrier,
       k.waterbody, round(coalesce(k.km, 0), %d) AS km
  FROM modelled m
  LEFT JOIN km k ON k.watershed_group_code = m.watershed_group_code
                AND k.habitat = m.habitat",
    long, paste(sprintf("('%s')", hab), collapse = ", "),
    as.integer(ct$km_decimals))
}

#' What stops a sum over `seg`, each with its reason.
#'
#' Named by the check's column; the value is what a message says after the
#' count.
#' @noRd
.lnk_rollup_refusals <- c(
  no_access = "row(s) with no access code",
  no_token = "accessible row(s) with no mapping_code_barrier",
  no_length = "row(s) with no length or no habitat flag",
  no_line = "row(s) on lines this database's Freshwater Atlas lacks for their groups",
  edge_type = "row(s) whose edge_type is not the Freshwater Atlas's",
  repeated = "repeated segment key(s)")

#' Count what stops a sum over `seg`: as duckdb SQL.
#' @noRd
.lnk_rollup_check_sql <- function() {
  sprintf(
"SELECT count(*) FILTER (WHERE %s) AS no_access,
       count(*) FILTER (WHERE %s) AS no_token,
       count(*) FILTER (WHERE g.length_metre IS NULL OR g.spawning IS NULL
                           OR g.rearing IS NULL) AS no_length,
       count(*) FILTER (WHERE l.linear_feature_id IS NULL) AS no_line,
       count(*) FILTER (WHERE l.linear_feature_id IS NOT NULL
                          AND l.edge_type IS DISTINCT FROM g.edge_type)
         AS edge_type,
       count(*) - count(DISTINCT (g.blue_line_key, g.downstream_route_measure))
         AS repeated
  FROM seg g LEFT JOIN line l ON l.linear_feature_id = g.linear_feature_id",
    .lnk_sql_access_missing("g."), .lnk_sql_token_missing("g."))
}

#' Stop with every problem found, if any.
#' @noRd
.lnk_rollup_refuse <- function(bad) {
  if (length(bad) == 0L) return(invisible(NULL))
  stop("no roll-up table from this root: ", paste(bad, collapse = "; "),
       call. = FALSE)
}

#' Hold every part to its manifest: columns, row count, and its groups' runs.
#'
#' `lnk_db_load()` checks the first two as it loads; the roll-up reads the parts
#' in duckdb, so it checks them itself.
#' @param duck A duckdb connection.
#' @param local Each part's verified local file.
#' @return A data frame `config`, `wsg`, `config_hash`: each group's build.
#' @noRd
.lnk_rollup_builds <- function(duck, catalog, local) {
  cols <- names(.lnk_catalog_cols(catalog))
  bad <- character(0)
  held <- list()
  for (i in seq_len(nrow(catalog))) {
    src <- sprintf("read_parquet(%s, hive_partitioning = false)",
                   DBI::dbQuoteString(duck, local[i]))
    who <- sprintf("config '%s': %s", catalog$config[i], catalog$key[i])
    got <- names(DBI::dbGetQuery(duck, sprintf("SELECT * FROM %s LIMIT 0",
                                               src)))
    if (!identical(got, cols)) {
      bad <- c(bad, paste(who, "does not hold the columns the manifest names"))
      next
    }
    n <- DBI::dbGetQuery(duck, sprintf("SELECT count(*) AS n FROM %s", src))$n
    if (n != catalog$rows[i]) {
      bad <- c(bad, sprintf("%s holds %.0f rows, the manifest says %.0f", who,
                            n, catalog$rows[i]))
    }
    held[[i]] <- data.frame(
      config = catalog$config[i],
      wsg = DBI::dbGetQuery(duck, sprintf(
        "SELECT DISTINCT watershed_group_code AS w FROM %s", src))$w,
      stringsAsFactors = FALSE)
  }
  .lnk_rollup_refuse(bad)
  held <- unique(do.call(rbind, held))
  held <- held[order(held$config, held$wsg, method = "radix"), , drop = FALSE]
  rownames(held) <- NULL
  entries <- attr(catalog, "configs")
  held$config_hash <- vapply(seq_len(nrow(held)), function(i) {
    e <- Filter(function(x) identical(x$config, held$config[i]), entries)
    r <- Filter(function(x) identical(x$watershed_group_code, held$wsg[i]),
                unlist(lapply(e, function(x) x$runs), recursive = FALSE))
    if (length(r) != 1L) return(NA_character_)
    as.character(r[[1]]$config_hash %||% NA_character_)
  }, character(1))
  lost <- is.na(held$config_hash)
  .lnk_rollup_refuse(sprintf(
    "config '%s': its parts hold %s, and the manifest names no one run of it with a config_hash",
    held$config[lost], held$wsg[lost]))
  held
}

#' A build's barrier scenario from its rule ids: each once, sorted, `;` between.
#' @param ids Character, or NULL for a bundle with no rules file, which ran the
#'   built-in rule.
#' @noRd
.lnk_rollup_scenario_text <- function(ids) {
  if (is.null(ids)) ids <- .lnk_barrier_rules_builtin$rule_id
  paste(sort(unique(ids), method = "radix"), collapse = ";")
}

#' Which crossings a build counted as barriers, from the root's bundle copy.
#'
#' The copy is found in the manifest's `files[]` by the build's `config_hash`:
#' `bundles[].files` lists files only for the hash equal to the bundle's at the
#' last export, so an older build's copy, still in the root, is not there. A
#' copy with no rules file ran the built-in rule (`.lnk_barrier_rules()`).
#' @return A list: `scenario`, `built_in`, and `key` and `md5` of the rules
#'   file (NULL when built in); or `bad`, the reason there is none.
#' @noRd
.lnk_rollup_scenario <- function(catalog, config_hash, cache_dir) {
  prefix <- paste0("config/", sub("^sha256:", "sha256-", config_hash), "/")
  own <- Filter(function(f) startsWith(as.character(f$key), prefix),
                attr(catalog, "files"))
  if (length(own) == 0L) {
    return(list(bad = "the root holds no copy of its bundle"))
  }
  rf <- Filter(function(f) {
    identical(basename(f$key), "parameters_barrier_rules.csv")
  }, own)
  if (length(rf) > 1L) {
    return(list(bad = sprintf("its bundle copy holds %d rules files",
                              length(rf))))
  }
  ids <- NULL
  if (length(rf) == 1L) {
    f <- rf[[1]]
    f$href <- paste0(.lnk_manifest_base(attr(catalog, "manifest")), "/", f$key)
    path <- tryCatch(.lnk_part_fetch(f, cache_dir), error = function(e) e)
    if (inherits(path, "error")) return(list(bad = conditionMessage(path)))
    ids <- trimws(utils::read.csv(path, colClasses = "character",
                                  check.names = FALSE)[["rule_id"]])
    if (length(ids) == 0L ||
        !all(grepl("^[A-Za-z][A-Za-z0-9_]*$", ids))) {
      return(list(bad = paste(f$key, "holds no usable rule_id column")))
    }
  }
  out <- list(scenario = .lnk_rollup_scenario_text(ids),
              built_in = length(rf) == 0L)
  if (length(rf) == 1L) out <- c(out, list(key = f$key, md5 = f$md5))
  out
}

#' Each build's barrier scenario, one row per config and `config_hash`.
#' @return A list of lists: `config`, `config_hash`, then
#'   `.lnk_rollup_scenario()`'s.
#' @noRd
.lnk_rollup_rules <- function(catalog, builds, cache_dir) {
  u <- unique(builds[, c("config", "config_hash")])
  u <- u[order(u$config, u$config_hash, method = "radix"), , drop = FALSE]
  out <- lapply(seq_len(nrow(u)), function(i) {
    c(list(config = u$config[i], config_hash = u$config_hash[i]),
      .lnk_rollup_scenario(catalog, u$config_hash[i], cache_dir))
  })
  .lnk_rollup_refuse(unlist(lapply(out, function(x) {
    if (is.null(x$bad)) return(NULL)
    sprintf("config '%s', build %s: %s", x$config, x$config_hash, x$bad)
  })))
  out
}

#' Sum every config and species of a catalog against the line lookup.
#' @param lines From `.lnk_rollup_lines()`.
#' @return The sums, one data frame with `config` and `species`.
#' @noRd
.lnk_rollup_sums <- function(duck, catalog, local, lines,
                             ct = .lnk_rollup_contract()) {
  if (anyDuplicated(lines$linear_feature_id) > 0L) {
    stop("the line lookup answered a line more than once", call. = FALSE)
  }
  lack <- setdiff(lines$key_no_polygon, c(NA, .lnk_rollup_keys_no_polygon))
  if (length(lack) > 0L) {
    stop(sum(lines$key_no_polygon %in% lack), " line(s) of these groups name ",
         length(lack), " waterbody key(s) in none of this database's ",
         "Freshwater Atlas lake, reservoir, wetland and river polygons (",
         paste(utils::head(lack, 5), collapse = ", "),
         if (length(lack) > 5L) ", ...", "), so their km would count as ",
         "stream. Load the polygons; a key the atlas itself has no polygon ",
         "for is added to .lnk_rollup_keys_no_polygon", call. = FALSE)
  }
  other <- setdiff(lines$waterbody, unlist(ct$waterbodies))
  if (length(other) > 0L) {
    stop("the line lookup answered a waterbody the contract does not name: ",
         paste(other, collapse = ", "), call. = FALSE)
  }
  duckdb::duckdb_register(duck, "line", lines)
  set <- unique(catalog[, c("config", "species")])
  bad <- character(0)
  out <- lapply(seq_len(nrow(set)), function(i) {
    f <- local[catalog$config == set$config[i] &
                 catalog$species == set$species[i]]
    DBI::dbExecute(duck, sprintf(
      "CREATE OR REPLACE TEMP TABLE seg AS
       SELECT watershed_group_code, blue_line_key, downstream_route_measure,
              linear_feature_id, edge_type, length_metre, spawning, rearing,
              access, mapping_code_barrier
         FROM read_parquet([%s], hive_partitioning = false)",
      paste(DBI::dbQuoteString(duck, f), collapse = ", ")))
    n <- unlist(DBI::dbGetQuery(duck, .lnk_rollup_check_sql()))
    n <- n[names(.lnk_rollup_refusals)]
    if (any(n > 0)) {
      bad <<- c(bad, sprintf(
        "config '%s' %s: %s", set$config[i], set$species[i],
        paste(sprintf("%.0f %s", n[n > 0], .lnk_rollup_refusals[n > 0]),
              collapse = ", ")))
      return(NULL)
    }
    x <- DBI::dbGetQuery(duck, .lnk_rollup_sums_sql(ct))
    cbind(data.frame(config = rep(set$config[i], nrow(x)),
                     species = rep(set$species[i], nrow(x)),
                     stringsAsFactors = FALSE), x)
  })
  .lnk_rollup_refuse(bad)
  do.call(rbind, out)
}

#' Write the table as LF text, renamed into place.
#' @noRd
.lnk_rollup_write <- function(df, path, ct = .lnk_rollup_contract()) {
  cells <- lapply(names(df), function(n) {
    v <- df[[n]]
    s <- if (n == "km") {
      sprintf("%.*f", as.integer(ct$km_decimals), v)
    } else {
      as.character(v)
    }
    s[is.na(v)] <- ""
    s
  })
  # nothing link writes there needs quoting, and the contract says none is
  if (any(vapply(cells, function(s) any(grepl("[\",\r\n]", s)), logical(1)))) {
    stop("a roll-up cell holds a comma, a quote or a line end", call. = FALSE)
  }
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  tmp <- paste0(path, ".tmp")
  con <- file(tmp, open = "wb")
  writeLines(enc2utf8(c(paste(names(df), collapse = ","),
                        do.call(paste, c(cells, sep = ",")))),
             con, sep = "\n", useBytes = TRUE)
  close(con)
  if (!file.rename(tmp, path)) {
    unlink(tmp)
    stop("could not move ", path, " into place", call. = FALSE)
  }
  invisible(path)
}

#' Write a habitat export's roll-up table
#'
#' Writes one CSV of what a habitat export adds up to: kilometres of spawning
#' and rearing per config, watershed group and species, split by the species'
#' access code, the barrier token below (`mapping_code_barrier`) and whether
#' the line lies in a stream, a lake, a wetland or is a lake connection line.
#' It covers every config in the root, so a page showing two configs or two
#' barrier definitions reads its numbers from one file beside the tiles. The
#' columns and how to sum them are link's roll-up contract,
#' `inst/extdata/rollup_habitat_v1.yaml`; the file lands at
#' `<root>/rollup/v1/habitat_km.csv`.
#'
#' Over a config, group and species, the `spawning` rows sum to
#' [lnk_rollup_wsg()]'s `spawning_km`, the `rearing` rows other than
#' `lake_connection` to its `rearing_km`, and the `lake_connection` ones to its
#' `rearing_lake_connection_km`, each before that function rounds. `km` has six
#' decimals, so a sum over n rows is within n half millimetres. The table
#' holds habitat only, so `accessible_km` cannot be had from it. A species the
#' build modelled in a group with none of a habitat has one row of 0 km;
#' a species it did not model has none.
#'
#' `barrier_scenario` names which crossings each group's build counted as
#' human-made barriers: the rule ids of the `parameters_barrier_rules.csv` in
#' the root's own copy of the build's bundle, never today's bundle.
#'
#' The parts are read from the catalog, each checked by md5, and summed in
#' duckdb. They do not say which lines lie in lakes and wetlands, so the
#' database must hold the Freshwater Atlas stream network and its lake,
#' reservoir, wetland and river polygons; nothing is written to it. It refuses, rather
#' than write a table that is short or cannot be explained: a root exported
#' before `mapping_code_barrier`, accessible segments with no token, a line the
#' database's atlas lacks or classes under another edge type, a repeated
#' segment, a line whose waterbody the database has no polygon for (but the 12
#' the atlas itself has none for, which count as stream), parts that are not
#' what the manifest says, and a build whose
#' bundle the root holds no copy of.
#'
#' Any export into the root drops the table, since it covers every config
#' there; write it again after.
#'
#' @param conn A DBI connection to PostgreSQL with the Freshwater Atlas.
#' @param catalog A catalog from [lnk_catalog()], every part of the root.
#' @param root The export's root directory; the file is written under it.
#' @param cache_dir Where downloaded parts are kept (see [lnk_db_load()]).
#' @param link_state `NULL`, or a list of `sha` and `dirty`, as for
#'   [lnk_tiles_build()].
#' @return The roll-up entry, a list: `key`, `bytes`, `md5`, `rows`, `sources`
#'   (every part's `key` and `md5`), `barrier_rules` (per config and
#'   `config_hash`: `scenario`, `built_in`, and the rules file's `key` and
#'   `md5`) and `build` (link's version, sha and dirty flag, the contract's
#'   version and fingerprint).
#' @family export
#' @export
#' @examples
#' \dontrun{
#' conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
#'                     user = "postgres", password = "postgres")
#' cat <- lnk_catalog("habitat_v1/manifest.json")
#' entry <- lnk_scenario_rollup(conn, cat, root = "habitat_v1")
#'
#' # Chinook rearing km by what lies below, one config against another
#' km <- read.csv(file.path("habitat_v1", entry$key))
#' ch <- subset(km, species == "CH" & habitat == "rearing" &
#'                waterbody != "lake_connection")
#' xtabs(km ~ config + mapping_code_barrier, ch)
#' }
lnk_scenario_rollup <- function(conn, catalog, root,
                                cache_dir = tools::R_user_dir("link", "cache"),
                                link_state = NULL) {
  stopifnot(inherits(conn, "DBIConnection"), is.data.frame(catalog),
            nrow(catalog) > 0L,
            is.character(root), length(root) == 1L, nzchar(root))
  if (!requireNamespace("duckdb", quietly = TRUE)) {
    stop("lnk_scenario_rollup() needs the duckdb package", call. = FALSE)
  }
  contract_path <- .lnk_rollup_contract_path()
  ct <- .lnk_rollup_contract(contract_path)
  fingerprint <- .lnk_rollup_fingerprint(contract_path)
  if (!identical(fingerprint, .lnk_rollup_fingerprint_pinned(ct))) {
    stop("this link's roll-up contract v", ct$version, " (its YAML or SQL) ",
         "is not the one released as v", ct$version, ": a change to what a ",
         "key holds is a new contract version", call. = FALSE)
  }
  link_sha <- .lnk_pkg_git_sha("link")
  link_dirty <- .lnk_pkg_git_dirty("link")
  if (!is.null(link_state)) {
    if (!identical(link_state$sha, link_sha)) {
      stop("link's checkout moved between the caller's read and this build",
           call. = FALSE)
    }
    link_dirty <- link_state$dirty
  }

  configs <- sort(unique(catalog$config), method = "radix")
  absent <- setdiff(vapply(attr(catalog, "configs"), function(x) x$config,
                           character(1)), configs)
  if (length(absent) > 0L) {
    stop("the catalog holds no parts of config ",
         paste(absent, collapse = ", "), ", which its manifest lists: the ",
         "table covers every config in the root", call. = FALSE)
  }
  if (!"mapping_code_barrier" %in% names(.lnk_catalog_cols(catalog))) {
    stop("the parts of config ", paste(configs, collapse = ", "), " have no ",
         "mapping_code_barrier column (exported before it, link#630). Export ",
         "them again", call. = FALSE)
  }
  catalog <- catalog[order(catalog$key, method = "radix"), , drop = FALSE]
  local <- vapply(seq_len(nrow(catalog)), function(i) {
    .lnk_part_fetch(catalog[i, ], cache_dir)
  }, character(1))

  duck <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(duck, shutdown = TRUE), add = TRUE)
  # one thread, so a sum adds in one order and the bytes are reproducible
  DBI::dbExecute(duck, "SET threads = 1")
  builds <- .lnk_rollup_builds(duck, catalog, local)
  rules <- .lnk_rollup_rules(catalog, builds, cache_dir)
  lines <- .lnk_rollup_lines(conn, sort(unique(builds$wsg), method = "radix"))
  km <- .lnk_rollup_sums(duck, catalog, local, lines, ct)

  hash <- builds$config_hash[match(paste(km$config, km$watershed_group_code),
                                   paste(builds$config, builds$wsg))]
  km$barrier_scenario <- vapply(rules, function(x) x$scenario, character(1))[
    match(paste(km$config, hash),
          vapply(rules, function(x) paste(x$config, x$config_hash),
                 character(1)))]
  cols <- vapply(ct$cols, function(x) x$name, character(1))
  km <- km[, cols]
  km <- km[do.call(order, c(unname(as.list(km)), method = "radix")), ,
           drop = FALSE]

  if (!identical(.lnk_rollup_fingerprint(contract_path), fingerprint) ||
      !identical(.lnk_pkg_git_sha("link"), link_sha)) {
    stop("link's checkout or its roll-up contract changed during the build; ",
         "build it again", call. = FALSE)
  }
  key <- .lnk_rollup_key(ct)
  dest <- file.path(root, key)
  .lnk_rollup_write(km, dest, ct)
  list(
    key = key,
    bytes = as.numeric(file.size(dest)),
    md5 = unname(tools::md5sum(dest)),
    rows = nrow(km),
    sources = lapply(seq_len(nrow(catalog)), function(i) {
      list(key = catalog$key[i], md5 = catalog$md5[i])
    }),
    barrier_rules = rules,
    build = list(
      link_version = as.character(utils::packageVersion("link")),
      link_sha = link_sha,
      link_dirty = link_dirty,
      contract_version = as.integer(ct$version),
      contract_fingerprint = fingerprint
    )
  )
}

#' A roll-up table whose sources are not every part the manifest lists.
#'
#' The table covers every config in the root, so a part added, dropped or
#' changed since makes it stale.
#' @param m A manifest as a list.
#' @return Character, one line per stale entry.
#' @noRd
.lnk_manifest_rollup_stale <- function(m) {
  ids <- function(x) {
    sort(vapply(x, function(p) paste(p$key, p$md5), character(1)),
         method = "radix")
  }
  have <- ids(m$parts)
  out <- character(0)
  for (e in m$rollup) {
    if (!identical(have, ids(e$sources))) {
      out <- c(out, sprintf(paste(
        "the roll-up table %s was summed from other parts than the manifest",
        "lists (write it again: BUILD --rollup)"), e$key))
    }
  }
  out
}

#' A roll-up table at this contract version's key written under another.
#' @noRd
.lnk_manifest_rollup_contract_stale <- function(entries,
                                                path = .lnk_rollup_contract_path()) {
  ct <- .lnk_rollup_contract(path)
  now <- .lnk_rollup_fingerprint_pinned(ct)
  pre <- sprintf("rollup/v%d/", as.integer(ct$version))
  out <- character(0)
  for (e in entries) {
    if (!startsWith(as.character(e$key), pre)) next
    if (!identical(as.character(e$build$contract_fingerprint %||% NA), now)) {
      out <- c(out, sprintf(paste(
        "the roll-up table %s was written under another roll-up contract",
        "(write it again: BUILD --rollup)"), e$key))
    }
  }
  out
}

#' Live roll-up keys a new manifest would drop, or fill differently.
#'
#' As `.lnk_manifest_tiles_diff_lost()`: a key dropped is lost to a page that
#' reads it, one kept under another contract fingerprint is redefined, and a
#' dropped key of a later contract version (`attr(, "later")`) is not this
#' link's to drop even on purpose.
#' @noRd
.lnk_manifest_rollup_lost <- function(old, new) {
  fp <- function(m) {
    stats::setNames(vapply(m$rollup, function(e) {
      as.character(e$build$contract_fingerprint %||% NA)
    }, character(1)), vapply(m$rollup, function(e) as.character(e$key),
                             character(1)))
  }
  o <- fp(old)
  n <- fp(new)
  now <- as.integer(.lnk_rollup_contract()$version)
  lost <- setdiff(names(o), names(n))
  v <- suppressWarnings(as.integer(sub("^rollup/v([0-9]+)/.*$", "\\1", lost)))
  later <- !is.na(v) & v > now
  same <- !is.na(v) & v == now
  remedy <- rep(sprintf(paste(
    "an earlier contract version's key, which this link (v%d) does not",
    "write: only LNK_PUBLISH_REPLACE=1 drops it"), now), length(lost))
  remedy[same] <- "write it: BUILD --rollup"
  remedy[later] <- paste(
    "a later contract version's key, written by a newer link: publish from",
    "that link (not even LNK_PUBLISH_REPLACE=1 drops it here)")
  both <- intersect(names(o), names(n))
  redef <- both[!mapply(identical, o[both], n[both])]
  out <- c(sprintf("the roll-up table %s is dropped (%s)", lost, remedy),
           sprintf(paste("the roll-up table %s would be filled under another",
                         "roll-up contract than the published one"), redef))
  attr(out, "later") <- c(later, rep(FALSE, length(redef)))
  out
}

#' Put a roll-up entry into a built root's manifest.
#'
#' Replaces the entry at its key. The file must be on disk with its md5 and its
#' sources must be every part the manifest lists now; the manifest is rewritten
#' atomically.
#' @noRd
.lnk_manifest_rollup_set <- function(root, entry) {
  path <- file.path(root, "manifest.json")
  m <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  f <- file.path(root, entry$key)
  if (!file.exists(f) || !identical(unname(tools::md5sum(f)), entry$md5)) {
    stop(entry$key, " is missing or not the file its entry describes",
         call. = FALSE)
  }
  # through JSON, so the entry reads as a kept one does
  new <- jsonlite::fromJSON(jsonlite::toJSON(entry, auto_unbox = TRUE,
                                             digits = NA, null = "null",
                                             na = "null"),
                            simplifyVector = FALSE)
  m$rollup <- c(Filter(function(e) !identical(e$key, entry$key), m$rollup),
                list(new))
  stale <- c(.lnk_manifest_rollup_stale(m),
             .lnk_manifest_rollup_contract_stale(m$rollup))
  if (length(stale) > 0L) stop(paste(stale, collapse = "; "), call. = FALSE)
  tmp <- tempfile(tmpdir = root, fileext = ".json")
  jsonlite::write_json(m, tmp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null")
  if (!file.rename(tmp, path)) {
    unlink(tmp)
    stop("could not move the manifest into place", call. = FALSE)
  }
  invisible(path)
}
# nolint end: indentation_linter
