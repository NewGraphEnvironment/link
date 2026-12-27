# Live tests name their schemas per run (link#676): two runs of the suite on one
# database break each other wherever a test makes, drops or writes to a schema
# under a fixed name. This reads the source of the tests and refuses one.
#
# What it reads: every test file, helper file and setup.R, as parsed code.
# - Live code is each test_that() block that opens a database connection,
#   itself or through a file-level function, and every file-level function such
#   a block calls, directly or through others. A fixture handed its connection
#   opens nothing and still makes the schema, so it is followed too.
# - A name is fixed when it is a string constant, or is built only from them.
#   One that takes anything from the run (a process id, test_schema_name(), an
#   argument) is not.
# - Refused in live code: a fixed name in a schema position of SQL that creates,
#   drops or writes; a fixed schema in DBI::Id() or dbWriteTable(); a string
#   under one of the prefixes scratch schemas take, wherever it is passed; and
#   a tiles builder with no `table`, whose own default schema is fixed.
# Temporary tables belong to one session and pass, as do reads of a real schema.

# Schemas live tests may write to under their own name, and why that is safe.
schema_names_shared <- c(
  # The input ledger, made only where absent and never dropped; every row a
  # test writes is keyed by a host name holding its process id.
  "provenance",
  # A session's own.
  "pg_temp")

sn_calls <- function(x) unique(all.names(x, functions = TRUE))

# Every call in an expression, outermost first.
sn_walk <- function(x, f) {
  if (is.call(x)) f(x)
  if (is.call(x) || is.pairlist(x) || is.expression(x) || is.list(x)) {
    for (i in seq_along(x)) {
      e <- tryCatch(x[[i]], error = function(e) NULL)
      # an empty argument (x[1, ]) is a missing symbol: nothing to walk
      if (!missing(e) && !is.null(e)) sn_walk(e, f)
    }
  }
}

sn_fun <- function(x) {
  h <- x[[1]]
  if (is.call(h) && as.character(h[[1]])[1] %in% c("::", ":::")) h <- h[[3]]
  if (is.symbol(h)) as.character(h) else ""
}

sn_opens <- function(x) {
  hit <- FALSE
  sn_walk(x, function(cl) {
    f <- sn_fun(cl)
    if (f %in% c("skip_if_no_db", "lnk_db_conn", "local_fwapg", "lnk_fwapg_conn",
                 "local_fwapg_current") ||
        (f == "dbConnect" && any(grepl("RPostgres", deparse(cl), fixed = TRUE)))) {
      hit <<- TRUE
    }
  })
  hit
}

# The units of some parsed files: test_that() blocks and file-level functions.
sn_units <- function(files) {
  out <- list()
  for (f in names(files)) {
    p <- parse(text = files[[f]], keep.source = TRUE)
    ref <- attr(p, "srcref")
    for (i in seq_along(p)) {
      e <- p[[i]]
      fn <- is.call(e) && as.character(e[[1]])[1] %in% c("<-", "=") &&
        is.symbol(e[[2]]) && is.call(e[[3]]) && identical(e[[3]][[1]], quote(`function`))
      out[[length(out) + 1L]] <- list(
        file = f, line = as.integer(ref[[i]])[1], expr = e,
        text = as.character(ref[[i]]),
        name = if (fn) as.character(e[[2]]) else NA_character_)
    }
  }
  out
}

sn_live <- function(units) {
  nm <- vapply(units, function(u) u$name, "")
  calls <- lapply(units, function(u) sn_calls(u$expr))
  # a helper is seen from every file; a test file's function only from its own
  sees <- function(i, j) {
    !is.na(nm[j]) && nm[j] %in% calls[[i]] && i != j &&
      (units[[i]]$file == units[[j]]$file ||
         grepl("^(helper|setup)", units[[j]]$file))
  }
  n <- length(units)
  edge <- lapply(seq_len(n), function(i) which(vapply(seq_len(n), function(j) sees(i, j), NA)))
  live <- vapply(units, function(u) sn_opens(u$expr), NA)
  repeat {   # a caller of what opens
    now <- live | vapply(edge, function(j) any(live[j]), NA)
    if (identical(now, live)) break
    live <- now
  }
  repeat {   # and what live code calls
    now <- live
    now[unlist(edge[live])] <- TRUE
    if (identical(now, live)) break
    live <- now
  }
  live
}

