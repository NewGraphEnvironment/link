# Contract tests for the config data dictionaries.
#
# `data-raw/audit_configs.R` is the pre-trifecta gate, but `data-raw/` is
# .Rbuildignore'd — it never runs for an installed package or in CI. These
# tests are the durable guard: the dictionaries must stay in lockstep with
# the CSVs they describe, or a silently-undocumented column ships.
#
# The `owner` partition encoded here is not a local judgement call. It was
# settled by NewGraphEnvironment/fresh#129 (shipped fresh 0.12.7): fresh owns
# the network-engine params (access + cluster geometry); link owns the
# fish-passage interpretation params (`observation_*`), which were deleted
# from fresh's own parameters_fresh.csv because "fish passage interpretation
# belongs in link, not the network engine".

cfg_dir <- function() system.file("extdata", "configs", package = "link")

bundle_names <- function() basename(list.dirs(cfg_dir(), recursive = FALSE))

read_csv_plain <- function(path) {
  utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
}

# `nzchar(NA)` is TRUE, so a bare nzchar() check would wave through an NA
# cell — exactly the half-authored row these tests exist to catch.
filled <- function(x) !is.na(x) & nzchar(trimws(x))

dict_read <- function(stem) {
  read_csv_plain(file.path(cfg_dir(), paste0("dictionary_", stem, ".csv")))
}

# Resolve through lnk_config() rather than <bundle>/<stem>.csv: a thin bundle
# (`extends:`) carries only what it overrides and inherits the rest.
bundle_cols <- function(bundle, stem) {
  cfg <- lnk_config(bundle)
  path <- if (stem == "dimensions") cfg$dimensions else cfg$files[[stem]]$path
  names(read_csv_plain(path))
}

# Union of a stem's columns across every bundle. Bundles legitimately carry
# different column subsets (bcfishpass's dimensions.csv omits two columns the
# default bundles use), so the dictionary is checked against the union, not
# against any single bundle.
bundle_cols_union <- function(stem) {
  unique(unlist(lapply(bundle_names(), bundle_cols, stem = stem)))
}

# -- dictionary_dimensions ---------------------------------------------------

test_that("dictionary_dimensions has the expected shape", {
  d <- dict_read("dimensions")

  expect_true(all(c("column", "type", "group", "applies_to",
                    "default_when_absent", "description", "emits",
                    "related") %in% names(d)))
  expect_false(any(duplicated(d$column)))
  expect_true(all(filled(d$column)))
  expect_true(all(filled(d$description)))
})

test_that("dictionary_dimensions covers every bundle's dimensions.csv", {
  d <- dict_read("dimensions")

  for (b in bundle_names()) {
    undocumented <- setdiff(bundle_cols(b, "dimensions"), d$column)
    expect_identical(
      undocumented, character(0),
      info = sprintf("bundle %s has undocumented dimensions columns: %s",
                     b, paste(undocumented, collapse = ", "))
    )
  }
})

test_that("dictionary_dimensions has no rows for columns that do not exist", {
  d <- dict_read("dimensions")
  expect_setequal(d$column, bundle_cols_union("dimensions"))
})

# -- dictionary_parameters_fresh ---------------------------------------------

test_that("dictionary_parameters_fresh has the expected shape", {
  d <- dict_read("parameters_fresh")

  expect_true(all(c("column", "type", "group", "owner", "consumed_by",
                    "default_when_absent", "description",
                    "related") %in% names(d)))
  expect_false(any(duplicated(d$column)))
  expect_true(all(filled(d$column)))
  expect_true(all(filled(d$description)))
  expect_true(all(filled(d$consumed_by)))
})

test_that("dictionary_parameters_fresh covers every bundle's parameters_fresh.csv", {
  d <- dict_read("parameters_fresh")

  for (b in bundle_names()) {
    undocumented <- setdiff(bundle_cols(b, "parameters_fresh"), d$column)
    expect_identical(
      undocumented, character(0),
      info = sprintf("bundle %s has undocumented parameters_fresh columns: %s",
                     b, paste(undocumented, collapse = ", "))
    )
  }
})

