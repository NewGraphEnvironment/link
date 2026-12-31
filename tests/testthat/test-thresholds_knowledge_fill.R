# data-raw/thresholds_knowledge_fill.R: default_tuned's thresholds from
# knowledge's published table (link#346, link#480). Each test writes a small
# table in the published shape and runs the script onto default's file.
#
# data-raw/ is .Rbuildignore'd, so under R CMD check the script is absent and
# these skip; devtools::test() from the source tree runs them.

fill_script <- function() {
  p <- normalizePath(testthat::test_path("..", "..", "data-raw", "thresholds_knowledge_fill.R"),
                     mustWork = FALSE)
  testthat::skip_if_not(file.exists(p), "data-raw/thresholds_knowledge_fill.R absent")
  p
}

fill_base <- function() {
  p <- normalizePath(testthat::test_path("..", "..", "inst", "extdata", "configs", "default",
                                         "parameters_habitat_thresholds.csv"),
                     mustWork = FALSE)
  testthat::skip_if_not(file.exists(p), "default thresholds absent")
  p
}

# One row per component, in the published table's columns that the script reads.
fill_row <- function(sp, stage, status, component = "", param = "", measure = "",
                     value = "", config = "default") {
  data.frame(species_code = sp, stage = stage, status = status, component = component,
             link_parameter = param, river_measure = measure, value = value,
             config = config, rule = "", stringsAsFactors = FALSE)
}

fill_table <- function(extra = NULL) {
  rbind(
    fill_row("BT", "spawn", "fitted", "size", "spawn_channel_width_min", value = "2"),
    fill_row("BT", "spawn", "fitted", "gradient", "spawn_gradient_max", value = "0.25"),
    fill_row("BT", "spawn", "fitted", "exception_q", "spawn_river_discharge_min", "discharge", "1"),
    fill_row("BT", "spawn", "fitted", "exception_d", "spawn_river_distance_max", "discharge", "500"),
    fill_row("CH", "rear", "fitted", "size", "rear_mad_min", value = "0.75"),
    fill_row("CH", "rear", "fitted", "gradient", "rear_gradient_max", value = "0.09"),
    fill_row("CH", "rear", "fitted", "exception_q", "rear_river_discharge_min", "discharge", "3"),
    fill_row("CH", "rear", "fitted", "exception_d", "rear_river_distance_max", "discharge", "1000"),
    fill_row("GR", "rear", "fitted", "size", "rear_channel_width_min", value = "1.5"),
    fill_row("GR", "rear", "fitted", "gradient", "rear_gradient_max", value = "0.0549"),
    fill_row("GR", "rear", "fitted", "exception_q", "rear_river_discharge_min", "discharge", ""),
    fill_row("GR", "rear", "fitted", "exception_d", "rear_river_distance_max", "discharge", ""),
    fill_row("WCT", "rear", "underpowered", "size", "rear_mad_min", value = "0.03"),
    fill_row("WCT", "rear", "underpowered", "gradient", "rear_gradient_max", value = "0.25"),
    fill_row("CO", "spawn", "no_response"),
    fill_row("RB", "rear", "not_modelled"),
    extra
  )
}

run_fill <- function(tbl, md5 = "none", base = fill_base(), more = character()) {
  tf <- tempfile(fileext = ".csv")
  utils::write.csv(tbl, tf, row.names = FALSE)
  out <- tempfile(fileext = ".csv")
  res <- suppressWarnings(system2(
    file.path(R.home("bin"), "Rscript"),
    c(shQuote(fill_script()), paste0("--table=", tf), paste0("--base=", base),
      paste0("--out=", out), paste0("--md5=", md5), more),
    stdout = TRUE, stderr = TRUE))
  list(status = attr(res, "status") %||% 0L, text = paste(res, collapse = "\n"),
       out = if (file.exists(out)) utils::read.csv(out, stringsAsFactors = FALSE) else NULL,
       table = tf)
}

cell <- function(x, sp, col) x[[col]][x$species_code == sp]

test_that("a fitted size or gradient row lands in its column", {
  r <- run_fill(fill_table())
  expect_identical(r$status, 0L, info = r$text)
  expect_equal(cell(r$out, "CH", "rear_mad_min"), 0.75)
  expect_equal(cell(r$out, "CH", "rear_gradient_max"), 0.09)
  expect_equal(cell(r$out, "GR", "rear_gradient_max"), 0.0549)
  expect_equal(cell(r$out, "BT", "spawn_channel_width_min"), 2)
})

