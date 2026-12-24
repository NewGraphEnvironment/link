# nolint start: indentation_linter
#' The tiles contract: link's, like the parts' column contract.
#' @noRd
.lnk_tiles_contract_path <- function() {
  system.file("extdata", "tiles_habitat_v2.yaml", package = "link",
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
  .lnk_tiles_bands_check(y)
  y
}

#' Refuse a tiles contract whose bands do not run from the highest stream
#' order down to order 1, each within its zooms.
#' @noRd
.lnk_tiles_bands_check <- function(y) {
  order_min <- vapply(y$bands, function(b) as.integer(b$order_min), integer(1))
  minzoom <- vapply(y$bands, function(b) as.integer(b$minzoom), integer(1))
  if (is.unsorted(rev(order_min), strictly = TRUE) ||
      is.unsorted(minzoom) || any(minzoom < y$minzoom) ||
      any(minzoom > y$maxzoom) || min(order_min) > 1L) {
    stop("tiles contract bands must run from the highest stream order down ",
         "to order 1, each within minzoom..maxzoom", call. = FALSE)
  }
  invisible(y)
}

#' Where a config's tiles sit, relative to the export's root.
#' @noRd
.lnk_tiles_key <- function(config, contract = .lnk_tiles_contract()) {
  .lnk_validate_identifier(config, "config")
  sprintf("tiles/v%d/config=%s.pmtiles", as.integer(contract$version), config)
}

#' Each tiles contract version's fingerprint, as released.
#'
#' The reference every judge compares against, held here rather than computed
#' from the running checkout: a checkout whose YAML, feature SQL or tippecanoe
#' arguments moved computes another fingerprint, and the builder refuses it.
#' A new contract version adds a row; a row never changes.
#' @noRd
.lnk_tiles_fingerprints <- c(`1` = "2df30b283b50cb8195b64802009a05fa",
                             `2` = "f450abd948fa81d24977e0f7e11e83c0")

#' The released fingerprint of a contract's version.
#' @noRd
.lnk_tiles_fingerprint_pinned <- function(ct = .lnk_tiles_contract()) {
  v <- as.character(as.integer(ct$version))
  if (!v %in% names(.lnk_tiles_fingerprints)) {
    stop("tiles contract version ", v, " has no released fingerprint in ",
         ".lnk_tiles_fingerprints", call. = FALSE)
  }
  .lnk_tiles_fingerprints[[v]]
}

#' What a tiles key's contents are defined by: the contract and the code.
#'
#' The md5 of the contract YAML's bytes, the feature SQL the builder
#' generates (for a fixed table, config and two species) and tippecanoe's
#' arguments. A change to any of them changes what a key holds, so it is a
#' new contract version: `.lnk_tiles_fingerprints` holds each version's
#' released value, and an entry records the one it was built under
#' (`contract_fingerprint`).
#' tippecanoe's version is recorded, not fingerprinted: it changes bytes, not
#' columns or bands.
#' @noRd
.lnk_tiles_fingerprint <- function(path = .lnk_tiles_contract_path()) {
  ct <- .lnk_tiles_contract(path)
  yaml <- readChar(path, file.size(path), useBytes = TRUE)
  sql <- .lnk_tiles_features_sql(DBI::ANSI(), "zz.t", "cfg", c("AA", "BB"),
                                 ct)
  args <- .lnk_tippecanoe_args("cfg", "in", "out", ct)
  digest::digest(paste(c(yaml, sql, args), collapse = "\n"), algo = "md5",
                 serialize = FALSE)
}

#' The contract version a tiles key names (`tiles/v<n>/...`), NA otherwise.
#' @noRd
.lnk_tiles_key_version <- function(key) {
  v <- sub("^tiles/v([0-9]+)/.*$", "\\1", key)
  suppressWarnings(as.integer(ifelse(v == key, NA, v)))
}

#' What to do about a tiles key that is missing: by its version and where.
#'
#' Only this link's contract version is built. `where = "export"`: the
#' manifest in a root lists the key and its file is missing or changed, so the
#' file comes back from the bucket (or a build, at this version). `where =
#' "publish"`: the local manifest no longer lists a live key, so an earlier
#' version's key is dropped only past `LNK_PUBLISH_REPLACE=1`, and a later
#' one, which a newer link built, is not this link's to drop at all (PUBLISH
#' refuses it even past REPLACE).
#' @noRd
.lnk_tiles_key_remedy <- function(config, key, where = c("publish", "export")) {
  where <- match.arg(where)
  now <- as.integer(.lnk_tiles_contract()$version)
  v <- .lnk_tiles_key_version(key)
  build <- sprintf("BUILD --configs naming '%s', with --tiles", config)
  if (identical(v, now)) {
    if (where == "export") {
      sprintf("build them again: %s; or start from an empty root", build)
    } else {
      sprintf("build them: %s", build)
    }
  } else if (where == "export" && !is.na(v) && v > now) {
    sprintf(paste("a later contract version's key, which this link (v%d)",
                  "does not build: restore the file from the bucket (aws s3",
                  "cp of its key), or build it with the newer link that made",
                  "it"), now)
  } else if (where == "export") {
    sprintf(paste("this link builds only v%d: restore the file from the",
                  "bucket (aws s3 cp of its key, at its version_id where the",
                  "entry has one), or name '%s' in the export, which drops",
                  "the key"), now, config)
  } else if (!is.na(v) && v > now) {
    paste("a later contract version's key, built by a newer link: publish",
          "from that link (not even LNK_PUBLISH_REPLACE=1 drops it here)")
  } else {
    sprintf(paste("an earlier contract version's key, which this link (v%d)",
                  "does not build: only LNK_PUBLISH_REPLACE=1 drops it, and",
                  "a map still reading it would lose it"), now)
  }
}

#' Whether a tiles key is a later contract version than this link's.
#' @noRd
.lnk_tiles_key_later <- function(key) {
  v <- .lnk_tiles_key_version(key)
  !is.na(v) & v > as.integer(.lnk_tiles_contract()$version)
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
#' Each feature is the segment's line (`.lnk_segment_lines_sql()`) in WGS84,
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

#' Refuse a config whose parts lack a barrier token on an accessible segment.
#'
#' [lnk_db_load()] fills a column the parts lack with NULL, so a tree exported
#' before `mapping_code_barrier` (link#630), or a build that wrote no mapping
#' codes, would tile without it and say nothing. Every accessible segment of a
#' build carries a token. Accessible is `access` 1 or 2; a part with no access
#' code at all cannot be judged, and is refused too.
#' @noRd
.lnk_tiles_barrier_check <- function(conn, table, config) {
  x <- DBI::dbGetQuery(conn, sprintf(
    "SELECT species,
            (count(*) FILTER (WHERE %s))::integer AS n_access,
            (count(*) FILTER (WHERE %s))::integer AS n_token
       FROM %s WHERE config = %s GROUP BY species",
    .lnk_sql_access_missing(), .lnk_sql_token_missing(),
    .lnk_quote_table(conn, table), DBI::dbQuoteLiteral(conn, config)))
  bad <- x[x$n_access > 0L | x$n_token > 0L, , drop = FALSE]
  if (nrow(bad) == 0L) return(invisible(NULL))
  bad <- bad[order(bad$species, method = "radix"), , drop = FALSE]
  stop("config '", config, "': rows with no access code, and accessible rows ",
       "with no mapping_code_barrier, which the tiles carry: ",
       paste(sprintf("%s %d and %d", bad$species, bad$n_access, bad$n_token),
             collapse = ", "),
       ". Export the config again from a build that wrote mapping codes",
       call. = FALSE)
}

#' Has a segment no access code? As SQL, for the tiles and the roll-up (#631).
#' @param alias The table alias with its dot, or "".
#' @noRd
.lnk_sql_access_missing <- function(alias = "") {
  sprintf("%saccess IS NULL", alias)
}

#' Is a segment accessible with no barrier token? As SQL (#630).
#' @noRd
.lnk_sql_token_missing <- function(alias = "") {
  sprintf("%saccess IN (1, 2) AND %smapping_code_barrier IS NULL", alias,
          alias)
}

#' tippecanoe's version, refusing where it is not installed.
#' @noRd
.lnk_tippecanoe_version <- function(bin = "tippecanoe") {
  if (!nzchar(Sys.which(bin))) {
    stop("lnk_tiles_build() needs tippecanoe (2.17 or later, which writes ",
         "PMTiles) on the PATH", call. = FALSE)
  }
  out <- suppressWarnings(system2(bin, "--version", stdout = TRUE,
                                  stderr = TRUE))
  v <- regmatches(out, regexpr("v[0-9]+\\.[0-9]+\\.[0-9]+", out))
  if (length(v) != 1L) {
    stop("could not read tippecanoe's version from: ",
         paste(out, collapse = " "), call. = FALSE)
  }
  if (utils::compareVersion(sub("^v", "", v), "2.17.0") < 0) {
    stop("tippecanoe ", v, " cannot write PMTiles; 2.17 or later is needed",
         call. = FALSE)
  }
  v
}

#' tippecanoe's arguments for a config's tiles, with relative file names.
#'
#' tippecanoe writes its own command line into the file's metadata
#' (`generator_options`), so the names are relative to the directory it runs
#' in: an absolute path would put the builder's machine in a published file
#' and make the same input give different bytes. `name` is the file's
#' description (`-N`); the change tiles pass their own.
#' @noRd
.lnk_tippecanoe_args <- function(config, input, output,
                                 contract = .lnk_tiles_contract(),
                                 name = sprintf("link habitat, config %s",
                                                config)) {
  # warnings stay on (a tile it had to thin), the progress bar off
  c("-o", output, "--force", "--read-parallel", "--no-progress-indicator",
    "-n", contract$layer, "-N", name,
    "-l", contract$layer,
    "-Z", as.integer(contract$minzoom), "-z", as.integer(contract$maxzoom),
    unlist(contract$tippecanoe), input)
}

#' Build a config's habitat tiles from a published export
#'
#' Writes one PMTiles file for one config of a habitat export: each segment's
#' line, cut from its Freshwater Atlas feature, with its segment columns and,
#' per species, `<species>_access`, `_mapping_code_barrier`, `_spawning`,
#' `_rearing`, `_lake_rearing` and `_wetland_rearing`. The columns, the layer
#' and the zoom a segment first appears at (by stream order) are link's tiles
#' contract, `inst/extdata/tiles_habitat_v2.yaml`. The file lands at
#' `<root>/tiles/v2/config=<config>.pmtiles`, the key a map reads; a change
#' to the contract moves to a new version's key. link no longer builds version
#' 1, which held no barrier token; publishing a root whose live manifest lists
#' a version 1 file needs `LNK_PUBLISH_REPLACE=1` and deletes that file, so
#' move its readers to the new key first.
#'
#' `_mapping_code_barrier` is the second token of the species' mapping code:
#' one word on the crossings and dams below an accessible segment, as the
#' bundle's `parameters_mapping_code_rules.csv` writes it (link's shipped
#' rules: `NONE`, `MODELLED`, `ASSESSED`, `DAM` or `REMEDIATED`), absent where
#' access is 0.
#'
#' The tiles are built from the parts the catalog lists for the config, which
#' [lnk_db_load()] checks by md5 into a scratch table this function creates
#' and drops; the tiles entry names those parts' md5s, so a reader can tell
#' whether the tiles were built from the parts the manifest lists. The lines
#' come from this database's FWA, which the entry does not compare: its
#' `features_md5` (the md5 of every feature handed to tippecanoe) tells two
#' builds from the same input apart from others. The database must hold
#' the Freshwater Atlas stream network
#' (`whse_basemapping.fwa_stream_networks_sp`). Features are written by
#' tippecanoe (2.17 or later, on the PATH).
#'
#' It refuses a segment whose FWA feature this database lacks, or whose cut
#' is not one line, and a segment whose segment columns differ between
#' species, rather than write tiles that leave segments out. It refuses parts
#' with no barrier token on an accessible segment (a tree exported before the
#' column, or a build that wrote no mapping codes), rather than write tiles that
#' silently lack it.
#'
#' @param conn A DBI connection to PostgreSQL with the FWA stream network.
#' @param catalog A catalog from [lnk_catalog()].
#' @param config The config to tile.
#' @param root The export's root directory; the file is written under it.
#' @param table The scratch table the parts are loaded into, `schema.table`.
#'   It must not exist; it is dropped when the build ends.
#' @param cache_dir Where downloaded parts are kept (see [lnk_db_load()]).
#' @param link_state `NULL`, or a list of `sha` and `dirty`: link's checkout
#'   as read by a caller before it wrote anything (the publish driver passes
#'   the state it read before its export, whose root can sit in the
#'   checkout). Otherwise read when the build starts.
#' @return The tiles entry, a list: `config`, `key`, `bytes`, `md5`,
#'   `features`, `species`, `sources` (each part's `key` and `md5`) and
#'   `build` (link's version, sha and dirty flag, tippecanoe's version and
#'   arguments, the contract's version and fingerprint, `features_md5`).
#' @family export
#' @export
#' @examples
#' \dontrun{
#' conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
#'                     user = "postgres", password = "postgres")
#' cat <- lnk_catalog("s3://fresh-bc/habitat/fwa/v1/manifest.json")
#' entry <- lnk_tiles_build(conn, cat, "default", root = "habitat_v1")
#' entry$key
#' #> "tiles/v2/config=default.pmtiles"
#' }
lnk_tiles_build <- function(conn, catalog, config, root, table = NULL,
                            cache_dir = tools::R_user_dir("link", "cache"),
                            link_state = NULL) {
  stopifnot(inherits(conn, "DBIConnection"), is.data.frame(catalog),
            is.character(config), length(config) == 1L,
            is.character(root), length(root) == 1L, nzchar(root))
  contract_path <- .lnk_tiles_contract_path()
  ct <- .lnk_tiles_contract(contract_path)
  tip <- .lnk_tippecanoe_version()
  # what the build runs under, read before it starts and checked at the end:
  # a province build takes about 30 minutes, and a checkout that moves in
  # between would leave the entry vouching for code that did not build it
  fingerprint <- .lnk_tiles_fingerprint(contract_path)
  if (!identical(fingerprint, .lnk_tiles_fingerprint_pinned(ct))) {
    stop("this link's tiles contract v", ct$version, " (its YAML, feature SQL ",
         "or tippecanoe arguments) is not the one released as v",
         ct$version, ": a change to what a key holds is a new contract version",
         call. = FALSE)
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
  key <- .lnk_tiles_key(config, ct)
  if (is.null(table)) {
    table <- sprintf("zz_lnk_tiles.seg_%s_%d", tolower(config), Sys.getpid())
  }
  .lnk_validate_identifier(table, "table")
  if (.lnk_table_exists(conn, table)) {
    stop(table, " exists: lnk_tiles_build() loads into a table of its own ",
         "and drops it after", call. = FALSE)
  }
  on.exit(DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s",
                                       .lnk_quote_table(conn, table))),
          add = TRUE)
  src <- .lnk_tiles_source_load(conn, catalog, config, table, cache_dir)
  species <- sort(unique(src$species), method = "radix")
  .lnk_tiles_barrier_check(conn, table, config)

  work <- tempfile("lnk_tiles_")
  dir.create(work)
  on.exit(unlink(work, recursive = TRUE), add = TRUE)
  input <- "features.geojsonseq"
  output <- basename(key)
  n <- .lnk_tiles_features_write(
    conn, .lnk_tiles_features_sql(conn, table, config, species, ct),
    file.path(work, input))
  features_md5 <- unname(tools::md5sum(file.path(work, input)))
  args <- .lnk_tippecanoe_args(config, input, output, ct)
  owd <- setwd(work)
  # system2() hands its arguments to the shell as they are: quote each
  rc <- tryCatch(system2("tippecanoe", shQuote(args)), finally = setwd(owd))
  if (!identical(as.integer(rc), 0L) ||
      !file.exists(file.path(work, output))) {
    stop("tippecanoe failed (exit ", rc, ") on config ", config,
         call. = FALSE)
  }
  if (!identical(.lnk_tiles_fingerprint(contract_path), fingerprint) ||
      !identical(.lnk_pkg_git_sha("link"), link_sha)) {
    stop("link's checkout or its tiles contract changed during the build of ",
         config, "'s tiles; build them again", call. = FALSE)
  }
  dest <- file.path(root, key)
  dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
  if (!file.copy(file.path(work, output), dest, overwrite = TRUE)) {
    stop("could not write ", dest, call. = FALSE)
  }
  list(
    config = config, key = key,
    bytes = as.numeric(file.size(dest)),
    md5 = unname(tools::md5sum(dest)),
    features = n,
    species = I(species),
    sources = lapply(seq_len(nrow(src)), function(i) {
      list(key = src$key[i], md5 = src$md5[i])
    }),
    build = list(
      link_version = as.character(utils::packageVersion("link")),
      link_sha = link_sha,
      link_dirty = link_dirty,
      tippecanoe = tip,
      tippecanoe_args = I(args),
      contract_version = as.integer(ct$version),
      contract_fingerprint = fingerprint,
      features_md5 = features_md5
    )
  )
}

#' Tiles whose sources are not their config's parts in this manifest.
#'
#' A tiles entry names the md5s of the parts it was built from; it belongs in
#' a manifest only beside exactly those parts, or a map would draw another
#' build than the parquet holds.
#' @param m A manifest as a list.
#' @return Character, one line per stale tiles entry.
#' @noRd
.lnk_manifest_tiles_stale <- function(m) {
  out <- character(0)
  for (e in m$tiles) {
    parts <- Filter(function(p) identical(p$config, e$config), m$parts)
    # by key and md5: a key names the species its part is read as
    have <- sort(vapply(parts, function(p) paste(p$key, p$md5), character(1)),
                 method = "radix")
    built <- sort(vapply(e$sources, function(s) paste(s$key, s$md5),
                         character(1)), method = "radix")
    if (!identical(have, built)) {
      out <- c(out, sprintf(
        "config '%s': %s was built from other parts than the manifest lists",
        e$config, e$key))
    }
  }
  out
}

#' Live tiles keys a new manifest would drop, for the configs given.
#'
#' By key, not by config: tiles at `tiles/v2/` do not stand in for a map
#' still reading `tiles/v1/`.
#' @noRd
.lnk_manifest_tiles_lost <- function(old, new, configs) {
  keys <- function(m) {
    k <- vapply(m$tiles, function(e) paste(e$config, e$key, sep = "\r"),
                character(1))
    k[vapply(m$tiles, function(e) e$config %in% configs, logical(1))]
  }
  lost <- setdiff(keys(old), keys(new))
  if (length(lost) == 0L) return(character(0))
  cf <- sub("\r.*$", "", lost)
  key <- sub("^.*\r", "", lost)
  # BUILD --tiles makes only this contract version's key
  out <- sprintf("config '%s' drops its tiles %s (%s)", cf, key,
                 mapply(.lnk_tiles_key_remedy, cf, key,
                        MoreArgs = list(where = "publish"),
                        USE.NAMES = FALSE))
  # a later version's key: PUBLISH refuses it even past REPLACE
  attr(out, "later") <- .lnk_tiles_key_later(key)
  out
}

#' Live tiles keys a new manifest would fill under another contract.
#'
#' A key a map reads keeps one meaning: tiles at the same key built under
#' another contract fingerprint change what it holds (a contract change is a
#' new version's key).
#' @noRd
.lnk_manifest_tiles_redefined <- function(old, new) {
  fp <- function(m) {
    stats::setNames(
      vapply(m$tiles, function(e) {
        as.character(e$build$contract_fingerprint %||% NA)
      }, character(1)),
      vapply(m$tiles, function(e) as.character(e$key), character(1)))
  }
  o <- fp(old)
  n <- fp(new)
  both <- intersect(names(o), names(n))
  bad <- both[!mapply(identical, o[both], n[both])]
  if (length(bad) == 0L) return(character(0))
  sprintf(paste("%s would be filled under another tiles contract than the",
                "published one: a contract change is a new version's key"),
          bad)
}

#' Tiles at this contract version's key built under another contract.
#'
#' A tiles entry at `tiles/v<n>/` must have been built under version n's
#' released fingerprint (`.lnk_tiles_fingerprints`); one built under an earlier copy of it
#' (another column, band or argument) would be served at the same key with
#' other contents. Entries at another version's key are left alone.
#' @noRd
.lnk_manifest_tiles_contract_stale <- function(tiles,
                                               path = .lnk_tiles_contract_path()) {
  ct <- .lnk_tiles_contract(path)
  now <- .lnk_tiles_fingerprint_pinned(ct)
  pre <- sprintf("tiles/v%d/", as.integer(ct$version))
  out <- character(0)
  for (e in tiles) {
    if (!startsWith(as.character(e$key), pre)) next
    if (!identical(as.character(e$build$contract_fingerprint %||% NA), now)) {
      out <- c(out, sprintf(paste(
        "config '%s': %s was built under another tiles contract (export",
        "config '%s' again with BUILD --tiles)"), e$config, e$key, e$config))
    }
  }
  out
}

#' Put configs' tiles entries into a built root's manifest.
#'
#' Replaces the entries for the configs given and keeps the others. Each
#' entry's file must be on disk with its md5, and its sources must be its
#' config's parts as the manifest lists them now; the manifest is rewritten
#' atomically.
#' @noRd
.lnk_manifest_tiles_set <- function(root, entries) {
  path <- file.path(root, "manifest.json")
  m <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  for (e in entries) {
    f <- file.path(root, e$key)
    if (!file.exists(f) || !identical(unname(tools::md5sum(f)), e$md5)) {
      stop(e$key, " is missing or not the file its entry describes",
           call. = FALSE)
    }
  }
  cfs <- vapply(entries, function(e) e$config, character(1))
  keep <- Filter(function(e) !e$config %in% cfs, m$tiles)
  # through JSON, so the entries read as the kept ones do
  new <- jsonlite::fromJSON(jsonlite::toJSON(entries, auto_unbox = TRUE,
                                             digits = NA, null = "null",
                                             na = "null"),
                            simplifyVector = FALSE)
  m$tiles <- c(keep, new)
  m$tiles <- m$tiles[order(vapply(m$tiles, function(e) e$key, character(1)),
                           method = "radix")]
  stale <- .lnk_manifest_tiles_stale(m)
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
