# Tests for the run-provenance log primitives (link#127).

# --- .lnk_host --------------------------------------------------------------

test_that(".lnk_host honours LNK_HOST_ALIAS", {
  withr::local_envvar(LNK_HOST_ALIAS = "m4")
  expect_identical(.lnk_host(), "m4")
})

test_that(".lnk_host falls back to nodename when the alias is unset", {
  withr::local_envvar(LNK_HOST_ALIAS = "")
  expect_identical(.lnk_host(), unname(Sys.info()[["nodename"]]))
})


# --- .lnk_run_id ------------------------------------------------------------

test_that(".lnk_run_id has the documented shape", {
  withr::local_envvar(LNK_HOST_ALIAS = "m4")
  id <- .lnk_run_id()
  expect_match(id, "^m4-[0-9]{8}T[0-9]{6}\\.[0-9]{3}-[0-9a-f]{6}$")
})

test_that(".lnk_run_id is unique across many draws", {
  ids <- vapply(seq_len(500), function(i) .lnk_run_id(), character(1))
  expect_identical(length(unique(ids)), 500L)
})

test_that(".lnk_run_id strips punctuation from the host", {
  withr::local_envvar(LNK_HOST_ALIAS = "my.host-01")
  expect_match(.lnk_run_id(), "^myhost01-")
})


# --- .lnk_config_hash -------------------------------------------------------

test_that(".lnk_config_hash is stable across calls and prefixed sha256:", {
  cfg <- lnk_config("default")
  h1 <- .lnk_config_hash(cfg)
  h2 <- .lnk_config_hash(cfg)
  expect_identical(h1, h2)
  expect_match(h1, "^sha256:[0-9a-f]{64}$")
})

test_that(".lnk_config_hash differs between bundles", {
  expect_false(identical(
    .lnk_config_hash(lnk_config("default")),
    .lnk_config_hash(lnk_config("bcfishpass"))
  ))
})

test_that(".lnk_config_hash rejects non-config input", {
  expect_error(.lnk_config_hash(list(name = "x")), "lnk_config")
})

# A bundle copied to a temp dir, so we can mutate it. This is the acceptance
# criterion "changing one value yields a new config_hash", provable without a
# database.
local_bundle_copy <- function(name = "default", env = parent.frame()) {
  src <- system.file("extdata", "configs", name, package = "link")
  if (!nzchar(src)) skip("bundle not found in installed package")
  dest_root <- withr::local_tempdir(.local_envir = env)
  dest <- file.path(dest_root, name)
  dir.create(dest, recursive = TRUE)
  file.copy(list.files(src, full.names = TRUE), dest, recursive = TRUE)
  dest
}

test_that(".lnk_config_hash changes when one byte of parameters_fresh.csv changes", {
  dir <- local_bundle_copy("default")
  before <- .lnk_config_hash(lnk_config(dir))

  pf <- file.path(dir, "parameters_fresh.csv")
  txt <- readLines(pf, warn = FALSE)
  txt[2] <- sub("^([^,]*,)", "\\1", txt[2])          # no-op guard
  writeLines(c(txt, ""), pf)                          # append a byte

  after <- .lnk_config_hash(lnk_config(dir))
  expect_false(identical(before, after))
})

test_that(".lnk_config_hash changes when config.yaml pipeline$schema changes", {
  # The gap a verify-derived hash would have missed: config.yaml is absent
  # from its own provenance: block.
  dir <- local_bundle_copy("default")
  before <- .lnk_config_hash(lnk_config(dir))

  yml <- file.path(dir, "config.yaml")
  txt <- readLines(yml, warn = FALSE)
  txt <- sub("^(\\s*schema:\\s*).*$", "\\1fresh_scenario_b", txt)
  writeLines(txt, yml)

  after <- .lnk_config_hash(lnk_config(dir))
  expect_false(identical(before, after))
})

test_that(".lnk_config_hash moves with the region lookup only for a tracker bundle", {
  # #290: a pooling tracker is scoped by the package's wsg_regions.csv, which
  # sits outside the bundle, so a region edit must move the hash.
  regions <- withr::local_tempfile(fileext = ".csv")
  file.copy(system.file("extdata", "wsg_regions.csv", package = "link"),
            regions)
  local_mocked_bindings(.lnk_wsg_regions_path = function() regions)
  with_tracker <- lnk_config("default")
  without <- lnk_config("bcfishpass")
  expect_false(is.null(with_tracker$files$species_pooling))
  expect_true(is.null(without$files$species_pooling))
  h1 <- .lnk_config_hash(with_tracker)
  b1 <- .lnk_config_hash(without)

  cat("ZZZZ,Nowhere,,999\n", file = regions, append = TRUE)
  expect_false(identical(h1, .lnk_config_hash(with_tracker)))
  expect_identical(b1, .lnk_config_hash(without))
})

test_that(".lnk_config_hash tolerates a missing declared file", {
  dir <- local_bundle_copy("default")
  cfg <- lnk_config(dir)
  # Removing a provenanced-but-not-required file must not error; the hash
  # simply changes (MISSING sentinel).
  victim <- file.path(dir, "overrides", "cabd_additions.csv")
  skip_if_not(file.exists(victim))
  before <- .lnk_config_hash(cfg)
  file.remove(victim)
  expect_silent(after <- .lnk_config_hash(cfg))
  expect_false(identical(before, after))
})


# --- .lnk_fwapg_sha ---------------------------------------------------------

test_that(".lnk_fwapg_sha prefers the env var", {
  withr::local_envvar(FWAPG_GIT_SHA = "deadbeef")
  expect_identical(.lnk_fwapg_sha(), "deadbeef")
})

test_that(".lnk_fwapg_sha returns NA when nothing resolves", {
  withr::local_envvar(FWAPG_GIT_SHA = "", FWAPG_DIR = withr::local_tempdir())
  # HOME-based fallback may still find a real checkout on a dev machine, so
  # only assert the type contract.
  out <- .lnk_fwapg_sha()
  expect_true(is.character(out) && length(out) == 1L)
})


# --- .lnk_pkg_git_dirty -----------------------------------------------------

test_that(".lnk_pkg_git_dirty honours the env override", {
  withr::local_envvar(LINK_GIT_DIRTY = "true")
  expect_true(.lnk_pkg_git_dirty("link"))
  withr::local_envvar(LINK_GIT_DIRTY = "0")
  expect_false(.lnk_pkg_git_dirty("link"))
})

test_that(".lnk_pkg_git_dirty returns NA for an unknown package", {
  withr::local_envvar(NOSUCHPKG_GIT_DIRTY = "")
  expect_true(is.na(.lnk_pkg_git_dirty("nosuchpkg")))
})


# --- lnk_stamp additive slots ----------------------------------------------

test_that("lnk_stamp gains host/config_hash/config_drift without losing old slots", {
  cfg <- lnk_config("default")
  st <- lnk_stamp(cfg, conn = NULL, aoi = "PINE")

  # new
  expect_match(st$config_hash, "^sha256:")
  expect_true(is.character(st$host) && nzchar(st$host))
  expect_true(is.logical(st$config_drift) || is.na(st$config_drift))
  expect_true("dirty" %in% names(st$software$link))

  # pre-existing contract intact
  expect_identical(st$config_name, cfg$name)
  expect_true(all(c("config_dir", "provenance", "software", "db", "run",
                    "result") %in% names(st)))
  expect_null(st$db)
  expect_identical(st$run$aoi, "PINE")
  expect_s3_class(st, "lnk_stamp")
})


# --- Phase 2: DDL -----------------------------------------------------------

# Capture SQL without a database, mirroring test-lnk_persist_init.R.
capture_ddl <- function(expr) {
  captured <- character()
  testthat::local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) {
      captured <<- c(captured, sql)
      invisible(conn)
    }
  )
  force(expr)
  captured
}

test_that(".lnk_log_create_tables emits a CREATE TABLE for every spec", {
  # Enumerated, not a remembered count: the name used to say "all four" and
  # kept passing at five, because it asserts presence rather than coverage.
  sql <- capture_ddl(.lnk_log_create_tables(NULL, "fresh_test"))
  joined <- paste(sql, collapse = "\n")
  for (tbl in c("log", "log_recompute", "log_input", "log_parameters_fresh",
                "log_parameters_habitat_thresholds", "log_dimensions",
                "log_parameters_barrier_lifts", "log_parameters_barrier_rules")) {
    expect_match(joined,
      sprintf("CREATE TABLE IF NOT EXISTS fresh_test\\.%s \\(", tbl))
  }
})

