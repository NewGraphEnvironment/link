# nolint start: indentation_linter
# The habitat review set as map tiles (link#694): one PMTiles file with a
# feature per segment and columns per species and stage, and the key table as
# JSON beside it. Made from a published or local review set alone, no database.

#' The review tiles' contract.
#' @noRd
.lnk_review_tiles_contract_path <- function() {
  system.file("extdata", "review_tiles_v1.yaml", package = "link",
              mustWork = TRUE)
}

#' Read and check the review tiles' contract.
#' @noRd
.lnk_review_tiles_contract <- function(path = .lnk_review_tiles_contract_path()) {
  y <- .lnk_yaml_read(path)
  need <- c("version", "files", "layer", "segment_cols", "species_cols",
            "key_cols", "grade_digits", "keys_json", "limits", "bands",
            "minzoom", "maxzoom")
  miss <- setdiff(need, names(y))
  if (length(miss) > 0L) {
    stop("review tiles contract ", path, " lacks ",
         paste(miss, collapse = ", "), call. = FALSE)
  }
  bad <- setdiff(unlist(y[c("segment_cols", "species_cols", "key_cols")]),
                 names(.lnk_review_cols()))
  if (length(bad) > 0L) {
    stop("review tiles contract names columns the review set does not hold: ",
         paste(bad, collapse = ", "), call. = FALSE)
  }
  .lnk_validate_identifier(y$layer, "tiles layer")
  .lnk_tiles_bands_check(y)
  y
}

#' The key table's columns the tiles read, as duckdb types them.
#' @noRd
.lnk_review_tiles_keys <- c(
  rule_id = "VARCHAR", species_code = "VARCHAR", stage = "VARCHAR",
  status = "VARCHAR", drawn = "VARCHAR", rule_published = "VARCHAR",
  rule_drawn = "VARCHAR", difference = "VARCHAR", grades = "VARCHAR",
  reference = "DOUBLE", groups = "VARCHAR")

#' Stop with every problem found in a review set, if any.
#' @noRd
.lnk_review_tiles_refuse <- function(bad) {
  if (length(bad) == 0L) return(invisible(NULL))
  stop("no tiles from this review set: ", paste(bad, collapse = "; "),
       call. = FALSE)
}

# ---- the review set ----------------------------------------------------------

#' The receipt of a review set, from its directory or address.
#' @param set A directory, or an `s3://` or `https://` address.
#' @return A list: `base`, `recipe_id`, `settings` (the recipe's) and `parts`,
#'   a list named by file of `bytes` and `sha256`.
#' @noRd
.lnk_review_tiles_receipt <- function(set, ct = .lnk_review_contract()) {
  base <- sub("/+$", "", set)
  dir <- tempfile("review_receipt")
  on.exit(unlink(dir, recursive = TRUE), add = TRUE)
  .lnk_fetch_file(paste0(base, "/receipt.json"), file.path(dir, "receipt.json"))
  r <- crate::crt_receipt_read(dir)
  if (!identical(r$output$name, "review_segment") ||
      !setequal(names(r$result$parts), unlist(ct$files))) {
    stop(set, " does not hold a review set's receipt", call. = FALSE)
  }
  id <- r$recipe$recipe_id
  sha <- vapply(r$result$parts, function(p) p$sha256 %||% "", character(1))
  if (!all(grepl("^[0-9a-f]{64}$", c(id %||% "", sha)))) {
    stop("the receipt in ", set, " lacks a recipe_id or a file's sha256",
         call. = FALSE)
  }
  list(base = base, recipe_id = id, settings = r$recipe$config$settings,
       parts = r$result$parts)
}

