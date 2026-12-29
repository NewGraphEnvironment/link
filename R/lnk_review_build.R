# nolint start: indentation_linter
# The habitat review set (link#332): one GeoParquet of what two configs draw
# for a few watershed groups, with the grades the knowledge repository made
# from the same build. Every input is checked before anything is joined, and
# every refusal names its cause, with a count where rows are at fault.

#' The review set's column contract.
#' @noRd
.lnk_review_contract_path <- function() {
  system.file("extdata", "review_segment_v1.yaml", package = "link",
              mustWork = TRUE)
}

#' The set's CRS as PROJJSON, shipped so a file's bytes do not move with the
#' PROJ version of the host.
#' @noRd
.lnk_review_crs_path <- function() {
  system.file("extdata", "epsg_3005.projjson", package = "link",
              mustWork = TRUE)
}

#' Read and check the review contract.
#' @noRd
.lnk_review_contract <- function(path = .lnk_review_contract_path()) {
  y <- .lnk_yaml_read(path)
  need <- c("version", "files", "crs", "geometry_type", "order_by", "stages",
            "cols")
  miss <- setdiff(need, names(y))
  if (length(miss) > 0L) {
    stop("review contract ", path, " lacks ", paste(miss, collapse = ", "),
         call. = FALSE)
  }
  y
}

#' The contract's column types, named, in file order.
#' @noRd
.lnk_review_cols <- function(ct = .lnk_review_contract()) {
  stats::setNames(vapply(ct$cols, function(x) x$type, character(1)),
                  vapply(ct$cols, function(x) x$name, character(1)))
}

#' duckdb's type for each type a contract or a manifest names.
#' @noRd
.lnk_review_types <- c(
  # link's contract
  integer = "INTEGER", double = "DOUBLE", string = "VARCHAR",
  logical = "BOOLEAN", geometry = "BLOB",
  bbox = "STRUCT(xmin DOUBLE, ymin DOUBLE, xmax DOUBLE, ymax DOUBLE)",
  # the grades' manifest, which names arrow's
  int32 = "INTEGER", bool = "BOOLEAN")

#' The columns link reads of a grade file and of the key table.
#'
#' A contract with the knowledge repository: a change is agreed there first.
#' @noRd
.lnk_review_grade_cols <- list(
  grades = c(blue_line_key = "int32", downstream_route_measure = "double",
             upstream_route_measure = "double",
             watershed_group_code = "string", linear_feature_id = "int32",
             length_metre = "double", species_code = "string",
             stage = "string", accessible = "bool", stream_branch = "bool",
             grade = "double", grade_class = "string", no_grade = "string",
             rule_id = "string"),
  keys = c(rule_id = "string", species_code = "string", stage = "string",
           status = "string", rule_published = "string", drawn = "string",
           rule_drawn = "string", difference = "string", grades = "string",
           groups = "string", link_config = "string",
           link_run_uid = "string"))

#' Stop with every problem found, if any.
#' @noRd
.lnk_review_refuse <- function(bad) {
  if (length(bad) == 0L) return(invisible(NULL))
  stop("no review set from these inputs: ", paste(bad, collapse = "; "),
       call. = FALSE)
}

#' Run a set of counting checks, and word the ones that found something.
#'
#' @param causes A named list, one per check: `sql`, an aggregate over `from`,
#'   and `why`, the words after its count.
#' @param from SQL text after `FROM`.
#' @param what What was checked, for the message.
#' @return Character: one line when anything was counted, else none.
#' @noRd
.lnk_review_count <- function(duck, causes, from, what) {
  sel <- paste(sprintf("%s AS %s", vapply(causes, function(x) x$sql,
                                          character(1)), names(causes)),
               collapse = ",\n       ")
  n <- unlist(DBI::dbGetQuery(duck, sprintf("SELECT %s\n  FROM %s", sel, from)))
  n <- n[names(causes)]
  if (anyNA(n)) stop(what, ": a check gave no count", call. = FALSE)
  if (!any(n > 0)) return(character(0))
  why <- vapply(causes, function(x) x$why, character(1))
  sprintf("%s: %s", what, paste(sprintf("%.0f %s", n[n > 0], why[n > 0]),
                                collapse = ", "))
}

#' One check: rows where `cond` holds.
#' @noRd
.lnk_review_cause <- function(cond, why) {
  list(sql = sprintf("count(*) FILTER (WHERE %s)", cond), why = why)
}

#' The SHA-256 of a file's bytes.
#' @noRd
.lnk_sha256 <- function(path) {
  digest::digest(path, algo = "sha256", file = TRUE)
}

#' A group list as written in a key (`BULK;MORR`), as a sorted set.
#' @noRd
.lnk_review_groups <- function(x) {
  if (length(x) != 1L || is.na(x)) return(character(0))
  v <- trimws(strsplit(x, ";", fixed = TRUE)[[1]])
  sort(unique(v[nzchar(v)]), method = "radix")
}

# ---- the grades --------------------------------------------------------------

#' The files a grades manifest lists, one row each.
#'
#' Two shapes of entry: a table in parts (`parts[]`, with `schema` on the
#' parent) and a single file.
#' @return A list of lists: `table`, `path`, `href`, `rows`, `bytes`, `sha256`,
#'   `species_code`, `stage` (NA for a file with no path keys) and `schema`.
#' @noRd
.lnk_review_entries <- function(m, base) {
  out <- list()
  for (f in m$files) {
    for (p in if (is.null(f$parts)) list(f) else f$parts) {
      path <- as.character(p$path %||% NA_character_)
      # it is joined to a directory, here and in the cache
      if (is.na(path) || !grepl("^[A-Za-z0-9_][A-Za-z0-9_=./-]*$", path) ||
          grepl("..", path, fixed = TRUE)) {
        stop("the grades' manifest lists an unusable path: ", path,
             call. = FALSE)
      }
      if (!grepl("^[0-9a-f]{64}$", p$sha256 %||% "")) {
        stop(path, " has no valid sha256 in the grades' manifest",
             call. = FALSE)
      }
      out[[length(out) + 1L]] <- list(
        table = as.character(f$table %||% NA_character_), path = path,
        href = paste0(base, "/", path), rows = as.numeric(p$rows %||% NA),
        bytes = as.numeric(p$bytes %||% NA), sha256 = p$sha256,
        species_code = as.character(p$keys$species_code %||% NA_character_),
        stage = as.character(p$keys$stage %||% NA_character_),
        schema = unlist(f$schema))
    }
  }
  out
}

