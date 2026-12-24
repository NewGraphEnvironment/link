# The roll-up table beside the tiles (#631). The FWA line lookup is mocked but
# in the last tests, so everything else runs with no database.

rollup_build <- function(root, ...) {
  lnk_scenario_rollup(DBI::ANSI(), lnk_catalog(file.path(root, "manifest.json")),
                      root, ...)
}
rollup_read <- function(root, e) {
  utils::read.csv(file.path(root, e$key), colClasses = c(km = "numeric"),
                  na.strings = "", stringsAsFactors = FALSE)
}

test_that("the contract names the columns written, and its fingerprint is pinned", {
  ct <- .lnk_rollup_contract()
  expect_equal(as.integer(ct$version), 1L)
  expect_identical(.lnk_rollup_key(ct), "rollup/v1/habitat_km.csv")
  expect_true(all(unlist(ct$habitats) %in% names(.lnk_export_cols())))
  # Do not update the literal: a change to what the key holds is a new contract
  # version (rollup/v2/, its own YAML) with its own row.
  expect_identical(.lnk_rollup_fingerprints[["1"]],
                   "caf8687ce3df78f6745e30cea4592a3f")
  expect_identical(.lnk_rollup_fingerprint(), .lnk_rollup_fingerprint_pinned())
  y <- ct
  y$km_decimals <- 3L
  f <- withr::local_tempfile(fileext = ".yaml")
  yaml::write_yaml(y, f)
  expect_false(identical(.lnk_rollup_fingerprint(f), .lnk_rollup_fingerprint()))
  # both queries are in it
  now <- .lnk_rollup_fingerprint()
  local({
    local_mocked_bindings(.lnk_sql_waterbody_class = function() "'stream'")
    expect_false(identical(.lnk_rollup_fingerprint(), now))
  })
  local({
    local_mocked_bindings(.lnk_rollup_sums_sql = function(ct) "SELECT 1")
    expect_false(identical(.lnk_rollup_fingerprint(), now))
  })
  y <- ct
  y$cols <- NULL
  yaml::write_yaml(y, f)
  expect_error(.lnk_rollup_contract(f), "lacks cols")
})

test_that("the lookup reads the rollup's own waterbody and connection rules", {
  sql <- .lnk_rollup_lines_sql()
  expect_match(sql, .lnk_sql_waterbody_class(), fixed = TRUE)
  expect_match(sql, .lnk_sql_lake_connection(), fixed = TRUE)
  expect_match(sql, .lnk_sql_waterbody_join(), fixed = TRUE)
})

test_that("km group by access, token and waterbody, with zero rows and known habitat", {
  skip_if_not_installed("duckdb")
  local_rollup_lines()
  root <- local_rollup_tree()
  e <- rollup_build(root)
  x <- rollup_read(root, e)
  expect_identical(names(x), c("config", "barrier_scenario",
                               "watershed_group_code", "species", "habitat",
                               "access", "mapping_code_barrier", "waterbody",
                               "km"))
  got <- paste(x$species, x$habitat, x$access, x$mapping_code_barrier,
               x$waterbody, sprintf("%.6f", x$km))
  expect_identical(got, c(
    # known habitat above a barrier: access 0, no token, a row of its own
    "BT rearing 0 NA wetland 0.070000",
    "BT rearing 1 MODELLED lake 0.300000",
    "BT rearing 1 MODELLED lake_connection 0.040000",
    "BT rearing 2 NONE stream 0.100000",
    "BT spawning 2 NONE stream 0.250000",
    # modelled, none of either habitat
    "CO rearing NA NA NA 0.000000",
    "CO spawning NA NA NA 0.000000"))
  expect_identical(unique(x$config), "cfga")
  expect_identical(unique(x$barrier_scenario), "status")
  expect_identical(unique(x$watershed_group_code), "ADMS")

  # the entry describes the file and names what it was built from
  f <- file.path(root, e$key)
  expect_identical(e$md5, unname(tools::md5sum(f)))
  expect_identical(e$bytes, as.numeric(file.size(f)))
  expect_equal(e$rows, 7)
  cat <- lnk_catalog(file.path(root, "manifest.json"))
  expect_identical(vapply(e$sources, `[[`, "", "key"), sort(cat$key))
  expect_identical(vapply(e$sources, `[[`, "", "md5"), cat$md5[order(cat$key)])
  expect_identical(e$build$contract_version, 1L)
  expect_identical(e$build$contract_fingerprint, .lnk_rollup_fingerprint())
  # LF line ends, a header, no quoting
  raw <- readBin(f, "raw", file.size(f))
  expect_false(as.raw(0x0d) %in% raw)
  expect_false(as.raw(0x22) %in% raw)
  expect_identical(raw[length(raw)], as.raw(0x0a))
})

