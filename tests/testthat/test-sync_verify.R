# data-raw/sync_bcfishpass_csvs_verify.py: the check the weekly sync's `commit`
# job runs on the files its `compare` job hands over. Each test builds the
# base checkout, the bucket and the handed files as folders, the handed ones
# written by the sync script's own functions, then runs the script offline.
# data-raw/ is .Rbuildignore'd, so these skip under R CMD check.

sv_bundles <- c("inst/extdata/configs/bcfishpass", "inst/extdata/configs/default")
sv_ledger <- "data-raw/logs/bcfp_baselines.csv"
# No real commit, so no line of a shipped config.yaml holds it.
sv_head <- "0123abc928ac01aae7e3aa5789ac9c29957e847b"
sv_log <- '{"model_version": "v1", "date_completed": "2026-12-30", "head_sha": "%s"}'
sv_exclusions <- "overrides/cabd_exclusions.csv"
sv_sockeye <- "overrides/dfo_known_sockeye_lakes.csv"

# Every helper reads the source tree through this, so a test skips before it reads.
sv_root <- function() {
  p <- normalizePath(testthat::test_path("..", ".."))
  testthat::skip_if_not(file.exists(file.path(p, "data-raw", "sync_bcfishpass_csvs_verify.py")),
                        "data-raw/sync_bcfishpass_csvs_verify.py absent")
  testthat::skip_if_not(nzchar(Sys.which("python3")), "python3 not installed")
  p
}

sv_script <- function() file.path(sv_root(), "data-raw", "sync_bcfishpass_csvs_verify.py")
sv_today <- function(f = "%Y-%m-%d") format(Sys.time(), f, tz = "UTC")
sv_rows <- function(rel) link:::.lnk_sync_rows(file.path(sv_root(), sv_bundles[[1]], rel))

# The sync script's own helpers, so the handed files are what it writes.
sv_sync <- function() {
  env <- new.env(parent = globalenv())
  for (e in parse(file.path(sv_root(), "data-raw", "sync_bcfishpass_csvs.R"))) {
    if (is.call(e) && identical(e[[1]], as.name("<-")) &&
          as.character(e[[2]])[[1]] %in% c("sha256_text", "shape_fingerprint",
                                           "update_provenance_in_yaml")) {
      eval(e, env)
    }
  }
  env
}

sv_read <- function(p) readBin(p, "raw", file.size(p))
sv_write <- function(bytes, p) {
  dir.create(dirname(p), recursive = TRUE, showWarnings = FALSE)
  writeBin(bytes, p)
}
sv_flat <- function(path) gsub("/", "__", path, fixed = TRUE)
sv_targets <- function(bundle) {
  link:::.lnk_sync_targets(
    yaml::read_yaml(file.path(sv_root(), bundle, "config.yaml"))$provenance)
}

# A week in which the bucket holds `changed` (copy -> bytes), handed over in
# full. The base checkout is this one, with each recorded checksum its file's.
sv_week <- function(changed, kind = "byte", env = parent.frame()) {
  d <- withr::local_tempdir(.local_envir = env)
  w <- list(dir = d, tree = file.path(d, "tree"), bucket = file.path(d, "bucket"),
            handed = file.path(d, "handed"), kind = kind, out = file.path(d, "summary.md"))
  sync <- sv_sync()
  dir.create(w$handed)
  sv_write(charToRaw(sprintf(sv_log, sv_head)), file.path(w$bucket, "log.json"))
  ledger <- sv_read(file.path(sv_root(), sv_ledger))
  sv_write(ledger, file.path(w$tree, sv_ledger))
  sv_write(c(ledger, charToRaw(sprintf(
    "2026-12-30 04:10,runner,csv-sync-%s,n/a,,v1,2026-12-30,auto-append by csv-sync; head_sha=%s%s\n",
    sv_today("%Y%m%d"), substr(sv_head, 1, 7),
    if (kind == "byte") "" else paste0("; ", toupper(kind))))), file.path(w$handed, sv_flat(sv_ledger)))
  for (b in sv_bundles) {
    cfg <- file.path(b, "config.yaml")
    sv_write(sv_read(file.path(sv_root(), cfg)), file.path(w$tree, cfg))
    handed_cfg <- file.path(w$handed, sv_flat(cfg))
    sv_write(sv_read(file.path(sv_root(), cfg)), handed_cfg)
    for (rel in sv_targets(b)) {
      bytes <- sv_read(file.path(sv_root(), b, rel))
      sv_write(bytes, file.path(w$tree, b, rel))
      new <- changed[[rel]]
      sv_write(if (is.null(new)) bytes else new, file.path(w$bucket, "csvs", basename(rel)))
      if (is.null(new)) next
      sv_write(new, file.path(w$handed, sv_flat(file.path(b, rel))))
      sync$update_provenance_in_yaml(handed_cfg, rel, substr(sv_head, 1, 7), sv_today(),
                                     sync$sha256_text(new), sync$shape_fingerprint(new))
    }
  }
  writeLines(kind, file.path(w$handed, "drift_kind"))
  writeLines(c("# CSV sync", "", "The sync's own text."), file.path(w$handed, "summary.md"))
  w
}

