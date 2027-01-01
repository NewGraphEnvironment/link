# Fixture persist schema for the habitat export (#308).
#
# Three real watershed groups, so the drainage lookup resolves: ADMS and LFRA
# drain to the Fraser (code 100), BULK to the Skeena (400). ADMS and BULK share
# id_segment 1 and 2, so a join on id_segment alone fans out. ADMS and LFRA
# modelled BT; BULK modelled CO and found none, so its CO rows read FALSE.
# streams_access covers ADMS only, as a build without mapping_code leaves it,
# and so does streams_mapping_code: an accessible segment and a blocked one.
# Discharge comes from a fixture table, swapped in by mocking
# .lnk_discharge_tbl() and .lnk_discharge_rel().
local_export_fixture <- function(conn, env = parent.frame()) {
  schema <- paste0("lnk_test_export_", Sys.getpid())
  DBI::dbExecute(conn, "SET client_min_messages TO warning")
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema))
  withr::defer(
    DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema)),
    envir = env)
  link:::.lnk_log_create_tables(conn, schema)
  # the dependency map reads province FWA (about 70 s); a fixed answer here
  testthat::local_mocked_bindings(
    .lnk_wsg_deps_line = function(conn, fwa = NULL) {
      data.frame(wsg = c("ADMS", "LFRA"), dep = c("LFRA", "ADMS"),
                 stringsAsFactors = FALSE)
    },
    .lnk_export_fwa_identity = function(conn) {
      list(table = "fixture", rows = 5, bytes = 1)
    },
    .lnk_export_fwa_groups = function(conn) c("ADMS", "BULK", "LFRA"),
    .lnk_export_fwa_required = function() c("ADMS", "BULK", "LFRA"),
    .package = "link", .env = env)

  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.streams (
       id_segment integer, watershed_group_code varchar(4),
       linear_feature_id bigint, edge_type integer, blue_line_key integer,
       stream_order integer, channel_width double precision,
       channel_width_source text, gradient double precision,
       downstream_route_measure double precision,
       upstream_route_measure double precision, length_metre double precision,
       PRIMARY KEY (id_segment, watershed_group_code))", schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.streams VALUES
       (1, 'ADMS', 101, 1000, 10, 3, 4.0, 'MODELLED', 0.02,   0, 100, 100),
       (2, 'ADMS', 101, 1000, 10, 3, NULL, NULL,     0.20, 100, 250, 150),
       (1, 'BULK', 201, 1250, 20, 6, 30.0, 'MODELLED', 0.001,  0, 500, 500),
       (2, 'BULK', 202, 1000, 21, 2, 1.0, 'MODELLED', 0.05,   0,  80,  80),
       (1, 'LFRA', 301, 1000, 30, 4, 8.0, 'FIELD_MEASUREMENT', 0.01, 0, 40, 40)",
    schema))

  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.streams_habitat_bt (
       id_segment integer, watershed_group_code varchar(4),
       accessible boolean, spawning boolean, rearing boolean,
       lake_rearing boolean, wetland_rearing boolean,
       PRIMARY KEY (id_segment, watershed_group_code))", schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.streams_habitat_bt VALUES
       (1, 'ADMS', true,  true,  true,  false, false),
       (2, 'ADMS', true,  false, false, false, false),
       (1, 'LFRA', true,  false, true,  false, true)", schema))

  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.streams_habitat_co (LIKE %s.streams_habitat_bt
                                          INCLUDING ALL)", schema, schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.streams_habitat_co VALUES
       (1, 'BULK', false, false, false, false, false),
       (2, 'BULK', false, false, false, false, false)", schema))
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.streams_access (
       id_segment integer, watershed_group_code varchar(4),
       has_barriers_bt_dnstr boolean, access_bt integer,
       PRIMARY KEY (id_segment, watershed_group_code))", schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.streams_access VALUES
       (1, 'ADMS', false, 2), (2, 'ADMS', true, 0)", schema))

  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.streams_mapping_code (
       id_segment integer, watershed_group_code varchar(4),
       mapping_code_bt text,
       PRIMARY KEY (id_segment, watershed_group_code))", schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.streams_mapping_code VALUES
       (1, 'ADMS', 'SPAWN;ASSESSED;INTERMITTENT'), (2, 'ADMS', '')", schema))

  # The rows other groups' downstream walks read (#465): ADMS holds a gradient
  # barrier (no linear feature) and a dam, with an override at the gradient
  # barrier; LFRA a falls with no geometry; BULK none of either.
  DBI::dbExecute(conn, sprintf("CREATE TABLE %s.barriers (%s)", schema,
    paste(names(link:::cols_barriers), link:::cols_barriers, collapse = ", ")))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.barriers VALUES
       ('GRADIENT-1', 'ADMS', 'GRADIENT', 'gradient_25', NULL, '{CH,CO}', NULL,
        10, 10, 50, '100.1', '100.1',
        ST_SetSRID(ST_MakePoint(1200000.5, 600000.25), 3005)),
       ('CABD-x', 'ADMS', 'CABD', 'dam', 'BARRIER', '{BT,CH}', 101,
        10, 10, 120.125, '100.1', '100.1.5',
        ST_SetSRID(ST_MakePoint(1200100, 600100), 3005)),
       ('FALLS-3', 'LFRA', 'FALLS', 'falls', NULL, '{CH}', 301,
        30, 30, 5, '100', '100', NULL)", schema))
  DBI::dbExecute(conn, sprintf("CREATE TABLE %s.barrier_overrides (%s)",
    schema, paste(names(link:::cols_barrier_overrides),
                  link:::cols_barrier_overrides, collapse = ", ")))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.barrier_overrides VALUES (10, 50, 'CH', 'ADMS')", schema))
  # what that override rests on (#434): one dated record, one with no date
  DBI::dbExecute(conn, sprintf("CREATE TABLE %s.barrier_override_evidence (%s)",
    schema, paste(names(link:::cols_barrier_override_evidence),
                  link:::cols_barrier_override_evidence, collapse = ", ")))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.barrier_override_evidence VALUES
       (10, 50, 'CH', 'observation', 'rec-b', 'CO', '1995-08-02', 'LFRA', 1,
        '1990-01-01', 'CH;CO', 20, 'own', 'ADMS'),
       (10, 50, 'CH', 'observation', 'lnk_000009', 'CH', NULL, 'ADMS', 1,
        NULL, 'CH;CO', 20, 'own', 'ADMS')", schema))

  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.discharge (linear_feature_id bigint,
                                mad_m3s double precision)", schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.discharge VALUES (101, 0.5), (201, 40), (301, 0.02)",
    schema))

  # Thresholds logged for hash A only; hash B is a build from before #282.
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log_parameters_habitat_thresholds
       (config_hash, species_code, spawn_gradient_max, spawn_channel_width_min,
        spawn_mad_min, rear_gradient_max, rear_channel_width_min, rear_mad_min)
     VALUES ('sha256:A', 'BT', '0.05', '2', '0.25', '0.10', '', '0.02')",
    schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log_parameters_fresh (config_hash, species_code,
                                          access_gradient_max)
     VALUES ('sha256:A', 'BT', '0.25'), ('sha256:B', 'BT', '0.25')", schema))

  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log (run_id, watershed_group_code, date_start, date_end,
                         run_uid, host, config_name, config_hash,
                         discharge_fill, schema_persist, species, link_sha,
                         link_version)
     VALUES
       ('r1', 'ADMS', '2026-10-01T00:00:00Z', '2026-10-01T01:00:00Z', 'U1',
        'h1', 'testcfg', 'sha256:A', false, '%1$s', '{BT}', 'abc', '0.129.3'),
       ('r2', 'BULK', '2026-10-01T00:00:00Z', '2026-10-01T01:00:00Z', 'U1',
        'h1', 'testcfg', 'sha256:A', false, '%1$s', '{CO}', 'abc', '0.129.3'),
       ('r0', 'LFRA', '2026-08-01T00:00:00Z', '2026-08-01T01:00:00Z', NULL,
        'h2', 'othercfg', 'sha256:B', NULL, '%1$s', '{BT}', 'old', '0.60.0'),
       ('r3', 'LFRA', '2026-09-01T00:00:00Z', '2026-09-01T01:00:00Z', NULL,
        'h2', 'testcfg', 'sha256:B', NULL, '%1$s', '{BT}', 'def', '0.129.3')",
    schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log_recompute (recompute_id, watershed_group_code,
                                   date_start, date_end, run_uid)
     VALUES ('rc1', 'ADMS', '2026-10-02T00:00:00Z', '2026-10-02T00:10:00Z', 'U1'),
            ('rc0', 'ADMS', '2026-09-02T00:00:00Z', '2026-09-02T00:10:00Z', NULL)",
    schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log_input (run_id, table_name) VALUES
       ('r1', 'whse_basemapping.fwa_stream_networks_sp'),
       ('r3', 'whse_basemapping.fwa_stream_networks_sp')", schema))

  schema
}