test_that("two builds from one root write the same bytes", {
  skip_if_not_installed("duckdb")
  local_rollup_lines()
  root <- local_rollup_tree()
  a <- rollup_build(root)
  b <- rollup_build(root)
  expect_identical(a$md5, b$md5)
})

test_that("a group whose only rearing is lake connection lines has no zero row", {
  skip_if_not_installed("duckdb")
  local_rollup_lines()
  rows <- rollup_rows()
  rows$rearing <- rows$rearing & rows$linear_feature_id == 3L
  root <- local_rollup_tree(rows)
  x <- rollup_read(root, rollup_build(root))
  r <- x[x$species == "BT" & x$habitat == "rearing", ]
  expect_identical(r$waterbody, "lake_connection")
})

test_that("each group's scenario is its own build's rules, found in files[] by hash", {
  skip_if_not_installed("duckdb")
  local_rollup_lines()
  a <- rollup_rows("cfga")
  b <- rollup_rows("cfgb")
  b2 <- b
  b2$watershed_group_code <- "BULK"
  b2$blue_line_key <- b2$blue_line_key + 100L
  c3 <- rollup_rows("cfgc")
  runs <- data.frame(
    config = c("cfga", "cfgb", "cfgb", "cfgc"),
    wsg = c("ADMS", "ADMS", "BULK", "ADMS"),
    config_hash = paste0("sha256:", c("aa", "b1", "b2", "cc")))
  files <- c(
    # out of order and repeated: sorted, once each
    "config/sha256-aa/parameters_barrier_rules.csv" =
      rollup_rules_csv(c("outlet_drop", "dam_status", "outlet_drop", "Zed")),
    # inherited: under extends/<bundle>/
    "config/sha256-b1/extends/cfga/parameters_barrier_rules.csv" =
      rollup_rules_csv("first"),
    "config/sha256-b2/parameters_barrier_rules.csv" =
      rollup_rules_csv("second"),
    # a bundle that declares no rules file ran the built-in rule
    "config/sha256-cc/rules.yaml" = "x: 1")
  root <- local_rollup_tree(rbind(a, b, b2, c3), runs, files)
  e <- rollup_build(root)
  x <- rollup_read(root, e)
  s <- unique(x[, c("config", "watershed_group_code", "barrier_scenario")])
  expect_identical(paste(s$config, s$watershed_group_code, s$barrier_scenario),
                   c("cfga ADMS Zed;dam_status;outlet_drop", "cfgb ADMS first",
                     "cfgb BULK second", "cfgc ADMS status"))
  br <- e$barrier_rules
  expect_identical(vapply(br, `[[`, "", "config_hash"),
                   paste0("sha256:", c("aa", "b1", "b2", "cc")))
  expect_identical(vapply(br, `[[`, TRUE, "built_in"),
                   c(FALSE, FALSE, FALSE, TRUE))
  expect_identical(br[[2]]$key, names(files)[2])
  expect_identical(br[[2]]$md5,
                   unname(tools::md5sum(file.path(root, names(files)[2]))))
  expect_null(br[[4]]$key)
})