test_that("a near-river pair is measured by discharge and drops the width", {
  r <- run_fill(fill_table())
  expect_identical(r$status, 0L, info = r$text)
  expect_identical(cell(r$out, "CH", "rear_river_measure"), "discharge")
  expect_equal(cell(r$out, "CH", "rear_river_discharge_min"), 3)
  expect_equal(cell(r$out, "CH", "rear_river_distance_max"), 1000)
  expect_true(is.na(cell(r$out, "CH", "rear_river_channel_width_min")))
  expect_identical(cell(r$out, "BT", "spawn_river_measure"), "discharge")
  expect_equal(cell(r$out, "BT", "spawn_river_discharge_min"), 1)
  expect_equal(cell(r$out, "BT", "spawn_river_distance_max"), 500)
})

test_that("an exception with no value in a fitted rule clears the stage's pair", {
  tbl <- fill_table()
  base <- utils::read.csv(fill_base(), stringsAsFactors = FALSE)
  expect_true(is.na(cell(base, "GR", "rear_river_distance_max")))
  r <- run_fill(tbl)
  expect_identical(r$status, 0L, info = r$text)
  for (col in c("rear_river_measure", "rear_river_discharge_min",
                "rear_river_channel_width_min", "rear_river_distance_max")) {
    expect_true(is.na(cell(r$out, "GR", col)), info = col)
  }
  # CH carries a pair in default's file; with blank exceptions it is cleared.
  tbl$value[tbl$species_code == "CH" & grepl("^exception", tbl$component)] <- ""
  r2 <- run_fill(tbl)
  expect_identical(r2$status, 0L, info = r2$text)
  expect_true(is.na(cell(r2$out, "CH", "rear_river_measure")))
  expect_true(is.na(cell(r2$out, "CH", "rear_river_channel_width_min")))
  expect_true(is.na(cell(r2$out, "CH", "rear_river_distance_max")))
})

test_that("rows that are not fitted leave default's value", {
  base <- utils::read.csv(fill_base(), stringsAsFactors = FALSE)
  r <- run_fill(fill_table())
  expect_identical(r$status, 0L, info = r$text)
  expect_equal(cell(r$out, "WCT", "rear_mad_min"), cell(base, "WCT", "rear_mad_min"))
  expect_equal(cell(r$out, "WCT", "rear_gradient_max"), cell(base, "WCT", "rear_gradient_max"))
  as_chr <- function(x) vapply(x, as.character, character(nrow(x)))
  # CO's rearing maximum is opened, not filled (link#690).
  keep <- c("CO", "RB", "SK", "PK")
  cols <- setdiff(names(base), "rear_mad_max")
  expect_identical(as_chr(r$out[r$out$species_code %in% keep, cols]),
                   as_chr(base[base$species_code %in% keep, cols]))
  for (sp in setdiff(keep, "CO")) {
    expect_identical(cell(r$out, sp, "rear_mad_max"), cell(base, sp, "rear_mad_max"), info = sp)
  }
})

test_that("a kept cell keeps default's value, and a stale keep refuses", {
  base <- utils::read.csv(fill_base(), stringsAsFactors = FALSE)
  r <- run_fill(fill_table())
  expect_identical(r$status, 0L, info = r$text)
  expect_equal(cell(r$out, "BT", "spawn_gradient_max"), cell(base, "BT", "spawn_gradient_max"))
  tbl <- fill_table()
  tbl <- tbl[!(tbl$species_code == "BT" & tbl$component == "gradient"), ]
  r2 <- run_fill(tbl)
  expect_false(identical(r2$status, 0L))
  expect_match(r2$text, "keep_cells names cells no fitted row fills")
})

# default's file with one species' rearing maximum at another value.
base_with_max <- function(sp, value) {
  b <- utils::read.csv(fill_base(), stringsAsFactors = FALSE)
  b$rear_mad_max[b$species_code == sp] <- value
  f <- tempfile(fileext = ".csv")
  utils::write.csv(b, f, row.names = FALSE, na = "NA", quote = TRUE)
  f
}