test_that("log uses a TEXT run_id primary key, not a serial", {
  # A serial would collide across hosts when schema_consolidate COPYs
  # literal values between schemas whose sequences both start at 1.
  sql <- paste(capture_ddl(.lnk_log_create_tables(NULL, "s")), collapse = "\n")
  expect_match(sql, "run_id text NOT NULL")
  expect_match(sql, "PRIMARY KEY \\(run_id\\)")
  expect_no_match(sql, "serial")
})

test_that("log carries array columns and a watershed_group_code", {
  sql <- paste(capture_ddl(.lnk_log_create_tables(NULL, "s")), collapse = "\n")
  expect_match(sql, "species text\\[\\]")
  expect_match(sql, "wsg_upstream text\\[\\]")
  # Required for schema_consolidate.R auto-discovery.
  expect_match(sql, "watershed_group_code varchar\\(4\\) NOT NULL")
})

test_that("config snapshot tables key on config_hash", {
  sql <- paste(capture_ddl(.lnk_log_create_tables(NULL, "s")), collapse = "\n")
  expect_match(sql, "PRIMARY KEY \\(config_hash, species_code\\)")
  expect_match(sql, "PRIMARY KEY \\(config_hash, species\\)")
})

test_that("ADD COLUMN IF NOT EXISTS is emitted for every expected column", {
  # CREATE TABLE IF NOT EXISTS cannot ship a new config column; this is what
  # makes the wide design safe against dictionary growth.
  sql <- paste(capture_ddl(.lnk_log_create_tables(NULL, "s")), collapse = "\n")
  for (nm in names(cols_log)) {
    expect_match(sql,
      sprintf("ALTER TABLE s\\.log ADD COLUMN IF NOT EXISTS %s ", nm))
  }
  # NOT NULL must be stripped when back-filling an existing populated table.
  expect_no_match(sql, "ADD COLUMN IF NOT EXISTS [a-z_]+ [a-z()0-9\\[\\]]+ NOT NULL")
})

test_that("indexes are created IF NOT EXISTS", {
  sql <- paste(capture_ddl(.lnk_log_create_tables(NULL, "s")), collapse = "\n")
  expect_match(sql, "CREATE INDEX IF NOT EXISTS log_wsg_date_idx")
  expect_match(sql, "CREATE INDEX IF NOT EXISTS log_config_idx")
  expect_match(sql, "CREATE INDEX IF NOT EXISTS log_input_rn_idx")
})


# --- dictionary-driven columns must cover EVERY bundle ----------------------

bundle_union <- function(file) {
  dirs <- list.dirs(system.file("extdata", "configs", package = "link"),
                    recursive = FALSE)
  out <- character()
  for (d in dirs) {
    f <- file.path(d, file)
    if (file.exists(f)) {
      out <- union(out, names(utils::read.csv(f, check.names = FALSE, nrows = 1)))
    }
  }
  out
}

test_that("log_parameters_fresh covers the union of every bundle's header", {
  # Bundles carry different column subsets, so coverage must be asserted
  # against the union, never a single bundle.
  cols <- setdiff(names(.lnk_cols_log_parameters_fresh()), "config_hash")
  expect_setequal(cols, bundle_union("parameters_fresh.csv"))
})

test_that("log_parameters_habitat_thresholds covers the union of every bundle's header", {
  cols <- setdiff(names(.lnk_cols_log_thresholds()),
                  "config_hash")
  expect_setequal(cols, bundle_union("parameters_habitat_thresholds.csv"))
})

test_that("log_parameters_habitat_thresholds keys on (config_hash, species_code)", {
  sql <- paste(capture_ddl(.lnk_log_create_tables(NULL, "s")), collapse = "\n")
  expect_match(sql, paste0(
    "CREATE TABLE IF NOT EXISTS s\\.log_parameters_habitat_thresholds \\(",
    "[^;]*PRIMARY KEY \\(config_hash, species_code\\)"))
})

test_that("log_dimensions covers the union of every bundle's header", {
  cols <- setdiff(names(.lnk_cols_log_dimensions()), "config_hash")
  expect_setequal(cols, bundle_union("dimensions.csv"))
})

test_that("snapshot value columns are text, only keys are constrained", {
  cols <- .lnk_cols_log_parameters_fresh()
  expect_identical(unname(cols[["species_code"]]), "text NOT NULL")
  expect_identical(unname(cols[["access_gradient_max"]]), "text")
})

test_that(".lnk_input_primitives lists the pipeline's inputs with a source", {
  p <- .lnk_input_primitives()
  expect_true(all(c("table_name", "source") %in% names(p)))
  expect_true("whse_basemapping.fwa_stream_networks_sp" %in% p$table_name)
  expect_true("bcfishobs.observations" %in% p$table_name)
  expect_false(any(is.na(p$source) | !nzchar(p$source)))
})

test_that("the primitives list names fwa_obstructionS_sp, not fwa_obstacles_sp", {
  # link#271. `fwa_obstacles_sp` does not exist and never has -- a repo-wide
  # grep of fwapg returns zero hits -- so this row fingerprinted nothing for
  # 429 log_input rows. Pinned because the two names are one letter-group
  # apart and a future edit could plausibly reintroduce the wrong one.
  tbls <- .lnk_input_primitives()$table_name
  expect_true("whse_basemapping.fwa_obstructions_sp" %in% tbls)
  expect_false("whse_basemapping.fwa_obstacles_sp" %in% tbls)
})

test_that("every primitive names a table that actually exists", {
  # The guard that generalises, and the one that would have caught link#271
  # rather than pinning it after the fact: the assertion above knows about one
  # wrong name, this one knows about all of them.
  #
  # DB-gated, so it skips in CI -- a skip is not a pass, and the assertion
  # above is the always-runs half of the pair. Kept anyway because it is the
  # only check that fails on the NEXT wrong name rather than on this one.
  # skip_if_no_db() registers its own withr::defer(dbDisconnect) in the
  # caller's frame, so disconnecting here double-frees and warns.
  conn <- skip_if_no_db()

  tbls <- .lnk_input_primitives()$table_name
  found <- vapply(tbls, function(t) {
    !is.na(DBI::dbGetQuery(conn, sprintf(
      "SELECT to_regclass(%s)::text AS t", DBI::dbQuoteLiteral(conn, t)))$t[1])
  }, logical(1))

  # Premise: the probe can distinguish. Without this a to_regclass that always
  # returned NA would make the expectation below vacuous in the other
  # direction, and a broken probe would read as "the whole list is missing".
  expect_true(any(found))
  expect_identical(tbls[!found], character(0))
})


# --- Phase 3: write path ----------------------------------------------------

# fake_conn() and capture_write() live in setup.R (shared with
# test-lnk_artifact.R).

test_that(".lnk_log_run_start opens a row with date_start and NULL date_end", {
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_run_start(fake_conn(), cfg, "PINE", "working_pine"))
  ins <- grep("INSERT INTO .*\\.log \\(", sql, value = TRUE)
  expect_length(ins, 1L)
  expect_match(ins, "date_start")
  expect_match(ins, "now\\(\\)")
  # date_end must not be set at open time.
  expect_no_match(ins, "date_end")
})

test_that(".lnk_log_run_start records wsg_upstream as a text array", {
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_run_start(fake_conn(), cfg, "PINE", "working_pine"))
  ins <- grep("INSERT INTO .*\\.log \\(", sql, value = TRUE)
  expect_match(ins, "wsg_upstream")
  expect_match(ins, "ARRAY\\[\\]::text\\[\\]|ARRAY\\[.*\\]::text\\[\\]")
})

test_that(".lnk_log_run_start creates the tables before inserting", {
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_run_start(fake_conn(), cfg, "PINE", "working_pine"))
  first_create <- min(grep("CREATE TABLE IF NOT EXISTS", sql))
  first_insert <- min(grep("INSERT INTO", sql))
  expect_lt(first_create, first_insert)
})

test_that(".lnk_log_run_start returns run_id and config_hash", {
  cfg <- lnk_config("default")
  box <- new.env(parent = emptyenv())
  capture_write(
    assign("out", .lnk_log_run_start(fake_conn(), cfg, "PINE", "working_pine"),
           envir = box))
  expect_match(box$out$run_id, "-[0-9a-f]{6}$")
  expect_match(box$out$config_hash, "^sha256:")
  expect_identical(box$out$schema, cfg$pipeline$schema)
})

test_that(".lnk_log_run_finish sets date_end and species", {
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_run_finish(fake_conn(), cfg, "rid-1", species = c("BT", "GR")))
  expect_length(sql, 1L)
  expect_match(sql, "SET date_end = now\\(\\)")
  expect_match(sql, "species = ARRAY\\['BT', 'GR'\\]::text\\[\\]")
  expect_match(sql, "WHERE run_id = 'rid-1'")
})