test_that("a build whose rules the root cannot vouch for is refused, by config", {
  skip_if_not_installed("duckdb")
  local_rollup_lines()
  rules <- rollup_rules_csv("status")
  k <- "config/sha256-cfga/parameters_barrier_rules.csv"
  # no copy of the bundle
  root <- local_rollup_tree(files = c("config/sha256-zz/rules.yaml" = "x: 1"))
  expect_error(rollup_build(root), "cfga.*sha256:cfga.*no copy")
  # another hash that starts the same is not a copy
  root <- local_rollup_tree(files = c(
    "config/sha256-cfgabc/parameters_barrier_rules.csv" = rules))
  expect_error(rollup_build(root), "no copy")
  # two rules files
  root <- local_rollup_tree(files = stats::setNames(c(rules, rules), c(
    k, "config/sha256-cfga/extends/x/parameters_barrier_rules.csv")))
  expect_error(rollup_build(root), "cfga.*2 rules files")
  # a copy whose bytes are not the manifest's
  root <- local_rollup_tree()
  write("x", file.path(root, k), append = TRUE)
  expect_error(rollup_build(root), "cfga.*does not match the manifest")
  # a copy with no usable rule id
  root <- local_rollup_tree(files = stats::setNames(rollup_rules_csv("a;b"), k))
  expect_error(rollup_build(root), "cfga.*rule_id")
  root <- local_rollup_tree(files = stats::setNames("rule_id,notes", k))
  expect_error(rollup_build(root), "cfga.*rule_id")
  # nothing was written by any of them
  expect_false(dir.exists(file.path(root, "rollup")))
})

test_that("segments that would sum wrong are refused, naming the cause and config", {
  skip_if_not_installed("duckdb")
  local_rollup_lines()
  refuse <- function(edit, pattern, ...) {
    rows <- rbind(rollup_rows("cfga"), edit(rollup_rows("cfgb")))
    root <- local_rollup_tree(rows, ..., env = parent.frame())
    err <- expect_error(rollup_build(root), pattern)
    expect_match(conditionMessage(err), "cfgb")
    expect_no_match(conditionMessage(err), "cfga")
    expect_false(dir.exists(file.path(root, "rollup")))
  }
  set <- function(col, i, v) {
    function(x) {
      x[[col]][i] <- v
      x
    }
  }
  refuse(set("access", 1L, NA), "1 row.*no access code")
  refuse(set("mapping_code_barrier", 1:2, NA), "2 accessible.*mapping_code_barrier")
  refuse(set("linear_feature_id", 1L, 99L), "1 row.*lines.*lack")
  refuse(set("edge_type", 1L, 1100L), "1 row.*edge_type")
  refuse(set("downstream_route_measure", 2L, 0), "1 repeated segment key")
  refuse(set("length_metre", 1L, NA), "1 row.*no length")
  # a repeat across two parts of one species is one too
  twice <- function(x) {
    y <- x[1, ]
    y$code <- "400"
    x$code <- "100"
    rbind(x, y)
  }
  a <- rollup_rows("cfga")
  a$code <- "100"
  root <- local_rollup_tree(rbind(a, twice(rollup_rows("cfgb"))))
  expect_error(rollup_build(root), "cfgb.*repeated segment key")
})

