# The data-raw drivers refuse to run without an explicit config (link#278), and
# the three that write persist tables refuse a bundle other than bcfishpass with
# no LNK_SCHEMA. data-raw/ is .Rbuildignore'd, so under R CMD check the scripts
# are absent and these skip; devtools::test() from the source tree runs them, and
# the source-tests job in .github/workflows/R-CMD-check.yaml does so in CI.
# LNK_TEST_DRIVER_DIR points the tests at a mutant copy of data-raw/ (proving
# they fail). Mutate only the shell drivers that way: a mutant R driver that
# accepts a config connects to the local fwapg and models for real. A shell
# driver without a refusal goes on too, so a test of one that stands before a
# write runs a copy whose writer is a stub.

driver_path <- function(name) {
  d <- Sys.getenv("LNK_TEST_DRIVER_DIR",
                  testthat::test_path("..", "..", "data-raw"))
  p <- normalizePath(file.path(d, name), mustWork = FALSE)
  testthat::skip_if_not(file.exists(p), paste0("data-raw/", name, " absent"))
  p
}

# Run an R driver with no database reached (the refusals come before load_all).
run_r_driver <- function(name, args = character(), env = character()) {
  out <- suppressWarnings(system2(
    file.path(R.home("bin"), "Rscript"), c(shQuote(driver_path(name)), args),
    stdout = TRUE, stderr = TRUE, env = c("LNK_SCHEMA=", env)))
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
}

run_sh_driver <- function(name, args = character(), env = character()) {
  bash <- hosts_bash()
  testthat::skip_if_not(nzchar(bash), "no bash >= 5.1 found")
  out <- suppressWarnings(system2(
    bash, c(shQuote(driver_path(name)), args),
    stdout = TRUE, stderr = TRUE, env = c("LNK_SCHEMA=", "LNK_RUN_LABEL=", env)))
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
}

test_that("each R driver with no config exits non-zero and says the config is required", {
  cases <- list(
    list("wsg_run_one.R", "DEAD"),
    list("wsg_recompute_one.R", "DEAD"),
    list("study_area_wsgs.R", "DEAD"),
    list("study_area_compare.R", c("o.csv", "DEAD")),
    list("host_stamp.R", character()),
    list("barriers_views_build.R", character()),
    list("study_area_buckets.R", character()),
    list("access_disagree_349.R", character()),
    list("barriers_seed.R", character())
  )
  for (cs in cases) {
    r <- run_r_driver(cs[[1]], cs[[2]])
    expect_gt(r$status, 0L, label = cs[[1]])
    expect_match(r$out, "config is required", fixed = TRUE, info = cs[[1]])
  }
})

test_that("the variants drivers need --base", {
  for (nm in c("habitat_variants_build.R", "habitat_variants_score.R")) {
    r <- run_r_driver(nm)
    expect_gt(r$status, 0L, label = nm)
    expect_match(r$out, "config is required", fixed = TRUE, info = nm)
  }
})

test_that("parity_crosssection.R needs LNK_CONFIG, and LNK_SCHEMA for a non-bcfishpass one", {
  r <- run_r_driver("parity_crosssection.R", env = "LNK_CONFIG=")
  expect_gt(r$status, 0L)
  expect_match(r$out, "config is required", fixed = TRUE)
  r <- run_r_driver("parity_crosssection.R", env = "LNK_CONFIG=default")
  expect_gt(r$status, 0L)
  expect_match(r$out, "LNK_SCHEMA is required", fixed = TRUE)
})

test_that("the persist-writing drivers refuse a non-bcfishpass config with no LNK_SCHEMA", {
  for (nm in c("wsg_run_one.R", "wsg_recompute_one.R", "barriers_views_build.R")) {
    args <- if (nm == "barriers_views_build.R") "default" else c("DEAD", "default")
    r <- run_r_driver(nm, args)
    expect_gt(r$status, 0L, label = nm)
    expect_match(r$out, "LNK_SCHEMA is required", fixed = TRUE, info = nm)
  }
})