# Names assigned from string constants alone, to a fixed point.
sn_fixed_names <- function(expr) {
  fixed <- character()
  build <- c("c", "paste0", "paste", "sprintf", "as.list", "unname", "list",
             "tolower", "setNames", "(", "$", "[[", "[", "rep")
  is_fixed <- function(x) {
    # a session's own table, or a shared one listed above, collides with nobody
    if (is.character(x)) {
      return(!any(sub("[.].*", "", x) %in% schema_names_shared))
    }
    if (is.numeric(x) || is.logical(x)) return(TRUE)
    if (is.symbol(x)) return(as.character(x) %in% fixed)
    if (!is.call(x) || !sn_fun(x) %in% build) return(FALSE)
    if (sn_fun(x) %in% c("$", "[[", "[")) return(is_fixed(x[[2]]))
    all(vapply(as.list(x)[-1], is_fixed, NA))
  }
  repeat {
    before <- length(fixed)
    varies <- character()
    sn_walk(expr, function(cl) {
      f <- sn_fun(cl)
      if (f %in% c("<-", "=") && length(cl) == 3L && is.symbol(cl[[2]])) {
        v <- as.character(cl[[2]])
        if (is_fixed(cl[[3]]) && !is.numeric(cl[[3]]) && !is.logical(cl[[3]])) {
          fixed <<- union(fixed, v)
        } else {
          varies <<- union(varies, v)
        }
      }
      if (f == "for" && is_fixed(cl[[3]]) && !is.numeric(cl[[3]])) {
        fixed <<- union(fixed, as.character(cl[[2]]))
      }
    })
    if (length(fixed) == before) break
  }
  list(names = fixed, is = is_fixed)
}

# SQL that makes, drops or writes to what is named next.
sn_verb <- paste0(
  "(?:(?:CREATE|DROP|ALTER) SCHEMA(?: IF (?:NOT )?EXISTS)?|",
  "CREATE (?:UNLOGGED )?TABLE(?: IF NOT EXISTS)?|",
  "CREATE (?:OR REPLACE )?(?:MATERIALIZED )?VIEW|CREATE SEQUENCE|",
  "(?:DROP|ALTER) (?:TABLE|VIEW|MATERIALIZED VIEW|SEQUENCE)(?: IF EXISTS)?|",
  "INSERT INTO|DELETE FROM|TRUNCATE(?: TABLE)?|UPDATE|",
  "COMMENT ON (?:SCHEMA|TABLE))\\s+\"?")

sn_squash <- function(x) gsub("\\s+", " ", x)

# The schema named in a write in one SQL string; "" for a placeholder.
sn_written <- function(s) {
  s <- sn_squash(s)
  m <- regmatches(s, gregexpr(paste0(sn_verb, "(?!IF )[A-Za-z_][A-Za-z0-9_]*(\\.)?"), s,
                              perl = TRUE))[[1]]
  if (length(m) == 0L) return(character())
  schema_ddl <- grepl("SCHEMA", m)
  qualified <- endsWith(m, ".")
  sub("\\.$", "", sub(paste0("^", sn_verb), "", m[schema_ddl | qualified], perl = TRUE))
}

# Which sprintf() arguments fill a schema position of a write.
sn_slots <- function(s) {
  s <- sn_squash(gsub("%%", "", s, fixed = TRUE))
  g <- gregexpr("%([0-9]+\\$)?[-+ 0-9.]*[a-zA-Z]", s, perl = TRUE)[[1]]
  if (g[1] == -1L) return(integer())
  ph <- regmatches(s, list(g))[[1]]
  at <- ifelse(grepl("^%[0-9]+\\$", ph),
               suppressWarnings(as.integer(sub("^%([0-9]+)\\$.*", "\\1", ph))),
               cumsum(!grepl("^%[0-9]+\\$", ph)))
  before <- vapply(g, function(i) {
    grepl(paste0(sn_verb, "$"), substr(s, 1L, i - 1L), perl = TRUE)
  }, NA)
  unique(at[before])
}

sn_prefix <- "^(zz_|lnk_test_|working(_|[.]|$))[A-Za-z0-9_]*([.][A-Za-z0-9_]+)?$"