test_that("parts that are not what the manifest says are refused", {
  skip_if_not_installed("duckdb")
  local_rollup_lines()
  # a tree exported before the barrier token
  root <- local_rollup_tree(drop = "mapping_code_barrier")
  expect_error(rollup_build(root), "cfga.*mapping_code_barrier.*[Ee]xport")
  # columns that are not the manifest's
  root <- local_rollup_tree(drop = "mapping_code_barrier")
  now <- .lnk_export_spec()$canonical$cols
  rollup_manifest_edit(root, function(m) {
    m$datasets[[1]]$schema$cols <- now
    m
  })
  expect_error(rollup_build(root), "cfga.*columns")
  # another row count
  root <- local_rollup_tree()
  rollup_manifest_edit(root, function(m) {
    m$parts[[1]]$rows <- 5
    m
  })
  expect_error(rollup_build(root), "cfga.*6 rows.*says 5")
  # a config with no parts in the catalog
  root <- local_rollup_tree(rbind(rollup_rows("cfga"), rollup_rows("cfgb")))
  cat <- lnk_catalog(file.path(root, "manifest.json"))
  expect_error(lnk_scenario_rollup(DBI::ANSI(), cat[cat$config == "cfga", ],
                                   root), "no parts.*cfgb")
  # a group with no run in its config
  root <- local_rollup_tree()
  rollup_manifest_edit(root, function(m) {
    m$configs[[1]]$runs[[1]]$watershed_group_code <- "BULK"
    m
  })
  expect_error(rollup_build(root), "cfga.*ADMS.*run")
  # a part changed on disk
  root <- local_rollup_tree()
  cat <- lnk_catalog(file.path(root, "manifest.json"))
  write("x", cat$href[1], append = TRUE)
  expect_error(rollup_build(root), "does not match")
})

test_that("a lookup that answers a line twice, or a class the contract lacks, is refused", {
  skip_if_not_installed("duckdb")
  root <- local_rollup_tree()
  local({
    local_rollup_lines(rbind(rollup_lines(), rollup_lines()[1, ]))
    expect_error(rollup_build(root), "more than once")
  })
  l <- rollup_lines()
  l$waterbody[2] <- "pond"
  local_rollup_lines(l)
  expect_error(rollup_build(root), "pond")
})

test_that("the build records the caller's link state and refuses a checkout that moves", {
  skip_if_not_installed("duckdb")
  local_rollup_lines()
  root <- local_rollup_tree()
  local_mocked_bindings(.lnk_pkg_git_sha = function(...) "s1",
                        .lnk_pkg_git_dirty = function(...) TRUE)
  e <- rollup_build(root, link_state = list(sha = "s1", dirty = FALSE))
  expect_identical(e$build$link_sha, "s1")
  expect_false(e$build$link_dirty)
  expect_true(rollup_build(root)$build$link_dirty)
  expect_error(rollup_build(root, link_state = list(sha = "s0", dirty = FALSE)),
               "moved")
  unlink(file.path(root, "rollup"), recursive = TRUE)
  n <- 0
  local_mocked_bindings(.lnk_pkg_git_sha = function(...) {
    n <<- n + 1
    paste0("s", n)
  })
  expect_error(rollup_build(root), "changed during the build")
  expect_false(dir.exists(file.path(root, "rollup")))
  local_mocked_bindings(.lnk_rollup_fingerprint = function(...) "other")
  expect_error(rollup_build(root), "not the one released")
})

test_that("the lookup classes each FWA line once, as lnk_rollup_wsg() does (live)", {
  conn <- skip_if_no_db()
  skip_if(is.na(DBI::dbGetQuery(conn,
    "SELECT to_regclass('whse_basemapping.fwa_lakes_poly')::text AS t")$t),
    "no FWA")
  x <- .lnk_rollup_lines(conn, "BULK")
  skip_if(nrow(x) == 0L, "no BULK streams in this database")
  expect_identical(names(x), c("linear_feature_id", "edge_type", "waterbody"))
  expect_false(anyDuplicated(x$linear_feature_id) > 0L)
  expect_setequal(unique(x$waterbody),
                  unlist(.lnk_rollup_contract()$waterbodies))
  # every connection line is edge type 1450, and none reads as plain lake
  expect_identical(unique(x$edge_type[x$waterbody == "lake_connection"]), 1450L)
  expect_false(any(x$edge_type == 1450L & x$waterbody == "lake"))
  n <- DBI::dbGetQuery(conn, "
    SELECT count(*)::integer AS n FROM whse_basemapping.fwa_stream_networks_sp
     WHERE watershed_group_code = 'BULK'")$n
  expect_identical(nrow(x), n)
})
