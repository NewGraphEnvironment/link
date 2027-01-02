# data-raw/pretest.R: the pre-run gate's pick and verdict (link#372).
#
# data-raw/ is .Rbuildignore'd, so under R CMD check the helper is absent and
# these skip; devtools::test() from the source tree runs them.
#
# LNK_TEST_PRETEST_LIB points the tests at a mutant copy of the helper, and
# LNK_TEST_PRETEST_MAP at a mutant copy of the map (proving they fail).

pt_env <- function() {
  p <- Sys.getenv("LNK_TEST_PRETEST_LIB")
  if (!nzchar(p)) {
    p <- normalizePath(testthat::test_path("..", "..", "data-raw", "pretest.R"), mustWork = FALSE)
  }
  testthat::skip_if_not(file.exists(p), "data-raw/pretest.R absent")
  e <- new.env()
  sys.source(p, envir = e)
  e
}

pt_map_path <- function() {
  p <- Sys.getenv("LNK_TEST_PRETEST_MAP")
  if (!nzchar(p)) {
    p <- normalizePath(testthat::test_path("..", "..", "data-raw", "pretest_inputs.csv"),
                       mustWork = FALSE)
  }
  testthat::skip_if_not(file.exists(p), "data-raw/pretest_inputs.csv absent")
  p
}

pt_r_files <- function() {
  d <- testthat::test_path("..", "..", "R")
  testthat::skip_if_not(dir.exists(d), "R/ absent")
  list.files(d, pattern = "\\.R$")
}

test_that("every file in R/ matches a row of the map", {
  e <- pt_env()
  map <- e$pretest_map_read(pt_map_path())
  changed <- data.frame(repo = "link", path = file.path("R", pt_r_files()), stringsAsFactors = FALSE)
  m <- e$pretest_match(changed, map)
  expect_identical(m$unmapped$path, character())
})

test_that("a file mapped none is not reached from wsg_run_one.R's entry points", {
  e <- pt_env()
  map <- e$pretest_map_read(pt_map_path())
  ns <- asNamespace("link")
  skip_if(is.null(attr(get("lnk_pipeline_run", ns), "srcref")),
          "link loaded without srcrefs (not load_all)")
  script <- testthat::test_path("..", "..", "data-raw", "wsg_run_one.R")
  skip_if_not(file.exists(script), "data-raw/wsg_run_one.R absent")
  entries <- e$pretest_entries(script, ns)
  expect_true(all(e$PRETEST_ENTRIES %in% entries))
  reached <- e$pretest_reach(ns, entries)
  # The walk must see the pipeline itself, or an empty result passes this test.
  expect_true(all(c("lnk_pipeline_run.R", "lnk_pipeline_prepare.R", "utils.R") %in% reached))
  changed <- data.frame(repo = "link", path = file.path("R", reached), stringsAsFactors = FALSE)
  hits <- e$pretest_match(changed, map)$hits
  none_only <- vapply(split(hits$input, hits$path), function(x) all(x == "none"), logical(1))
  expect_identical(names(none_only)[none_only], character())
})

test_that("pretest_reach follows getFromNamespace calls", {
  e <- pt_env()
  ns <- new.env()
  attr(ns, "name") <- "x"
  src <- c("a <- function() b()",
           "b <- function() getFromNamespace(\"c\", \"x\")()",
           "c <- function() 1",
           "d <- function() 2")
  eval(parse(text = src, keep.source = TRUE), envir = ns)
  # srcref files are all the same text connection here, so test the walk by
  # name through a wrapper that maps every function to its own file.
  for (n in c("a", "b", "c", "d")) {
    f <- get(n, ns)
    attr(f, "srcref") <- structure(1L, srcfile = list2env(list(filename = paste0(n, ".R"))))
    assign(n, f, envir = ns)
  }
  expect_identical(e$pretest_reach(ns, "a"), c("a.R", "b.R", "c.R"))
})

test_that("an unmapped file is reported, and {config} matches only the chain", {
  e <- pt_env()
  map <- data.frame(repo = c("link", "link", "fresh"),
                    pattern = c("^R/a\\.R$", "^inst/extdata/configs/{config}/rules\\.yaml$", "^R/f\\.R$"),
                    input = c("segments", "near_river_conn", "none"),
                    why = "w", stringsAsFactors = FALSE)
  changed <- data.frame(repo = c("link", "link", "link", "fresh", "fresh"),
                        path = c("R/a.R", "R/b.R", "inst/extdata/configs/default/rules.yaml",
                                 "R/f.R", "R/a.R"),
                        stringsAsFactors = FALSE)
  m <- e$pretest_match(changed, map, chain = "default")
  expect_identical(m$unmapped$path, c("R/b.R", "R/a.R"))
  expect_identical(m$unmapped$repo, c("link", "fresh"))
  expect_identical(sort(m$hits$input), c("near_river_conn", "none", "segments"))
  m2 <- e$pretest_match(changed[3, ], map, chain = "bcfishpass")
  expect_identical(m2$unmapped$path, "inst/extdata/configs/default/rules.yaml")
  expect_identical(e$pretest_inputs(m$hits), c("near_river_conn", "segments"))
})

test_that("the map refuses a bad repo, an empty why and a pattern that does not compile", {
  e <- pt_env()
  f <- withr::local_tempfile(fileext = ".csv")
  w <- function(...) writeLines(c("repo,pattern,input,why", ...), f)
  w("link,^R/a\\.R$,any,ok")
  expect_identical(nrow(e$pretest_map_read(f)), 1L)
  w("lnk,^R/a\\.R$,any,ok")
  expect_error(e$pretest_map_read(f), "repo must be")
  w("link,^R/a\\.R$,any,")
  expect_error(e$pretest_map_read(f), "needs a pattern")
  w("link,^R/(a\\.R$,any,ok")
  expect_error(e$pretest_map_read(f), "does not compile")
})

