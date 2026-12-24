test_that("lnk_preflight_fresh passes against the real required set", {
  skip_if_not_installed("fresh")
  res <- lnk_preflight_fresh(quiet = TRUE)
  expect_true(res$ok)
  expect_length(res$missing, 0L)
  expect_length(res$missing_internal, 0L)
  expect_length(res$missing_formals, 0L)
  expect_true(res$version_ok)
})

test_that("lnk_preflight_fresh fails when a required export is absent", {
  skip_if_not_installed("fresh")
  # No mocking needed: this name is absent by construction. The premise is
  # asserted rather than assumed, so a future fresh that DID export it fails
  # here — naming the stale fixture — instead of on the behaviour assertion.
  absent <- "frs_definitely_not_exported_by_fresh"
  expect_false(absent %in% getNamespaceExports(asNamespace("fresh")))

  res <- lnk_preflight_fresh(required = c("frs_wsg_outlets", absent),
                             quiet = TRUE)
  expect_false(res$ok)
  expect_identical(res$missing, absent)
  expect_match(res$message, absent, fixed = TRUE)
})

test_that("lnk_preflight_fresh fails when a required internal is absent", {
  skip_if_not_installed("fresh")
  res <- lnk_preflight_fresh(required_internal = ".frs_not_an_internal",
                             quiet = TRUE)
  expect_false(res$ok)
  expect_identical(res$missing_internal, ".frs_not_an_internal")
})

test_that("lnk_preflight_fresh fails when a required argument is absent (#286)", {
  skip_if_not_installed("fresh")
  absent <- "not_a_formal_of_frs_habitat_classify"
  expect_false(absent %in% names(formals(fresh::frs_habitat_classify)))
  res <- lnk_preflight_fresh(
    required_formals = list(frs_habitat_classify = c("params_method", absent)),
    quiet = TRUE)
  expect_false(res$ok)
  expect_identical(res$missing_formals,
                   sprintf("frs_habitat_classify(%s)", absent))
  expect_match(res$message, "missing arguments", fixed = TRUE)
})

test_that("a pre-0.35.0 frs_habitat_classify signature is caught (#286)", {
  # The defect itself: a fresh that exports frs_habitat_classify without
  # params_method. Built as a fake namespace so it needs no old install.
  ns <- new.env()
  ns$frs_habitat_classify <- function(conn, table, to, species, params,
                                      params_fresh, gate, label_block,
                                      barrier_overrides, overwrite,
                                      verbose) {
    NULL
  }
  ns$frs_habitat_predicates <- function(sp_params) NULL
  # fresh 0.58.0's frs_habitat_overlay, before the range rule (#573);
  # frs_habitat_connect arrived with it in 0.59.0, so it is absent here (#132)
  ns$frs_habitat_overlay <- function(conn, from, to, bridge, species,
                                     habitat_types, by, species_col,
                                     verbose) NULL
  # fresh 0.54.0's frs_db_conn, before the connect timeout (#288)
  ns$frs_db_conn <- function(dbname = NULL, host = NULL, port = NULL,
                             user = NULL, password = NULL) {
    NULL
  }
  # fresh 0.46.0's frs_network_features, before the existence walk (#394)
  ns$frs_network_features <- function(conn, segments, features,
                                      segment_id_col, feature_id_col,
                                      direction, aoi, include_equivalents) {
    NULL
  }
  # fresh 0.42.0's frs_order_child, before the width and gradient bounds (#326)
  ns$frs_order_child <- function(conn, table, habitat, species, label,
                                 parent_order_min, child_order_min,
                                 child_order_max, distance_max, verbose) NULL
  # fresh 0.39.0's frs_point_snap, one point at a time (#478); frs_aggregate
  # has taken `where` and `to` since before link pinned fresh
  ns$frs_point_snap <- function(conn, x, y, srid, tolerance, num_features) NULL
  ns$frs_aggregate <- function(conn, points, features, metrics, id_col,
                               direction, where, to, overwrite) NULL
  # fresh 0.61.3 exported none of frs_habitat_models(),
  # frs_near_river_specs() or frs_sql_num() (#654), so none is here
  expected <- c("frs_db_conn(connect_timeout)",
                "frs_habitat_classify(params_method)",
                "frs_habitat_predicates(model)",
                "frs_habitat_predicates(near_river_table)",
                "frs_habitat_predicates(near_river_lfid)",
                "frs_habitat_models(wsg_codes)",
                "frs_habitat_models(params_method)",
                "frs_near_river_specs(params)",
                "frs_near_river_specs(species)",
                "frs_near_river_specs(models)",
                "frs_habitat_overlay(range_mode)",
                "frs_habitat_connect(known)", "frs_habitat_connect(known_col)",
                "frs_habitat_connect(known_species)",
                "frs_habitat_connect(known_upstream)",
                "frs_habitat_connect(range_mode)",
                "frs_network_features(result)",
                "frs_order_child(channel_width_max)",
                "frs_order_child(gradient_max)",
                "frs_point_snap(to)", "frs_point_snap(col_id)",
                "frs_point_snap(col_geom)", "frs_point_snap(col_blk)")
  expect_identical(
    .lnk_fresh_missing_formals(ns, .lnk_fresh_required_formals()), expected)
  # And a function that is absent altogether reports its arguments too.
  expect_identical(
    .lnk_fresh_missing_formals(new.env(), .lnk_fresh_required_formals()),
    append(expected, c("frs_aggregate(where)", "frs_aggregate(to)"),
           after = which(expected == "frs_order_child(gradient_max)")))
})