# The ordinary week: one copy with one row more.
sv_week_one <- function(kind = "byte", env = parent.frame()) {
  sv_week(stats::setNames(list(sv_grow(sv_exclusions, 1)), sv_exclusions), kind, env)
}

sv_run <- function(w, kind = w$kind) {
  err <- file.path(w$dir, "stderr")
  before <- sv_state(w)
  out <- suppressWarnings(system2(
    "python3", c("-I", shQuote(sv_script()), "--handed", shQuote(w$handed), "--kind", kind,
                 "--summary-out", shQuote(w$out), "--tree", shQuote(w$tree),
                 "--fetch-root", shQuote(w$bucket)),
    stdout = TRUE, stderr = err))
  list(kind = as.character(out), status = attr(out, "status") %||% 0L,
       err = paste(readLines(err), collapse = "\n"),
       body = if (file.exists(w$out)) paste(readLines(w$out), collapse = "\n") else "",
       wrote = !identical(before, sv_state(w)))
}

sv_state <- function(w) tools::md5sum(list.files(w$tree, recursive = TRUE, full.names = TRUE))

# A copy as the bucket might next hold it: `n` rows added, or `-n` dropped.
sv_grow <- function(rel, n) {
  lines <- readLines(file.path(sv_root(), sv_bundles[[1]], rel), warn = FALSE)
  lines <- lines[nzchar(lines)]  # a blank line is no row
  lines <- if (n < 0) utils::head(lines, n) else c(lines, rep(lines[[2]], n))
  charToRaw(paste0(paste(lines, collapse = "\n"), "\n"))
}

# Edit the lines of one copy's provenance entry in a handed config.yaml.
sv_edit_entry <- function(w, path, rel, f) {
  sv_edit(w, path, function(x) {
    i <- which(x == sprintf("  %s:", rel)) + 1:6
    x[i] <- f(x[i])
    x
  })
}

sv_edit <- function(w, path, f) {
  p <- file.path(w$handed, sv_flat(path))
  writeLines(f(readLines(p)), p)
}

expect_refused <- function(w, why, ...) {
  r <- sv_run(w, ...)
  testthat::expect_identical(r$status, 1L, info = r$err)
  testthat::expect_match(r$err, paste0("REFUSED: .*", why))
  testthat::expect_identical(r$kind, character(0))
  testthat::expect_false(r$wrote)
}

expect_held <- function(w, kind, why) {
  r <- sv_run(w)
  testthat::expect_identical(r$status, 0L, info = r$err)
  testthat::expect_identical(r$kind, kind)
  testthat::expect_match(r$body, "## Held by the commit job", fixed = TRUE)
  testthat::expect_match(r$body, why)
  testthat::expect_true(r$wrote)
}