sn_refuse <- function(files) {
  units <- sn_units(files)
  units <- units[sn_live(units)]
  out <- character()
  for (u in units) {
    fx <- sn_fixed_names(u$expr)
    temp <- unlist(regmatches(u$text, gregexpr(
      "(?<=TEMP TABLE )[A-Za-z_][A-Za-z0-9_]*", u$text, perl = TRUE)))
    say <- function(what, find) {
      i <- grep(find, u$text, fixed = TRUE)
      out <<- c(out, sprintf("%s:%d: %s; name it with local_test_schema()",
                             u$file, u$line + (if (length(i)) i[1] - 1L else 0L), what))
    }
    own <- schema_names_shared
    per_run <- function(cl) any(c("Sys.getpid", "test_schema_name") %in% sn_calls(cl))
    skip <- character()   # constants inside a name built for the run
    sn_walk(u$expr, function(cl) {
      if (sn_fun(cl) %in% c("paste0", "paste", "sprintf") && per_run(cl)) {
        skip <<- c(skip, Filter(is.character, as.list(cl)))
      }
    })
    sn_walk(u$expr, function(cl) {
      f <- sn_fun(cl)
      a <- as.list(cl)[-1]
      for (s in Filter(is.character, a)) {
        for (w in setdiff(sn_written(s), own)) {
          say(sprintf("SQL writes to the fixed schema '%s'", w), w)
        }
        if (length(s) == 1L && grepl(sn_prefix, s) &&
            !s %in% unlist(skip) && !s %in% temp) {
          say(sprintf("the fixed name '%s'", s), s)
        }
      }
      if (f == "sprintf" && length(a) > 1L && is.character(a[[1]])) {
        for (k in sn_slots(a[[1]])) {
          v <- if (k + 1L <= length(a)) a[[k + 1L]]
          if (is.symbol(v) && as.character(v) %in% fx$names) {
            say(sprintf("SQL writes to a schema named by '%s', a fixed string",
                        as.character(v)), as.character(v))
          }
          if (is.character(v) && !sub("[.].*", "", v) %in% own) {
            say(sprintf("SQL writes to the fixed schema '%s'", v), v)
          }
        }
      }
      if (f == "Id" && !is.null(a[["schema"]]) && "dbWriteTable" %in% sn_calls(u$expr)) {
        v <- a[["schema"]]
        if (is.symbol(v) && as.character(v) %in% fx$names) {
          say(sprintf("a table under '%s', a fixed string", as.character(v)),
              as.character(v))
        }
      }
      if (f == "on.exit" && !isTRUE(a[["add"]]) &&
          "local_test_schema" %in% sn_calls(u$expr)) {
        say("on.exit() without `add = TRUE` replaces the schema's drop", "on.exit(")
      }
      if (f %in% c("lnk_tiles_build", "lnk_tiles_diff_build") &&
          !"table" %in% names(a)) {
        say(sprintf("%s() with no `table` works in its own fixed schema", f), f)
      }
    })
  }
  unique(out)
}

sn_read <- function(dir = testthat::test_path(".")) {
  f <- list.files(dir, "^(test-|helper|setup).*[.]R$")
  stats::setNames(lapply(file.path(dir, f), readLines, warn = FALSE), f)
}

test_that("no live test makes, drops or writes to a schema under a fixed name (#676)", {
  files <- sn_read()
  expect_gt(length(files), 50L)
  # the live code is found at all: a parse that saw none would pass
  units <- sn_units(files)
  live <- units[sn_live(units)]
  expect_gt(length(live), 100L)
  expect_true(all(c("local_band_fixture", "local_validate_fixture",
                    "local_export_fixture", "skip_if_no_db") %in%
                    vapply(live, function(u) u$name, "")))
  expect_identical(sn_refuse(files), character())
})

test_that("the check refuses each way a fixed name reaches the database (#676)", {
  block <- function(...) {
    list("test-x.R" = c("test_that('x', {", "  conn <- skip_if_no_db()", ..., "})"))
  }
  refused <- function(files, pattern) {
    r <- sn_refuse(files)
    expect_gt(length(r), 0L)
    expect_match(paste(r, collapse = "\n"), pattern)
    expect_match(r, "local_test_schema()", fixed = TRUE)
  }
  refused(block("  DBI::dbExecute(conn, 'CREATE SCHEMA IF NOT EXISTS probe')"),
          "test-x.R:3: .*'probe'")
  refused(block("  DBI::dbExecute(conn, 'DROP SCHEMA probe CASCADE')"), "'probe'")
  refused(block("  DBI::dbExecute(conn, 'INSERT INTO", "    probe.t VALUES (1)')"), "'probe'")
  refused(block("  DBI::dbExecute(conn, 'CREATE TABLE fresh.t (x int)')"), "'fresh'")
  # through a variable, a vector and a loop, and a name built from constants
  refused(block("  s <- 'probe'", "  DBI::dbExecute(conn, sprintf('CREATE SCHEMA %s', s))"),
          "named by 's'")
  refused(block("  ss <- c(a = 'one', b = 'two')",
                "  for (k in ss) DBI::dbExecute(conn, sprintf('CREATE SCHEMA %s', k))"),
          "named by 'k'")
  refused(block("  s <- 'probe'", "  b <- paste0(s, '_b')",
                "  DBI::dbExecute(conn, sprintf('CREATE TABLE %2$s.t AS SELECT %1$d', 1L, b))"),
          "named by 'b'")
  refused(block("  s <- 'probe'",
                "  DBI::dbWriteTable(conn, DBI::Id(schema = s, table = 't'), d)"),
          "under 's'")
  # an output table handed to a package function
  refused(block("  lnk_load(conn, csv = f, to = 'working.t')"), "'working.t'")
  refused(block("  lnk_load(conn, csv = f, to = 'zz_probe.t')"), "'zz_probe.t'")
  refused(block("  lnk_tiles_build(conn, cat, 'cfg', root)"), "no `table`")
  # a schema named for the run whose drop is thrown away
  refused(block("  s <- local_test_schema(conn, 'probe')", "  on.exit(unlink(f))"),
          "on.exit\\(\\) without")
  # a fixture handed its connection, in the test's file and in a helper
  fixture <- c("local_probe <- function(conn) {", "  s <- 'probe'",
               "  DBI::dbExecute(conn, sprintf('CREATE SCHEMA %s', s))", "}")
  refused(list("test-x.R" = c(fixture, block("  local_probe(conn)")[[1]])),
          "test-x.R:2: ")
  refused(c(list("helper-x.R" = fixture), block("  local_probe(conn)")), "helper-x.R:2: ")
  # opened through a file-level helper
  refused(list("test-x.R" = c(
    "probe_conn <- function() lnk_db_conn(dbname = 'fwapg')",
    "test_that('x', {", "  conn <- probe_conn()",
    "  DBI::dbExecute(conn, 'CREATE SCHEMA probe')", "})")), "'probe'")
})