test_that("each input takes its top groups among those with history, ties by code", {
  e <- pt_env()
  history <- data.frame(wsg = c("AAAA", "BBBB", "CCCC", "DDDD"),
                        minutes = c(1, 9, 3, 2), host = "m1", stringsAsFactors = FALSE)
  values <- list(near_river_conn = data.frame(wsg = c("QUES", "CCCC", "BBBB", "AAAA"),
                                              value = c(99, 5, 5, 1)),
                 dams = data.frame(wsg = c("AAAA", "DDDD"), value = c(NA, 3)))
  p <- e$pretest_pick(values, history, per_input = 2L)
  expect_identical(p$wsg, c("BBBB", "CCCC", "DDDD"))
  expect_identical(p$input, c("near_river_conn", "near_river_conn", "dams"))
  expect_identical(p$rank, c(1L, 2L, 1L))
  expect_error(e$pretest_pick(list(x = data.frame(wsg = "QUES", value = 1)), history),
               "no group with history")
})

test_that("any alone picks the fastest group; none alone picks nothing", {
  e <- pt_env()
  history <- data.frame(wsg = c("AAAA", "BBBB"), minutes = c(4, 0.5), host = "m1",
                        stringsAsFactors = FALSE)
  p <- e$pretest_pick(list(), history, any = TRUE)
  expect_identical(p$wsg, "BBBB")
  expect_identical(p$input, "any")
  expect_identical(nrow(e$pretest_pick(list(), history, any = FALSE)), 0L)
  # any beside a query input adds no group of its own
  p2 <- e$pretest_pick(list(segments = data.frame(wsg = "AAAA", value = 1)), history, any = TRUE)
  expect_identical(p2$wsg, "AAAA")
})

test_that("the bound is k times history with a floor, and the statement bound follows it", {
  e <- pt_env()
  expect_equal(e$pretest_bound(c(0.5, 4, 16.3), k = 3, floor_min = 5), c(5, 12, 48.9))
  expect_error(e$pretest_bound(c(1, NA)), "no history")
  expect_identical(e$pretest_statement_min(c(5, 12.1, 48.9, 0.2), cap = 30), c(5L, 13L, 30L, 1L))
  picks <- data.frame(wsg = c("AAAA", "BBBB", "AAAA"), input = c("x", "y", "y"),
                      value = 1, rank = 1L, stringsAsFactors = FALSE)
  history <- data.frame(wsg = c("AAAA", "BBBB"), minutes = c(2, 7), host = c("m1", "cloud"),
                        stringsAsFactors = FALSE)
  g <- e$pretest_groups(picks, history, k = 3, floor_min = 5)
  expect_identical(g$wsg, c("BBBB", "AAAA"))
  expect_identical(g$inputs, c("y", "x,y"))
  expect_equal(g$bound, c(21, 6))
})

test_that("verdicts: a failed exit, a missing row and a breach each fail the gate", {
  e <- pt_env()
  v <- e$pretest_verdict(exit = c(0L, 1L, 0L, 0L, NA, 124L), run_minutes = c(3, 3, NA, 7, 3, NA),
                         bound = c(5, 5, 5, 5, 5, 5))
  expect_identical(v, c("pass", "failed", "no_row", "bound", "failed", "bound"))
  expect_identical(e$pretest_overall(v), "fail")
  expect_identical(e$pretest_overall(c("pass", "pass")), "pass")
  expect_identical(e$pretest_overall(character()), "fail")
})

test_that("the fresh pin is read from Remotes, once", {
  e <- pt_env()
  d <- c("Remotes:", "    NewGraphEnvironment/fresh@v0.44.0,", "    NewGraphEnvironment/crate@v0.1.0")
  expect_identical(e$pretest_fresh_pin(d), "v0.44.0")
  expect_error(e$pretest_fresh_pin("Remotes: x/y"), "pins fresh 0 times")
})

test_that("changed files come from git, and a bad ref is an error, not an empty diff", {
  e <- pt_env()
  skip_if(!nzchar(Sys.which("git")), "git absent")
  d <- withr::local_tempdir()
  g <- function(...) system2("git", c("-C", d, ...), stdout = TRUE, stderr = TRUE)
  g("init", "-q")
  g("config", "user.email", "t@t")
  g("config", "user.name", "t")
  dir.create(file.path(d, "R"))
  dir.create(file.path(d, "inst/extdata/configs/default"), recursive = TRUE)
  dir.create(file.path(d, "inst/extdata/configs/bcfishpass"), recursive = TRUE)
  writeLines("a", file.path(d, "R/a.R"))
  writeLines("x", file.path(d, "inst/extdata/configs/default/rules.yaml"))
  writeLines("x", file.path(d, "inst/extdata/configs/bcfishpass/rules.yaml"))
  writeLines("x", file.path(d, "NEWS.md"))
  g("add", "-A")
  g("commit", "-qm", "one")
  g("tag", "v1")
  writeLines("b", file.path(d, "R/a.R"))
  writeLines("b", file.path(d, "R/b.R"))
  writeLines("y", file.path(d, "inst/extdata/configs/default/rules.yaml"))
  writeLines("y", file.path(d, "inst/extdata/configs/bcfishpass/rules.yaml"))
  writeLines("y", file.path(d, "NEWS.md"))
  g("add", "-A")
  g("commit", "-qm", "two")
  g("tag", "v2")
  ch <- e$pretest_changed_link(d, "v1", "v2", chain = "default")
  expect_identical(sort(ch$path), c("R/a.R", "R/b.R", "inst/extdata/configs/default/rules.yaml"))
  expect_error(e$pretest_changed_link(d, "nope", "v2", chain = "default"), "failed")
  fr <- e$pretest_changed_fresh(d, "v1", "v2")
  expect_identical(sort(fr$path), c("R/a.R", "R/b.R", "inst/extdata/configs/bcfishpass/rules.yaml",
                                    "inst/extdata/configs/default/rules.yaml"))
  expect_identical(unique(fr$repo), "fresh")
  expect_identical(nrow(e$pretest_changed_fresh(d, "v2", "v2")), 0L)
  expect_error(e$pretest_changed_fresh(d, "v0", "v2"), "failed")
})