gate_result <- function(lifted = c(3L, NA)) {
  data.frame(
    species = rep(c("BT", "RB"), each = 5),
    flag = rep(c("accessible", "spawning", "rearing", "lake_rearing",
                 "wetland_rearing"), 2),
    n_segments = c(10L, 1L, 2L, 0L, 0L, 0L, 0L, 0L, 0L, 0L),
    km = c(4.5, 0.1, 0.2, 0, 0, 0, 0, 0, 0, 0),
    n_lifted_settled = rep(lifted, each = 5))
}

test_that("run_finish logs the habitat gate in a second statement (#349)", {
  cfg <- lnk_config("default")
  sql <- capture_write(.lnk_log_run_finish(fake_conn(), cfg, "rid-1",
    species = c("BT", "RB"), habitat_gate = gate_result()))
  expect_length(sql, 2L)
  expect_match(sql[1], "SET date_end = now\\(\\)")
  expect_no_match(sql[1], "habitat_gate")
  expect_match(sql[2], "habitat_gate_n = 10")
  expect_match(sql[2], "habitat_gate_km = 4.5")
  expect_match(sql[2], "habitat_gate_lifted = 3")
  expect_match(sql[2], "habitat_gate_species = ARRAY\\['BT'\\]::text\\[\\]")
  expect_match(sql[2], "WHERE run_id = 'rid-1'")

  none <- capture_write(.lnk_log_run_finish(fake_conn(), cfg, "rid-1",
    habitat_gate = gate_result(lifted = c(NA, NA))))
  expect_match(none[2], "habitat_gate_lifted = NULL")
})

test_that("a failed gate statement warns and leaves the closed row closed", {
  cfg <- lnk_config("default")
  n <- 0L
  testthat::local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) {
      n <<- n + 1L
      if (grepl("habitat_gate", sql)) stop("column habitat_gate_n does not exist")
      invisible(conn)
    })
  expect_warning(out <- .lnk_log_recompute_finish(fake_conn(), cfg, "rid-1",
                   "BT", habitat_gate = gate_result()), "habitat gate")
  expect_true(out)
  expect_equal(n, 2L)
})

test_that(".lnk_log_run_fail sets notes and never touches date_end", {
  cfg <- lnk_config("default")
  sql <- capture_write(.lnk_log_run_fail(fake_conn(), cfg, "rid-1"))
  expect_match(sql, "SET notes = ")
  expect_no_match(sql, "date_end")
})

test_that("run_finish soft-fails to a warning rather than erroring", {
  cfg <- lnk_config("default")
  testthat::local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) stop("connection dropped")
  )
  expect_warning(out <- .lnk_log_run_finish(fake_conn(), cfg, "rid-1"),
                 "not finalized")
  expect_false(out)
})

test_that("log_input soft-fails to a warning rather than erroring", {
  testthat::local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) stop("boom")
  )
  testthat::with_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) data.frame(),
    dbQuoteLiteral = function(conn, x, ...) paste0("'", x, "'"),
    .package = "DBI",
    expect_warning(out <- .lnk_log_inputs(fake_conn(), "s", "rid", "PINE"),
                   "log_input not recorded")
  )
  expect_false(out)
})

test_that(".lnk_log_inputs never issues a count(*)", {
  sql <- capture_write(.lnk_log_inputs(fake_conn(), "s", "rid-1", "PINE"))
  joined <- paste(sql, collapse = " ")
  expect_no_match(joined, "count\\(\\*\\)")
  expect_match(joined, "reltuples")
  expect_match(joined, "row_count_estimated")
})

test_that(".lnk_log_inputs covers every declared primitive", {
  sql <- paste(capture_write(
    .lnk_log_inputs(fake_conn(), "s", "rid-1", "PINE")), collapse = " ")
  for (tbl in .lnk_input_primitives()$table_name) {
    expect_match(sql, tbl, fixed = TRUE)
  }
})

test_that("config snapshot skips entirely when the hash is already present", {
  cfg <- lnk_config("default")
  loaded <- list(parameters_fresh = utils::read.csv(
    file.path(cfg$dir, "parameters_fresh.csv"), check.names = FALSE))
  sql <- capture_write(
    .lnk_log_config_snapshot(fake_conn(), "s", cfg, loaded, "sha256:abc"),
    probe_rows = 1L)
  expect_length(sql, 0L)
})

test_that("config snapshot inserts full rows with ON CONFLICT DO NOTHING", {
  cfg <- lnk_config("default")
  loaded <- list(parameters_fresh = utils::read.csv(
    file.path(cfg$dir, "parameters_fresh.csv"), check.names = FALSE))
  sql <- capture_write(
    .lnk_log_config_snapshot(fake_conn(), "s", cfg, loaded, "sha256:abc"),
    probe_rows = 0L)
  joined <- paste(sql, collapse = "\n")
  expect_match(joined, "INSERT INTO s\\.log_parameters_fresh")
  expect_match(joined, "INSERT INTO s\\.log_dimensions")
  expect_match(joined, "ON CONFLICT DO NOTHING")
  # The values actually land, not just the column names.
  expect_match(joined, "'BT'")
})

test_that("config snapshot records the bundle's habitat thresholds values", {
  cfg <- lnk_config("default")
  loaded <- lapply(c(parameters_fresh = "parameters_fresh",
                     parameters_habitat_thresholds = "parameters_habitat_thresholds"),
                   function(k) {
                     utils::read.csv(cfg$files[[k]]$path, check.names = FALSE)
                   })
  loaded$parameters_habitat_thresholds$spawn_gradient_max[
    loaded$parameters_habitat_thresholds$species_code == "CH"] <- 0.0321
  sql <- capture_write(
    .lnk_log_config_snapshot(fake_conn(), "s", cfg, loaded, "sha256:abc"),
    probe_rows = 0L)
  ins <- grep("INSERT INTO s\\.log_parameters_habitat_thresholds", sql,
              value = TRUE)
  expect_length(ins, 1L)
  expect_match(ins, "rear_lake_ha_min")
  # The loaded value is what lands, not whatever is on disk.
  expect_match(ins, "'0.0321'")
})

test_that("config snapshot logs fresh's thresholds when the bundle has none", {
  skip_if_not_installed("fresh")
  cfg <- lnk_config("default")
  cfg$files$parameters_habitat_thresholds <- NULL
  loaded <- list(parameters_fresh = utils::read.csv(
    file.path(cfg$dir, "parameters_fresh.csv"), check.names = FALSE))
  sql <- capture_write(
    .lnk_log_config_snapshot(fake_conn(), "s", cfg, loaded, "sha256:abc"),
    probe_rows = 0L)
  ins <- grep("INSERT INTO s\\.log_parameters_habitat_thresholds", sql,
              value = TRUE)
  expect_length(ins, 1L)
  expect_match(ins, "'0.0449'")  # fresh's CH spawn_gradient_max
})

test_that("config snapshot gates per table, so a new table is back-filled", {
  # A hash logged before log_parameters_habitat_thresholds existed has rows in
  # the older tables only. The old single gate on log_parameters_fresh would
  # skip it for good.
  cfg <- lnk_config("default")
  loaded <- lapply(c(parameters_fresh = "parameters_fresh",
                     parameters_habitat_thresholds = "parameters_habitat_thresholds"),
                   function(k) {
                     utils::read.csv(cfg$files[[k]]$path, check.names = FALSE)
                   })
  captured <- character()
  testthat::local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) {
      captured <<- c(captured, sql)
      invisible(conn)
    }
  )
  testthat::with_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) {
      if (grepl("log_parameters_habitat_thresholds", statement)) {
        data.frame()
      } else {
        data.frame(x = 1L)
      }
    },
    dbQuoteLiteral = function(conn, x, ...) {
      paste0("'", gsub("'", "''", as.character(x)), "'")
    },
    .package = "DBI",
    .lnk_log_config_snapshot(fake_conn(), "s", cfg, loaded, "sha256:abc")
  )
  expect_length(captured, 1L)
  expect_match(captured, "INSERT INTO s\\.log_parameters_habitat_thresholds")
})

test_that("config snapshot warns and inserts the intersection on shape drift", {
  cfg <- lnk_config("default")
  df <- utils::read.csv(file.path(cfg$dir, "parameters_fresh.csv"),
                        check.names = FALSE)
  df$not_in_dictionary <- "x"
  expect_warning(
    sql <- capture_write(
      .lnk_log_config_snapshot(fake_conn(), "s", cfg,
                               list(parameters_fresh = df), "sha256:abc"),
      probe_rows = 0L),
    "absent from the dictionary")
  expect_no_match(paste(sql, collapse = " "), "not_in_dictionary")
})