#' A review set's two files, checked, as views `seg` and `keys` in duckdb.
#' @return `.lnk_review_tiles_receipt()`'s list, with `keys`, the key table's
#'   columns the tiles read, in species, stage and rule order.
#' @noRd
.lnk_review_tiles_set <- function(duck, set, cache_dir,
                                  ct = .lnk_review_contract()) {
  r <- .lnk_review_tiles_receipt(set, ct)
  # the line as its bytes: duckdb otherwise reads a GeoParquet column as its
  # own geometry type
  DBI::dbExecute(duck, "SET enable_geoparquet_conversion = false")
  want <- list(segments = .lnk_review_types[.lnk_review_cols(ct)],
               keys = .lnk_review_tiles_keys)
  names(want$segments) <- names(.lnk_review_cols(ct))
  bad <- character(0)
  for (n in names(want)) {
    f <- ct$files[[n]]
    p <- r$parts[[f]]
    local <- .lnk_review_fetch(
      list(path = f, href = paste0(r$base, "/", f),
           bytes = as.numeric(p$bytes), sha256 = p$sha256),
      cache_dir, "review_segment", "the review set's receipt")
    DBI::dbExecute(duck, sprintf(
      "CREATE VIEW %s AS SELECT * FROM read_parquet(%s, hive_partitioning = false)",
      c(segments = "seg", keys = "keys")[[n]], DBI::dbQuoteString(duck, local)))
    d <- DBI::dbGetQuery(duck, sprintf(
      "DESCRIBE SELECT * FROM %s", c(segments = "seg", keys = "keys")[[n]]))
    got <- stats::setNames(d$column_type, d$column_name)[names(want[[n]])]
    lost <- names(want[[n]])[is.na(got) | got != want[[n]]]
    if (length(lost) > 0L) {
      bad <- c(bad, sprintf("%s lacks %s, or holds another type", f,
                            paste(lost, collapse = ", ")))
    }
  }
  .lnk_review_tiles_refuse(bad)
  r$keys <- DBI::dbGetQuery(duck, sprintf(
    "SELECT %s FROM keys ORDER BY species_code, stage, rule_id",
    paste(names(.lnk_review_tiles_keys), collapse = ", ")))
  r
}

#' The keys with columns in the tiles: those that name a group.
#' @noRd
.lnk_review_tiles_drawn <- function(keys) {
  keys[lengths(lapply(keys$groups, .lnk_review_groups)) > 0L, , drop = FALSE]
}

#' What goes before a key's column names: `bt_rear_`.
#' @noRd
.lnk_review_tiles_prefix <- function(keys) {
  tolower(paste0(keys$species_code, "_", keys$stage, "_"))
}

# ---- the features ------------------------------------------------------------

#' What stops one segment, over its rows.
#'
#' Each is a count of segments, from one row per segment of `rows`, `n_seg`
#' (its distinct segment columns), `n_line`, `n_key` (its distinct species and
#' stages), `n_access` and `n_species`.
#' @noRd
.lnk_review_tiles_causes <- function() {
  list(
    repeated = .lnk_review_cause("n_key <> rows",
      "segment(s) with two rows for one species and stage"),
    segment = .lnk_review_cause("n_seg > 1",
      "segment(s) whose rows disagree on a segment column"),
    line = .lnk_review_cause("n_line > 1",
      "segment(s) whose rows hold different lines"),
    access = .lnk_review_cause("n_access <> n_species",
      "segment(s) with more than one access for a species"))
}

#' Hold the set's rows to what one feature per segment needs.
#' @noRd
.lnk_review_tiles_check <- function(duck, keys, ct) {
  bad <- .lnk_review_count(duck, .lnk_review_tiles_causes(), sprintf("
    (SELECT count(*) AS rows, count(DISTINCT row(%s)) AS n_seg,
            count(DISTINCT row(geometry)) AS n_line,
            count(DISTINCT row(species_code, stage)) AS n_key,
            count(DISTINCT row(species_code, %s)) AS n_access,
            count(DISTINCT row(species_code)) AS n_species
       FROM seg GROUP BY blue_line_key, downstream_route_measure)",
    paste(unlist(ct$segment_cols), collapse = ", "),
    paste(unlist(ct$species_cols), collapse = ", ")), "segments.parquet")
  types <- .lnk_review_cols()
  used <- unlist(ct[c("segment_cols", "species_cols", "key_cols")],
                 use.names = FALSE)
  text <- used[types[used] == "string"]
  bad <- c(bad, .lnk_review_count(duck, list(
    blank = .lnk_review_cause(
      "blue_line_key IS NULL OR downstream_route_measure IS NULL OR geometry IS NULL",
      "row(s) with no segment key or no line"),
    # written into JSON as they are
    text = .lnk_review_cause(paste(sprintf(
      "coalesce(regexp_matches(%s, '[\"\\\\[:cntrl:]]'), false)", text),
      collapse = " OR "), "row(s) whose text JSON would have to escape"),
    number = .lnk_review_cause(paste(sprintf(
      "coalesce(NOT isfinite(%s), false)", used[types[used] == "double"]),
      collapse = " OR "), "row(s) with a number JSON cannot hold")),
    "seg", "segments.parquet"))
  id <- function(x) paste(x$species_code, x$stage)
  held <- id(DBI::dbGetQuery(duck,
                             "SELECT DISTINCT species_code, stage FROM seg"))
  said <- id(.lnk_review_tiles_drawn(keys))
  # an unnamed key would have no words, and a repeated one two sets of them
  if (anyDuplicated(id(keys)) > 0L || !setequal(held, said)) {
    bad <- c(bad, sprintf(
      "its rows are for %s, its key table names groups for %s",
      paste(sort(held, method = "radix"), collapse = ", "),
      paste(sort(said, method = "radix"), collapse = ", ")))
  }
  .lnk_review_tiles_refuse(bad)
}