test_that("the config chain follows extends", {
  e <- pt_env()
  d <- testthat::test_path("..", "..", "inst", "extdata", "configs")
  skip_if_not(dir.exists(d), "configs absent")
  expect_identical(e$pretest_config_chain(d, "default_tuned"), c("default_tuned", "default"))
  expect_identical(e$pretest_config_chain(d, "default"), "default")
  expect_error(e$pretest_config_chain(d, "nope"), "no config bundle")
})

test_that("a bundle borrows history only from a config it extends, until its own builds cover it", {
  e <- pt_env()
  chain <- c("default_minimal", "default")
  src <- function(hs = "", hc = "", own = FALSE, ch = chain) {
    e$pretest_history_source("fresh_default_minimal", ch[1], hs, hc, ch, own)
  }
  expect_identical(src("fresh_default", "default"),
                   list(schema = "fresh_default", config = "default", borrowed = TRUE))
  # Its own builds, once they cover it.
  expect_identical(src(own = TRUE), list(schema = "fresh_default_minimal", config = "default_minimal",
                                         borrowed = FALSE))
  expect_error(src("fresh_default", "default", own = TRUE), "covers every group")
  # Short of that, a bundle with a parent is told how to borrow; one with no parent keeps its own.
  expect_error(src(), "--history-config=default", fixed = TRUE)
  expect_identical(src(ch = "default"), list(schema = "fresh_default_minimal", config = "default",
                                             borrowed = FALSE))
  expect_error(src("fresh_default"), "go together")
  expect_error(src("", "default"), "go together")
  expect_error(src("fresh_default; drop", "default"), "bad --history-schema")
  expect_error(src("fresh", "bcfishpass"), "not a config default_minimal extends")
  expect_error(src("fresh_default", "default_minimal"), "not a config default_minimal extends")
})

test_that("a record is held to the schema's own builds when they stand, else what it borrowed", {
  e <- pt_env()
  chain <- c("default_minimal", "default")
  rec <- function(verdict = "pass", hs = "fresh_default", hc = "default", at = 2) {
    data.frame(config_name = "default_minimal", verdict = verdict, run_at = at,
               history_schema = hs, history_config = hc, stringsAsFactors = FALSE)
  }
  held <- function(records, own = FALSE, ch = chain) {
    e$pretest_record_history(records, "fresh_default_minimal", "default_minimal", own, ch)
  }
  expect_identical(held(rec()), list(schema = "fresh_default", config = "default"))
  own <- list(schema = "fresh_default_minimal", config = "default_minimal")
  # Builds that cover it win, whatever the record borrowed; a bundle with no parent has only its own.
  expect_identical(held(rec(), own = TRUE), own)
  expect_identical(held(rec(), ch = "default_minimal"), own)
  # The newest pass or fail decides; an override row says nothing about history.
  newest <- rbind(rec(at = 1), rec(hs = NA, hc = NA, at = 2))
  expect_null(held(newest))
  expect_identical(held(rbind(rec(at = 1), rec("override", NA, NA, at = 2))),
                   list(schema = "fresh_default", config = "default"))
  # A table from before the columns, and a config off the chain, borrow nothing.
  expect_null(held(rec()[, c("config_name", "verdict", "run_at")]))
  expect_null(held(rec(hc = "bcfishpass")))
  expect_null(held(rec()[0, ]))
})

test_that("a history is complete only when it holds every group, and holds some", {
  e <- pt_env()
  expect_true(e$pretest_history_complete(c("A", "B"), c("A", "B")))
  expect_true(e$pretest_history_complete(c("A", "B", "C"), c("A", "B")))
  expect_false(e$pretest_history_complete("A", c("A", "B")))
  expect_false(e$pretest_history_complete(NULL, c("A", "B")))
  expect_false(e$pretest_history_complete(character(0), character(0)))
})

test_that("a borrowed history short of the groups the config models is refused", {
  e <- pt_env()
  expect_identical(e$pretest_history_short(c("BULK", "PARS", "ADMS"), c("BULK", "PARS"), "h.log"), "")
  why <- e$pretest_history_short(c("PARS"), c("BULK", "PARS", "ADMS"), "h.log")
  expect_match(why, "h.log holds 1 of the 3 groups", fixed = TRUE)
  expect_match(why, "missing BULK, ADMS", fixed = TRUE)
  many <- e$pretest_history_short(character(0), sprintf("G%03d", 1:7), "h.log")
  expect_match(many, "G005, ...", fixed = TRUE)
})

test_that("a history no range can cover is named before any range is read", {
  e <- pt_env()
  expect_identical(e$pretest_history_uncoverable(c("a", "b"), c(FALSE, FALSE)), "")
  expect_match(e$pretest_history_uncoverable(c("a", NA), c(FALSE, FALSE)), "no link_sha")
  expect_match(e$pretest_history_uncoverable(c("a", "b"), c(FALSE, TRUE)), "dirty tree")
  expect_match(e$pretest_history_uncoverable("a", NA), "dirty tree")
})

test_that("every file under inst/extdata, DESCRIPTION and the run's data-raw scripts matches a row", {
  e <- pt_env()
  map <- e$pretest_map_read(pt_map_path())
  root <- testthat::test_path("..", "..")
  skip_if_not(dir.exists(file.path(root, "inst", "extdata")), "inst/extdata absent")
  f <- list.files(file.path(root, "inst", "extdata"), recursive = TRUE)
  f <- c(file.path("inst/extdata", f), "DESCRIPTION",
         grep("^data-raw/", e$PRETEST_LINK_PATHS, value = TRUE))
  # How a try ends and the loop that reads it are part of a run (link#745).
  expect_true(all(c("data-raw/wsg_run_try.R", "data-raw/wsg_run_bucket.sh") %in% f))
  bundle <- ifelse(grepl("^inst/extdata/configs/[^/]+/", f),
                   sub("^inst/extdata/configs/([^/]+)/.*$", "\\1", f), "")
  unmapped <- character()
  for (b in unique(bundle)) {
    x <- f[bundle == b]
    m <- e$pretest_match(data.frame(repo = "link", path = x, stringsAsFactors = FALSE), map,
                         chain = if (nzchar(b)) b else character())
    unmapped <- c(unmapped, m$unmapped$path)
  }
  expect_identical(unmapped, character())
})

