# lnk_config returns a manifest-only object: paths, file declarations,
# pipeline knobs, and provenance. Tabular data is materialized via
# lnk_load_overrides() and tested separately.

test_that("lnk_config rejects invalid input", {
  expect_error(lnk_config(NULL), "single string")
  expect_error(lnk_config(c("a", "b")), "single string")
  expect_error(lnk_config(123), "single string")
})

test_that("lnk_config errors when bundle not found", {
  expect_error(
    lnk_config("definitely_not_a_real_config"),
    "No config bundle found"
  )
})

test_that("lnk_config loads the bundled bcfishpass manifest", {
  cfg <- lnk_config("bcfishpass")

  expect_s3_class(cfg, "lnk_config")
  expect_equal(cfg$name, "bcfishpass")
  expect_true(dir.exists(cfg$dir))

  # Top-level path slots
  expect_true(file.exists(cfg$rules))
  expect_true(file.exists(cfg$dimensions))

  # Manifest-only: no data frames in the result
  expect_null(cfg$overrides)
  expect_null(cfg$habitat_classification)
  expect_null(cfg$observation_exclusions)

  # files: declared entries — each is a list with a resolved path
  expect_type(cfg$files, "list")
  expect_true(length(cfg$files) > 0L)
  for (entry in cfg$files) {
    expect_true("path" %in% names(entry))
    expect_true(file.exists(entry$path))
  }

  # crate-registered entries declare canonical_schema
  expect_true(
    "user_habitat_classification" %in% names(cfg$files))
  expect_equal(
    cfg$files$user_habitat_classification$canonical_schema,
    "bcfp/user_habitat_classification")

  # Pipeline section parsed from manifest
  expect_type(cfg$pipeline, "list")
  expect_true("break_order" %in% names(cfg$pipeline))

  # Species parsed from rules.yaml top-level keys
  expect_type(cfg$species, "character")
  expect_true(length(cfg$species) > 0L)
})

test_that("lnk_config does not shadow bundled names with local directories", {
  # Regression: bare names must resolve to bundled configs even if a
  # directory of the same name exists in the current working directory.
  tmp_parent <- withr::local_tempdir()
  dir.create(file.path(tmp_parent, "bcfishpass"))
  yaml::write_yaml(
    list(name = "decoy",
         rules = "r.yaml",
         dimensions = "d.csv",
         files = list(parameters_fresh = list(path = "p.csv"))),
    file.path(tmp_parent, "bcfishpass", "config.yaml")
  )

  withr::with_dir(tmp_parent, {
    cfg <- lnk_config("bcfishpass")
    expect_equal(cfg$name, "bcfishpass")
    expect_false(grepl(normalizePath(tmp_parent), cfg$dir, fixed = TRUE))
  })
})

test_that("lnk_config errors on path that does not exist", {
  expect_error(
    lnk_config("./no/such/directory"),
    "No config directory found at path"
  )
})

test_that("lnk_config accepts a custom path", {
  bundled <- system.file("extdata", "configs", "bcfishpass", package = "link")
  cfg <- lnk_config(bundled)

  expect_s3_class(cfg, "lnk_config")
  expect_equal(cfg$name, "bcfishpass")
})

test_that("lnk_config prints a readable summary", {
  cfg <- lnk_config("bcfishpass")
  out <- capture.output(print(cfg))

  expect_match(out[1], "^<lnk_config> bcfishpass")
  expect_true(any(grepl("rules:", out)))
  expect_true(any(grepl("files:", out)))
  expect_true(any(grepl("via crate", out)))
})

test_that("lnk_config errors on missing manifest", {
  tmp <- withr::local_tempdir()
  expect_error(lnk_config(tmp), "config.yaml not found")
})

test_that("lnk_config errors on manifest missing required keys", {
  tmp <- withr::local_tempdir()
  yaml::write_yaml(list(description = "no name"),
    file.path(tmp, "config.yaml"))

  expect_error(lnk_config(tmp), "missing required keys.*name")
})

test_that("lnk_config errors on manifest referencing missing rules file", {
  tmp <- withr::local_tempdir()
  yaml::write_yaml(
    list(
      name = "x",
      rules = "rules.yaml",
      dimensions = "dims.csv",
      files = list(parameters_fresh = list(path = "params.csv"))
    ),
    file.path(tmp, "config.yaml")
  )
  expect_error(lnk_config(tmp), "rules.*references missing file")
})

test_that("lnk_config errors when a files entry is missing path", {
  tmp <- withr::local_tempdir()
  yaml::write_yaml(list(name = "x"), file.path(tmp, "rules.yaml"))
  write.csv(data.frame(a = 1), file.path(tmp, "dims.csv"),
    row.names = FALSE)
  yaml::write_yaml(
    list(
      name = "x",
      rules = "rules.yaml",
      dimensions = "dims.csv",
      files = list(orphan = list(canonical_schema = "bcfp/foo"))
    ),
    file.path(tmp, "config.yaml")
  )
  expect_error(lnk_config(tmp), "missing required.*path")
})

test_that("lnk_config errors when a files entry path is missing", {
  tmp <- withr::local_tempdir()
  yaml::write_yaml(list(name = "x"), file.path(tmp, "rules.yaml"))
  write.csv(data.frame(a = 1), file.path(tmp, "dims.csv"),
    row.names = FALSE)
  yaml::write_yaml(
    list(
      name = "x",
      rules = "rules.yaml",
      dimensions = "dims.csv",
      files = list(absent = list(path = "nope.csv"))
    ),
    file.path(tmp, "config.yaml")
  )
  expect_error(lnk_config(tmp),
    "files\\$absent\\$path.*references missing file")
})

# -- extends: resolver -------------------------------------------------------

test_that("lnk_config resolves extends: by merging child onto parent", {
  parent_dir <- withr::local_tempdir()
  yaml::write_yaml(list(name = "parent"),
    file.path(parent_dir, "rules.yaml"))
  write.csv(data.frame(a = 1), file.path(parent_dir, "dims.csv"),
    row.names = FALSE)
  write.csv(data.frame(a = 1), file.path(parent_dir, "params.csv"),
    row.names = FALSE)
  yaml::write_yaml(
    list(
      name = "parent",
      rules = "rules.yaml",
      dimensions = "dims.csv",
      files = list(
        parameters_fresh = list(path = "params.csv"),
        from_parent = list(path = "params.csv")
      ),
      pipeline = list(break_order = c("a", "b"))
    ),
    file.path(parent_dir, "config.yaml")
  )

  child_dir <- withr::local_tempdir()
  write.csv(data.frame(b = 2), file.path(child_dir, "child_only.csv"),
    row.names = FALSE)
  yaml::write_yaml(
    list(
      name = "child",
      extends = parent_dir,
      files = list(
        from_child = list(path = "child_only.csv")
      ),
      pipeline = list(cluster = list(three_phase = TRUE))
    ),
    file.path(child_dir, "config.yaml")
  )

  cfg <- lnk_config(child_dir)
  expect_equal(cfg$name, "child")
  # Inherited files
  expect_true("parameters_fresh" %in% names(cfg$files))
  expect_true("from_parent" %in% names(cfg$files))
  # Inherited rules path resolves against parent dir
  expect_true(file.exists(cfg$rules))
  # Child added a file
  expect_true("from_child" %in% names(cfg$files))
  # Pipeline merged: parent's break_order + child's cluster
  expect_equal(cfg$pipeline$break_order, c("a", "b"))
  expect_equal(cfg$pipeline$cluster$three_phase, TRUE)
})