# A second schema's copy of the fixture's barrier tables, every group's rows.
export_copy_barriers <- function(conn, from, to) {
  for (t in c("barriers", "barrier_overrides", "barrier_override_evidence")) {
    DBI::dbExecute(conn, sprintf(
      "CREATE TABLE %s.%s AS SELECT * FROM %s.%s", to, t, from, t))
  }
}

# Swap the export's discharge table for the fixture's.
local_export_discharge <- function(schema, env = parent.frame()) {
  testthat::local_mocked_bindings(
    .lnk_discharge_tbl = function(source = "fwapg") paste0(schema, ".discharge"),
    .lnk_discharge_rel = function(source = "fwapg") paste0(schema, ".discharge"),
    .package = "link", .env = env)
}

export_run <- function(conn, schema, wsg) {
  DBI::dbGetQuery(conn, sprintf(
    "SELECT * FROM %s.log WHERE watershed_group_code = $1
      ORDER BY date_start DESC LIMIT 1", schema), params = list(wsg))
}

read_parquet_duck <- function(path, sql = "SELECT * FROM read_parquet(%s, hive_partitioning = false)") {
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbGetQuery(con, sprintf(sql, DBI::dbQuoteString(con, path)))
}

# A one-part export tree written without a database: synthetic rows in the
# column contract, a manifest from the export's own writer.
local_export_tree <- function(env = parent.frame(), n = 3L, config = "cfgx",
                              species = "BT", root = NULL, drop = NULL) {
  if (is.null(root)) root <- withr::local_tempdir(.local_envir = env)
  # `drop`: columns a tree exported before they were added to v1 lacks
  cols <- link:::.lnk_export_cols()
  cols <- cols[!names(cols) %in% drop]
  rows <- as.data.frame(lapply(cols, function(t) {
    switch(t, integer = seq_len(n), double = as.double(seq_len(n)) * 10,
           string = rep("ADMS", n), logical = rep(c(TRUE, FALSE), length.out = n))
  }), stringsAsFactors = FALSE)
  names(rows) <- names(cols)
  key <- sprintf("segment/config=%s/species=%s/part-100.parquet", config, species)
  link:::.lnk_parquet_write(rows, file.path(root, key))
  e <- link:::.lnk_file_entry(root, key)
  parts <- data.frame(key = key, dataset = "habitat/fwa/v1/segment",
                      config = config, species = species, code = "100",
                      drainage = "Fraser", wsgs = "ADMS", rows = n,
                      bytes = e$bytes, md5 = e$md5, stringsAsFactors = FALSE)
  link:::.lnk_manifest_write(root, parts, NULL,
                             list(list(config = config, runs = list())))
  if (length(drop)) {
    mp <- file.path(root, "manifest.json")
    m <- jsonlite::fromJSON(mp, simplifyVector = FALSE)
    m$datasets[[1]]$schema$cols <- Filter(function(x) !x$name %in% drop,
                                          m$datasets[[1]]$schema$cols)
    jsonlite::write_json(m, mp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                         null = "null", na = "null")
  }
  root
}

# An export tree holding given segment rows, for the roll-up table (#631):
# several configs, runs with a config_hash, and bundle files in `files[]`.
#
# `rows`: config, species, watershed_group_code, blue_line_key,
# downstream_route_measure, linear_feature_id, edge_type, length_metre,
# spawning, rearing, access, mapping_code_barrier; the contract's other columns
# are filled. One part per config, species and `code` ("100" when absent).
# `runs`: config, wsg, config_hash; by default every group at `sha256:<config>`.
# `files`: text by key; by default each hash's rules file with one rule, `status`.
# `drop`: columns the tree lacks, as one exported before they were added to v1.
local_rollup_tree <- function(rows = rollup_rows(), runs = NULL, files = NULL,
                              drop = NULL, env = parent.frame()) {
  root <- withr::local_tempdir(.local_envir = env)
  cols <- link:::.lnk_export_cols()
  cols <- cols[!names(cols) %in% drop]
  if (is.null(rows$code)) rows$code <- "100"
  if (is.null(runs)) {
    runs <- unique(data.frame(config = rows$config,
                              wsg = rows$watershed_group_code,
                              config_hash = paste0("sha256:", rows$config)))
  }
  if (is.null(files)) {
    h <- unique(runs$config_hash)
    files <- stats::setNames(
      rep(rollup_rules_csv("status"), length(h)),
      sprintf("config/%s/parameters_barrier_rules.csv",
              sub("^sha256:", "sha256-", h)))
  }
  set <- split(rows, paste(rows$config, rows$species, rows$code))
  parts <- do.call(rbind, lapply(set, function(x) {
    out <- as.data.frame(lapply(names(cols), function(n) {
      if (!is.null(x[[n]])) return(x[[n]])
      switch(cols[[n]], integer = rep(1L, nrow(x)), double = rep(1, nrow(x)),
             string = rep("x", nrow(x)), logical = rep(FALSE, nrow(x)))
    }), stringsAsFactors = FALSE)
    names(out) <- names(cols)
    key <- sprintf("segment/config=%s/species=%s/part-%s.parquet",
                   x$config[1], x$species[1], x$code[1])
    link:::.lnk_parquet_write(out, file.path(root, key))
    e <- link:::.lnk_file_entry(root, key)
    data.frame(key = key, dataset = "habitat/fwa/v1/segment",
               config = x$config[1], species = x$species[1], code = x$code[1],
               drainage = "Fraser",
               wsgs = paste(sort(unique(x$watershed_group_code)),
                            collapse = ","),
               rows = nrow(x), bytes = e$bytes, md5 = e$md5,
               stringsAsFactors = FALSE)
  }))
  rownames(parts) <- NULL
  fl <- do.call(rbind, lapply(names(files), function(k) {
    dir.create(dirname(file.path(root, k)), recursive = TRUE,
               showWarnings = FALSE)
    writeLines(files[[k]], file.path(root, k))
    e <- link:::.lnk_file_entry(root, k)
    e$kind <- "bundle"
    e$run_key <- NA_character_
    e
  }))
  configs <- lapply(split(runs, runs$config), function(r) {
    list(config = r$config[1],
         # a bundle changed since the build lists no files here (#656 review)
         bundles = lapply(unique(r$config_hash), function(h) {
           list(config_hash = h, prefix = NULL)
         }),
         runs = lapply(seq_len(nrow(r)), function(i) {
           list(run_id = paste0("r", i), watershed_group_code = r$wsg[i],
                config_hash = r$config_hash[i])
         }))
  })
  link:::.lnk_manifest_write(root, parts, fl, unname(configs))
  if (length(drop)) {
    rollup_manifest_edit(root, function(m) {
      m$datasets[[1]]$schema$cols <- Filter(function(x) !x$name %in% drop,
                                            m$datasets[[1]]$schema$cols)
      m
    })
  }
  root
}

# A rules file naming these rule ids, one row each, as one string.
rollup_rules_csv <- function(ids) {
  paste(c("rule_id,applies_to,notes", sprintf('%s,*,"a, note"', ids)),
        collapse = "\n")
}

# Rewrite a tree's manifest through `f`.
rollup_manifest_edit <- function(root, f) {
  mp <- file.path(root, "manifest.json")
  m <- f(jsonlite::fromJSON(mp, simplifyVector = FALSE))
  jsonlite::write_json(m, mp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null")
  invisible(root)
}

# One group, two species: BT spawns and rears on a stream (line 1), rears in a
# lake (2), on a lake connection line (3) and, above a barrier, in a wetland
# (4); CO is modelled and holds nothing.
rollup_rows <- function(config = "cfga") {
  bt <- data.frame(
    config = config, species = "BT", watershed_group_code = "ADMS",
    blue_line_key = c(10L, 10L, 10L, 20L, 30L, 40L),
    downstream_route_measure = c(0, 100, 250, 0, 0, 0),
    linear_feature_id = c(1L, 1L, 1L, 2L, 3L, 4L),
    edge_type = c(1000L, 1000L, 1000L, 1200L, 1450L, 1050L),
    length_metre = c(100, 150.0004, 50, 300, 40, 70),
    spawning = c(TRUE, TRUE, FALSE, FALSE, FALSE, FALSE),
    rearing = c(TRUE, FALSE, FALSE, TRUE, TRUE, TRUE),
    access = c(2L, 2L, 0L, 1L, 1L, 0L),
    mapping_code_barrier = c("NONE", "NONE", NA, "MODELLED", "MODELLED", NA),
    stringsAsFactors = FALSE)
  co <- bt
  co$species <- "CO"
  co$spawning <- co$rearing <- FALSE
  rbind(bt, co)
}

# The lines rollup_rows() names, as the FWA lookup answers.
rollup_lines <- function() {
  data.frame(linear_feature_id = 1:4,
             edge_type = c(1000L, 1200L, 1450L, 1050L),
             waterbody = c("stream", "lake", "lake_connection", "wetland"),
             key_no_polygon = NA_integer_, stringsAsFactors = FALSE)
}

# Answer the FWA lookup without a database.
local_rollup_lines <- function(lines = rollup_lines(), env = parent.frame()) {
  testthat::local_mocked_bindings(
    .lnk_rollup_lines = function(conn, wsgs) lines,
    .package = "link", .env = env)
}
