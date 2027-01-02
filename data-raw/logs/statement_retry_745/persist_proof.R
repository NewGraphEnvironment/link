# persist_proof.R: a real statement timeout part way through the persist step,
# and nothing half-written left once the second try has run (link#745).
#
# From the checkout, on a quiet local database, after driver_proof.sh has made
# the scratch schema:
#   Rscript data-raw/logs/statement_retry_745/persist_proof.R
#
# 1. builds EUCH cleanly and takes a digest of its rows in every persisted table;
# 2. marks EUCH in each of them (one value changed, one stray row where the key
#    allows), and checks that every digest moved;
# 3. holds one streams_habitat_<sp> in SHARE mode from a second session, which
#    lnk_persist_init() passes and lnk_persist_write()'s DELETE waits on, and
#    runs wsg_run_bucket.sh on EUCH: the first try is cancelled at the bound;
# 4. then reads the half-written state, and only then lets the lock go;
# 5. after the second try, compares every digest with the clean one.
# Stops at the first thing that is not so.
suppressPackageStartupMessages(library(DBI))
schema <- "fresh_745"
wsg <- "EUCH"
here <- "data-raw/logs/statement_retry_745"
stamp <- format(Sys.time(), "%Y%m%d_%H%M%S", tz = "UTC")
say <- function(...) cat(format(Sys.time(), "%H:%M:%SZ", tz = "UTC"), " ", sprintf(...), "\n", sep = "")
must <- function(ok, what) {
  say("%s: %s", if (isTRUE(ok)) "ok  " else "FAIL", what)
  if (!isTRUE(ok)) quit(status = 1)
}
db <- function() {
  dbConnect(RPostgres::Postgres(), dbname = "fwapg", host = "localhost", port = 5432L,
            user = "postgres", password = "postgres")
}
conn <- db()
# Refused beside another build, known by its process name or by a statement or
# transaction it has open, as driver_proof.sh is: wsg_run_one.R drops
# and makes again working_<wsg>, a name every session on the database shares.
# A Claude session's own command line holds its launch prompt, which can name
# these scripts: not a build.
ps <- grep("^claude ", system2("ps", c("-axo", "command="), stdout = TRUE), invert = TRUE, value = TRUE)
busy <- grep("study_area_run|wsg_run_(one|bucket)|wsg_recompute_one|schema_consolidate|habitat_variants_build", ps, value = TRUE)
must(length(ps) > 0L && length(busy) == 0L, "no other build is running here")
at_work <- dbGetQuery(conn, "SELECT count(*)::int AS n FROM pg_stat_activity WHERE datname = 'fwapg'
  AND state <> 'idle' AND pid <> pg_backend_pid() AND backend_type = 'client backend'")$n
must(at_work == 0L, "no other session is at work on the database")
env <- function(uid) {
  c(LNK_SCHEMA = schema, LNK_LOAD = "loadall", LNK_GUARD_DOWNSTREAM = "warn", LNK_HABITAT_GATE = "0",
    LNK_RUN_UID = uid, LNK_RUN_LABEL = "745-proof", LNK_KEEP_WORKING = "0",
    PGOPTIONS = "-c statement_timeout=2min", LNK_STATEMENT_TIMEOUT_MIN = "2", LNK_STALL_AFTER_MIN = "1")
}
run <- function(cmd, args, uid, log, wait = TRUE) {
  do.call(Sys.setenv, as.list(env(uid)))
  on.exit(Sys.unsetenv(names(env(uid))))
  system2(cmd, args, stdout = log, stderr = log, wait = wait)
}

# Every base table of the schema with a group column, the run logs aside.
tables <- dbGetQuery(conn, sprintf("
  SELECT c.table_name FROM information_schema.columns c
    JOIN information_schema.tables t USING (table_schema, table_name)
   WHERE c.table_schema = '%s' AND c.column_name = 'watershed_group_code'
     AND t.table_type = 'BASE TABLE' AND c.table_name !~ '^log'
   ORDER BY 1", schema))$table_name
digest <- function() {
  vapply(tables, function(t) {
    d <- dbGetQuery(conn, sprintf(
      "SELECT count(*) || ':' || coalesce(md5(string_agg(h, '' ORDER BY h)), '') AS d
         FROM (SELECT md5(x::text) AS h FROM %s.%s x WHERE watershed_group_code = '%s') q", schema, t, wsg))$d
    d
  }, character(1))
}
others <- function() {
  vapply(tables, function(t) dbGetQuery(conn, sprintf(
    "SELECT count(*) || ':' || coalesce(md5(string_agg(h, '' ORDER BY h)), '') AS d
       FROM (SELECT md5(x::text) AS h FROM %s.%s x WHERE watershed_group_code <> '%s') q", schema, t, wsg))$d,
    character(1))
}

# --- 1. clean build
uid0 <- paste0(stamp, "-745clean")
say("clean build of %s (run_uid %s)", wsg, uid0)
rc <- run("Rscript", c("data-raw/wsg_run_one.R", wsg, "default"), uid0, file.path(here, "persist_clean.log"))
must(rc == 0L, "the clean build exits 0")
clean <- digest()
full <- names(clean)[!startsWith(clean, "0:")]
say("tables with %s rows: %s", wsg, paste(full, collapse = ", "))
say("tables with none: %s", paste(setdiff(tables, full), collapse = ", "))
must(length(full) >= 7L, "the group has rows in at least seven tables")
rest <- others()

# --- 2. mark every one of them
for (t in full) {
  cols <- dbGetQuery(conn, sprintf("
    SELECT a.attname AS col, format_type(a.atttypid, NULL) AS type,
           coalesce(a.attnum = ANY (i.indkey), false) AS key, a.attgenerated <> '' AS gen
      FROM pg_attribute a LEFT JOIN pg_index i ON i.indrelid = a.attrelid AND i.indisprimary
     WHERE a.attrelid = '%s.%s'::regclass AND a.attnum > 0 AND NOT a.attisdropped
     ORDER BY a.attnum", schema, t))
  free <- cols[!cols$key & !cols$gen & cols$col != "watershed_group_code", ]
  how <- c(boolean = "NOT coalesce(%s, false)", "double precision" = "coalesce(%s, 0) + 1",
           integer = "coalesce(%s, 0) + 1", text = "coalesce(%s, '') || '~'")
  free <- free[free$type %in% names(how), ]
  n <- 0L
  if (nrow(free)) {
    n <- dbExecute(conn, sprintf(
      "UPDATE %1$s.%2$s SET %3$s = %4$s WHERE ctid = (SELECT ctid FROM %1$s.%2$s WHERE watershed_group_code = '%5$s' LIMIT 1)",
      schema, t, free$col[1], sprintf(how[[free$type[1]]], free$col[1]), wsg))
  }
  num <- cols$col[cols$type %in% c("integer", "bigint", "double precision") & !cols$gen & (cols$key | !any(cols$key))]
  stray <- 0L
  if (length(num)) {
    stray <- tryCatch(dbExecute(conn, sprintf(
      "INSERT INTO %1$s.%2$s SELECT (jsonb_populate_record(x, '{\"%3$s\": 999999999}')).*
         FROM %1$s.%2$s x WHERE watershed_group_code = '%4$s' LIMIT 1", schema, t, num[1], wsg)),
      error = function(e) { say("  no stray row in %s: %s", t, gsub("\\s+", " ", conditionMessage(e))); 0L })
  }
  say("  marked %s: %s row(s) changed (%s), %s stray", t, n, if (nrow(free)) free$col[1] else "none", stray)
}
marked <- digest()
must(all(marked[full] != clean[full]), "every one of their digests moved")
must(identical(others(), rest), "no other group's rows did")

# --- 3. a real timeout in the persist step
hab <- grep("^streams_habitat_", full, value = TRUE)
locked <- hab[length(hab)]
uid1 <- paste0(stamp, "-745proof")
log <- file.path(here, "persist_retry.log")
holder <- db()
dbBegin(holder)
dbExecute(holder, sprintf("LOCK TABLE %s.%s IN SHARE MODE", schema, locked))
say("holding %s in SHARE mode; building %s through the loop (run_uid %s)", locked, wsg, uid1)
run("bash", c("data-raw/wsg_run_bucket.sh", "proof", "default", wsg), uid1, log, wait = FALSE)
lines <- function() if (file.exists(log)) readLines(log, warn = FALSE) else character()
wait_for <- function(pattern, mins) {
  until <- Sys.time() + mins * 60
  while (Sys.time() < until) {
    if (any(grepl(pattern, lines()))) return(TRUE)
    Sys.sleep(1)
  }
  FALSE
}
must(wait_for("^\\[wsg_run_bucket\\] EUCH try 1: cancelled", 12), "the first try was cancelled at the bound")

# --- 4. half-written, before the lock goes
to <- grep("TIMEOUT after", lines(), value = TRUE)
say("  %s", to)
must(length(to) == 1L && grepl(sprintf("DELETE FROM %s.%s WHERE", schema, locked), to, fixed = TRUE),
     "what it was cancelled on is the DELETE the lock held")
half <- digest()
must(half[["streams"]] == clean[["streams"]], "streams is the new build's")
must(half[[locked]] == marked[[locked]], paste(locked, "still holds the marked rows"))
say("  tables still marked: %s", paste(full[half[full] == marked[full]], collapse = ", "))
open_rows <- dbGetQuery(conn, sprintf("SELECT count(*)::int n, count(date_end)::int closed FROM %s.log
  WHERE run_uid = '%s' AND watershed_group_code = '%s'", schema, uid1, wsg))
must(open_rows$n >= 1L && open_rows$closed == 0L, "the first try's log row is open")
dbCommit(holder)
say("lock released")

# --- 5. after the second try
must(wait_for("^\\[wsg_run_bucket\\] EUCH try 2:", 12), "the second try ended")
say("  %s", grep("^\\[wsg_run_bucket\\]", lines(), value = TRUE))
must(any(grepl("EUCH try 2: finished", lines())), "and finished")
after <- digest()
for (t in tables) say("  %-28s %s", t, if (after[[t]] == clean[[t]]) "identical" else "DIFFERENT")
must(identical(after, clean), "every table's rows are the clean build's")
must(identical(others(), rest), "no other group's rows moved")
rows <- dbGetQuery(conn, sprintf("SELECT run_id, date_start, date_end, notes FROM %s.log
  WHERE run_uid = '%s' AND watershed_group_code = '%s' ORDER BY date_start", schema, uid1, wsg))
print(rows[, c("date_start", "date_end", "notes")])
must(nrow(rows) == 2L && is.na(rows$date_end[1]) && !is.na(rows$date_end[2]),
     "the log holds the first try's open row and a later closed one")
writeLines(uid1, file.path(here, "persist_uid.txt"))
say("PERSIST PROOF PASSED")
