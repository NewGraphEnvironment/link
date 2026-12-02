# pick.R -- the proof's focal set for link#546 (PR for #551).
#
# For each single modelled group under `default`: its outlet closure, the
# groups one level of the line rule adds over that closure into an empty
# schema (.lnk_wsg_line_added()), and whether closure + added touches a
# working_<wsg> schema this database already holds (wsg_run_one.R drops
# working_<wsg> whatever made it). Writes pick.csv; the proof takes the
# smallest set that adds at least one group and touches none.
#
# Usage: Rscript data-raw/logs/closure_line_546/pick.R <out.csv>
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
out <- commandArgs(TRUE)[1]
conn <- DBI::dbConnect(RPostgres::Postgres(), host = "localhost", port = 5432,
                       dbname = "fwapg", user = "postgres", password = "postgres")
cfg <- lnk_config("default")
cfg$pipeline$schema <- "zz551_pick_empty"   # does not exist: nothing held
loaded <- lnk_load_overrides(cfg)
modelled <- suppressMessages(lnk_wsg_resolve(cfg, loaded, wsgs = NULL))
working <- toupper(sub("^working_", "", DBI::dbGetQuery(conn,
  "SELECT nspname FROM pg_namespace WHERE nspname LIKE 'working\\_%'")$nspname))
deps_cache <- new.env()
deps <- function(conn, aoi) {
  if (is.null(deps_cache[[aoi]])) deps_cache[[aoi]] <- .lnk_wsg_line_deps(conn, aoi)
  deps_cache[[aoi]]
}
rows <- lapply(modelled, function(g) {
  clo <- suppressMessages(lnk_wsg_resolve(cfg, loaded, wsgs = g, expand = TRUE, conn = conn))
  a <- .lnk_wsg_line_added(conn, cfg, loaded, list(clo), deps = deps)$wsg
  all <- c(clo, a)
  data.frame(focal = g, n_closure = length(clo), n_added = length(a),
             closure = paste(clo, collapse = ","), added = paste(a, collapse = ","),
             touches_working = paste(intersect(all, working), collapse = ","))
})
res <- do.call(rbind, rows)
res <- res[order(res$n_closure + res$n_added, res$focal), ]
utils::write.csv(res, out, row.names = FALSE)
ok <- res[res$n_added > 0 & !nzchar(res$touches_working), ]
cat(sprintf("%d groups; %d add at least one group; %d of those touch no working schema\n",
            nrow(res), sum(res$n_added > 0), nrow(ok)))
print(utils::head(ok[, c("focal", "n_closure", "n_added", "closure", "added")], 10), row.names = FALSE)
DBI::dbDisconnect(conn)