test_that("lnk_config detects circular extends chains", {
  a_dir <- withr::local_tempdir()
  b_dir <- withr::local_tempdir()
  yaml::write_yaml(list(name = "a", extends = b_dir),
    file.path(a_dir, "config.yaml"))
  yaml::write_yaml(list(name = "b", extends = a_dir),
    file.path(b_dir, "config.yaml"))
  expect_error(lnk_config(a_dir), "Circular `extends:` chain")
})

# -- provenance parsing ------------------------------------------------------

test_that("bundled bcfishpass config exposes a provenance block", {
  cfg <- lnk_config("bcfishpass")
  expect_type(cfg$provenance, "list")
  expect_gt(length(cfg$provenance), 0L)
  for (entry in cfg$provenance) {
    expect_true("checksum" %in% names(entry))
    expect_match(entry$checksum, "^sha256:[0-9a-f]{64}$")
  }
})

test_that("bundled default config exposes a provenance block", {
  cfg <- lnk_config("default")
  expect_type(cfg$provenance, "list")
  expect_gt(length(cfg$provenance), 0L)
})

test_that("cfg$provenance is NULL when manifest omits the block", {
  tmp <- withr::local_tempdir()
  yaml::write_yaml(list(name = "x"), file.path(tmp, "rules.yaml"))
  write.csv(data.frame(a = 1), file.path(tmp, "dims.csv"),
    row.names = FALSE)
  write.csv(data.frame(a = 1), file.path(tmp, "params.csv"),
    row.names = FALSE)
  yaml::write_yaml(
    list(
      name = "x",
      rules = "rules.yaml",
      dimensions = "dims.csv",
      files = list(parameters_fresh = list(path = "params.csv"))
    ),
    file.path(tmp, "config.yaml")
  )
  cfg <- lnk_config(tmp)
  expect_null(cfg$provenance)
})

# -- habitat thresholds path (#282) -------------------------------------------

test_that(".lnk_habitat_thresholds_csv returns the bundle's own CSV when declared", {
  cfg <- structure(list(
    name = "stub",
    files = list(parameters_habitat_thresholds = list(path = "/x/thresholds.csv"))
  ), class = c("lnk_config", "list"))
  expect_silent(p <- .lnk_habitat_thresholds_csv(cfg))
  expect_identical(p, "/x/thresholds.csv")
})

test_that(".lnk_habitat_thresholds_csv falls back to fresh's copy, loudly", {
  skip_if_not_installed("fresh")
  cfg <- structure(list(name = "stub", files = list()),
                   class = c("lnk_config", "list"))
  expect_message(p <- .lnk_habitat_thresholds_csv(cfg),
                 "declares no files\\$parameters_habitat_thresholds")
  expect_identical(p, system.file("extdata", "parameters_habitat_thresholds.csv",
                                  package = "fresh"))
})

# -- habitat model per watershed group (#299) ---------------------------------

test_that(".lnk_wsg_model resolves each group, unlisted groups on cw", {
  skip_if_not_installed("fresh")
  pm <- data.frame(watershed_group_code = c("ADMS", "BULK"),
                   model = c("mad", "cw"), stringsAsFactors = FALSE)
  expect_identical(.lnk_wsg_model(pm, c("BULK", "ADMS", "ZZZZ")),
                   c("cw", "mad", "cw"))
})

test_that(".lnk_wsg_model rejects a model other than cw or mad", {
  skip_if_not_installed("fresh")
  pm <- data.frame(watershed_group_code = "ADMS", model = "MAD")
  expect_error(.lnk_wsg_model(pm, "ADMS"), "must be \"cw\" or \"mad\"")
})

test_that(".lnk_habitat_method_read keeps a group coded NA as a code", {
  csv <- withr::local_tempfile(fileext = ".csv")
  writeLines("watershed_group_code,model\nNA,mad", csv)
  pm <- .lnk_habitat_method_read(csv)
  expect_identical(pm$watershed_group_code, "NA")
  skip_if_not_installed("fresh")
  expect_identical(.lnk_wsg_model(pm, "NA"), "mad")
})

# -- default_tuned: the first shipped thin bundle (#282) ----------------------

test_that("default_tuned extends default with its own thresholds, method, dimensions and rules", {
  cfg <- lnk_config("default_tuned")
  def <- lnk_config("default")

  expect_identical(cfg$extends, "default")
  expect_identical(cfg$chain, c(cfg$dir, def$dir))
  expect_identical(cfg$pipeline$schema, "fresh_default_tuned")
  # Its own thresholds, method table, dimensions and rules (link#480);
  # everything else inherited from default.
  for (k in c("parameters_habitat_thresholds", "parameters_habitat_method")) {
    expect_identical(cfg$files[[k]]$path, file.path(cfg$dir, paste0(k, ".csv")), info = k)
  }
  expect_identical(cfg$files$parameters_fresh$path,
                   def$files$parameters_fresh$path)
  expect_identical(cfg$rules, file.path(cfg$dir, "rules.yaml"))
  expect_identical(cfg$dimensions, file.path(cfg$dir, "dimensions.csv"))
  expect_identical(cfg$pipeline$break_order, def$pipeline$break_order)
  expect_setequal(names(cfg$files), names(def$files))
})

test_that("default_tuned's dimensions are default's but for chinook's near-river scope", {
  rd <- function(p) utils::read.csv(p, check.names = FALSE, stringsAsFactors = FALSE)
  tuned <- rd(lnk_config("default_tuned")$dimensions)
  def <- rd(lnk_config("default")$dimensions)
  expect_identical(names(tuned), names(def))
  expect_identical(tuned$rear_near_river[tuned$species == "CH"], "both")
  def$rear_near_river[def$species == "CH"] <- "both"
  expect_identical(tuned, def)
})

test_that("default_tuned puts every group of the presence table on mad", {
  # An unlisted group falls back to cw, so a group missing here would run the
  # published MAD floors through width minima nobody tuned (link#480).
  cfg <- lnk_config("default_tuned")
  pm <- .lnk_habitat_method_read(cfg$files$parameters_habitat_method$path)
  pres <- utils::read.csv(lnk_config("default")$files$wsg_species_presence$path,
                          check.names = FALSE, stringsAsFactors = FALSE)
  expect_setequal(pm$watershed_group_code, unique(pres$watershed_group_code))
  expect_true(all(pm$model == "mad"))
  skip_if_not_installed("fresh")
  models <- vapply(unique(pres$watershed_group_code),
                   function(w) .lnk_wsg_model(pm, w), character(1))
  expect_true(all(models == "mad"))
})