test_that("a clean week stays byte, and the handed files are what is written", {
  new <- sv_grow(sv_exclusions, 1)
  w <- sv_week(stats::setNames(list(new), sv_exclusions))
  r <- sv_run(w)
  expect_identical(r$status, 0L, info = r$err)
  expect_identical(r$kind, "byte")
  expect_identical(r$body, "# CSV sync\n\nThe sync's own text.")
  moved <- c(sv_ledger, file.path(sv_bundles, "config.yaml"),
             file.path(sv_bundles, sv_exclusions))
  for (p in moved) {
    expect_identical(sv_read(file.path(w$tree, p)),
                     sv_read(file.path(w$handed, sv_flat(p))), info = p)
  }
  for (b in sv_bundles) {
    for (rel in setdiff(sv_targets(b), sv_exclusions)) {
      expect_identical(sv_read(file.path(w$tree, b, rel)),
                       sv_read(file.path(sv_root(), b, rel)), info = rel)
    }
  }
})

test_that("the kind handed over is kept when nothing worse is found", {
  w <- sv_week_one(kind = "review")
  expect_identical(sv_run(w)$kind, "review")
})

test_that("a copy that differs from the bucket now is held, and the handed one written", {
  w <- sv_week_one()
  sv_write(sv_grow(sv_exclusions, 2), file.path(w$bucket, "csvs", basename(sv_exclusions)))
  expect_held(w, "review", "was handed over as `sha256:[0-9a-f]{64}`, .*run the sync again")
  p <- file.path(sv_bundles[[1]], sv_exclusions)
  expect_identical(sv_read(file.path(w$tree, p)), sv_grow(sv_exclusions, 1))
})

test_that("a copy handed over that the bucket has not changed is held", {
  w <- sv_week_one()
  sv_write(sv_read(file.path(sv_root(), sv_bundles[[1]], sv_exclusions)),
           file.path(w$bucket, "csvs", basename(sv_exclusions)))
  expect_held(w, "review", "cabd_exclusions.csv was handed over as")
})

test_that("a copy the bucket changed that was not handed over is held", {
  w <- sv_week_one()
  sv_write(sv_grow(sv_sockeye, 1), file.path(w$bucket, "csvs", basename(sv_sockeye)))
  expect_held(w, "review", "dfo_known_sockeye_lakes.csv changed in the bucket .* was not handed")
})

test_that("a build that moved between the two jobs is held", {
  w <- sv_week_one()
  writeLines(sprintf(sv_log, "ff36d9f0000"), file.path(w$bucket, "log.json"))
  expect_held(w, "review", "recorded as upstream `0123abc`, .* now another one, `ff36d9f`")
  # The same commit built again is another build.
  w <- sv_week_one()
  writeLines(sub("2026-12-30", "2026-12-31", sprintf(sv_log, sv_head)),
             file.path(w$bucket, "log.json"))
  expect_held(w, "review", "now another one")
})

test_that("a loss of more than 5 rows is held; 5 is not", {
  # Counted from the file: the sync's own run of this suite reads the week's new one.
  n <- sv_rows(sv_sockeye)
  held <- function(new) sprintf("%d rows, where the copy on main has %d", new, n)
  w <- sv_week(stats::setNames(list(sv_grow(sv_sockeye, -6)), sv_sockeye))
  expect_held(w, "review", held(n - 6L))
  w <- sv_week(stats::setNames(list(sv_grow(sv_sockeye, -5)), sv_sockeye))
  expect_identical(sv_run(w)$kind, "byte")
  first <- charToRaw(paste0(readLines(
    file.path(sv_root(), sv_bundles[[1]], sv_sockeye), n = 1), "\n"))
  w <- sv_week(stats::setNames(list(first), sv_sockeye))
  expect_held(w, "review", held(0L))
})

test_that("a first line that moved is held as shape, over any other reason", {
  new <- charToRaw(sub("^[^,]+", "renamed", rawToChar(sv_grow(sv_sockeye, -50))))
  w <- sv_week(stats::setNames(list(new), sv_sockeye))
  expect_held(w, "shape", "the first line moved")
  # An empty file has no first line; the sync records its fingerprint as NA.
  w <- sv_week(stats::setNames(list(raw(0)), sv_sockeye), kind = "shape")
  expect_held(w, "shape", sprintf(": 0 rows, where the copy on main has %d", sv_rows(sv_sockeye)))
})

test_that("a handed copy that its checksum line does not describe is refused", {
  w <- sv_week_one()
  sv_write(sv_grow(sv_exclusions, 2),
           file.path(w$handed, sv_flat(file.path(sv_bundles[[2]], sv_exclusions))))
  expect_refused(w, "does not describe the handed copy")
})