test_that("each shell driver with no config exits non-zero and says it is required", {
  r <- run_sh_driver("study_area_run.sh")
  expect_gt(r$status, 0L)
  expect_match(r$out, "--config=<bundle> is required", fixed = TRUE)

  for (nm in c("recompute_parity.sh", "recompute_sweep.sh")) {
    r <- run_sh_driver(nm, "LKEL")
    expect_gt(r$status, 0L, label = nm)
    expect_match(r$out, "config is required", fixed = TRUE, info = nm)
    r <- run_sh_driver(nm, c("LKEL", "default"))
    expect_gt(r$status, 0L, label = nm)
    expect_match(r$out, "LNK_SCHEMA is required", fixed = TRUE, info = nm)
  }

  out <- suppressWarnings(system2(
    "bash", shQuote(driver_path("cypher_prep.sh")), stdout = TRUE, stderr = TRUE,
    env = c("CYPHER_PREP_STAGE=all", "CYPHER_PREP_CONFIG=")))
  expect_gt(attr(out, "status") %||% 0L, 0L)
  expect_match(paste(out, collapse = "\n"), "CYPHER_PREP_CONFIG is required", fixed = TRUE)
})

test_that("the study-area driver's refusal comes before its focal-count check", {
  r <- run_sh_driver("study_area_run.sh", "--preflight-only")
  expect_match(r$out, "--config=<bundle> is required", fixed = TRUE)
  expect_no_match(r$out, "need exactly", fixed = TRUE)
})

test_that("--cy-workspaces= takes names the driver may make and destroy", {
  ws <- function(x) {
    run_sh_driver("study_area_run.sh",
                  c("--config=bcfishpass", shQuote(paste0("--cy-workspaces=", x))))
  }
  for (bad in c("default", "job1,default", "-x", "job1,,job2", "job1,", "a b", "a;b", "a/b", "_a")) {
    r <- ws(bad)
    expect_gt(r$status, 0L, label = bad)
    expect_match(r$out, "FATAL: --cy-workspaces=", info = bad)
    # refused before the count of --focal lists, which comes before any write
    expect_no_match(r$out, "need exactly", info = bad)
  }
  # a scheduled run's names and an operator's pass, and stop at the next check
  for (ok in c("sched-20261216-w1", "job1", "job1,job2", "default2", "sched-20261216-w1,sched-20261216-w2")) {
    r <- ws(ok)
    expect_no_match(r$out, "--cy-workspaces=", fixed = TRUE, info = ok)
    expect_match(r$out, "need exactly", info = ok)
  }
})

test_that("--preflight-only refuses --refresh-primitives before anything is written", {
  drv <- readLines(driver_path("study_area_run.sh"))
  # From a copy of the scripts whose loader is a stub: a driver without this
  # refusal goes on to run the loader, which reloads the local database.
  d <- withr::local_tempdir()
  dir.create(file.path(d, "data-raw"))
  file.copy(list.files(dirname(driver_path("study_area_run.sh")), "[.]sh$", full.names = TRUE),
            file.path(d, "data-raw"))
  loaded <- file.path(d, "loaded")
  writeLines(c(sprintf("touch %s", shQuote(loaded)), "exit 1"),
             file.path(d, "data-raw", "snapshot_bcfp.sh"))
  # what the driver asks R before the refresh: the config's schema and discharge
  dir.create(file.path(d, "bin"))
  writeLines(c("#!/bin/sh", 'case "$*" in *discharge_source*) printf fwapg ;; *) printf fresh ;; esac'),
             file.path(d, "bin", "Rscript"))
  Sys.chmod(file.path(d, "bin", "Rscript"), "755")
  withr::local_path(file.path(d, "bin"))
  system2("git", c("-C", shQuote(d), "init", "-q", "-b", "main"))
  system2("git", c("-C", shQuote(d), "-c", "user.name=t", "-c", "user.email=t@t", "commit",
                   "-q", "--allow-empty", "--no-verify", "-m", "x"))
  withr::local_envvar(LNK_TEST_DRIVER_DIR = file.path(d, "data-raw"))
  r <- run_sh_driver("study_area_run.sh", c("--config=bcfishpass", "--preflight-only",
                                            "--refresh-primitives"))
  expect_false(file.exists(loaded))
  expect_identical(r$status, 1L)
  expect_match(r$out, "it takes no --refresh-primitives", fixed = TRUE)
  expect_no_match(r$out, "=== study_area_run", fixed = TRUE)
  # in a real run the refresh stays before the checks that read its tables' age
  refresh <- grep('^if \\[ "\\$REFRESH_PRIMITIVES" = "1" \\]; then$', drv)
  check <- grep("^preflight_local \\|\\|", drv)
  expect_length(refresh, 1L)
  expect_length(check, 1L)
  expect_lt(refresh, check)
})