# -- default_mad: default on mad in every group (#389) -------------------------

test_that("default_mad is default on mad everywhere, on wet's filled discharge", {
  cfg <- lnk_config("default_mad")
  def <- lnk_config("default")
  expect_identical(cfg$extends, "default")
  expect_identical(cfg$pipeline$schema, "fresh_default_mad")
  expect_identical(.lnk_discharge_source(cfg), "wet")
  expect_true(.lnk_discharge_fill(cfg))
  # Only the method table is its own.
  own <- "parameters_habitat_method"
  expect_identical(cfg$files[[own]]$path,
                   file.path(cfg$dir, "parameters_habitat_method.csv"))
  expect_identical(cfg$files[setdiff(names(cfg$files), own)],
                   def$files[setdiff(names(def$files), own)])
  expect_identical(cfg$rules, def$rules)
  expect_identical(cfg$dimensions, def$dimensions)
  # Every group of the presence table on mad: an unlisted group falls back
  # to cw.
  pm <- .lnk_habitat_method_read(cfg$files$parameters_habitat_method$path)
  pres <- utils::read.csv(def$files$wsg_species_presence$path,
                          check.names = FALSE, stringsAsFactors = FALSE)
  expect_setequal(pm$watershed_group_code, unique(pres$watershed_group_code))
  expect_true(all(pm$model == "mad"))
  v <- lnk_config_verify(cfg)
  expect_false(any(v$byte_drift | v$shape_drift | v$missing))
  # The vocabulary names no size model: it shares default_tuned's tokens.
  expect_identical(lnk_vocabulary_resolve(cfg),
                   lnk_vocabulary_resolve(lnk_config("default_tuned")))
})

# -- default_tuned_xing: default_tuned with an outlet-drop rule (#630) --------

test_that("default_tuned_xing is default_tuned but for its barrier rules and schema", {
  cfg <- lnk_config("default_tuned_xing")
  tuned <- lnk_config("default_tuned")
  expect_identical(cfg$extends, "default_tuned")
  expect_identical(cfg$chain, c(cfg$dir, tuned$chain))
  expect_identical(cfg$pipeline$schema, "fresh_default_tuned_xing")
  expect_setequal(names(cfg$pipeline), names(tuned$pipeline))
  keys <- setdiff(names(tuned$pipeline), "schema")
  expect_identical(cfg$pipeline[keys], tuned$pipeline[keys])
  own <- "parameters_barrier_rules"
  expect_identical(cfg$files[[own]]$path,
                   file.path(cfg$dir, "parameters_barrier_rules.csv"))
  expect_setequal(names(cfg$files), names(tuned$files))
  others <- setdiff(names(tuned$files), own)
  expect_identical(cfg$files[others], tuned$files[others])
  expect_identical(cfg$rules, tuned$rules)
  expect_identical(cfg$dimensions, tuned$dimensions)
  expect_identical(cfg$species, tuned$species)
  v <- lnk_config_verify(cfg)
  expect_false(any(v$byte_drift | v$shape_drift | v$missing))
  # A barrier rule reaches no output token.
  expect_identical(lnk_vocabulary_resolve(cfg), lnk_vocabulary_resolve(tuned))
})

# -- default_xing: default with the same outlet-drop rule (#711) --------------

test_that("default_xing is default but for its barrier rules and schema", {
  cfg <- lnk_config("default_xing")
  base <- lnk_config("default")
  expect_identical(cfg$extends, "default")
  expect_identical(cfg$chain, c(cfg$dir, base$chain))
  expect_identical(cfg$pipeline$schema, "fresh_default_xing")
  expect_setequal(names(cfg$pipeline), names(base$pipeline))
  keys <- setdiff(names(base$pipeline), "schema")
  expect_identical(cfg$pipeline[keys], base$pipeline[keys])
  own <- "parameters_barrier_rules"
  expect_identical(cfg$files[[own]]$path,
                   file.path(cfg$dir, "parameters_barrier_rules.csv"))
  expect_setequal(names(cfg$files), names(base$files))
  others <- setdiff(names(base$files), own)
  expect_identical(cfg$files[others], base$files[others])
  expect_identical(cfg$rules, base$rules)
  expect_identical(cfg$dimensions, base$dimensions)
  expect_identical(cfg$species, base$species)
  v <- lnk_config_verify(cfg)
  expect_false(any(v$byte_drift | v$shape_drift | v$missing))
  # A barrier rule reaches no output token.
  expect_identical(lnk_vocabulary_resolve(cfg), lnk_vocabulary_resolve(base))
})

test_that("the two outlet-drop scenarios hold one rule set, byte for byte", {
  f <- vapply(c("default_xing", "default_tuned_xing"), function(b) {
    lnk_config(b)$files$parameters_barrier_rules$path
  }, character(1))
  expect_true(f[[1]] != f[[2]])
  expect_identical(unname(tools::md5sum(f[[1]])), unname(tools::md5sum(f[[2]])))
})

# -- default_tuned_parent: default_tuned on its parents' gradient (#540) ------

test_that("default_tuned_parent is default_tuned but for its gradient and schema", {
  cfg <- lnk_config("default_tuned_parent")
  tuned <- lnk_config("default_tuned")
  expect_identical(cfg$extends, "default_tuned")
  expect_identical(cfg$chain, c(cfg$dir, tuned$chain))
  expect_identical(cfg$pipeline$schema, "fresh_default_tuned_parent")
  expect_setequal(names(cfg$pipeline), c(names(tuned$pipeline), "gradient"))
  keys <- setdiff(names(tuned$pipeline), "schema")
  expect_identical(cfg$pipeline[keys], tuned$pipeline[keys])
  expect_identical(cfg$files, tuned$files)
  expect_identical(cfg$rules, tuned$rules)
  expect_identical(cfg$dimensions, tuned$dimensions)
  expect_identical(cfg$species, tuned$species)
  # The full build it is joined on is default_tuned's own schema, and the
  # parents default_minimal_mad's.
  expect_identical(cfg$pipeline$gradient$schema_full, tuned$pipeline$schema)
  p <- .lnk_gradient_parent(cfg)
  expect_identical(p$minimal_cfg$name, "default_minimal_mad")
  expect_identical(p$schema_minimal,
                   lnk_config("default_minimal_mad")$pipeline$schema)
  v <- lnk_config_verify(cfg)
  expect_false(any(v$byte_drift | v$shape_drift | v$missing))
})

# -- default_tuned_review: default_tuned_parent with WCT's tuned rule (#700) ---

