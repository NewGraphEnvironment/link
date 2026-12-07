# nolint start: indentation_linter
#' The change tiles contract (link#593).
#' @noRd
.lnk_tiles_diff_contract_path <- function() {
  system.file("extdata", "tiles_habitat_diff_v1.yaml", package = "link",
              mustWork = TRUE)
}

#' Read and check the change tiles contract.
#' @noRd
.lnk_tiles_diff_contract <- function(path = .lnk_tiles_diff_contract_path()) {
  y <- .lnk_yaml_read(path)
  need <- c("version", "layer", "segment_cols", "compare_cols", "same_cols",
            "bands", "minzoom", "maxzoom")
  miss <- setdiff(need, names(y))
  if (length(miss) > 0L) {
    stop("change tiles contract ", path, " lacks ", paste(miss, collapse = ", "),
         call. = FALSE)
  }
  cols <- .lnk_export_cols()
  named <- c(unlist(y$segment_cols), unlist(y$compare_cols),
             unlist(y$same_cols))
  bad <- setdiff(named, names(cols))
  if (length(bad) > 0L) {
    stop("change tiles contract names columns the export does not hold: ",
         paste(bad, collapse = ", "), call. = FALSE)
  }
  not_flag <- unlist(y$compare_cols)[
    !vapply(unlist(y$compare_cols),
            function(x) identical(unname(cols[[x]]), "logical"), logical(1))]
  if (length(not_flag) > 0L) {
    stop("change tiles compare only flags; not flags: ",
         paste(not_flag, collapse = ", "), call. = FALSE)
  }
  .lnk_validate_identifier(y$layer, "tiles layer")
  .lnk_tiles_bands_check(y)
  y
}

#' Where the change tiles of `to` against `from` sit, relative to the root.
#' @noRd
.lnk_tiles_diff_key <- function(from, to,
                                contract = .lnk_tiles_diff_contract()) {
  .lnk_validate_identifier(from, "config")
  .lnk_validate_identifier(to, "config")
  if (identical(from, to)) {
    stop("change tiles compare two configs; both are '", from, "'",
         call. = FALSE)
  }
  sprintf("tiles/diff/v%d/%s~%s.pmtiles", as.integer(contract$version), to,
          from)
}

#' Each change tiles contract version's fingerprint, as released.
#'
#' As `.lnk_tiles_fingerprints`: the reference a build is held to, not the
#' running checkout's value. A new contract version adds a row.
#' @noRd
.lnk_tiles_diff_fingerprints <- c(`1` = "a4127d4cdfda6cc263644ae2e9c470ec")

#' The released fingerprint of a change contract's version.
#' @noRd
.lnk_tiles_diff_fingerprint_pinned <- function(ct = .lnk_tiles_diff_contract()) {
  v <- as.character(as.integer(ct$version))
  if (!v %in% names(.lnk_tiles_diff_fingerprints)) {
    stop("change tiles contract version ", v, " has no released fingerprint ",
         "in .lnk_tiles_diff_fingerprints", call. = FALSE)
  }
  .lnk_tiles_diff_fingerprints[[v]]
}

#' What a change tiles key's contents are defined by: contract and code.
#'
#' The md5 of the contract YAML's bytes, the join, check and feature SQL the
#' builder generates for a fixed table, pair and two species, tippecanoe's
#' arguments, and the check counts the builder refuses on
#' (`.lnk_tiles_diff_refusals`): what a key promises is that none of them
#' was above zero.
#' @noRd
.lnk_tiles_diff_fingerprint <- function(path = .lnk_tiles_diff_contract_path()) {
  ct <- .lnk_tiles_diff_contract(path)
  yaml <- readChar(path, file.size(path), useBytes = TRUE)
  conn <- DBI::ANSI()
  sql <- c(.lnk_tiles_diff_check_sql(conn, "zz.t", "aa", "bb", c("AA", "BB"),
                                     ct),
           .lnk_tiles_diff_features_sql(conn, "zz.t", "aa", "bb",
                                        c("AA", "BB"), ct))
  args <- .lnk_tiles_diff_args("aa", "bb", "in", "out", ct)
  causes <- paste(names(.lnk_tiles_diff_refusals), .lnk_tiles_diff_refusals)
  digest::digest(paste(c(yaml, sql, args, causes), collapse = "\n"),
                 algo = "md5", serialize = FALSE)
}

