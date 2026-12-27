# Live tests name their schemas per run (link#676): two runs of the suite on one
# database break each other wherever a test makes, drops or writes to a schema
# under a fixed name. This reads the source of the tests and refuses one.
#
# What it reads: every test file, helper file and setup.R, as parsed code.
# - Live code is each test_that() block that opens a database connection,
#   itself or through a file-level function, and every file-level function such
#   a block calls, directly or through others. A fixture handed its connection
#   opens nothing and still makes the schema, so it is followed too.
# - A value is fixed when it is a string constant or is built only from them,
#   through a variable, a file-level constant or an argument's default. One that
#   takes anything from the run (a process id, test_schema_name(), an argument)
#   is not.
# - Refused in live code, where the schema is fixed: SQL that creates, drops or
#   writes, whether the name stands in it or is filled in; DBI::Id() and the DBI
#   writers; `cfg$pipeline$schema <-`; an output table handed over by name (`to`,
#   `table_to`, `table`), and the functions that make the schema they are given;
#   a table named for the run in a fixed schema; any string under a prefix that
#   scratch schemas take; a tiles builder with no `table`, whose own default
#   schema is fixed.
# - Refused too: an on.exit() without `add = TRUE`, which replaces the drop that
#   local_test_schema() deferred, in the test or in a fixture it calls.
# Temporary tables belong to one session and pass, as do reads of a real schema.
# Not seen: a fixed name outside those prefixes that only a package function not
# listed here writes to.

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

# Whether a value is the same in every run, given the names known to be. Names
# are assigned to a fixed point; `base` holds the file-level constants in sight.
sn_fixed_names <- function(expr, base = character()) {
  fixed <- base
  build <- c("c", "paste0", "paste", "sprintf", "as.list", "unname", "list",
             "tolower", "toupper", "setNames", "SQL", "(", "$", "[[", "[", "rep")
  text <- function(x) !is.numeric(x) && !is.logical(x)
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
    sn_walk(expr, function(cl) {
      f <- sn_fun(cl)
      if (f %in% c("<-", "=") && length(cl) == 3L && is.symbol(cl[[2]]) &&
            text(cl[[3]]) && is_fixed(cl[[3]])) {
        fixed <<- union(fixed, as.character(cl[[2]]))
      }
      if (f == "for" && text(cl[[3]]) && is_fixed(cl[[3]])) {
        fixed <<- union(fixed, as.character(cl[[2]]))
      }
      if (f == "function") {
        for (k in names(cl[[2]])) {
          # an argument with no default is an empty symbol
          if (is.character(cl[[2]][[k]]) && is_fixed(cl[[2]][[k]])) {
            fixed <<- union(fixed, k)
          }
        }
      }
    })
    if (length(fixed) == before) break
  }
  list(names = fixed, is = function(x) !is.null(x) && text(x) && is_fixed(x))
}