test_that("default_tuned_review is default_tuned_parent but for its schema and one WCT cell", {
  cfg <- lnk_config("default_tuned_review")
  par <- lnk_config("default_tuned_parent")
  expect_identical(cfg$extends, "default_tuned_parent")
  expect_identical(cfg$chain, c(cfg$dir, par$chain))
  expect_identical(cfg$pipeline$schema, "fresh_default_tuned_review")
  expect_setequal(names(cfg$pipeline), names(par$pipeline))
  keys <- setdiff(names(par$pipeline), "schema")
  expect_identical(cfg$pipeline[keys], par$pipeline[keys])
  own <- "parameters_habitat_thresholds"
  expect_identical(cfg$files[[own]]$path,
                   file.path(cfg$dir, "parameters_habitat_thresholds.csv"))
  expect_setequal(names(cfg$files), names(par$files))
  others <- setdiff(names(par$files), own)
  expect_identical(cfg$files[others], par$files[others])
  expect_identical(cfg$rules, par$rules)
  expect_identical(cfg$dimensions, par$dimensions)
  expect_identical(cfg$species, par$species)
  v <- lnk_config_verify(cfg)
  expect_false(any(v$byte_drift | v$shape_drift | v$missing))

  # Read as text, so a cell written another way counts as moved.
  rd <- function(x) {
    utils::read.csv(x$files[[own]]$path, check.names = FALSE,
                    colClasses = "character", na.strings = character())
  }
  want <- rd(par)
  wct <- want$species_code == "WCT"
  # Its published minimum is the one the tuned bundles already carry, and so is
  # the open maximum since default's was opened (link#717).
  expect_identical(want$rear_mad_min[wct], "0.03")
  expect_identical(want$rear_gradient_max[wct], "0.0849")
  expect_identical(want$rear_mad_max[wct], "9999")
  want$rear_gradient_max[wct] <- "0.25"
  expect_identical(rd(cfg), want)
})

# -- default_minimal_mad: the minimal network on mad, wet filled (#598) --------

test_that("default_minimal_mad is default_minimal on mad, on wet's filled discharge", {
  cfg <- lnk_config("default_minimal_mad")
  m <- lnk_config("default_minimal")
  def <- lnk_config("default")
  # The first shipped bundle three deep.
  expect_identical(cfg$extends, "default_minimal")
  expect_identical(cfg$chain, c(cfg$dir, m$chain))
  expect_identical(cfg$pipeline$schema, "fresh_default_minimal_mad")
  expect_identical(.lnk_discharge_source(cfg), "wet")
  expect_true(.lnk_discharge_fill(cfg))
  # Its pipeline is default_minimal's plus the two discharge keys; the cuts
  # are default_minimal's.
  own_keys <- c("schema", "discharge_source", "discharge_fill")
  expect_setequal(names(cfg$pipeline),
                  c(names(m$pipeline), "discharge_source", "discharge_fill"))
  expect_identical(cfg$pipeline[setdiff(names(cfg$pipeline), own_keys)],
                   m$pipeline[setdiff(names(cfg$pipeline), own_keys)])
  expect_identical(.lnk_break_order(cfg), .lnk_break_order(m))
  # Only the method table is its own, a byte copy of default_mad's.
  own <- "parameters_habitat_method"
  expect_identical(cfg$files[[own]]$path,
                   file.path(cfg$dir, "parameters_habitat_method.csv"))
  expect_identical(cfg$files[setdiff(names(cfg$files), own)],
                   m$files[setdiff(names(m$files), own)])
  expect_identical(
    unname(tools::md5sum(cfg$files[[own]]$path)),
    unname(tools::md5sum(lnk_config("default_mad")$files[[own]]$path)))
  expect_identical(cfg$rules, def$rules)
  expect_identical(cfg$dimensions, def$dimensions)
  # Its provenance names its own copy, not default's inherited one.
  expect_identical(.lnk_provenance_path(cfg, "parameters_habitat_method.csv"),
                   file.path(cfg$dir, "parameters_habitat_method.csv"))
  # Every group of the presence table on mad: an unlisted group falls back
  # to cw.
  pm <- .lnk_habitat_method_read(cfg$files$parameters_habitat_method$path)
  pres <- utils::read.csv(def$files$wsg_species_presence$path,
                          check.names = FALSE, stringsAsFactors = FALSE)
  wsgs <- unique(pres$watershed_group_code)
  expect_setequal(pm$watershed_group_code, wsgs)
  expect_true(all(pm$model == "mad"))
  v <- lnk_config_verify(cfg)
  expect_false(any(v$byte_drift | v$shape_drift | v$missing))

  # What the bundle is for: the fill reaches every group, where on
  # default_minimal (every group on cw) it reaches none.
  skip_if_not_installed("fresh")
  expect_false(.lnk_discharge_read_rules(cfg))
  expect_true(all(vapply(wsgs, function(w) .lnk_discharge_fill_applied(cfg, w),
                         logical(1))))
  m_fill <- m
  m_fill$pipeline$discharge_fill <- TRUE
  expect_false(any(vapply(wsgs, function(w) .lnk_discharge_fill_applied(m_fill, w),
                          logical(1))))
})

# -- default_minimal: the same model on a minimal network (#415) --------------

test_that("default_minimal extends default and overrides only schema and cuts", {
  cfg <- lnk_config("default_minimal")
  def <- lnk_config("default")

  expect_identical(cfg$extends, "default")
  expect_identical(cfg$chain, c(cfg$dir, def$dir))
  expect_identical(cfg$pipeline$schema, "fresh_default_minimal")
  # A child list replaces the parent's: not appended, not merged by position.
  expect_identical(.lnk_break_order(cfg),
                   c("gradient_minimal", "falls", "barriers_definite"))

  # Every other pipeline key, every file and the rules are default's.
  own <- c("schema", "break_order")
  expect_setequal(names(cfg$pipeline), names(def$pipeline))
  expect_identical(cfg$pipeline[setdiff(names(cfg$pipeline), own)],
                   def$pipeline[setdiff(names(cfg$pipeline), own)])
  expect_identical(cfg$files, def$files)
  expect_identical(cfg$rules, def$rules)
  expect_identical(cfg$dimensions, def$dimensions)

  v <- lnk_config_verify(cfg)
  expect_gt(nrow(v), 0)
  expect_false(any(v$byte_drift | v$shape_drift | v$missing))
})

test_that("a child's break_order: ~ is refused, not read as the default sources", {
  child <- withr::local_tempdir()
  writeLines(c("name: nulled", "extends: default", "pipeline:",
               "  break_order: ~"),
             file.path(child, "config.yaml"))
  expect_error(lnk_config(child),
               "break_order: ~.* would fall back to the default break sources")

  # An ordinary key may still be nulled, and a list still replaces.
  ok <- withr::local_tempdir()
  writeLines(c("name: nulled", "extends: default", "pipeline:",
               "  discharge_fill: ~", "  break_order:", "  - falls"),
             file.path(ok, "config.yaml"))
  expect_identical(lnk_config(ok)$pipeline$break_order, "falls")
})