#' tippecanoe's arguments for change tiles, with relative file names.
#' @noRd
.lnk_tiles_diff_args <- function(from, to, input, output,
                                 contract = .lnk_tiles_diff_contract()) {
  .lnk_tippecanoe_args(paste0(to, "~", from), input, output, contract,
                       name = sprintf("link habitat change, %s against %s",
                                      to, from))
}

#' The columns a change feature carries for each species.
#' @noRd
.lnk_tiles_diff_species_cols <- function(species,
                                         contract = .lnk_tiles_diff_contract()) {
  as.vector(t(outer(tolower(species), unlist(contract$compare_cols),
                    paste, sep = "_")))
}

#' Both configs' segments joined, with each compared cell's change: as SQL.
#'
#' Each config is pivoted to one row per segment (`.lnk_tiles_pivot_sql()`)
#' and the two are joined on the segment key. Per species and compared flag
#' the cell is `to - from` (1 gained, -1 lost, 0 the same) where both
#' configs hold it, NULL where neither does. `side`, `seg_differ`,
#' `n_one_sided` and `n_same_differ` say what a caller must refuse.
#' @noRd
.lnk_tiles_diff_join_sql <- function(conn, table, from, to, species,
                                     contract = .lnk_tiles_diff_contract()) {
  key <- c("blue_line_key", "downstream_route_measure")
  pct <- list(segment_cols = contract$segment_cols,
              species_cols = c(unlist(contract$same_cols),
                               unlist(contract$compare_cols)))
  a <- .lnk_tiles_pivot_sql(conn, table, from, species, pct)
  b <- .lnk_tiles_pivot_sql(conn, table, to, species, pct)
  seg <- union(setdiff(unlist(contract$segment_cols), key), "linear_feature_id")
  sp <- tolower(species)
  cmp <- unlist(contract$compare_cols)
  same <- unlist(contract$same_cols)
  cells <- as.vector(outer(sp, cmp, paste, sep = "_"))
  same_cells <- as.vector(outer(sp, same, paste, sep = "_"))
  sel_key <- sprintf("COALESCE(a.%s, b.%s) AS %s", key, key, key)
  sel_seg <- sprintf("COALESCE(a.%s, b.%s) AS %s", seg, seg, seg)
  side <- paste("CASE WHEN a.blue_line_key IS NULL THEN 'to_only'",
                "WHEN b.blue_line_key IS NULL THEN 'from_only'",
                "ELSE 'both' END AS side")
  seg_differ <- sprintf("(%s) AS seg_differ",
                        paste(sprintf("a.%s IS DISTINCT FROM b.%s", seg, seg),
                              collapse = " OR "))
  n_var <- "GREATEST(a.n_variants, b.n_variants) AS n_variants"
  sel_cell <- sprintf(paste("CASE WHEN a.%s IS NOT NULL AND b.%s IS NOT NULL",
                            "THEN b.%s - a.%s END AS %s"),
                      cells, cells, cells, cells, cells)
  one <- sprintf("((a.%s IS NULL) <> (b.%s IS NULL))::int",
                 c(cells, same_cells), c(cells, same_cells))
  diff_same <- sprintf(paste("(a.%s IS NOT NULL AND b.%s IS NOT NULL AND",
                             "a.%s <> b.%s)::int"),
                       same_cells, same_cells, same_cells, same_cells)
  # a species both configs model (its first compared flag held on both
  # sides) with a same column NULL on both: nothing to compare, so refused
  first <- sprintf("%s_%s", rep(sp, times = length(same)), cmp[1])
  absent <- sprintf(paste("(a.%s IS NOT NULL AND b.%s IS NOT NULL AND",
                          "a.%s IS NULL AND b.%s IS NULL)::int"),
                    first, first, same_cells, same_cells)
  gained <- sprintf("COALESCE((a.%s = 0 AND b.%s = 1)::int, 0)", cells, cells)
  lost <- sprintf("COALESCE((a.%s = 1 AND b.%s = 0)::int, 0)", cells, cells)
  sprintf(
"(SELECT %s
   FROM %s a
   FULL JOIN %s b
     ON a.blue_line_key = b.blue_line_key
    AND a.downstream_route_measure = b.downstream_route_measure)",
    paste(c(sel_key, sel_seg, side, seg_differ, n_var, sel_cell,
            sprintf("(%s) AS n_one_sided", paste(one, collapse = " + ")),
            sprintf("(%s) AS n_same_absent", paste(absent, collapse = " + ")),
            sprintf("(%s) AS n_same_differ", paste(diff_same, collapse = " + ")),
            sprintf("(%s) AS n_gained", paste(gained, collapse = " + ")),
            sprintf("(%s) AS n_lost", paste(lost, collapse = " + "))),
          collapse = ",\n        "),
    a, b)
}

