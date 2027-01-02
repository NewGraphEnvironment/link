#!/usr/bin/env Rscript
# reload.R — put wet's published flow in place of the load built on 2026-10-24
# (link#687). The old table is renamed whole, never dropped: the owner's
# decision. Steps, each stopping the run when it does not hold:
#   1. read and save what is there: comment, indexes, grants, views on it, and
#      wet's own record of the load; refuse a subset or another build
#   2. rename the table, its key and its indexes, in one transaction
#   3. wet::wet_db_load(): every month and source. On a failure the old names
#      are put back
#   4. lnk_preflight_discharge() passes and the comment names no subset
# wet is the installed 0.17.3, whose label is the one the cloud hosts' pinned
# v0.4.7 writes. Later versions name another address, and a cloud host compares
# the label with the dispatcher's.
suppressPackageStartupMessages({library(DBI); pkgload::load_all(quiet = TRUE)})
D <- "data-raw/logs/wet_reload_687"
OLD <- "fwa_v1_segment_monthly"; KEPT <- "fwa_v1_segment_monthly_20261024"
conn <- dbConnect(RPostgres::Postgres(), host = "localhost", port = 5432L, dbname = "fwapg",
                  user = "postgres", password = "postgres")
q <- function(s, ...) dbGetQuery(conn, sprintf(s, ...))
say <- function(...) message(format(Sys.time(), "%FT%TZ", tz = "UTC"), " ", ...)
has <- function(t) q("SELECT to_regclass('discharge.%s') IS NOT NULL AS y", t)$y
stopifnot(has(OLD), !has(KEPT), packageVersion("wet") == "0.17.3")

comment <- q("SELECT obj_description('discharge.%s'::regclass) AS c", OLD)$c
say("held: ", comment)
stopifnot(grepl("built 2026-10-24", comment), !grepl("; subset", comment))
idx <- q("SELECT indexname, indexdef FROM pg_indexes WHERE schemaname = 'discharge' AND tablename = '%s' ORDER BY 1", OLD)
views <- q("SELECT DISTINCT c.oid::regclass::text AS v FROM pg_depend d JOIN pg_rewrite r ON r.oid = d.objid
            JOIN pg_class c ON c.oid = r.ev_class WHERE d.refobjid = 'discharge.%s'::regclass AND c.relkind IN ('v','m')", OLD)$v
acl <- q("SELECT relacl::text AS a, pg_get_userbyid(relowner) AS o FROM pg_class WHERE oid = 'discharge.%s'::regclass", OLD)
busy <- q("SELECT count(*)::int AS n FROM pg_locks WHERE relation = 'discharge.%s'::regclass AND pid <> pg_backend_pid()", OLD)$n
say(nrow(idx), " indexes, ", length(views), " views on it", if (length(views)) paste0(" (", paste(views, collapse = ", "), ")"),
    ", grants ", acl$a, ", readers ", busy)
stopifnot(all(startsWith(idx$indexname, OLD)), busy == 0L, length(views) == 0L)
utils::write.csv(idx, file.path(D, "indexes_before.csv"), row.names = FALSE)
if (q("SELECT to_regclass('discharge.wet_load') IS NOT NULL AS y")$y)
  utils::write.csv(q("SELECT * FROM discharge.wet_load ORDER BY 1, 2, 3"), file.path(D, "wet_load_before.csv"), row.names = FALSE)

rename <- function(from, to) dbWithTransaction(conn, {
  for (i in idx$indexname) {
    a <- sub(OLD, from, i, fixed = TRUE); b <- sub(OLD, to, i, fixed = TRUE)
    stopifnot(nchar(b) <= 63L)
    dbExecute(conn, sprintf('ALTER INDEX discharge."%s" RENAME TO "%s"', a, b))   # renames the key's constraint too
  }
  dbExecute(conn, sprintf("ALTER TABLE discharge.%s RENAME TO %s", from, to))
})
rename(OLD, KEPT)
say("renamed to discharge.", KEPT)

t0 <- Sys.time()
ok <- tryCatch({
  cat_ <- wet::wet_catalog()
  say("published: built ", attr(cat_, "built"), ", wet ", attr(cat_, "provenance")$wet_commit)
  r <- wet::wet_db_load(conn, cat_)
  utils::write.csv(r, file.path(D, "load_parts.csv"), row.names = FALSE)
  say(sprintf("loaded %.0f rows from %d parts in %.1f min", sum(r$rows), nrow(r), as.numeric(difftime(Sys.time(), t0, units = "mins"))))
  TRUE
}, error = function(e) { say("LOAD FAILED: ", conditionMessage(e)); FALSE })
if (!ok) {
  if (has(OLD)) stop("a table is there under the old name after a failed load; nothing put back", call. = FALSE)
  rename(KEPT, OLD); stop("the old table has its name back", call. = FALSE)
}
if (!is.na(acl$a)) say("grants on the old table, to give the new one by hand: ", acl$a)
chk <- lnk_preflight_discharge(conn, list(name = "wet", pipeline = list(discharge_source = "wet")))
stopifnot(chk$ok, !grepl("; subset", chk$comment))
say("now: ", chk$comment)
say("done")