test_that("a standalone run needs a label, and a dispatched run does not", {
  e <- new.env()
  sys.source(driver_path("run_label_check.R"), envir = e)
  expect_match(e$run_label_check(uid = "", label = ""), "needs LNK_RUN_LABEL")
  expect_match(e$run_label_check(uid = "", label = "a b"), "accepts only")
  expect_match(e$run_label_check(uid = "", label = "x'y"), "accepts only")
  expect_null(e$run_label_check(uid = "", label = "pars-check_1.0"))
  # Orchestrated: the uid says which dispatch; an empty label is allowed.
  expect_null(e$run_label_check(uid = "20261123_000000-abc", label = ""))
})

test_that("wsg_run_one.R and wsg_recompute_one.R refuse a standalone run with no label", {
  for (nm in c("wsg_run_one.R", "wsg_recompute_one.R")) {
    r <- run_r_driver(nm, c("DEAD", "bcfishpass"), env = c("LNK_RUN_UID=", "LNK_RUN_LABEL="))
    expect_gt(r$status, 0L, label = nm)
    expect_match(r$out, "needs LNK_RUN_LABEL", info = nm)
  }
})

# A failed recompute names its stage and reason on the prefixed line, so a log
# view keeping only `[wsg_recompute_one]` lines still shows why (link#527).
test_that("the recompute's failure line carries its stage and the message's first line", {
  plain <- simpleError("relation \"s.streams_access\" does not exist\nCONTEXT: x")
  out <- link:::.lnk_recompute_failure_lines("DEAD", plain)
  expect_identical(out[1], paste0("[wsg_recompute_one] DEAD FAILED (recompute): ",
                                  "relation \"s.streams_access\" does not exist"))
  expect_identical(out[2], conditionMessage(plain))
  post <- link:::.lnk_recompute_postcondition(simpleError(
    "DEAD: 2 group(s) on its lines holding no barrier rows — LFRA, SETN"))
  expect_s3_class(post, "error")
  out <- link:::.lnk_recompute_failure_lines("DEAD", post)
  expect_match(out[1], "^\\[wsg_recompute_one\\] DEAD FAILED \\(post-condition\\): DEAD: 2 group")
  empty <- link:::.lnk_recompute_failure_lines("DEAD", simpleError(""))
  expect_match(empty[1], "FAILED \\(recompute\\): \\(no message\\)$")
})

