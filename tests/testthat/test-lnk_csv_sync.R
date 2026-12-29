# The weekly sync (data-raw/sync_bcfishpass_csvs.R) keeps every file a
# bundle copies from bcfishpass byte for byte, and never lets a change that
# moves an output token merge by itself (#429).

bundle_dir <- function(name) {
  system.file("extdata", "configs", name, package = "link", mustWork = TRUE)
}

test_that("every CSV a synced bundle keeps under overrides/ is provenanced", {
  for (b in c("bcfishpass", "default")) {
    dir <- bundle_dir(b)
    prov <- yaml::read_yaml(file.path(dir, "config.yaml"))$provenance
    on_disk <- file.path("overrides",
                         list.files(file.path(dir, "overrides"),
                                    pattern = "\\.csv$"))
    expect_identical(setdiff(on_disk, names(prov)), character(0),
                     info = b)
  }
})

test_that("every files: entry declared as a bcfishpass copy is synced", {
  for (b in c("bcfishpass", "default")) {
    dir <- bundle_dir(b)
    man <- yaml::read_yaml(file.path(dir, "config.yaml"))
    targets <- link:::.lnk_sync_targets(man$provenance)
    for (key in names(man$files)) {
      e <- man$files[[key]]
      if (identical(e$source, "bcfp")) {
        expect_true(e$path %in% targets, info = paste(b, key))
      }
    }
  }
})

test_that("the copies the sync must cover are all targets in both bundles", {
  stems <- c("cabd_additions", "cabd_blkey_xref", "cabd_exclusions",
             "cabd_passability_status_updates", "dfo_known_sockeye_lakes",
             "observation_exclusions", "pscis_modelledcrossings_streams_xref",
             "user_barriers_definite", "user_barriers_definite_control",
             "user_habitat_classification", "user_modelled_crossing_fixes",
             "user_pscis_barrier_status", "wcrp_watersheds",
             "wsg_species_presence")
  copies <- paste0("overrides/", stems, ".csv")
  for (b in c("bcfishpass", "default")) {
    prov <- yaml::read_yaml(file.path(bundle_dir(b), "config.yaml"))$provenance
    expect_identical(setdiff(copies, link:::.lnk_sync_targets(prov)),
                     character(0), info = b)
  }
  # The presence table is a copy in both bundles (#429, #431); link's cells
  # are each bundle's overlay, which the sync never writes.
  for (b in c("bcfishpass", "default")) {
    prov <- yaml::read_yaml(file.path(bundle_dir(b), "config.yaml"))$provenance
    targets <- link:::.lnk_sync_targets(prov)
    expect_true("overrides/wsg_species_presence.csv" %in% targets, info = b)
    expect_false("overrides/wsg_species_presence_overlay.csv" %in% targets,
                 info = b)
  }
  expect_identical(
    unname(tools::md5sum(file.path(bundle_dir("default"),
                                   "overrides/wsg_species_presence.csv"))),
    unname(tools::md5sum(file.path(bundle_dir("bcfishpass"),
                                   "overrides/wsg_species_presence.csv"))))
})

test_that("default's presence overlay keeps every species cell (#431)", {
  # The pre-conversion table (link's hand-edited fork at 0.85.0), read as the
  # loader reads it: the same cells, column order and types. Re-pinned at
  # #501, whose review moved exactly 12 cells: BT added in CHIL, CLWR, EUCH,
  # LKEC, LSAL, MFRA, MUSK, SALR, STUL; DV in VICT; RB removed in LPRO, UPET.
  # Re-pinned at #553, which moved exactly 128: KO added in the 126 groups
  # kokanee's rule marks and removed in CARP (#516), CH added in KUSR (#590).
  # Re-pinned at #669, which moved exactly one: CO added in NAZR.
  for (b in c("default", "default_tuned")) {
    p <- lnk_load_overrides(lnk_config(b))$wsg_species_presence
    cols <- c("watershed_group_code", link:::.lnk_presence_species_cols(p))
    expect_identical(
      digest::digest(as.data.frame(p)[, cols], algo = "sha256"),
      "e9ccd5eb79786a805a3b518dd17430efcbeaaf554a6cf11eb7ea4bfc0702b823",
      info = b)
  }
})

