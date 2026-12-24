# --- Unit tests: lnk_rules_build waterbody-rule emission ---
#
# These tests cover the lake / wetland waterbody_type rule emission
# driven by dimensions.csv (rear_lake, rear_wetland, rear_lake_ha_min,
# rear_wetland_ha_min) plus the fresh thresholds fallback. The rules
# YAML these helpers produce is consumed by fresh::frs_habitat_classify
# which gates lake_rearing / wetland_rearing booleans on the presence
# of waterbody_type: L / W rules and their optional ha_min thresholds.
#
# See fresh#165 / fresh#166 for the downstream integration.

# Helpers --------------------------------------------------------------

get_rear_rules <- function(rules_path, sp) {
  r <- yaml::read_yaml(rules_path)
  r[[sp]][["rear"]]
}

find_wb_rule <- function(rules, wb_code) {
  for (r in rules) {
    wt <- r[["waterbody_type"]]
    if (!is.null(wt) && identical(wt, wb_code)) return(r)
  }
  NULL
}

# -- Lake rule emission --------------------------------------------------------

test_that("rear_lake=yes emits waterbody_type: L rule with per-config ha_min", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min, ~rear_lake_ha_min,
    "BT", "no", "yes", "yes", "no", "no", "yes", "no", "no", "yes", 10,
    "CH", "no", "yes", "yes", "no", "no", "yes", "no", "no", "yes", 100
  )

  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)

  lnk_rules_build(csv, out, edge_types = "categories")

  bt_rear <- get_rear_rules(out, "BT")
  bt_l <- find_wb_rule(bt_rear, "L")
  expect_false(is.null(bt_l))
  expect_equal(bt_l$lake_ha_min, 10)

  ch_l <- find_wb_rule(get_rear_rules(out, "CH"), "L")
  expect_equal(ch_l$lake_ha_min, 100)
})

test_that("rear_lake=yes without rear_lake_ha_min column falls back to fresh thresholds", {
  # Without the dims column, use fresh's parameters_habitat_thresholds
  # (SK/KO = 200, others NA → no ha_min in rule)
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "BT", "no", "yes", "yes", "no", "no", "yes", "no", "no", "yes"
  )

  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)

  lnk_rules_build(csv, out, edge_types = "categories")

  bt_l <- find_wb_rule(get_rear_rules(out, "BT"), "L")
  expect_false(is.null(bt_l))
  # fresh's thresholds have NA for BT rear_lake_ha_min → no lake_ha_min emitted
  expect_null(bt_l$lake_ha_min)
})

test_that("rear_lake=no emits no waterbody_type: L rule", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min, ~rear_lake_ha_min,
    "CM", "no", "yes", "no", "no", "yes", "no", "no", "no", "yes", NA
  )

  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)

  lnk_rules_build(csv, out, edge_types = "categories")

  # CM has rear_no_fw=yes so there's no rear block at all, but the
  # top-level species entry still parses — just with empty rear.
  r <- yaml::read_yaml(out)
  cm_rear <- r$CM$rear
  expect_null(find_wb_rule(cm_rear, "L"))
})

# -- Wetland rule emission (fresh#165 / fresh#166 dependency) -----------------

test_that("rear_wetland=yes emits waterbody_type: W rule + the 1050/1150 rule", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min, ~rear_wetland_ha_min,
    "CO", "no", "yes", "no", "no", "no", "yes", "yes", "no", "yes", 0.5
  )

  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)

  lnk_rules_build(csv, out, edge_types = "categories")

  co_rear <- get_rear_rules(out, "CO")

  # 1. waterbody_type: W rule emitted with wetland_ha_min
  co_w <- find_wb_rule(co_rear, "W")
  expect_false(is.null(co_w))
  expect_equal(co_w$wetland_ha_min, 0.5)

  # 2. the 1050/1150 rule still emitted (for the rearing km total), as
  # codes in categories mode too: fresh's `wetland` category is 1700
  # shorelines (#364)
  carve <- vapply(co_rear, function(r) {
    identical(as.integer(r$edge_types_explicit), c(1050L, 1150L))
  }, logical(1))
  expect_true(any(carve))
  expect_false(any(vapply(co_rear,
    function(r) identical(r$edge_types, "wetland"), logical(1))))
})

test_that("rear_wetland=yes without ha_min column emits W rule without threshold", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "yes", "no", "yes"
  )

  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)

  lnk_rules_build(csv, out, edge_types = "categories")

  bt_w <- find_wb_rule(get_rear_rules(out, "BT"), "W")
  expect_false(is.null(bt_w))
  expect_null(bt_w$wetland_ha_min)
})

test_that("rear_wetland=yes with NA / empty string ha_min emits W rule without threshold", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min, ~rear_wetland_ha_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "yes", "no", "yes", NA,
    "CO", "no", "yes", "no", "no", "no", "yes", "yes", "no", "yes", ""
  )

  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)

  lnk_rules_build(csv, out, edge_types = "categories")

  bt_w <- find_wb_rule(get_rear_rules(out, "BT"), "W")
  expect_false(is.null(bt_w))
  expect_null(bt_w$wetland_ha_min)

  co_w <- find_wb_rule(get_rear_rules(out, "CO"), "W")
  expect_false(is.null(co_w))
  expect_null(co_w$wetland_ha_min)
})

test_that("rear_wetland=no emits no waterbody_type: W rule", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "PK", "no", "yes", "no", "no", "yes", "no", "no", "no", "yes"
  )

  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)

  lnk_rules_build(csv, out, edge_types = "categories")

  r <- yaml::read_yaml(out)
  expect_null(find_wb_rule(r$PK$rear, "W"))
})

# -- Wetland floor on the 1050/1150 carve-out (#311) --------------------------
#
# fresh >= 0.38.0 (fresh#237) gates a W rule's rear predicate on its
# wetland_ha_min. A species declaring rear_wetland_ha_min gets the floor on
# the wetland-flow carve-out too, so the declared floor bounds both wetland
# rear rules (the stream rule still admits mainlines in smaller wetlands).
# The floored carve-out comes AFTER the polygon W rule: fresh takes
# the first W rule as the wetland_rearing bucket rule and as the
# requires_connected anchor (.frs_find_waterbody_rule()).

carve_rules <- function(rear) {
  Filter(function(r) {
    et <- r[["edge_types"]] %||% r[["edge_types_explicit"]]
    isFALSE(r[["thresholds"]]) && !is.null(et) &&
      (identical(et, "wetland") ||
         (is.numeric(et) && identical(sort(as.integer(et)), c(1050L, 1150L))))
  }, rear)
}

carve_dims <- function(ha_min, polygon = "yes") {
  tibble::tibble(
    species = "BT", spawn_lake = "no", spawn_stream = "yes",
    rear_lake = "yes", rear_lake_only = "no", rear_no_fw = "no",
    rear_stream = "yes", rear_wetland = "yes",
    rear_wetland_polygon = polygon, rear_all_edges = "no",
    river_skip_cw_min = "yes", rear_lake_ha_min = 10,
    rear_wetland_ha_min = ha_min)
}

build_carve <- function(dims, edge_types) {
  out <- withr::local_tempfile(fileext = ".yaml", .local_envir = parent.frame())
  csv <- withr::local_tempfile(fileext = ".csv", .local_envir = parent.frame())
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = edge_types)
  get_rear_rules(out, "BT")
}