test_that("link lists no fresh internal (#654)", {
  expect_length(.lnk_fresh_required_internal_formals(), 0L)
  # character(0), not NULL: lnk_preflight_fresh() refuses NULL
  expect_identical(.lnk_fresh_required_internal(), character(0))
})

test_that("the internals list is derived from the formals list", {
  local_mocked_bindings(
    .lnk_fresh_required_internal_formals = function() list(.frs_f = "a"))
  expect_identical(.lnk_fresh_required_internal(), ".frs_f")
})

test_that("each declared internal's formals equal the installed fresh's (#504)", {
  # Exact, unlike the run-time check: a fresh that changes any of these
  # signatures, trailing optional argument included, fails here first, so
  # the list is updated on purpose rather than drifting.
  skip_if_not_installed("fresh")
  ns <- asNamespace("fresh")
  for (fn in names(.lnk_fresh_required_internal_formals())) {
    expect_identical(names(formals(get(fn, envir = ns))),
                     .lnk_fresh_required_internal_formals()[[fn]],
                     info = fn)
  }
  res <- lnk_preflight_fresh(quiet = TRUE)
  expect_length(res$mismatched_internal_formals, 0L)
})

test_that("a changed internal signature fails and is named (#504)", {
  want <- list(.frs_f = c("a", "b", "c"))
  check <- function(f) {
    ns <- new.env()
    ns$.frs_f <- f
    .lnk_fresh_mismatched_internal_formals(ns, want)
  }
  expect_length(check(function(a, b, c) NULL), 0L)
  # reordered: a positional call would bind b's value to c
  expect_identical(check(function(a, c, b) NULL),
                   ".frs_f(want: a, b, c; have: a, c, b)")
  # renamed
  expect_identical(check(function(a, b, d) NULL),
                   ".frs_f(want: a, b, c; have: a, b, d)")
  # dropped
  expect_identical(check(function(a, b) NULL),
                   ".frs_f(want: a, b, c; have: a, b)")
  # a trailing formal with a default passes; one without fails
  expect_length(check(function(a, b, c, d = 1) NULL), 0L)
  expect_identical(check(function(a, b, c, d) NULL),
                   ".frs_f(want: a, b, c; have: a, b, c, d)")
  # an object that is not a closure is a mismatch, not a pass
  ns <- new.env()
  ns$.frs_f <- 1
  expect_identical(.lnk_fresh_mismatched_internal_formals(ns, want),
                   ".frs_f(want: a, b, c; have: not a closure)")
  # absent: reported by missing_internal, not here
  expect_length(.lnk_fresh_mismatched_internal_formals(new.env(), want), 0L)
})