test_that("a config.yaml that changed anywhere else is refused", {
  cfg <- file.path(sv_bundles[[2]], "config.yaml")
  w <- sv_week_one()
  sv_edit(w, cfg, function(x) c(x, "# one more line"))
  expect_refused(w, "another number of lines")
  w <- sv_week_one()
  sv_edit(w, cfg, function(x) sub("^rules: rules.yaml", "rules: other.yaml", x))
  expect_refused(w, "no handed copy explains it")
  # A provenance line of a copy that was not handed over.
  w <- sv_week_one()
  unlink(file.path(w$handed, sv_flat(file.path(sv_bundles[[2]], sv_exclusions))))
  expect_refused(w, "no handed copy explains it")
  # One of the four fields, holding more than its value.
  for (f in c("upstream_sha", "synced")) {
    w <- sv_week_one()
    sv_edit_entry(w, cfg, sv_exclusions, function(x) {
      sub(sprintf("^    %s: (.*)$", f), sprintf("    %s: \\1 # x", f), x)
    })
    expect_refused(w, "does not describe the handed copy")
  }
  # A day that is not this run's.
  for (day in c("9999-99-99", "2026-01-01")) {
    w <- sv_week_one()
    sv_edit_entry(w, cfg, sv_exclusions, function(x) sub("synced: .*", paste("synced:", day), x))
    expect_refused(w, "does not describe the handed copy")
  }
  # Two upstream commits in one week.
  w <- sv_week_one()
  sv_edit_entry(w, cfg, sv_exclusions, function(x) sub("upstream_sha: .*", "upstream_sha: 0000000", x))
  expect_refused(w, "name 2 upstream commits")
})

test_that("anything but the known files is refused", {
  w <- sv_week_one()
  writeLines("x", file.path(w$handed, "data-raw__source_tests_run.R"))
  expect_refused(w, "is not a file the sync writes")
  # link's own overlay sits beside the copies and is not one.
  w <- sv_week_one()
  writeLines("x", file.path(w$handed, sv_flat(file.path(
    sv_bundles[[2]], "overrides/wsg_species_presence_overlay.csv"))))
  expect_refused(w, "is not a file the sync writes")
  w <- sv_week_one()
  p <- file.path(w$handed, sv_flat(sv_ledger))
  file.rename(p, file.path(w$dir, "ledger"))
  file.symlink(file.path(w$dir, "ledger"), p)
  expect_refused(w, "is not a regular file")
  w <- sv_week_one()
  dir.create(file.path(w$handed, "more"))
  expect_refused(w, "is not a regular file")
  w <- sv_week_one()
  unlink(file.path(w$handed, sv_flat(sv_ledger)))
  expect_refused(w, "nothing handed over for data-raw/logs/bcfp_baselines.csv")
})

test_that("a ledger that is not main's rows plus one is refused", {
  w <- sv_week_one()
  sv_edit(w, sv_ledger, function(x) c(x, x[[length(x)]]))
  expect_refused(w, "not this checkout's rows plus one")
  w <- sv_week_one()
  sv_edit(w, sv_ledger, function(x) x[-2])
  expect_refused(w, "not this checkout's rows plus one")
  w <- sv_week_one()
  sv_edit(w, sv_ledger, function(x) c(x[-length(x)], "a,b"))
  expect_refused(w, "another number of columns")
  last <- function(from, to) {
    w <- sv_week_one(env = parent.frame())
    sv_edit(w, sv_ledger, function(x) c(x[-length(x)], sub(from, to, x[[length(x)]])))
    w
  }
  # A snapshot row says a host has loaded this build.
  expect_refused(last("csv-sync-", "snapshot-"), "run_label is not one the sync writes")
  expect_refused(last("csv-sync-[0-9]+", "csv-sync-20260101"), "run_label is not one")
  expect_refused(last("; head_sha=.*", ""), "notes is not one the sync writes")
  # A quote anywhere in any field can take in every later row for some reader.
  n <- length(strsplit(readLines(file.path(sv_root(), sv_ledger), n = 1), ",")[[1]])
  for (i in seq_len(n)) {
    for (at in c("start", "middle", "end")) {
      w <- sv_week_one()
      sv_edit(w, sv_ledger, function(x) {
        f <- strsplit(x[[length(x)]], ",")[[1]]
        k <- c(start = 0L, middle = nchar(f[[i]]) %/% 2L, end = nchar(f[[i]]))[[at]]
        f[[i]] <- paste0(substr(f[[i]], 1, k), "\"", substring(f[[i]], k + 1L))
        c(x[-length(x)], paste(f, collapse = ","))
      })
      expect_refused(w, "is not one the sync writes")
    }
  }
})