# The start of a built name that is the same in every run: the text up to the
# first piece that varies, a fixed variable standing as "fixed".
sn_lead <- function(cl, is_fixed) {
  a <- as.list(cl)[-1]
  piece <- function(x) if (is.character(x)) x[1] else if (is_fixed(x)) "fixed"
  if (sn_fun(cl) == "sprintf") {
    if (!is.character(a[[1]])) return("")
    part <- strsplit(a[[1]][1], "%([0-9]+\\$)?[-+ 0-9.]*[a-zA-Z]", perl = TRUE)[[1]]
    out <- if (length(part)) part[1] else ""
    for (k in seq_along(part)[-1]) {
      v <- if (k <= length(a)) piece(a[[k]])
      if (is.null(v)) return(out)
      out <- paste0(out, v, part[k])
    }
    return(out)
  }
  out <- ""
  for (x in a) {
    v <- piece(x)
    if (is.null(v)) return(out)
    out <- paste0(out, v)
  }
  out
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

# Functions that make the schema named in their second argument.
sn_makers <- c("lnk_pipeline_setup", ".lnk_log_create_tables")
sn_writers <- c("dbWriteTable", "dbCreateTable", "dbAppendTable", "dbRemoveTable")

sn_refuse <- function(files) {
  all_units <- sn_units(files)
  # file-level constants, seen from their own file, or from every file if a
  # helper holds them
  const <- lapply(all_units, function(u) {
    e <- u$expr
    if (is.call(e) && sn_fun(e) %in% c("<-", "=") && is.symbol(e[[2]]) &&
          sn_fixed_names(NULL)$is(e[[3]])) as.character(e[[2]])
  })
  in_sight <- function(file) {
    keep <- vapply(all_units, function(u) {
      u$file == file || grepl("^(helper|setup)", u$file)
    }, NA)
    setdiff(unlist(const[keep]), "schema_names_shared")
  }
  units <- all_units[sn_live(all_units)]
  out <- character()
  for (u in units) {
    fx <- sn_fixed_names(u$expr, in_sight(u$file))
    temp <- unlist(regmatches(u$text, gregexpr(
      "(?<=TEMP TABLE )[A-Za-z_][A-Za-z0-9_]*", u$text, perl = TRUE)))
    say <- function(what, find) {
      i <- if (is.symbol(find)) {
        grep(sprintf("(^|[^A-Za-z0-9_.])\\Q%s\\E([^A-Za-z0-9_.]|$)",
                     as.character(find)), u$text,
             perl = TRUE)
      } else {
        grep(find, u$text, fixed = TRUE)
      }
      out <<- c(out, sprintf("%s:%d: %s; name it with local_test_schema()",
                             u$file, u$line + (if (length(i)) i[1] - 1L else 0L), what))
    }
    show <- function(v) paste(deparse(v), collapse = " ")
    judge <- function(v, what) {
      if (fx$is(v) && !show(v) %in% temp && !(is.character(v) && v[1] %in% temp)) {
        say(sprintf("%s `%s`, the same in every run", what, show(v)),
            if (is.character(v)) v[1] else if (is.symbol(v)) v else show(v))
      }
    }
    per_run <- function(cl) any(c("Sys.getpid", "test_schema_name") %in% sn_calls(cl))
    named <- function(a, k) if (k %in% names(a)) a[[k]]
    skip <- character()   # the constant part of a name built for the run
    sn_walk(u$expr, function(cl) {
      f <- sn_fun(cl)
      a <- as.list(cl)[-1]
      if (f %in% c("paste0", "paste", "sprintf") && per_run(cl)) {
        lead <- sn_lead(cl, fx$is)
        if (grepl("^[A-Za-z_][A-Za-z0-9_]*[.]", lead) &&
              !sub("[.].*", "", lead) %in% schema_names_shared) {
          say(sprintf("a table for the run in the fixed schema of '%s'", lead),
              if (is.character(a[[1]])) a[[1]][1] else show(cl))
        }
        skip <<- c(skip, if (f == "sprintf") a[[1]] else Filter(is.character, a))
      }
    })
    sn_walk(u$expr, function(cl) {
      f <- sn_fun(cl)
      a <- as.list(cl)[-1]
      for (i in which(vapply(a, function(x) is.character(x) && !anyNA(x), NA))) {
        s <- a[[i]]
        for (w in setdiff(unlist(lapply(s, sn_written)), schema_names_shared)) {
          say(sprintf("SQL writes to the fixed schema '%s'", w), w)
        }
        for (x in setdiff(s[grepl(sn_prefix, s)], c(unlist(skip), temp))) {
          say(sprintf("the fixed name '%s'", x), x)
        }
        # filled in: by sprintf() or a wrapper round it, or pasted on
        if (length(s) == 1L) {
          # a wrapper may take its SQL in several strings: those are not names
          fill <- Filter(function(x) {
            !is.character(x) || all(grepl("^[A-Za-z_][A-Za-z0-9_]*([.][A-Za-z0-9_]+)?$", x))
          }, a[-seq_len(i)])
          pasted <- grepl(paste0(sn_verb, "$"), paste0(sn_squash(s), " "), perl = TRUE)
          for (k in c(sn_slots(s), if (pasted) 1L)) {
            if (k <= length(fill)) judge(fill[[k]], "SQL writes to")
          }
        }
      }
      if (f == "Id" && any(sn_writers %in% sn_calls(u$expr))) {
        judge(named(a, "schema"), "a table under")
      }
      if (f %in% sn_writers && length(a) > 1L) {
        v <- a[[2]]
        if (is.character(v) || (is.call(v) && sn_fun(v) %in% c("c", "SQL", "paste0"))) {
          if (!isTRUE(named(a, "temporary"))) judge(v, "a table")
        }
      }
      if (f == "<-" && is.call(cl[[2]]) && sn_fun(cl[[2]]) == "$" &&
            identical(cl[[2]][[3]], quote(schema))) {
        judge(cl[[3]], "a config's schema")
      }
      for (k in intersect(c("to", "table_to", "table"), names(a))) {
        v <- a[[k]]
        if (is.call(v) || (is.character(v) && grepl(".", v[1], fixed = TRUE))) {
          judge(v, sprintf("`%s =`", k))
        }
      }
      if (f %in% sn_makers && length(a) > 1L) {
        v <- named(a, "schema")
        judge(if (is.null(v)) a[[2]] else v, sprintf("%s() makes", f))
      }
      if (f == "on.exit" && !isTRUE(named(a, "add"))) {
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
          "3: SQL writes to `s`")
  refused(block("  ss <- c(a = 'one', b = 'two')",
                "  for (k in ss) DBI::dbExecute(conn, sprintf('CREATE SCHEMA %s', k))"),
          "writes to `k`")
  refused(block("  s <- 'probe'", "  b <- paste0(s, '_b')",
                "  DBI::dbExecute(conn, sprintf('CREATE TABLE %2$s.t AS SELECT %1$d', 1L, b))"),
          "writes to `b`")
  refused(block("  s <- 'probe'",
                "  DBI::dbWriteTable(conn, DBI::Id(schema = s, table = 't'), d)"),
          "under `s`")
  # an output table handed to a package function
  refused(block("  lnk_load(conn, csv = f, to = 'working.t')"), "'working.t'")
  refused(block("  lnk_load(conn, csv = f, to = 'zz_probe.t')"), "'zz_probe.t'")
  refused(block("  lnk_tiles_build(conn, cat, 'cfg', root)"), "no `table`")
  # an expression, a wrapper round sprintf(), and a name pasted on
  refused(block("  s <- list(full = 'probe')",
                "  DBI::dbExecute(conn, sprintf('DROP SCHEMA %s', s$full))"), "writes to `s\\$full`")
  refused(block("  s <- 'probe'",
                "  DBI::dbExecute(conn, sprintf('DROP TABLE %s', paste0(s, '.t')))"),
          "writes to `paste0")
  refused(block("  s <- 'probe'", "  q('CREATE SCHEMA %s', s)"), "writes to `s`")
  refused(block("  t <- 'probe.t'", "  DBI::dbExecute(conn, paste('DROP TABLE', t))"),
          "writes to `t`")
  refused(block("  s <- 'probe'", "  q('INSERT INTO %s.t (a, b)', 'VALUES (1, 2)', s)"),
          "writes to `s`")
  # a constant held by the file, by a helper, or as an argument's default
  use <- "  DBI::dbExecute(conn, sprintf('CREATE SCHEMA %s', PROBE))"
  refused(list("test-x.R" = c("PROBE <- 'probe'", block(use)[[1]])), "writes to `PROBE`")
  refused(c(list("helper-x.R" = "PROBE <- 'probe'"), block(use)), "writes to `PROBE`")
  refused(list("test-x.R" = c("local_probe <- function(conn, s = 'probe') {",
                              "  DBI::dbExecute(conn, sprintf('CREATE SCHEMA %s', s))", "}",
                              block("  local_probe(conn)")[[1]])), "writes to `s`")
  # the DBI writers, a config's schema, and the functions that make a schema
  refused(block("  DBI::dbWriteTable(conn, DBI::Id(schema = 'probe', table = 't'), d)"), "'?probe")
  refused(block("  DBI::dbWriteTable(conn, c('probe', 't'), d)"), "a table `c")
  refused(block("  DBI::dbWriteTable(conn, 't', d)"), "a table `\"t\"`")
  refused(block("  cfg$pipeline$schema <- 'fresh_probe'", "  lnk_persist_init(conn, cfg)"),
          "a config's schema")
  refused(block("  .lnk_log_create_tables(conn, 'probe')"), "makes `\"probe\"`")
  refused(block("  lnk_aggregate(conn, x, s, to = 'fresh.t')"), "`to =` `\"fresh.t\"`")
  # a table for the run in a fixed schema: another run drops the schema under it
  refused(block("  t <- sprintf('probe.t_%d', Sys.getpid())"), "fixed schema of 'probe.t_'")
  refused(block("  s <- 'probe'", "  t <- paste0(s, '.t_', Sys.getpid())"), "for the run in the fixed")
  refused(block("  s <- 'probe'", "  t <- sprintf('%s.t_%d', s, Sys.getpid())"),
          "for the run in the fixed")
  # a schema named for the run whose drop is thrown away
  refused(block("  s <- local_test_schema(conn, 'probe')", "  on.exit(unlink(f))"),
          "on.exit\\(\\) without")
  refused(c(list("helper-x.R" = c("local_probe <- function(conn, env = parent.frame()) {",
                                  "  local_test_schema(conn, 'probe', env)", "}")),
            block("  s <- local_probe(conn)", "  on.exit(unlink(f))")), "test-x.R:4: on.exit")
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
  passes("  tbl <- sprintf('provenance.t_%d', Sys.getpid())")
  passes("  s <- test_schema_name('probe')", "  cfg$pipeline$schema <- s",
         "  lnk_tiles_build(conn, cat, 'cfg', root, table = paste0(s, '.t'))")
  passes("  DBI::dbWriteTable(conn, 't', d, temporary = TRUE)")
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