#' What the join holds that a caller must refuse, and how much changed: SQL.
#' @noRd
.lnk_tiles_diff_check_sql <- function(conn, table, from, to, species,
                                      contract = .lnk_tiles_diff_contract()) {
  sprintf(
"SELECT count(*) AS segments,
       count(*) FILTER (WHERE j.side = 'from_only') AS from_only,
       count(*) FILTER (WHERE j.side = 'to_only') AS to_only,
       count(*) FILTER (WHERE j.side = 'both' AND j.seg_differ) AS seg_differ,
       count(*) FILTER (WHERE j.n_one_sided > 0) AS one_sided,
       count(*) FILTER (WHERE j.n_same_absent > 0) AS same_absent,
       count(*) FILTER (WHERE j.n_same_differ > 0) AS same_differ,
       count(*) FILTER (WHERE j.n_variants > 1) AS variants,
       count(*) FILTER (WHERE j.n_gained + j.n_lost > 0) AS changed
  FROM %s j",
    .lnk_tiles_diff_join_sql(conn, table, from, to, species, contract))
}

#' The check counts a build refuses on, each with its reason.
#'
#' Named by the check SQL's column; `%1$s` is `from`, `%2$s` is `to`. Part of
#' the fingerprint, so dropping a cause is a new contract version.
#' @noRd
.lnk_tiles_diff_refusals <- c(
  from_only = "in '%1$s' and not in '%2$s'",
  to_only = "in '%2$s' and not in '%1$s'",
  seg_differ = "with other segment columns in the two configs",
  one_sided = "with a species modelled under one config only",
  same_absent = paste("with no access to compare for a species both model",
                      "(a tree exported before access, link#423)"),
  same_differ = "with access that differs between the configs",
  variants = "with segment columns that differ between species")

#' Refuse a check whose join is not two builds of one network.
#' @return The check row, invisibly, when nothing is refused.
#' @noRd
.lnk_tiles_diff_refuse <- function(chk, from, to) {
  # by literal substitution, not sprintf(): most causes name neither config
  why <- gsub("%2$s", to, gsub("%1$s", from, .lnk_tiles_diff_refusals,
                               fixed = TRUE), fixed = TRUE)
  names(why) <- names(.lnk_tiles_diff_refusals)
  miss <- setdiff(names(why), names(chk))
  if (length(miss) > 0L) {
    stop("the change tiles check lacks ", paste(miss, collapse = ", "),
         call. = FALSE)
  }
  n <- vapply(names(why), function(k) as.numeric(chk[[k]]), numeric(1))
  if (any(n > 0)) {
    stop("change tiles of '", to, "' against '", from, "' need the same ",
         "network under both: ",
         paste(sprintf("%s segments %s", format(n[n > 0], big.mark = ","),
                       why[n > 0]), collapse = "; "),
         call. = FALSE)
  }
  if (as.numeric(chk$segments) == 0) stop("no segments to tile", call. = FALSE)
  invisible(chk)
}

