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
                   "583a16b624f8327ab736a123072a0ea9")
  expect_identical(.lnk_rollup_fingerprint(), .lnk_rollup_fingerprint_pinned())
  y <- ct
  y$km_decimals <- 3L
  f <- withr::local_tempfile(fileext = ".yaml")
  yaml::write_yaml(y, f)
  expect_false(identical(.lnk_rollup_fingerprint(f), .lnk_rollup_fingerprint()))
  # both queries and the scenario's form are in it
  now <- .lnk_rollup_fingerprint()
  local({
    local_mocked_bindings(.lnk_sql_waterbody_class = function() "'stream'")
    expect_false(identical(.lnk_rollup_fingerprint(), now))
  })
  local({
    local_mocked_bindings(.lnk_rollup_sums_sql = function(ct) "SELECT 1")
    expect_false(identical(.lnk_rollup_fingerprint(), now))
  })
  local({
    local_mocked_bindings(.lnk_rollup_scenario_text = function(ids) "x")
    expect_false(identical(.lnk_rollup_fingerprint(), now))
  })
  local({
    local_mocked_bindings(.lnk_barrier_rules_builtin = data.frame(rule_id = "x"))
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
  # a key with no polygon: the database's polygons are not all loaded
  l <- rollup_lines()
  l$key_no_polygon[1:2] <- c(7L, .lnk_rollup_keys_no_polygon[1])
  local_rollup_lines(l)
  expect_error(rollup_build(root), "1 line.*1 waterbody key.*none of .*\\(7\\)")
  expect_false(dir.exists(file.path(root, "rollup")))
  # but for the keys the atlas itself has none for
  l$key_no_polygon[1] <- .lnk_rollup_keys_no_polygon[12]
  local_rollup_lines(l)
  expect_equal(rollup_build(root)$rows, 7)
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

test_that("a roll-up entry is stale beside any other parts, or another contract", {
  part <- function(cf, md5) {
    list(key = sprintf("segment/config=%s/species=BT/part-100.parquet", cf),
         config = cf, md5 = md5)
  }
  parts <- list(part("aa", "1"), part("bb", "2"))
  e <- list(key = "rollup/v1/habitat_km.csv",
            sources = lapply(rev(parts), function(p) p[c("key", "md5")]),
            build = list(contract_fingerprint = .lnk_rollup_fingerprint()))
  stale <- function(p) .lnk_manifest_rollup_stale(list(parts = p, rollup = list(e)))
  expect_length(stale(parts), 0L)
  expect_match(stale(list(parts[[1]], part("bb", "9"))), "other parts")
  expect_match(stale(c(parts, list(part("cc", "3")))), "other parts")
  expect_match(stale(parts[1]), "other parts")
  expect_length(.lnk_manifest_rollup_stale(list(parts = parts)), 0L)

  expect_length(.lnk_manifest_rollup_contract_stale(list(e)), 0L)
  e2 <- e
  e2$build$contract_fingerprint <- "old"
  expect_match(.lnk_manifest_rollup_contract_stale(list(e2)),
               "another roll-up contract")
  e2$build <- NULL
  expect_length(.lnk_manifest_rollup_contract_stale(list(e2)), 1L)
})

test_that("a live roll-up key dropped or redefined is lost, a later version's marked", {
  at <- function(v, fp = "f") {
    list(key = sprintf("rollup/v%d/habitat_km.csv", v),
         build = list(contract_fingerprint = fp))
  }
  m <- function(...) list(rollup = list(...))
  l <- .lnk_manifest_rollup_lost(m(at(0), at(1), at(2)), m())
  expect_length(l, 3L)
  expect_match(l[1], "only LNK_PUBLISH_REPLACE=1")
  expect_match(l[2], "rollup/v1/habitat_km.csv is dropped \\(write it: BUILD --rollup\\)")
  expect_match(l[3], "newer link")
  expect_identical(attr(l, "later"), c(FALSE, FALSE, TRUE))
  l <- .lnk_manifest_rollup_lost(m(at(1)), m(at(1, "g")))
  expect_match(l, "another roll-up contract")
  expect_identical(attr(l, "later"), FALSE)
  expect_length(.lnk_manifest_rollup_lost(m(at(1)), m(at(1))), 0L)
  # manifests from before the table
  expect_length(.lnk_manifest_rollup_lost(list(), list()), 0L)
  expect_length(.lnk_manifest_rollup_lost(list(), m(at(1))), 0L)
})

test_that("setting the entry replaces it by key, and refuses a file or parts it does not describe", {
  skip_if_not_installed("duckdb")
  local_rollup_lines()
  root <- local_rollup_tree()
  mp <- file.path(root, "manifest.json")
  before <- jsonlite::fromJSON(mp, simplifyVector = FALSE)
  e <- rollup_build(root)
  .lnk_manifest_rollup_set(root, e)
  .lnk_manifest_rollup_set(root, e)
  m <- jsonlite::fromJSON(mp, simplifyVector = FALSE)
  expect_length(m$rollup, 1L)
  # nothing else in the manifest moves
  m$rollup <- before$rollup
  expect_identical(m, before)
  bad <- e
  bad$sources[[1]]$md5 <- strrep("9", 32)
  expect_error(.lnk_manifest_rollup_set(root, bad), "other parts")
  bad <- e
  bad$build$contract_fingerprint <- "old"
  expect_error(.lnk_manifest_rollup_set(root, bad), "another roll-up contract")
  write("x", file.path(root, e$key), append = TRUE)
  expect_error(.lnk_manifest_rollup_set(root, e), "missing or not the file")
})

test_that("the lookup classes each FWA line once, as lnk_rollup_wsg() does (live)", {
  conn <- skip_if_no_db()
  skip_if(is.na(DBI::dbGetQuery(conn,
    "SELECT to_regclass('whse_basemapping.fwa_lakes_poly')::text AS t")$t),
    "no FWA")
  x <- .lnk_rollup_lines(conn, "BULK")
  skip_if(nrow(x) == 0L, "no BULK streams in this database")
  expect_identical(names(x), c("linear_feature_id", "edge_type", "waterbody",
                               "key_no_polygon"))
  expect_true(all(is.na(x$key_no_polygon)))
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

  # with no wetland polygons loaded, every wetland line names its key
  sql <- .lnk_rollup_lines_sql()
  short <- gsub("whse_basemapping.fwa_wetlands_poly",
                "(SELECT * FROM whse_basemapping.fwa_wetlands_poly WHERE false)",
                sql, fixed = TRUE)
  expect_false(identical(short, sql))
  y <- DBI::dbGetQuery(conn, short, params = list("{BULK}"))
  y <- y[match(x$linear_feature_id, y$linear_feature_id), ]
  expect_identical(!is.na(y$key_no_polygon), x$waterbody == "wetland")
})

test_that("the keys with no polygon are the atlas's own, in the groups that hold them (live)", {
  conn <- skip_if_no_db()
  wsgs <- c("CHWK", "OKAN", "REVL", "SHUL")
  n <- DBI::dbGetQuery(conn, "
    SELECT (to_regclass('whse_basemapping.fwa_lakes_poly') IS NOT NULL
            AND to_regclass('whse_basemapping.fwa_stream_networks_sp')
                IS NOT NULL) AS ok")$ok
  skip_if_not(n, "no FWA")
  held <- DBI::dbGetQuery(conn, "
    SELECT DISTINCT watershed_group_code::text AS w
      FROM whse_basemapping.fwa_stream_networks_sp
     WHERE watershed_group_code IN ('CHWK', 'OKAN', 'REVL', 'SHUL')")$w
  skip_if_not(setequal(held, wsgs), "no streams of these groups in this database")
  x <- .lnk_rollup_lines(conn, wsgs)
  k <- x[!is.na(x$key_no_polygon), ]
  expect_setequal(k$key_no_polygon, .lnk_rollup_keys_no_polygon)
  # they count as lnk_rollup_wsg() counts them
  expect_identical(unique(k$waterbody), "stream")
})