test_that("wsg_recompute_one.R writes the reason on its prefixed failure line", {
  conn <- skip_if_no_db()
  DBI::dbDisconnect(conn)
  p <- driver_path("wsg_recompute_one.R")
  # A schema that does not exist: the recompute's first table read fails.
  sc <- paste0("lnk_test_rc527_", Sys.getpid())
  out <- withr::with_dir(testthat::test_path("..", ".."), suppressWarnings(system2(
    file.path(R.home("bin"), "Rscript"), c(shQuote(p), "BULK", "default"),
    stdout = TRUE, stderr = TRUE,
    env = c(paste0("LNK_SCHEMA=", sc), "LNK_LOAD=loadall", "LNK_LOG=0",
            "LNK_RUN_UID=", "LNK_RUN_LABEL=test-527"))))
  txt <- paste(out, collapse = "\n")
  expect_identical(attr(out, "status"), 1L, info = txt)
  hit <- grep("^\\[wsg_recompute_one\\] BULK FAILED \\(recompute\\): ", out, value = TRUE)
  expect_length(hit, 1L)
  expect_match(hit, sc, fixed = TRUE)
})

test_that("the variants drivers take no default variants file and refuse a ladder row (link#480)", {
  for (nm in c("habitat_variants_build.R", "habitat_variants_score.R")) {
    r <- run_r_driver(nm, "--base=default")
    expect_gt(r$status, 0L, label = nm)
    expect_match(r$out, "--variants, --roles, --prefix and --out are required",
                 fixed = TRUE, info = nm)
  }
  d <- withr::local_tempdir()
  v <- file.path(d, "variants.csv")
  writeLines(c("variant,species_code,column,value,flag,obs_stage,step_from,equals_bundle",
               "default,,,,,,,default",
               "bt_rear_x,BT,rear_gradient_max,0.12,rearing,any,default,"), v)
  ro <- file.path(d, "roles.csv")
  writeLines(c("watershed_group_code,species_code,role", "PARS,BT,in_sample"), ro)
  for (nm in c("habitat_variants_build.R", "habitat_variants_score.R")) {
    r <- run_r_driver(nm, c("--base=default", paste0("--variants=", v),
                            paste0("--roles=", ro), "--prefix=zz480t_",
                            paste0("--out=", file.path(d, "out")), "--allow-dirty"))
    expect_gt(r$status, 0L, label = nm)
    expect_match(r$out, "per-threshold ladders were retired", fixed = TRUE,
                 info = nm)
  }
})

test_that("the variants builder starts its pool on a port nothing else holds (link#591)", {
  exprs <- parse(driver_path("habitat_variants_build.R"), keep.source = FALSE)
  hits <- list()
  walk <- function(e) {
    if (is.call(e)) {
      h <- e[[1]]
      if (is.call(h) && identical(h[[1]], as.name("::"))) h <- h[[3]]
      if (is.name(h) &&
            as.character(h) %in% c("makeCluster", "makePSOCKcluster")) {
        hits[[length(hits) + 1L]] <<- e
      }
      for (a in as.list(e)[-1]) if (!missing(a)) walk(a)
    }
  }
  for (e in exprs) walk(e)
  expect_gte(length(hits), 1L)
  for (cl in hits) {
    expect_identical(cl[["port"]], quote(.lnk_free_port()),
                     info = deparse(cl)[1])
  }
})

test_that("the width-to-MAD script refuses to run without --out (link#596)", {
  p <- driver_path("query_width_mad_equivalent.R")   # before the chdir
  # Run from an empty directory: load_all() finds no package there, so no run
  # here can reach a database or write the committed record.
  d <- withr::local_tempdir()
  withr::local_dir(d)
  run <- function(args) {
    out <- suppressWarnings(system2(
      file.path(R.home("bin"), "Rscript"), c(shQuote(p), args),
      stdout = TRUE, stderr = TRUE))
    list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
  }
  for (args in list(character(), "--out=")) {
    r <- run(args)
    expect_gt(r$status, 0L)
    expect_match(r$out, "--out=<dir> is required", fixed = TRUE)
  }
  # A named --out gets past the check and stops at load_all().
  r <- run("--out=x")
  expect_no_match(r$out, "is required", fixed = TRUE)
  expect_match(r$out, "DESCRIPTION", fixed = TRUE)
  expect_identical(list.files(d, all.files = TRUE, no.. = TRUE), character(0))
})