for (et_mode in c("explicit", "categories")) {
  test_that(sprintf("rear_wetland_ha_min floors the carve-out (%s)", et_mode), {
    rear <- build_carve(carve_dims(1), et_mode)
    carve <- carve_rules(rear)
    expect_length(carve, 1L)
    expect_identical(carve[[1]]$waterbody_type, "W")
    expect_equal(carve[[1]]$wetland_ha_min, 1)
    expect_false(carve[[1]]$thresholds)

    # The first W rule is still the polygon mainline rule
    first_w <- find_wb_rule(rear, "W")
    expect_setequal(as.integer(first_w$edge_types_explicit), c(1000L, 1100L))
    expect_equal(first_w$wetland_ha_min, 1)

    # ... and the floored carve-out sits after it
    is_w <- vapply(rear, function(r) identical(r$waterbody_type, "W"),
                   logical(1))
    # The L rule is thresholds: false too (#310); the carve-out is the other one
    is_carve <- vapply(rear, function(r) {
      isFALSE(r$thresholds) && !identical(r$waterbody_type, "L")
    }, logical(1))
    expect_lt(which(is_w & !is_carve), which(is_carve))
  })
}

test_that("no rear_wetland_ha_min leaves the carve-out unfloored and in place", {
  for (ha in list(NA, "", "not_a_number")) {
    rear <- build_carve(carve_dims(ha), "explicit")
    carve <- carve_rules(rear)
    expect_length(carve, 1L)
    expect_null(carve[[1]]$waterbody_type)
    expect_null(carve[[1]]$wetland_ha_min)
    # Unfloored carve-out keeps its position before the polygon W rule
    # The L rule is thresholds: false too (#310); the carve-out is the other one
    is_carve <- vapply(rear, function(r) {
      isFALSE(r$thresholds) && !identical(r$waterbody_type, "L")
    }, logical(1))
    is_w <- vapply(rear, function(r) identical(r$waterbody_type, "W"),
                   logical(1))
    expect_lt(which(is_carve), which(is_w))
  }
})

test_that("rear_wetland_polygon=no keeps the carve-out unfloored: no W rule at all", {
  # A floored carve-out would be the only W rule, and fresh would take it
  # as the wetland_rearing bucket rule; polygon = no means no W rule.
  rear <- build_carve(carve_dims(1, polygon = "no"), "explicit")
  expect_null(find_wb_rule(rear, "W"))
  carve <- carve_rules(rear)
  expect_length(carve, 1L)
  expect_null(carve[[1]]$wetland_ha_min)
  # ... so the first L or W rule is still the lake rule
  first_wb <- Filter(function(r) isTRUE(r$waterbody_type %in% c("L", "W")),
                     rear)[[1]]
  expect_identical(first_wb$waterbody_type, "L")
})

# -- Regression: non-numeric ha_min ------------------------------------------

test_that("non-numeric rear_wetland_ha_min falls through: W rule without threshold", {
  # No wetland fallback exists in fresh thresholds, so garbage silently
  # falls through to "no threshold" (same outcome as blank/NA input).
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min, ~rear_wetland_ha_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "yes", "no", "yes", "not_a_number"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  bt_w <- find_wb_rule(get_rear_rules(out, "BT"), "W")
  expect_false(is.null(bt_w))
  expect_null(bt_w$wetland_ha_min)
})

# -- rear_wetland_polygon flag ------------------------------------------------

test_that("rear_wetland_polygon=no suppresses W rule emission", {
  # Per-species column added 2026-04-27 to split the wetland-flow
  # 1050/1150 carve-out from the W-polygon rule. When polygon=no, only
  # the carve-out emits; when polygon=yes (or column absent), both emit.
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_wetland_polygon,
    ~rear_all_edges, ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "yes", "no", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  bt_w <- find_wb_rule(get_rear_rules(out, "BT"), "W")
  expect_null(bt_w)  # polygon=no → no W rule
  # but the 1050/1150 carve-out IS still emitted (rear_wetland=yes)
  carve <- Filter(function(r) {
    et <- r[["edge_types"]] %||% r[["edge_types_explicit"]]
    !is.null(et) && (identical(et, "wetland") ||
                      all(c(1050, 1150) %in% et))
  }, get_rear_rules(out, "BT"))
  expect_length(carve, 1L)
})

test_that("rear_wetland_polygon=yes preserves W rule emission", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_wetland_polygon,
    ~rear_all_edges, ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "yes", "yes", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  bt_w <- find_wb_rule(get_rear_rules(out, "BT"), "W")
  expect_false(is.null(bt_w))
})

test_that("rear_wetland_polygon column absent: W rule emits (backward compat)", {
  # Older fixtures without the column should preserve pre-2026-04-27
  # behaviour where rear_wetland=yes implied both rules.
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "yes", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  bt_w <- find_wb_rule(get_rear_rules(out, "BT"), "W")
  expect_false(is.null(bt_w))
})

# -- Default bundle smoke test ------------------------------------------------

test_that("bundled default config emits W rule with mainlines edge filter for rear_wetland=yes species", {
  # Default bundle (link#69 phase 2) ships use case 1: rear_wetland_polygon=yes
  # for rear_wetland=yes species, with the mainlines-only edge filter
  # `edge_types_explicit: [1000, 1100]` so polygon shorelines/banks
  # don't credit linear `rearing`. The W rule still drives wetland_rearing
  # bucket flag for area rollups.
  csv <- system.file("extdata", "configs", "default", "dimensions.csv",
                     package = "link", mustWork = TRUE)
  out <- withr::local_tempfile(fileext = ".yaml")

  skipped <- character(0)
  withCallingHandlers(
    lnk_rules_build(csv, out, edge_types = "explicit"),
    message = function(m) {
      if (grepl("^Skipping ", conditionMessage(m))) {
        skipped <<- c(skipped, sub("Skipping ([A-Z]+):.*", "\\1",
                                    conditionMessage(m)))
      }
      invokeRestart("muffleMessage")
    })

  dims <- utils::read.csv(csv, stringsAsFactors = FALSE)
  wetland_yes <- dims$species[
    tolower(trimws(dims$rear_wetland)) == "yes" &
    !dims$species %in% skipped]
  r <- yaml::read_yaml(out)
  for (sp in wetland_yes) {
    w <- find_wb_rule(r[[sp]]$rear, "W")
    expect_false(is.null(w))
    expect_setequal(as.integer(w$edge_types_explicit), c(1000L, 1100L))
  }
})

# -- Spawn rule emission ------------------------------------------------------

test_that("spawn_stream=yes emits stream + canal edge_types rule", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "no", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  spawn_rules <- yaml::read_yaml(out)$BT$spawn
  stream_rule <- spawn_rules[[1]]
  expect_setequal(stream_rule$edge_types, c("stream", "canal"))
})

test_that("spawn_stream=yes with edge_types=explicit emits integer codes", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "no", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "explicit")

  spawn_rules <- yaml::read_yaml(out)$BT$spawn
  stream_rule <- spawn_rules[[1]]
  expect_null(stream_rule[["edge_types"]])
  expect_setequal(stream_rule[["edge_types_explicit"]],
                  c(1000L, 1100L, 2000L, 2300L))
})

test_that("spawn_lake=yes emits waterbody_type: L spawn rule", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "SK", "yes", "no", "yes", "yes", "no", "no", "no", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  spawn_rules <- yaml::read_yaml(out)$SK$spawn
  l <- find_wb_rule(spawn_rules, "L")
  expect_false(is.null(l))
})

# -- in_waterbody emission (link#69 / fresh#180) ------------------------------