test_that("the crossing override files map to crossings, the deleted misc file to none (#604, #611)", {
  e <- pt_env()
  map <- e$pretest_map_read(pt_map_path())
  root <- testthat::test_path("..", "..")
  skip_if_not(dir.exists(file.path(root, "inst", "extdata")), "inst/extdata absent")
  bundles <- c("bcfishpass", "default", "default_extrabreaks", "default_rearbreaks")
  inputs <- function(bundle, file, deleted = FALSE) {
    path <- file.path("inst/extdata/configs", bundle, "overrides", file)
    expect_identical(file.exists(file.path(root, path)), !deleted, info = path)
    m <- e$pretest_match(data.frame(repo = "link", path = path, stringsAsFactors = FALSE),
                         map, chain = bundle)
    sort(unique(m$hits$input))
  }
  for (b in bundles) {
    for (f in c("user_modelled_crossing_fixes.csv", "user_pscis_barrier_status.csv",
                "pscis_modelledcrossings_streams_xref.csv")) {
      expect_identical(inputs(b, f), "crossings", info = paste(b, f))
    }
    # gone from the bundles; a gate range that spans the deletion lists the path
    # as changed, and an unmapped path refuses the gate
    expect_identical(inputs(b, "user_crossings_misc.csv", deleted = TRUE), "none", info = b)
  }
  for (b in c("default_extrabreaks", "default_rearbreaks")) {
    expect_identical(inputs(b, "user_modelled_crossing_fixes_20240825.csv"), "crossings",
                     info = b)
  }
})

pt_git_repo <- function(e) {
  testthat::skip_if(!nzchar(Sys.which("git")), "git absent")
  d <- withr::local_tempdir(.local_envir = parent.frame())
  g <- function(...) system2("git", c("-C", d, ...), stdout = TRUE, stderr = TRUE)
  g("init", "-q")
  g("config", "user.email", "t@t")
  g("config", "user.name", "t")
  dir.create(file.path(d, "R"))
  dir.create(file.path(d, "inst/extdata/configs/default"), recursive = TRUE)
  dir.create(file.path(d, "inst/extdata/configs/bcfishpass"), recursive = TRUE)
  commit <- function(files, msg) {
    for (nm in names(files)) writeLines(files[[nm]], file.path(d, nm))
    g("add", "-A")
    g("commit", "-qm", shQuote(msg))
    g("rev-parse", "HEAD")
  }
  list(dir = d, commit = commit)
}

test_that("a borrowing bundle's bad own builds are named as its own, with the remedy", {
  e <- pt_env()
  r <- pt_git_repo(e)
  a <- r$commit(list("R/a.R" = "one"), "a")
  b <- r$commit(list("R/a.R" = "two"), "b")
  r <- c(r, list(a = a, b = b))
  own <- function(sha, dirty, wsg = "ADMS") data.frame(wsg = wsg, link_sha = sha, link_dirty = dirty)
  expect_identical(e$pretest_own_builds_why(r$dir, r$a, r$b, NULL, "s"), "")
  expect_identical(e$pretest_own_builds_why(r$dir, r$a, r$b, own(r$b, FALSE), "s"), "")
  why <- e$pretest_own_builds_why(r$dir, r$a, r$b, rbind(own(r$b, FALSE, "BULK"), own(r$b, TRUE)), "s")
  expect_match(why, "s.log's own builds (ADMS): history holds a build from a dirty tree", fixed = TRUE)
  expect_match(why, "re-model them clean", fixed = TRUE)
  # A sha off the range names the groups it has.
  expect_match(e$pretest_own_builds_why(r$dir, r$b, r$b, own(r$a, FALSE), "s"), "own builds (ADMS): the range starts", fixed = TRUE)
})