test_that("dictionary_parameters_fresh has no rows for columns that do not exist", {
  d <- dict_read("parameters_fresh")
  expect_setequal(d$column, bundle_cols_union("parameters_fresh"))
})

# -- the fresh <-> link ownership partition (fresh#129) ----------------------

test_that("every parameters_fresh column declares a valid owner", {
  # Domain check only. Asserting set-equality here would conflate "no bogus
  # owner value" with "both owners are in use" — the link side is pinned by
  # the next test, and a failure there should not also fire here.
  d <- dict_read("parameters_fresh")
  expect_true(all(filled(d$owner)))
  expect_true(all(d$owner %in% c("fresh", "link")))
})

test_that("link owns exactly the observation_* interpretation columns", {
  d <- dict_read("parameters_fresh")

  link_owned <- d$column[d$owner == "link"]
  expect_setequal(link_owned, grep("^observation_", d$column, value = TRUE))
})

test_that("fresh-owned columns match fresh's canonical parameters_fresh.csv", {
  # Cross-package: fresh is Suggests (>= 0.32.0). The contract is that link's
  # bundles are fresh's column set plus link-owned extensions — a column fresh
  # adds that link is missing means link's copy may no longer load through
  # frs_habitat(). Mirrors data-raw/audit_configs.R section 3b.
  skip_if_not_installed("fresh")

  canonical <- system.file("extdata", "parameters_fresh.csv", package = "fresh")
  skip_if(!nzchar(canonical), "fresh's bundled parameters_fresh.csv not found")

  d <- dict_read("parameters_fresh")
  expect_setequal(d$column[d$owner == "fresh"],
                  names(read_csv_plain(canonical)))
})

# -- dictionary_parameters_habitat_thresholds (#282) --------------------------

test_that("dictionary_parameters_habitat_thresholds has the expected shape", {
  d <- dict_read("parameters_habitat_thresholds")

  expect_true(all(c("column", "type", "group", "owner", "consumed_by",
                    "default_when_absent", "description",
                    "related") %in% names(d)))
  expect_false(any(duplicated(d$column)))
  expect_true(all(filled(d$column)))
  expect_true(all(filled(d$description)))
  expect_true(all(filled(d$consumed_by)))
  expect_true(all(d$owner %in% c("fresh", "link")))
})

test_that("dictionary_parameters_habitat_thresholds covers every bundle's CSV", {
  d <- dict_read("parameters_habitat_thresholds")

  for (b in bundle_names()) {
    undocumented <- setdiff(bundle_cols(b, "parameters_habitat_thresholds"),
                            d$column)
    expect_identical(
      undocumented, character(0),
      info = sprintf("bundle %s has undocumented threshold columns: %s",
                     b, paste(undocumented, collapse = ", "))
    )
  }
})

test_that("dictionary_parameters_habitat_thresholds has no rows for absent columns", {
  d <- dict_read("parameters_habitat_thresholds")
  expect_setequal(d$column, bundle_cols_union("parameters_habitat_thresholds"))
})

test_that("every bundle declares its own parameters_habitat_thresholds", {
  # The fallback to fresh's copy is for custom bundles. A shipped bundle that
  # lost its entry would silently run thresholds outside its provenance.
  for (b in bundle_names()) {
    expect_false(
      is.null(lnk_config(b)$files$parameters_habitat_thresholds),
      info = sprintf("bundle %s declares no parameters_habitat_thresholds", b))
  }
})

# -- dictionary_parameters_habitat_method (#286) ------------------------------

test_that("dictionary_parameters_habitat_method has the expected shape", {
  d <- dict_read("parameters_habitat_method")

  expect_true(all(c("column", "type", "group", "owner", "consumed_by",
                    "default_when_absent", "description",
                    "related") %in% names(d)))
  expect_false(any(duplicated(d$column)))
  expect_true(all(filled(d$column)))
  expect_true(all(filled(d$description)))
  expect_true(all(filled(d$consumed_by)))
  expect_true(all(d$owner %in% c("fresh", "link")))
})