test_that("the kind the ledger row notes must fit the kind handed over", {
  noted <- function(kind, note) {
    w <- sv_week_one(kind, env = parent.frame())
    sv_edit(w, sv_ledger, function(x) {
      c(x[-length(x)], sub("(head_sha=[0-9a-f]{7}).*", paste0("\\1", note), x[[length(x)]]))
    })
    w
  }
  for (k in c("; SHAPE", "; REVIEW", "; BYTE", ";")) {
    expect_refused(noted("byte", k), "notes is not one the sync writes")
  }
  expect_refused(noted("shape", ""), "notes is not one the sync writes")
  expect_refused(noted("review", "; SHAPE"), "notes is not one the sync writes")
  # Held after the sync, for its tests: the row was written while the week was byte.
  expect_identical(sv_run(noted("review", ""))$kind, "review")
})

test_that("the row the sync's own function appends is one the check takes", {
  w <- sv_week_one()
  p <- file.path(w$handed, sv_flat(sv_ledger))
  sv_write(sv_read(file.path(sv_root(), sv_ledger)), p)
  lnk_baseline_append(jsonlite::fromJSON(sprintf(sv_log, sv_head)),
                      run_label = paste0("csv-sync-", sv_today("%Y%m%d")),
                      notes = "auto-append by csv-sync; head_sha=0123abc", path = p)
  r <- sv_run(w)
  expect_identical(r$status, 0L, info = r$err)
  expect_identical(r$kind, "byte")
})

test_that("a held week with no changed copy still goes through; a byte one is refused", {
  # A copy that a new crate schema refuses is `shape` with no byte changed.
  w <- sv_week(list(), kind = "shape")
  r <- sv_run(w)
  expect_identical(r$status, 0L, info = r$err)
  expect_identical(r$kind, "shape")
  expect_true(r$wrote)
  expect_refused(sv_week(list()), "a byte week with no changed copy")
})

test_that("a kind that is not the reported one, or not a kind, is refused", {
  w <- sv_week_one(kind = "review")
  expect_refused(w, "is not the reported 'byte'", kind = "byte")
  w <- sv_week_one(kind = "none")
  expect_refused(w, "is not the reported 'none'")
})

test_that("a head_sha that is not a commit id is refused", {
  w <- sv_week_one()
  writeLines(sprintf(sv_log, "0123abc\\n"), file.path(w$bucket, "log.json"))
  expect_refused(w, "is not a commit id")
})

# Calls one of the script's functions and returns what it prints as JSON.
sv_call <- function(code, ...) {
  f <- withr::local_tempfile(fileext = ".py")
  # -I ignores PYTHONDONTWRITEBYTECODE, and an import would leave a cache in data-raw/.
  writeLines(c("import importlib.util, json, sys",
               "sys.dont_write_bytecode = True",
               "s = importlib.util.spec_from_file_location('v', sys.argv[1])",
               "v = importlib.util.module_from_spec(s); s.loader.exec_module(v)",
               code), f)
  out <- suppressWarnings(system2("python3", c("-I", f, shQuote(sv_script()), shQuote(c(...))),
                                  stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(out, "status"))) return(paste(out, collapse = "\n"))
  jsonlite::fromJSON(out)
}