# --- Phase 5: read helper ---------------------------------------------------

test_that("lnk_log_read validates its arguments", {
  cfg <- lnk_config("default")
  expect_error(lnk_log_read("nope", cfg), "DBIConnection")
  expect_error(lnk_log_read(fake_conn(), list(name = "x")), "lnk_config")
  expect_error(lnk_log_read(fake_conn(), cfg, aoi = c("A", "B")), "aoi")
  expect_error(lnk_log_read(fake_conn(), cfg, latest = "yes"))
})

test_that("lnk_log_read builds DISTINCT ON for latest, plain select otherwise", {
  cfg <- lnk_config("default")
  seen <- character()
  testthat::with_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) {
      seen <<- c(seen, statement)
      data.frame()
    },
    dbQuoteLiteral = function(conn, x, ...) paste0("'", x, "'"),
    .package = "DBI",
    {
      lnk_log_read(fake_conn(), cfg)
      lnk_log_read(fake_conn(), cfg, latest = FALSE)
      lnk_log_read(fake_conn(), cfg, aoi = "PINE")
    }
  )
  expect_match(seen[1], "DISTINCT ON \\(watershed_group_code\\)")
  expect_match(seen[1], "ORDER BY watershed_group_code, date_start DESC")
  expect_no_match(seen[2], "DISTINCT ON")
  expect_match(seen[3], "WHERE watershed_group_code = 'PINE'")
})

test_that("lnk_log_read returns a tibble", {
  cfg <- lnk_config("default")
  testthat::with_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) {
      data.frame(run_id = "r1", watershed_group_code = "PINE")
    },
    dbQuoteLiteral = function(conn, x, ...) paste0("'", x, "'"),
    .package = "DBI",
    out <- lnk_log_read(fake_conn(), cfg)
  )
  expect_s3_class(out, "tbl_df")
  expect_identical(out$run_id, "r1")
})


# --- link#262: run identity, recompute log, bcfp pin ------------------------

# --- .lnk_blank_to_na -------------------------------------------------------

test_that(".lnk_blank_to_na treats a set-but-empty value as absent", {
  # Sys.getenv(x, NA) returns NA only when x is UNSET. `export LNK_RUN_UID=""`
  # yields "", which would be quoted into SQL as '' — and an empty-string
  # run_uid joins to every other empty-string row, merging two unlabelled
  # dispatches into one "run". Worse than NULL, not equivalent to it.
  expect_true(is.na(.lnk_blank_to_na("")))
  expect_true(is.na(.lnk_blank_to_na("   ")))
  expect_true(is.na(.lnk_blank_to_na(NA_character_)))
  expect_true(is.na(.lnk_blank_to_na(character(0))))
  expect_identical(.lnk_blank_to_na("field-scope-2026"), "field-scope-2026")
})


# --- DDL --------------------------------------------------------------------

test_that("log_recompute is created alongside the other log tables", {
  sql <- capture_ddl(.lnk_log_create_tables(NULL, "fresh_test"))
  joined <- paste(sql, collapse = "\n")
  for (tbl in c("log", "log_recompute", "log_input",
                "log_parameters_fresh", "log_parameters_habitat_thresholds",
                "log_dimensions")) {
    expect_match(joined,
      sprintf("CREATE TABLE IF NOT EXISTS fresh_test\\.%s \\(", tbl))
  }
})

test_that("log_recompute keys on a TEXT recompute_id, not a serial", {
  # Same reason as `log`: schema_consolidate COPYs literal values between
  # hosts whose sequences would both start at 1.
  sql <- paste(capture_ddl(.lnk_log_create_tables(NULL, "s")), collapse = "\n")
  expect_match(sql, "recompute_id text NOT NULL")
  expect_match(sql, "PRIMARY KEY \\(recompute_id\\)")
})

test_that("log_recompute carries watershed_group_code for consolidate pickup", {
  # schema_consolidate.R discovers tables by "is a BASE TABLE with a
  # watershed_group_code column". Without it a cypher's recompute rows would
  # never travel home, and nothing would say so.
  expect_true("watershed_group_code" %in% names(cols_log_recompute))
})

test_that("log gains run_uid and an index on it", {
  sql <- paste(capture_ddl(.lnk_log_create_tables(NULL, "s")), collapse = "\n")
  expect_match(sql, "run_uid text")
  expect_match(sql, "CREATE INDEX IF NOT EXISTS log_run_uid_idx ON s\\.log \\(run_uid\\)")
  expect_match(sql,
    "CREATE INDEX IF NOT EXISTS log_rc_run_uid_idx ON s\\.log_recompute \\(run_uid\\)")
})

test_that("ADD COLUMN IF NOT EXISTS covers every log_recompute column", {
  # CREATE TABLE IF NOT EXISTS is a no-op against a drifted table, so this is
  # what actually ships a new column to a live schema.
  sql <- paste(capture_ddl(.lnk_log_create_tables(NULL, "s")), collapse = "\n")
  for (nm in names(cols_log_recompute)) {
    expect_match(sql, sprintf(
      "ALTER TABLE s\\.log_recompute ADD COLUMN IF NOT EXISTS %s ", nm))
  }
})

test_that("log_recompute does not claim primitive inputs it never read", {
  # The recompute reads the already-persisted streams / habitat / barriers,
  # not the DB primitives. A fingerprint here would describe inputs it never
  # touched, and log_input is keyed on run_id, not recompute_id.
  expect_false(any(grepl("^(row_count|last_analyze|table_name)$",
                         names(cols_log_recompute))))
})


# --- run_uid on the modelling write path ------------------------------------

test_that(".lnk_log_run_start writes run_uid into the INSERT", {
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_run_start(fake_conn(), cfg, "PINE", "working_pine",
                       run_uid = "20260901T120000-abcd1234",
                       run_label = "field-scope"))
  ins <- grep("INSERT INTO .*\\.log \\(", sql, value = TRUE)
  expect_length(ins, 1L)
  expect_match(ins, "run_uid")
  expect_match(ins, "20260901T120000-abcd1234")
  expect_match(ins, "field-scope")
})

test_that(".lnk_log_run_start writes the output's vocabulary tokens", {
  cfg <- lnk_config("default_tuned")
  sql <- capture_write(
    .lnk_log_run_start(fake_conn(), cfg, "PINE", "working_pine"))
  ins <- grep("INSERT INTO .*\\.log \\(", sql, value = TRUE)
  expect_length(ins, 1L)
  cols <- trimws(strsplit(sub("^.*\\.log \\(([^)]*)\\).*$", "\\1", ins),
                          ",")[[1]])
  vals <- regmatches(ins, gregexpr("'(cut|acc|grad|q)-[a-z0-9-]+'", ins))[[1]]
  expect_identical(cols[startsWith(cols, "token_")],
                   c("token_cut", "token_acc", "token_grad", "token_flow"))
  expect_identical(vals, c("'cut-full-top-5'", "'acc-v10'", "'grad-seg'",
                           "'q-wet-fill'"))
})

test_that(".lnk_log_run_start writes the flow coverage counts (#387)", {
  cfg <- lnk_config("default_tuned")
  sql <- capture_write(
    .lnk_log_run_start(fake_conn(), cfg, "BULK", "working_bulk",
                       coverage = list(n_lines = 1234L, n_lines_no_flow = 7L)))
  ins <- grep("INSERT INTO .*\\.log \\(", sql, value = TRUE)
  expect_length(ins, 1L)
  cols <- trimws(strsplit(sub("^.*\\.log \\(([^)]*)\\).*$", "\\1", ins),
                          ",")[[1]])
  i <- match(c("discharge_lines", "discharge_lines_no_flow"), cols)
  expect_false(anyNA(i))
  vals <- trimws(strsplit(sub("^.*VALUES \\((.*)\\)$", "\\1", ins), ",")[[1]])
  # Every literal before the coverage ones is a plain scalar, so the comma
  # split is positional up to them.
  expect_identical(vals[i], c("'1234'", "'7'"))
})

test_that("a failed coverage count logs NULL and still opens the row", {
  cov <- with_mocked_bindings(
    .lnk_discharge_coverage = function(conn, cfg, aoi) stop("no table"),
    .lnk_log_discharge_coverage(NULL, lnk_config("default_tuned"), "BULK"))
  expect_identical(cov, list(n_lines = NA_integer_, n_lines_no_flow = NA_integer_))
  expect_identical(
    .lnk_log_discharge_coverage(NULL, lnk_config("default"), c("A", "B")),
    list(n_lines = NA_integer_, n_lines_no_flow = NA_integer_))
  expect_match(.lnk_log_lit(fake_conn(), NA_integer_), "^NULL$")
})