test_that("lnk_preflight_fresh fails and reports a changed internal signature", {
  # Against the real fresh: a declared order the installed frs_habitat_models
  # does not have, as a reorder in fresh would present. An export stands in
  # for an internal, so this does not depend on one fresh may drop.
  skip_if_not_installed("fresh")
  want <- list(frs_habitat_models = c("params_method", "wsg_codes"))
  res <- lnk_preflight_fresh(required_internal_formals = want, quiet = TRUE)
  expect_false(res$ok)
  expect_length(res$mismatched_internal_formals, 1L)
  expect_match(res$mismatched_internal_formals,
               "^frs_habitat_models\\(want: params_method, wsg_codes; ")
  expect_match(res$message, "changed internal signatures", fixed = TRUE)
})

test_that("required formals name functions in the required export set", {
  expect_true(all(names(.lnk_fresh_required_formals()) %in%
                    .lnk_fresh_required()))
})

test_that("lnk_preflight_fresh fails a version floor above the installed", {
  skip_if_not_installed("fresh")
  res <- lnk_preflight_fresh(min_version = "999.0.0", quiet = TRUE)
  expect_false(res$ok)
  expect_false(res$version_ok)
})

test_that("lnk_preflight_fresh reports rather than errors when fresh is absent", {
  # The absent-package branch must return ok = FALSE, not throw — the shell
  # caller needs to distinguish "assertion failed" from "R itself blew up".
  #
  # Mocked at link's own `.lnk_fresh_ns()`, not at `base::asNamespace`:
  # mocking base breaks every other namespace lookup in the file, including
  # testthat's own, and turns this into an error rather than a result.
  local_mocked_bindings(
    .lnk_fresh_ns = function() NULL,
    .lnk_pkg_version_or_na = function(pkg) NA_character_)
  res <- lnk_preflight_fresh(quiet = TRUE)
  expect_false(res$ok)
  expect_true(is.na(res$version))
  expect_setequal(res$missing, .lnk_fresh_required())
  expect_length(res$mismatched_internal_formals,
                length(.lnk_fresh_required_internal_formals()))
  expect_match(res$message, "not installed")
})

test_that("the required set names only symbols fresh actually exports", {
  # Guards a typo in the curated list itself, which would otherwise make the
  # check fail on every host for a reason that has nothing to do with fresh.
  skip_if_not_installed("fresh")
  expect_length(
    setdiff(.lnk_fresh_required(), getNamespaceExports(asNamespace("fresh"))),
    0L)
  # exists() reads only the first name, so test each one.
  for (nm in .lnk_fresh_required_internal()) {
    expect_true(exists(nm, envir = asNamespace("fresh"), inherits = FALSE),
                info = nm)
  }
})

test_that("every fresh:: call site in link is declared as required", {
  # The drift guard. A PR that adds a `fresh::frs_new_thing()` call without
  # declaring it would otherwise ship a check that passes while the pipeline
  # breaks on any host with an older fresh.
  #
  # `.lnk_fresh_callsites()` walks link's own namespace, so it measures the
  # code that will actually run rather than a source directory that does not
  # exist in an installed package.
  callsites <- .lnk_fresh_callsites()
  expect_gt(length(callsites), 0L)   # an empty scan is not a pass
  expect_length(setdiff(callsites, .lnk_fresh_required()), 0L)
})

test_that(".lnk_fresh_callsites finds a symbol used only as a default argument", {
  # lnk_wsg_downstream_check(outlets = fresh::frs_wsg_outlets()) is reachable
  # only through formals(), and it is one of the two symbols link#246 is about.
  # A walker that read bodies alone would miss it and report a clean scan.
  expect_true("frs_wsg_outlets" %in% .lnk_fresh_callsites())
})

test_that("every getFromNamespace() call on fresh is a pinned internal (#504)", {
  expect_setequal(.lnk_fresh_internal_callsites(),
                  .lnk_fresh_required_internal())
})