test_that("barriers_seed.R refuses before any database (link#480)", {
  # A group the next run models cannot also be seeded.
  r <- run_r_driver("barriers_seed.R", c("--from=default:a", "--to=default_tuned:b",
                                          "--groups=AAAA,BBBB", "--targets=BBBB",
                                          "--root=x"))
  expect_true(r$status != 0L)
  expect_match(r$out, "cannot be seeded: BBBB", fixed = TRUE)
  # Bundles at another cut token hold other barrier rows.
  r <- run_r_driver("barriers_seed.R", c("--from=default:a", "--to=bcfishpass:b",
                                          "--groups=AAAA", "--targets=BBBB",
                                          "--root=x"))
  expect_true(r$status != 0L)
  expect_match(r$out, "their barrier rows differ", fixed = TRUE)
  # Another rule for which crossings are barriers shares both tokens, and its
  # rows still differ (link#711).
  for (from in c("default", "default_tuned")) {
    for (to in c("default_xing", "default_tuned_xing")) {
      r <- run_r_driver("barriers_seed.R", c(paste0("--from=", from, ":a"),
                                              paste0("--to=", to, ":b"),
                                              "--groups=AAAA", "--targets=BBBB",
                                              "--root=x"))
      expect_true(r$status != 0L)
      expect_match(r$out, "barrier rows: parameters_barrier_rules", fixed = TRUE,
                   info = paste(from, to))
    }
  }
})

test_that("a default_xing build can seed default_tuned_xing (link#711)", {
  # barriers_seed.R connects as soon as it accepts a pair, so what it compares
  # is compared here, on its own lists of what may differ.
  sh <- paste(readLines(driver_path("barriers_seed.R")), collapse = "\n")
  own <- c("parameters_habitat_thresholds", "parameters_habitat_method")
  keys <- c("schema", "discharge_source", "discharge_fill", "gradient")
  lit <- function(x) paste0("c(", paste0('"', x, '"', collapse = ", "), ")")
  expect_match(sh, lit(own), fixed = TRUE)
  expect_match(sh, lit(keys), fixed = TRUE)
  a <- lnk_config("default_xing")
  b <- lnk_config("default_tuned_xing")
  tok <- function(x) lnk_vocabulary_resolve(x)[c("cut", "acc")]
  expect_identical(tok(a), tok(b))
  expect_identical(a$species, b$species)
  expect_identical(a$species_paused, b$species_paused)
  la <- suppressWarnings(lnk_load_overrides(a))
  lb <- suppressWarnings(lnk_load_overrides(b))
  k <- setdiff(union(names(la), names(lb)), own)
  expect_true("parameters_barrier_rules" %in% k)
  for (x in k) expect_identical(la[[x]], lb[[x]], info = x)
  pk <- setdiff(union(names(a$pipeline), names(b$pipeline)), keys)
  expect_gt(length(pk), 0L)
  for (x in pk) expect_identical(a$pipeline[[x]], b$pipeline[[x]], info = x)
})