test_that("spawn_stream_in_waterbody=no emits in_waterbody:false on stream rule", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~spawn_stream_in_waterbody,
    ~rear_lake, ~rear_lake_only, ~rear_no_fw, ~rear_stream,
    ~rear_stream_in_waterbody, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "no", "yes", "no", "no", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "explicit")

  rules <- yaml::read_yaml(out)$BT
  spawn_stream <- rules$spawn[[1]]
  expect_equal(spawn_stream$in_waterbody, FALSE)
  rear_stream <- rules$rear[[1]]
  expect_equal(rear_stream$in_waterbody, FALSE)
})

test_that("rear_stream_in_waterbody=yes omits the field (rule matches in + out of polygons)", {
  # `yes` is the permissive default: no `in_waterbody` filter on the
  # stream rule so it matches segments inside AND outside polygons.
  # The opposite extreme (in_waterbody:true = inside polygons only)
  # has no biological use case for stream rules and is not emitted.
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~spawn_stream_in_waterbody,
    ~rear_lake, ~rear_lake_only, ~rear_no_fw, ~rear_stream,
    ~rear_stream_in_waterbody, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "BT", "no", "yes", "no", "yes", "no", "no", "yes", "yes", "yes", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "explicit")

  rules <- yaml::read_yaml(out)$BT
  spawn_stream <- rules$spawn[[1]]
  expect_equal(spawn_stream$in_waterbody, FALSE)
  rear_stream <- rules$rear[[1]]
  expect_null(rear_stream$in_waterbody)
})

test_that("absent in_waterbody columns omit the field (backward-compat)", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "no", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "explicit")

  rules <- yaml::read_yaml(out)$BT
  expect_null(rules$spawn[[1]]$in_waterbody)
  expect_null(rules$rear[[1]]$in_waterbody)
})

test_that("in_waterbody is NOT applied to the river polygon rule or wetland carve-out", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~spawn_stream_in_waterbody,
    ~rear_lake, ~rear_lake_only, ~rear_no_fw, ~rear_stream,
    ~rear_stream_in_waterbody, ~rear_wetland, ~rear_wetland_polygon,
    ~rear_all_edges, ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "no", "yes", "no", "yes", "no", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "explicit")

  rules <- yaml::read_yaml(out)$BT
  river_rule <- find_wb_rule(rules$spawn, "R")
  expect_false(is.null(river_rule))
  expect_null(river_rule$in_waterbody)
  carve <- Filter(function(r) {
    !is.null(r$edge_types_explicit) &&
      identical(sort(as.integer(r$edge_types_explicit)), c(1050L, 1150L))
  }, rules$rear)
  expect_length(carve, 1L)
  expect_null(carve[[1]]$in_waterbody)
})

test_that("bcfishpass bundle: spawn stream-edge rule carries in_waterbody:false", {
  # `spawn_stream_in_waterbody` is `no` for every species in the bundle —
  # spawn rules must filter to channel-line edges only. Rear is per-species
  # (CO and ST flip to `yes` to admit polygon mainlines), tested separately.
  csv <- system.file("extdata", "configs", "bcfishpass", "dimensions.csv",
                     package = "link", mustWork = TRUE)
  out <- withr::local_tempfile(fileext = ".yaml")
  suppressMessages(lnk_rules_build(csv, out, edge_types = "explicit"))
  r <- yaml::read_yaml(out)

  for (sp in names(r)) {
    for (rr in r[[sp]]$spawn) {
      is_stream_edge <- !is.null(rr$edge_types_explicit) &&
        all(c(1000L, 1100L, 2000L, 2300L) %in% rr$edge_types_explicit)
      if (is_stream_edge) {
        expect_equal(rr$in_waterbody, FALSE,
          info = paste0(sp, ": spawn stream-edge rule expected in_waterbody=FALSE"))
      }
    }
  }
})

test_that("default bundle: rear stream rule omits in_waterbody (matches in+out of polygons)", {
  # Default bundle ships rear_stream_in_waterbody=yes for permissive
  # rearing; spawn_stream_in_waterbody=no for biology. Spawn-stream
  # rules should carry in_waterbody:false; rear-stream rules omit
  # the field (no filter, matches polygon-mainlines too).
  csv <- system.file("extdata", "configs", "default", "dimensions.csv",
                     package = "link", mustWork = TRUE)
  out <- withr::local_tempfile(fileext = ".yaml")
  suppressMessages(lnk_rules_build(csv, out, edge_types = "explicit"))
  r <- yaml::read_yaml(out)

  for (sp in names(r)) {
    for (rr in r[[sp]]$spawn) {
      is_stream_edge <- !is.null(rr$edge_types_explicit) &&
        all(c(1000L, 1100L, 2000L, 2300L) %in% rr$edge_types_explicit)
      if (is_stream_edge) {
        expect_equal(rr$in_waterbody, FALSE, info = paste0(sp, " spawn"))
      }
    }
    for (rr in r[[sp]]$rear) {
      is_stream_edge <- !is.null(rr$edge_types_explicit) &&
        all(c(1000L, 1100L, 2000L, 2300L) %in% rr$edge_types_explicit)
      if (is_stream_edge) {
        expect_null(rr$in_waterbody, info = paste0(sp, " rear"))
      }
    }
  }
})

# -- area_only emission + polygon mainlines filter (link#69 phase 2) ----------

test_that("rear_lake_area_only=yes emits area_only:true on L rule", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_lake_area_only, ~rear_no_fw, ~rear_stream, ~rear_wetland,
    ~rear_all_edges, ~river_skip_cw_min,
    "BT", "no", "yes", "yes", "no", "yes", "no", "yes", "no", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "explicit")

  l <- find_wb_rule(get_rear_rules(out, "BT"), "L")
  expect_false(is.null(l))
  expect_true(isTRUE(l$area_only))
})

test_that("rear_wetland_area_only=yes emits area_only:true on W rule", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_wetland_polygon,
    ~rear_wetland_area_only, ~rear_all_edges, ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "yes", "yes", "yes", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "explicit")

  w <- find_wb_rule(get_rear_rules(out, "BT"), "W")
  expect_false(is.null(w))
  expect_true(isTRUE(w$area_only))
})

test_that("absent area_only column omits the field (backward-compat)", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "BT", "no", "yes", "yes", "no", "no", "yes", "no", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "explicit")

  l <- find_wb_rule(get_rear_rules(out, "BT"), "L")
  expect_false(is.null(l))
  expect_null(l$area_only)
})

test_that("W polygon rule keeps mainlines; L rule takes lake centrelines", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_wetland_polygon,
    ~rear_all_edges, ~river_skip_cw_min,
    "BT", "no", "yes", "yes", "no", "no", "yes", "yes", "yes", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "explicit")

  l <- find_wb_rule(get_rear_rules(out, "BT"), "L")
  expect_setequal(as.integer(l$edge_types_explicit),
                  c(1000L, 1100L, 1200L, 1250L, 1300L, 1350L, 1400L,
                    1450L, 1475L))
  w <- find_wb_rule(get_rear_rules(out, "BT"), "W")
  expect_setequal(as.integer(w$edge_types_explicit), c(1000L, 1100L))
})

test_that("rear_lake_only branch L rule does NOT carry edge filter or area_only", {
  # SK / KO: L rule is the rear classification, must keep matching the
  # whole lake polygon (mainlines + shorelines) without an edge filter.
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_lake_area_only, ~rear_no_fw, ~rear_stream, ~rear_wetland,
    ~rear_all_edges, ~river_skip_cw_min,
    "SK", "no", "yes", "yes", "yes", "yes", "no", "no", "no", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "explicit")

  l <- find_wb_rule(get_rear_rules(out, "SK"), "L")
  expect_false(is.null(l))
  expect_null(l$edge_types_explicit)
  expect_null(l$area_only)
})