test_that(".lnk_log_run_start records a blank run_uid as NULL, not ''", {
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_run_start(fake_conn(), cfg, "PINE", "working_pine",
                       run_uid = "", run_label = ""))
  ins <- grep("INSERT INTO .*\\.log \\(", sql, value = TRUE)
  # The VALUES list must carry NULL for both, and no empty string literal.
  expect_no_match(ins, "''\\s*,\\s*''")
})

test_that(".lnk_log_run_start still opens with run_uid absent", {
  # An ad-hoc single-WSG call belongs to no dispatch. NA is the honest answer.
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_run_start(fake_conn(), cfg, "PINE", "working_pine"))
  ins <- grep("INSERT INTO .*\\.log \\(", sql, value = TRUE)
  expect_match(ins, "run_uid")
  expect_match(ins, "NULL")
})


# --- .lnk_log_recompute_* ---------------------------------------------------

test_that(".lnk_log_recompute_start refuses when the table is absent", {
  # And says how to fix it. The pool runs up to 16 wide, so this path must
  # never respond by running DDL.
  cfg <- lnk_config("default")
  expect_error(
    capture_write(
      .lnk_log_recompute_start(fake_conn(), cfg, "PINE"),
      probe_rows = 0L),
    "log_recompute is missing")
  expect_error(
    capture_write(
      .lnk_log_recompute_start(fake_conn(), cfg, "PINE"),
      probe_rows = 0L),
    "lnk_persist_init")
})

test_that(".lnk_log_recompute_start runs NO DDL when the table is present", {
  # The whole point: CREATE TABLE IF NOT EXISTS and ALTER TABLE take an
  # AccessExclusiveLock, and a queued exclusive request blocks every sibling's
  # AccessShareLock behind it. That is the convoy link#250 hoisted the barrier
  # views out of the pool to remove; re-introducing it here would be the same
  # bug one layer down.
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_recompute_start(fake_conn(), cfg, "PINE"),
    probe_rows = 1L)
  expect_length(grep("CREATE TABLE|ALTER TABLE|CREATE INDEX|CREATE SCHEMA", sql), 0L)
})

test_that(".lnk_log_recompute_start opens a row with date_start, no date_end", {
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_recompute_start(fake_conn(), cfg, "PINE",
                             run_uid = "20260901T120000-abcd1234",
                             run_label = "field-scope",
                             views_prebuilt = TRUE),
    probe_rows = 1L)
  ins <- grep("INSERT INTO .*\\.log_recompute \\(", sql, value = TRUE)
  expect_length(ins, 1L)
  expect_match(ins, "date_start")
  expect_match(ins, "now\\(\\)")
  expect_no_match(ins, "date_end")
  expect_match(ins, "20260901T120000-abcd1234")
  expect_match(ins, "views_prebuilt")
})

test_that(".lnk_log_recompute_start returns a recompute_id and the schema", {
  cfg <- lnk_config("default")
  box <- new.env(parent = emptyenv())
  capture_write(
    assign("out", .lnk_log_recompute_start(fake_conn(), cfg, "PINE"),
           envir = box),
    probe_rows = 1L)
  expect_match(box$out$recompute_id, "-[0-9a-f]{6}$")
  expect_identical(box$out$schema, cfg$pipeline$schema)
})

test_that(".lnk_log_recompute_finish sets date_end and species", {
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_recompute_finish(fake_conn(), cfg, "rid-1", c("BT", "CO")))
  upd <- grep("UPDATE .*\\.log_recompute SET date_end", sql, value = TRUE)
  expect_length(upd, 1L)
  expect_match(upd, "species = ARRAY\\['BT', 'CO'\\]::text\\[\\]")
  expect_match(upd, "WHERE recompute_id = 'rid-1'")
})

test_that(".lnk_log_recompute_finish writes a note in the same UPDATE as date_end (link#546)", {
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_recompute_finish(fake_conn(), cfg, "rid-1", "BT",
                              notes = "link#386 guard(override): x \u2014 link#546: y"))
  upd <- grep("UPDATE .*\\.log_recompute SET", sql, value = TRUE)
  expect_length(upd, 1L)
  expect_match(upd, "date_end = now\\(\\)")
  expect_match(upd, "notes = concat_ws\\('; ', notes, 'link#386 guard\\(override\\)")
  # No note leaves the row's notes untouched: concat_ws over NULLs is '', not NULL.
  for (n in list(NA_character_, "", "  ")) {
    sql <- capture_write(.lnk_log_recompute_finish(fake_conn(), cfg, "rid-1", "BT",
                                                   notes = n))
    expect_no_match(grep("UPDATE", sql, value = TRUE), "notes")
  }
})

test_that(".lnk_log_recompute_fail appends notes and never sets date_end", {
  # Three-state signal, same as the modelling log: date_end set -> success;
  # NULL + notes -> it ran and errored; NULL + no notes -> the process died.
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_recompute_fail(fake_conn(), cfg, "rid-1", "post-condition failed"))
  upd <- grep("UPDATE .*\\.log_recompute SET notes", sql, value = TRUE)
  expect_length(upd, 1L)
  expect_match(upd, "concat_ws")
  expect_no_match(upd, "date_end")
})


# --- .lnk_bcfp_log_current: the tunnel-free pin -----------------------------

# A ledger in the shape lnk_baseline_append() writes.
# Notes a snapshot that loaded the reference views writes (link#446).
views_notes <- "manual snapshot via data-raw/snapshot_bcfp.sh; --with-bcfp-views; head_sha=x"

local_ledger <- function(rows, env = parent.frame()) {
  path <- withr::local_tempfile(fileext = ".csv", .local_envir = env)
  writeLines(c(paste(names(cols_baseline), collapse = ","), rows), path)
  withr::local_envvar(LNK_BCFP_BASELINE = path, .local_envir = env)
  path
}

test_that(".lnk_bcfp_log_ledger reads this host's latest model_version", {
  withr::local_envvar(LNK_HOST_ALIAS = "m1")
  local_ledger(c(
    paste0("2026-08-01 10:00,m1,snapshot-20260801,n/a,,v0.7.15-40-gaaaaaaa,2026-08-01T00:00:00Z,", views_notes),
    paste0("2026-08-31 14:50,m1,snapshot-20260831,n/a,,v0.7.15-47-ga702229,2026-08-19T04:31:37Z,", views_notes)))
  out <- .lnk_bcfp_log_ledger()
  expect_identical(out$model_version, "v0.7.15-47-ga702229")
})

test_that(".lnk_bcfp_log_ledger leaves model_run_id NA rather than inventing one", {
  # log.json carries no model_run_id — lnk_bucket_log() requires only
  # model_version, date_completed, head_sha — so lnk_baseline_append() writes
  # "". Honest absence beats a fabricated id.
  withr::local_envvar(LNK_HOST_ALIAS = "m1")
  local_ledger(
    paste0("2026-08-31 14:50,m1,snapshot-20260831,n/a,,v0.7.15-47-ga702229,2026-08-19T04:31:37Z,", views_notes))
  out <- .lnk_bcfp_log_ledger()
  expect_true(is.na(out$model_run_id))
})

test_that(".lnk_bcfp_log_ledger carries a model_run_id when the ledger has one", {
  withr::local_envvar(LNK_HOST_ALIAS = "m4")
  local_ledger(
    paste0("2026-05-03 14:23,m4,snapshot-20260503,fresh_default,120,v0.7.14-113-ga7373af,2026-04-28T23:17:00Z,", views_notes))
  out <- .lnk_bcfp_log_ledger()
  expect_identical(out$model_run_id, 120L)
})

test_that(".lnk_bcfp_log_ledger is scoped to THIS host", {
  # Each host snapshots into its own local Postgres, so another host's stamp
  # says nothing about what this one loaded.
  withr::local_envvar(LNK_HOST_ALIAS = "m1")
  local_ledger(
    paste0("2026-08-31 14:50,cypher-job1,snapshot-20260831,n/a,,v0.7.15-47-ga702229,2026-08-19T04:31:37Z,", views_notes))
  expect_null(.lnk_bcfp_log_ledger())
})

test_that(".lnk_bcfp_log_ledger returns NULL when the ledger is absent", {
  withr::local_envvar(LNK_BCFP_BASELINE = file.path(tempdir(), "no-such.csv"))
  expect_null(.lnk_bcfp_log_ledger())
})

