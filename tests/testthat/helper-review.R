# Inputs for the habitat review set (link#332), small and complete: a habitat
# export tree of two configs and a grades set beside it, written by the same
# writers the real ones come from, with every part an argument a test can edit.
#
# Two groups. BT is in ADMS (blue line 10, two segments) and BULK (20), graded
# for rearing and with no grades for spawning; CO is in BULK only, its rearing
# grades withheld; WCT has keys and is modelled in neither.

review_rows <- function(config = c("tuned", "default")) {
  one <- data.frame(
    species = c("BT", "BT", "BT", "CO"),
    watershed_group_code = c("ADMS", "ADMS", "BULK", "BULK"),
    blue_line_key = c(10L, 10L, 20L, 20L),
    downstream_route_measure = c(0, 100.25, 0, 0),
    upstream_route_measure = c(100.25, 250, 80, 80),
    linear_feature_id = c(1L, 1L, 2L, 2L),
    stream_order = c(3L, 3L, 6L, 6L),
    edge_type = c(1000L, 1000L, 1250L, 1250L),
    length_metre = c(100.25, 149.75, 80, 80),
    accessible = c(TRUE, FALSE, TRUE, TRUE),
    access = c(2L, 0L, 1L, 1L),
    spawning = c(TRUE, FALSE, FALSE, TRUE),
    rearing = c(TRUE, FALSE, TRUE, FALSE),
    mapping_code_barrier = c("NONE", NA, "NONE", "NONE"),
    stringsAsFactors = FALSE)
  one$code <- ifelse(one$watershed_group_code == "ADMS", "100", "400")
  out <- do.call(rbind, lapply(config, function(cf) cbind(config = cf, one)))
  # the default draws less rearing for BT
  out$rearing[out$config == "default" & out$blue_line_key == 20L] <- FALSE
  out
}

review_keys <- function() {
  k <- data.frame(
    species_code = rep(c("BT", "CO", "WCT"), each = 2L),
    stage = rep(c("rear", "spawn"), 3L),
    status = c("tuned", "no response", "tuned", "no response", "underpowered",
               "no response"),
    drawn = c("published", "default", "part", "default", "default", "default"),
    grades = c("graded", "none", "withheld", "none", "withheld", "none"),
    groups = c("BULK;ADMS", "ADMS;BULK", "BULK", "BULK", NA, NA),
    stringsAsFactors = FALSE)
  k$rule_id <- paste0(k$species_code, "_", k$stage, "_v1")
  k$rule_published <- ifelse(k$grades == "none", NA, "mad>=0.35")
  k$rule_drawn <- "mad>=0.041"
  k$difference <- ifelse(k$drawn == "part", "no upper gradient", NA)
  # more digits than JSON writers keep by default
  k$reference <- ifelse(k$grades == "graded", 0.1 + 0.2, NA)
  k$link_config <- "tuned"
  k$link_run_uid <- "U-tuned"
  k
}

review_grades <- function() {
  x <- review_rows("tuned")
  x <- x[, c("blue_line_key", "downstream_route_measure",
             "upstream_route_measure", "watershed_group_code",
             "linear_feature_id", "length_metre", "species", "accessible")]
  names(x)[names(x) == "species"] <- "species_code"
  x$stage <- "rear"
  x$stream_branch <- TRUE
  x$grade <- c(0.5, NA, 0.9, NA)
  x$grade_class <- c("0.4-0.6", NA, "0.8-1", NA)
  x$no_grade <- c(NA, "not_accessible", NA, "withheld")
  x$rule_id <- paste0(x$species_code, "_rear_v1")
  x
}

# Rewrite a JSON file through `f`.
review_json_edit <- function(path, f) {
  x <- f(jsonlite::fromJSON(path, simplifyVector = FALSE))
  jsonlite::write_json(x, path, auto_unbox = TRUE, digits = NA, null = "null",
                       na = "null")
}