test_that("default bundle: rear_lake non-lake-only species carry edge_types filter", {
  csv <- system.file("extdata", "configs", "default", "dimensions.csv",
                     package = "link", mustWork = TRUE)
  out <- withr::local_tempfile(fileext = ".yaml")
  suppressMessages(lnk_rules_build(csv, out, edge_types = "explicit"))
  r <- yaml::read_yaml(out)

  # SK and KO are rear_lake_only — exempt.
  for (sp in setdiff(names(r), c("SK", "KO"))) {
    l <- find_wb_rule(r[[sp]]$rear, "L")
    if (!is.null(l)) {
      expect_setequal(as.integer(l$edge_types_explicit),
                      c(1000L, 1100L, 1200L, 1250L, 1300L, 1350L, 1400L,
                        1450L, 1475L))
    }
    w <- find_wb_rule(r[[sp]]$rear, "W")
    if (!is.null(w)) {
      expect_setequal(as.integer(w$edge_types_explicit), c(1000L, 1100L))
    }
  }
})

test_that("spawn_requires_connected + connected_distance_max attach to every spawn rule", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min, ~spawn_requires_connected, ~spawn_connected_distance_max,
    "SK", "no", "yes", "yes", "yes", "no", "no", "no", "no", "yes",
    "rearing", 3000
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  spawn_rules <- yaml::read_yaml(out)$SK$spawn
  for (r in spawn_rules) {
    expect_equal(r$requires_connected, "rearing")
    expect_equal(r$connected_distance_max, 3000)
  }
})

# -- spawn_connected block emission --------------------------------------------

test_that("spawn_connected block emits when direction set in dimensions", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    ~spawn_requires_connected, ~spawn_connected_distance_max,
    ~spawn_connected_direction, ~spawn_connected_gradient_max,
    ~spawn_connected_cw_min,
    "SK", "no", "yes", "yes", "yes", "no", "no", "no", "no", "yes",
    "rearing", 3000, "downstream", 0.05, 0
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  sc <- yaml::read_yaml(out)$SK$spawn_connected
  expect_false(is.null(sc))
  expect_equal(sc$direction, "downstream")
  expect_equal(sc$gradient_max, 0.05)
  expect_equal(sc$distance_max, 3000)
  expect_equal(sc$channel_width_min, 0)
})

test_that("spawn_connected block absent when direction missing", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "no", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  expect_null(yaml::read_yaml(out)$BT$spawn_connected)
})

# -- Rear precedence: no_fw > lake_only > additive ----------------------------

test_that("rear_no_fw=yes drops all rear rules", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "PK", "no", "yes", "no", "no", "yes", "yes", "yes", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  # rear_no_fw wins — rear_stream / rear_wetland ignored
  rear <- yaml::read_yaml(out)$PK$rear
  expect_true(is.null(rear) || length(rear) == 0)
})

test_that("rear_lake_only=yes produces exactly one L rule, no stream/river/wetland", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "SK", "no", "yes", "yes", "yes", "no", "yes", "yes", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  rear <- yaml::read_yaml(out)$SK$rear
  expect_length(rear, 1)
  expect_equal(rear[[1]]$waterbody_type, "L")
  # Fresh thresholds fallback: SK has rear_lake_ha_min = 200 in
  # fresh's parameters_habitat_thresholds.csv — dimensions column is
  # absent here so the fresh value must come through.
  expect_equal(rear[[1]]$lake_ha_min, 200)
  for (r in rear) {
    expect_null(r[["edge_types"]])
  }
})

test_that("non-numeric rear_lake_ha_min falls through to fresh thresholds fallback", {
  # dimensions has garbage in rear_lake_ha_min; fresh has 200 for SK.
  # The resolver should ignore the garbage and use the fresh fallback.
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min, ~rear_lake_ha_min,
    "SK", "no", "yes", "yes", "yes", "no", "no", "no", "no", "yes", "garbage"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  rear <- yaml::read_yaml(out)$SK$rear
  expect_equal(rear[[1]]$lake_ha_min, 200)
})

test_that("rear_all_edges=yes skips per-edge-type rules", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "no", "yes", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  rear <- yaml::read_yaml(out)$BT$rear
  # rear_all_edges gives exactly ONE empty rule (all edge types
  # accepted). Confirm the rule is present, has no edge filter, and
  # nothing else (no waterbody_type, no edge_types_explicit) snuck in.
  expect_length(rear, 1)
  first <- rear[[1]]
  expect_null(first[["edge_types"]])
  expect_null(first[["edge_types_explicit"]])
  expect_null(first[["waterbody_type"]])
})

# -- River polygon rule + river_skip_cw_min -----------------------------------

test_that("river_skip_cw_min=yes emits river rule with 0-9999 channel_width", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "no", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  rear <- yaml::read_yaml(out)$BT$rear
  river_r <- find_wb_rule(rear, "R")
  expect_false(is.null(river_r))
  expect_equal(river_r$channel_width, c(0, 9999))
})

test_that("river_skip_cw_min=no or missing omits the 0-9999 override", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "BT", "no", "yes", "no", "no", "no", "yes", "no", "no", "no"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  rear <- yaml::read_yaml(out)$BT$rear
  river_r <- find_wb_rule(rear, "R")
  # Invariant: rear_stream=yes always emits an R rule (the river
  # polygon rule). Assert presence first; then assert that without
  # river_skip_cw_min the 0-9999 channel_width override is NOT used.
  expect_false(is.null(river_r))
  expect_false(identical(river_r[["channel_width"]], c(0, 9999)))
})

# -- Species skipping ---------------------------------------------------------

test_that("species not in fresh thresholds are skipped with a message", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min,
    "ZZZ", "no", "yes", "no", "no", "no", "yes", "no", "no", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)

  expect_message(
    lnk_rules_build(csv, out, edge_types = "categories"),
    "Skipping ZZZ: no thresholds")

  r <- yaml::read_yaml(out)
  expect_null(r$ZZZ)
})

# -- Rear stream order bypass -------------------------------------------------

test_that("rear_stream_order_bypass=yes attaches channel_width_min_bypass to stream rule", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min, ~rear_stream_order_bypass,
    "ST", "no", "yes", "no", "no", "no", "yes", "no", "no", "yes", "yes"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")

  rear <- yaml::read_yaml(out)$ST$rear
  stream_rule <- rear[[1]]  # first rule is the stream/canal edge_types
  expect_false(is.null(stream_rule$channel_width_min_bypass))
  expect_equal(stream_rule$channel_width_min_bypass$stream_order_min, 1)
  expect_equal(stream_rule$channel_width_min_bypass$stream_order_max, 1)
  expect_equal(stream_rule$channel_width_min_bypass$stream_order_parent_min, 5)
  # bcfishpass's exception admits only a known width below the minimum
  # (#326); the key rides on every rear rule that carries the bypass, the
  # river-polygon rule as well as the stream rule.
  carrying <- Filter(function(r) !is.null(r$channel_width_min_bypass), rear)
  expect_length(carrying, 2L)
  for (r in carrying) {
    expect_identical(r$channel_width_min_bypass$width_known_below_min, TRUE)
  }
})

test_that("rear_stream_order_bypass=no emits no bypass block on any rule", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland, ~rear_all_edges,
    ~river_skip_cw_min, ~rear_stream_order_bypass,
    "ST", "no", "yes", "no", "no", "no", "yes", "no", "no", "yes", "no"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  lnk_rules_build(csv, out, edge_types = "categories")
  rear <- yaml::read_yaml(out)$ST$rear
  expect_true(all(vapply(rear, function(r) is.null(r$channel_width_min_bypass),
                         logical(1))))
})