test_that("default_tuned differs from default only in knowledge's cells and three opened maxima", {
  # Every cell knowledge's published table (v0.7.0) fits and the owner took
  # (link#480), and the three rearing discharge maxima the owner opened
  # because no fish record set them (link#690); every other cell is default's.
  # BT's rearing gradient is one of knowledge's: it stayed at 0.1049 when
  # default moved to 0.1349 (link#697).
  # A cell outside this list changing is an untracked calibration: refill with
  # data-raw/thresholds_knowledge_fill.R.
  rd <- function(cfg) {
    utils::read.csv(cfg$files$parameters_habitat_thresholds$path,
                    check.names = FALSE, stringsAsFactors = FALSE)
  }
  tuned <- rd(lnk_config("default_tuned"))
  def <- rd(lnk_config("default"))
  expect_identical(names(tuned), names(def))
  expect_identical(tuned$species_code, def$species_code)

  chr <- function(x) ifelse(is.na(x), NA_character_, as.character(x))
  diffs <- do.call(rbind, lapply(names(tuned), function(col) {
    a <- chr(def[[col]])
    b <- chr(tuned[[col]])
    i <- which(!mapply(identical, a, b))
    if (length(i) == 0L) return(NULL)
    data.frame(species_code = tuned$species_code[i], column = col,
               default = a[i], tuned = b[i])
  }))
  diffs <- diffs[order(diffs$species_code, diffs$column), ]
  rownames(diffs) <- NULL
  want <- utils::read.csv(text = "species_code,column,default,tuned
BT,rear_gradient_max,0.1349,0.1049
BT,rear_mad_min,0.021,0.35
BT,spawn_river_discharge_min,,1
BT,spawn_river_distance_max,,500
BT,spawn_river_measure,,discharge
CH,rear_gradient_max,0.0549,0.09
CH,rear_mad_max,100,9999
CH,rear_mad_min,0.5,0.75
CH,rear_river_channel_width_min,15,
CH,rear_river_measure,model,discharge
CO,rear_mad_max,40,9999
CO,rear_mad_min,0.03,0.1
CO,rear_river_discharge_min,,3
CO,rear_river_distance_max,,2000
CO,rear_river_measure,,discharge
ST,rear_mad_max,60,9999
ST,rear_mad_min,0.02,0.5
ST,rear_river_discharge_min,,1
ST,rear_river_distance_max,,250
ST,rear_river_measure,,discharge", colClasses = "character", na.strings = "")
  want <- want[order(want$species_code, want$column), ]
  rownames(want) <- NULL
  expect_identical(diffs, want)
})

test_that("the opened rearing maxima reach the bundles they were opened for and no other (#690, #717)", {
  # CH, CO and ST are open in default_tuned's family alone (#690); WCT in
  # default's own file, so in every bundle that reads or fills from it (#717).
  sp <- c("CH", "CO", "ST", "WCT")
  limits <- function(b) {
    th <- utils::read.csv(lnk_config(b)$files$parameters_habitat_thresholds$path,
                          stringsAsFactors = FALSE)
    th$rear_mad_max[match(sp, th$species_code)]
  }
  for (b in c("default_tuned", "default_tuned_parent", "default_tuned_xing",
              "default_tuned_review")) {
    expect_equal(limits(b), rep(9999, 4), info = b)
  }
  for (b in c("default", "default_xing", "default_mad", "default_parent",
              "default_minimal", "default_minimal_mad")) {
    expect_equal(limits(b), c(100, 40, 60, 9999), info = b)
  }
  for (b in c("bcfishpass", "default_extrabreaks", "default_rearbreaks")) {
    expect_equal(limits(b), c(100, 40, 60, 40), info = b)
  }
})

test_that("default's MAD ranges for BT, GR, KO and RB: width minima converted (#307), GR spawning's kept from 4 m (#583)", {
  # Median mad_m3s at each width minimum (data-raw/query_width_mad_equivalent.R),
  # floored to two significant figures; maxima open. KO rears in lakes only.
  # GR's spawning 0.2 was converted from its earlier 4 m width and is kept as
  # a placeholder now its width is 3 m (owner, link#583 plan gate).
  th <- utils::read.csv(lnk_config("default")$files$parameters_habitat_thresholds$path,
                        stringsAsFactors = FALSE)
  rownames(th) <- th$species_code
  cols <- c("spawn_mad_min", "spawn_mad_max", "rear_mad_min", "rear_mad_max")
  want <- data.frame(
    spawn_mad_min = c(0.041, 0.2, 0.041, 0.041),
    spawn_mad_max = 9999,
    rear_mad_min = c(0.021, 0.021, NA, 0.021),
    rear_mad_max = c(9999, 9999, NA, 9999),
    row.names = c("BT", "GR", "KO", "RB"))
  expect_equal(th[rownames(want), cols], want)
  # No half-open range in any row: fresh tests BETWEEN min AND max.
  for (st in c("spawn", "rear")) {
    expect_identical(is.na(th[[paste0(st, "_mad_min")]]),
                     is.na(th[[paste0(st, "_mad_max")]]), info = st)
  }
})

test_that("default's GR and CH rows are knowledge's baselines register (#580, #588)", {
  # NewGraphEnvironment/knowledge@cd0208c4 inst/method/baselines.csv: GR's six
  # rows and CH's six, each grounded, a placeholder or borrowed there. Moving
  # one of these is a decision recorded in that register first.
  th <- utils::read.csv(lnk_config("default")$files$parameters_habitat_thresholds$path,
                        stringsAsFactors = FALSE)
  rownames(th) <- th$species_code
  cols <- c("spawn_gradient_max", "spawn_channel_width_min", "spawn_mad_min",
            "rear_gradient_max", "rear_channel_width_min", "rear_mad_min")
  want <- data.frame(
    spawn_gradient_max = c(0.0249, 0.0449),
    spawn_channel_width_min = c(3, 4),
    spawn_mad_min = c(0.2, 0.46),
    rear_gradient_max = c(0.0549, 0.0549),
    rear_channel_width_min = c(1.5, 1.5),
    rear_mad_min = c(0.021, 0.5),
    row.names = c("GR", "CH"))
  expect_identical(th[rownames(want), cols], want)
})

test_that("default's BT rearing gradient is the owner's 0.1349; its width and MAD are knowledge's register (#697)", {
  # The gradient is the owner's judgement with link's held-out check against
  # fish records (research/habitat_baselines.md), not the register's: that
  # proposes 0.15 (NewGraphEnvironment/knowledge@9abbe38e
  # inst/method/baselines.csv). The other two are the register's placeholders.
  # The register has no BT spawning row.
  rear <- function(bundle) {
    th <- utils::read.csv(lnk_config(bundle)$files$parameters_habitat_thresholds$path,
                          stringsAsFactors = FALSE)
    unlist(th[th$species_code == "BT",
              c("rear_gradient_max", "rear_channel_width_min", "rear_mad_min")])
  }
  want <- c(rear_gradient_max = 0.1349, rear_channel_width_min = 1.5,
            rear_mad_min = 0.021)
  # Every bundle that reads default's file, and none that has its own.
  for (b in c("default", "default_xing", "default_mad", "default_parent",
              "default_minimal", "default_minimal_mad")) {
    expect_identical(rear(b), want, info = b)
  }
  for (b in c("bcfishpass", "default_tuned", "default_tuned_parent",
              "default_tuned_xing", "default_tuned_review")) {
    expect_identical(rear(b)[["rear_gradient_max"]], 0.1049, info = b)
  }
})

test_that("inherited provenance verifies against the parent's files", {
  # Keys are relative to the bundle that declared them. Resolved against the
  # child's dir they name nothing, and every inherited file reads as missing.
  v <- lnk_config_verify(lnk_config("default_tuned"))
  expect_gt(nrow(v), 1L)
  expect_false(any(v$missing))
  expect_false(any(v$byte_drift | v$shape_drift))
})

test_that("every shipped bundle's provenance verifies clean", {
  bundles <- basename(list.dirs(system.file("extdata", "configs",
                                            package = "link"),
                                recursive = FALSE))
  expect_gt(length(bundles), 0L)
  for (b in bundles) {
    v <- lnk_config_verify(lnk_config(b))
    expect_false(any(v$missing), info = b)
    expect_false(any(v$byte_drift | v$shape_drift), info = b)
  }
})

test_that("the method table is frozen, not enrolled in csv-sync (#286)", {
  # data-raw/sync_bcfishpass_csvs.R syncs (and auto-merges) every bcfishpass
  # bundle entry whose source is exactly the bcfishpass repo URL. A cw -> mad
  # flip upstream would then change the model of `default` with no review.
  for (b in c("bcfishpass", "default", "default_extrabreaks",
              "default_rearbreaks")) {
    src <- lnk_config(b)$provenance[["parameters_habitat_method.csv"]]$source
    expect_false(is.null(src), info = b)
    expect_false(identical(src, "https://github.com/smnorris/bcfishpass"),
                 info = b)
  }
})

test_that("a tuned threshold reaches frs_params; bcfishpass stays put", {
  skip_if_not_installed("fresh")
  bcfp_before <- lnk_config_verify(lnk_config("bcfishpass"))

  tuned_dir <- file.path(withr::local_tempdir(), "tuned")
  dir.create(tuned_dir)
  # Start from default's thresholds: default_tuned's own carry knowledge's
  # filled values (#480), so BT would differ before this test changes anything.
  th <- utils::read.csv(file.path(lnk_config("default")$dir,
                                  "parameters_habitat_thresholds.csv"),
                        check.names = FALSE)
  th$rear_gradient_max[th$species_code == "CH"] <- 0.0321
  utils::write.csv(th, file.path(tuned_dir, "parameters_habitat_thresholds.csv"),
                   row.names = FALSE, na = "")
  yaml::write_yaml(list(
    name = "tuned", extends = "default",
    files = list(parameters_habitat_thresholds =
                   list(path = "parameters_habitat_thresholds.csv"))),
    file.path(tuned_dir, "config.yaml"))

  p_tuned <- fresh::frs_params(
    csv = .lnk_habitat_thresholds_csv(lnk_config(tuned_dir)))
  p_default <- fresh::frs_params(
    csv = .lnk_habitat_thresholds_csv(lnk_config("default")))
  expect_equal(p_tuned$CH$rear_gradient_max, 0.0321)
  expect_equal(p_default$CH$rear_gradient_max, 0.0549)
  # The tuned copy is written with na = "", so a blank near-river measure
  # reads "" where default's reads NA; fresh takes both as unset (#364).
  raw_measure <- c("spawn_river_measure", "rear_river_measure")
  expect_identical(p_tuned$BT$near_river, p_default$BT$near_river)
  expect_equal(p_tuned$BT[setdiff(names(p_tuned$BT), raw_measure)],
               p_default$BT[setdiff(names(p_default$BT), raw_measure)])

  expect_identical(lnk_config_verify(lnk_config("bcfishpass")), bcfp_before)
})

test_that("a bundle can extend a bundle that itself extends (depth 3)", {
  # The middle bundle's rules/dimensions are already absolute after its own
  # merge; prefixing them with its dir again named a path that did not exist.
  leaf <- file.path(withr::local_tempdir(), "leaf")
  dir.create(leaf)
  yaml::write_yaml(list(name = "leaf", extends = "default_tuned"),
                   file.path(leaf, "config.yaml"))
  cfg <- lnk_config(leaf)
  mid <- lnk_config("default_tuned")
  # The middle bundle holds its own rules and dimensions (link#480).
  expect_identical(cfg$rules, mid$rules)
  expect_identical(cfg$dimensions, mid$dimensions)
  expect_true(file.exists(cfg$rules))
  expect_length(cfg$chain, 3L)
  expect_identical(cfg$files$parameters_habitat_thresholds$path,
                   lnk_config("default_tuned")$files$parameters_habitat_thresholds$path)
  v <- lnk_config_verify(cfg)
  expect_false(any(v$missing | v$byte_drift | v$shape_drift))
})

test_that("a relative extends: resolves against the child bundle, not the cwd", {
  root <- withr::local_tempdir()
  base <- file.path(root, "base")
  leaf <- file.path(root, "leaf")
  dir.create(base)
  dir.create(leaf)
  file.copy(file.path(lnk_config("default")$dir, "config.yaml"), base)
  m <- yaml::read_yaml(file.path(base, "config.yaml"))
  # Point the copied manifest's files back at the bundled default.
  def <- lnk_config("default")
  m$rules <- def$rules
  m$dimensions <- def$dimensions
  m$files <- lapply(def$files, function(f) f["path"])
  m$provenance <- NULL
  yaml::write_yaml(m, file.path(base, "config.yaml"))
  yaml::write_yaml(list(name = "leaf", extends = "../base"),
                   file.path(leaf, "config.yaml"))

  elsewhere <- withr::local_tempdir()
  cfg <- withr::with_dir(elsewhere, lnk_config(leaf))
  expect_identical(cfg$chain[[2]], normalizePath(base))
})

# -- species_modelled: pausing a species (#432) ------------------------------

# A bundle whose rules name BT, CH and KO, extended by a child; `rows` is the
# species_modelled.csv body, or NULL to declare none.
local_paused_bundle <- function(rows, env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  yaml::write_yaml(list(BT = list(), CH = list(), KO = list()),
                   file.path(dir, "rules.yaml"))
  write.csv(data.frame(a = 1), file.path(dir, "dims.csv"), row.names = FALSE)
  files <- list()
  if (!is.null(rows)) {
    writeLines(c("species_code,modelled,reason,date,issue", rows),
               file.path(dir, "species_modelled.csv"))
    files$species_modelled <- list(path = "species_modelled.csv")
  }
  yaml::write_yaml(list(name = "paused", rules = "rules.yaml",
                        dimensions = "dims.csv", files = files),
                   file.path(dir, "config.yaml"))
  dir
}

test_that("species_modelled drops paused species from cfg$species, in rules order", {
  dir <- local_paused_bundle(c(
    "KO,t,,,",
    "CH,f,Not sourced,2026-11-01,#432",
    "BT,t,,,"))
  cfg <- lnk_config(dir)
  expect_identical(cfg$species, c("BT", "KO"))
  expect_identical(cfg$species_paused, "CH")
})

test_that("a bundle with no species_modelled models every rules species", {
  cfg <- lnk_config(local_paused_bundle(NULL))
  expect_identical(cfg$species, c("BT", "CH", "KO"))
  expect_identical(cfg$species_paused, character(0))
})

test_that("species_modelled refuses a malformed tracker", {
  ok_bt <- "BT,t,,,"
  ok_ch <- "CH,t,,,"
  ok_ko <- "KO,t,,,"
  # a code the rules do not name
  expect_error(lnk_config(local_paused_bundle(c(ok_bt, ok_ch, ok_ko,
                                                "RB,f,x,2026-11-01,#432"))),
               "no rules entry.*RB")
  # a rules species with no row
  expect_error(lnk_config(local_paused_bundle(c(ok_bt, ok_ch))),
               "no row.*KO")
  # a value other than t / f
  for (v in c("TRUE", "yes", "F", " t", "")) {
    expect_error(lnk_config(local_paused_bundle(c(ok_bt, ok_ch,
                                                  paste0("KO,", v, ",,,")))),
                 "modelled", info = v)
  }
  # a duplicate code
  expect_error(lnk_config(local_paused_bundle(c(ok_bt, ok_ch, ok_ko, ok_ko))),
               "duplicate.*KO")
  # a paused species without its reason or date
  expect_error(lnk_config(local_paused_bundle(c(ok_bt, ok_ch,
                                                "KO,f,,2026-11-01,#432"))),
               "reason.*KO")
  expect_error(lnk_config(local_paused_bundle(c(ok_bt, ok_ch,
                                                "KO,f,Not sourced,,#432"))),
               "date.*KO")
  expect_error(lnk_config(local_paused_bundle(c(ok_bt, ok_ch,
                                                "KO,f,Not sourced,1/11/2026,#432"))),
               "date.*KO")
  # every species paused
  expect_error(lnk_config(local_paused_bundle(c(
    "BT,f,x,2026-11-01,#432", "CH,f,x,2026-11-01,#432",
    "KO,f,x,2026-11-01,#432"))), "every species")
  # a missing column
  dir <- local_paused_bundle(ok_bt)
  writeLines(c("species_code,modelled", "BT,t", "CH,t", "KO,t"),
             file.path(dir, "species_modelled.csv"))
  expect_error(lnk_config(dir), "missing column")
})

test_that("no shipped bundle pauses a species since kokanee's return (#516)", {
  rules_sp <- c("BT", "CH", "CM", "CO", "PK", "SK", "ST", "WCT", "KO", "RB", "GR")
  # KO is modelled again since #516 (RB since #501)
  for (b in c("default", "default_xing", "default_tuned", "default_tuned_xing",
              "default_minimal", "default_parent", "default_tuned_parent", "default_tuned_review",
              "default_mad", "default_minimal_mad",
              "default_extrabreaks", "default_rearbreaks")) {
    expect_identical(lnk_config(b)$species, rules_sp, info = b)
    expect_identical(lnk_config(b)$species_paused, character(0), info = b)
  }
  expect_identical(lnk_config("bcfishpass")$species,
                   c("BT", "CH", "CM", "CO", "PK", "SK", "ST", "WCT"))
})

test_that("print shows paused species, and no paused line when none is", {
  cfg <- lnk_config(local_paused_bundle(c(
    "BT,t,,,", "CH,t,,,", "KO,f,Not sourced,2026-11-01,#432")))
  out <- paste(capture.output(print(cfg)), collapse = "\n")
  expect_match(out, "paused: +KO$|paused: +KO\n")
  out <- paste(capture.output(print(lnk_config("default"))), collapse = "\n")
  expect_no_match(out, "paused:")
})

# -- the known-habitat range rule and trigger (#573, #132) --------------------

local_child <- function(lines, env = parent.frame()) {
  d <- withr::local_tempdir(.local_envir = env)
  writeLines(c("name: child", "extends: default", lines),
             file.path(d, "config.yaml"))
  d
}

# A child of `default` with no habitat_range_mode: `~` drops `default`'s
# key in the shallow merge of pipeline keys (#608), so it reads as absent.
local_no_range_mode <- function(env = parent.frame()) {
  local_child(c("pipeline:", "  habitat_range_mode: ~"), env = env)
}

test_that("habitat_range_mode takes fresh's three modes and refuses others", {
  # Each mode set over a parent with no key, so none equals what it inherits.
  base <- local_no_range_mode()
  for (m in c("contain", "contain_round", "overlap")) {
    d <- withr::local_tempdir()
    writeLines(c("name: child", paste0("extends: ", base), "pipeline:",
                 paste0("  habitat_range_mode: ", m)),
               file.path(d, "config.yaml"))
    cfg <- lnk_config(d)
    expect_identical(cfg$pipeline$habitat_range_mode, m)
    expect_identical(.lnk_range_mode(cfg), m)
  }
  expect_error(lnk_config(local_child(c("pipeline:",
                                        "  habitat_range_mode: round"))),
               "config 'child': pipeline: habitat_range_mode must be one of")
  expect_error(lnk_config(local_child(c("pipeline:",
                                        "  habitat_range_mode: [a, b]"))),
               "habitat_range_mode must be one of")
  # Absent is contain, the rule before #573.
  expect_identical(.lnk_range_mode(lnk_config(base)), "contain")
})

test_that("a child writing habitat_range_mode: ~ goes back to contain", {
  # Unlike `break_order: ~`, which is refused: `~` drops the key, and the
  # absent key is contain, not the parent's rule (#608).
  expect_identical(.lnk_range_mode(lnk_config("default")), "contain_round")
  cfg <- lnk_config(local_no_range_mode())
  expect_null(cfg$pipeline$habitat_range_mode)
  expect_identical(.lnk_range_mode(cfg), "contain")
})

test_that("a child inherits its parent's habitat_range_mode and trigger", {
  parent <- local_child(c("pipeline:", "  habitat_range_mode: overlap",
                          "  known_spawning_connect:",
                          "    species: [CH, CO]", "    upstream: [CO]"))
  child <- withr::local_tempdir()
  writeLines(c("name: grandchild", paste0("extends: ", parent)),
             file.path(child, "config.yaml"))
  cfg <- lnk_config(child)
  expect_identical(cfg$pipeline$habitat_range_mode, "overlap")
  expect_identical(cfg$pipeline$known_spawning_connect,
                   list(species = c("CH", "CO"), upstream = "CO"))
  # `~` removes the parent's trigger (the shallow merge of pipeline keys).
  off <- withr::local_tempdir()
  writeLines(c("name: off", paste0("extends: ", parent), "pipeline:",
               "  known_spawning_connect: ~"),
             file.path(off, "config.yaml"))
  expect_null(lnk_config(off)$pipeline$known_spawning_connect)
})

test_that("known_spawning_connect is checked when the manifest loads", {
  ok <- lnk_config(local_child(c("pipeline:", "  known_spawning_connect:",
                                 "    species: [BT, CH]")))
  # No upstream: every trigger species takes the upstream check.
  expect_identical(ok$pipeline$known_spawning_connect,
                   list(species = c("BT", "CH"), upstream = NULL))
  empty_up <- lnk_config(local_child(c("pipeline:", "  known_spawning_connect:",
                                       "    species: [BT]", "    upstream: []")))
  expect_identical(empty_up$pipeline$known_spawning_connect$upstream,
                   character(0))
  bad <- list(
    c("  known_spawning_connect: BT", "must be a map"),
    c("  known_spawning_connect:\n    upstream: [BT]", "needs `species:`"),
    c("  known_spawning_connect:\n    species: [BT]\n    up: [BT]",
      "unknown key\\(s\\): up"),
    c("  known_spawning_connect:\n    species: []", "`species:` must be"),
    c("  known_spawning_connect:\n    species: [bt]", "`species:` must be"),
    c("  known_spawning_connect:\n    species: [B1]", "`species:` must be"),
    c("  known_spawning_connect:\n    species: [BT, BT]", "`species:` must be"),
    c("  known_spawning_connect:\n    species: [BT]\n    upstream: [CH]",
      "`upstream:` names species not in `species:`: CH"))
  for (b in bad) {
    expect_error(lnk_config(local_child(c("pipeline:", b[1]))),
                 paste0("config 'child': pipeline: known_spawning_connect .*",
                        b[2]), info = b[1])
  }
})

test_that("known_spawning_connect is refused without a known-habitat file", {
  d <- local_child(c("files:", "  user_habitat_classification: ~",
                     "pipeline:", "  known_spawning_connect:",
                     "    species: [CH]"))
  expect_error(lnk_config(d),
               "known_spawning_connect needs a user_habitat_classification file")
})

test_that("the bcfishpass bundle takes bcfishpass's join and trigger lists", {
  cfg <- lnk_config("bcfishpass")
  expect_identical(cfg$pipeline$habitat_range_mode, "contain_round")
  expect_identical(cfg$pipeline$known_spawning_connect,
                   list(species = c("BT", "CH", "CO", "ST", "WCT"),
                        upstream = "BT"))
  # default takes bcfishpass's join (owner, #603, #608) and no trigger: it
  # applies the overlay, which writes known spawning before connect (#584).
  def <- lnk_config("default")
  expect_identical(def$pipeline$habitat_range_mode, "contain_round")
  expect_null(def$pipeline$known_spawning_connect)
  # default's children inherit the rule (default_minimal and
  # default_minimal_mad are held to their parents' pipeline elsewhere).
  for (b in c("default_tuned", "default_parent", "default_tuned_parent",
              "default_tuned_review", "default_mad")) {
    expect_identical(lnk_config(b)$pipeline$habitat_range_mode,
                     "contain_round", info = b)
  }
})

test_that("no bundle carries bcfishpass's misc crossings (#611)", {
  # link's crossings are PSCIS, CABD dams and modelled crossings; this file's
  # rows reached no output, so it left the bundles.
  root <- system.file("extdata", "configs", package = "link")
  bundles <- basename(dirname(list.files(root, "^config\\.yaml$", recursive = TRUE)))
  expect_true(all(c("bcfishpass", "default", "default_extrabreaks",
                    "default_rearbreaks", "default_tuned") %in% bundles))
  expect_length(list.files(root, "user_crossings_misc", recursive = TRUE), 0L)
  for (b in bundles) {
    cfg <- lnk_config(b)
    expect_false("user_crossings_misc" %in% names(cfg$files), info = b)
    expect_false(any(grepl("user_crossings_misc", names(cfg$provenance))), info = b)
    expect_false("user_crossings_misc" %in% names(lnk_load_overrides(cfg)), info = b)
  }
})

test_that("an overlay on a file the model reads by path is refused at load (#725)", {
  bundle <- function(files, extends = NULL, env = parent.frame()) {
    dir <- withr::local_tempdir(.local_envir = env)
    writeLines("BT:\n  spawn: []", file.path(dir, "rules.yaml"))
    writeLines("species\nBT", file.path(dir, "dimensions.csv"))
    writeLines("watershed_group_code,bt\nADMS,t", file.path(dir, "copy.csv"))
    writeLines("species_code,modelled,reason,date,issue\nBT,t,,,",
               file.path(dir, "species.csv"))
    writeLines("watershed_group_code,column,value,reason,issue\nADMS,bt,f,why,#1",
               file.path(dir, "overlay.csv"))
    yaml::write_yaml(c(list(name = basename(dir)), if (!is.null(extends)) list(extends = extends),
                       list(rules = "rules.yaml", dimensions = "dimensions.csv", files = files)),
                     file.path(dir, "config.yaml"))
    dir
  }
  for (key in c("parameters_habitat_thresholds", "parameters_habitat_method",
                "species_modelled", "parameters_mapping_code_rules")) {
    path <- if (key == "species_modelled") "species.csv" else "copy.csv"
    bare <- stats::setNames(list(list(path = path)), key)
    over <- stats::setNames(list(list(path = path, overlay = "overlay.csv")), key)
    parent <- bundle(over)
    expect_error(lnk_config(parent), paste0("files$", key, "` declares an overlay"),
                 fixed = TRUE, info = key)
    # a parent's, through a child that says nothing of it
    expect_error(lnk_config(bundle(stats::setNames(list(), character()), extends = parent)),
                 paste0("files$", key, "` declares an overlay"), fixed = TRUE, info = key)
    # a child's entry replaces its parent's whole, the overlay with it
    expect_s3_class(lnk_config(bundle(bare, extends = parent)), "lnk_config")
    # the overlay is the fault named, not that its file is missing
    gone <- over
    gone[[key]]$overlay <- "absent.csv"
    expect_error(lnk_config(bundle(gone)), "reads .*copy.csv|reads .*species.csv", info = key)
  }
  # a file the loaded table is read from still takes one
  ok <- lnk_config(bundle(list(wsg_species_presence = list(path = "copy.csv", overlay = "overlay.csv"))))
  expect_identical(basename(ok$files$wsg_species_presence$overlay), "overlay.csv")
})

test_that("every shipped bundle loads, and none overlays a file read by path", {
  dirs <- list.dirs(system.file("extdata", "configs", package = "link"), recursive = FALSE)
  dirs <- dirs[file.exists(file.path(dirs, "config.yaml"))]
  expect_gt(length(dirs), 5L)
  for (d in dirs) expect_s3_class(lnk_config(d), "lnk_config")
})