#' One column of a feature as SQL text: `"name":value`, NULL where blank.
#' @param col The review set's column.
#' @param name The feature's.
#' @noRd
.lnk_review_tiles_prop <- function(col, name, ct) {
  value <- switch(.lnk_review_cols()[[col]],
    # no driver between: duckdb's own text of a double reads back as the same
    # double, where jsonlite writes 15 digits
    double = if (col == "grade") {
      sprintf("round(grade, %d)::VARCHAR", as.integer(ct$grade_digits))
    } else {
      sprintf("%s::VARCHAR", col)
    },
    integer = sprintf("%s::VARCHAR", col),
    logical = sprintf("%s::INTEGER::VARCHAR", col),
    string = sprintf("'\"' || %s || '\"'", col),
    stop("no way to write ", col, call. = FALSE))
  sprintf("'\"%s\":' || %s", name, value)
}

#' One row per segment, in key order: `i`, `minzoom`, `props` and `wkb`.
#'
#' `props` is the inside of a GeoJSON properties object. Its text is made here
#' without duckdb's json extension, which the R package does not carry.
#' @noRd
.lnk_review_tiles_features_sql <- function(duck, keys, ct) {
  q <- function(x) as.character(DBI::dbQuoteString(duck, x))
  drawn <- .lnk_review_tiles_drawn(keys)
  seg <- vapply(unlist(ct$segment_cols), function(col) {
    sprintf("any_value(%s)", .lnk_review_tiles_prop(col, col, ct))
  }, character(1))
  # the rows were checked, so a max is the one value there is
  pick <- function(col, name, where) {
    sprintf("max(%s) FILTER (WHERE %s)",
            .lnk_review_tiles_prop(col, name, ct), where)
  }
  sp <- unique(drawn$species_code)
  by_species <- unlist(lapply(sp, function(s) {
    vapply(unlist(ct$species_cols), function(col) {
      pick(col, paste0(tolower(s), "_", col), paste("species_code =", q(s)))
    }, character(1))
  }))
  pre <- .lnk_review_tiles_prefix(drawn)
  by_key <- unlist(lapply(seq_len(nrow(drawn)), function(i) {
    vapply(unlist(ct$key_cols), function(col) {
      pick(col, paste0(pre[i], col), sprintf(
        "species_code = %s AND stage = %s", q(drawn$species_code[i]),
        q(drawn$stage[i])))
    }, character(1))
  }))
  bands <- ct$bands
  minzoom <- sprintf("CASE %s ELSE %d END", paste(vapply(bands, function(b) {
    sprintf("WHEN any_value(stream_order) >= %d THEN %d",
            as.integer(b$order_min), as.integer(b$minzoom))
  }, character(1)), collapse = " "),
  as.integer(bands[[length(bands)]]$minzoom))
  sprintf("
    SELECT (row_number() OVER (ORDER BY blue_line_key,
                                        downstream_route_measure))::INTEGER AS i,
           %s AS minzoom, any_value(geometry) AS wkb,
           concat_ws(',', %s) AS props
      FROM seg GROUP BY blue_line_key, downstream_route_measure",
    minzoom, paste(c(seg, by_species, by_key),
                   collapse = ",\n                     "))
}