# -- shipped default config: regression guard against re-introducing
#    1050 / 1150 / 2100 into spawn or rear-stream predicates ---------------

test_that("default config rules.yaml has no 1050/1150/2100 in spawn or rear-stream predicates", {
  yaml_path <- system.file("extdata", "configs", "default", "rules.yaml",
                           package = "link")
  skip_if(yaml_path == "", "default rules.yaml not installed")
  rules <- yaml::read_yaml(yaml_path)
  forbidden <- c(1050L, 1150L, 2100L)
  for (sp in names(rules)) {
    spawn <- rules[[sp]]$spawn %||% list()
    for (r in spawn) {
      codes <- r[["edge_types_explicit"]]
      if (!is.null(codes)) {
        expect_true(length(intersect(as.integer(codes), forbidden)) == 0L,
          info = sprintf("%s spawn rule contains forbidden code", sp))
      }
    }
    # The stream rule must not carry 1050/1150; the dedicated
    # wetland-flow rule is exactly those two codes (its sole purpose), and
    # since #364 it inherits thresholds (the stream door) in `default`.
    rear <- rules[[sp]]$rear %||% list()
    for (r in rear) {
      codes <- r[["edge_types_explicit"]]
      is_wetland_rule <- !is.null(codes) &&
        identical(sort(as.integer(codes)), c(1050L, 1150L))
      if (!is.null(codes) && !is_wetland_rule) {
        expect_true(length(intersect(as.integer(codes), forbidden)) == 0L,
          info = sprintf("%s rear stream-predicate rule contains forbidden code", sp))
      }
    }
  }
})

test_that("rear_stream_order_parent_min column drives bypass threshold", {
  # Default 5L when bypass=yes and column absent; explicit value when present.
  base <- list(species = "BT", spawn_lake = "no", spawn_stream = "yes",
               rear_lake = "no", rear_lake_only = "no", rear_no_fw = "no",
               rear_stream = "yes", rear_wetland = "no",
               rear_stream_order_bypass = "yes")

  # No column → default 5
  csv <- withr::local_tempfile(fileext = ".csv")
  out <- withr::local_tempfile(fileext = ".yaml")
  utils::write.csv(as.data.frame(base, stringsAsFactors = FALSE), csv,
                   row.names = FALSE)
  suppressMessages(lnk_rules_build(csv, out, edge_types = "explicit"))
  rules <- yaml::read_yaml(out)
  bp <- NULL
  for (rr in rules$BT$rear) {
    if (!is.null(rr$channel_width_min_bypass)) { bp <- rr$channel_width_min_bypass; break }
  }
  expect_false(is.null(bp))
  expect_equal(bp$stream_order_min, 1L)
  expect_equal(bp$stream_order_max, 1L)
  expect_equal(bp$stream_order_parent_min, 5L)

  # Column present, explicit value 7
  with7 <- c(base, list(rear_stream_order_parent_min = "7"))
  csv2 <- withr::local_tempfile(fileext = ".csv")
  out2 <- withr::local_tempfile(fileext = ".yaml")
  utils::write.csv(as.data.frame(with7, stringsAsFactors = FALSE), csv2,
                   row.names = FALSE)
  suppressMessages(lnk_rules_build(csv2, out2, edge_types = "explicit"))
  rules2 <- yaml::read_yaml(out2)
  bp2 <- NULL
  for (rr in rules2$BT$rear) {
    if (!is.null(rr$channel_width_min_bypass)) { bp2 <- rr$channel_width_min_bypass; break }
  }
  expect_equal(bp2$stream_order_parent_min, 7L)

  # Column present but empty → default 5
  with_empty <- c(base, list(rear_stream_order_parent_min = ""))
  csv3 <- withr::local_tempfile(fileext = ".csv")
  out3 <- withr::local_tempfile(fileext = ".yaml")
  utils::write.csv(as.data.frame(with_empty, stringsAsFactors = FALSE), csv3,
                   row.names = FALSE)
  suppressMessages(lnk_rules_build(csv3, out3, edge_types = "explicit"))
  rules3 <- yaml::read_yaml(out3)
  bp3 <- NULL
  for (rr in rules3$BT$rear) {
    if (!is.null(rr$channel_width_min_bypass)) { bp3 <- rr$channel_width_min_bypass; break }
  }
  expect_equal(bp3$stream_order_parent_min, 5L)
})

test_that("rear_stream_order_parent_min has no effect when bypass=no", {
  base <- list(species = "BT", spawn_lake = "no", spawn_stream = "yes",
               rear_lake = "no", rear_lake_only = "no", rear_no_fw = "no",
               rear_stream = "yes", rear_wetland = "no",
               rear_stream_order_bypass = "no",
               rear_stream_order_parent_min = "7")
  csv <- withr::local_tempfile(fileext = ".csv")
  out <- withr::local_tempfile(fileext = ".yaml")
  utils::write.csv(as.data.frame(base, stringsAsFactors = FALSE), csv,
                   row.names = FALSE)
  suppressMessages(lnk_rules_build(csv, out, edge_types = "explicit"))
  rules <- yaml::read_yaml(out)
  for (rr in rules$BT$rear) {
    expect_null(rr$channel_width_min_bypass)
  }
})

test_that("default config rules.yaml retains 1050/1150 in dedicated wetland-rear rule", {
  yaml_path <- system.file("extdata", "configs", "default", "rules.yaml",
                           package = "link")
  skip_if(yaml_path == "", "default rules.yaml not installed")
  rules <- yaml::read_yaml(yaml_path)
  # BT has rear_wetland = yes — wetland-rear rule must be present
  rear <- rules$BT$rear
  wetland_rule <- NULL
  for (r in rear) {
    codes <- r[["edge_types_explicit"]]
    if (!is.null(codes) &&
        identical(sort(as.integer(codes)), c(1050L, 1150L))) {
      wetland_rule <- r
      break
    }
  }
  expect_false(is.null(wetland_rule),
               info = "BT rear should include dedicated wetland rule")
  # Since #364 `default` rears these lines through the stream door: the rule
  # inherits thresholds, is not W-typed and carries no floor, which stays on
  # the W polygon rule (#311).
  expect_null(wetland_rule[["thresholds"]])
  expect_null(wetland_rule[["waterbody_type"]])
  expect_null(wetland_rule[["wetland_ha_min"]])
  w <- Filter(function(r) identical(r$waterbody_type, "W"), rear)
  expect_length(w, 1L)
  expect_equal(w[[1]][["wetland_ha_min"]], 1)
})

# -- Lake centrelines and connected lake / wetland rearing (#310) -------------

lake_cl_codes <- c(1000L, 1100L, 1200L, 1250L, 1300L, 1350L, 1400L, 1450L,
                   1475L)

conn_dims <- function(lake_cdm = NA, wetland_cdm = NA, wetland_ha = NA,
                      sp = "BT", spawn_rc = "", lake_ao = "no",
                      lake_only = "no") {
  streams <- if (lake_only == "yes") "no" else "yes"
  cols <- list(species = sp, spawn_lake = "no", spawn_stream = "yes",
               rear_lake = "yes", rear_lake_only = lake_only,
               rear_lake_area_only = lake_ao, rear_no_fw = "no",
               rear_stream = streams, rear_wetland = streams,
               rear_wetland_polygon = "yes", rear_all_edges = "no",
               river_skip_cw_min = "yes",
               spawn_requires_connected = spawn_rc,
               rear_lake_connected_distance_max = lake_cdm,
               rear_wetland_connected_distance_max = wetland_cdm,
               rear_wetland_ha_min = wetland_ha)
  as.data.frame(cols, stringsAsFactors = FALSE)
}

