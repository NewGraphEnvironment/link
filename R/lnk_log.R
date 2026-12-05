# Run-provenance log on the persist schema (link#127).
#
# `<persist_schema>.streams` and friends accumulate rows across many runs but
# carry no provenance: given a network in the database you cannot say which
# config produced it, what that config actually said at the time, which
# primitive vintage it was built from, or when it was written.
#
# Four sidecar tables answer that, mirroring `bcfishpass.log` and its FK'd
# children (which snapshot actual parameter *values*, not pointers to them):
#
#   <schema>.log                   one row per lnk_pipeline_run() call
#   <schema>.log_parameters_fresh  full parameters_fresh.csv rows per config
#   <schema>.log_dimensions        full dimensions.csv rows per config
#   <schema>.log_input             DB primitive fingerprints per run
#
# Design notes that are load-bearing (see planning/active/findings.md):
#
#   * `run_id` is TEXT, not a serial. `data-raw/schema_consolidate.R` COPYs
#     literal values between hosts whose sequences would both start at 1, so a
#     serial guarantees PK collisions and silent loss of run history. It also
#     avoids a RETURNING round-trip, which would break the `.lnk_db_execute`
#     mocking the tests rely on.
#   * Snapshot values are stored as `text`. These are provenance, not compute
#     inputs; `text` preserves the "" vs NA distinction the CSVs actually use
#     and is immune to type drift.
#   * Column lists come from the config dictionaries (link#233), so adding a
#     parameter updates the dictionary and the log table together.


# ---------------------------------------------------------------------------
# Identity + hashing primitives
# ---------------------------------------------------------------------------

#' Deterministic fingerprint of a config bundle's *observed* bytes.
#'
#' Hashes the resolved file set rather than the declared `provenance:` block.
#' Two reasons this matters:
#'
#'   * `config.yaml` itself is absent from its own `provenance:` block, so a
#'     verify-derived hash would be blind to `pipeline$schema`, `break_order`,
#'     `gradient_classes`, `cluster` and `spawn_connected` — all of which change
#'     model output.
#'   * The declared checksums are declared, not verified ([lnk_config_verify()]
#'     is never called during a run), so copying them could record a lie.
#'
#' Missing files hash to the literal `MISSING` rather than erroring — the hash
#' should describe whatever is actually on disk.
#'
#' @param cfg An `lnk_config` object.
#' @return A single string, `"sha256:<hex>"`.
#' @noRd
.lnk_config_hash <- function(cfg) {
  f <- .lnk_config_files(cfg)
  # radix: byte order, not LC_COLLATE, or the hash differs between hosts whose
  # locales sort `_control.csv` and `.csv` differently.
  ord <- order(f$rel, method = "radix")
  payload <- paste(
    c(
      paste0("name=", cfg$name),
      paste0("species=", paste(sort(cfg$species), collapse = ";")),
      paste0(f$rel[ord], "=", f$digest[ord])
    ),
    collapse = "\n"
  )

  paste0("sha256:", digest::digest(payload, algo = "sha256", serialize = FALSE))
}

#' The files a config hash covers: host-independent name, path and digest.
#'
#' One list for [.lnk_config_hash()] and for the habitat export, which
#' publishes these files beside the data so a `config_hash` resolves to bytes
#' (#308).
#'
#' @param cfg An `lnk_config` object.
#' @return A data frame `rel`, `path`, `digest` (sha256 hex, or `MISSING`).
#' @noRd
.lnk_config_files <- function(cfg) {
  if (!inherits(cfg, "lnk_config")) {
    stop("cfg must be an lnk_config object", call. = FALSE)
  }

  # Every config.yaml on the extends chain: a parent's pipeline knobs are
  # inherited, so they change the child's output too.
  chain <- cfg$chain %||% cfg$dir
  paths <- c(
    file.path(chain, "config.yaml"),
    cfg$rules,
    cfg$dimensions,
    unlist(lapply(cfg$files, function(f) c(f$path, f$overlay)),
           use.names = FALSE),
    vapply(names(cfg$provenance), function(rel) .lnk_provenance_path(cfg, rel),
           character(1), USE.NAMES = FALSE)
  )
  paths <- unique(paths[!is.na(paths) & nzchar(paths)])

  # A bundle with no thresholds CSV of its own runs fresh's copy (#282), which
  # sits outside every path above. Hash it by a fixed name, so a fresh upgrade
  # that moves a threshold moves the hash, and the host path does not.
  fallback <- if (is.null(cfg$files$parameters_habitat_thresholds)) {
    suppressMessages(.lnk_habitat_thresholds_csv(cfg))
  }
  # Same for the cw/mad method table (#286).
  fallback_method <- if (is.null(cfg$files$parameters_habitat_method)) {
    suppressMessages(.lnk_habitat_method_csv(cfg))
  }

  # Name each file relative to the bundle that holds it, never by absolute
  # path, so the hash is the same on every host. Leaf files keep their plain
  # relative name (unchanged for bundles that extend nothing); inherited ones
  # are prefixed with their bundle's directory name.
  rel <- vapply(paths, function(p) {
    for (i in seq_along(chain)) {
      pat <- paste0("^", .lnk_regex_escape(chain[[i]]), "/")
      if (grepl(pat, p)) {
        r <- sub(pat, "", p)
        return(if (i == 1L) r else
          paste0("extends:", basename(chain[[i]]), "/", r))
      }
    }
    r <- sub(paste0("^", .lnk_regex_escape(cfg$dir), "/?"), "", p)
    if (nzchar(r)) r else basename(p)
  }, character(1), USE.NAMES = FALSE)

  digests <- vapply(paths, function(p) {
    if (!file.exists(p)) {
      return("MISSING")
    }
    digest::digest(file = p, algo = "sha256")
  }, character(1), USE.NAMES = FALSE)

  # A pooling tracker (#290) is scoped by the package's region lookup, which
  # sits outside the bundle: a region reassignment changes what pools, so it
  # enters the hash too, by a fixed name.
  if (!is.null(cfg$files$species_pooling)) {
    regions <- .lnk_wsg_regions_path()
    paths <- c(paths, regions)
    rel <- c(rel, "link:wsg_regions.csv")
    digests <- c(digests, if (file.exists(regions)) {
      digest::digest(file = regions, algo = "sha256")
    } else {
      "MISSING"
    })
  }

  if (length(fallback) == 1L && nzchar(fallback)) {
    paths <- c(paths, fallback)
    rel <- c(rel, "fresh:parameters_habitat_thresholds.csv")
    digests <- c(digests, if (file.exists(fallback)) {
      digest::digest(file = fallback, algo = "sha256")
    } else {
      "MISSING"
    })
  }

  if (length(fallback_method) == 1L && nzchar(fallback_method)) {
    paths <- c(paths, fallback_method)
    rel <- c(rel, "fresh:parameters_habitat_method.csv")
    digests <- c(digests, if (file.exists(fallback_method)) {
      digest::digest(file = fallback_method, algo = "sha256")
    } else {
      "MISSING"
    })
  }

  data.frame(rel = rel, path = paths, digest = digests,
             stringsAsFactors = FALSE)
}


#' Escape a string for literal use inside a regex.
#' @noRd
.lnk_regex_escape <- function(x) {
  gsub("([.\\\\|()\\[\\]{}^$*+?])", "\\\\\\1", x, perl = TRUE)
}


#' Globally unique run identifier.
#'
#' `<host>-<UTC timestamp to ms>-<6 hex>`. Host-prefixed and random-suffixed so
#' that ids minted independently on several cyphers never collide when
#' `schema_consolidate.R` COPYs them into one province-wide schema.
#'
#' Three identity levels, deliberately distinct (link#262):
#'
#'   `run_id`     this, the PK. ONE PER WSG — a 217-WSG dispatch mints 217.
#'   `run_uid`    one per dispatch, shared by every host and every WSG of it.
#'                Minted once by `data-raw/study_area_run.sh` and handed to
#'                every host as `LNK_RUN_UID`, so "everything from that run" is
#'                one equality rather than a time window plus a host list.
#'                NA for an ad-hoc single-WSG call, which is honest: there was
#'                no dispatch to belong to.
#'   `run_label`  operator free text (`--run-label=`). Names the campaign for a
#'                human; never assume it is unique.
#'
#' @return A single string.
#' @noRd
.lnk_run_id <- function() {
  host <- gsub("[^A-Za-z0-9]+", "", .lnk_host())
  if (!nzchar(host)) host <- "host"
  ts <- format(as.POSIXct(Sys.time(), tz = "UTC"), "%Y%m%dT%H%M%OS3", tz = "UTC")
  suffix <- paste(sprintf("%x", sample.int(16L, 6L, replace = TRUE) - 1L),
                  collapse = "")
  paste(host, ts, suffix, sep = "-")
}