#' Each line's GeoJSON coordinates, in WGS84 at 7 decimals.
#' @param wkb A list of raw vectors, LineStrings in `crs`.
#' @noRd
.lnk_review_tiles_coords <- function(wkb, crs) {
  attributes(wkb) <- NULL
  g <- sf::st_as_sfc(structure(wkb, class = "WKB"), crs = crs)
  if (!all(sf::st_geometry_type(g) == "LINESTRING")) {
    .lnk_review_tiles_refuse("segments.parquet holds a geometry that is not one line")
  }
  # OGC:CRS84 is longitude first whatever sf's axis setting
  xy <- sf::st_coordinates(sf::st_transform(g, "OGC:CRS84"))
  pt <- sprintf("[%.7f,%.7f]", xy[, 1], xy[, 2])
  out <- vapply(split(pt, factor(xy[, "L1"], levels = seq_along(g))), paste,
                character(1), collapse = ",")
  unname(paste0("[", out, "]"))
}

#' Write one newline-delimited GeoJSON feature per segment.
#' @return The number written.
#' @noRd
.lnk_review_tiles_features <- function(duck, keys, path, ct, crs,
                                       chunk = 20000L) {
  .lnk_review_tiles_check(duck, keys, ct)
  DBI::dbExecute(duck, paste("CREATE TEMP TABLE feat AS",
                             .lnk_review_tiles_features_sql(duck, keys, ct)))
  n <- as.integer(DBI::dbGetQuery(duck, "SELECT count(*) AS n FROM feat")$n)
  if (n == 0L) .lnk_review_tiles_refuse("segments.parquet holds no rows")
  out <- file(path, open = "wb")
  on.exit(close(out), add = TRUE)
  for (from in seq(1L, n, by = chunk)) {
    x <- DBI::dbGetQuery(duck, sprintf(
      "SELECT * FROM feat WHERE i BETWEEN %d AND %d ORDER BY i", from,
      min(n, from + chunk - 1L)))
    writeLines(enc2utf8(paste0(
      '{"type":"Feature","tippecanoe":{"layer":"', ct$layer, '","minzoom":',
      x$minzoom, '},"properties":{', x$props,
      '},"geometry":{"type":"LineString","coordinates":',
      .lnk_review_tiles_coords(x$wkb, crs), "}}")), out, useBytes = TRUE)
  }
  n
}

# ---- the key table as JSON ---------------------------------------------------

#' What `keys.json` holds, as a list in the contract's order.
#' @param set From `.lnk_review_tiles_set()`.
#' @noRd
.lnk_review_tiles_words <- function(set, ct) {
  # one value, or NULL, which is written as null
  one <- function(x) if (length(x) != 1L || is.na(x)) NULL else x
  pre <- .lnk_review_tiles_prefix(set$keys)
  keys <- lapply(seq_len(nrow(set$keys)), function(i) {
    k <- lapply(as.list(set$keys[i, ]), one)
    k["groups"] <- list(I(.lnk_review_groups(set$keys$groups[i])))
    k["column_prefix"] <- list(if (length(k$groups) > 0L) pre[i])
    k
  })
  s <- set$settings
  top <- list(
    contract_version = as.integer(ct$version), layer = ct$layer,
    review_segment_recipe_id = set$recipe_id,
    config_tuned = s$tuned$config, config_default = s$default$config,
    groups = I(as.character(unlist(s$groups))),
    limits = I(trimws(unlist(ct$limits))), keys = keys)
  pick <- function(x, names) {
    if (!setequal(names(x), names)) {
      stop("the review tiles contract names other keys.json fields than link ",
           "writes: ", paste(names, collapse = ", "), call. = FALSE)
    }
    x[names]
  }
  if (is.null(top$config_tuned) || is.null(top$config_default) ||
      length(top$groups) == 0L) {
    .lnk_review_tiles_refuse("its receipt names no configs or no groups")
  }
  top$keys <- lapply(keys, pick, unlist(ct$keys_json$key))
  pick(top, unlist(ct$keys_json$top))
}