test_that("the rearing maxima no fish record set are opened, and no other (#690)", {
  base <- utils::read.csv(fill_base(), stringsAsFactors = FALSE)
  r <- run_fill(fill_table())
  expect_identical(r$status, 0L, info = r$text)
  for (sp in c("CH", "CO", "ST")) {
    expect_lt(cell(base, sp, "rear_mad_max"), 9999)
    expect_equal(cell(r$out, sp, "rear_mad_max"), 9999, info = sp)
    expect_match(r$text, paste0(sp, ":rear_mad_max opened"), fixed = TRUE)
  }
  # WCT's is open in default itself (link#717), so the script opens nothing:
  # with default's old limit back, it comes through.
  expect_equal(cell(base, "WCT", "rear_mad_max"), 9999)
  expect_equal(cell(r$out, "WCT", "rear_mad_max"), 9999)
  expect_no_match(r$text, "WCT:rear_mad_max", fixed = TRUE)
  expect_equal(cell(r$out, "WCT", "spawn_mad_max"), 59.15)
  r40 <- run_fill(fill_table(), base = base_with_max("WCT", 40))
  expect_identical(r40$status, 0L, info = r40$text)
  expect_equal(cell(r40$out, "WCT", "rear_mad_max"), 40)
})

test_that("an open_cells entry that no longer fits refuses", {
  # default's own limit already open: nothing is left to open.
  for (v in c(9999, NA)) {
    r <- run_fill(fill_table(), base = base_with_max("CO", v))
    expect_false(identical(r$status, 0L), info = v)
    expect_match(r$text, "open_cells names cells already open in", fixed = TRUE)
    expect_match(r$text, "CO:rear_mad_max", fixed = TRUE)
    expect_null(r$out)
  }
  # A published maximum: the fitted value and the open one cannot both stand.
  r2 <- run_fill(fill_table(fill_row("CH", "rear", "fitted", "size", "rear_mad_max",
                                     value = "250")))
  expect_false(identical(r2$status, 0L))
  expect_match(r2$text, "open_cells names cells a fitted row fills: CH:rear_mad_max", fixed = TRUE)
  expect_null(r2$out)
})

test_that("an unknown link_parameter, config or status refuses", {
  r <- run_fill(fill_table(fill_row("ST", "rear", "fitted", "size", "rear_mad_floor", value = "1")))
  expect_false(identical(r$status, 0L))
  expect_match(r$text, "link_parameter not a column")
  r2 <- run_fill(fill_table(fill_row("ST", "rear", "fitted", "size", "rear_mad_min",
                                     value = "1", config = "bcfishpass")))
  expect_false(identical(r2$status, 0L))
  expect_match(r2$text, "only `default`'s parameter names")
  r3 <- run_fill(fill_table(fill_row("ST", "rear", "tentative")))
  expect_false(identical(r3$status, 0L))
  expect_match(r3$text, "unknown status")
})

test_that("a table whose md5 is not the pinned one refuses", {
  r <- run_fill(fill_table(), md5 = "00000000000000000000000000000000")
  expect_false(identical(r$status, 0L))
  expect_match(r$text, "is not the pinned")
})

test_that("only the filled and opened cells differ from default's file", {
  base <- utils::read.csv(fill_base(), stringsAsFactors = FALSE)
  r <- run_fill(fill_table())
  expect_identical(r$status, 0L, info = r$text)
  changed <- character()
  for (col in names(base)) {
    for (i in seq_len(nrow(base))) {
      a <- base[[col]][i]
      b <- r$out[[col]][i]
      if (!identical(is.na(a), is.na(b)) || (!is.na(a) && !identical(as.character(a), as.character(b)))) {
        changed <- c(changed, paste0(base$species_code[i], ":", col))
      }
    }
  }
  # GR's fitted rearing gradient (0.0549) is default's own value since
  # link#583, so filling it changes no cell.
  expect_setequal(changed, c(
    "BT:spawn_river_measure", "BT:spawn_river_discharge_min", "BT:spawn_river_distance_max",
    "CH:rear_mad_min", "CH:rear_gradient_max", "CH:rear_river_measure",
    "CH:rear_river_channel_width_min",
    "CH:rear_mad_max", "CO:rear_mad_max", "ST:rear_mad_max"))
})