#' DB primitives whose vintage determines model output.
#'
#' The pipeline's inputs, in the order they matter. `source` records where the
#' data actually comes from — a fact that lives in the loader scripts, not the
#' database, and which nothing else records.
#'
#' `kind` and `url` say what artifact a primitive is read from, which is what
#' `provenance.source_artifact` records an identity for (link#265):
#'
#' - `object` — a fetch from the versioned bchamp object store. A `HEAD`
#'   returns a version id, an ETag and `Last-Modified`, so a NULL identity on
#'   an `object` row is a gap.
#' - `api` — a service with no version handle (PSCIS through `bcdata bc2pg`,
#'   CABD's GeoJSON API). NULL identity there is permanent and correct.
#' - `derived` — built inside the database from other primitives. `url` names
#'   the SQL that builds it, not a fetch.
#'
#' `url` is a template: `{wsg}` expands to a watershed group code, because
#' fwapg loads the stream network one object per group.
#'
#' @return A data.frame with `table_name`, `source`, `kind` and `url`.
#' @noRd
.lnk_input_primitives <- function() {
  fwapg <- "fwapg/load.sh <- nrs.objectstore.gov.bc.ca/bchamp/fwapg"
  bchamp <- "https://nrs.objectstore.gov.bc.ca/bchamp"
  data.frame(
    table_name = c(
      "whse_basemapping.fwa_stream_networks_sp",
      "whse_basemapping.fwa_stream_networks_channel_width",
      # mean annual discharge: drives classification for groups a bundle's
      # parameters_habitat_method puts on `mad` (#286)
      "whse_basemapping.fwa_stream_networks_discharge",
      "whse_basemapping.fwa_stream_networks_order_parent",
      "whse_basemapping.fwa_lakes_poly",
      "whse_basemapping.fwa_wetlands_poly",
      "whse_basemapping.fwa_rivers_poly",
      # fwa_obstructionS_sp, not fwa_obstacles_sp. There is no table by the
      # latter name anywhere in fwapg (repo-wide grep: zero hits) and there
      # never has been, so this row fingerprinted nothing for 429 log_input
      # rows — the NULL was honest about a question asked wrongly, not about a
      # table we could not measure. The real table is downloaded by
      # fwapg/load.sh:20 and holds 32,541 rows here (link#271).
      "whse_basemapping.fwa_obstructions_sp",
      "bcfishobs.observations",
      "whse_fish.pscis_assessment_svw",
      "cabd.dams",
      "fresh.modelled_stream_crossings"
    ),
    source = c(
      rep(fwapg, 8L),
      "bcfishobs",
      "bcdata bc2pg",
      "CABD",
      "snapshot_bcfp.sh <- bchamp objectstore"
    ),
    kind = c(
      "object", "object", "object", "derived",
      "object", "object", "object", "object",
      "object", "api", "api", "object"
    ),
    # The artifact each primitive is read from. snapshot_bcfp.sh records
    # against these (lnk_artifact_record() refuses a URL not listed here), so
    # a loader moving to a new URL fails the snapshot rather than drifting.
    # The two `api` rows name the service rather than a fetched object: PSCIS
    # is the BC WFS layer `bcdata bc2pg` pages through, CABD the GeoJSON query
    # snapshot_bcfp.sh passes to ogr2ogr.
    url = c(
      paste0(bchamp, "/fwapg/fwa_stream_networks_sp/{wsg}.parquet"),
      paste0(bchamp, "/fwapg/fwa_stream_networks_channel_width.csv.gz"),
      paste0(bchamp, "/fwapg/fwa_stream_networks_discharge.csv.gz"),
      "fwapg/load/fwa_stream_networks_order_parent.sql",
      paste0(bchamp, "/fwapg/fwa_lakes_poly.parquet"),
      paste0(bchamp, "/fwapg/fwa_wetlands_poly.parquet"),
      paste0(bchamp, "/fwapg/fwa_rivers_poly.parquet"),
      paste0(bchamp, "/fwapg/fwa_obstructions_sp.parquet"),
      paste0(bchamp, "/bcfishobs/observations.parquet"),
      "https://openmaps.gov.bc.ca/geo/pub/wfs?typeName=WHSE_FISH.PSCIS_ASSESSMENT_SVW",
      paste0("https://cabd-web.azurewebsites.net/cabd-api/features/dams",
             "?filter=province_territory_code:eq:bc",
             "&filter=use_analysis:eq:true"),
      paste0(bchamp, "/modelled_stream_crossings.gpkg.zip")
    ),
    stringsAsFactors = FALSE
  )
}


# ---------------------------------------------------------------------------
# DDL
# ---------------------------------------------------------------------------

# One row per lnk_pipeline_run() call. `run_id` is TEXT (see file header).
# `watershed_group_code` is present so schema_consolidate.R auto-discovers the
# table — it keys off "has a watershed_group_code column".
cols_log <- c(
  run_id                 = "text NOT NULL",
  watershed_group_code   = "varchar(4) NOT NULL",
  date_start             = "timestamptz NOT NULL",
  date_end               = "timestamptz",
  run_uid                = "text",
  run_label              = "text",
  host                   = "text",
  config_name            = "text",
  config_hash            = "text",
  config_drift           = "boolean",
  link_version           = "text",
  link_sha               = "text",
  link_dirty             = "boolean",
  fresh_version          = "text",
  fresh_sha              = "text",
  fresh_dirty            = "boolean",
  fresh_sha_source       = "text",
  crate_version          = "text",
  fwapg_sha              = "text",
  bcfishobs_sha          = "text",
  arg_dams               = "boolean",
  arg_mapping_code       = "boolean",
  arg_cleanup_working    = "boolean",
  # Whether prepare filled edge 1250 mad_m3s for this WSG (#305): the
  # bundle's discharge_fill, applied where something reads discharge
  # (.lnk_discharge_fill_applied). The validator checks it against its cfg.
  discharge_fill         = "boolean",
  # Where prepare read mad_m3s from (#331): the bundle's discharge_source,
  # `fwapg` or `wet` (.lnk_discharge_source). NULL on a row from before it
  # was logged, which read fwapg. The validator checks it against its cfg.
  discharge_source       = "text",
  # Flow coverage at run open (#387, .lnk_discharge_coverage): the group's FWA
  # stream lines whose model reads flow (0 where none does), and how many of
  # them have none in discharge_source after the fill. Information only.
  # NULL on a row from before it was logged, or when the count failed.
  discharge_lines         = "integer",
  discharge_lines_no_flow = "integer",
  # The near_river pairs this WSG's rules read (#364), from fresh's
  # resolver under the group's size model (.lnk_near_river_logged):
  # `measure:threshold:distance_max`, sorted, `;`-joined; "" when none.
  # NULL on a row from before it was logged. The validator checks it
  # against its cfg, because the persisted streams_near_river holds only
  # the pairs this build walked.
  near_river             = "text",
  # The output's name in link's vocabulary (#414): one token per axis from
  # lnk_vocabulary_resolve(), resolved before the run opens. NULL on a row
  # from before it was logged.
  token_cut              = "text",
  token_acc              = "text",
  token_grad             = "text",
  token_flow             = "text",
  schema_persist         = "text",
  species                = "text[]",
  wsg_upstream           = "text[]",
  bcfp_model_run_id      = "integer",
  bcfp_model_version     = "text",
  bcfp_pin_source        = "text",
  # When the pinned bcfishpass build completed (link#266): model_version is a
  # code identity, so two weekly builds of one commit share it; this tells them
  # apart. NULL on rows before 0.82.0 and when no tier carries a date.
  bcfp_date_completed    = "timestamptz",
  # What lnk_habitat_gate() settled for this group (#349): segments and km
  # whose `accessible` it set FALSE (all species), the species it changed, and
  # how many segments a recompute lifted while their habitat stayed FALSE (a
  # re-model restores those). NULL on a row from before the gate existed.
  habitat_gate_n         = "integer",
  habitat_gate_km        = "double precision",
  habitat_gate_lifted    = "integer",
  habitat_gate_species   = "text[]",
  # A digest of the group's persisted streams when the run finished
  # (link#334, .lnk_streams_md5()), so an export can show the segments it
  # publishes are this build's. NULL on a row from before it was logged.
  streams_md5            = "text",
  notes                  = "text"
)

# One row per data-raw/wsg_recompute_one.R invocation (link#262).
#
# A SEPARATE TABLE, not a `phase` column on `log`. The recompute rewrites
# <persist>.streams_access and <persist>.streams_mapping_code — the output that
# actually ships — so it needs a record; but folding it into `log` would:
#
#   * make lnk_log_read()'s `DISTINCT ON (watershed_group_code) ORDER BY
#     date_start DESC` return the recompute row as "what produced this
#     network", which it did not;
#   * change what count(*) means for every existing consumer, including
#     data-raw/study_area_verify.sql;
#   * leave arg_dams / arg_mapping_code / wsg_upstream / config_drift NULL or
#     misleading, since those are facts about a modelling run.
#
# Deliberately NO log_input FK: the recompute reads the already-persisted
# streams / habitat / barriers, not the DB primitives, so a primitive
# fingerprint here would describe inputs it never touched.
#
# `watershed_group_code` is present so schema_consolidate.R auto-discovers the
# table — it keys off "is a BASE TABLE with a watershed_group_code column"
# (data-raw/schema_consolidate.R), so a cypher's recompute rows travel home
# with no list for anyone to maintain.
cols_log_recompute <- c(
  recompute_id           = "text NOT NULL",
  watershed_group_code   = "varchar(4) NOT NULL",
  date_start             = "timestamptz NOT NULL",
  date_end               = "timestamptz",
  run_uid                = "text",
  run_label              = "text",
  host                   = "text",
  config_name            = "text",
  config_hash            = "text",
  link_version           = "text",
  link_sha               = "text",
  link_dirty             = "boolean",
  fresh_version          = "text",
  fresh_sha              = "text",
  fresh_dirty            = "boolean",
  fresh_sha_source       = "text",
  crate_version          = "text",
  fwapg_sha              = "text",
  bcfishobs_sha          = "text",
  schema_persist         = "text",
  species                = "text[]",
  views_prebuilt         = "boolean",
  # What lnk_habitat_gate() settled for this group (#349): segments and km
  # whose `accessible` it set FALSE (all species), the species it changed, and
  # how many segments a recompute lifted while their habitat stayed FALSE (a
  # re-model restores those). NULL on a row from before the gate existed.
  habitat_gate_n         = "integer",
  habitat_gate_km        = "double precision",
  habitat_gate_lifted    = "integer",
  habitat_gate_species   = "text[]",
  notes                  = "text"
)

# Per-primitive fingerprints. Carries watershed_group_code for the same
# auto-discovery reason as `log`.
cols_log_input <- c(
  run_id                 = "text NOT NULL",
  watershed_group_code   = "varchar(4)",
  table_name             = "text NOT NULL",
  row_count              = "bigint",
  row_count_estimated    = "boolean",
  size_bytes             = "bigint",
  last_analyze           = "timestamptz",
  source                 = "text",
  source_at              = "timestamptz",
  # The artifact this primitive was read from (link#265), copied from
  # provenance.source_artifact at run open so it travels with the run -- a
  # cypher's database is burned, its log_input rows are consolidated home.
  # artifact_url and artifact_kind come from the dictionary and are always
  # set; the identity columns are NULL where this host recorded none, and
  # artifact_recorded_by says how strong the record is ('loader' / 'probe').
  artifact_url           = "text",
  artifact_kind          = "text",
  artifact_version_id    = "text",
  artifact_etag          = "text",
  artifact_last_modified = "timestamptz",
  artifact_loaded_at     = "timestamptz",
  artifact_recorded_by   = "text",
  # The table's comment (obj_description) at run open (link#331). wet's
  # loader writes the manifest it loaded from, its build time and commit
  # there, the only record of which published version is in the table.
  table_comment          = "text",
  # provenance.source_artifact's content md5 (#465): what an `api` primitive
  # held when this host's loader loaded it
  artifact_content_md5   = "text"
)


