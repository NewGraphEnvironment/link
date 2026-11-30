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

# Where R source names a YAML reader that is not locale-safe, as
# "<file>:<line> <token>". Over the parser's tokens: a symbol (bare, called,
# `pkg::name`, in a formal's default, passed as a function) counts by the
# name the parser gives it, so backtick quoting and escapes
# (`` yaml::`read\x5fyaml` ``) resolve to the reader; a string literal counts
# when its value is a reader's name (`get("read_yaml")`, `yaml::"read_yaml"`,
# a raw string, a string used as an argument name). A string whose source
# runs past about 1,000 bytes reaches the token list only as a
# "[N chars quoted ...]" placeholder, so its value is read from the parse
# tree instead: when any string or name in the tree is a reader's name,
# every placeholder in the file is reported. A reader's name the token scan
# already reports adds nothing new; one only in a position it excludes (a
# slot, a symbol argument name) still reports the file's placeholders, which
# errs toward refusal. Not caught, by design:
# comments, symbol argument and formal names, slots (`x@read_yaml`), R code
# held in a string and evaluated later (`eval(str2lang("yaml::read_yaml(p)"))`),
# and a name or code assembled at run time (`paste0("read", "_yaml")`, a file
# read in).
yaml_reader_refs <- function(f) {
  banned <- c("read_yaml", "yaml.load_file")
  exprs <- parse(f, keep.source = TRUE)
  pd <- utils::getParseData(exprs)
  named <- pd$token %in% c("SYMBOL", "SYMBOL_FUNCTION_CALL", "STR_CONST")
  value <- rep(NA_character_, nrow(pd))
  value[named] <- vapply(pd$text[named], function(t) {
    v <- tryCatch(str2lang(t), error = function(e) NULL)
    if (is.character(v) || is.name(v)) as.character(v) else NA_character_
  }, "", USE.NAMES = FALSE)
  hit <- named & value %in% banned
  # Every string the parse tree holds, placeholders' values included: string
  # constants, a call's argument names (where `c("x" = 1)` keeps "x"), and
  # symbols, since the parser turns a string at a call's head (`"f"(x)`) into a
  # name. A reader-named symbol is usually already a token hit; as a slot or a
  # symbol argument name it is not, and then the file's placeholders are
  # reported (a refusal, never a miss).
  tree_strings <- function(e) {
    if (is.character(e)) return(e)
    if (is.name(e)) return(as.character(e))
    if (is.call(e) || is.pairlist(e) || is.expression(e) || is.list(e)) {
      tags <- if (is.call(e)) names(e) else NULL
      return(c(tags[nzchar(tags)], unlist(lapply(as.list(e), function(x) {
        if (missing(x)) NULL else tree_strings(x)
      }))))
    }
    NULL
  }
  if (any(tree_strings(exprs) %in% banned)) {
    hit <- hit | (pd$token == "STR_CONST" & is.na(value) &
                    startsWith(pd$text, "["))
  }
  sprintf("%s:%d %s", basename(f), pd$line1[hit], pd$text[hit])
}

test_that("R/ reads YAML only through .lnk_yaml_read()", {
  # Source-tree only: an installed package has no R/.
  root <- testthat::test_path("..", "..")
  skip_if_not(dir.exists(file.path(root, "R")), "source tree not available")
  # Every file R CMD INSTALL and load_all() source: .R, .r, .S, .s, .q, and
  # both R/unix and R/windows (the default lists only this platform's).
  files <- tools::list_files_with_type(file.path(root, "R"), "code",
                                       OS_subdirs = c("unix", "windows"))
  expect_gt(length(files), 0)
  hits <- unlist(lapply(files, yaml_reader_refs))
  expect_identical(as.character(hits), character(0))
})

test_that("the R/ scan sees every way of naming a banned reader", {
  f <- withr::local_tempfile(fileext = ".R")
  writeLines(c(
    "a <- function(p = yaml::read_yaml('x')) p",
    "b <- lapply(ps, yaml::read_yaml)",
    "d <- do.call(yaml.load_file, list('x'))",
    "g <- yaml::`read_yaml`('x')",
    "h <- yaml::\"read_yaml\"('x')",
    "k <- yaml::'yaml.load_file'('x')",
    "m <- get(\"read_yaml\", asNamespace(\"yaml\"))",
    "n <- match.fun(r\"(yaml.load_file)\")",
    "u <- yaml::`read\\x5fyaml`('x')",
    "w <- list(\"read_yaml\" = 1)",
    paste0("y <- get(r\"", strrep("-", 600), "(read_yaml)", strrep("-", 600),
           "\", asNamespace(\"yaml\"))"),
    paste0("t <- c(r\"", strrep("-", 600), "(read_yaml)", strrep("-", 600),
           "\" = 1)"),
    "q <- eval(str2lang(\"yaml::read_yaml(p)\"))",
    "# read_yaml in a comment",
    "e <- 'read_yaml in a sentence'",
    paste0("s <- '", strrep("a", 1200), "'")
  ), f)
  refs <- yaml_reader_refs(f)
  # The raw strings' source runs past the token buffer (a value, line 11; an
  # argument name, line 12): they and the file's other long string (line 16)
  # are reported as placeholders.
  expect_length(grep("^[^:]+:(11|12|16) \\[[0-9]+ chars quoted", refs), 3L)
  expect_identical(refs[!grepl("chars quoted", refs, fixed = TRUE)],
                   sprintf("%s:%d %s", basename(f), 1:10,
                           c("read_yaml", "read_yaml", "yaml.load_file",
                             "`read_yaml`", "\"read_yaml\"",
                             "'yaml.load_file'", "\"read_yaml\"",
                             "r\"(yaml.load_file)\"",
                             "`read\\x5fyaml`", "\"read_yaml\"")))
})