test_that(".lnk_bcfp_log_current prefers the DB when bcfishpass.log is reachable", {
  # Tier 1 carries model_run_id, which the ledger cannot. It must win.
  withr::local_envvar(LNK_HOST_ALIAS = "m1")
  local_ledger(
    paste0("2026-08-31 14:50,m1,snapshot-20260831,n/a,,LEDGER-VERSION,2026-08-19T04:31:37Z,", views_notes))
  out <- testthat::with_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) {
      if (grepl("information_schema", statement)) return(data.frame(x = 1L))
      data.frame(model_run_id = 999L, model_version = "DB-VERSION",
                 date_completed = as.POSIXct("2026-10-28 04:44:44", tz = "UTC"))
    },
    .package = "DBI",
    .lnk_bcfp_log_current(fake_conn()))
  expect_identical(out$model_version, "DB-VERSION")
  expect_identical(out$model_run_id, 999L)
  expect_identical(format(out$date_completed, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
                   "2026-10-28T04:44:44Z")
})

test_that(".lnk_bcfp_log_current's db tier reads LINEAR builds by completion (link#266)", {
  # bcfishpass.log holds LINEAR and LATERAL rows (smnorris/bcfishpass@3bd2824);
  # the newest model_run_id need not be the newest linear build.
  seen <- character(0)
  testthat::with_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) {
      seen <<- c(seen, statement)
      if (grepl("information_schema", statement)) return(data.frame(x = 1L))
      data.frame(model_run_id = 1L, model_version = "v",
                 date_completed = as.POSIXct("2026-10-28", tz = "UTC"))
    },
    .package = "DBI",
    .lnk_bcfp_log_current(fake_conn()))
  q <- seen[grepl("FROM bcfishpass.log", seen)]
  expect_length(q, 1L)
  expect_match(q, "model_type = 'LINEAR'", fixed = TRUE)
  expect_match(q, "ORDER BY date_completed DESC NULLS LAST, model_run_id DESC", fixed = TRUE)
  # Read in the server's zone, not this session's (RPostgres sets the session to UTC).
  expect_match(q, "AT TIME ZONE", fixed = TRUE)
  expect_match(q, "reset_val", fixed = TRUE)
})

test_that(".lnk_bcfp_log_ledger skips rows that loaded no views (link#446)", {
  # m1's ledger on 2026-11-02: the newest row was csv-sync-20261031, which
  # loads no view, so the pin named v0.7.15-51 while the views were -50.
  withr::local_envvar(LNK_HOST_ALIAS = "m1")
  local_ledger(c(
    paste0("2026-10-23 00:52,m1,snapshot-20261023,n/a,,v0.7.15-50-g620dbe4,",
           "2026-10-21T04:33:41Z,manual snapshot via data-raw/snapshot_bcfp.sh; ",
           "--with-bcfp-views; head_sha=620dbe4"),
    paste0("2026-10-31 12:21,m1,csv-sync-20261031,n/a,,v0.7.15-51-g3bd2824,",
           "2026-10-28T04:44:44Z,auto-append by csv-sync; head_sha=3bd2824; REVIEW")))
  out <- .lnk_bcfp_log_ledger()
  expect_identical(out$model_version, "v0.7.15-50-g620dbe4")
  expect_identical(format(out$date_completed, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
                   "2026-10-21T04:33:41Z")
})

test_that(".lnk_bcfp_log_ledger skips a snapshot that loaded no views (link#446)", {
  # Every cloud host's prep runs snapshot_bcfp.sh without --with-bcfp-views:
  # it writes a snapshot- row, and loads no reference view.
  withr::local_envvar(LNK_HOST_ALIAS = "m1")
  local_ledger(c(
    paste0("2026-10-23 00:52,m1,snapshot-20261023,n/a,,v0.7.15-50-g620dbe4,",
           "2026-10-21T04:33:41Z,manual snapshot via data-raw/snapshot_bcfp.sh; ",
           "--with-bcfp-views; head_sha=620dbe4"),
    paste0("2026-11-02 02:52,m1,snapshot-20261102,n/a,,v0.7.15-51-g3bd2824,",
           "2026-10-28T04:44:44Z,manual snapshot via data-raw/snapshot_bcfp.sh; ",
           "head_sha=3bd2824")))
  expect_identical(.lnk_bcfp_log_ledger()$model_version, "v0.7.15-50-g620dbe4")
  # With only rows that loaded nothing, the ledger names nothing.
  local_ledger(paste0(
    "2026-10-31 12:21,m1,csv-sync-20261031,n/a,,v0.7.15-51-g3bd2824,",
    "2026-10-28T04:44:44Z,auto-append by csv-sync; head_sha=3bd2824"))
  expect_null(.lnk_bcfp_log_ledger())
})

test_that("the bcfp build date reaches log as a timestamptz (link#266)", {
  withr::local_envvar(LNK_BCFP_MODEL_VERSION = "v0.7.15-50-g620dbe4",
                      LNK_BCFP_DATE_COMPLETED = "2026-10-21T04:33:41Z")
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_run_start(fake_conn(), cfg, "PINE", "working_pine"))
  ins <- grep("INSERT INTO .*\\.log \\(", sql, value = TRUE)
  expect_match(ins, "bcfp_date_completed")
  expect_match(ins, "'2026-10-21T04:33:41Z'::timestamptz", fixed = TRUE)
  # And NULL, not a guess, when the tier carries no date.
  withr::local_envvar(LNK_BCFP_DATE_COMPLETED = "")
  sql <- capture_write(
    .lnk_log_run_start(fake_conn(), cfg, "PINE", "working_pine"))
  ins <- grep("INSERT INTO .*\\.log \\(", sql, value = TRUE)
  expect_no_match(ins, "::timestamptz", fixed = TRUE)
})

test_that(".lnk_instant_utc reads zoned ISO instants and refuses unzoned ones", {
  f <- function(x) format(.lnk_instant_utc(x), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  expect_identical(f("2026-10-21T04:33:41Z"), "2026-10-21T04:33:41Z")
  expect_identical(f("2026-10-20 21:33:41-07:00"), "2026-10-21T04:33:41Z")
  expect_identical(f("2026-10-21T04:33:41.5+0000"), "2026-10-21T04:33:41Z")
  expect_identical(f("2026-10-21 06:33:41+02"), "2026-10-21T04:33:41Z")
  expect_true(is.na(.lnk_instant_utc("2026-10-21 04:33:41")))
  expect_true(is.na(.lnk_instant_utc("2026-10-21")))
  expect_true(is.na(.lnk_instant_utc("")))
  expect_true(is.na(.lnk_instant_utc(NA)))
  expect_identical(f(as.POSIXct("2026-10-20 21:33:41", tz = "America/Vancouver")),
                   "2026-10-21T04:33:41Z")
})

test_that(".lnk_bcfp_log_current falls back to the ledger with no bcfishpass schema", {
  # The measured state of every study-area run: local docker fwapg holds ZERO
  # bcfishpass tables, so tier 1 returns NULL on every WSG. Before link#262
  # that left bcfp_model_version NULL on all 37 rows of the field run.
  withr::local_envvar(LNK_HOST_ALIAS = "m1")
  local_ledger(
    paste0("2026-08-31 14:50,m1,snapshot-20260831,n/a,,v0.7.15-47-ga702229,2026-08-19T04:31:37Z,", views_notes))
  out <- testthat::with_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) data.frame(),
    .package = "DBI",
    .lnk_bcfp_log_current(fake_conn()))
  expect_identical(out$model_version, "v0.7.15-47-ga702229")
})


# --- lnk_log_read -----------------------------------------------------------

capture_read_sql <- function(expr) {
  seen <- character()
  testthat::with_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) {
      seen <<- c(seen, statement)
      data.frame()
    },
    dbQuoteLiteral = function(conn, x, ...) {
      paste0("'", gsub("'", "''", as.character(x)), "'")
    },
    .package = "DBI",
    force(expr))
  seen
}

test_that("lnk_log_read reads <schema>.log by default", {
  cfg <- lnk_config("default")
  sql <- capture_read_sql(lnk_log_read(fake_conn(), cfg))
  expect_match(sql, sprintf("FROM %s\\.log", cfg$pipeline$schema))
  expect_match(sql, "DISTINCT ON \\(watershed_group_code\\)")
})

test_that("lnk_log_read(phase = 'recompute') reads log_recompute", {
  cfg <- lnk_config("default")
  sql <- capture_read_sql(lnk_log_read(fake_conn(), cfg, phase = "recompute"))
  expect_match(sql, sprintf("FROM %s\\.log_recompute", cfg$pipeline$schema))
})