#' Column vectors for the config-snapshot tables, driven by the dictionaries.
#'
#' `dictionary_parameters_fresh.csv` and `dictionary_dimensions.csv` (link#233)
#' are the canonical column lists, and they cover the *union* of all bundles —
#' which matters because bundles carry different subsets (bcfishpass's
#' `dimensions.csv` has 30 columns to the `default*` bundles' 32). Generating
#' DDL from them means adding a parameter updates the dictionary and the log
#' table together, by construction.
#'
#' Every value column is `text`: these are provenance snapshots, not compute
#' inputs, so `text` is lossless (it preserves the `""` vs `NA` distinction the
#' CSVs actually use) and immune to type drift.
#'
#' @noRd
.lnk_dictionary_columns <- function(which) {
  path <- system.file("extdata", "configs",
                      paste0("dictionary_", which, ".csv"), package = "link")
  if (!nzchar(path) || !file.exists(path)) {
    stop("dictionary_", which, ".csv not found in the installed package",
         call. = FALSE)
  }
  as.character(utils::read.csv(path, check.names = FALSE)$column)
}

#' @noRd
.lnk_cols_log_parameters_fresh <- function() {
  cols <- .lnk_dictionary_columns("parameters_fresh")
  out <- stats::setNames(rep("text", length(cols)), cols)
  out[["species_code"]] <- "text NOT NULL"
  c(config_hash = "text NOT NULL", out)
}

#' @noRd
.lnk_cols_log_barrier_lifts <- function() {
  cols <- .lnk_dictionary_columns("parameters_barrier_lifts")
  out <- stats::setNames(rep("text", length(cols)), cols)
  out[["species_code"]] <- "text NOT NULL"
  out[["rule"]] <- "text NOT NULL"
  c(config_hash = "text NOT NULL", out)
}

#' @noRd
.lnk_cols_log_barrier_rules <- function() {
  cols <- .lnk_dictionary_columns("parameters_barrier_rules")
  out <- stats::setNames(rep("text", length(cols)), cols)
  out[["rule_id"]] <- "text NOT NULL"
  # Several rows share a rule_id, and a value may be blank: the row's place
  # in the file keys it.
  c(config_hash = "text NOT NULL", row_number = "text NOT NULL", out)
}

#' @noRd
.lnk_cols_log_thresholds <- function() {
  cols <- .lnk_dictionary_columns("parameters_habitat_thresholds")
  out <- stats::setNames(rep("text", length(cols)), cols)
  out[["species_code"]] <- "text NOT NULL"
  c(config_hash = "text NOT NULL", out)
}

#' @noRd
.lnk_cols_log_dimensions <- function() {
  cols <- .lnk_dictionary_columns("dimensions")
  out <- stats::setNames(rep("text", length(cols)), cols)
  out[["species"]] <- "text NOT NULL"
  c(config_hash = "text NOT NULL", out)
}


#' Columns that already exist in a schema's tables.
#'
#' From `information_schema.columns`, which locks no table. A read that fails
#' or returns nothing names no column (see [.lnk_log_align_columns()]).
#'
#' @return Data frame of `table_name`, `column_name` (zero rows when unknown).
#' @noRd
.lnk_schema_columns <- function(conn, schema) {
  none <- data.frame(table_name = character(0), column_name = character(0))
  out <- tryCatch(DBI::dbGetQuery(conn, sprintf(paste(
    "SELECT table_name, column_name FROM information_schema.columns",
    "WHERE table_schema = '%s'"), schema)), error = function(e) NULL)
  if (!is.data.frame(out) || !all(c("table_name", "column_name") %in% names(out))) {
    return(none)
  }
  data.frame(table_name = as.character(out$table_name),
             column_name = as.character(out$column_name))
}


#' Bring an existing log table up to the expected column set.
#'
#' `CREATE TABLE IF NOT EXISTS` is a no-op against a table that already exists,
#' even with a drifted shape — so on its own it can never ship a *new* config
#' column, and config columns are the entire point of these tables. A new
#' parameter would be silently never logged, reintroducing the exact
#' silent-drift failure this issue exists to prevent.
#'
#' `ADD COLUMN IF NOT EXISTS` is Postgres-native and idempotent, but it takes
#' an ACCESS EXCLUSIVE lock before it finds the column there, so it waits for
#' any open transaction on the table: a consolidate's copy, which the driver
#' runs while the dispatcher models (link#369), or a `pg_dump`. Columns already
#' present (`have`, the table's column names, from
#' [.lnk_schema_columns()]) are skipped, so a table that is up to date takes no
#' lock. With `have` empty every column is issued, as before.
#'
#' @noRd
.lnk_log_align_columns <- function(conn, schema, table, cols,
                                   have = character(0)) {
  for (nm in setdiff(names(cols), have)) {
    # Drop NOT NULL when back-filling: an existing table may already hold rows.
    type <- sub("\\s+NOT NULL$", "", cols[[nm]])
    .lnk_db_execute(conn, sprintf(
      "ALTER TABLE %s.%s ADD COLUMN IF NOT EXISTS %s %s",
      schema, table, nm, type))
  }
  invisible(conn)
}


#' The provenance tables: name, columns and primary key.
#'
#' These tables are history, not per-group state, and no primary key here
#' includes `watershed_group_code`. Of them, `data-raw/schema_consolidate.R`
#' copies the three that carry `watershed_group_code` (`log`, `log_input`,
#' `log_recompute`; the config-snapshot tables never leave a host). It
#' replaces their rows on the destination by primary key and never deletes
#' them there by watershed group, so a group copied home from another host
#' keeps the rows of its earlier builds (link#354).
#'
#' Read by [.lnk_log_create_tables()] and by `schema_consolidate.R`, so the two
#' agree on which tables are history. (`lnk_persist_init()`'s drift check keeps
#' its own list of log tables.)
#'
#' @return A list of specs named by table.
#' @noRd
.lnk_log_specs <- function() {
  specs <- list(
    list(table = "log", cols = cols_log, pk = "run_id"),
    list(table = "log_recompute", cols = cols_log_recompute,
         pk = "recompute_id"),
    list(table = "log_input", cols = cols_log_input,
         pk = c("run_id", "table_name")),
    list(table = "log_parameters_fresh", cols = .lnk_cols_log_parameters_fresh(),
         pk = c("config_hash", "species_code")),
    list(table = "log_parameters_habitat_thresholds",
         cols = .lnk_cols_log_thresholds(),
         pk = c("config_hash", "species_code")),
    list(table = "log_dimensions", cols = .lnk_cols_log_dimensions(),
         pk = c("config_hash", "species")),
    # Further observation-lift rules (link#236); a bundle without the table
    # logs none, its rules being parameters_fresh's rows.
    list(table = "log_parameters_barrier_lifts",
         cols = .lnk_cols_log_barrier_lifts(),
         pk = c("config_hash", "species_code", "rule")),
    # Which crossings are human-made barriers (link#341): the bundle's rules,
    # or the built-in rule for a bundle that declares none.
    list(table = "log_parameters_barrier_rules",
         cols = .lnk_cols_log_barrier_rules(),
         pk = c("config_hash", "row_number"))
  )
  names(specs) <- vapply(specs, `[[`, character(1), "table")
  specs
}


#' Create the provenance tables. Idempotent.
#'
#' Called from [lnk_persist_init()] so a standalone init produces a complete
#' schema, and again from the run-start path so a run never fails for want of
#' a table.
#'
#' @noRd
.lnk_log_create_tables <- function(conn, schema) {
  # The log is opened BEFORE lnk_persist_init runs (the open row must predate
  # any write, so wsg_upstream reflects the state the run started from), so on
  # a brand-new persist schema nothing has created it yet.
  .lnk_db_execute(conn, sprintf("CREATE SCHEMA IF NOT EXISTS %s", schema))

  specs <- .lnk_log_specs()
  # Read once, from the catalog, which locks no table (link#369).
  have_cols <- .lnk_schema_columns(conn, schema)
  have_idx <- .lnk_schema_indexes(conn, schema)

  for (s in specs) {
    .lnk_db_execute(conn, sprintf(
      "CREATE TABLE IF NOT EXISTS %s.%s (\n  %s\n)",
      schema, s$table, .lnk_cols_clause(s$cols, s$pk)))
    .lnk_log_align_columns(conn, schema, s$table, s$cols,
                           have = have_cols$column_name[have_cols$table_name == s$table])
  }

  idx <- c(
    log_wsg_date    = "log (watershed_group_code, date_start DESC)",
    log_config      = "log (config_hash)",
    log_input_rn    = "log_input (run_id)",
    log_run_uid     = "log (run_uid)",
    log_rc_run_uid  = "log_recompute (run_uid)",
    log_rc_wsg_date = "log_recompute (watershed_group_code, date_start DESC)"
  )
  for (nm in names(idx)) {
    .lnk_index_create(conn, have_idx, paste0(nm, "_idx"),
      sprintf("%s.%s", schema, idx[[nm]]))
  }

  invisible(conn)
}