build_dims <- function(dims, edge_types = "explicit") {
  out <- withr::local_tempfile(fileext = ".yaml", .local_envir = parent.frame())
  csv <- withr::local_tempfile(fileext = ".csv", .local_envir = parent.frame())
  utils::write.csv(dims, csv, row.names = FALSE, na = "")
  suppressMessages(lnk_rules_build(csv, out, edge_types = edge_types))
  out
}

test_that("additive L rear rule admits lake centrelines with no size test", {
  l <- find_wb_rule(get_rear_rules(build_dims(conn_dims()), "BT"), "L")
  expect_setequal(as.integer(l$edge_types_explicit), lake_cl_codes)
  expect_false(l$thresholds)
})

test_that("categories mode: L rear rule uses the same explicit lake codes", {
  rear <- get_rear_rules(build_dims(conn_dims(), "categories"), "BT")
  l <- find_wb_rule(rear, "L")
  expect_null(l[["edge_types"]])
  expect_setequal(as.integer(l$edge_types_explicit), lake_cl_codes)
  expect_false(l$thresholds)
})

test_that("connection distances stamp the first L and first W rear rule only", {
  r <- get_rear_rules(build_dims(conn_dims(5000, 3000, wetland_ha = 1)), "BT")
  stamped <- which(vapply(r, function(x) !is.null(x$requires_connected),
                          logical(1)))
  wt <- vapply(r, function(x) x$waterbody_type %||% "", character(1))
  # The polygon W rule (1000/1100), not the floored 1050/1150 W rule after it.
  expect_identical(wt[stamped], c("W", "L"))
  w <- r[[stamped[1]]]
  expect_setequal(as.integer(w$edge_types_explicit), c(1000L, 1100L))
  expect_equal(w$requires_connected, "spawning")
  expect_equal(w$connected_distance_max, 3000)
  l <- r[[stamped[2]]]
  expect_equal(l$requires_connected, "spawning")
  expect_equal(l$connected_distance_max, 5000)
  # The floored carve-out is a second W rule and carries nothing.
  expect_equal(sum(wt == "W"), 2L)
})

test_that("blank connection distances stamp nothing", {
  r <- get_rear_rules(build_dims(conn_dims()), "BT")
  for (x in r) {
    expect_null(x$requires_connected)
    expect_null(x$connected_distance_max)
  }
})

test_that("a non-positive or non-numeric connection distance errors", {
  expect_error(build_dims(conn_dims(lake_cdm = 0)),
               "rear_lake_connected_distance_max")
  expect_error(build_dims(conn_dims(wetland_cdm = "far")),
               "rear_wetland_connected_distance_max")
})

test_that("a distance on a species with no rule of that type errors", {
  d <- conn_dims(wetland_cdm = 3000)
  d$rear_wetland <- "no"
  expect_error(build_dims(d), "no rear waterbody_type: W rule")
})

test_that("connected rearing is refused where spawning requires rearing", {
  d <- conn_dims(lake_cdm = 3000, sp = "SK", spawn_rc = "rearing",
                 lake_only = "yes")
  expect_error(build_dims(d), "circular")
})

test_that("an area_only spawning anchor is refused where spawning requires rearing", {
  # Additive branch, lake only (no wetland): the L rule is the anchor.
  d <- conn_dims(sp = "SK", spawn_rc = "rearing", lake_ao = "yes")
  d$rear_wetland <- "no"
  expect_error(build_dims(d), "rear_lake_area_only")
  # With a W polygon rule, W comes first and is the anchor: area_only on
  # the lake is allowed, area_only on the wetland is not.
  d <- conn_dims(sp = "SK", spawn_rc = "rearing", lake_ao = "yes")
  expect_no_error(build_dims(d))
  d <- conn_dims(sp = "SK", spawn_rc = "rearing")
  d$rear_wetland_area_only <- "yes"
  expect_error(build_dims(d), "rear_wetland_area_only")
  # Lake-only branch never emits area_only, so the column is ignored.
  d <- conn_dims(sp = "SK", spawn_rc = "rearing", lake_ao = "yes",
                 lake_only = "yes")
  l <- find_wb_rule(get_rear_rules(build_dims(d), "SK"), "L")
  expect_null(l$area_only)
})

test_that("legacy rear_requires_connected columns: empty is ignored, set errors", {
  d <- conn_dims()
  d$rear_requires_connected <- NA
  d$rear_connected_distance_max <- NA
  expect_no_error(build_dims(d))
  d$rear_requires_connected <- "spawning"
  d$rear_connected_distance_max <- 3000
  expect_error(build_dims(d), "rear_lake_connected_distance_max")
})

test_that("default bundle rules load through fresh's validators", {
  skip_if_not(exists(".frs_validate_rear_connected",
                     envir = asNamespace("fresh"), inherits = FALSE))
  csv <- system.file("extdata", "configs", "default", "dimensions.csv",
                     package = "link", mustWork = TRUE)
  th <- system.file("extdata", "configs", "default",
                    "parameters_habitat_thresholds.csv",
                    package = "link", mustWork = TRUE)
  out <- withr::local_tempfile(fileext = ".yaml")
  suppressMessages(lnk_rules_build(csv, out, thresholds = th,
                                   edge_types = "explicit"))
  expect_no_error(fresh::frs_params(rules_yaml = out, csv = th))
  # The committed rules.yaml is this build (up to its date line).
  body <- function(f) {
    grep("^# Generated:", readLines(f), value = TRUE, invert = TRUE)
  }
  expect_identical(body(out), body(sub("dimensions.csv$", "rules.yaml", csv)))
  r <- yaml::read_yaml(out)
  for (sp in c("BT", "CH", "CO", "GR", "RB", "ST", "WCT")) {
    l <- find_wb_rule(r[[sp]]$rear, "L")
    expect_equal(l$requires_connected, "spawning", info = sp)
    expect_gt(l$connected_distance_max, 0)
    w <- find_wb_rule(r[[sp]]$rear, "W")
    if (sp != "GR") expect_equal(w$requires_connected, "spawning", info = sp)
  }
  # CT and DV have no thresholds row, so no rules (their distances are inert).
  expect_null(r$CT)
  expect_null(r$DV)
  for (sp in c("SK", "KO")) {
    for (x in r[[sp]]$rear) expect_null(x$requires_connected, info = sp)
  }
  # CO rears in lakes and wetlands of any size.
  expect_null(find_wb_rule(r$CO$rear, "L")$lake_ha_min)
  expect_null(find_wb_rule(r$CO$rear, "W")$wetland_ha_min)
})

test_that("bcfishpass and default_tuned rules.yaml are unchanged by a rebuild", {
  for (b in c("bcfishpass", "default_tuned")) {
    dir <- system.file("extdata", "configs", b, package = "link", mustWork = TRUE)
    out <- withr::local_tempfile(fileext = ".yaml")
    th <- file.path(dir, "parameters_habitat_thresholds.csv")
    suppressMessages(lnk_rules_build(file.path(dir, "dimensions.csv"), out,
                                     thresholds = th, edge_types = "explicit"))
    body <- function(f) {
      grep("^# Generated:", readLines(f), value = TRUE, invert = TRUE)
    }
    expect_identical(body(out), body(file.path(dir, "rules.yaml")), info = b)
  }
})


# -- Through-wetland door and near-river scope (#364) ------------------------