test_that("lnk_log_read(run_uid=) filters on it", {
  cfg <- lnk_config("default")
  sql <- capture_read_sql(
    lnk_log_read(fake_conn(), cfg, run_uid = "20260901T120000-abcd1234"))
  expect_match(sql, "run_uid = '20260901T120000-abcd1234'")
})

test_that("lnk_log_read(run_uid=) overrides latest and returns every row", {
  # "Every row of a named run" is the acceptance criterion. DISTINCT ON would
  # return one row per WSG and silently hide a WSG re-run inside the same
  # dispatch — the case the identifier exists to make visible.
  cfg <- lnk_config("default")
  sql <- capture_read_sql(
    lnk_log_read(fake_conn(), cfg, run_uid = "uid-1", latest = TRUE))
  expect_no_match(sql, "DISTINCT ON")
})

test_that("lnk_log_read combines aoi and run_uid with AND", {
  cfg <- lnk_config("default")
  sql <- capture_read_sql(
    lnk_log_read(fake_conn(), cfg, aoi = "PINE", run_uid = "uid-1"))
  expect_match(sql, "watershed_group_code = 'PINE' AND run_uid = 'uid-1'")
})

test_that("lnk_log_read rejects a blank run_uid", {
  cfg <- lnk_config("default")
  expect_error(lnk_log_read(fake_conn(), cfg, run_uid = ""), "run_uid")
  expect_error(lnk_log_read(fake_conn(), cfg, run_uid = c("a", "b")), "run_uid")
})

test_that("lnk_log_read rejects an unknown phase", {
  cfg <- lnk_config("default")
  expect_error(lnk_log_read(fake_conn(), cfg, phase = "nonsense"))
})

test_that(".lnk_log_recompute_start defaults run_uid/run_label from the env", {
  # Regression for a bug an end-to-end run caught and the unit tests could not:
  # the env read was wired into lnk_pipeline_run() only, so the recompute row
  # landed with run_uid NULL and the model-vs-recompute join had nothing to
  # join on. The earlier tests passed the value explicitly and so never
  # exercised the default.
  withr::local_envvar(LNK_RUN_UID = "20260901T000000-fromenv",
                      LNK_RUN_LABEL = "label-from-env")
  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_recompute_start(fake_conn(), cfg, "PINE"), probe_rows = 1L)
  ins <- grep("INSERT INTO .*\\.log_recompute \\(", sql, value = TRUE)
  expect_match(ins, "20260901T000000-fromenv")
  expect_match(ins, "label-from-env")
})

test_that("model and recompute rows agree on run_uid from one env setting", {
  # The pair the whole design exists to make queryable: one export, both rows.
  withr::local_envvar(LNK_RUN_UID = "20260901T000000-shared")
  cfg <- lnk_config("default")
  model <- capture_write(
    .lnk_log_run_start(fake_conn(), cfg, "PINE", "working_pine",
                       run_uid = Sys.getenv("LNK_RUN_UID", NA_character_)))
  recomp <- capture_write(
    .lnk_log_recompute_start(fake_conn(), cfg, "PINE"), probe_rows = 1L)
  expect_match(grep("INSERT INTO .*\\.log \\(", model, value = TRUE),
               "20260901T000000-shared")
  expect_match(grep("INSERT INTO .*\\.log_recompute \\(", recomp, value = TRUE),
               "20260901T000000-shared")
})

test_that(".lnk_bcfp_log_current tier 0 reads LNK_BCFP_MODEL_VERSION", {
  # A cloud host's own ledger rows load no views (link#446), so without this
  # every cloud row lands unpinned. Same shape as the FWAPG_GIT_SHA export.
  withr::local_envvar(LNK_BCFP_MODEL_VERSION = "v0.7.15-47-ga702229",
                      LNK_HOST_ALIAS = "cypher-job1")
  out <- .lnk_bcfp_log_current(fake_conn())
  expect_identical(out$model_version, "v0.7.15-47-ga702229")
  expect_identical(out$source, "env")
})

test_that("bcfp_pin_source records which tier answered", {
  # So "not pinned" is distinguishable from "pinned, from the ledger" without
  # inferring it from a NULL model_run_id.
  withr::local_envvar(LNK_HOST_ALIAS = "m1", LNK_BCFP_MODEL_VERSION = "")
  local_ledger(
    paste0("2026-08-31 14:50,m1,snapshot-20260831,n/a,,v0.7.15-47-ga702229,",
           "2026-08-19T04:31:37Z,manual snapshot via data-raw/snapshot_bcfp.sh; ",
           "--with-bcfp-views; head_sha=x"))
  expect_identical(.lnk_bcfp_log_ledger()$source, "ledger")

  cfg <- lnk_config("default")
  sql <- capture_write(
    .lnk_log_run_start(fake_conn(), cfg, "PINE", "working_pine"))
  ins <- grep("INSERT INTO .*\\.log \\(", sql, value = TRUE)
  expect_match(ins, "bcfp_pin_source")
})

test_that("both log tables carry the new code-identity columns (link#264)", {
  # BOTH tables, asserted together. link#262's most expensive defect was a
  # value wired into one write path only -- every unit test passed it
  # explicitly, so the gap was invisible until an end-to-end run landed a NULL.
  sql <- capture_ddl(.lnk_log_create_tables(NULL, "s"))
  for (tbl in c("log", "log_recompute")) {
    ddl <- grep(sprintf("CREATE TABLE IF NOT EXISTS s\\.%s \\(", tbl),
                sql, value = TRUE)
    expect_length(ddl, 1L)
    expect_match(ddl, "bcfishobs_sha")
    expect_match(ddl, "fresh_sha_source")
  }

  # And the ALTER path, which is what an EXISTING fresh.log takes -- the 39
  # rows already in the table are reached by ADD COLUMN, never by CREATE.
  for (col in c("bcfishobs_sha", "fresh_sha_source")) {
    for (tbl in c("log", "log_recompute")) {
      expect_gt(length(grep(sprintf(
        "ALTER TABLE s\\.%s ADD COLUMN IF NOT EXISTS %s ", tbl, col), sql)), 0L)
    }
  }
})

test_that("both INSERT paths write fresh_sha_source, and bcfishobs_sha as NULL", {
  # bcfishobs_sha is retired (link#451): the column is still written, so the
  # INSERT keeps log's shape, but as NULL whatever BCFISHOBS_GIT_SHA holds.
  withr::local_envvar(BCFISHOBS_GIT_SHA = "bcfishobs264",
                      FRESH_GIT_SHA = "freshsha264", FRESH_GIT_DIRTY = "")
  cfg <- lnk_config("default")

  model <- capture_write(
    .lnk_log_run_start(fake_conn(), cfg, "PINE", "working_pine"))
  ins <- grep("INSERT INTO .*\\.log \\(", model, value = TRUE)
  expect_match(ins, "bcfishobs_sha")
  expect_no_match(ins, "bcfishobs264", fixed = TRUE)
  expect_match(ins, "fresh_sha_source")
  # The tier that answered, recorded rather than inferred from a NULL.
  expect_match(ins, "'env'")

  recomp <- capture_write(
    .lnk_log_recompute_start(fake_conn(), cfg, "PINE"), probe_rows = 1L)
  ins_rc <- grep("INSERT INTO .*\\.log_recompute \\(", recomp, value = TRUE)
  expect_match(ins_rc, "bcfishobs_sha")
  expect_no_match(ins_rc, "bcfishobs264", fixed = TRUE)
  expect_match(ins_rc, "fresh_sha_source")
})

test_that("log_input stores NULL, not -1, for a never-analyzed table", {
  # PG14+ uses reltuples = -1 for "never analyzed". Stored raw it became a
  # row count of -1 on bcfishobs.observations (1 of 429 rows). -1 is unknown,
  # not a quantity, and row_count_estimated must not claim a method for a
  # count that does not exist.
  sql <- capture_write(
    .lnk_log_inputs(fake_conn(), "s", "run-1", "PINE"))
  ins <- grep("INSERT INTO s\\.log_input", sql, value = TRUE)
  expect_length(ins, 1L)
  expect_match(ins, "nullif\\(c\\.reltuples, -1\\)::bigint")
  expect_match(ins, "CASE WHEN nullif\\(c\\.reltuples, -1\\) IS NULL THEN NULL")
  # Premise: the bare form is gone, not merely accompanied by the guarded one.
  expect_false(grepl("[^)]c\\.reltuples::bigint", ins))
})