test_that("a gate record holds across commits that touch only none files", {
  e <- pt_env()
  r <- pt_git_repo(e)
  desc <- function(v, fresh = "v0.44.0") c(paste("Version:", v), "Remotes:",
                                            paste0("    NewGraphEnvironment/fresh@", fresh))
  run <- r$commit(list("R/a.R" = "a", "R/v.R" = "v", DESCRIPTION = desc("1")), "last run")
  gated <- r$commit(list("R/a.R" = "a2"), "gated")
  bump <- r$commit(list(DESCRIPTION = desc("2"), "R/v.R" = "v2",
                        "inst/extdata/configs/bcfishpass/rules.yaml" = "x"), "bump")
  map <- data.frame(repo = "link",
                    pattern = c("^R/a\\.R$", "^R/v\\.R$", "^DESCRIPTION$",
                                "^inst/extdata/configs/{config}/rules\\.yaml$"),
                    input = c("segments", "none", "none", "segments"), why = "w",
                    stringsAsFactors = FALSE)
  rec <- function(...) {
    x <- list(run_at = as.POSIXct("2026-10-28 12:00", tz = "UTC"), config_name = "default",
              link_sha = gated, link_dirty = FALSE, fresh_sha = "f1", since_sha = run,
              until_sha = gated, verdict = "pass", notes = NA_character_)
    x[names(list(...))] <- list(...)
    as.data.frame(x, stringsAsFactors = FALSE)
  }
  chk <- function(records, head = bump, fresh = "f1", hist = run, dirty = FALSE) {
    e$pretest_record_check(records, "default", head, fresh, hist, dirty, r$dir, map, "default")
  }
  expect_true(chk(rec())$ok)
  expect_match(chk(rec()[0, ])$why, "no gate record")
  expect_match(chk(rec(verdict = "fail", notes = "QUES bound"))$why, "failed: QUES bound")
  expect_match(chk(rec(link_dirty = TRUE))$why, "dirty")
  expect_match(chk(rec(), fresh = "f2")$why, "installed is")
  expect_match(chk(rec(since_sha = gated))$why, "range starts")
  expect_match(chk(rec(), dirty = TRUE)$why, "dirty tree")
  expect_match(chk(rec(), dirty = NA)$why, "dirty tree")
  expect_match(chk(rec(), hist = character(), dirty = logical())$why, "no history under config")
  # history built on a branch the gated line never held: its code is in no diff
  side <- system2("git", c("-C", r$dir, "rev-parse", "HEAD"), stdout = TRUE)
  system2("git", c("-C", r$dir, "checkout", "-q", "-b", "side", run), stdout = TRUE, stderr = TRUE)
  off <- r$commit(list("R/a.R" = "side edit"), "side")
  system2("git", c("-C", r$dir, "checkout", "-q", side), stdout = TRUE, stderr = TRUE)
  expect_match(chk(rec(), hist = c(run, off), dirty = c(FALSE, FALSE))$why, "not on the line")
  expect_match(chk(rec(config_name = "bcfishpass"))$why, "no gate record for config default")
  # a newer fail overrides an older pass
  both <- rbind(rec(), rec(run_at = as.POSIXct("2026-10-28 13:00", tz = "UTC"), verdict = "fail",
                           notes = "x"))
  expect_false(chk(both)$ok)
  # override rows are the run's, not the gate's
  ovr <- rbind(rec(), rec(run_at = as.POSIXct("2026-10-28 13:00", tz = "UTC"), verdict = "override"))
  expect_true(chk(ovr)$ok)
  # a modelling-path change after the gate voids it
  moved <- r$commit(list("R/a.R" = "a3"), "moved")
  expect_match(chk(rec(), head = moved)$why, "on the modelling path: R/a.R")
  unm <- r$commit(list("R/new.R" = "n"), "new file")
  expect_match(chk(rec(), head = unm)$why, "unmapped: R/new.R")
  expect_error(chk(rec(link_sha = "0000000000000000000000000000000000000000")), "failed")
  # a record without a fresh SHA never clears a run
  expect_match(chk(rec(fresh_sha = NA_character_))$why, "recorded no fresh SHA")
  # a fresh pin bump voids a record
  pin <- r$commit(list(DESCRIPTION = desc("3", fresh = "v0.45.0")), "pin fresh")
  expect_match(chk(rec(), head = pin, fresh = "f1")$why, "pins fresh v0.45.0, the gate ran at v0.44.0")
  # the gate's own rules are read at HEAD, so a change to them voids a record
  dir.create(file.path(r$dir, "data-raw"), showWarnings = FALSE)
  rul <- r$commit(list("data-raw/pretest_inputs.csv" = "relabelled"), "rules")
  expect_match(chk(rec(), head = rul)$why, "own rules changed since it ran: data-raw/pretest_inputs.csv")
  # a none file the modelling path now reaches counts as moved
  expect_true(chk(rec())$ok)
  reach <- e$pretest_record_check(rec(), "default", bump, "f1", run, FALSE, r$dir, map, "default",
                                  reached = c("a.R", "v.R"))
  expect_match(reach$why, "on the modelling path: R/v.R")
})

test_that("fresh's changed files include inst/extdata, and git warnings never become paths", {
  e <- pt_env()
  r <- pt_git_repo(e)
  a <- r$commit(list("R/f.R" = "a", "inst/extdata/wsg_outlet.csv" = "x", "NEWS.md" = "1"), "one")
  b <- r$commit(list("inst/extdata/wsg_outlet.csv" = "y", "NEWS.md" = "2"), "two")
  fr <- e$pretest_changed_fresh(r$dir, a, b)
  expect_identical(fr$path, "inst/extdata/wsg_outlet.csv")
  expect_identical(e$pretest_git(r$dir, c("rev-parse", "--verify", paste0(b, "^{commit}"))), b)
  # Without quoting, `touch` would run in R's working directory: run there.
  withr::local_dir(r$dir)
  expect_error(e$pretest_git(r$dir, c("rev-parse", "--verify", "x; touch pwned")), "failed")
  expect_false(file.exists(file.path(r$dir, "pwned")))
  expect_identical(e$pretest_since_covers(r$dir, a, b, b, FALSE), "")
  expect_match(e$pretest_since_covers(r$dir, b, b, a, FALSE), "after history built at")
  expect_match(e$pretest_since_covers(r$dir, a, b, c(b, NA), c(FALSE, FALSE)), "no link_sha")
  expect_match(e$pretest_since_covers(r$dir, a, b, b, NA), "dirty tree")
  # history built past the end of the range is in no diff
  expect_match(e$pretest_since_covers(r$dir, a, a, b, FALSE), "not on the line")
})

test_that("the default --since is the earliest newest build, and dirty history refuses", {
  e <- pt_env()
  h <- data.frame(wsg = c("OKAN", "ADMS", "BULK"), link_sha = c("b", "a", "a"),
                  link_dirty = FALSE,
                  date_start = as.POSIXct(c("2026-10-24", "2026-10-23 08:00", "2026-10-23 09:00"),
                                          tz = "UTC"), stringsAsFactors = FALSE)
  expect_identical(e$pretest_since_default(h), "a")
  h$link_dirty[1] <- TRUE
  expect_error(e$pretest_since_default(h), "dirty tree \\(OKAN\\)")
  expect_error(e$pretest_since_default(h[0, ]), "no history row")
})