#' One of a set's files as a local file that matches the entry listing it.
#'
#' As `.lnk_part_fetch()`, which wants an md5: a local file is checked in
#' place, a remote one downloaded, checked, then moved to its cached name.
#' @param entry A list: `path`, `href`, `bytes` and `sha256`.
#' @param folder The set's own folder in the cache.
#' @param listed What lists the file, for the message.
#' @noRd
.lnk_review_fetch <- function(entry, cache_dir, folder = "review_grade",
                              listed = "the grades' manifest") {
  check <- function(f) {
    isTRUE(file.exists(f)) &&
      identical(as.numeric(file.size(f)), entry$bytes) &&
      identical(.lnk_sha256(f), entry$sha256)
  }
  local <- !startsWith(entry$href, "s3://") &&
    !grepl("^https?://", entry$href)
  dest <- if (local) entry$href else
    file.path(cache_dir, folder, entry$path)
  if (check(dest)) return(dest)
  if (!local) {
    tmp <- paste0(dest, ".part")
    on.exit(unlink(tmp), add = TRUE)
    .lnk_fetch_file(entry$href, tmp)
    if (check(tmp)) {
      if (!file.rename(tmp, dest)) stop("could not move ", tmp, call. = FALSE)
      return(dest)
    }
  }
  stop(entry$path, " does not match the size and sha256 in ", listed,
       call. = FALSE)
}

#' Hold a grades file to the schema and row count its manifest gives, and to
#' the columns link reads.
#' @return Character, one line per problem.
#' @noRd
.lnk_review_shape <- function(duck, entry, local) {
  want <- .lnk_review_grade_cols[[entry$table]]
  said <- entry$schema
  bad <- character(0)
  lost <- names(want)[!names(want) %in% names(said) |
                        want != said[names(want)]]
  if (length(lost) > 0L) {
    bad <- c(bad, sprintf("%s: the manifest's schema lacks %s, or gives another type",
                          entry$path, paste(lost, collapse = ", ")))
  }
  src <- sprintf("read_parquet(%s, hive_partitioning = false)",
                 DBI::dbQuoteString(duck, local))
  d <- DBI::dbGetQuery(duck, sprintf("DESCRIBE SELECT * FROM %s", src))
  if (!identical(d$column_name, names(said)) ||
      !identical(d$column_type, unname(.lnk_review_types[said]))) {
    bad <- c(bad, paste0(entry$path, ": its columns are not the ones its ",
                         "manifest's schema names"))
  }
  n <- DBI::dbGetQuery(duck, sprintf("SELECT count(*) AS n FROM %s", src))$n
  if (!isTRUE(n == entry$rows)) {
    bad <- c(bad, sprintf("%s holds %.0f rows, the manifest says %.0f",
                          entry$path, n, entry$rows))
  }
  bad
}

#' The recipe id of the grades' receipt, which their manifest does not list.
#'
#' Used only when the receipt is the one these files were written with: the
#' SHA-256 of every file it names must be the manifest's.
#' @noRd
.lnk_review_grades_recipe <- function(base, entries) {
  dir <- tempfile("review_receipt")
  on.exit(unlink(dir, recursive = TRUE), add = TRUE)
  .lnk_fetch_file(paste0(base, "/receipt.json"), file.path(dir, "receipt.json"))
  r <- crate::crt_receipt_read(dir)
  got <- vapply(r$result$parts, function(p) as.character(p$sha256),
                character(1))
  want <- stats::setNames(vapply(entries, function(e) e$sha256, character(1)),
                          vapply(entries, function(e) e$path, character(1)))
  if (!setequal(names(got), names(want)) ||
      !identical(got[names(want)], want)) {
    .lnk_review_refuse("the grades' receipt names other files than their manifest")
  }
  id <- r$recipe$recipe_id
  if (!grepl("^[0-9a-f]{64}$", id %||% "")) {
    .lnk_review_refuse("the grades' receipt holds no recipe_id")
  }
  id
}

#' Read a grades set: its manifest, its receipt, and the files the manifest
#' lists, each checked.
#'
#' @param manifest Path or URL of the grades' `manifest.json`.
#' @return A list: `provenance`, `entries` (as `.lnk_review_entries()`, with
#'   `local`), `keys` (the key table, a data frame), `keys_file`,
#'   `keys_sha256` and `recipe_id`.
#' @noRd
.lnk_review_grades <- function(duck, manifest, cache_dir) {
  m <- tryCatch(jsonlite::fromJSON(.lnk_fetch_text(manifest),
                                   simplifyVector = FALSE),
                error = function(e) {
                  stop("could not read the grades' manifest ", manifest, ": ",
                       conditionMessage(e), call. = FALSE)
                })
  if (!identical(as.integer(m$manifest_version), 1L) ||
      !identical(m$id, "habitat/review_grade")) {
    stop(manifest, " is not a version 1 manifest of habitat/review_grade",
         call. = FALSE)
  }
  base <- .lnk_manifest_base(manifest)
  all <- .lnk_review_entries(m, base)
  tab <- vapply(all, function(e) e$table, character(1))
  if (sum(tab %in% "keys") != 1L || !any(tab %in% "grades")) {
    .lnk_review_refuse("the grades' manifest does not list one key table and its grade files")
  }
  entries <- all[tab %in% c("keys", "grades")]
  for (i in seq_along(entries)) {
    entries[[i]]$local <- .lnk_review_fetch(entries[[i]], cache_dir)
  }
  .lnk_review_refuse(unlist(lapply(entries, function(e) {
    .lnk_review_shape(duck, e, e$local)
  })))
  k <- Filter(function(e) e$table == "keys", entries)[[1]]
  list(provenance = m$provenance,
       entries = Filter(function(e) e$table == "grades", entries),
       keys = DBI::dbGetQuery(duck, sprintf(
         "SELECT %s FROM read_parquet(%s, hive_partitioning = false)
           ORDER BY species_code, stage, rule_id",
         paste(names(.lnk_review_grade_cols$keys), collapse = ", "),
         DBI::dbQuoteString(duck, k$local))),
       keys_file = k$local, keys_sha256 = k$sha256,
       recipe_id = .lnk_review_grades_recipe(base, all))
}

# ---- the habitat export's side -----------------------------------------------

#' A config's builds of the target groups, from the habitat manifest.
#' @return A list: `config`, `wsgs` (every group the entry names) and, over the
#'   target groups' runs, sorted unique `run_uid`, `config_hash`, `tokens` and
#'   `discharge_source`; `exported_by` is the link version that exported it.
#' @noRd
.lnk_review_builds <- function(catalog, config, groups) {
  e <- Filter(function(x) identical(x$config, config), attr(catalog, "configs"))
  if (length(e) != 1L) {
    stop("the habitat manifest does not hold config '", config, "'",
         call. = FALSE)
  }
  e <- e[[1]]
  runs <- Filter(function(r) r$watershed_group_code %in% groups, e$runs)
  g <- vapply(runs, function(r) r$watershed_group_code, character(1))
  if (!setequal(g, groups) || anyDuplicated(g) > 0L) {
    .lnk_review_refuse(sprintf(
      "config '%s' does not name one build of each of %s", config,
      paste(groups, collapse = ", ")))
  }
  field <- function(f) {
    v <- vapply(runs, function(r) as.character(r[[f]] %||% NA), character(1))
    sort(unique(v), method = "radix", na.last = TRUE)
  }
  id <- list(run_uid = field("run_uid"), config_hash = field("config_hash"))
  if (anyNA(unlist(id))) {
    .lnk_review_refuse(sprintf(
      "config '%s' has a build of these groups with no run_uid or config_hash",
      config))
  }
  c(list(config = config,
         wsgs = vapply(e$wsgs, as.character, character(1))), id,
    list(tokens = sort(unique(vapply(runs, function(r) {
           paste(vapply(c("token_cut", "token_acc", "token_grad", "token_flow"),
                        function(t) as.character(r[[t]] %||% "untokened"),
                        character(1)), collapse = " ")
         }, character(1))), method = "radix"),
         # NULL on a run from before #331, which read fwapg
         discharge_source = sort(unique(vapply(runs, function(r) {
           as.character(r$discharge_source %||% "fwapg")
         }, character(1))), method = "radix"),
         exported_by = as.character(e$exported_by$link_version %||%
                                      "not recorded")))
}

