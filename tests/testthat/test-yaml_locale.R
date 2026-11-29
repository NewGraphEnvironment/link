# YAML reads are UTF-8 whatever the locale (#511).
#
# `yaml::read_yaml()` opens its file through a connection that converts to
# the native encoding, so under `LC_CTYPE=C` a file holding a non-ASCII byte
# reads as NULL or as a truncated list. Bundled rules and manifests hold
# em-dashes, so a C-locale `lnk_config()` failed for most bundles and loaded
# `default_rearbreaks` with no species at all.

bundled_configs <- function() {
  root <- system.file("extdata", "configs", package = "link")
  d <- list.dirs(root, full.names = FALSE, recursive = FALSE)
  d[file.exists(file.path(root, d, "config.yaml"))]
}

test_that("every bundled config loads the same under LC_CTYPE=C", {
  names <- bundled_configs()
  expect_gt(length(names), 0)
  for (nm in names) {
    utf8 <- lnk_config(nm)
    c_loc <- tryCatch(
      withr::with_locale(c(LC_CTYPE = "C"), lnk_config(nm)),
      error = function(e) e
    )
    why <- if (inherits(c_loc, "error")) conditionMessage(c_loc) else ""
    expect_false(inherits(c_loc, "error"), info = paste(nm, why))
    if (inherits(c_loc, "error")) next
    expect_gt(length(utf8$species), 0)
    expect_identical(c_loc, utf8, info = nm)
  }
})

test_that("tokens resolve the same from a config read under LC_CTYPE=C", {
  for (nm in bundled_configs()) {
    utf8 <- lnk_config(nm)
    c_loc <- tryCatch(
      withr::with_locale(c(LC_CTYPE = "C"), lnk_config(nm)),
      error = function(e) NULL
    )
    expect_false(is.null(c_loc), info = nm)
    if (is.null(c_loc)) next
    loaded <- lnk_load_overrides(utf8)
    tok <- tryCatch(lnk_vocabulary_resolve(utf8, loaded),
                    error = function(e) NULL)
    if (is.null(tok)) next # a bundle the vocabulary refuses (no rows)
    expect_identical(lnk_vocabulary_resolve(c_loc, loaded), tok, info = nm)
  }
})

test_that(".lnk_yaml_read() reads non-ASCII the same under LC_CTYPE=C", {
  f <- withr::local_tempfile(fileext = ".yaml")
  writeBin(charToRaw(enc2utf8(paste0(
    "title: \"Lake — connection\"\n",
    "species:\n  - BT\n  - CH\n"
  ))), f)
  utf8 <- .lnk_yaml_read(f)
  expect_identical(utf8$title, "Lake — connection")
  expect_identical(utf8$species, c("BT", "CH"))
  c_loc <- withr::with_locale(c(LC_CTYPE = "C"), .lnk_yaml_read(f))
  expect_identical(c_loc, utf8)
})

test_that(".lnk_yaml_read() names the file in a parse error", {
  f <- withr::local_tempfile(fileext = ".yaml")
  writeLines("a: [1, 2", f)
  expect_error(.lnk_yaml_read(f), basename(f), fixed = TRUE)
})

test_that("R/ reads YAML only through .lnk_yaml_read()", {
  # Source-tree only: an installed package has no R/.
  root <- testthat::test_path("..", "..")
  skip_if_not(dir.exists(file.path(root, "R")), "source tree not available")
  files <- list.files(file.path(root, "R"), "\\.R$", full.names = TRUE)
  expect_gt(length(files), 0)
  hits <- character()
  for (f in files) {
    exprs <- tryCatch(parse(f, keep.source = FALSE), error = function(e) NULL)
    expect_false(is.null(exprs), info = f)
    walk <- function(e) {
      if (is.call(e)) {
        head <- e[[1]]
        ns_call <- is.call(head) && length(head) == 3L &&
          as.character(head[[1]]) %in% c("::", ":::")
        fn <- if (is.name(head)) {
          as.character(head)
        } else if (ns_call) {
          as.character(head[[3]])
        } else {
          ""
        }
        if (fn %in% c("read_yaml", "yaml.load_file")) {
          hits <<- c(hits, paste(basename(f), deparse(e)[1]))
        }
        for (a in as.list(e)[-1]) if (!missing(a)) walk(a)
      }
    }
    for (e in exprs) walk(e)
  }
  expect_identical(hits, character(0))
})
