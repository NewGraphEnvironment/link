# -- input validation --------------------------------------------------------

test_that("lnk_pipeline_species rejects invalid inputs", {
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)
  expect_error(lnk_pipeline_species(list(), loaded, "BULK"),
               "cfg must be an lnk_config object")
  expect_error(lnk_pipeline_species(cfg, "not-a-list", "BULK"),
               "loaded must be a named list")
  expect_error(lnk_pipeline_species(cfg, loaded, NULL),
               "aoi must be a single non-empty string")
  expect_error(lnk_pipeline_species(cfg, loaded, ""),
               "aoi must be a single non-empty string")
  expect_error(lnk_pipeline_species(cfg, loaded, c("BULK", "ADMS")),
               "aoi must be a single non-empty string")
})

# -- intersect semantics -----------------------------------------------------

test_that("lnk_pipeline_species intersects cfg$species with AOI presence", {
  cfg_stub <- structure(list(
    species = c("BT", "CH", "CO", "SK", "ST", "WCT")
  ), class = c("lnk_config", "list"))
  loaded_stub <- list(
    wsg_species_presence = data.frame(
      watershed_group_code = "ELKR",
      bt = "t", ch = "f", cm = "f", co = "f", ct = "f", dv = "f",
      pk = "f", rb = "f", sk = "f", st = "f", wct = "t",
      stringsAsFactors = FALSE
    )
  )
  expect_setequal(lnk_pipeline_species(cfg_stub, loaded_stub, "ELKR"),
                   c("BT", "WCT"))
})

test_that("lnk_pipeline_species picks up species columns added to the CSV (link#106)", {
  # Drives the column list from the CSV header — adding a new species
  # (gr, ko) propagates without a code edit.
  cfg_stub <- structure(list(
    species = c("BT", "GR", "KO", "ST")
  ), class = c("lnk_config", "list"))
  loaded_stub <- list(
    wsg_species_presence = data.frame(
      watershed_group_code = "PARS",
      bt = "t", ch = "f", cm = "f", co = "f", ct = "f", dv = "f",
      gr = "t", ko = "t",
      pk = "f", rb = "f", sk = "f", st = "f", wct = "f",
      stringsAsFactors = FALSE
    )
  )
  expect_setequal(lnk_pipeline_species(cfg_stub, loaded_stub, "PARS"),
                   c("BT", "GR", "KO"))
})

test_that("lnk_pipeline_species ignores notes column", {
  cfg_stub <- structure(list(
    species = c("BT")
  ), class = c("lnk_config", "list"))
  loaded_stub <- list(
    wsg_species_presence = data.frame(
      watershed_group_code = "PARS",
      bt = "t",
      notes = "t",  # would falsely register as a species under naive logic
      stringsAsFactors = FALSE
    )
  )
  expect_setequal(lnk_pipeline_species(cfg_stub, loaded_stub, "PARS"),
                   c("BT"))
})

test_that("lnk_pipeline_species returns empty when AOI not in WSG table", {
  cfg_stub <- structure(list(
    species = c("BT", "CH")
  ), class = c("lnk_config", "list"))
  loaded_stub <- list(
    wsg_species_presence = data.frame(
      watershed_group_code = "ADMS",
      bt = "t", ch = "f", cm = "f", co = "f", ct = "f", dv = "f",
      pk = "f", rb = "f", sk = "f", st = "f", wct = "f",
      stringsAsFactors = FALSE
    )
  )
  expect_equal(lnk_pipeline_species(cfg_stub, loaded_stub, "BULK"),
               character(0))
})

test_that("lnk_pipeline_species returns cfg$species unfiltered when wsg_species_presence is NULL", {
  cfg_stub <- structure(list(
    species = c("BT", "CH")
  ), class = c("lnk_config", "list"))
  loaded_stub <- list(wsg_species_presence = NULL)
  expect_setequal(lnk_pipeline_species(cfg_stub, loaded_stub, "BULK"),
                   c("BT", "CH"))
})

test_that("lnk_pipeline_species falls back to parameters_fresh when cfg$species missing", {
  cfg_stub <- structure(list(
    species = NULL
  ), class = c("lnk_config", "list"))
  loaded_stub <- list(
    parameters_fresh = data.frame(species_code = c("BT", "CH")),
    wsg_species_presence = NULL
  )
  expect_setequal(lnk_pipeline_species(cfg_stub, loaded_stub, "BULK"),
                   c("BT", "CH"))
})

# -- live bundle --------------------------------------------------------------

test_that("lnk_pipeline_species works against the bundled bcfishpass config", {
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)

  adms <- lnk_pipeline_species(cfg, loaded, "ADMS")
  expect_setequal(adms, c("BT", "CH", "CO", "SK"))

  bulk <- lnk_pipeline_species(cfg, loaded, "BULK")
  expect_true(all(c("BT", "CH", "CO", "SK", "ST") %in% bulk))
})

test_that("paused species are left out unless paused = TRUE (#432)", {
  cfg <- lnk_config("default")
  loaded <- lnk_load_overrides(cfg)
  # default models KO again since #516: KOTL holds KO and RB.
  expect_true(all(c("KO", "RB") %in% lnk_pipeline_species(cfg, loaded, "KOTL")))
  expect_identical(lnk_pipeline_species(cfg, loaded, "KOTL"),
                   lnk_pipeline_species(cfg, loaded, "KOTL", paused = TRUE))
  # Paused by hand, KO is left out unless paused = TRUE.
  cfg$species <- setdiff(cfg$species, "KO")
  cfg$species_paused <- "KO"
  expect_false("KO" %in% lnk_pipeline_species(cfg, loaded, "KOTL"))
  expect_true("RB" %in% lnk_pipeline_species(cfg, loaded, "KOTL"))
  expect_true(all(c("KO", "RB") %in%
                    lnk_pipeline_species(cfg, loaded, "KOTL", paused = TRUE)))
  expect_error(lnk_pipeline_species(cfg, loaded, "MURT", paused = NA), "paused")
})