door_dims <- function(flow = NA, scope = NA, sp = "CH", rear_wetland = "yes",
                      rear_stream = "yes", all_edges = "no", ha_min = 1) {
  d <- tibble::tibble(
    species = sp, spawn_lake = "no", spawn_stream = "yes",
    rear_lake = "no", rear_lake_only = "no", rear_no_fw = "no",
    rear_stream = rear_stream, rear_wetland = rear_wetland,
    rear_wetland_polygon = "yes", rear_all_edges = all_edges,
    river_skip_cw_min = "yes", rear_stream_in_waterbody = "yes",
    rear_wetland_ha_min = ha_min)
  if (!is.na(flow)) d$rear_wetland_flow <- flow
  if (!is.na(scope)) d$rear_near_river <- scope
  d
}

build_door <- function(dims, edge_types = "explicit", thresholds = NULL) {
  out <- withr::local_tempfile(fileext = ".yaml", .local_envir = parent.frame())
  csv <- withr::local_tempfile(fileext = ".csv", .local_envir = parent.frame())
  utils::write.csv(dims, csv, row.names = FALSE)
  args <- list(csv, out, edge_types = edge_types)
  if (!is.null(thresholds)) args$thresholds <- thresholds
  suppressMessages(do.call(lnk_rules_build, args))
  invisible(out)
}

is_flow_rule <- function(r) {
  identical(as.integer(r$edge_types_explicit), c(1050L, 1150L))
}
is_stream_rule <- function(r) {
  identical(as.integer(r$edge_types_explicit), c(1000L, 1100L, 2000L, 2300L))
}

test_that("rear_wetland_flow = stream emits an inheriting 1050/1150 rule", {
  out <- build_door(door_dims("stream"))
  rear <- get_rear_rules(out, "CH")
  flow <- Filter(is_flow_rule, rear)
  expect_length(flow, 1L)
  # inherits: no thresholds: false, never W-typed, no floor
  expect_identical(names(flow[[1]]), "edge_types_explicit")
  # the floor stays on the W polygon rule only
  w <- Filter(function(r) identical(r$waterbody_type, "W"), rear)
  expect_length(w, 1L)
  expect_equal(w[[1]]$wetland_ha_min, 1)
  expect_setequal(as.integer(w[[1]]$edge_types_explicit), c(1000L, 1100L))
})

test_that("rear_wetland_flow = gradient emits the bundle's rear gradient", {
  thr <- withr::local_tempfile(fileext = ".csv")
  x <- utils::read.csv(system.file("extdata", "parameters_habitat_thresholds.csv",
                                   package = "fresh"))
  x$rear_gradient_max[x$species_code == "CH"] <- 0.0321
  utils::write.csv(x, thr, row.names = FALSE)
  out <- build_door(door_dims("gradient"), thresholds = thr)
  flow <- Filter(is_flow_rule, get_rear_rules(out, "CH"))
  expect_length(flow, 1L)
  expect_false(flow[[1]]$thresholds)
  expect_equal(flow[[1]]$gradient, c(0, 0.0321))
  # floored like free: W-typed with the floor, after the polygon rule
  expect_identical(flow[[1]]$waterbody_type, "W")
  # an NA rear_gradient_max stops the build
  x$rear_gradient_max[x$species_code == "CH"] <- NA
  utils::write.csv(x, thr, row.names = FALSE)
  expect_error(build_door(door_dims("gradient"), thresholds = thr),
               "rear_gradient_max")
})

test_that("absent, blank or free reproduces the pre-#364 1050/1150 rule", {
  for (flow in c(NA, "", "free")) {
    out <- build_door(door_dims(flow))
    flow_r <- Filter(is_flow_rule, get_rear_rules(out, "CH"))
    expect_length(flow_r, 1L)
    expect_false(flow_r[[1]]$thresholds, info = flow)
    expect_null(flow_r[[1]]$near_river, info = flow)
  }
})

test_that("each scope stamps near_river: false on exactly the rules outside it", {
  stamped <- function(rules) {
    vapply(rules, function(r) isFALSE(r$near_river), logical(1))
  }
  for (scope in c("both", "stream", "wetland_flow")) {
    rear <- get_rear_rules(build_door(door_dims("stream", scope)), "CH")
    st <- stamped(rear)
    stream_i <- which(vapply(rear, is_stream_rule, logical(1)))
    flow_i <- which(vapply(rear, is_flow_rule, logical(1)))
    r_i <- which(vapply(rear, function(r) identical(r$waterbody_type, "R"),
                        logical(1)))
    lw_i <- which(vapply(rear, function(r) {
      isTRUE(r$waterbody_type %in% c("L", "W"))
    }, logical(1)))
    expect_identical(st[stream_i], scope == "wetland_flow", info = scope)
    expect_identical(st[flow_i], scope == "stream", info = scope)
    expect_true(all(st[r_i]), info = scope)
    expect_false(any(st[lw_i]), info = scope)
    # no rule ever carries a mapping: the builder writes no numbers
    expect_false(any(vapply(rear, function(r) is.list(r$near_river),
                            logical(1))), info = scope)
  }
})

test_that("the river-polygon rule is stamped on spawn and rear; spawn stream is not", {
  out <- build_door(door_dims())
  spawn <- yaml::read_yaml(out)$CH$spawn
  r <- Filter(function(x) identical(x$waterbody_type, "R"), spawn)
  expect_length(r, 1L)
  expect_false(r[[1]]$near_river)
  s <- Filter(is_stream_rule, spawn)
  expect_null(s[[1]]$near_river)
})

test_that("no L/W or thresholds: false rule is ever stamped", {
  for (flow in c("free", "gradient", "stream")) {
    for (scope in c("both", "stream")) {
      d <- door_dims(flow, scope)
      d$rear_lake <- "yes"
      rear <- get_rear_rules(build_door(d), "CH")
      bad <- vapply(rear, function(r) {
        !is.null(r$near_river) &&
          (isTRUE(r$waterbody_type %in% c("L", "W")) || isFALSE(r$thresholds))
      }, logical(1))
      expect_false(any(bad), info = paste(flow, scope))
    }
  }
})

test_that("the all-edges rule counts as the stream rule for the scope", {
  rear <- get_rear_rules(build_door(door_dims("stream", "wetland_flow",
                                              all_edges = "yes")), "CH")
  all_e <- Filter(function(r) is.null(r$edge_types_explicit) &&
                    is.null(r$waterbody_type), rear)
  expect_length(all_e, 1L)
  expect_false(all_e[[1]]$near_river)
  # the stream scope with the all-edges rule would reach 1050/1150 (review)
  expect_error(build_door(door_dims("stream", "stream", rear_stream = "no",
                                    all_edges = "yes")), "rear_all_edges")
})

test_that("dead combinations and unknown values stop the build", {
  expect_error(build_door(door_dims("stream", "wetland_flow",
                                    rear_wetland = "no")),
               "rear_wetland_flow = stream needs rear_wetland = yes")
  expect_error(build_door(door_dims("free", "wetland_flow")),
               "rear_near_river = wetland_flow needs")
  expect_error(build_door(door_dims("gradient", "wetland_flow")),
               "rear_near_river = wetland_flow needs")
  expect_error(build_door(door_dims(NA, "stream", rear_stream = "no")),
               "rear_near_river = stream needs rear_stream = yes")
  expect_error(build_door(door_dims("door")), "rear_wetland_flow must be one of")
  expect_error(build_door(door_dims(NA, "all")), "rear_near_river must be one of")
})