#' The target groups a config models a species in, by its parts.
#' @noRd
.lnk_review_modelled <- function(catalog, config, species, groups) {
  w <- catalog$wsgs[catalog$config == config & catalog$species == species]
  sort(intersect(as.character(unlist(strsplit(w, ",", fixed = TRUE))), groups),
       method = "radix")
}

#' Hold the grades to the build they say they were made from.
#'
#' @param grades From `.lnk_review_grades()`.
#' @param build The tuned config's, from `.lnk_review_builds()`.
#' @return Character, one line per problem.
#' @noRd
.lnk_review_check_build <- function(grades, build) {
  p <- grades$provenance
  bad <- character(0)
  differs <- function(what, theirs, ours) {
    theirs <- unlist(theirs)
    if (length(theirs) > 0L && setequal(theirs, ours)) return(NULL)
    sprintf("the grades were made from %s %s, the export's is %s", what,
            paste(theirs, collapse = ", "), paste(ours, collapse = ", "))
  }
  c(bad,
    differs("link_config", p$link_config, build$config),
    differs("link_run_uid", p$link_run_uid, build$run_uid),
    differs("link_config_hash", p$link_config_hash, build$config_hash),
    differs("groups", p$groups, build$wsgs),
    differs("link_config (in the key table)", unique(grades$keys$link_config),
            build$config),
    differs("link_run_uid (in the key table)",
            unique(grades$keys$link_run_uid), build$run_uid))
}

#' Hold the key table to itself, the catalog and the grade files.
#' @return Character, one line per problem.
#' @noRd
.lnk_review_check_keys <- function(grades, catalog, config, groups,
                                   ct = .lnk_review_contract()) {
  k <- grades$keys
  id <- paste(k$species_code, k$stage)
  bad <- character(0)
  if (anyDuplicated(id) > 0L || anyDuplicated(k$rule_id) > 0L) {
    bad <- c(bad, sprintf("the key table repeats %s", paste(unique(c(
      id[duplicated(id)], k$rule_id[duplicated(k$rule_id)])),
      collapse = ", ")))
  }
  odd <- !k$stage %in% names(ct$stages) |
    !k$grades %in% c("graded", "withheld", "none") |
    is.na(k$species_code) | is.na(k$rule_id) | is.na(k$status) |
    is.na(k$drawn)
  if (any(odd)) {
    bad <- c(bad, sprintf(paste(
      "key %s has no status, rule or drawn, or a stage or grades this link",
      "does not know"), paste(id[odd], collapse = ", ")))
  }
  for (i in seq_len(nrow(k))) {
    said <- .lnk_review_groups(k$groups[i])
    held <- .lnk_review_modelled(catalog, config, k$species_code[i], groups)
    if (!identical(said, held)) {
      bad <- c(bad, sprintf("key %s names groups %s, the export models it in %s",
                            id[i],
                            if (length(said)) paste(said, collapse = ", ") else
                              "none",
                            if (length(held)) paste(held, collapse = ", ") else
                              "none"))
    }
  }
  drawn <- lengths(lapply(k$groups, .lnk_review_groups)) > 0L
  want <- id[drawn & k$grades %in% c("graded", "withheld")]
  file <- vapply(grades$entries, function(e) paste(e$species_code, e$stage),
                 character(1))
  if (anyDuplicated(file) > 0L) {
    bad <- c(bad, sprintf("%s has more than one grade file",
                          paste(unique(file[duplicated(file)]),
                                collapse = ", ")))
  }
  lost <- setdiff(want, file)
  if (length(lost) > 0L) {
    bad <- c(bad, sprintf("key %s has grades and no grade file",
                          paste(lost, collapse = ", ")))
  }
  extra <- setdiff(file, want)
  if (length(extra) > 0L) {
    bad <- c(bad, sprintf("a grade file for %s, which no key with grades and groups names",
                          paste(extra, collapse = ", ")))
  }
  bad
}

#' What stops a grade file, for the key it belongs to.
#' @param key One row of the key table; `q` quotes a string for SQL.
#' @noRd
.lnk_review_grade_causes <- function(key, q) {
  list(
    repeated = list(
      sql = "count(*) - count(DISTINCT (blue_line_key, downstream_route_measure))",
      why = "repeated segment key(s)"),
    label = .lnk_review_cause(sprintf(
      "species_code IS DISTINCT FROM %s OR stage IS DISTINCT FROM %s OR rule_id IS DISTINCT FROM %s",
      q(key$species_code), q(key$stage), q(key$rule_id)),
      "row(s) labelled for another species, stage or rule"),
    reason = .lnk_review_cause("(grade IS NULL) = (no_grade IS NULL)",
      "row(s) with both or neither of a grade and a reason for none"),
    withheld = .lnk_review_cause(sprintf(
      "grade IS NOT NULL AND %s = 'withheld'", q(key$grades)),
      "grade(s) under a key whose grades are withheld"))
}

#' Load every grade file into duckdb as `grade`, each checked first.
#' @noRd
.lnk_review_load_grades <- function(duck, grades) {
  q <- function(x) as.character(DBI::dbQuoteString(duck, x))
  k <- grades$keys
  DBI::dbExecute(duck, sprintf("CREATE TEMP TABLE grade (%s)", paste(
    names(.lnk_review_grade_cols$grades),
    .lnk_review_types[.lnk_review_grade_cols$grades], collapse = ", ")))
  bad <- character(0)
  for (e in grades$entries) {
    key <- k[k$species_code == e$species_code & k$stage == e$stage, ,
             drop = FALSE]
    src <- sprintf("read_parquet(%s, hive_partitioning = false)", q(e$local))
    bad <- c(bad, .lnk_review_count(duck, .lnk_review_grade_causes(key, q),
                                    src, e$path))
    DBI::dbExecute(duck, sprintf("INSERT INTO grade SELECT %s FROM %s", paste(
      names(.lnk_review_grade_cols$grades), collapse = ", "), src))
  }
  .lnk_review_refuse(bad)
}

# ---- the join ----------------------------------------------------------------

#' The part columns the set reads.
#' @noRd
.lnk_review_part_cols <- c(
  "blue_line_key", "downstream_route_measure", "upstream_route_measure",
  "watershed_group_code", "linear_feature_id", "stream_order", "edge_type",
  "length_metre", "accessible", "access", "spawning", "rearing")