test_that("the copies it reads from config.yaml are the sync's own targets", {
  code <- c("t = open(sys.argv[2], encoding='utf-8').read().split('\\n')",
            "print(json.dumps(list(v.copies(v.provenance(t, 'x'), 'x'))))")
  for (b in sv_bundles) {
    cfg <- file.path(sv_root(), b, "config.yaml")
    expect_identical(sv_call(code, cfg), sv_targets(b), info = b)
  }
  # YAML ends a plain value at a comment, and so does this reader.
  cfg <- withr::local_tempfile()
  cp <- "overrides/a.csv"
  writeLines(c("provenance:", sprintf("  %s:", cp),
               sprintf("    source: %s # note", link:::.lnk_sync_bcfp_source),
               "    path: data/a.csv", "    upstream_sha: 6e9cf1c", "    synced: 2026-12-30",
               "    checksum: a", "    shape_checksum: b"), cfg)
  expect_identical(link:::.lnk_sync_targets(yaml::read_yaml(cfg)$provenance), cp)
  expect_identical(sv_call(code, cfg), cp)
  # A line it does not know is refused, not skipped.
  for (bad in c("    source: &a x", "     source: x", "  # note",
                "    source: \"x\"", "  a.csv: {source: x}")) {
    writeLines(c("provenance:", "  a.csv:", bad), cfg)
    expect_match(sv_call(code, cfg), "REFUSED: .*does not know", info = bad)
  }
})

test_that("it counts rows and fingerprints first lines as the sync does", {
  dir <- testthat::test_path("fixtures", "csv_sync_rows")
  want <- utils::read.csv(file.path(dir, "expected.csv"))
  sync <- sv_sync()
  code <- c("d = [v.read(p) for p in sys.argv[2:]]",
            "print(json.dumps({'rows': [v.rows(x) for x in d], 'shape': [v.shape(x) for x in d]}))")
  same <- function(files) {
    got <- sv_call(code, normalizePath(files))
    expect_identical(got$rows, vapply(files, link:::.lnk_sync_rows, integer(1),
                                      USE.NAMES = FALSE))
    shapes <- vapply(files, function(f) sync$shape_fingerprint(sv_read(f)), "",
                     USE.NAMES = FALSE)
    expect_identical(got$shape, ifelse(is.na(shapes), "NA", shapes))
    # lnk_config_verify() reads the recorded fingerprint against this one.
    expect_identical(shapes, vapply(files, link:::.lnk_shape_fingerprint, "",
                                    USE.NAMES = FALSE))
    got
  }
  expect_identical(same(file.path(dir, want$file))$rows, want$rows)
  # Every byte there is, at the start, in the middle and at the end of a first
  # line, and below it: both read each as one fingerprint, and neither stops.
  dir <- withr::local_tempdir()
  at <- expand.grid(byte = 0:255, where = 1:4)
  files <- file.path(dir, sprintf("%03d_%d.csv", at$byte, at$where))
  for (i in seq_len(nrow(at))) {
    x <- as.raw(at$byte[[i]])
    parts <- list(charToRaw("id"), charToRaw(",note"), charToRaw("\n1,a"), charToRaw("\n"))
    sv_write(switch(at$where[[i]],
                    c(x, unlist(parts)),
                    c(parts[[1]], x, unlist(parts[-1])),
                    c(unlist(parts[1:2]), x, unlist(parts[3:4])),
                    c(unlist(parts[1:3]), x, parts[[4]])), files[[i]])
  }
  # And lines that are nothing but NULs or spaces.
  for (b in list(as.raw(c(0, 0, 0)), as.raw(c(0, 10, 49)), charToRaw(" \t\r\n1\n"))) {
    files <- c(files, file.path(dir, paste0("x", length(files), ".csv")))
    sv_write(b, files[[length(files)]])
  }
  shapes <- vapply(files, function(f) sync$shape_fingerprint(sv_read(f)), "", USE.NAMES = FALSE)
  code_in <- c("import os", "d = sys.argv[2]",
               "print(json.dumps([v.shape(v.read(os.path.join(d, n))) for n in sorted(os.listdir(d))]))")
  expect_identical(sv_call(code_in, dir)[order(order(basename(files), method = "radix"))],
                   ifelse(is.na(shapes), "NA", shapes))
  # Nothing below the first line moves it.
  expect_length(unique(shapes[at$where == 4L]), 1L)
  same(file.path(sv_root(), sv_bundles[[1]], sv_targets(sv_bundles[[1]])))
})

test_that("the script and the package hold one row limit", {
  expect_identical(sv_call("print(v.ROWS_MAX_LOST)"), link:::.lnk_sync_rows_max_lost)
})
