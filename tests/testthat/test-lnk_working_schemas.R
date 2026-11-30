# lnk_working_schemas(): what link leaves in a database, and who made it (link#525).

test_that("the stamp reads back: version, time and the run", {
  t <- as.POSIXct("2026-11-30 01:02:03", tz = "UTC")
  s <- .lnk_working_stamp("20261130_010203-abcdef12", "lab", time = t)
  expect_match(s, "^link [0-9.]+; created 2026-11-30T01:02:03Z; run 20261130_010203-abcdef12$")
  p <- .lnk_working_stamp_parse(s)
  expect_identical(p$link_version, as.character(utils::packageVersion("link")))
  expect_equal(p$created, t)
  expect_identical(p$run, "20261130_010203-abcdef12")
})

test_that("the stamp falls back to the label, then to none, and reads none as NA", {
  expect_match(.lnk_working_stamp(NA_character_, "my label"), "; run my label$")
  s <- .lnk_working_stamp(NA_character_, NA_character_)
  expect_match(s, "; run none$")
  expect_identical(.lnk_working_stamp_parse(s)$run, NA_character_)
  # A semicolon in a label cannot break the parse.
  p <- .lnk_working_stamp_parse(.lnk_working_stamp("", "a;b"))
  expect_identical(p$run, "a,b")
})

test_that("anything not a stamp reads NA in every field", {
  p <- .lnk_working_stamp_parse(c(NA, "", "made by hand"))
  expect_true(all(is.na(p$link_version)))
  expect_true(all(is.na(p$created)))
  expect_true(all(is.na(p$run)))
})

test_that("the default pattern lists what link makes and never a config's persist schema", {
  pat <- formals(lnk_working_schemas)$pattern
  hit <- c("working", "working_bulk", "working_score_bulk", "zz401_walk", "zz_test",
           "lnk_test_x", "test465a", "score284_default", "fresh_531_proof")
  miss <- c("fresh", "fresh_default", "fresh_default_minimal", "whse_basemapping",
            "public", "provenance", "fresh_pretest_default", "workingx")
  expect_true(all(grepl(pat, hit)))
  expect_false(any(grepl(pat, miss)))
  expect_true(all(c("fresh", "fresh_default_minimal", "fresh_default_parent") %in%
                    .lnk_config_schemas()))
})

test_that("sizes are formatted", {
  expect_identical(.lnk_bytes_format(c(0, 512, 2048, 3.5 * 1024^3, NA)),
                   c("0 B", "512 B", "2.0 kB", "3.5 GB", NA))
})

test_that("lnk_working_schemas lists a stamped schema and a scratch persist schema (live)", {
  conn <- skip_if_no_db()
  a <- "zz_lnk_t525_stamped"
  b <- "zz_lnk_t525_logged"
  c <- "zz_lnk_t525_bare"
  for (s in c(a, b, c)) DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s))
  withr::defer(for (s in c(a, b, c)) {
    DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s))
  })
  for (s in c(a, b, c)) DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", s))
  DBI::dbExecute(conn, sprintf("COMMENT ON SCHEMA %s IS %s", a, DBI::dbQuoteString(
    conn, .lnk_working_stamp("u-1", NA_character_,
                             time = as.POSIXct("2026-11-30 01:00:00", tz = "UTC")))))
  DBI::dbExecute(conn, sprintf("CREATE TABLE %s.big AS SELECT g FROM generate_series(1, 20000) g", a))
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.log (run_uid text, run_label text, date_start timestamptz)", b))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log VALUES ('u-old', NULL, '2026-11-01 00:00:00+00'),
                               (NULL, 'lab-new', '2026-11-02 00:00:00+00')", b))
  r <- lnk_working_schemas(conn, pattern = "^zz_lnk_t525_")
  expect_identical(r$schema[1], a)          # largest first
  expect_setequal(r$schema, c(a, b, c))
  ra <- r[r$schema == a, ]
  expect_identical(ra$source, "comment")
  expect_identical(ra$run, "u-1")
  expect_gt(ra$size_bytes, 0)
  rb <- r[r$schema == b, ]
  expect_identical(rb$source, "log")
  expect_identical(rb$run, "lab-new")
  expect_equal(rb$created, as.POSIXct("2026-11-02 00:00:00", tz = "UTC"))
  rc <- r[r$schema == c, ]
  expect_true(is.na(rc$source) && is.na(rc$created) && is.na(rc$run))
})