#' Load both configs' segments of the target groups into duckdb as `seg`.
#'
#' `side` is `tuned` or `default`. Only the key species' parts are fetched,
#' each checked by md5, columns and row count.
#' @param configs Named character: `tuned` and `default`.
#' @return The parts read, a list per side of md5s in key order.
#' @noRd
.lnk_review_load_segments <- function(duck, catalog, configs, species, groups,
                                      cache_dir) {
  cols <- .lnk_catalog_cols(catalog)
  if (!"access" %in% names(cols)) {
    .lnk_review_refuse("the habitat export has no access column (exported before link#423)")
  }
  q <- function(x) as.character(DBI::dbQuoteString(duck, x))
  DBI::dbExecute(duck, sprintf(
    "CREATE TEMP TABLE seg (side VARCHAR, species VARCHAR, %s)",
    paste(.lnk_review_part_cols, .lnk_review_types[cols[.lnk_review_part_cols]],
          collapse = ", ")))
  bad <- character(0)
  read <- list()
  for (side in names(configs)) {
    holds <- vapply(strsplit(catalog$wsgs, ",", fixed = TRUE), function(w) {
      anyNA(w) || any(w %in% groups)
    }, logical(1))
    p <- catalog[catalog$config == configs[[side]] &
                   catalog$species %in% species & holds, , drop = FALSE]
    p <- p[order(p$key, method = "radix"), , drop = FALSE]
    read[[side]] <- p$md5
    for (i in seq_len(nrow(p))) {
      src <- sprintf("read_parquet(%s, hive_partitioning = false)",
                     q(.lnk_part_fetch(p[i, ], cache_dir)))
      got <- names(DBI::dbGetQuery(duck, sprintf("SELECT * FROM %s LIMIT 0",
                                                 src)))
      if (!identical(got, names(cols))) {
        bad <- c(bad, paste(p$key[i],
                            "does not hold the columns its manifest names"))
        next
      }
      n <- DBI::dbGetQuery(duck, sprintf("SELECT count(*) AS n FROM %s", src))$n
      if (n != p$rows[i]) {
        bad <- c(bad, sprintf("%s holds %.0f rows, the manifest says %.0f",
                              p$key[i], n, p$rows[i]))
      }
      DBI::dbExecute(duck, sprintf(
        "INSERT INTO seg SELECT %s, %s, %s FROM %s
          WHERE watershed_group_code IN (%s)",
        q(side), q(p$species[i]), paste(.lnk_review_part_cols, collapse = ", "),
        src, paste(q(groups), collapse = ", ")))
    }
  }
  .lnk_review_refuse(bad)
  read
}

#' What stops one species' segments under one config.
#' @noRd
.lnk_review_segment_causes <- function() {
  list(
    repeated = list(
      sql = "count(*) - count(DISTINCT (blue_line_key, downstream_route_measure))",
      why = "repeated segment key(s)"),
    blank = .lnk_review_cause(
      "accessible IS NULL OR access IS NULL OR spawning IS NULL OR rearing IS NULL OR length_metre IS NULL",
      "row(s) with no access code, habitat flag or length"))
}

#' What stops one segment key read across the tuned config's species.
#' @noRd
.lnk_review_position_causes <- function() {
  list(positions = .lnk_review_cause(
    "n > 1 OR spread > 0.001",
    "segment key(s) with more than one position between species"))
}

#' What stops two configs' segments of one species.
#'
#' `t` is the tuned side and `d` the default, joined in full on the key.
#' `length_metre` is a sum of floating-point steps, so it is held to 1 mm.
#' @noRd
.lnk_review_config_causes <- function() {
  both <- "t.blue_line_key IS NOT NULL AND d.blue_line_key IS NOT NULL AND "
  differ <- function(col) {
    .lnk_review_cause(sprintf("%st.%s IS DISTINCT FROM d.%s", both, col, col),
                      sprintf("segment(s) whose %s differs between the configs",
                              col))
  }
  list(
    tuned_only = .lnk_review_cause("d.blue_line_key IS NULL",
                                   "segment(s) under the tuned config only"),
    default_only = .lnk_review_cause("t.blue_line_key IS NULL",
                                     "segment(s) under the default config only"),
    upstream = differ("upstream_route_measure"),
    feature = differ("linear_feature_id"),
    wsg = differ("watershed_group_code"),
    access = differ("access"),
    accessible = differ("accessible"),
    length = .lnk_review_cause(
      paste0(both, "abs(t.length_metre - d.length_metre) > 0.001"),
      "segment(s) whose length_metre differs between the configs by over 1 mm"))
}

#' What stops one key's grade rows, joined in full to its segments.
#' @noRd
.lnk_review_join_causes <- function() {
  both <- "t.blue_line_key IS NOT NULL AND g.blue_line_key IS NOT NULL AND "
  list(
    no_segment = .lnk_review_cause("t.blue_line_key IS NULL",
                                   "grade row(s) with no segment"),
    no_grade_row = .lnk_review_cause("g.blue_line_key IS NULL",
                                     "segment(s) with no grade row"),
    position = .lnk_review_cause(paste0(both,
      "(t.upstream_route_measure IS DISTINCT FROM g.upstream_route_measure",
      " OR t.linear_feature_id IS DISTINCT FROM g.linear_feature_id",
      " OR t.watershed_group_code IS DISTINCT FROM g.watershed_group_code)"),
      "grade row(s) whose position is not the segment's"),
    accessible = .lnk_review_cause(paste0(both,
      "t.accessible IS DISTINCT FROM g.accessible"),
      "grade row(s) whose accessible is not the segment's"),
    length = .lnk_review_cause(paste0(both,
      "(g.length_metre IS NULL OR abs(t.length_metre - g.length_metre) > 0.001)"),
      "grade row(s) whose length_metre is over 1 mm from the segment's"))
}