test_that("the walk over link's namespace finds a getFromNamespace() call on fresh", {
  # The list is empty, so the test above passes on a walk that reads nothing.
  # This plants a call in a binding of link's namespace and requires the walk
  # to find it.
  local_mocked_bindings(.lnk_fresh_ns = function() {
    utils::getFromNamespace(".frs_planted", "fresh")
  })
  expect_identical(.lnk_fresh_internal_callsites(), ".frs_planted")
})

test_that(".lnk_fresh_callsites finds a fresh function passed as a value (#654)", {
  # fresh::frs_sql_num is handed to vapply() in .lnk_near_river_pair_sets(),
  # never called by name, and a walk of call heads alone does not see it.
  local_mocked_bindings(.lnk_fresh_ns = function() {
    vapply(1, fresh::frs_planted_value, "")
  })
  expect_true("frs_planted_value" %in% .lnk_fresh_callsites())
})

test_that(".lnk_fresh_internal_calls_in reads every call shape", {
  f <- function(x) {
    a <- getFromNamespace(".frs_bare", "fresh")
    b <- utils::getFromNamespace(".frs_double", "fresh")
    c <- utils:::getFromNamespace(".frs_triple", "fresh")
    d <- utils::getFromNamespace(ns = "fresh", x = ".frs_named")
    e <- getFromNamespace("other_fn", "stats")
    g <- getFromNamespace("own_fn")
    x
  }
  expect_identical(.lnk_fresh_internal_calls_in(f),
                   sort(c(".frs_bare", ".frs_double", ".frs_triple",
                          ".frs_named")))
  # in a default argument too
  h <- function(k = getFromNamespace(".frs_default", "fresh")) k
  expect_identical(.lnk_fresh_internal_calls_in(h), ".frs_default")
})

test_that(".lnk_fresh_internal_calls_in refuses what it cannot read", {
  nm <- ".frs_x"
  pkg <- "fresh"
  f_x <- function() getFromNamespace(nm, "fresh")
  f_ns <- function() utils::getFromNamespace(".frs_x", pkg)
  expect_error(.lnk_fresh_internal_calls_in(f_x), "non-literal `x`")
  expect_error(.lnk_fresh_internal_calls_in(f_ns), "non-literal `ns`")
})

test_that(".lnk_fresh_floor parses the pin out of DESCRIPTION", {
  expect_identical(
    .lnk_fresh_floor(list(Imports = "DBI, fresh (>= 0.33.0), yaml")),
    "0.33.0")
  expect_identical(
    .lnk_fresh_floor(list(Imports = "DBI, fresh(>=1.2.3)")),
    "1.2.3")
  expect_identical(.lnk_fresh_floor(list(Imports = "DBI, yaml")), "0.0.0")
  expect_identical(.lnk_fresh_floor(list()), "0.0.0")
})

test_that("link's real DESCRIPTION declares a fresh floor", {
  # If fresh is ever moved back to Suggests or the floor dropped, this fires.
  # The floor is what forces pak to resolve the Remotes pin on the cyphers.
  expect_true(utils::compareVersion(.lnk_fresh_floor(), "0.33.0") >= 0L)
})

test_that("the fresh floor is the version the Remotes pin installs", {
  # A floor below the pin lets a host on an older fresh pass the preflight:
  # since link#409 the recompute's speed comes from the pinned fresh's scoped
  # downstream walk, and an older one gives the same answers more slowly.
  remotes <- utils::packageDescription("link")$Remotes
  skip_if(is.null(remotes) || is.na(remotes), "no Remotes field in this DESCRIPTION")
  tag <- regmatches(remotes, regexpr("NewGraphEnvironment/fresh@v[0-9.]+", remotes))
  expect_length(tag, 1L)
  expect_identical(sub(".*@v", "", tag), .lnk_fresh_floor())
})

test_that("lnk_preflight_fresh validates its arguments", {
  expect_error(lnk_preflight_fresh(required = character(0)))
  expect_error(lnk_preflight_fresh(required = ""))
  expect_error(lnk_preflight_fresh(min_version = ""))
  expect_error(lnk_preflight_fresh(quiet = NA))
  expect_error(lnk_preflight_fresh(required_internal_formals = list("x")))
  expect_error(lnk_preflight_fresh(
    required_internal_formals = list(.frs_f = 1)))
})