# Write a grades set: a part per species and stage, the key table, the
# manifest, and crate's receipt over them. `edit` changes the manifest.
local_review_grades <- function(keys = review_keys(), grades = review_grades(),
                                edit = identity, receipt = identity,
                                env = parent.frame()) {
  d <- withr::local_tempdir(.local_envir = env)
  spec <- link:::.lnk_review_grade_cols
  entry <- function(path, n) {
    f <- file.path(d, path)
    list(path = path, rows = n, bytes = file.size(f),
         sha256 = digest::digest(f, algo = "sha256", file = TRUE))
  }
  parts <- lapply(split(grades, paste(grades$species_code, grades$stage)),
                  function(x) {
    p <- sprintf("grades/species_code=%s/stage=%s/part.parquet",
                 x$species_code[1], x$stage[1])
    link:::.lnk_parquet_write(x[names(spec$grades)], file.path(d, p))
    c(entry(p, nrow(x)), list(keys = list(species_code = x$species_code[1],
                                          stage = x$stage[1])))
  })
  # the published key table also holds columns link's build does not read
  key_cols <- c(spec$keys, reference = "double")
  link:::.lnk_parquet_write(keys[names(key_cols)],
                            file.path(d, "keys.parquet"))
  m <- list(
    manifest_version = 1L, id = "habitat/review_grade",
    provenance = list(link_config = "tuned", link_run_uid = "U-tuned",
                      link_config_hash = "sha256:tuned",
                      groups = c("BULK", "ADMS")),
    files = list(
      list(table = "grades", parts = unname(parts),
           schema = as.list(spec$grades)),
      c(list(table = "keys", schema = as.list(key_cols)),
        entry("keys.parquet", nrow(keys)))))
  mp <- file.path(d, "manifest.json")
  jsonlite::write_json(m, mp, auto_unbox = TRUE, digits = NA)
  crate::crt_receipt_write(
    d, output = list(name = "review_grade"),
    recipe = list(code = list(knowledge = list(
      commit = strrep("a", 40), version = "0.1.0", dirty = FALSE))),
    result = list(parts = c("keys.parquet", vapply(unname(parts), function(p)
      p$path, character(1)))), lockfile = NULL, publish = TRUE)
  review_json_edit(mp, edit)
  review_json_edit(file.path(d, "receipt.json"), receipt)
  mp
}

# Write the habitat export's side: a rollup tree, its manifest completed with
# what the export records of each config's builds.
local_review_habitat <- function(rows = review_rows(), edit = identity,
                                 drop = NULL, env = parent.frame()) {
  root <- local_rollup_tree(rows, drop = drop, env = env)
  mp <- file.path(root, "manifest.json")
  review_json_edit(mp, function(m) {
    m$configs <- lapply(m$configs, function(e) {
      e$wsgs <- as.list(vapply(e$runs, function(r) r$watershed_group_code,
                               character(1)))
      e$exported_by <- list(link_version = "0.1.0")
      e$runs <- lapply(e$runs, function(r) {
        c(r, list(run_uid = paste0("U-", e$config), token_cut = "cut",
                  token_acc = "acc", token_grad = "grad", token_flow = "flow",
                  discharge_source = "wet"))
      })
      e
    })
    edit(m)
  })
  mp
}

# A two-point line as little-endian WKB.
review_wkb <- function(x0, y0, x1, y1) {
  c(as.raw(1L), writeBin(c(2L, 2L), raw(), endian = "little"),
    writeBin(as.double(c(x0, y0, x1, y1)), raw(), endian = "little"))
}

# Build with no database: each segment's line is a stand-in of its own.
review_build <- function(habitat, grades, dir, ..., state = NULL) {
  skip_if_not_installed("duckdb")
  if (is.null(state)) state <- list(sha = strrep("b", 40), dirty = FALSE)
  testthat::local_mocked_bindings(
    .lnk_review_lines = function(conn, seg, fwa = NULL) {
      x <- 1e6 + seg$blue_line_key + 0.1
      y <- 6e5 + seg$downstream_route_measure
      out <- data.frame(i = seg$i, xmin = x, ymin = y, xmax = x + 1,
                        ymax = y + 1)
      out$wkb <- lapply(seq_along(x), function(i) {
        review_wkb(x[i], y[i], x[i] + 1, y[i] + 1)
      })
      out
    },
    .lnk_review_postgis = function(conn) "3.5.2",
    .lnk_pkg_git_state = function(pkg) state, .package = "link")
  # not setup.R's fake_conn(), which a helper cannot see under devtools::test()
  conn <- structure(list(), class = "DBIConnection")
  lnk_review_build(conn, lnk_catalog(habitat), grades, dir,
                   config = "tuned", config_default = "default", ...)
}