test_that("the driver's refresh goes on past an unwritten ledger row only", {
  # The refresh block, cut from the driver by its own lines and run beside a stub
  # loader: whole, the driver would go on to a real run.
  sh <- readLines(driver_path("study_area_run.sh"))
  from <- grep('^if \\[ "\\$REFRESH_PRIMITIVES" = "1" \\]; then$', sh)
  expect_length(from, 1L)
  to <- from - 1L + grep("^fi$", sh[from:length(sh)])[1]
  run <- function(rc) {
    d <- withr::local_tempdir()
    dir.create(file.path(d, "data-raw"))
    writeLines(c('echo "conn ${SNAPSHOT_BCFP_CONN:-none} $PGHOST/$PGDATABASE"', sprintf("exit %d", rc)),
               file.path(d, "data-raw", "snapshot_bcfp.sh"))
    writeLines(c("set -euo pipefail", "phase_begin() { :; }; phase_end() { :; }; phase_skip() { :; }",
                 sprintf("REPO_ROOT=%s; LOG_DIR=%s; TS=T0; REFRESH_PRIMITIVES=1", shQuote(d), shQuote(d)),
                 sh[from:to], "echo went on"), file.path(d, "block.sh"))
    out <- suppressWarnings(system2("bash", shQuote(file.path(d, "block.sh")),
                                    stdout = TRUE, stderr = TRUE))
    list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L,
         log = readLines(file.path(d, "T0_snapshot.log")))
  }
  # into the database the run reads, whatever this host's settings name
  expect_identical(run(0L)$log, "conn caller localhost/fwapg")
  expect_match(run(0L)$out, "primitives refreshed .*\nwent on$")
  r <- run(110L)
  expect_match(r$out, "WARN: .*ledger row could not be written")
  expect_match(r$out, "went on$")
  for (rc in c(1L, 111L)) {
    r <- run(rc)
    expect_identical(r$status, 1L)
    expect_match(r$out, "FATAL: snapshot_bcfp.sh failed")
    expect_no_match(r$out, "went on")
  }
})

# A schema name goes into SQL and into a shell line, so each driver that takes
# one holds it to a bare lower-case name before it does anything with it.
test_that("each driver that takes a schema name refuses one that is not bare", {
  bad <- c("w;x", "W", "1w", "w'x", "w.x")
  env_of <- function(s) paste0("LNK_SCHEMA=", shQuote(s))
  for (s in bad) {
    for (nm in c("wsg_run_one.R", "wsg_recompute_one.R", "barriers_views_build.R")) {
      r <- run_r_driver(nm, if (nm == "barriers_views_build.R") "default" else c("DEAD", "default"),
                        env = env_of(s))
      expect_gt(r$status, 0L, label = paste(nm, s))
      expect_match(r$out, "not a bare schema name", fixed = TRUE, info = nm)
    }
    for (nm in c("recompute_parity.sh", "recompute_sweep.sh")) {
      r <- run_sh_driver(nm, c("LKEL", "default"), env = env_of(s))
      expect_gt(r$status, 0L, label = paste(nm, s))
      expect_match(r$out, "not a bare schema name", fixed = TRUE, info = nm)
    }
    r <- run_sh_driver("study_area_verify_negative.sh", shQuote(c("1", s)))
    expect_gt(r$status, 0L, label = s)
    expect_match(r$out, "not a bare schema name", fixed = TRUE, info = s)
  }
  # each side of the seed's pair; one name each, since it loads link first
  for (side in c("from", "to")) {
    a <- c(from = "default:w", to = "default:w_bulk")
    a[[side]] <- "default:w'x"
    r <- run_r_driver("barriers_seed.R", shQuote(c(
      paste0("--", names(a), "=", a), "--groups=AAAA", "--targets=BBBB",
      "--root=/nonexistent")))
    expect_gt(r$status, 0L, label = side)
    expect_match(r$out, paste0("--", side, " 'w'x' is not a bare schema name"),
                 fixed = TRUE)
  }
  # short and underscored names pass it: these stop at a later refusal
  for (s in c("w", "w_bulk")) {
    r <- run_r_driver("wsg_run_one.R", c("DEAD", "default"),
                      env = c(env_of(s), "LNK_RUN_UID=", "LNK_RUN_LABEL="))
    expect_gt(r$status, 0L)
    expect_match(r$out, "needs LNK_RUN_LABEL", fixed = TRUE)
  }
})

test_that("a host that would read as an ssh option is refused", {
  r <- run_sh_driver("pretest_history_load.sh",
                     shQuote(c("--host=-oProxyCommand=x", "--from=a", "--to=b")))
  expect_identical(r$status, 2L)
  expect_match(r$out, "bad --host", fixed = TRUE)
})