#' Write `keys.json`.
#' @noRd
.lnk_review_tiles_words_write <- function(set, path, ct) {
  # 17 digits: a number reads back as the one in the key table
  txt <- jsonlite::toJSON(.lnk_review_tiles_words(set, ct), auto_unbox = TRUE,
                          pretty = TRUE, digits = I(17), null = "null",
                          na = "null")
  con <- file(path, open = "wb")
  on.exit(close(con), add = TRUE)
  writeLines(enc2utf8(as.character(txt)), con, useBytes = TRUE)
  invisible(path)
}

# ---- the tiles ---------------------------------------------------------------

#' Run tippecanoe in its own directory, with relative names.
#' @noRd
.lnk_review_tiles_tile <- function(work, input, output, ct) {
  args <- .lnk_tippecanoe_args(NULL, input, output, ct,
                               name = "link habitat review")
  owd <- setwd(work)
  # system2() hands its arguments to the shell as they are: quote each
  rc <- tryCatch(system2("tippecanoe", shQuote(args)), finally = setwd(owd))
  if (!identical(as.integer(rc), 0L) || !file.exists(file.path(work, output))) {
    stop("tippecanoe failed (exit ", rc, ") on the review tiles",
         call. = FALSE)
  }
  invisible(file.path(work, output))
}

#' How many segments a PMTiles file holds at its top zoom.
#'
#' A line is cut at tile edges, so it is in the file more than once; segments
#' are told apart by their two key columns. Read as text in chunks: the whole
#' zoom is several hundred MB of JSON.
#' @noRd
.lnk_review_tiles_count <- function(path, zoom, chunk = 20000L) {
  con <- pipe(paste("tippecanoe-decode -c -Z", zoom, "-z", zoom,
                    shQuote(path)), open = "r")
  open <- TRUE
  on.exit(if (open) close(con), add = TRUE)
  field <- function(x, name) {
    m <- regexpr(sprintf('"%s": *[-+0-9.eE]+', name), x, perl = TRUE)
    out <- rep(NA_character_, length(x))
    out[m > 0L] <- sub("^.*: *", "", regmatches(x, m))
    out
  }
  seen <- character(0)
  repeat {
    x <- readLines(con, n = chunk, warn = FALSE)
    if (length(x) == 0L) break
    x <- x[grepl('"blue_line_key"', x, fixed = TRUE)]
    key <- paste(field(x, "blue_line_key"),
                 field(x, "downstream_route_measure"))
    seen <- unique(c(seen, key))
  }
  open <- FALSE
  rc <- close(con)
  if (!is.null(rc) && !identical(as.integer(rc), 0L)) {
    stop("tippecanoe-decode failed (status ", rc, ") on ", basename(path),
         call. = FALSE)
  }
  length(seen)
}

#' Hold the written tiles to the contract's top zoom and the segments written.
#'
#' tippecanoe can stop part way and leave a file that opens.
#' @noRd
.lnk_review_tiles_read_back <- function(path, n, ct) {
  h <- readBin(path, "raw", 127L)
  # PMTiles v3: a 7 byte magic, the version, and the top zoom at byte 101
  if (length(h) < 127L || !identical(rawToChar(h[1:7]), "PMTiles") ||
      as.integer(h[8]) != 3L) {
    stop(basename(path), " is not a PMTiles version 3 file", call. = FALSE)
  }
  top <- as.integer(h[102])
  if (top != as.integer(ct$maxzoom)) {
    stop(sprintf("%s stops at zoom %d, not %d", basename(path), top,
                 as.integer(ct$maxzoom)), call. = FALSE)
  }
  got <- .lnk_review_tiles_count(path, as.integer(ct$maxzoom))
  if (got != n) {
    stop(sprintf("%s holds %.0f segments at zoom %d, not the %.0f written",
                 basename(path), got, top, n), call. = FALSE)
  }
  invisible(got)
}