#' Read the run-provenance log from a persist schema
#'
#' Answers "which config produced this network, and when" without
#' hand-written SQL. One row per `lnk_pipeline_run()` call; by default only
#' the most recent run per watershed group.
#'
#' A watershed group present in `<persist_schema>.streams` but absent here was
#' modelled before provenance logging existed (link#127) — absence means
#' pre-provenance vintage, not an error. Rows are never backfilled, because
#' the config and code state that produced them is not recoverable and a
#' synthetic row would be fabricated provenance.
#'
#' @param conn DBI connection to the pipeline database.
#' @param cfg An `lnk_config` object — supplies the persist schema.
#' @param aoi Optional watershed group code to filter to.
#' @param latest Logical. When `TRUE` (default), return only the newest run
#'   per watershed group. `FALSE` returns the full history. **Ignored when
#'   `run_uid` is supplied** — see below.
#' @param run_uid Optional dispatch identifier (link#262). One dispatch of
#'   `data-raw/study_area_run.sh` stamps the same `run_uid` on every host and
#'   every watershed group, so this is what answers "everything from that run"
#'   without a time window. Supplying it forces `latest = FALSE`: the question
#'   is "every row of this run", and `DISTINCT ON` would silently drop a WSG
#'   that was re-run within the same dispatch.
#' @param phase Which log to read. `"model"` (default) reads `<schema>.log`,
#'   one row per [lnk_pipeline_run()] call. `"recompute"` reads
#'   `<schema>.log_recompute`, one row per `wsg_recompute_one.R` invocation —
#'   the post-consolidate pass that rewrites `streams_access` and
#'   `streams_mapping_code` and settles `streams_habitat_<sp>` on the new
#'   access (link#349), which is the output that ships.
#' @return A tibble, newest first.
#' @family compare
#' @export
#' @examples
#' \dontrun{
#' conn <- lnk_db_conn()
#' cfg  <- lnk_config("default")
#'
#' # What produced the current PINE network?
#' lnk_log_read(conn, cfg, aoi = "PINE")
#'
#' # Every run, newest first.
#' lnk_log_read(conn, cfg, latest = FALSE)
#'
#' # Everything from one dispatch, across every host — no time window.
#' lnk_log_read(conn, cfg, run_uid = "20260901T184455-3f9ac1")
#'
#' # Was each of those WSGs also recomputed?
#' lnk_log_read(conn, cfg, run_uid = "20260901T184455-3f9ac1",
#'              phase = "recompute")
#' }
lnk_log_read <- function(conn, cfg, aoi = NULL, latest = TRUE,
                         run_uid = NULL, phase = c("model", "recompute")) {
  phase <- match.arg(phase)
  stopifnot(
    inherits(conn, "DBIConnection"),
    inherits(cfg, "lnk_config"),
    is.logical(latest), length(latest) == 1L
  )
  if (!is.null(aoi) &&
      (!is.character(aoi) || length(aoi) != 1L || !nzchar(aoi))) {
    stop("aoi must be NULL or a single non-empty WSG code", call. = FALSE)
  }
  if (!is.null(run_uid) &&
      (!is.character(run_uid) || length(run_uid) != 1L || !nzchar(run_uid))) {
    stop("run_uid must be NULL or a single non-empty string", call. = FALSE)
  }

  schema <- .lnk_table_names(cfg)$schema
  table <- if (identical(phase, "recompute")) "log_recompute" else "log"

  preds <- c(
    if (!is.null(aoi)) sprintf("watershed_group_code = %s",
                               DBI::dbQuoteLiteral(conn, aoi)),
    if (!is.null(run_uid)) sprintf("run_uid = %s",
                                   DBI::dbQuoteLiteral(conn, run_uid))
  )
  where <- if (length(preds) == 0L) {
    ""
  } else {
    paste0(" WHERE ", paste(preds, collapse = " AND "))
  }

  # A run_uid filter is a question about a whole dispatch, so it overrides
  # `latest` rather than composing with it. Composing would return one row per
  # WSG and hide a WSG re-run inside the same dispatch — the case the identifier
  # exists to make visible.
  if (isTRUE(latest) && is.null(run_uid)) {
    sql <- sprintf(
      "SELECT DISTINCT ON (watershed_group_code) * FROM %s.%s%s
        ORDER BY watershed_group_code, date_start DESC",
      schema, table, where)
  } else {
    sql <- sprintf("SELECT * FROM %s.%s%s ORDER BY date_start DESC",
                   schema, table, where)
  }

  tibble::as_tibble(DBI::dbGetQuery(conn, sql))
}


# ---------------------------------------------------------------------------
# Write path
# ---------------------------------------------------------------------------

#' Quote an R value as a SQL literal, NA -> NULL.
#' @noRd
.lnk_log_lit <- function(conn, x) {
  if (length(x) == 0L || all(is.na(x))) {
    return("NULL")
  }
  as.character(DBI::dbQuoteLiteral(conn, x[[1]]))
}

#' A timestamptz literal for a log row, from an instant in any form the bcfp
#' tiers give (a `POSIXct`, or an ISO 8601 string with a zone, as `log.json`
#' and the ledger carry). Written as UTC with an explicit cast: a quoted string
#' arrives as varchar, which Postgres will not assign to a timestamptz column.
#' NULL when it cannot be read as an instant.
#'
#' @noRd
.lnk_log_timestamptz <- function(conn, x) {
  t <- .lnk_instant_utc(x)
  if (is.na(t)) {
    return("NULL")
  }
  paste0(as.character(DBI::dbQuoteString(
    conn, format(t, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))), "::timestamptz")
}

#' Read one instant as UTC: a `POSIXct` as is, or an ISO 8601 string carrying
#' its zone (`Z` or `+hh:mm`/`+hhmm`/`+hh`). A string with no zone is refused,
#' as NA, rather than read in the machine's zone.
#'
#' @noRd
.lnk_instant_utc <- function(x) {
  na <- as.POSIXct(NA, tz = "UTC")
  if (length(x) != 1L || is.na(x)) {
    return(na)
  }
  if (inherits(x, "POSIXct")) {
    return(as.POSIXct(format(x, tz = "UTC"), tz = "UTC"))
  }
  x <- trimws(as.character(x))
  m <- regmatches(x, regexec(paste0(
    "^(\\d{4}-\\d{2}-\\d{2})[T ](\\d{2}:\\d{2}:\\d{2})(\\.\\d+)?",
    "(Z|[+-]\\d{2}(:?\\d{2})?)$"), x))[[1]]
  if (!length(m)) {
    return(na)
  }
  t <- as.POSIXct(paste(m[2], m[3]), format = "%Y-%m-%d %H:%M:%S", tz = "UTC")
  zone <- m[5]
  if (zone != "Z") {
    sgn <- if (substr(zone, 1, 1) == "-") -1 else 1
    digits <- gsub("[^0-9]", "", zone)
    hh <- as.integer(substr(digits, 1, 2))
    mm <- if (nchar(digits) >= 4L) as.integer(substr(digits, 3, 4)) else 0L
    t <- t - sgn * (hh * 3600 + mm * 60)
  }
  t
}

#' Normalise an env-sourced identifier: blank is absent, not a value.
#'
#' `Sys.getenv("X", NA_character_)` returns `NA` only when X is **unset**. A
#' set-but-empty var — `export LNK_RUN_UID=""`, or an orchestrator interpolating
#' a variable that never got assigned — yields `""`, which `.lnk_log_lit()` would
#' faithfully quote as `''`. An empty-string run_uid is worse than a NULL one:
#' it joins to every other empty-string row, so two unlabelled dispatches would
#' merge into one "run".
#'
#' This is the "empty is not unset" trap in one line, applied where the value
#' crosses into SQL so every caller is covered rather than each remembering.
#'
#' @noRd
.lnk_blank_to_na <- function(x) {
  if (length(x) != 1L || is.na(x) || !nzchar(trimws(as.character(x)))) {
    return(NA_character_)
  }
  as.character(x)
}

#' Quote a character vector as a Postgres text[] literal.
#' @noRd
.lnk_log_arr <- function(conn, x) {
  x <- x[!is.na(x)]
  if (length(x) == 0L) {
    return("ARRAY[]::text[]")
  }
  paste0("ARRAY[",
         paste(vapply(x, function(v) as.character(DBI::dbQuoteLiteral(conn, v)),
                      character(1)), collapse = ", "),
         "]::text[]")
}


#' The primitives a run fingerprints: `.lnk_input_primitives()`, plus wet's
#' discharge table when `cfg` reads it (link#331)
#'
#' wet is not in `.lnk_input_primitives()`: that list is also the vintage
#' gate's and `snapshot_bcfp.sh`'s, and a host running a config that does not
#' read wet must not fail either for want of it. wet's table is a published,
#' versioned dataset, loaded by `wet::wet_db_load()`, not a snapshot that ages.
#' @noRd
.lnk_input_primitives_run <- function(cfg = NULL) {
  prims <- .lnk_input_primitives()
  if (is.null(cfg) || !identical(.lnk_discharge_source(cfg), "wet")) {
    return(prims)
  }
  rbind(prims, data.frame(
    table_name = .lnk_discharge_tbl("wet"),
    source = "wet::wet_db_load() <- fresh-bc/discharge/fwa/v1",
    kind = "object",
    url = .lnk_discharge_wet_manifest()))
}

#' The manifest wet's discharge is published under
#' @noRd
.lnk_discharge_wet_manifest <- function() {
  "https://fresh-bc.s3.us-west-2.amazonaws.com/discharge/fwa/v1/manifest.json"
}