#' One newline-delimited GeoJSON feature per segment of the join: as SQL.
#'
#' As `.lnk_tiles_features_sql()`: the segment's line in WGS84, its segment
#' columns, each compared cell and `n_gained` / `n_lost` as properties (nulls
#' left out), and tippecanoe's layer and minzoom by stream order band.
#' @noRd
.lnk_tiles_diff_features_sql <- function(conn, table, from, to, species,
                                         contract = .lnk_tiles_diff_contract()) {
  props <- c(unlist(contract$segment_cols),
             .lnk_tiles_diff_species_cols(species, contract),
             "n_gained", "n_lost")
  bands <- contract$bands
  minzoom <- sprintf("CASE %s ELSE %d END",
    paste(vapply(bands, function(b) {
      sprintf("WHEN q.stream_order >= %d THEN %d", as.integer(b$order_min),
              as.integer(b$minzoom))
    }, character(1)), collapse = " "),
    as.integer(bands[[length(bands)]]$minzoom))
  lines <- .lnk_segment_lines_sql(
    .lnk_tiles_diff_join_sql(conn, table, from, to, species, contract))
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

#' Build habitat change tiles: one config against another
#'
#' Writes one PMTiles file showing, segment by segment, where the spawning
#' and rearing flags of config `to` differ from those of config `from`: per
#' species, `<species>_spawning` and `<species>_rearing` are 1 where `to`
#' gains the habitat, -1 where it loses it and 0 where the two agree, and
#' `n_gained` and `n_lost` count a segment's gains and losses, so a map draws
#' the change with one filter. Every segment is a feature, so the two configs
#' must hold the same segments (export them for the same groups). The columns, layer and zooms are link's change tiles
#' contract, `inst/extdata/tiles_habitat_diff_v1.yaml`; the file lands at
#' `<root>/tiles/diff/v1/<to>~<from>.pmtiles`.
#'
#' Both configs' parts are loaded from the catalog by [lnk_db_load()], which
#' checks each by md5, into one scratch table this function creates and
#' drops; the entry names those parts' md5s. The two configs must cut the
#' same segments and give them the same access: the builder refuses a segment
#' found under one config only, segment columns that differ, a species
#' modelled in a group under one config only, and access that differs, since
#' a change in a flag would then be a change in the network rather than in
#' the habitat rules. The database must hold the Freshwater Atlas stream
#' network; features are written by tippecanoe (2.17 or later).
#'
#' @param conn A DBI connection to PostgreSQL with the FWA stream network.
#' @param catalog A catalog from [lnk_catalog()] holding both configs.
#' @param from The config compared against.
#' @param to The config whose changes the tiles show.
#' @param root The export's root directory; the file is written under it.
#' @param table The scratch table the parts are loaded into, `schema.table`.
#'   It must not exist; it is dropped when the build ends.
#' @param cache_dir Where downloaded parts are kept (see [lnk_db_load()]).
#' @param link_state `NULL`, or a list of `sha` and `dirty`, as for
#'   [lnk_tiles_build()].
#' @return The change tiles entry, a list: `from`, `to`, `key`, `bytes`,
#'   `md5`, `features`, `segments_changed`, `species`, `sources` (each part's
#'   `key` and `md5`, both configs) and `build` (as [lnk_tiles_build()]'s).
#' @family export
#' @export
#' @examples
#' \dontrun{
#' conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
#'                     user = "postgres", password = "postgres")
#' cat <- lnk_catalog("habitat_v1/manifest.json")
#' entry <- lnk_tiles_diff_build(conn, cat, from = "default",
#'                               to = "default_tuned", root = "habitat_v1")
#' entry$key
#' #> "tiles/diff/v1/default_tuned~default.pmtiles"
#' }
lnk_tiles_diff_build <- function(conn, catalog, from, to, root, table = NULL,
                                 cache_dir = tools::R_user_dir("link", "cache"),
                                 link_state = NULL) {
  stopifnot(inherits(conn, "DBIConnection"), is.data.frame(catalog),
            is.character(from), length(from) == 1L,
            is.character(to), length(to) == 1L,
            is.character(root), length(root) == 1L, nzchar(root))
  contract_path <- .lnk_tiles_diff_contract_path()
  ct <- .lnk_tiles_diff_contract(contract_path)
  key <- .lnk_tiles_diff_key(from, to, ct)
  tip <- .lnk_tippecanoe_version()
  fingerprint <- .lnk_tiles_diff_fingerprint(contract_path)
  if (!identical(fingerprint, .lnk_tiles_diff_fingerprint_pinned(ct))) {
    stop("this link's change tiles contract v", ct$version, " (its YAML, SQL ",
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
  if (is.null(table)) {
    table <- sprintf("zz_lnk_tiles.diff_%d", Sys.getpid())
  }
  .lnk_validate_identifier(table, "table")
  if (.lnk_table_exists(conn, table)) {
    stop(table, " exists: lnk_tiles_diff_build() loads into a table of its ",
         "own and drops it after", call. = FALSE)
  }
  on.exit(DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s",
                                       .lnk_quote_table(conn, table))),
          add = TRUE)
  src <- rbind(.lnk_tiles_source_load(conn, catalog, from, table, cache_dir),
               .lnk_tiles_source_load(conn, catalog, to, table, cache_dir))
  src <- src[order(src$key, method = "radix"), , drop = FALSE]
  species <- sort(unique(src$species), method = "radix")
  chk <- DBI::dbGetQuery(conn, .lnk_tiles_diff_check_sql(conn, table, from, to,
                                                         species, ct))
  .lnk_tiles_diff_refuse(chk, from, to)

  work <- tempfile("lnk_tiles_diff_")
  dir.create(work)
  on.exit(unlink(work, recursive = TRUE), add = TRUE)
  input <- "features.geojsonseq"
  output <- basename(key)
  n <- .lnk_tiles_features_write(
    conn, .lnk_tiles_diff_features_sql(conn, table, from, to, species, ct),
    file.path(work, input))
  features_md5 <- unname(tools::md5sum(file.path(work, input)))
  args <- .lnk_tiles_diff_args(from, to, input, output, ct)
  owd <- setwd(work)
  rc <- tryCatch(system2("tippecanoe", shQuote(args)), finally = setwd(owd))
  if (!identical(as.integer(rc), 0L) ||
      !file.exists(file.path(work, output))) {
    stop("tippecanoe failed (exit ", rc, ") on ", key, call. = FALSE)
  }
  if (!identical(.lnk_tiles_diff_fingerprint(contract_path), fingerprint) ||
      !identical(.lnk_pkg_git_sha("link"), link_sha)) {
    stop("link's checkout or its change tiles contract changed during the ",
         "build of ", key, "; build it again", call. = FALSE)
  }
  dest <- file.path(root, key)
  dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
  if (!file.copy(file.path(work, output), dest, overwrite = TRUE)) {
    stop("could not write ", dest, call. = FALSE)
  }
  list(
    from = from, to = to, key = key,
    bytes = as.numeric(file.size(dest)),
    md5 = unname(tools::md5sum(dest)),
    features = n,
    segments_changed = as.numeric(chk$changed),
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

#' Change tiles whose sources are not their two configs' parts here.
#' @param m A manifest as a list.
#' @return Character, one line per stale entry.
#' @noRd
.lnk_manifest_tiles_diff_stale <- function(m) {
  out <- character(0)
  for (e in m$tiles_diff) {
    cfs <- c(e$from, e$to)
    parts <- Filter(function(p) p$config %in% cfs, m$parts)
    have <- sort(vapply(parts, function(p) paste(p$key, p$md5), character(1)),
                 method = "radix")
    built <- sort(vapply(e$sources, function(s) paste(s$key, s$md5),
                         character(1)), method = "radix")
    if (!identical(have, built)) {
      out <- c(out, sprintf(
        "change tiles %s were built from other parts of '%s' and '%s' than the manifest lists",
        e$key, e$to, e$from))
    }
  }
  out
}

#' Change tiles at this contract version's key built under another.
#' @noRd
.lnk_manifest_tiles_diff_contract_stale <- function(entries,
                                                    path = .lnk_tiles_diff_contract_path()) {
  ct <- .lnk_tiles_diff_contract(path)
  now <- .lnk_tiles_diff_fingerprint_pinned(ct)
  pre <- sprintf("tiles/diff/v%d/", as.integer(ct$version))
  out <- character(0)
  for (e in entries) {
    if (!startsWith(as.character(e$key), pre)) next
    if (!identical(as.character(e$build$contract_fingerprint %||% NA), now)) {
      out <- c(out, sprintf(paste(
        "%s was built under another change tiles contract (build it again",
        "with BUILD --tiles-diff=%s~%s)"), e$key, e$to, e$from))
    }
  }
  out
}

#' The contract version a change tiles key names, NA otherwise.
#' @noRd
.lnk_tiles_diff_key_version <- function(key) {
  v <- sub("^tiles/diff/v([0-9]+)/.*$", "\\1", key)
  suppressWarnings(as.integer(ifelse(v == key, NA, v)))
}

#' What to do about a dropped change tiles key, by its version.
#'
#' This link builds only its own contract version: an earlier version's key
#' goes only past `LNK_PUBLISH_REPLACE=1`, and a later one, which a newer
#' link built, is not this link's to drop at all.
#' @noRd
.lnk_tiles_diff_key_remedy <- function(key) {
  now <- as.integer(.lnk_tiles_diff_contract()$version)
  v <- .lnk_tiles_diff_key_version(key)
  pair <- sub("\\.pmtiles$", "", basename(key))
  if (identical(v, now)) {
    sprintf("build them: BUILD --tiles-diff=%s", pair)
  } else if (!is.na(v) && v > now) {
    paste("a later contract version's key, built by a newer link: publish",
          "from that link (not even LNK_PUBLISH_REPLACE=1 drops it here)")
  } else {
    sprintf(paste("an earlier contract version's key, which this link (v%d)",
                  "does not build: only LNK_PUBLISH_REPLACE=1 drops it"), now)
  }
}

#' Live change tiles keys a new manifest would drop, or fill differently.
#'
#' Keyed by key. A key the new manifest drops is lost (a map reading it would
#' find nothing); one it keeps under another contract fingerprint is
#' redefined. Both are refused at PUBLISH unless replaced on purpose, and a
#' dropped key of a later contract version even then (`attr(, "later")`).
#' @noRd
.lnk_manifest_tiles_diff_lost <- function(old, new) {
  keys <- function(m) vapply(m$tiles_diff, function(e) as.character(e$key),
                             character(1))
  fp <- function(m) {
    stats::setNames(vapply(m$tiles_diff, function(e) {
      as.character(e$build$contract_fingerprint %||% NA)
    }, character(1)), keys(m))
  }
  lost <- setdiff(keys(old), keys(new))
  o <- fp(old)
  n <- fp(new)
  both <- intersect(names(o), names(n))
  redef <- both[!mapply(identical, o[both], n[both])]
  out <- c(character(0), if (length(lost) > 0L) {
      sprintf("drops its change tiles %s (%s)", lost,
              vapply(lost, .lnk_tiles_diff_key_remedy, character(1),
                     USE.NAMES = FALSE))
    },
    if (length(redef) > 0L) {
      sprintf(paste("%s would be filled under another change tiles contract",
                    "than the published one"), redef)
    })
  v <- .lnk_tiles_diff_key_version(lost)
  now <- as.integer(.lnk_tiles_diff_contract()$version)
  attr(out, "later") <- c(!is.na(v) & v > now, rep(FALSE, length(redef)))
  out
}

#' Put change tiles entries into a built root's manifest.
#'
#' Replaces entries by key and keeps the others. Each entry's file must be on
#' disk with its md5, and its sources must be its two configs' parts as the
#' manifest lists them now; the manifest is rewritten atomically.
#' @noRd
.lnk_manifest_tiles_diff_set <- function(root, entries) {
  path <- file.path(root, "manifest.json")
  m <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  for (e in entries) {
    f <- file.path(root, e$key)
    if (!file.exists(f) || !identical(unname(tools::md5sum(f)), e$md5)) {
      stop(e$key, " is missing or not the file its entry describes",
           call. = FALSE)
    }
  }
  ks <- vapply(entries, function(e) e$key, character(1))
  if (anyDuplicated(ks)) {
    stop("change tiles entries name one key twice: ",
         paste(unique(ks[duplicated(ks)]), collapse = ", "), call. = FALSE)
  }
  keep <- Filter(function(e) !e$key %in% ks, m$tiles_diff)
  new <- jsonlite::fromJSON(jsonlite::toJSON(entries, auto_unbox = TRUE,
                                             digits = NA, null = "null",
                                             na = "null"),
                            simplifyVector = FALSE)
  m$tiles_diff <- c(keep, new)
  m$tiles_diff <- m$tiles_diff[order(vapply(m$tiles_diff, function(e) e$key,
                                            character(1)), method = "radix")]
  stale <- c(.lnk_manifest_tiles_diff_stale(m),
             .lnk_manifest_tiles_diff_contract_stale(m$tiles_diff))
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

#' The change tiles a re-export keeps: those naming no config it exports.
#'
#' Each must still be on disk with its md5, built from the parts the manifest
#' keeps for both its configs, and under this link's change contract; one
#' naming a config the export replaces is dropped with its file, since it
#' was built from the parts replaced (link#593).
#' @noRd
.lnk_manifest_previous_tiles_diff <- function(root, m, configs) {
  keep <- Filter(function(e) !any(c(e$from, e$to) %in% configs),
                 m$tiles_diff)
  for (e in keep) {
    f <- file.path(root, e$key)
    if (!file.exists(f) || !identical(unname(tools::md5sum(f)), e$md5)) {
      now <- as.integer(.lnk_tiles_diff_contract()$version)
      fix <- if (identical(.lnk_tiles_diff_key_version(e$key), now)) {
        paste0("build it again: BUILD --tiles-diff=", e$to, "~", e$from)
      } else {
        paste("another contract version's key, which this link does not",
              "build: restore the file from the bucket (aws s3 cp of its key)")
      }
      stop("the manifest in ", root, " lists ", e$key, ", which is missing ",
           "or changed (", fix, ")", call. = FALSE)
    }
  }
  stale <- c(.lnk_manifest_tiles_diff_stale(list(parts = m$parts,
                                                 tiles_diff = keep)),
             .lnk_manifest_tiles_diff_contract_stale(keep))
  if (length(stale) > 0L) {
    stop("the manifest in ", root, ": ", paste(stale, collapse = "; "),
         call. = FALSE)
  }
  if (length(keep) == 0L) NULL else keep
}

#' Remove the change tiles files naming any of these configs.
#' @noRd
.lnk_tiles_diff_unlink <- function(root, configs) {
  f <- Sys.glob(file.path(root, "tiles", "diff", "v*", "*~*.pmtiles"))
  pair <- strsplit(sub("\\.pmtiles$", "", basename(f)), "~", fixed = TRUE)
  hit <- vapply(pair, function(p) any(p %in% configs), logical(1))
  unlink(f[hit])
  invisible(f[hit])
}
# nolint end: indentation_linter