test_that("changed link files leave out bundles outside the chain", {
  e <- pt_env()
  r <- pt_git_repo(e)
  a <- r$commit(list("R/a.R" = "a", DESCRIPTION = "Version: 1"), "one")
  b <- r$commit(list("inst/extdata/configs/bcfishpass/rules.yaml" = "x",
                     "inst/extdata/configs/default/rules.yaml" = "y", DESCRIPTION = "Version: 2",
                     "NEWS.md" = "n"), "two")
  ch <- e$pretest_changed_link(r$dir, a, b, chain = "default")
  expect_identical(sort(ch$path), c("DESCRIPTION", "inst/extdata/configs/default/rules.yaml"))
})

test_that("pretest_check.R clears a run only on a passing record, and an override row is not one", {
  conn <- skip_if_no_db()
  info <- DBI::dbGetInfo(conn)
  skip_if_not(identical(info$host, "localhost") && identical(info$dbname, "fwapg"),
              "needs the local docker fwapg")
  root <- normalizePath(testthat::test_path("..", ".."))
  script <- file.path(root, "data-raw", "pretest_check.R")
  skip_if_not(file.exists(script), "data-raw/pretest_check.R absent")
  skip_if(!nzchar(Sys.which("psql")), "psql absent")
  head_sha <- system2("git", c("-C", root, "rev-parse", "HEAD"), stdout = TRUE)
  schema <- paste0("zz_test372_", Sys.getpid())
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", schema))
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema)))
  check <- function(fresh = "f1") {
    out <- suppressWarnings(system2("Rscript", c(shQuote(script), "--config=default",
                                                 paste0("--schema=", schema),
                                                 paste0("--head=", head_sha),
                                                 paste0("--fresh-sha=", fresh)),
                                    stdout = TRUE, stderr = TRUE))
    list(status = if (is.null(attr(out, "status"))) 0L else attr(out, "status"),
         out = paste(out, collapse = " "))
  }
  # Uncommitted code is code no gate ran: a dirty checkout never clears.
  dirty <- system2("git", c("-C", shQuote(root), "status", "--porcelain", "--",
                            shQuote(":(top,exclude)data-raw/logs")), stdout = TRUE)
  if (length(dirty)) {
    r <- check()
    expect_identical(r$status, 1L)
    expect_match(r$out, "uncommitted changes")
    skip("checkout dirty: the rest needs a committed tree")
  }
  r <- check()
  expect_identical(r$status, 1L)
  expect_match(r$out, "log_pretest does not exist")
  # history: one finished default build at HEAD
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.log (watershed_group_code text, host text, link_sha text, link_dirty boolean,
       date_start timestamptz, date_end timestamptz, config_name text)", schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log VALUES ('AAAA', 'm1', $1, false, now() - interval '5 min', now(), 'default')",
    schema), params = list(head_sha))

  # The override row the driver writes on --pretest-note: recorded, never a gate.
  psql <- function(sql_file, ...) {
    v <- c(...)
    system2("psql", c("-h", "localhost", "-U", "postgres", "-d", "fwapg", "-X", "-q",
                      "-v", "ON_ERROR_STOP=1", as.vector(rbind("-v", shQuote(paste0(names(v), "=", v)))),
                      "-f", shQuote(sql_file)),
            env = "PGPASSWORD=postgres", stdout = TRUE, stderr = TRUE)
  }
  psql(file.path(root, "data-raw", "pretest_override.sql"), schema = schema, config = "default",
       sha = head_sha, note = "it's urgent", uid = "20261028_000000-test")
  n <- DBI::dbGetQuery(conn, sprintf("SELECT verdict, notes FROM %s.log_pretest", schema))
  expect_identical(n$verdict, "override")
  expect_identical(n$notes, "run_uid 20261028_000000-test: it's urgent")
  r <- check()
  expect_identical(r$status, 1L)
  expect_match(r$out, "no gate record for config default")

  # The driver's own function, on --preflight-note: a second override row, told
  # apart by the option's name, and no gate either.
  drv <- file.path(root, "data-raw", "study_area_run.sh")
  sh <- withr::local_tempfile(fileext = ".sh")
  calls <- grep("^\\[ -z \"\\$(PRETEST|PREFLIGHT)_NOTE\" \\] \\|\\| record_override", readLines(drv), value = TRUE)
  expect_length(calls, 2L)
  writeLines(c("set -euo pipefail",
               system2("awk", c(shQuote("/^record_override\\(\\)/,/^}/"), shQuote(drv)), stdout = TRUE),
               sprintf("REPO_ROOT=%s SCHEMA=%s CONFIG=default RUN_SHA=%s RUN_UID=u2", shQuote(root), schema, head_sha),
               "PRETEST_NOTE= PREFLIGHT_NOTE=\"one host's data is older\"", calls, "echo END"), sh)
  out <- system2("bash", sh, stdout = TRUE, stderr = TRUE)
  expect_identical(out[length(out)], "END")
  n <- DBI::dbGetQuery(conn, sprintf(
    "SELECT verdict, notes FROM %s.log_pretest WHERE notes LIKE 'run_uid u2:%%'", schema))
  expect_identical(n$verdict, "override")
  expect_identical(n$notes, "run_uid u2: --preflight-note: one host's data is older")
  r <- check()
  expect_identical(r$status, 1L)
  expect_match(r$out, "no gate record for config default")

  cols <- paste("run_at, config_name, link_sha, link_dirty, fresh_sha, since_sha, until_sha,",
                "scratch, k, floor_min, per_input, groups, verdict, notes")
  vals <- "$1, 'default', $2, false, $3, $2, $2, 's', 3, 5, 2, 'AAAA:pass', $4, NULL"
  ins_sql <- sprintf("INSERT INTO %s.log_pretest (%s) VALUES (%s)", schema, cols, vals)
  ins <- function(verdict, fresh, at) {
    DBI::dbExecute(conn, ins_sql, params = list(as.POSIXct(at, tz = "UTC"), head_sha, fresh, verdict))
  }
  ins("pass", "f1", "2026-10-28 10:00")
  r <- check()
  expect_identical(r$status, 0L)
  expect_match(r$out, "gate passed at")
  r <- check(fresh = "f2")
  expect_identical(r$status, 1L)
  expect_match(r$out, "installed is")
  ins("fail", "f1", "2026-10-28 11:00")
  r <- check()
  expect_identical(r$status, 1L)
  expect_match(r$out, "newest gate record failed")
})