#' Record fingerprints of the DB primitives this run read.
#'
#' Reads provenance that already exists rather than recomputing it. Three
#' sources with very different coverage, so the query LEFT JOINs all of them
#' and lets absent facts stay NULL:
#'
#'   * `bcdata.log` — authoritative download times, but only for `bc2pg`
#'     downloads. It does **not** cover FWA.
#'   * `pg_class` — `reltuples` (estimated) and total relation size, free.
#'   * `pg_stat_user_tables.last_autoanalyze` — a good load-date proxy, but
#'     empty for bulk-restored tables (notably `fwa_stream_networks_sp`).
#'
#' Deliberately no `count(*)`: exact counts on a 4.9M-row, 9.8 GB table
#' multiplied across a provincial pass would add hours, and an estimate plus an
#' explicit `row_count_estimated` flag is the honest trade. Honest absence beats
#' fabricated precision — hence NULLs rather than invented values.
#'
#' Which is why `reltuples` is passed through `nullif(…, -1)`. Since PG14
#' `reltuples = -1` is the sentinel for **never analyzed** — unknown, not a
#' count — and storing it raw put a `-1` row count in `log_input` for
#' `bcfishobs.observations` (1 of 429 rows, link#264). `row_count_estimated`
#' goes NULL alongside it: with no count there is no method to describe, and
#' `TRUE` there asserted an estimate that did not exist.
#'
#' Soft-fails: provenance logging must never kill a modelling run.
#'
#' @noRd
.lnk_log_inputs <- function(conn, schema, run_id, aoi, cfg = NULL) {
  tryCatch({
    prims <- .lnk_input_primitives_run(cfg)

    has_bcdata <- nrow(DBI::dbGetQuery(conn,
      "SELECT 1 FROM information_schema.tables
        WHERE table_schema = 'bcdata' AND table_name = 'log' LIMIT 1")) > 0L

    # The stream network is one object per group; this run reads its own.
    urls <- sub("{wsg}", aoi, prims$url, fixed = TRUE)
    values <- paste(vapply(seq_len(nrow(prims)), function(i) {
      sprintf("(%s, %s, %s, %s)",
              DBI::dbQuoteLiteral(conn, prims$table_name[i]),
              DBI::dbQuoteLiteral(conn, prims$source[i]),
              DBI::dbQuoteLiteral(conn, urls[i]),
              DBI::dbQuoteLiteral(conn, prims$kind[i]))
    }, character(1)), collapse = ", ")

    # A host that has never recorded an artifact has no table; its rows are
    # still written, with NULL identity, so absence is visible per run.
    loc <- .lnk_artifact_location()
    has_artifacts <- nrow(DBI::dbGetQuery(conn, sprintf(
      "SELECT 1 FROM information_schema.tables
        WHERE table_schema = %s AND table_name = %s LIMIT 1",
      DBI::dbQuoteLiteral(conn, loc$schema),
      DBI::dbQuoteLiteral(conn, loc$table)))) > 0L
    if (has_artifacts) {
      # a ledger written before #465 has no content_md5 until it records again
      has_md5 <- nrow(DBI::dbGetQuery(conn, sprintf(
        "SELECT 1 FROM information_schema.columns
          WHERE table_schema = %s AND table_name = %s
            AND column_name = 'content_md5'",
        DBI::dbQuoteLiteral(conn, loc$schema),
        DBI::dbQuoteLiteral(conn, loc$table)))) > 0L
      art_cols <- paste("a.version_id, a.etag, a.last_modified, a.loaded_at,",
                        "a.recorded_by,",
                        if (has_md5) "a.content_md5" else "NULL::text")
      # c.oid: the record lives outside the table it describes and can
      # outlive it (a dropped `fresh`); never stamp a table the run cannot see.
      art_join <- sprintf(
        "LEFT JOIN %s a
           ON a.table_name = p.tbl AND a.url = p.url AND a.host = %s
          AND c.oid IS NOT NULL",
        .lnk_artifact_table(), DBI::dbQuoteLiteral(conn, .lnk_host()))
    } else {
      art_cols <- paste(
        "NULL::text AS artifact_version_id, NULL::text AS artifact_etag,",
        "NULL::timestamptz AS artifact_last_modified,",
        "NULL::timestamptz AS artifact_loaded_at,",
        "NULL::text AS artifact_recorded_by,",
        "NULL::text AS artifact_content_md5")
      art_join <- ""
    }

    src_at <- if (has_bcdata) {
      "(SELECT b.latest_download FROM bcdata.log b WHERE b.table_name = p.tbl)"
    } else {
      "NULL::timestamptz"
    }

    # nolint start: indentation_linter
    sql <- sprintf(
      "INSERT INTO %s.log_input
         (run_id, watershed_group_code, table_name, row_count,
          row_count_estimated, size_bytes, last_analyze, source, source_at,
          artifact_url, artifact_kind, artifact_version_id, artifact_etag,
          artifact_last_modified, artifact_loaded_at, artifact_recorded_by,
          artifact_content_md5, table_comment)
       SELECT %s, %s, p.tbl,
              nullif(c.reltuples, -1)::bigint,
              CASE WHEN nullif(c.reltuples, -1) IS NULL THEN NULL ELSE TRUE END,
              pg_total_relation_size(c.oid),
              s.last_autoanalyze,
              p.src,
              %s,
              p.url, p.kind, %s,
              obj_description(c.oid, 'pg_class')
         FROM (VALUES %s) AS p(tbl, src, url, kind)
         LEFT JOIN pg_class c
           ON c.oid = to_regclass(p.tbl)
         LEFT JOIN pg_stat_user_tables s
           ON s.relid = c.oid
         %s
       ON CONFLICT (run_id, table_name) DO NOTHING",
      schema,
      DBI::dbQuoteLiteral(conn, run_id),
      DBI::dbQuoteLiteral(conn, aoi),
      src_at, art_cols, values, art_join)
    # nolint end: indentation_linter

    .lnk_db_execute(conn, sql)
    invisible(TRUE)
  }, error = function(e) {
    warning("log_input not recorded: ", conditionMessage(e), call. = FALSE)
    invisible(FALSE)
  })
}


#' Snapshot the config's full parameter rows, once per distinct config_hash.
#'
#' This is what makes a network self-describing: a lift rule such as
#' `observation_species = BT` at threshold 1 is recorded *in the database*, so a
#' scenario run stays identifiable after the config file moves on. Mirrors
#' bcfp's `log_parameters_habitat_thresholds`.
#'
#' Keyed on `config_hash` rather than `run_id`, so a 246-WSG provincial pass
#' stores one parameter set rather than 246 copies.
#'
#' Shape guard: if a bundle carries a column the dictionary doesn't know about,
#' warn and insert the intersection rather than failing the run.
#'
#' @noRd
.lnk_log_config_snapshot <- function(conn, schema, cfg, loaded, config_hash) {
  tryCatch({
    # Checked per table, not once: a hash snapshotted before a table existed
    # (log_parameters_habitat_thresholds arrived in #282) must still get it.
    already <- function(table) {
      nrow(DBI::dbGetQuery(conn, sprintf(
        "SELECT 1 FROM %s.%s WHERE config_hash = %s LIMIT 1",
        schema, table, DBI::dbQuoteLiteral(conn, config_hash)))) > 0L
    }

    specs <- list(
      list(table = "log_parameters_fresh",
           cols = .lnk_cols_log_parameters_fresh(),
           data = loaded$parameters_fresh),
      # A bundle without its own thresholds runs fresh's copy, so that is
      # what gets recorded — a run never logs no thresholds at all.
      list(table = "log_parameters_habitat_thresholds",
           cols = .lnk_cols_log_thresholds(),
           data = loaded$parameters_habitat_thresholds %||%
             tryCatch(utils::read.csv(
               suppressMessages(.lnk_habitat_thresholds_csv(cfg)),
               check.names = FALSE, colClasses = "character"),
               error = function(e) NULL)),
      list(table = "log_dimensions",
           cols = .lnk_cols_log_dimensions(),
           data = tryCatch(utils::read.csv(cfg$dimensions, check.names = FALSE,
                                           colClasses = "character"),
                           error = function(e) NULL)),
      list(table = "log_parameters_barrier_lifts",
           cols = .lnk_cols_log_barrier_lifts(),
           data = loaded$parameters_barrier_lifts),
      list(table = "log_parameters_barrier_rules",
           cols = .lnk_cols_log_barrier_rules(),
           data = {
             br <- .lnk_barrier_rules(cfg, loaded)
             br$row_number <- as.character(seq_len(nrow(br)))
             br
           })
    )

    for (s in specs) {
      df <- s$data
      if (is.null(df) || nrow(df) == 0L) next
      if (already(s$table)) next

      expected <- setdiff(names(s$cols), "config_hash")
      extra <- setdiff(names(df), expected)
      if (length(extra) > 0L) {
        warning(s$table, ": bundle carries column(s) absent from the ",
                "dictionary, inserting the intersection: ",
                paste(extra, collapse = ", "), call. = FALSE)
      }
      use <- intersect(expected, names(df))
      if (length(use) == 0L) next

      rows <- vapply(seq_len(nrow(df)), function(i) {
        vals <- vapply(use, function(nm) {
          v <- df[[nm]][i]
          if (is.na(v)) "NULL" else
            as.character(DBI::dbQuoteLiteral(conn, as.character(v)))
        }, character(1))
        paste0("(", DBI::dbQuoteLiteral(conn, config_hash), ", ",
               paste(vals, collapse = ", "), ")")
      }, character(1))

      .lnk_db_execute(conn, sprintf(
        "INSERT INTO %s.%s (config_hash, %s) VALUES %s
         ON CONFLICT DO NOTHING",
        schema, s$table, paste(use, collapse = ", "),
        paste(rows, collapse = ", ")))
    }
    invisible(TRUE)
  }, error = function(e) {
    warning("config snapshot not recorded: ", conditionMessage(e), call. = FALSE)
    invisible(FALSE)
  })
}


#' Open a run-log row. Loud by design.
#'
#' Runs in the first second and costs nothing, so a failure here means the
#' schema is broken — better to know before 80 minutes of modelling than after.
#' Everything downstream of the open row is soft.
#'
#' `wsg_upstream` is captured **before** any write touches the schema, because
#' link accumulates cross-WSG state: a WSG's downstream barrier tokens depend on
#' which other WSGs were persisted first (RUNBOOK §5). The current AOI is kept
#' in the set if present — its presence is the "this is a re-run over existing
#' state" signal, which is itself provenance.
#'
#' @return A list with `run_id`, `config_hash`, `date_start`.
#' @noRd
.lnk_log_run_start <- function(conn, cfg, aoi, schema_working,
                               dams = TRUE, cleanup_working = TRUE,
                               mapping_code = FALSE,
                               run_uid = NA_character_,
                               run_label = NA_character_,
                               notes = NA_character_,
                               tokens = lnk_vocabulary_resolve(cfg),
                               coverage = .lnk_log_discharge_coverage(conn,
                                                                      cfg, aoi)) {
  schema <- .lnk_table_names(cfg)$schema
  .lnk_log_create_tables(conn, schema)

  run_uid <- .lnk_blank_to_na(run_uid)
  run_label <- .lnk_blank_to_na(run_label)

  upstream <- tryCatch(.lnk_wsg_persisted_all(conn, cfg),
                       error = function(e) character(0))

  stamp <- lnk_stamp(cfg, conn = NULL, aoi = aoi)
  run_id <- .lnk_run_id()
  bcfp <- .lnk_bcfp_log_current(conn)

  cols <- c("run_id", "watershed_group_code", "date_start",
            "run_uid", "run_label", "host",
            "config_name", "config_hash", "config_drift",
            "link_version", "link_sha", "link_dirty",
            "fresh_version", "fresh_sha", "fresh_dirty", "fresh_sha_source",
            "crate_version", "fwapg_sha", "bcfishobs_sha",
            "arg_dams", "arg_mapping_code", "arg_cleanup_working",
            "discharge_fill", "discharge_source",
            "discharge_lines", "discharge_lines_no_flow", "near_river",
            "token_cut", "token_acc", "token_grad", "token_flow",
            "schema_persist", "wsg_upstream",
            "bcfp_model_run_id", "bcfp_model_version", "bcfp_pin_source",
            "bcfp_date_completed", "notes")

  vals <- c(
    DBI::dbQuoteLiteral(conn, run_id),
    DBI::dbQuoteLiteral(conn, aoi),
    "now()",
    .lnk_log_lit(conn, run_uid),
    .lnk_log_lit(conn, run_label),
    .lnk_log_lit(conn, stamp$host),
    .lnk_log_lit(conn, cfg$name),
    .lnk_log_lit(conn, stamp$config_hash),
    .lnk_log_lit(conn, stamp$config_drift),
    .lnk_log_lit(conn, stamp$software$link$version),
    .lnk_log_lit(conn, stamp$software$link$git_sha),
    .lnk_log_lit(conn, stamp$software$link$dirty),
    .lnk_log_lit(conn, stamp$software$fresh$version),
    .lnk_log_lit(conn, stamp$software$fresh$git_sha),
    .lnk_log_lit(conn, stamp$software$fresh$dirty),
    .lnk_log_lit(conn, stamp$software$fresh$sha_source),
    .lnk_log_lit(conn, .lnk_pkg_version_or_na("crate")),
    .lnk_log_lit(conn, stamp$fwapg_sha),
    .lnk_log_lit(conn, stamp$bcfishobs_sha),
    .lnk_log_lit(conn, dams),
    .lnk_log_lit(conn, mapping_code),
    .lnk_log_lit(conn, cleanup_working),
    .lnk_log_lit(conn, .lnk_discharge_fill_applied(cfg, aoi)),
    .lnk_log_lit(conn, .lnk_discharge_source(cfg)),
    .lnk_log_lit(conn, coverage$n_lines),
    .lnk_log_lit(conn, coverage$n_lines_no_flow),
    .lnk_log_lit(conn, .lnk_near_river_logged(cfg, aoi)),
    .lnk_log_lit(conn, tokens[["cut"]]),
    .lnk_log_lit(conn, tokens[["acc"]]),
    .lnk_log_lit(conn, tokens[["grad"]]),
    .lnk_log_lit(conn, tokens[["flow"]]),
    .lnk_log_lit(conn, schema),
    .lnk_log_arr(conn, upstream),
    .lnk_log_lit(conn, if (is.null(bcfp)) NA else bcfp$model_run_id),
    .lnk_log_lit(conn, if (is.null(bcfp)) NA else bcfp$model_version),
    .lnk_log_lit(conn, if (is.null(bcfp)) NA else bcfp$source),
    .lnk_log_timestamptz(conn, if (is.null(bcfp)) NA else bcfp$date_completed),
    .lnk_log_lit(conn, notes)
  )

  .lnk_db_execute(conn, sprintf(
    "INSERT INTO %s.log (%s) VALUES (%s)",
    schema, paste(cols, collapse = ", "), paste(vals, collapse = ", ")))

  list(run_id = run_id, config_hash = stamp$config_hash,
       schema = schema, schema_working = schema_working)
}


#' The flow coverage a run-log row records (#387), soft
#'
#' One group's `.lnk_discharge_coverage()` counts, or NA for both when the
#' count fails or `aoi` is not one group: the counts are information, and the
#' row opening is what must not fail.
#' @noRd
.lnk_log_discharge_coverage <- function(conn, cfg, aoi) {
  na <- list(n_lines = NA_integer_, n_lines_no_flow = NA_integer_)
  if (length(aoi) != 1L) return(na)
  cov <- tryCatch(.lnk_discharge_coverage(conn, cfg, aoi),
                  error = function(e) NULL)
  if (!is.data.frame(cov) || nrow(cov) != 1L ||
      !all(c("n_lines", "n_lines_no_flow") %in% names(cov))) {
    return(na)
  }
  list(n_lines = as.integer(cov$n_lines),
       n_lines_no_flow = as.integer(cov$n_lines_no_flow))
}


#' Close a run-log row on success. Soft.
#' @noRd
.lnk_log_run_finish <- function(conn, cfg, run_id, species = character(0),
                                habitat_gate = NULL) {
  ok <- tryCatch({
    schema <- .lnk_table_names(cfg)$schema
    .lnk_db_execute(conn, sprintf(
      "UPDATE %s.log SET date_end = now(), species = %s WHERE run_id = %s",
      schema, .lnk_log_arr(conn, species),
      DBI::dbQuoteLiteral(conn, run_id)))
    TRUE
  }, error = function(e) {
    warning("run log not finalized: ", conditionMessage(e), call. = FALSE)
    FALSE
  })
  if (ok && !is.null(habitat_gate)) {
    .lnk_log_habitat_gate(conn, cfg, "log", "run_id", run_id, habitat_gate)
  }
  if (ok) .lnk_log_streams_md5(conn, cfg, run_id)
  invisible(ok)
}


#' A digest of one group's persisted streams (link#334).
#'
#' `v1:` then the md5 of every row's md5, in `id_segment` order, over the
#' columns of `cols_streams` in their order. Each row is hashed as text with
#' its doubles as IEEE 754 bytes (`float8send()`, hex) and its geometry as
#' hex EWKB, so the digest depends on neither `extra_float_digits` nor
#' `bytea_output`. A text `COPY`, which is how a consolidate moves the rows,
#' keeps all of these exactly. The prefix names the column set: a change to
#' it is `v2:`, so earlier digests are not misread as differing.
#' @return The digest, or `NA` where the table lacks a column of the set or
#'   holds no row of the group.
#' @noRd
.lnk_streams_md5 <- function(conn, schema, wsg) {
  .lnk_validate_identifier(schema, "schema")
  tbl <- paste0(schema, ".streams")
  if (!.lnk_table_exists(conn, tbl)) return(NA_character_)
  cols <- names(cols_streams)
  if (!all(cols %in% .lnk_table_columns(conn, tbl))) return(NA_character_)
  dbl <- names(cols_streams)[cols_streams == "double precision"]
  expr <- vapply(cols, function(c) {
    if (c %in% dbl) sprintf("encode(float8send(%s), 'hex')", c) else c
  }, character(1))
  d <- DBI::dbGetQuery(conn, sprintf(
    "SELECT 'v1:' || md5(string_agg(md5(ROW(%s)::text), '' ORDER BY id_segment))
              AS d
       FROM %s WHERE watershed_group_code = $1",
    paste(expr, collapse = ", "), tbl), params = list(wsg))$d
  if (length(d) == 0L || is.na(d)) NA_character_ else as.character(d)
}


#' Record the streams digest on a closed run-log row. Soft.
#'
#' Its own statement, after the row is closed, like the habitat gate's counts:
#' a digest that fails to compute leaves the row closed and this NULL.
#' @noRd
.lnk_log_streams_md5 <- function(conn, cfg, run_id) {
  tryCatch({
    schema <- .lnk_table_names(cfg)$schema
    wsg <- DBI::dbGetQuery(conn, sprintf(
      "SELECT watershed_group_code FROM %s.log WHERE run_id = $1", schema),
      params = list(run_id))$watershed_group_code
    if (length(wsg) != 1L) return(invisible(FALSE))
    d <- .lnk_streams_md5(conn, schema, wsg)
    .lnk_db_execute(conn, sprintf(
      "UPDATE %s.log SET streams_md5 = %s WHERE run_id = %s", schema,
      if (is.na(d)) "NULL" else DBI::dbQuoteLiteral(conn, d),
      DBI::dbQuoteLiteral(conn, run_id)))
    invisible(TRUE)
  }, error = function(e) {
    warning("streams digest not logged: ", conditionMessage(e), call. = FALSE)
    invisible(FALSE)
  })
}


#' Record what lnk_habitat_gate() settled on a log row. Soft.
#'
#' A second statement, after the one that closes the row, so a schema whose
#' log predates these columns still gets its `date_end` (#349).
#' @noRd
.lnk_log_habitat_gate <- function(conn, cfg, table, id_col, id, habitat_gate) {
  tryCatch({
    schema <- .lnk_table_names(cfg)$schema
    g <- habitat_gate[habitat_gate$flag == "accessible", , drop = FALSE]
    lifted <- vapply(split(habitat_gate$n_lifted_settled, habitat_gate$species),
                     function(v) v[1], integer(1))
    lifted_sql <- if (all(is.na(lifted))) "NULL" else
      as.character(sum(lifted, na.rm = TRUE))
    changed <- unique(habitat_gate$species[habitat_gate$n_segments > 0L])
    .lnk_db_execute(conn, sprintf(
      "UPDATE %s.%s SET habitat_gate_n = %d, habitat_gate_km = %s,
              habitat_gate_lifted = %s, habitat_gate_species = %s
        WHERE %s = %s",
      schema, table, as.integer(sum(g$n_segments)),
      format(round(sum(g$km), 3), scientific = FALSE), lifted_sql,
      .lnk_log_arr(conn, sort(changed)), id_col, DBI::dbQuoteLiteral(conn, id)))
    invisible(TRUE)
  }, error = function(e) {
    warning("habitat gate counts not logged: ", conditionMessage(e), call. = FALSE)
    invisible(FALSE)
  })
}


#' Mark a run-log row failed. Soft, and never touches `date_end`.
#'
#' Leaving `date_end` NULL gives a three-state signal:
#'   date_end set                -> success
#'   date_end NULL + notes set   -> R error or interrupt (this ran)
#'   date_end NULL + notes NULL  -> SIGKILL / OOM / reboot (nothing ran)
#'
#' @noRd
.lnk_log_run_fail <- function(conn, cfg, run_id,
                              message = "run failed or interrupted") {
  tryCatch({
    schema <- .lnk_table_names(cfg)$schema
    .lnk_db_execute(conn, sprintf(
      "UPDATE %s.log SET notes = concat_ws('; ', notes, %s) WHERE run_id = %s",
      schema, DBI::dbQuoteLiteral(conn, message),
      DBI::dbQuoteLiteral(conn, run_id)))
    invisible(TRUE)
  }, error = function(e) {
    invisible(FALSE)
  })
}


#' Latest bcfishpass build the comparison reference was taken from.
#'
#' Two tiers, and the second is the one that fires on a real run (link#262).
#'
#' **Tier 1 — `bcfishpass.log`.** Right whenever the connection actually reaches
#' a bcfp database (the `:63333` tunnel). Carries `model_run_id`, which nothing
#' else does.
#'
#' **Tier 2 — the local baseline ledger.** `data-raw/study_area_run.sh` is
#' deliberately tunnel-free, so the pipeline connection is local docker fwapg,
#' which holds **zero** `bcfishpass` tables — measured 2026-09-01:
#' `information_schema.tables WHERE table_schema = 'bcfishpass'` returns 0. Tier
#' 1 therefore returns NULL on every WSG of every study-area run, which is why
#' `bcfp_model_run_id` and `bcfp_model_version` were NULL on all 37 rows of the
#' 2026-08-31 field run.
#'
#' The reference those runs compare against is not the tunnel either: it is
#' `fresh.streams_vw_bcfp`, a local snapshot `ogr2ogr`'d from the newgraph
#' bucket by `data-raw/snapshot_bcfp.sh`, whose step 6 already stamps the build
#' it loaded into `data-raw/logs/bcfp_baselines.csv` via [lnk_baseline_append()].
#' So the deterministic ref exists locally, and querying a live `bcfishpass.log`
#' at compare time would name the build the tunnel is at *now* — it rebuilds
#' weekly — rather than the one the numbers were computed against. That is a
#' wrong pin, not a missing one.
#'
#' **`model_run_id` is NULL on tier 2 and that is correct.** `log.json` carries
#' no such key ([lnk_bucket_log()] requires only `model_version`,
#' `date_completed`, `head_sha`) and [lnk_baseline_append()] writes `""` for it.
#' Honest absence beats a fabricated id.
#'
#' Ledger path: `LNK_BCFP_BASELINE`, else `data-raw/logs/bcfp_baselines.csv`
#' relative to the working directory. Both hosts run the drivers from the repo
#' root — the dispatcher via `cd "$REPO_ROOT"`, cyphers via
#' `cd ~/Projects/repo/link` inside the ssh string — so cwd resolves on both.
#' A miss returns NULL rather than erroring; provenance must never kill a run.
#'
#' **Tier 0 — `LNK_BCFP_MODEL_VERSION`.** Every host of one run must pin the
#' **same** reference, and tier 2 cannot guarantee that: the ledger is a per-host
#' record, so each cypher would record whatever *it* last snapshotted. The
#' compare runs on the dispatcher against the dispatcher's
#' `fresh.streams_vw_bcfp`, so the dispatcher's build is the one every row should
#' name. `study_area_run.sh` resolves it once in `preflight_local()` and exports
#' it to both legs — exactly what it already does with `FWAPG_GIT_SHA`. Tier 0
#' also removes the working-directory dependence tier 2 would otherwise put on a
#' persisted value.
#'
#' (An earlier version of this comment said a cypher has *no* ledger row. That
#' is wrong: `cypher_prep.sh` runs `snapshot_bcfp.sh`, whose stamp is not gated
#' on `--with-bcfp-views`, so a cypher does write its own honest row. The reason
#' tier 0 exists is agreement across hosts, not absence on one.)
#'
#' `bcfp_pin_source` records which tier answered, so "not pinned" is
#' distinguishable from "pinned, from the ledger" without inferring it from a
#' NULL id.
#'
#' **One selection rule (link#266, link#446).** Each tier names the newest
#' bcfishpass *linear* build whose reference views were loaded, and carries its
#' completion time beside its version, because `model_version`
#' (`<tag>-<n>-g<sha>`) is a code identity that weekly rebuilds of one commit
#' share. The db tier takes `model_type = 'LINEAR'` by `date_completed`
#' (`smnorris/bcfishpass@3bd2824`: `model_type` is LINEAR or LATERAL, and
#' `date_completed` a timestamp without zone, written by the job's session in
#' the server's zone, so read in the server's zone: `pg_settings.reset_val`,
#' because RPostgres sets this session's own zone to UTC); the
#' ledger tier takes only rows that loaded the views ([.lnk_bcfp_log_ledger()]);
#' the env tier reads `LNK_BCFP_DATE_COMPLETED` beside the version.
#'
#' @return A list with `model_run_id`, `model_version`, `date_completed` (a
#'   `POSIXct` in UTC, NA when the tier has none) and `source`, or NULL.
#' @noRd
.lnk_bcfp_log_current <- function(conn) {
  env_version <- .lnk_blank_to_na(Sys.getenv("LNK_BCFP_MODEL_VERSION", ""))
  if (!is.na(env_version)) {
    env_id <- suppressWarnings(
      as.integer(.lnk_blank_to_na(Sys.getenv("LNK_BCFP_MODEL_RUN_ID", ""))))
    env_date <- .lnk_instant_utc(
      .lnk_blank_to_na(Sys.getenv("LNK_BCFP_DATE_COMPLETED", "")))
    return(list(model_run_id = env_id, model_version = env_version,
                date_completed = env_date, source = "env"))
  }

  from_db <- tryCatch({
    present <- nrow(DBI::dbGetQuery(conn,
      "SELECT 1 FROM information_schema.tables
        WHERE table_schema = 'bcfishpass' AND table_name = 'log' LIMIT 1")) > 0L
    if (!present) {
      NULL
    } else {
      res <- DBI::dbGetQuery(conn,
        "SELECT model_run_id, model_version,
                date_completed AT TIME ZONE
                  (SELECT reset_val FROM pg_settings WHERE name = 'TimeZone')
                  AS date_completed
           FROM bcfishpass.log
          WHERE model_type = 'LINEAR'
          ORDER BY date_completed DESC NULLS LAST, model_run_id DESC LIMIT 1")
      if (nrow(res) == 0L) {
        NULL
      } else {
        list(model_run_id = res$model_run_id[[1]],
             model_version = res$model_version[[1]],
             date_completed = .lnk_instant_utc(res$date_completed[[1]]),
             source = "db")
      }
    }
  }, error = function(e) NULL)

  if (!is.null(from_db)) {
    return(from_db)
  }
  .lnk_bcfp_log_ledger()
}


#' Tier 2 of [.lnk_bcfp_log_current()] — the local snapshot ledger.
#'
#' **Only rows that loaded the reference views count** (link#446): a
#' `snapshot-` row whose notes say `--with-bcfp-views`. The ledger also holds
#' rows that load no view: `csv-sync-` rows from `sync_bcfishpass_csvs.R`, and
#' snapshots run without `--with-bcfp-views` (every cloud host's prep). Taking
#' the newest row of any kind relabelled m1's builds with a version whose views
#' were never loaded there (`csv-sync-20261031`, #440's parity run).
#'
#' Scoped to THIS host's rows for the same reason [lnk_baseline_current()] is:
#' each host snapshots into its own local Postgres, so another host's stamp says
#' nothing about what this one loaded. Recency by `run_started_pdt`, whose
#' `YYYY-MM-DD HH:MM` format makes lexicographic ordering chronological — the
#' rule is [lnk_baseline_current()]'s, reused rather than re-derived.
#'
#' @noRd
.lnk_bcfp_log_ledger <- function() {
  tryCatch({
    path <- Sys.getenv("LNK_BCFP_BASELINE", "")
    if (!nzchar(path)) path <- "data-raw/logs/bcfp_baselines.csv"
    if (!file.exists(path)) {
      return(NULL)
    }

    ledger <- lnk_baseline_read(path = path)
    rows <- ledger[ledger$host == .lnk_host() &
                     .lnk_baseline_loaded_views(ledger), , drop = FALSE]
    if (nrow(rows) == 0L) {
      return(NULL)
    }

    latest <- rows[order(rows$run_started_pdt, decreasing = TRUE), ,
                   drop = FALSE][1L, , drop = FALSE]
    version <- latest$bcfp_model_version
    if (length(version) != 1L || is.na(version) || !nzchar(version)) {
      return(NULL)
    }

    # "" is what lnk_baseline_append() writes when log.json has no
    # model_run_id, which is every tunnel-free stamp. Carry it as NA rather
    # than inserting an empty string into an integer column.
    id <- latest$bcfp_model_run_id
    id <- if (length(id) != 1L || is.na(id) || !nzchar(as.character(id))) {
      NA_integer_
    } else {
      suppressWarnings(as.integer(id))
    }

    list(model_run_id = id, model_version = version,
         date_completed = .lnk_instant_utc(latest$bcfp_date_completed),
         source = "ledger")
  }, error = function(e) NULL)
}


#' Which ledger rows loaded bcfishpass's reference views (link#446).
#'
#' `snapshot_bcfp.sh` writes a `snapshot-YYYYMMDD` row and adds
#' `--with-bcfp-views` to its notes only when it loaded the views;
#' `sync_bcfishpass_csvs.R` writes `csv-sync-YYYYMMDD` rows and loads nothing.
#'
#' @param ledger A data frame from [lnk_baseline_read()].
#' @return A logical vector, one per row; NA fields count as FALSE.
#' @noRd
.lnk_baseline_loaded_views <- function(ledger) {
  label <- ledger$run_label
  notes <- ledger$notes
  !is.na(label) & startsWith(label, "snapshot-") &
    !is.na(notes) & grepl("--with-bcfp-views", notes, fixed = TRUE)
}


#' Open a recompute-log row. Loud by design; the rest of the trio is soft.
#'
#' `data-raw/wsg_recompute_one.R` rewrites `<persist>.streams_access` and
#' `<persist>.streams_mapping_code` — the values that actually ship — and until
#' link#262 recorded nothing at all, so `fresh.log` said when a WSG was
#' *modelled* and nothing about when its persisted access last *changed*.
#'
#' **This never runs DDL.** `study_area_run.sh` drives the recompute through a
#' pool up to 16 wide (`--recompute-jobs`), and schema DDL belongs at
#' initialisation rather than in N concurrent jobs: creation should happen once,
#' where a failure is one loud error instead of N attributed to individual WSGs.
#'
#' Not claimed as a measured lock convoy. link#250's convoy was
#' `CREATE OR REPLACE VIEW` against views every sibling holds a long
#' `AccessShareLock` on *for the duration of the network walk*; an
#' `ADD COLUMN IF NOT EXISTS` on a table these jobs only INSERT into takes
#' AccessExclusive for microseconds with no long readers queued behind it. The
#' shapes are related but not the same, and stating the stronger version as
#' fact would teach a future reader "never DDL under any pool", which is not
#' what #250 measured.
#'
#' So the table is created by [lnk_persist_init()], by every modelling run (both
#' via `.lnk_log_create_tables()`), and once by `study_area_run.sh` immediately
#' before the pool — that last one covers the case where every dispatcher WSG
#' species-skips and no modelling run ever happens. This asserts presence.
#'
#'
#' `run_uid` / `run_label` default from the environment, exactly as
#' [lnk_pipeline_run()] does. They must: the whole point of the identifier is
#' that a WSG's modelling row and its recompute row carry the SAME one, and the
#' recompute has no other route to it — `study_area_run.sh` invokes this script
#' per WSG, not through R. Caught by an end-to-end run rather than by the unit
#' tests, which passed the value explicitly and so never exercised the default.
#'
#' @return A list with `recompute_id` and `schema`.
#' @noRd
.lnk_log_recompute_start <- function(conn, cfg, aoi,
                                     run_uid = Sys.getenv("LNK_RUN_UID",
                                                          NA_character_),
                                     run_label = Sys.getenv("LNK_RUN_LABEL",
                                                            NA_character_),
                                     views_prebuilt = NA,
                                     notes = NA_character_) {
  schema <- .lnk_table_names(cfg)$schema
  run_uid <- .lnk_blank_to_na(run_uid)
  run_label <- .lnk_blank_to_na(run_label)

  present <- nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM information_schema.tables
      WHERE table_schema = %s AND table_name = 'log_recompute' LIMIT 1",
    DBI::dbQuoteLiteral(conn, schema)))) > 0L
  if (!present) {
    stop(sprintf(
      paste0("%s.log_recompute is missing. It is created by lnk_persist_init() ",
             "and by every lnk_pipeline_run(), and is deliberately NOT created ",
             "here: this runs inside a pool up to 16 wide, where DDL is a lock ",
             "convoy (link#250, link#262). Initialise the schema first:\n",
             "  lnk_persist_init(conn, cfg)"),
      schema), call. = FALSE)
  }

  stamp <- lnk_stamp(cfg, conn = NULL, aoi = aoi)
  recompute_id <- .lnk_run_id()

  cols <- c("recompute_id", "watershed_group_code", "date_start",
            "run_uid", "run_label", "host", "config_name", "config_hash",
            "link_version", "link_sha", "link_dirty",
            "fresh_version", "fresh_sha", "fresh_dirty", "fresh_sha_source",
            "crate_version", "fwapg_sha", "bcfishobs_sha", "schema_persist",
            "views_prebuilt", "notes")

  vals <- c(
    DBI::dbQuoteLiteral(conn, recompute_id),
    DBI::dbQuoteLiteral(conn, aoi),
    "now()",
    .lnk_log_lit(conn, run_uid),
    .lnk_log_lit(conn, run_label),
    .lnk_log_lit(conn, stamp$host),
    .lnk_log_lit(conn, cfg$name),
    .lnk_log_lit(conn, stamp$config_hash),
    .lnk_log_lit(conn, stamp$software$link$version),
    .lnk_log_lit(conn, stamp$software$link$git_sha),
    .lnk_log_lit(conn, stamp$software$link$dirty),
    .lnk_log_lit(conn, stamp$software$fresh$version),
    .lnk_log_lit(conn, stamp$software$fresh$git_sha),
    .lnk_log_lit(conn, stamp$software$fresh$dirty),
    .lnk_log_lit(conn, stamp$software$fresh$sha_source),
    .lnk_log_lit(conn, .lnk_pkg_version_or_na("crate")),
    .lnk_log_lit(conn, stamp$fwapg_sha),
    .lnk_log_lit(conn, stamp$bcfishobs_sha),
    .lnk_log_lit(conn, schema),
    .lnk_log_lit(conn, views_prebuilt),
    .lnk_log_lit(conn, notes)
  )

  .lnk_db_execute(conn, sprintf(
    "INSERT INTO %s.log_recompute (%s) VALUES (%s)",
    schema, paste(cols, collapse = ", "), paste(vals, collapse = ", ")))

  list(recompute_id = recompute_id, schema = schema)
}


#' Close a recompute-log row on success. Soft.
#'
#' `notes` (the post-condition's `guard(override)` note, link#546) is appended
#' in the same `UPDATE` that sets `date_end`, so the row never reads "ran and
#' errored" (notes without `date_end`) between two writes. Left out, the
#' row's notes are untouched.
#' @noRd
.lnk_log_recompute_finish <- function(conn, cfg, recompute_id,
                                      species = character(0),
                                      habitat_gate = NULL,
                                      notes = NA_character_) {
  ok <- tryCatch({
    schema <- .lnk_table_names(cfg)$schema
    set_notes <- if (length(notes) == 1L && !is.na(notes) && nzchar(trimws(notes))) {
      sprintf(", notes = concat_ws('; ', notes, %s)",
              DBI::dbQuoteLiteral(conn, notes))
    } else {
      ""
    }
    .lnk_db_execute(conn, sprintf(
      "UPDATE %s.log_recompute SET date_end = now(), species = %s%s
        WHERE recompute_id = %s",
      schema, .lnk_log_arr(conn, species), set_notes,
      DBI::dbQuoteLiteral(conn, recompute_id)))
    TRUE
  }, error = function(e) {
    warning("recompute log not finalized: ", conditionMessage(e), call. = FALSE)
    FALSE
  })
  if (ok && !is.null(habitat_gate)) {
    .lnk_log_habitat_gate(conn, cfg, "log_recompute", "recompute_id",
                          recompute_id, habitat_gate)
  }
  invisible(ok)
}


#' Mark a recompute-log row failed. Soft, and never touches `date_end`.
#'
#' Same three-state signal as [.lnk_log_run_fail()]: `date_end` set means
#' success, NULL with notes means it ran and errored, NULL with no notes means
#' the process died without running anything.
#'
#' @noRd
.lnk_log_recompute_fail <- function(conn, cfg, recompute_id,
                                    message = "recompute failed or interrupted") {
  tryCatch({
    schema <- .lnk_table_names(cfg)$schema
    .lnk_db_execute(conn, sprintf(
      "UPDATE %s.log_recompute SET notes = concat_ws('; ', notes, %s)
        WHERE recompute_id = %s",
      schema, DBI::dbQuoteLiteral(conn, message),
      DBI::dbQuoteLiteral(conn, recompute_id)))
    invisible(TRUE)
  }, error = function(e) {
    invisible(FALSE)
  })
}


#' A recompute post-condition failure, classed so the failure line names it.
#'
#' `lnk_wsg_downstream_check()` raises a plain error, so
#' `data-raw/wsg_recompute_one.R` wraps the check's error in this class to tell a
#' post-condition failure (a group the walk reads holds no rows) from the
#' recompute's own (link#527). Inherits `error`.
#' @noRd
.lnk_recompute_postcondition <- function(e) {
  structure(class = c("lnk_recompute_postcondition", "error", "condition"),
            list(message = conditionMessage(e), call = NULL))
}


#' The lines a failed recompute writes: one prefixed line with its stage and
#' the message's first line, then the full message (link#527).
#'
#' The stage and reason go on the prefixed line because a log view that keeps
#' only `[wsg_recompute_one]` lines would otherwise show the group and drop
#' the reason. `study_area_finish.sh` prints the first line under a failed
#' recompute's summary.
#' @noRd
.lnk_recompute_failure_lines <- function(wsg, e) {
  stage <- if (inherits(e, "lnk_recompute_postcondition")) {
    "post-condition"
  } else {
    "recompute"
  }
  msg <- conditionMessage(e)
  first <- trimws(strsplit(msg, "\n", fixed = TRUE)[[1]][1])
  if (is.na(first) || !nzchar(first)) first <- "(no message)"
  c(sprintf("[wsg_recompute_one] %s FAILED (%s): %s", wsg, stage, first), msg)
}


#' git SHA of the fwapg checkout's HEAD when the model runs.
#'
#' **Not** the commit that ran `load.sh`, and not a version of the FWA data. It
#' is read at run time, so it moves on any fwapg commit even when nothing was
#' reloaded: PINE/KOTL/LARL/SLOC (2026-08) logged `e6e1eb0` and DUNC
#' (2026-10-12) `f9718cb`, 70 commits apart, over identical FWA tables (#265).
#' On a cypher it is the dispatcher's checkout, exported as `FWAPG_GIT_SHA`
#' by `data-raw/study_area_run.sh`. Values already logged are left as they are;
#' this is what the column has always recorded.
#'
#' Which FWA data a run read is recorded per artifact instead:
#' `provenance.source_artifact` and `log_input.artifact_*` (version id, ETag,
#' `Last-Modified`; link#265). The fwapg commit that ran `load.sh` belongs
#' beside those, captured at load time (link#270).
#'
#' Three-tier, mirroring [.lnk_pkg_git_sha()]: `FWAPG_GIT_SHA` env var, then a
#' `.git` walk of `FWAPG_DIR` (or the conventional `../../fwapg` sibling
#' checkout), then `NA`.
#'
#' @return A single string or `NA_character_`.
#' @noRd
.lnk_fwapg_sha <- function() {
  .lnk_checkout_sha(Sys.getenv("FWAPG_GIT_SHA", ""),
                    Sys.getenv("FWAPG_DIR", ""),
                    file.path(path.expand("~"), "Projects", "repo", "fwapg"))
}


#' The body of [.lnk_fwapg_sha()]: an env override, then a checkout's HEAD.
#'
#' It also served `bcfishobs_sha` until link#451 retired that field: no run
#' reads a local bcfishobs checkout, so its commit described nothing a run
#' used.
#'
#' @param env_sha Value of the `<REPO>_GIT_SHA` override (`""` when unset).
#' @param dir Value of the `<REPO>_DIR` override (`""` when unset).
#' @param fallback Conventional checkout path, tried last.
#' @noRd
.lnk_checkout_sha <- function(env_sha, dir, fallback) {
  if (nzchar(env_sha)) return(env_sha)

  candidates <- c(dir, fallback)
  for (d in candidates[nzchar(candidates)]) {
    git <- file.path(d, ".git")
    if (file.exists(git)) {
      sha <- .lnk_read_git_head(git)
      if (!is.null(sha)) return(sha)
    }
  }
  NA_character_
}