#' Check `seg` and `grade` against each other and the keys, before the join.
#' @param keys The key rows that draw rows (their `groups` not blank).
#' @noRd
.lnk_review_check_rows <- function(duck, keys) {
  q <- function(x) as.character(DBI::dbQuoteString(duck, x))
  side <- function(s, sp) {
    sprintf("(SELECT * FROM seg WHERE side = %s AND species = %s)", q(s), q(sp))
  }
  on <- paste("ON t.blue_line_key = %1$s.blue_line_key",
              "AND t.downstream_route_measure = %1$s.downstream_route_measure")
  bad <- character(0)
  for (sp in unique(keys$species_code)) {
    for (s in c("tuned", "default")) {
      bad <- c(bad, .lnk_review_count(duck, .lnk_review_segment_causes(),
                                      side(s, sp), paste(sp, s)))
    }
    bad <- c(bad, .lnk_review_count(
      duck, .lnk_review_config_causes(),
      sprintf("%s t FULL JOIN %s d %s", side("tuned", sp), side("default", sp),
              sprintf(on, "d")), sp))
    held <- DBI::dbGetQuery(duck, sprintf(
      "SELECT DISTINCT watershed_group_code AS w FROM %s", side("tuned", sp)))$w
    said <- .lnk_review_groups(keys$groups[keys$species_code == sp][1])
    if (!setequal(held, said)) {
      bad <- c(bad, sprintf("%s: its parts hold %s, its key names %s", sp,
                            paste(sort(held, method = "radix"), collapse = ", "),
                            paste(said, collapse = ", ")))
    }
  }
  bad <- c(bad, .lnk_review_count(duck, .lnk_review_position_causes(), "
    (SELECT count(DISTINCT (upstream_route_measure, linear_feature_id,
                            watershed_group_code, stream_order, edge_type)) AS n,
            max(length_metre) - min(length_metre) AS spread
       FROM seg WHERE side = 'tuned'
      GROUP BY blue_line_key, downstream_route_measure)", "the tuned config"))
  for (i in which(keys$grades %in% c("graded", "withheld"))) {
    bad <- c(bad, .lnk_review_count(
      duck, .lnk_review_join_causes(),
      sprintf("%s t FULL JOIN (SELECT * FROM grade WHERE species_code = %s AND stage = %s) g %s",
              side("tuned", keys$species_code[i]), q(keys$species_code[i]),
              q(keys$stage[i]), sprintf(on, "g")),
      paste(keys$species_code[i], keys$stage[i])))
  }
  .lnk_review_refuse(bad)
}

#' Cut each distinct segment's line from the Freshwater Atlas.
#'
#' The segments go to a temporary table; nothing else is written to the
#' database. A line is refused where the atlas here is not the one the build
#' read: no single line, a feature on another stream, or a cut over 1 mm off
#' the segment's length.
#' @param seg Data frame: `i`, `blue_line_key`, `linear_feature_id`,
#'   `downstream_route_measure`, `upstream_route_measure`, `length_metre`.
#' @param fwa The atlas's stream network table.
#' @return A data frame: `i`, `xmin`, `ymin`, `xmax`, `ymax`, `wkb` (a list of
#'   raw vectors).
#' @noRd
.lnk_review_lines <- function(conn, seg,
                              fwa = "whse_basemapping.fwa_stream_networks_sp") {
  tmp <- "zz_lnk_review_seg"
  DBI::dbWriteTable(conn, tmp, seg, temporary = TRUE)
  on.exit(DBI::dbExecute(conn, sprintf("DROP TABLE pg_temp.%s", tmp)),
          add = TRUE)
  x <- DBI::dbGetQuery(conn, sprintf(
    "SELECT i, line_status, atlas_line IS DISTINCT FROM blue_line_key AS other,
            ST_SRID(geom) AS srid,
            abs(ST_Length(geom) - length_metre) AS off,
            ST_XMin(geom) AS xmin, ST_YMin(geom) AS ymin,
            ST_XMax(geom) AS xmax, ST_YMax(geom) AS ymax,
            ST_AsBinary(geom, 'NDR') AS wkb
       FROM (%s) q ORDER BY i",
    .lnk_segment_lines_sql(paste0("pg_temp.", tmp), paste(
      "s.i, s.blue_line_key, s.length_metre,",
      "f.blue_line_key AS atlas_line"), fwa)))
  .lnk_segment_lines_refuse(x$line_status, "segments")
  bad <- character(0)
  if (!identical(as.integer(x$i), as.integer(seg$i))) {
    bad <- c(bad, sprintf("the atlas gave %d lines for %d segments", nrow(x),
                          nrow(seg)))
  }
  if (any(x$other)) {
    bad <- c(bad, sprintf("%d segment(s) whose atlas feature is on another stream",
                          sum(x$other)))
  }
  off <- is.na(x$off) | x$off > 0.001
  if (any(off)) {
    bad <- c(bad, sprintf("%d line(s) over 1 mm off their segment's length_metre",
                          sum(off)))
  }
  if (!all(x$srid %in% 3005L)) {
    bad <- c(bad, "the atlas here is not in EPSG:3005")
  }
  .lnk_review_refuse(bad)
  out <- .lnk_df_plain(x[, c("i", "xmin", "ymin", "xmax", "ymax")])
  # a plain list of raw vectors, without RPostgres' class
  out$wkb <- unclass(x$wkb)
  attributes(out$wkb) <- NULL
  out
}

#' The database's PostGIS version, for the receipt.
#' @noRd
.lnk_review_postgis <- function(conn) {
  DBI::dbGetQuery(conn, "SELECT postgis_lib_version() AS v")$v
}

# ---- the file ----------------------------------------------------------------

#' The GeoParquet 1.1 `geo` metadata, as JSON.
#'
#' The CRS goes in as the shipped text, and the box at 17 digits, so neither is
#' rounded on the way.
#' @param box `xmin`, `ymin`, `xmax`, `ymax` over the file.
#' @noRd
.lnk_review_geo <- function(ct, box, crs_path = .lnk_review_crs_path()) {
  crs <- paste(readLines(crs_path, warn = FALSE, encoding = "UTF-8"),
               collapse = "\n")
  side <- c("xmin", "ymin", "xmax", "ymax")
  sprintf(paste0(
    '{"version":"1.1.0","primary_column":"geometry","columns":{"geometry":{',
    '"encoding":"WKB","geometry_types":["%s"],"crs":%s,"bbox":[%s],',
    '"covering":{"bbox":{%s}}}}}'),
    ct$geometry_type, crs, paste(sprintf("%.17g", box[side]), collapse = ","),
    paste(sprintf('"%s":["bbox","%s"]', side, side), collapse = ","))
}

#' Each contract column as SQL over the joined tables.
#' @noRd
.lnk_review_exprs <- function(ct) {
  flag <- function(side) {
    sprintf("CASE k.stage %s END", paste(sprintf(
      "WHEN '%s' THEN %s.%s", names(ct$stages), side, unlist(ct$stages)),
      collapse = " "))
  }
  from_seg <- c("blue_line_key", "downstream_route_measure",
                "upstream_route_measure", "watershed_group_code",
                "linear_feature_id", "stream_order", "edge_type",
                "length_metre", "accessible", "access")
  from_key <- c("species_code", "stage", "rule_id", "status", "drawn",
                "rule_published", "rule_drawn", "difference", "grades")
  from_grade <- c("stream_branch", "grade", "grade_class", "no_grade")
  c(stats::setNames(paste0("t.", from_seg), from_seg),
    stats::setNames(paste0("k.", from_key), from_key),
    stats::setNames(paste0("g.", from_grade), from_grade),
    habitat_tuned = flag("t"), habitat_default = flag("d"),
    bbox = "struct_pack(xmin := l.xmin, ymin := l.ymin, xmax := l.xmax, ymax := l.ymax)",
    geometry = "l.wkb")
}

#' Write the GeoParquet: one row per segment and key, in the contract's order.
#'
#' `seg`, `grade`, `key` and `line` are in `duck`, checked. One thread, so the
#' same inputs give the same bytes; to a temporary name, then renamed.
#' @noRd
.lnk_review_write <- function(duck, path, ct) {
  cols <- names(.lnk_review_cols(ct))
  ex <- .lnk_review_exprs(ct)
  if (!setequal(cols, names(ex))) {
    stop("the review contract names columns this link does not write, or ",
         "leaves one out: ", paste(c(setdiff(cols, names(ex)),
                                     setdiff(names(ex), cols)),
                                   collapse = ", "), call. = FALSE)
  }
  box <- unlist(DBI::dbGetQuery(duck, "
    SELECT min(xmin) AS xmin, min(ymin) AS ymin, max(xmax) AS xmax,
           max(ymax) AS ymax FROM line"))
  tmp <- paste0(path, ".tmp")
  on.exit(unlink(tmp), add = TRUE)
  DBI::dbExecute(duck, sprintf(
    "COPY (
       SELECT %s
         FROM seg t
         JOIN key k ON k.species_code = t.species
         JOIN seg d ON d.side = 'default' AND d.species = t.species
                   AND d.blue_line_key = t.blue_line_key
                   AND d.downstream_route_measure = t.downstream_route_measure
         JOIN line l ON l.blue_line_key = t.blue_line_key
                    AND l.downstream_route_measure = t.downstream_route_measure
         LEFT JOIN grade g ON g.species_code = k.species_code
                          AND g.stage = k.stage
                          AND g.blue_line_key = t.blue_line_key
                          AND g.downstream_route_measure = t.downstream_route_measure
        WHERE t.side = 'tuned'
        ORDER BY %s
     ) TO %s (FORMAT parquet, COMPRESSION zstd, KV_METADATA {geo: %s})",
    paste(sprintf("%s AS %s", ex[cols], cols), collapse = ",\n              "),
    paste(unlist(ct$order_by), collapse = ", "),
    DBI::dbQuoteString(duck, tmp),
    DBI::dbQuoteString(duck, .lnk_review_geo(ct, box))))
  if (!file.rename(tmp, path)) {
    stop("could not move ", path, " into place", call. = FALSE)
  }
  invisible(path)
}

#' Read the written file back and hold it to the contract and the inputs.
#' @param rows,graded The rows, and the rows with a grade row, it must hold.
#' @return Named numbers for the receipt: `rows`, `segments`, and per key its
#'   rows and the km each config draws.
#' @noRd
.lnk_review_read_back <- function(duck, path, ct, rows, graded) {
  # the line as its bytes: duckdb otherwise reads a GeoParquet column as its
  # own geometry type, which hides the stored one
  DBI::dbExecute(duck, "SET enable_geoparquet_conversion = false")
  src <- sprintf("read_parquet(%s)", DBI::dbQuoteString(duck, path))
  cols <- .lnk_review_cols(ct)
  d <- DBI::dbGetQuery(duck, sprintf("DESCRIBE SELECT * FROM %s", src))
  bad <- character(0)
  if (!identical(d$column_name, names(cols)) ||
      !identical(d$column_type, unname(.lnk_review_types[cols]))) {
    bad <- c(bad, "its columns are not the contract's")
  }
  n <- DBI::dbGetQuery(duck, sprintf(
    "SELECT count(*) AS n, count(*) FILTER (WHERE geometry IS NULL) AS no_line,
            count(*) FILTER (WHERE grade IS NOT NULL OR no_grade IS NOT NULL)
              AS graded,
            count(DISTINCT (blue_line_key, downstream_route_measure)) AS seg
       FROM %s", src))
  if (n$n != rows) {
    bad <- c(bad, sprintf("it holds %.0f rows, not %.0f", n$n, rows))
  }
  if (n$graded != graded) {
    bad <- c(bad, sprintf("%.0f rows carry a grade row, not %.0f", n$graded,
                          graded))
  }
  if (n$no_line > 0) bad <- c(bad, sprintf("%.0f rows have no line", n$no_line))
  geo <- DBI::dbGetQuery(duck, sprintf(
    "SELECT decode(value) AS v FROM parquet_kv_metadata(%s)
      WHERE decode(key) = 'geo'", DBI::dbQuoteString(duck, path)))$v
  g <- if (length(geo) == 1L && jsonlite::validate(geo))
    jsonlite::fromJSON(geo)$columns$geometry
  if (!identical(paste(g$crs$id$authority, g$crs$id$code, sep = ":"),
                 ct$crs)) {
    bad <- c(bad, paste("its geo metadata does not name a line in", ct$crs))
  }
  if (length(bad) > 0L) {
    stop("the written ", basename(path), " is not what was asked for: ",
         paste(bad, collapse = "; "), call. = FALSE)
  }
  k <- DBI::dbGetQuery(duck, sprintf(
    "SELECT species_code || '_' || stage AS key, count(*)::DOUBLE AS n,
            coalesce(sum(length_metre) FILTER (WHERE habitat_tuned), 0) / 1000
              AS tuned,
            coalesce(sum(length_metre) FILTER (WHERE habitat_default), 0) / 1000
              AS dflt
       FROM %s GROUP BY ALL ORDER BY key", src))
  as.list(c(rows = n$n, segments = n$seg,
            stats::setNames(k$n, paste0("rows_", k$key)),
            stats::setNames(k$tuned, paste0("km_tuned_", k$key)),
            stats::setNames(k$dflt, paste0("km_default_", k$key))))
}

#' Write the habitat review set
#'
#' Writes one GeoParquet of the habitat two configs draw for a few watershed
#' groups, with the grade the knowledge repository gave each segment and what
#' each species' rule is, so a map can show them together. One row per
#' segment, species and stage (rearing or spawning), whether or not the rule
#' draws it, with the segment's line cut from its Freshwater Atlas feature.
#' The columns are the contract `inst/extdata/review_segment_v1.yaml`.
#'
#' Three files land in `dir`: `segments.parquet`, `keys.parquet` (the grades'
#' key table, its bytes unchanged, which also holds the status of a species
#' the build models in none of the groups) and `receipt.json`, which names the
#' other two by SHA-256 and what they were made from.
#'
#' The groups and the species and stages come from the grades: the groups they
#' were made for, and each row of their key table whose species the build
#' models there. A species the build models with no key has no rows.
#'
#' It stops, naming each cause, rather than write a set whose parts disagree:
#' grades made from another build than the export holds; a grade row with no
#' segment, or a segment with no grade row where its key has grades; a segment
#' under one config only, or at another position or access under the other; a
#' file that is not what its manifest says; and a database whose atlas gives a
#' segment no single line of its own length.
#'
#' @param conn A DBI connection to PostgreSQL holding the Freshwater Atlas
#'   stream network. It writes one temporary table and drops it.
#' @param catalog A catalog from [lnk_catalog()] holding both configs.
#' @param grades Path or URL (`https://` or `s3://`) of the grades'
#'   `manifest.json`.
#' @param dir Directory to write into, made if absent. A set already there is
#'   replaced; its receipt goes first, so a build that fails part way leaves
#'   none.
#' @param config The config the grades were made from. `default_tuned_review` is
#'   the review map's own: `default_tuned_parent` with the tuned rule for
#'   westslope cutthroat rearing drawn, which no other bundle adopts.
#' @param config_default The config to show beside it.
#' @param cache_dir Where downloaded files are kept (see [lnk_db_load()]).
#' @return Invisibly, a list: `dir`, `recipe_id` and `receipt_sha256` of the
#'   receipt, and `summary`, the row counts and the kilometres each config
#'   draws by species and stage.
#' @family export
#' @export
#' @examples
#' \dontrun{
#' conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
#'                     user = "postgres", password = "postgres")
#' set <- lnk_review_build(
#'   conn,
#'   catalog = lnk_catalog("s3://fresh-bc/habitat/fwa/v1/manifest.json"),
#'   grades = "s3://fresh-bc/habitat/review_grade/manifest.json",
#'   dir = "review_segment")
#'
#' # chinook rearing km, as each config draws it
#' set$summary[c("km_tuned_CH_rear", "km_default_CH_rear")]
#'
#' # needs a GDAL with the Parquet driver
#' ch <- sf::st_read("review_segment/segments.parquet", query = paste(
#'   "SELECT * FROM segments WHERE species_code = 'CH' AND stage = 'rear'"))
#' plot(ch["grade"])
#' }
lnk_review_build <- function(conn, catalog, grades, dir,
                             config = "default_tuned_review",
                             config_default = "default",
                             cache_dir = tools::R_user_dir("link", "cache")) {
  text1 <- function(x) {
    is.character(x) && length(x) == 1L && !is.na(x) && nzchar(x)
  }
  stopifnot(inherits(conn, "DBIConnection"), is.data.frame(catalog),
            nrow(catalog) > 0L, text1(grades), text1(dir), text1(config),
            text1(config_default), config != config_default)
  if (!requireNamespace("duckdb", quietly = TRUE)) {
    stop("lnk_review_build() needs the duckdb package", call. = FALSE)
  }
  # asked here, not by the Imports floor, as the export does
  if (utils::packageVersion("crate") < "0.26.0") {
    stop("lnk_review_build() writes its receipt with crate 0.26.0 or later; ",
         "this is ", as.character(utils::packageVersion("crate")),
         call. = FALSE)
  }
  # read before anything is written, which a `dir` in the checkout would dirty
  code <- .lnk_pkg_git_state("link")
  if (is.na(code$dirty) || !grepl("^[0-9a-f]{40}$", code$sha)) {
    stop("could not read link's commit and whether its tree is clean, which ",
         "the receipt records", call. = FALSE)
  }
  ct <- .lnk_review_contract()
  .lnk_review_receipt_free(dir, "review_segment")

  duck <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(duck, shutdown = TRUE), add = TRUE)
  # one thread, so rows land and sums add in one order
  DBI::dbExecute(duck, "SET threads = 1")

  gr <- .lnk_review_grades(duck, grades, cache_dir)
  groups <- sort(unique(as.character(unlist(gr$provenance$groups))),
                 method = "radix")
  if (length(groups) == 0L) {
    .lnk_review_refuse("the grades' manifest names no groups")
  }
  tuned <- .lnk_review_builds(catalog, config, groups)
  dflt <- .lnk_review_builds(catalog, config_default, groups)
  .lnk_review_refuse(c(.lnk_review_check_build(gr, tuned),
                       .lnk_review_check_keys(gr, catalog, config, groups, ct)))
  keys <- gr$keys[lengths(lapply(gr$keys$groups, .lnk_review_groups)) > 0L, ,
                  drop = FALSE]
  if (nrow(keys) == 0L) .lnk_review_refuse("no key names a group")
  .lnk_review_load_grades(duck, gr)
  parts <- .lnk_review_load_segments(
    duck, catalog, c(tuned = config, default = config_default),
    unique(keys$species_code), groups, cache_dir)
  .lnk_review_check_rows(duck, keys)

  seg <- DBI::dbGetQuery(duck, "
    SELECT (row_number() OVER (ORDER BY blue_line_key,
                                        downstream_route_measure))::INTEGER AS i,
           blue_line_key, downstream_route_measure,
           any_value(linear_feature_id) AS linear_feature_id,
           any_value(upstream_route_measure) AS upstream_route_measure,
           any_value(length_metre) AS length_metre
      FROM seg WHERE side = 'tuned'
     GROUP BY blue_line_key, downstream_route_measure ORDER BY i")
  line <- .lnk_review_lines(conn, seg)
  line$blue_line_key <- seg$blue_line_key
  line$downstream_route_measure <- seg$downstream_route_measure
  duckdb::duckdb_register(duck, "line", line)
  duckdb::duckdb_register(duck, "key", keys)

  n <- DBI::dbGetQuery(duck, "
    SELECT (SELECT count(*) FROM seg t JOIN key k ON k.species_code = t.species
             WHERE t.side = 'tuned') AS rows,
           (SELECT count(*) FROM grade) AS graded")
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  out <- file.path(dir, unlist(ct$files))
  names(out) <- names(ct$files)
  receipt <- file.path(dir, "receipt.json")
  if (file.exists(receipt) && !file.remove(receipt)) {
    stop("could not remove the old ", receipt, call. = FALSE)
  }
  .lnk_review_write(duck, out[["segments"]], ct)
  summary <- .lnk_review_read_back(duck, out[["segments"]], ct, n$rows,
                                   n$graded)
  if (!file.copy(gr$keys_file, out[["keys"]], overwrite = TRUE) ||
      !identical(.lnk_sha256(out[["keys"]]), gr$keys_sha256)) {
    stop("could not copy the key table", call. = FALSE)
  }

  if (!identical(.lnk_pkg_git_state("link")$sha, code$sha)) {
    stop("link's checkout moved during the build; build it again",
         call. = FALSE)
  }
  setting <- function(b) {
    list(config = b$config, run_uid = I(b$run_uid),
         config_hash = I(b$config_hash), tokens = I(b$tokens),
         discharge_source = I(b$discharge_source),
         exported_by_link = b$exported_by)
  }
  km <- names(summary)[startsWith(names(summary), "km_")]
  sha <- crate::crt_receipt_write(
    dir,
    output = list(name = "review_segment"),
    recipe = list(
      code = list(link = list(
        commit = code$sha, dirty = code$dirty,
        version = as.character(utils::packageVersion("link")))),
      config = list(
        files = c("inst/extdata/review_segment_v1.yaml" =
                    .lnk_review_contract_path(),
                  "inst/extdata/epsg_3005.projjson" = .lnk_review_crs_path()),
        settings = list(groups = I(groups), keys = I(keys$rule_id),
                        tuned = setting(tuned), default = setting(dflt))),
      inputs = list(
        review_grade = list(recipe_id = gr$recipe_id),
        habitat_tuned = list(version_id = paste(parts$tuned, collapse = ";")),
        habitat_default = list(version_id = paste(parts$default,
                                                  collapse = ";")),
        fwa_stream_networks_sp = list(none = paste(
          "the database's Freshwater Atlas has no version; each line is held",
          "to its segment's length")))),
    result = list(
      parts = unname(unlist(ct$files)), summary = summary,
      tolerance = list(summary = stats::setNames(
        as.list(rep(1e-6, length(km))), km))),
    context = list(toolchain = list(
      duckdb = as.character(utils::packageVersion("duckdb")),
      PostGIS = .lnk_review_postgis(conn))),
    lockfile = NULL, publish = TRUE)
  invisible(list(dir = dir,
                 recipe_id = crate::crt_receipt_read(dir)$recipe$recipe_id,
                 receipt_sha256 = sha, summary = summary))
}

# ---- publishing --------------------------------------------------------------

#' Refuse a directory whose receipt is another output's.
#'
#' The review set and its tiles both write `receipt.json`, so one built over
#' the other would take away the receipt that says what the first files are.
#' @param where The directory as the caller names it, for the message.
#' @noRd
.lnk_review_receipt_free <- function(dir, name, where = dir) {
  if (!file.exists(file.path(dir, "receipt.json"))) return(invisible(NULL))
  held <- crate::crt_receipt_read(dir)$output$name
  if (!identical(held, name)) {
    stop(where, " holds the receipt of another output (", held,
         "), which this would replace; give another place", call. = FALSE)
  }
  invisible(NULL)
}

#' What a publish sends, for the review set.
#' @return A list: `name`, the receipt's `output$name`; `label`, whose receipt
#'   it is in a message; and `types`, each file's content type, named by file.
#' @noRd
.lnk_review_output <- function(ct = .lnk_review_contract()) {
  f <- unlist(ct$files, use.names = FALSE)
  list(name = "review_segment", label = "a review set's",
       types = stats::setNames(rep("application/vnd.apache.parquet",
                                   length(f)), f))
}

#' Check a built directory against its own receipt before it is sent.
#' @param output What is sent, as `.lnk_review_output()` gives it.
#' @return Each file's sha256, a list named by file; stops when the directory is
#'   not what its receipt says, or link's tree was not clean.
#' @noRd
.lnk_review_publish_check <- function(dir, output = .lnk_review_output()) {
  r <- crate::crt_receipt_read(dir)
  parts <- r$result$parts
  if (!identical(r$output$name, output$name) ||
      !setequal(names(parts), names(output$types))) {
    stop(dir, " does not hold ", output$label, " receipt", call. = FALSE)
  }
  bad <- names(parts)[!vapply(names(parts), function(f) {
    p <- file.path(dir, f)
    file.exists(p) && identical(.lnk_sha256(p), parts[[f]]$sha256)
  }, logical(1))]
  if (length(bad) > 0L) {
    stop("the directory no longer matches its receipt: ",
         paste(bad, collapse = ", "), call. = FALSE)
  }
  if (!isFALSE(r$recipe$code$link$dirty)) {
    stop(dir, " was built from a link tree with uncommitted changes; build ",
         "it again from a clean checkout", call. = FALSE)
  }
  lapply(parts, function(p) p$sha256)
}

#' The HTTP status an unsigned request for an object gets.
#' @noRd
.lnk_review_unsigned_status <- function(bucket, key) {
  httr::status_code(httr::HEAD(sprintf("https://%s.s3.amazonaws.com/%s",
                                       bucket, key)))
}

#' Upload a built review set, or its tiles, replacing the one there.
#'
#' The receipt's files go in one pool of puts and the receipt in a second, so
#' a failed put leaves the receipt unsent: `.lnk_publish_run()` makes every
#' call it is given before it stops. Until the receipt is replaced, the old one
#' names other bytes than the files beside it, which a reader sees. Then all
#' are read back by SHA-256, and an unsigned request for each must be
#' refused with a 403.
#' @param target `s3://<bucket>/<prefix>`.
#' @param say Called with a line of progress.
#' @param output What is sent, as `.lnk_review_output()` gives it.
#' @return Invisibly, the objects' version ids, named by file.
#' @noRd
.lnk_review_publish <- function(dir, target, jobs = 2L, say = message,
                                output = .lnk_review_output()) {
  if (!grepl("^s3://[a-z0-9.-]+/.*[^/]$", target)) {
    stop("the target must be s3://<bucket>/<prefix>, with no / at its end",
         call. = FALSE)
  }
  at <- .lnk_s3_split(target)
  files <- names(.lnk_review_publish_check(dir, output))
  v <- .lnk_publish_run(list(list(
    label = "get-bucket-versioning",
    args = c("s3api", "get-bucket-versioning", "--bucket", at$bucket,
             "--query", "Status", "--output", "text"))))[[1]]$out
  if (!identical(trimws(utils::tail(v, 1L)), "Enabled")) {
    stop("bucket ", at$bucket, " does not keep versions, so a build that ",
         "replaces this one could not be undone", call. = FALSE)
  }
  key <- function(f) paste(at$key, f, sep = "/")
  if (key("receipt.json") %in%
        names(.lnk_publish_list(at$bucket, key("receipt.json")))) {
    live <- tempfile("review_live")
    on.exit(unlink(live, recursive = TRUE), add = TRUE)
    .lnk_fetch_file(paste(target, "receipt.json", sep = "/"),
                    file.path(live, "receipt.json"))
    .lnk_review_receipt_free(live, output$name, target)
  }
  put <- function(f, type) {
    p <- file.path(dir, f)
    # each build overwrites these keys, so none may be cached
    .lnk_publish_put_call(at$bucket, key(f), p, type,
                          unname(tools::md5sum(p)),
                          c("--cache-control", "no-cache"))
  }
  res <- .lnk_publish_run(lapply(files, function(f) put(f, output$types[[f]])),
                          jobs)
  say("put ", paste(files, collapse = " and "))
  res <- c(res, .lnk_publish_run(list(put("receipt.json",
                                          "application/json"))))
  say("put receipt.json")
  files <- c(files, "receipt.json")
  ver <- stats::setNames(vapply(res, .lnk_publish_put_version, character(1)),
                         files)

  back <- tempfile("review_back")
  on.exit(unlink(back, recursive = TRUE), add = TRUE)
  for (f in files) {
    .lnk_fetch_file(paste(target, f, sep = "/"), file.path(back, f))
    if (!identical(.lnk_sha256(file.path(back, f)),
                   .lnk_sha256(file.path(dir, f)))) {
      stop(f, " read back from ", target, " is not the file sent",
           call. = FALSE)
    }
  }
  say("read back ", length(files), " files, each as sent")
  st <- vapply(files, function(f) {
    as.integer(.lnk_review_unsigned_status(at$bucket, key(f)))
  }, integer(1))
  if (!all(st %in% 403L)) {
    stop("an unsigned request was not refused with a 403: ",
         paste(files, st, collapse = ", "), ". These files are private; if ",
         "one answered 200 it can be read by anyone now", call. = FALSE)
  }
  say("an unsigned request for each is refused (403)")
  invisible(ver)
}
# nolint end: indentation_linter