test_that("history is read under the run's config only", {
  e <- pt_env()
  sql <- e$pretest_history_sql("fresh", "default")
  expect_match(sql, "config_name = 'default'", fixed = TRUE)
  expect_error(e$pretest_history_sql("fresh", "x'; drop"), "config")
})

test_that("pretest_none_reached names a none file the path reaches, and only that", {
  e <- pt_env()
  hits <- data.frame(repo = c("link", "link", "link", "fresh"),
                     path = c("R/a.R", "R/b.R", "R/b.R", "R/c.R"),
                     input = c("none", "none", "segments", "none"), why = "w",
                     stringsAsFactors = FALSE)
  expect_identical(e$pretest_none_reached(hits, c("a.R", "b.R", "c.R")), "R/a.R")
  expect_identical(e$pretest_none_reached(hits, NULL), character())
})

test_that("the entries are read from the script, and a dropped entry is an error", {
  e <- pt_env()
  ns <- new.env()
  for (n in c(e$PRETEST_ENTRIES, "lnk_new")) assign(n, function() NULL, envir = ns)
  f <- withr::local_tempfile(fileext = ".R")
  writeLines(c(paste0(setdiff(e$PRETEST_ENTRIES, ".lnk_timeout_statement"), "()"),
               "link:::.lnk_timeout_statement()", "lnk_new()", "print(1)"), f)
  expect_setequal(e$pretest_entries(f, ns), c(e$PRETEST_ENTRIES, "lnk_new"))
  writeLines("lnk_db_conn()", f)
  expect_error(e$pretest_entries(f, ns), "no longer calls")
})

test_that("no fresh file mapped none is reached at the fresh DESCRIPTION pins", {
  e <- pt_env()
  root <- normalizePath(testthat::test_path("..", ".."))
  fresh_repo <- file.path(dirname(root), "fresh")
  skip_if_not(dir.exists(file.path(fresh_repo, ".git")) || file.exists(file.path(fresh_repo, ".git")),
              "no fresh checkout beside link")
  pin <- e$pretest_fresh_pin(readLines(file.path(root, "DESCRIPTION")))
  has_tag <- tryCatch({
    e$pretest_git(fresh_repo, c("rev-parse", "--verify", paste0(pin, "^{commit}")))
    TRUE
  }, error = function(err) FALSE)
  skip_if_not(has_tag, paste("fresh checkout lacks", pin))
  reached <- e$pretest_reach_fresh_at(root, fresh_repo, pin)
  expect_true(all(c("frs_near_river.R", "frs_habitat_classify.R") %in% reached))
  map <- e$pretest_map_read(pt_map_path())
  hits <- e$pretest_match(data.frame(repo = "fresh", path = file.path("R", reached),
                                     stringsAsFactors = FALSE), map)$hits
  expect_identical(e$pretest_none_reached(hits, reached, repo = "fresh"), character())
})

test_that("namespace calls are read from the parsed body and formals, however deparse wraps them", {
  e <- pt_env()
  f <- function(outlets = fresh::frs_wsg_outlets()) {
    resolve <- utils::getFromNamespace(".frs_first_internal",
                                       "fresh")
    a_very_long_name_that_pushes_the_line_past_the_deparse_width <- list(1, 2, 3, 4, 5, 6, 7, 8, 9)
    specs <- getFromNamespace(".frs_second_internal", ns = "fresh")
    other <- getFromNamespace("x", "crate")
    fresh:::.frs_third_internal(1)
  }
  expect_setequal(e$pretest_ns_calls(f, "fresh"),
                  c("frs_wsg_outlets", ".frs_first_internal", ".frs_second_internal",
                    ".frs_third_internal"))
})

test_that("a new gate script voids a record without anyone listing it", {
  e <- pt_env()
  r <- pt_git_repo(e)
  desc <- c("Version: 1", "Remotes:", "    NewGraphEnvironment/fresh@v0.44.0")
  dir.create(file.path(r$dir, "data-raw"), showWarnings = FALSE)
  a <- r$commit(list("R/a.R" = "a", DESCRIPTION = desc), "run")
  b <- r$commit(list("data-raw/pretest_newthing.R" = "x"), "new gate script")
  out <- e$pretest_git(r$dir, c("diff", "--name-only", a, b, "--", e$PRETEST_RULES))
  expect_identical(out, "data-raw/pretest_newthing.R")
})


# -- History without flags, and minutes from the committed record (link#450) -----

test_that("an ancestor's history is found through extends, nearest first, by most groups", {
  e <- pt_env()
  ch <- c("default_minimal", "default")
  cand <- data.frame(
    schema = c("fresh_default", "fresh_default_20261023", "fresh_smoke369b", "fresh"),
    config = c("default", "default", "default", "bcfishpass"),
    # bigint counts arrive as integer64; as text here, so plain-number ordering is what is tested
    n_groups = c("241", "241", "2", "250"),
    newest = as.POSIXct(c("2026-11-03", "2026-10-23", "2099-01-01", "2026-11-04"), tz = "UTC"),
    stringsAsFactors = FALSE)
  expect_identical(e$pretest_ancestor_pick(cand, ch),
                   list(schema = "fresh_default", config = "default", borrowed = TRUE))
  # The nearest ancestor with builds wins over a farther one with more.
  ch3 <- c("leaf", "mid", "default")
  cand3 <- rbind(cand, data.frame(schema = "fresh_mid", config = "mid", n_groups = "3",
                                  newest = as.POSIXct("2026-01-01", tz = "UTC")))
  expect_identical(e$pretest_ancestor_pick(cand3, ch3)$schema, "fresh_mid")
  # No parent, or no ancestor with builds here: none.
  expect_null(e$pretest_ancestor_pick(cand, "default"))
  expect_null(e$pretest_ancestor_pick(cand[cand$config == "bcfishpass", ], ch))
  expect_null(e$pretest_ancestor_pick(cand[0, ], ch))
})