test_that("every row of default's presence overlay names its issue (#431)", {
  ovl <- utils::read.csv(file.path(bundle_dir("default"),
                                   "overrides/wsg_species_presence_overlay.csv"),
                         colClasses = "character", na.strings = character(0))
  expect_gt(nrow(ovl), 0L)
  expect_true(all(grepl("^#[0-9]+$", ovl$issue)))
  expect_true(all(nzchar(trimws(ovl$reason))))
  # A row upstream already agrees with is not a departure.
  expect_identical(nrow(link:::.lnk_sync_overlay_redundant(
    file.path(bundle_dir("default"), "overrides/wsg_species_presence.csv"),
    file.path(bundle_dir("default"),
              "overrides/wsg_species_presence_overlay.csv"))), 0L)
})

test_that("drift kind ranks shape over review over byte over none", {
  k <- link:::.lnk_sync_drift_kind
  expect_identical(k(byte = FALSE, shape = FALSE, review = FALSE), "none")
  expect_identical(k(byte = TRUE, shape = FALSE, review = FALSE), "byte")
  expect_identical(k(byte = TRUE, shape = FALSE, review = TRUE), "review")
  expect_identical(k(byte = TRUE, shape = TRUE, review = TRUE), "shape")
  expect_identical(k(byte = FALSE, shape = FALSE, review = TRUE), "review")
})

test_that("a trial write reports a moved token spec and leaves the bundle alone", {
  src <- bundle_dir("bcfishpass")
  rel <- "overrides/wsg_species_presence.csv"
  before <- readBin(file.path(src, rel), "raw", file.size(file.path(src, rel)))
  lines <- readLines(file.path(src, rel))
  i <- grep("^ADMS,", lines)
  lines[i] <- sub("^ADMS,t,", "ADMS,,", lines[i])
  new <- charToRaw(paste0(paste(lines, collapse = "\n"), "\n"))

  tr <- link:::.lnk_sync_trial(src, stats::setNames(list(new), rel))
  expect_null(tr$error)
  expect_identical(tr$moved, "acc")
  expect_true(startsWith(tr$after[["acc"]], "sha256:"))
  expect_identical(readBin(file.path(src, rel), "raw",
                           file.size(file.path(src, rel))), before)
})

test_that("a trial write that changes no token spec moves nothing", {
  src <- bundle_dir("bcfishpass")
  rel <- "overrides/cabd_passability_status_updates.csv"
  bytes <- readBin(file.path(src, rel), "raw", file.size(file.path(src, rel)))
  tr <- link:::.lnk_sync_trial(src, stats::setNames(list(bytes), rel))
  expect_null(tr$error)
  expect_identical(tr$moved, character(0))
})

test_that("a trial write that breaks loading is reported, not raised", {
  src <- bundle_dir("bcfishpass")
  rel <- "overrides/wsg_species_presence.csv"
  lines <- readLines(file.path(src, rel))
  # Drop a group the overlay names: the bundle no longer loads.
  lines <- lines[!grepl("^PARS,", lines)]
  new <- charToRaw(paste0(paste(lines, collapse = "\n"), "\n"))
  tr <- link:::.lnk_sync_trial(src, stats::setNames(list(new), rel))
  expect_match(tr$error, "PARS")
})

test_that("an overlay row upstream now agrees with is reported redundant", {
  tmp <- withr::local_tempdir()
  base <- file.path(tmp, "p.csv")
  ovl <- file.path(tmp, "p_overlay.csv")
  writeLines(c("watershed_group_code,bt,ko", "ADMS,t,t", "BULK,,"), base)
  writeLines(c("watershed_group_code,column,value,reason,issue",
               "ADMS,ko,t,adopted upstream,#1",
               "BULK,ko,t,still ours,#1",
               "BULK,ch,t,column upstream lacks,#1"), ovl)
  red <- link:::.lnk_sync_overlay_redundant(base, ovl)
  expect_identical(red$watershed_group_code, "ADMS")
  expect_identical(red$column, "ko")
})

test_that("a link exclusion upstream now lists is reported redundant (#436)", {
  tmp <- withr::local_tempdir()
  base <- file.path(tmp, "e.csv")
  own <- file.path(tmp, "e_link.csv")
  # The copy starts with a byte-order mark, as bcfishpass's does.
  writeBin(c(as.raw(c(0xef, 0xbb, 0xbf)), charToRaw(
    "observation_key,data_error\naaa,t\nbbb,t\n")), base)
  writeLines(c("observation_key,data_error", "bbb,t", "ccc,t"), own)
  expect_identical(link:::.lnk_sync_exclusions_redundant(base, own), "bbb")
  # default's own rows are not in its copy today.
  d <- bundle_dir("default")
  expect_identical(link:::.lnk_sync_exclusions_redundant(
    file.path(d, "overrides/observation_exclusions.csv"),
    file.path(d, "overrides/observation_exclusions_link.csv")), character(0))
})

