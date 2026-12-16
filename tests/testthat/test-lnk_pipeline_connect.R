# -- input validation --------------------------------------------------------

test_that("lnk_pipeline_connect rejects invalid inputs", {
  cfg <- lnk_config("bcfishpass")
  expect_error(
    lnk_pipeline_connect("mock", aoi = NULL, cfg = cfg,
                          loaded = list(), schema = "w"),
    "aoi must be a single non-empty string"
  )
  expect_error(
    lnk_pipeline_connect("mock", aoi = "BULK",
                          cfg = list(), loaded = list(), schema = "w"),
    "cfg must be an lnk_config object"
  )
  expect_error(
    lnk_pipeline_connect("mock", aoi = "BULK", cfg = cfg,
                          loaded = "not-a-list", schema = "w"),
    "loaded must be a named list"
  )
  expect_error(
    lnk_pipeline_connect("mock", aoi = "BULK", cfg = cfg,
                          loaded = list(), schema = "bad;name"),
    "schema"
  )
  expect_error(
    lnk_pipeline_connect("mock", aoi = "BULK", cfg = cfg,
                          loaded = list(), schema = "w",
                          thresholds_csv = "/no/such/file.csv"),
    "thresholds_csv not found"
  )
})

test_that("lnk_pipeline_connect errors when species cannot be resolved", {
  cfg_stub <- structure(list(
    rules = system.file("extdata", "configs", "bcfishpass",
                         "rules.yaml", package = "link")
  ), class = c("lnk_config", "list"))
  loaded_stub <- list(
    parameters_fresh = data.frame(species_code = c("BT", "CH")),
    wsg_species_presence = data.frame(
      watershed_group_code = "ADMS",
      bt = "f", ch = "f", cm = "f", co = "f", ct = "f", dv = "f",
      pk = "f", rb = "f", sk = "f", st = "f", wct = "f",
      stringsAsFactors = FALSE
    )
  )

  expect_error(
    lnk_pipeline_connect("mock", aoi = "BULK", cfg = cfg_stub,
                          loaded = loaded_stub, schema = "w_bulk"),
    "No species resolved"
  )
})

# -- thresholds CSV resolution (#282) ----------------------------------------

# Stops at frs_params and reports the csv it was handed, so nothing touches a DB.
capture_th_csv_connect <- function(cfg, ...) {
  local_mocked_bindings(
    .lnk_pipeline_classify_build_breaks = function(...) invisible(NULL)
  )
  local_mocked_bindings(
    frs_params = function(csv = NULL, ...) stop("csv=", csv, call. = FALSE),
    .package = "fresh"
  )
  err <- tryCatch(
    lnk_pipeline_connect("mock", aoi = "BULK", cfg = cfg, loaded = list(),
                          schema = "w_bulk", species = "BT", ...),
    error = function(e) conditionMessage(e))
  sub("^csv=", "", err)
}

test_that("lnk_pipeline_connect hands frs_params the bundle's own thresholds CSV", {
  csv <- tempfile(fileext = ".csv")
  file.create(csv)
  cfg <- lnk_config("default")
  cfg$files$parameters_habitat_thresholds <- list(path = csv)
  expect_identical(capture_th_csv_connect(cfg), csv)
})

test_that("lnk_pipeline_connect falls back to fresh's thresholds when undeclared", {
  skip_if_not_installed("fresh")
  cfg <- lnk_config("default")
  cfg$files$parameters_habitat_thresholds <- NULL
  expect_message(got <- capture_th_csv_connect(cfg), "fresh's copy")
  expect_identical(got, system.file("extdata",
    "parameters_habitat_thresholds.csv", package = "fresh"))
})

test_that("lnk_pipeline_connect: an explicit thresholds_csv wins over the bundle's", {
  bundle_csv <- tempfile(fileext = ".csv")
  explicit_csv <- tempfile(fileext = ".csv")
  file.create(bundle_csv, explicit_csv)
  cfg <- lnk_config("default")
  cfg$files$parameters_habitat_thresholds <- list(path = bundle_csv)
  expect_identical(
    capture_th_csv_connect(cfg, thresholds_csv = explicit_csv),
    explicit_csv)
})

# -- the exported connectivity step and known spawning (#132) -----------------

# Connect with fresh mocked; returns the arguments frs_habitat_connect got.
connect_args <- function(cfg, loaded = list(
                           parameters_fresh = data.frame(
                             species_code = c("BT", "CH", "CO", "ST", "WCT"),
                             cluster_rearing = TRUE))) {
  got <- NULL
  local_mocked_bindings(
    frs_params = function(...) list(),
    frs_habitat_connect = function(...) {
      got <<- list(...)
      invisible(NULL)
    },
    .package = "fresh"
  )
  lnk_pipeline_connect("mock", aoi = "BULK", cfg = cfg, loaded = loaded,
                       schema = "w_bulk", species = "CH")
  got
}

test_that("without the trigger, connect passes no known table", {
  got <- connect_args(lnk_config("default"))
  expect_null(got$known)
  expect_null(got$known_species)
  expect_null(got$known_upstream)
  # default takes bcfishpass's join (#608); a bundle with no key is contain.
  expect_identical(got$range_mode, "contain_round")
  cfg <- lnk_config("default")
  cfg$pipeline$habitat_range_mode <- NULL
  expect_identical(connect_args(cfg)$range_mode, "contain")
  expect_identical(got$table, "w_bulk.streams")
  expect_identical(got$habitat, "w_bulk.streams_habitat")
  skip_if_not_installed("fresh")
  expect_true(all(setdiff(names(got), "") %in%
                    names(formals(fresh::frs_habitat_connect))))
})

# A bundle with the trigger and a range rule, as the bcfishpass bundle sets.
cfg_trigger <- function() {
  cfg <- lnk_config("bcfishpass")
  cfg$pipeline$habitat_range_mode <- "contain_round"
  cfg$pipeline$known_spawning_connect <-
    list(species = c("BT", "CH", "CO", "ST", "WCT"), upstream = "BT")
  cfg
}

test_that("a bundle with the trigger hands connect its known spawning and lists", {
  got <- connect_args(cfg_trigger())
  expect_identical(got$known, "w_bulk.user_habitat_classification")
  expect_identical(got$known_col, "spawning")
  expect_identical(got$known_species, c("BT", "CH", "CO", "ST", "WCT"))
  expect_identical(got$known_upstream, "BT")
  expect_identical(got$range_mode, "contain_round")
  skip_if_not_installed("fresh")
  expect_true(all(setdiff(names(got), "") %in%
                    names(formals(fresh::frs_habitat_connect))))
})

test_that("a trigger species with no rearing cluster is refused", {
  # fresh would drop it without a word.
  pf <- data.frame(species_code = c("BT", "CH", "CO", "ST", "WCT"),
                   cluster_rearing = c(TRUE, TRUE, FALSE, TRUE, NA))
  expect_error(connect_args(cfg_trigger(),
                            loaded = list(parameters_fresh = pf)),
               "lists CO, WCT, with no cluster_rearing")
})