test_that("log_recompute is created before its indexes are", {
  # An intermediate state during this work had log_recompute's indexes in the
  # idx vector while the table did not yet exist, which makes
  # .lnk_log_create_tables() throw -- and it is called from the LOUD
  # .lnk_log_run_start(), i.e. every run dies at second one.
  sql <- capture_ddl(.lnk_log_create_tables(NULL, "s"))
  create <- grep("CREATE TABLE IF NOT EXISTS s\\.log_recompute", sql)
  index <- grep("CREATE INDEX IF NOT EXISTS log_rc_", sql)
  expect_gt(length(create), 0L)
  expect_gt(length(index), 0L)
  expect_lt(max(create), min(index))
})

# --- config_hash across an extends chain (#282) ------------------------------

# Two-bundle chain under `root`: base (full) + leaf (extends base).
write_chain <- function(root, base_break_order = c("a", "b")) {
  base <- file.path(root, "base")
  leaf <- file.path(root, "leaf")
  dir.create(base)
  dir.create(leaf)
  yaml::write_yaml(list(BT = list()), file.path(base, "rules.yaml"))
  utils::write.csv(data.frame(species = "BT"), file.path(base, "dims.csv"),
                   row.names = FALSE)
  utils::write.csv(data.frame(species_code = "BT"),
                   file.path(base, "params.csv"), row.names = FALSE)
  utils::write.csv(data.frame(species_code = "BT", x = 1),
                   file.path(leaf, "th.csv"), row.names = FALSE)
  yaml::write_yaml(list(
    name = "base", rules = "rules.yaml", dimensions = "dims.csv",
    files = list(parameters_fresh = list(path = "params.csv")),
    pipeline = list(break_order = base_break_order),
    provenance = list(params.csv = list(checksum = "sha256:x"))),
    file.path(base, "config.yaml"))
  yaml::write_yaml(list(
    name = "leaf", extends = "../base",
    files = list(parameters_habitat_thresholds = list(path = "th.csv"))),
    file.path(leaf, "config.yaml"))
  leaf
}

test_that(".lnk_config_hash of an extends bundle does not depend on install path", {
  # Inherited files used to be named by absolute path, so the same bundle
  # hashed differently on every host.
  root1 <- withr::local_tempdir()
  root2 <- withr::local_tempdir()
  h <- vapply(c(root1, root2), function(root) {
    leaf <- write_chain(root)
    withr::with_dir(root, .lnk_config_hash(lnk_config(leaf)))
  }, character(1))
  expect_identical(unname(h[1]), unname(h[2]))
})

test_that(".lnk_config_hash of an extends bundle sees the parent's config.yaml", {
  # break_order is inherited, so a parent change changes the child's output.
  # One root, so nothing but the parent's config.yaml differs between hashes.
  root <- withr::local_tempdir()
  leaf <- write_chain(root, c("a", "b"))
  h1 <- withr::with_dir(root, .lnk_config_hash(lnk_config(leaf)))
  base_cfg <- file.path(root, "base", "config.yaml")
  m <- yaml::read_yaml(base_cfg)
  m$pipeline$break_order <- c("b", "a")
  yaml::write_yaml(m, base_cfg)
  h2 <- withr::with_dir(root, .lnk_config_hash(lnk_config(leaf)))
  expect_false(identical(h1, h2))
})

test_that(".lnk_config_hash covers fresh's thresholds when the bundle has none", {
  # Otherwise a fresh upgrade that moves a threshold leaves the hash alone and
  # log_parameters_habitat_thresholds keeps the first values it saw.
  cfg <- lnk_config("default")
  cfg$files$parameters_habitat_thresholds <- NULL
  fake <- withr::local_tempfile(fileext = ".csv")
  writeLines("species_code,rear_gradient_max\nCH,0.0549", fake)
  local_mocked_bindings(.lnk_habitat_thresholds_csv = function(cfg) fake)
  h1 <- .lnk_config_hash(cfg)
  writeLines("species_code,rear_gradient_max\nCH,0.0321", fake)
  h2 <- .lnk_config_hash(cfg)
  expect_false(identical(h1, h2))
})

test_that(".lnk_config_hash ignores the fallback when the bundle declares its own", {
  cfg <- lnk_config("default")
  local_mocked_bindings(.lnk_habitat_thresholds_csv = function(cfg) {
    stop("fallback consulted for a bundle that declares its own")
  })
  expect_match(.lnk_config_hash(cfg), "^sha256:")
})

test_that(".lnk_config_hash covers fresh's method table when the bundle has none", {
  # #286: a fresh upgrade that moves a group to mad must move the hash.
  cfg <- lnk_config("default")
  cfg$files$parameters_habitat_method <- NULL
  fake <- withr::local_tempfile(fileext = ".csv")
  writeLines("watershed_group_code,model\nADMS,cw", fake)
  local_mocked_bindings(.lnk_habitat_method_csv = function(cfg) fake)
  h1 <- .lnk_config_hash(cfg)
  writeLines("watershed_group_code,model\nADMS,mad", fake)
  h2 <- .lnk_config_hash(cfg)
  expect_false(identical(h1, h2))
})

test_that(".lnk_config_hash ignores the method fallback when the bundle declares one", {
  cfg <- lnk_config("default")
  local_mocked_bindings(.lnk_habitat_method_csv = function(cfg) {
    stop("fallback consulted for a bundle that declares its own")
  })
  expect_match(.lnk_config_hash(cfg), "^sha256:")
})

test_that(".lnk_config_hash moves when a bundle's own method table moves", {
  cfg <- lnk_config("default")
  own <- withr::local_tempfile(fileext = ".csv")
  writeLines("watershed_group_code,model\nADMS,cw", own)
  cfg$files$parameters_habitat_method <- list(path = own)
  h1 <- .lnk_config_hash(cfg)
  writeLines("watershed_group_code,model\nADMS,mad", own)
  h2 <- .lnk_config_hash(cfg)
  expect_false(identical(h1, h2))
})

test_that(".lnk_config_hash does not depend on the host's collation locale", {
  # Byte order, not LC_COLLATE: en_US and C sort `user_barriers_definite.csv`
  # and `user_barriers_definite_control.csv` in opposite orders.
  cfg <- lnk_config("default")
  h_c <- withr::with_collate("C", .lnk_config_hash(cfg))
  h_en <- tryCatch(withr::with_collate("en_US.UTF-8", .lnk_config_hash(cfg)),
                   warning = function(w) NA_character_)
  skip_if(is.na(h_en), "en_US.UTF-8 collation not available on this host")
  expect_identical(h_c, h_en)
})

test_that(".lnk_log_specs names every table .lnk_log_create_tables builds", {
  # One list, read by the DDL and by schema_consolidate.R (link#354): a log
  # table missing from it would be consolidated as a persist table, and its
  # history deleted by group.
  sql <- capture_ddl(.lnk_log_create_tables(NULL, "s"))
  built <- sub("^CREATE TABLE IF NOT EXISTS s\\.(\\w+) .*", "\\1",
               grep("^CREATE TABLE IF NOT EXISTS", sql, value = TRUE))
  expect_setequal(names(.lnk_log_specs()), built)
  expect_identical(names(.lnk_log_specs()),
                   unname(vapply(.lnk_log_specs(), `[[`, character(1), "table")))
})

test_that("no log table's primary key includes watershed_group_code", {
  # What lets schema_consolidate.R replace log rows by key and keep a group's
  # earlier builds: one key value is one build, not one group (link#354).
  for (s in .lnk_log_specs()) {
    expect_true(length(s$pk) > 0L && all(s$pk %in% names(s$cols)),
                info = s$table)
    expect_false("watershed_group_code" %in% s$pk, info = s$table)
  }
})

test_that("an existing log_dimensions gains residence by ADD COLUMN (#189)", {
  expect_true("residence" %in% names(.lnk_cols_log_dimensions()))
  sql <- capture_ddl(.lnk_log_create_tables(NULL, "s"))
  pat <- "ALTER TABLE s\\.log_dimensions ADD COLUMN IF NOT EXISTS residence text"
  expect_gt(length(grep(pat, sql)), 0L)
})

test_that("no column a log snapshot table is built from is a reserved word (#341, DB)", {
  # The DDL writes column names unquoted: a dictionary row named `column`
  # failed lnk_persist_init() on a new schema.
  conn <- skip_if_no_db()
  reserved <- DBI::dbGetQuery(conn,
    "SELECT word FROM pg_get_keywords() WHERE catcode = 'R'")$word
  cols <- unlist(lapply(.lnk_log_specs(), function(s) names(s$cols)))
  expect_length(intersect(tolower(cols), reserved), 0L)
})