test_that("a trial write that loads only with a warning is reported", {
  # read.csv() truncates at a stray quote and only warns: a copy that loads
  # short must not pass as clean (code-check round 3).
  src <- bundle_dir("bcfishpass")
  rel <- "overrides/observation_exclusions.csv"
  lines <- readLines(file.path(src, rel))
  n <- length(lines)
  lines <- c(lines[seq_len(n - 3L)],
             paste0(lines[[n - 3L]], "\"unterminated"),
             lines[(n - 2L):n])
  new <- charToRaw(paste0(paste(lines, collapse = "\n"), "\n"))
  tr <- link:::.lnk_sync_trial(src, stats::setNames(list(new), rel))
  expect_match(tr$error, "warned:")
})

test_that("a copy is held with no rows left, or more than 5 fewer", {
  old <- withr::local_tempfile(fileext = ".csv")
  csv <- function(n, eol = "\n", end = eol) {
    charToRaw(paste0(paste(c("id,note", sprintf("%d,x", seq_len(n))),
                           collapse = eol), end))
  }
  writeBin(csv(20), old)
  lost <- function(bytes) link:::.lnk_sync_rows_lost(old, bytes)

  expect_identical(lost(csv(15)), list(old = 20L, new = 15L, held = FALSE))
  expect_identical(lost(csv(14)), list(old = 20L, new = 14L, held = TRUE))
  expect_false(lost(csv(500))$held)
  # No rows left is held however few there were.
  expect_identical(lost(csv(0)), list(old = 20L, new = 0L, held = TRUE))
  expect_identical(lost(charToRaw("id,note"))$new, 0L)
  expect_identical(lost(raw(0)), list(old = 20L, new = 0L, held = TRUE))
  writeBin(csv(2), old)
  expect_true(lost(csv(0))$held)
  expect_false(lost(csv(1))$held)
})

test_that("rows are CSV records, whatever the line ends (#429's copies)", {
  # Written as bytes: a byte-order mark, CRLF, no final newline, a quoted
  # newline and blank lines, each beside the count a reader of rows gives.
  # sync_bcfishpass_csvs_verify.py is held to the same files.
  dir <- testthat::test_path("fixtures", "csv_sync_rows")
  want <- utils::read.csv(file.path(dir, "expected.csv"))
  got <- vapply(file.path(dir, want$file), link:::.lnk_sync_rows, integer(1),
                USE.NAMES = FALSE)
  expect_identical(got, want$rows)
})

test_that("a copy with no rows makes no overlay row or exclusion redundant", {
  d <- bundle_dir("default")
  base <- withr::local_tempfile(fileext = ".csv")
  # An empty file, blank lines only, and a header alone: the sync goes on to
  # hold the week for each, so none may stop it here.
  for (bytes in list(raw(0), charToRaw("\n\n"), charToRaw("watershed_group_code,observation_key\n"))) {
    writeBin(bytes, base)
    expect_identical(link:::.lnk_sync_rows(base), 0L)
    expect_identical(nrow(link:::.lnk_sync_overlay_redundant(
      base, file.path(d, "overrides/wsg_species_presence_overlay.csv"))), 0L)
    expect_identical(link:::.lnk_sync_exclusions_redundant(
      base, file.path(d, "overrides/observation_exclusions_link.csv")), character(0))
  }
})

test_that("a copy that is not UTF-8 text is told from one that is", {
  text <- link:::.lnk_sync_is_text
  expect_true(text(charToRaw("id,note\n1,\u00e9\n")))
  expect_true(text(raw(0)))
  expect_false(text(c(charToRaw("id,note\n1,"), as.raw(0xe9), charToRaw("\n"))))
  expect_false(text(c(charToRaw("id,note\n1,"), as.raw(0x00), charToRaw("\n"))))
  for (b in c("bcfishpass", "default")) {
    for (f in list.files(file.path(bundle_dir(b), "overrides"), "[.]csv$", full.names = TRUE)) {
      expect_true(text(readBin(f, "raw", file.size(f))), info = f)
    }
  }
})