#' Build map tiles of the habitat review set
#'
#' Writes one PMTiles file a review map can draw from: each segment of a
#' habitat review set ([lnk_review_build()]) once, with a column per species
#' and stage for the habitat each config draws, the species' access and, where
#' the set has them, the segment's grade and its class or why it has none. What
#' each species' rule is, its status and how much of it is drawn go in `keys.json` beside the
#' tiles, with the limits a map says beside the grades. The layer, the columns
#' and the zoom a segment can first appear at are the contract
#' `inst/extdata/review_tiles_v1.yaml`.
#'
#' Three files land in `dir`: `review.pmtiles`, `keys.json` and
#' `receipt.json`, which names the other two by SHA-256 and the review set
#' they were made from by its recipe and its files' SHA-256. It reads no
#' database, so the same call makes the tiles again when the set is replaced.
#'
#' It stops, with a count of each cause, on a set whose rows do not make one
#' feature per segment: two rows for a species and stage, or rows of one
#' segment that disagree on its position, its line or a species' access. It
#' reads the written tiles back and stops when they end at a lower zoom, or
#' hold fewer segments, than were written.
#'
#' @param set The review set: a directory, or an `s3://` or `https://` address.
#' @param dir Directory to write into, made if absent. Tiles already there are
#'   replaced; their receipt goes first, so a build that fails part way leaves
#'   none.
#' @param cache_dir Where downloaded files are kept (see [lnk_db_load()]).
#' @return Invisibly, a list: `dir`, `recipe_id` and `receipt_sha256` of the
#'   receipt, and `summary`, the number of features and of segments per species
#'   and stage.
#' @family export
#' @export
#' @examples
#' \dontrun{
#' # needs tippecanoe 2.17 or later on the PATH
#' tiles <- lnk_review_tiles_build("s3://fresh-bc/habitat/review_segment",
#'                                 dir = "review_tiles")
#' tiles$summary$features
#'
#' # what a map says beside chinook rearing's lines
#' words <- jsonlite::fromJSON("review_tiles/keys.json")
#' words$keys[words$keys$rule_id == "CH_rear_v1", c("status", "difference")]
#' }
lnk_review_tiles_build <- function(set, dir,
                                   cache_dir = tools::R_user_dir("link",
                                                                 "cache")) {
  text1 <- function(x) {
    is.character(x) && length(x) == 1L && !is.na(x) && nzchar(x)
  }
  stopifnot(text1(set), text1(dir), text1(cache_dir))
  for (p in c("duckdb", "sf")) {
    if (!requireNamespace(p, quietly = TRUE)) {
      stop("lnk_review_tiles_build() needs the ", p, " package", call. = FALSE)
    }
  }
  if (utils::packageVersion("crate") < "0.26.0") {
    stop("lnk_review_tiles_build() reads and writes receipts with crate ",
         "0.26.0 or later; this is ",
         as.character(utils::packageVersion("crate")), call. = FALSE)
  }
  tip <- .lnk_tippecanoe_version()
  if (!nzchar(Sys.which("tippecanoe-decode"))) {
    stop("link needs tippecanoe-decode on the PATH, to read the tiles back",
         call. = FALSE)
  }
  # read before anything is written, which a `dir` in the checkout would dirty
  code <- .lnk_pkg_git_state("link")
  if (is.na(code$dirty) || !grepl("^[0-9a-f]{40}$", code$sha)) {
    stop("could not read link's commit and whether its tree is clean, which ",
         "the receipt records", call. = FALSE)
  }
  ct <- .lnk_review_tiles_contract()
  set_ct <- .lnk_review_contract()
  .lnk_review_receipt_free(dir, "review_tiles")

  duck <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(duck, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(duck, "SET threads = 1")
  src <- .lnk_review_tiles_set(duck, set, cache_dir, set_ct)

  work <- tempfile("lnk_review_tiles_")
  dir.create(work)
  on.exit(unlink(work, recursive = TRUE), add = TRUE)
  .lnk_review_tiles_words_write(src, file.path(work, ct$files$keys), ct)
  input <- "features.geojsonseq"
  n <- .lnk_review_tiles_features(duck, src$keys, file.path(work, input), ct,
                                  set_ct$crs)
  rows <- DBI::dbGetQuery(duck, "
    SELECT species_code || '_' || stage AS key, count(*)::DOUBLE AS n
      FROM seg GROUP BY ALL ORDER BY key")
  features_md5 <- unname(tools::md5sum(file.path(work, input)))

  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  receipt <- file.path(dir, "receipt.json")
  if (file.exists(receipt) && !file.remove(receipt)) {
    stop("could not remove the old ", receipt, call. = FALSE)
  }
  .lnk_review_tiles_tile(work, input, ct$files$tiles, ct)
  .lnk_review_tiles_read_back(file.path(work, ct$files$tiles), n, ct)
  files <- unlist(ct$files, use.names = FALSE)
  if (!all(file.copy(file.path(work, files), dir, overwrite = TRUE))) {
    stop("could not write the tiles into ", dir, call. = FALSE)
  }

  if (!identical(.lnk_pkg_git_state("link")$sha, code$sha)) {
    stop("link's checkout moved during the build; build the tiles again",
         call. = FALSE)
  }
  summary <- as.list(c(features = n, stats::setNames(
    rows$n, paste0("segments_", rows$key))))
  sha <- crate::crt_receipt_write(
    dir,
    output = list(name = "review_tiles"),
    recipe = list(
      code = list(link = list(
        commit = code$sha, dirty = code$dirty,
        version = as.character(utils::packageVersion("link")))),
      config = list(files = c("inst/extdata/review_tiles_v1.yaml" =
                                .lnk_review_tiles_contract_path())),
      inputs = list(review_segment = list(recipe_id = src$recipe_id))),
    result = list(parts = files, summary = summary),
    context = list(
      run = list(features_md5 = features_md5),
      toolchain = list(
        duckdb = as.character(utils::packageVersion("duckdb")),
        PROJ = unname(sf::sf_extSoftVersion()[["PROJ"]]),
        tippecanoe = tip),
      # the recipe names the set by its recipe; these are the bytes it was
      inputs = list(review_segment = lapply(src$parts, function(p) p$sha256))),
    lockfile = NULL, publish = TRUE)
  invisible(list(dir = dir,
                 recipe_id = crate::crt_receipt_read(dir)$recipe$recipe_id,
                 receipt_sha256 = sha, summary = summary))
}

# ---- publishing --------------------------------------------------------------

#' The review tiles as an output `.lnk_review_publish()` sends.
#' @noRd
.lnk_review_tiles_output <- function(ct = .lnk_review_tiles_contract()) {
  list(name = "review_tiles", label = "the review tiles'",
       types = stats::setNames(
         c("application/vnd.pmtiles", "application/json"),
         c(ct$files$tiles, ct$files$keys)))
}

#' Upload built review tiles, replacing the ones there.
#'
#' Refused, before any put, when the tiles were not made from the review set
#' that is published now: a map would draw another set than the one beside it.
#' The set's recipe is compared as well as its files, because `keys.json` names
#' it, and the same files can be published again under another.
#' @param set The published review set's `s3://` address. A local directory is
#'   refused: tiles of a set nobody published would pass against it.
#' @param target,jobs,say As `.lnk_review_publish()`.
#' @noRd
.lnk_review_tiles_publish <- function(dir, set, target, jobs = 2L,
                                      say = message) {
  out <- .lnk_review_tiles_output()
  if (!startsWith(set, "s3://")) {
    stop("the review set to publish beside must be an s3:// address, not ",
         set, call. = FALSE)
  }
  .lnk_review_publish_check(dir, out)
  r <- crate::crt_receipt_read(dir)
  now <- .lnk_review_tiles_receipt(set)
  made <- c(unlist(r$context$inputs$review_segment),
            recipe_id = r$recipe$inputs$review_segment$recipe_id)
  live <- c(vapply(now$parts, function(p) p$sha256, character(1)),
            recipe_id = now$recipe_id)
  if (!setequal(names(made), names(live)) ||
      !identical(made[names(live)], live)) {
    stop("these tiles were not made from the review set in ", set,
         ": it was replaced since they were built, or they were made from ",
         "another; build them again from it", call. = FALSE)
  }
  say("made from the review set in ", set)
  .lnk_review_publish(dir, target, jobs, say, out)
}
# nolint end: indentation_linter