test_that("dictionary_parameters_habitat_method matches every bundle's CSV", {
  d <- dict_read("parameters_habitat_method")
  for (b in bundle_names()) {
    expect_setequal(bundle_cols(b, "parameters_habitat_method"), d$column)
  }
})

test_that("every bundle declares its own parameters_habitat_method", {
  # As for thresholds: the fallback to fresh's copy is for custom bundles.
  for (b in bundle_names()) {
    expect_false(
      is.null(lnk_config(b)$files$parameters_habitat_method),
      info = sprintf("bundle %s declares no parameters_habitat_method", b))
  }
})

test_that("every bundle's method table is one valid row per group", {
  # fresh rejects these at classify time, after a WSG's prepare and break
  # phases have already run; catch them at the bundle.
  for (b in bundle_names()) {
    m <- read_csv_plain(lnk_config(b)$files$parameters_habitat_method$path)
    expect_true(all(m$model %in% c("cw", "mad")), info = b)
    expect_false(any(duplicated(m$watershed_group_code)), info = b)
    expect_true(all(filled(m$watershed_group_code)), info = b)
  }
})

test_that("dictionary_parameters_habitat_method matches fresh's method table", {
  # Cross-package: the table is handed to fresh as params_method, so its
  # columns are fresh's contract.
  skip_if_not_installed("fresh")
  canonical <- system.file("extdata", "parameters_habitat_method.csv",
                           package = "fresh")
  skip_if(!nzchar(canonical), "fresh's parameters_habitat_method.csv not found")
  expect_setequal(dict_read("parameters_habitat_method")$column,
                  names(read_csv_plain(canonical)))
})

# -- dictionary_species_pooling / dictionary_species_groups (#290) -----------

# Only bundles that declare the file carry it; a bundle without a tracker pools
# nothing, which is the documented fallback, so absence is not a failure here.
declaring <- function(stem) {
  Filter(function(b) !is.null(lnk_config(b)$files[[stem]]), bundle_names())
}

for (stem in c("species_pooling", "species_groups", "species_modelled",
              "presence_groups", "parameters_barrier_rules",
              "parameters_mapping_code_rules", "parameters_barrier_lifts",
              "observations_link", "crossing_assessments_link")) {
  test_that(sprintf("dictionary_%s has the expected shape", stem), {
    d <- dict_read(stem)
    expect_true(all(c("column", "type", "group", "owner", "consumed_by",
                      "default_when_absent", "description",
                      "related") %in% names(d)))
    expect_false(any(duplicated(d$column)))
    expect_true(all(filled(d$column)))
    expect_true(all(filled(d$description)))
    expect_true(all(d$owner == "link"))
  })

  test_that(sprintf("dictionary_%s matches every declaring bundle's CSV", stem), {
    d <- dict_read(stem)
    bundles <- declaring(stem)
    expect_gt(length(bundles), 0)
    for (b in bundles) {
      expect_setequal(bundle_cols(b, stem), d$column)
    }
  })
}

test_that("species_pooling / species_groups consumed_by refs land on their column", {
  # Hand-maintained file:line refs drift whenever the code above them moves
  # (#290 review round 2 found every one stale). Each link-side ref must point
  # at a line that names its column. Source-tree only: an installed package
  # has no R/ directory.
  src <- testthat::test_path("..", "..", "R")
  skip_if_not(dir.exists(src), "R/ source not available")
  n_refs <- 0L
  for (stem in c("species_pooling", "species_groups", "species_modelled",
                "wsg_species_presence_review", "presence_groups")) {
    d <- dict_read(stem)
    for (i in seq_len(nrow(d))) {
      refs <- regmatches(d$consumed_by[i],
                         gregexpr("R/[A-Za-z0-9_.]+\\.R:[0-9]+", d$consumed_by[i]))[[1]]
      for (ref in refs) {
        n_refs <- n_refs + 1L
        f <- file.path(src, basename(sub(":[0-9]+$", "", ref)))
        n <- as.integer(sub("^.*:", "", ref))
        line <- readLines(f, warn = FALSE)[n]
        # whole token: `scope` must not match `scope_level`, nor `pool`
        # match `species_pooling`
        tok <- paste0("(?<![A-Za-z0-9_])", d$column[i], "(?![A-Za-z0-9_])")
        expect_true(grepl(tok, line, perl = TRUE),
                    info = sprintf("%s %s -> %s", stem, d$column[i], line))
      }
    }
  }
  expect_gt(n_refs, 0)
})