test_that("--underpowered fills that key alone and opens its discharge maximum (#700)", {
  # A base that still has the limit (default's until link#717): it is opened.
  f <- base_with_max("WCT", 40)
  plain <- run_fill(fill_table(), base = f)
  r <- run_fill(fill_table(), base = f, more = "--underpowered=WCT_rear")
  expect_identical(r$status, 0L, info = r$text)
  expect_equal(cell(r$out, "WCT", "rear_gradient_max"), 0.25)
  expect_equal(cell(r$out, "WCT", "rear_mad_min"), 0.03)
  expect_equal(cell(r$out, "WCT", "rear_mad_max"), 9999)
  expect_match(r$text, "WCT:rear_mad_max opened", fixed = TRUE)
  # nothing else moves: WCT's spawning maximum and every other species
  want <- plain$out
  i <- want$species_code == "WCT"
  want$rear_gradient_max[i] <- 0.25
  want$rear_mad_max[i] <- 9999
  expect_equal(r$out, want)
})

test_that("--underpowered leaves a maximum default already has open, and refuses a blank one (#717)", {
  plain <- run_fill(fill_table())
  r <- run_fill(fill_table(), more = "--underpowered=WCT_rear")
  expect_identical(r$status, 0L, info = r$text)
  expect_match(r$text, "WCT:rear_mad_max already open", fixed = TRUE)
  expect_no_match(r$text, "WCT:rear_mad_max opened", fixed = TRUE)
  want <- plain$out
  want$rear_gradient_max[want$species_code == "WCT"] <- 0.25
  expect_equal(r$out, want)
  # Blank is no limit but no range either: the filled minimum would stand
  # beside no maximum, and fresh's BETWEEN would pass nothing.
  r2 <- run_fill(fill_table(), base = base_with_max("WCT", NA),
                 more = "--underpowered=WCT_rear")
  expect_false(identical(r2$status, 0L))
  expect_match(r2$text, "open_cells names cells already open in", fixed = TRUE)
  expect_match(r2$text, "WCT:rear_mad_max", fixed = TRUE)
  expect_null(r2$out)
})

test_that("--underpowered refuses a name that is not an underpowered key", {
  tbl <- fill_table(fill_row("RB", "spawn", "underpowered", "size", "spawn_mad_min", value = "0.1"))
  for (k in c("CH_rear", "CO_spawn", "RB_rear", "WCT_spawn", "XX_rear", "WCT", "wct_rear",
              "WCT_rear,RB_spawn")) {
    r <- run_fill(tbl, more = paste0("--underpowered=", k))
    expect_false(identical(r$status, 0L), info = k)
    expect_match(r$text, "--underpowered names", fixed = TRUE, info = k)
    expect_null(r$out)
  }
  # given with no value, it would otherwise read as not given
  r <- run_fill(tbl, more = "--underpowered=")
  expect_false(identical(r$status, 0L))
  expect_match(r$text, "--underpowered names", fixed = TRUE)
})

test_that("--underpowered refuses the file default_tuned reads", {
  out <- file.path(dirname(dirname(fill_base())), "default_tuned",
                   "parameters_habitat_thresholds.csv")
  before <- tools::md5sum(out)
  withr::defer(if (!identical(tools::md5sum(out), before)) stop("default_tuned's file was written"))
  r <- run_fill(fill_table(), more = c("--underpowered=WCT_rear", paste0("--out=", out)))
  expect_false(identical(r$status, 0L))
  expect_match(r$text, "default_tuned adopts no underpowered rule", fixed = TRUE)
  expect_identical(tools::md5sum(out), before)
})

test_that("the committed bundles' files are what the script writes from the published table", {
  # The pinned table is read over the network, so this is for a person's machine.
  testthat::skip_on_ci()
  testthat::skip_if_offline()
  root <- dirname(dirname(fill_base()))
  for (x in list(list(b = "default_tuned", more = character()),
                 list(b = "default_tuned_review", more = "--underpowered=WCT_rear"))) {
    out <- tempfile(fileext = ".csv")
    res <- suppressWarnings(system2(
      file.path(R.home("bin"), "Rscript"),
      c(shQuote(fill_script()), paste0("--base=", fill_base()), paste0("--out=", out), x$more),
      stdout = TRUE, stderr = TRUE))
    if (any(grepl("could not download", res, fixed = TRUE))) testthat::skip("published table not reachable")
    expect_null(attr(res, "status"), info = paste(res, collapse = "\n"))
    expect_identical(unname(tools::md5sum(out)),
                     unname(tools::md5sum(file.path(root, x$b, "parameters_habitat_thresholds.csv"))),
                     info = x$b)
  }
})