test_that("rules match the pre-#364 builder once the R stamps are removed", {
  # Frozen from link 0.66.7's builder (fixtures/rules_build_0667). The
  # stamps are the only difference in explicit mode; in categories mode the
  # 1050/1150 rule's `edge_types: [wetland]` is also now codes.
  fx <- test_path("fixtures", "rules_build_0667")
  strip <- function(f) {
    x <- readLines(f)
    x[!grepl("^# Generated|^ +near_river: false$", x)]
  }
  for (b in c("default", "bcfishpass")) {
    cfgd <- system.file("extdata", "configs", b, package = "link")
    dims <- utils::read.csv(file.path(cfgd, "dimensions.csv"),
                            stringsAsFactors = FALSE)
    dims$rear_wetland_flow <- NULL
    dims$rear_near_river <- NULL
    # The bcfishpass bundle takes the order-1 exception since #326; the
    # fixture predates it, and the bypass block is covered on its own above.
    dims$rear_stream_order_bypass <- "no"
    for (m in c("explicit", "categories")) {
      out <- build_door(dims, m,
        thresholds = file.path(cfgd, "parameters_habitat_thresholds.csv"))
      want <- strip(file.path(fx, sprintf("%s_%s.yaml", b, m)))
      if (m == "categories") {
        # The category line is either a rule's first key ("  - ") or a
        # later one ("    "), and becomes the explicit codes in place.
        at <- grep("^(  - |    )edge_types: wetland$", want)
        expect_gt(length(at), 0)
        want <- unlist(lapply(seq_along(want), function(i) {
          if (!i %in% at) return(want[i])
          c(sub("edge_types: wetland$", "edge_types_explicit:", want[i]),
            "    - 1050", "    - 1150")
        }))
      }
      expect_identical(strip(out), want, info = paste(b, m))
    }
  }
})

test_that("built rules load through fresh::frs_params()", {
  for (flow in c("free", "gradient", "stream")) {
    for (scope in c("both", "stream", "wetland_flow")) {
      if (scope == "wetland_flow" && flow != "stream") next
      out <- build_door(door_dims(flow, scope))
      expect_no_error(fresh::frs_params(
        csv = system.file("extdata", "parameters_habitat_thresholds.csv",
                          package = "fresh"), rules_yaml = out))
    }
  }
  for (b in c("default", "bcfishpass")) {
    cfgd <- system.file("extdata", "configs", b, package = "link")
    expect_no_error(fresh::frs_params(
      csv = file.path(cfgd, "parameters_habitat_thresholds.csv"),
      rules_yaml = file.path(cfgd, "rules.yaml")))
  }
})

test_that("default carries CH's near-river pair on its through-wetland lines only (#364)", {
  cfg <- lnk_config("default")
  p <- fresh::frs_params(
    csv = cfg$files$parameters_habitat_thresholds$path, rules_yaml = cfg$rules)
  expect_identical(p$CH$near_river$rear$measure, "model")
  expect_equal(p$CH$near_river$rear$channel_width_min, 15)
  expect_equal(p$CH$near_river$rear$discharge_min, 3)
  expect_equal(p$CH$near_river$rear$distance_max, 1000)
  # Every other species carries none.
  others <- setdiff(names(p), "CH")
  expect_true(all(vapply(p[others], function(x) {
    is.null(x$near_river$rear) && is.null(x$near_river$spawn)
  }, logical(1))))
  # Only CH's 1050/1150 rule inherits it: its stream rule opts out.
  rear <- yaml::read_yaml(cfg$rules)$CH$rear
  flow <- Filter(is_flow_rule, rear)
  expect_length(flow, 1L)
  expect_null(flow[[1]]$near_river)
  expect_null(flow[[1]]$thresholds)
  expect_false(Filter(is_stream_rule, rear)[[1]]$near_river)
  specs <- fresh::frs_near_river_specs(params = p, species = names(p),
                                       models = c("cw", "mad"))
  expect_identical(specs$measure, c("channel_width", "discharge"))
})

test_that("a door or scope that cannot apply, or would leak the pair, stops (review)", {
  d <- door_dims("stream")
  d$rear_no_fw <- "yes"
  expect_error(build_door(d), "rear_no_fw or rear_lake_only")
  d <- door_dims(NA, "wetland_flow")
  d$rear_lake_only <- "yes"
  expect_error(build_door(d), "rear_no_fw or rear_lake_only|wetland_flow needs")
  # categories: the `stream` category holds 1050/1150
  expect_error(build_door(door_dims("stream", "stream"), edge_types = "categories"),
               "needs edge_types")
  expect_no_error(build_door(door_dims("stream", "wetland_flow"),
                             edge_types = "categories"))
  # all-edges with the stream scope would give 1050/1150 the pair
  expect_error(build_door(door_dims("stream", "stream", all_edges = "yes")),
               "rear_all_edges = yes would")
})


# -- Columns checked against the dictionary (link#75) ---------------------------

test_that("a column the dictionary does not list warns, and stops under strict", {
  dims <- tibble::tribble(
    ~species, ~spawn_lake, ~spawn_stream, ~rear_lake, ~rear_lake_only,
    ~rear_no_fw, ~rear_stream, ~rear_wetland,
    "BT", "no", "yes", "no", "no", "no", "yes", "no"
  )
  out <- withr::local_tempfile(fileext = ".yaml")
  csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(dims, csv, row.names = FALSE)
  expect_no_warning(lnk_rules_build(csv, out, edge_types = "categories"))
  expect_no_warning(lnk_rules_build(csv, out, edge_types = "categories",
                                    strict = TRUE))
  ref <- yaml::read_yaml(out)

  dims$rear_strem_order <- "yes"
  utils::write.csv(dims, csv, row.names = FALSE)
  expect_warning(lnk_rules_build(csv, out, edge_types = "categories"),
                 "not in dictionary_dimensions.csv.*rear_strem_order")
  expect_identical(yaml::read_yaml(out), ref)
  expect_error(lnk_rules_build(csv, out, edge_types = "categories",
                               strict = TRUE),
               "rear_strem_order")
  expect_error(lnk_rules_build(csv, out, strict = NA), "TRUE or FALSE")
})

test_that("every shipped dimensions.csv passes strict", {
  cfgs <- system.file("extdata", "configs", package = "link")
  for (b in basename(list.dirs(cfgs, recursive = FALSE))) {
    csv <- file.path(cfgs, b, "dimensions.csv")
    if (!file.exists(csv)) next
    thr <- file.path(cfgs, b, "parameters_habitat_thresholds.csv")
    if (!file.exists(thr)) {
      thr <- system.file("extdata", "parameters_habitat_thresholds.csv",
                         package = "fresh")
    }
    out <- withr::local_tempfile(fileext = ".yaml")
    expect_no_error(suppressMessages(
      lnk_rules_build(csv, out, thresholds = thr, edge_types = "explicit",
                      strict = TRUE)
    ), message = b)
  }
})

# -- The top-level sample is default's rules (link#129) -------------------------

test_that("the top-level sample and its dimensions are default's", {
  ext <- system.file("extdata", package = "link")
  body <- function(p) {
    grep("^#", readLines(p, warn = FALSE), value = TRUE, invert = TRUE)
  }
  sample_rules <- file.path(ext, "parameters_habitat_rules.yaml")
  default_rules <- file.path(ext, "configs", "default", "rules.yaml")
  expect_identical(body(sample_rules), body(default_rules))
  md5 <- function(p) unname(tools::md5sum(p))
  expect_identical(md5(file.path(ext, "parameters_habitat_dimensions.csv")),
                   md5(file.path(ext, "configs", "default", "dimensions.csv")))
})