# -- dictionary_wsg_species_presence_review (#402) ---------------------------

# The tracker is not declared under `files:` (a declared file enters
# config_hash, so a review edit would make recompute_readers_check.R refuse an
# earlier partial run's outside readers, and an export of an earlier build
# leave out the bundle files), so it is found by path, not lnk_config().
test_that("dictionary_wsg_species_presence_review matches the tracker", {
  d <- dict_read("wsg_species_presence_review")
  expect_true(all(c("column", "type", "group", "owner", "consumed_by",
                    "default_when_absent", "description",
                    "related") %in% names(d)))
  expect_false(any(duplicated(d$column)))
  expect_true(all(filled(d$description)))
  expect_true(all(d$owner == "link"))
  tracker <- file.path(cfg_dir(), "default", "wsg_species_presence_review.csv")
  expect_true(file.exists(tracker))
  expect_identical(names(read_csv_plain(tracker)), d$column)
  expect_null(lnk_config("default")$files$wsg_species_presence_review)
})

test_that("the tracker's rows are unique and their decisions known", {
  tracker <- read_csv_plain(file.path(cfg_dir(), "default",
                                      "wsg_species_presence_review.csv"))
  k <- paste(tracker$watershed_group_code, tracker$species_code)
  expect_false(any(duplicated(k)))
  expect_true(all(tracker$decision %in% c("pending", "keep", "add", "remove")))
  expect_true(all(tracker$flag %in% c("present_unsupported", "absent_recorded")))
})

# -- The rendered README (link#75) ----------------------------------------------

test_that("configs/README.md is the render of every dictionary", {
  readme <- file.path(cfg_dir(), "README.md")
  expect_true(file.exists(readme))
  shipped <- paste(readLines(readme, warn = FALSE, encoding = "UTF-8"),
                   collapse = "\n")
  rendered <- sub("\n$", "", .lnk_dictionary_readme(cfg_dir()))
  # A stale README fails here; rebuild with data-raw/dictionary_readme_build.R.
  expect_identical(shipped, rendered)
  n_dict <- length(list.files(cfg_dir(), pattern = "^dictionary_[a-z_]+\\.csv$"))
  expect_gt(n_dict, 0L)
  expect_identical(length(gregexpr("\n## `", rendered)[[1]]), n_dict)
})

test_that("the README renderer escapes pipes and newlines in a cell", {
  d <- withr::local_tempdir()
  utils::write.csv(data.frame(column = "a", description = "x | y\nz"),
                   file.path(d, "dictionary_toy.csv"), row.names = FALSE)
  out <- .lnk_dictionary_readme(d)
  expect_match(out, "| a | x \\| y z |", fixed = TRUE)
  utils::write.csv(data.frame(column = "b",
                              description = "(<stage>_x, `a<b`) and `c`"),
                   file.path(d, "dictionary_toy.csv"), row.names = FALSE)
  expect_match(.lnk_dictionary_readme(d),
               "| b | (\\<stage\\>\\_x, `a<b`) and `c` |", fixed = TRUE)
  expect_error(.lnk_dictionary_readme(withr::local_tempdir()), "no dictionary")
})