test_that("minutes come from the newer of the log and the record, scaled to the gate host", {
  e <- pt_env()
  t <- function(x) as.POSIXct(x, tz = "UTC")
  local <- data.frame(wsg = c("AAAA", "BBBB"), host = c("m1", "m1"), minutes = c(10, 10),
                      date_start = t(c("2026-11-05", "2026-10-01")), stringsAsFactors = FALSE)
  record <- data.frame(wsg = c("AAAA", "BBBB", "CCCC", "CCCC"),
                       config = c("default", "default", "default", "default_minimal"),
                       host = c("cloud1", "cloud1", "cloud1", "cloud1"),
                       minutes = c(20, 20, 30, 40),
                       date_start = t(c("2026-11-03", "2026-11-03", "2026-11-03", "2026-11-02")),
                       stringsAsFactors = FALSE)
  # speeds: m1 2, cloud 1; the gate runs on m1 (2)
  speed_of <- function(h) ifelse(h == "m1", 2, 1)
  m <- e$pretest_minutes(c("AAAA", "BBBB", "CCCC", "DDDD"), local, record,
                         c("default_minimal", "default"), speed_of, gate_speed = 2)
  # AAAA: the log row is newer, measured on m1 itself (10 * 2 / 2)
  expect_identical(m$source, c("log", "record", "record", "fixed"))
  expect_equal(m$minutes[1], 10)
  # BBBB: the record is newer, measured on cloud at half m1's speed (20 * 1 / 2)
  expect_equal(m$minutes[2], 10)
  # CCCC: the nearest config on the chain that has a row (default_minimal's 40, not default's 30)
  expect_equal(m$minutes[3], 20)
  # DDDD: in neither, the fixed bound, unscaled
  expect_equal(m$minutes[4], e$PRETEST_FIXED_MIN)
  expect_identical(m$host[4], "fixed")
  # An excluded group takes the median of the measured rest.
  mx <- e$pretest_minutes(c("AAAA", "BBBB", "CCCC"), local, record,
                          c("default_minimal", "default"), speed_of, 2, exclude = "CCCC")
  expect_identical(mx$source[3], "median")
  expect_equal(mx$minutes[3], 10)
  # With no log at all, the record alone answers.
  m0 <- e$pretest_minutes("BBBB", local[0, ], record, "default", speed_of, 2)
  expect_identical(m0$source, "record")
})

test_that("the committed minutes record parses and refuses a malformed row", {
  e <- pt_env()
  p <- normalizePath(testthat::test_path("..", "..", "data-raw", "logs", "build_minutes.csv"),
                     mustWork = FALSE)
  testthat::skip_if_not(file.exists(p), "build_minutes.csv absent")
  b <- e$pretest_build_minutes_read(p)
  expect_identical(names(b), e$PRETEST_BUILD_MINUTES_COLS)
  expect_gt(nrow(b), 0L)
  expect_false(anyDuplicated(paste(b$config, b$wsg, b$run_uid)) > 0)
  bad <- withr::local_tempfile(fileext = ".csv")
  writeLines(c(paste(e$PRETEST_BUILD_MINUTES_COLS, collapse = ","),
               "ADMS,default,u,m1,m1,s,f,2026-11-03 16:57,2.9"), bad)
  expect_error(e$pretest_build_minutes_read(bad), "date_start")
  expect_identical(nrow(e$pretest_build_minutes_read(file.path(tempdir(), "none.csv"))), 0L)
})

test_that("every query input is known, so a gate with no history picks on each", {
  e <- pt_env()
  d <- normalizePath(testthat::test_path("..", "..", "data-raw"), mustWork = FALSE)
  inp <- e$pretest_all_inputs(d)
  expect_true(length(inp) >= 7L)
  expect_true(all(c("crossings", "dams", "gradient", "segments") %in% inp))
  expect_false(any(inp %in% e$PRETEST_SPECIAL))
})

test_that("an every-input record holds while the bundle has no build here, and only then", {
  e <- pt_env()
  rec <- function(src = "every_input", at = 1) {
    data.frame(config_name = "default", verdict = "pass", run_at = at,
               history_schema = NA_character_, history_config = NA_character_,
               range_source = src, stringsAsFactors = FALSE)
  }
  held <- function(records, own_n, ch = "default") {
    e$pretest_record_history(records, "fresh_default", "default", FALSE, ch, own_n = own_n)
  }
  expect_true(isTRUE(held(rec(), 0L)$every_input))
  # Once the bundle has builds here, those are what a gate must cover.
  expect_null(held(rec(), 3L)$every_input)
  # A diffed record is not an every-input record.
  expect_null(held(rec("own"), 0L)$every_input)
  # A record table from before range_source reads as a diffed one.
  expect_null(held(rec()[, setdiff(names(rec()), "range_source")], 0L)$every_input)
})

test_that("the launch check asks an every-input history for an every-input record", {
  e <- pt_env()
  repo <- normalizePath(testthat::test_path("..", ".."), mustWork = FALSE)
  testthat::skip_if_not(dir.exists(file.path(repo, ".git")), "not a git checkout")
  head <- e$pretest_git(repo, c("rev-parse", "HEAD"))
  rec <- data.frame(config_name = "default", verdict = "pass", run_at = 1, link_dirty = FALSE,
                    fresh_sha = "f", since_sha = head, link_sha = head, notes = NA_character_,
                    range_source = "own", stringsAsFactors = FALSE)
  map <- e$pretest_map_read(pt_map_path())
  r <- e$pretest_record_check(rec, "default", head, "f", character(), logical(), repo, map,
                              "default", every_input = TRUE)
  expect_false(r$ok)
  expect_match(r$why, "diffed a range")
})