test_that("the check lets through what cannot collide (#676)", {
  passes <- function(...) {
    expect_identical(sn_refuse(list("test-x.R" = c(
      "test_that('x', {", "  conn <- skip_if_no_db()", ..., "})"))), character())
  }
  passes("  s <- local_test_schema(conn, 'probe')",
         "  DBI::dbExecute(conn, sprintf('CREATE TABLE %s.t (x int)', s))")
  passes("  s <- paste0('zz_probe_', Sys.getpid())", "  b <- paste0(s, '_b')",
         "  DBI::dbExecute(conn, sprintf('DROP SCHEMA IF EXISTS %s CASCADE', b))",
         "  DBI::dbExecute(conn, sprintf('CREATE SCHEMA %s', b))")
  # a read of a real schema, and a fixed value that is not a schema
  passes("  DBI::dbGetQuery(conn, 'SELECT * FROM fresh_default.streams')",
         "  lnk_rollup_wsg(conn, aoi = 'ADMS', schema = 'fresh_default')")
  passes("  s <- local_test_schema(conn, 'probe')", "  w <- 'ADMS'",
         "  DBI::dbExecute(conn, sprintf(\"INSERT INTO %s.t VALUES ('%s')\", s, w))")
  passes("  DBI::dbExecute(conn, 'CREATE TEMP TABLE zz_probe AS SELECT 1')",
         "  f(conn, 'zz_probe')", "  DBI::dbExecute(conn, 'DROP TABLE zz_probe')")
  passes("  s <- local_test_schema(conn, 'probe')", "  on.exit(unlink(f), add = TRUE)")
  passes("  tbl <- 'pg_temp.lnk_test_net'",
         "  DBI::dbExecute(conn, sprintf('CREATE TABLE %s (x int)', tbl))")
  passes("  DBI::dbExecute(conn, 'DELETE FROM provenance.source_artifact WHERE host = $1')")
  # a stubbed connection reaches no database
  expect_identical(sn_refuse(list("test-x.R" = c(
    "test_that('x', {", "  conn <- fake_conn()",
    "  f(conn, 'CREATE SCHEMA working_adms', schema = 'working_adms')", "})"))),
    character())
})

test_that("a schema named for the run is new each time, and gone after its test", {
  a <- test_schema_name("probe")
  expect_match(a, sprintf("^zz_lnk_t_probe_%d_[0-9a-f]+$", Sys.getpid()))
  expect_false(identical(a, test_schema_name("probe")))
  expect_lte(nchar(test_schema_name(strrep("x", 30L))), 63L)
  expect_error(test_schema_name("Bad-tag"))
  expect_match(a, formals(lnk_working_schemas)$pattern)

  conn <- skip_if_no_db()
  there <- function(s) {
    nrow(DBI::dbGetQuery(conn, "SELECT 1 FROM pg_namespace WHERE nspname = $1",
                         params = list(s))) == 1L
  }
  s <- NULL
  local({
    s <<- local_test_schema(conn, "probe")
    expect_true(there(s))
  })
  expect_false(there(s))
})