test_that("every README cell displays as its dictionary cell (cmark-gfm)", {
  # The staleness test compares the README with the renderer's own output, so
  # it cannot see a cell markdown displays differently. This reads the README
  # through cmark-gfm (the parser GitHub uses) and compares each table cell's
  # text with its CSV cell, code-span backticks removed.
  skip_if_not_installed("commonmark")
  skip_if_not_installed("xml2")
  check <- function(dir) {
    md <- .lnk_dictionary_readme(dir)
    doc <- xml2::read_html(commonmark::markdown_html(md, extensions = "table"))
    tabs <- xml2::xml_find_all(doc, "//table")
    files <- sort(list.files(dir, pattern = "^dictionary_[a-z_]+\\.csv$",
                             full.names = TRUE), method = "radix")
    expect_length(tabs, length(files))
    n_cells <- 0L
    for (k in seq_along(files)) {
      d <- utils::read.csv(files[k], check.names = FALSE,
                           colClasses = "character", na.strings = character(),
                           encoding = "UTF-8")
      rows <- xml2::xml_find_all(tabs[[k]], ".//tbody/tr")
      expect_length(rows, nrow(d))
      for (i in seq_len(nrow(d))) {
        shown <- trimws(xml2::xml_text(xml2::xml_find_all(rows[[i]], "./td")))
        src <- gsub("\r?\n", " ", unname(unlist(d[i, ])))
        ticks <- nchar(src) - nchar(gsub("`", "", src, fixed = TRUE))
        src <- ifelse(ticks %% 2L == 0L, gsub("`", "", src, fixed = TRUE), src)
        expect_identical(shown, trimws(src),
                         info = paste(basename(files[k]), "row", i))
        n_cells <- n_cells + length(src)
      }
    }
    n_cells
  }
  csvs <- list.files(cfg_dir(), pattern = "^dictionary_[a-z_]+\\.csv$",
                     full.names = TRUE)
  size <- function(f) {
    d <- utils::read.csv(f, check.names = FALSE, colClasses = "character")
    nrow(d) * ncol(d)
  }
  n_csv <- sum(vapply(csvs, size, numeric(1)))
  expect_identical(check(cfg_dir()), as.integer(n_csv))
  d <- withr::local_tempdir()
  desc <- c("(<stage>_river_*, x) & [l](u) ~s~ \\", "a `x|y` b | c",
            "odd ` tick_x_", "")
  toy <- data.frame(column = c("a", "b", "c", "d"), description = desc)
  utils::write.csv(toy, file.path(d, "dictionary_toy.csv"), row.names = FALSE)
  expect_identical(check(d), 8L)
})

# -- dictionary_parameters_barrier_lifts (#236) -------------------------------
# `default` declares the lifts table since #535 (BT's `salmon` rule), and the
# loop above holds every declaring bundle's CSV to the dictionary. Here the
# dictionary is also held to the reader's column list and to a table the
# reader accepts.

test_that("dictionary_parameters_barrier_lifts matches the reader's columns", {
  d <- dict_read("parameters_barrier_lifts")
  expect_true(all(c("column", "type", "group", "owner", "consumed_by",
                    "default_when_absent", "description",
                    "related") %in% names(d)))
  expect_false(any(duplicated(d$column)))
  expect_true(all(filled(d$description)))
  expect_true(all(d$owner == "link"))
  expect_setequal(d$column, link:::.lnk_lift_rules_required)
  fixture <- as.data.frame(stats::setNames(
    rep(list("x"), length(d$column)), d$column), stringsAsFactors = FALSE)
  fixture$species_code <- "BT"; fixture$barrier_kinds <- "natural"
  fixture$observation_threshold <- "2"; fixture$observation_date_min <- NA
  fixture$observation_buffer_m <- "20"; fixture$observation_control_apply <- "yes"
  pf <- utils::read.csv(file.path(cfg_dir(), "default", "parameters_fresh.csv"))
  r <- link:::.lnk_lift_rules(list(pipeline = list()),
                              list(parameters_fresh = pf,
                                   parameters_barrier_lifts = fixture))
  expect_equal(sum(r$rule == "x"), 1L)
})
