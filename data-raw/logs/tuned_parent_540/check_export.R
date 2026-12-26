#!/usr/bin/env Rscript
# check_export.R — #540: the exported default_tuned_parent parts equal the
# database, and nothing the live root held for any other config changed.
#
#   R_LIBS=<lib> Rscript check_export.R --root=<export root> --seeded=<live manifest>
#     --deps=<the live dependency map's file> --out=<dir>
#
# An entry is compared without its version_id: an export clears it on every
# entry and PUBLISH writes the new one. A species is compared in the groups the
# build's log says it modelled, and those pairs must be the exported ones.
#
# Loads the four groups' parts into a scratch table (lnk_db_load(), which checks
# each part's md5) and compares it both ways with streams, streams_habitat_<sp>
# and streams_access. Writes export_check.csv and export_verdict.txt; exit 1 on
# any difference.
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
opt <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), commandArgs(TRUE), value = TRUE))
root <- opt("root"); seeded <- opt("seeded"); out <- opt("out"); deps <- opt("deps")
stopifnot(length(root) == 1L, length(seeded) == 1L, length(out) == 1L,
          length(deps) == 1L, file.exists(deps))
C <- "default_tuned_parent"
S <- "fresh_default_tuned_parent"
wsgs <- c("BULK", "MORR", "PINE", "SETN")
fail <- character()
bad <- function(cond, msg) if (!isFALSE(cond)) fail <<- c(fail, msg)
verdict <- file.path(out, "export_verdict.txt")
unlink(verdict)

# --- every other config, entry for entry --------------------------------------
rd <- function(f) jsonlite::fromJSON(f, simplifyVector = FALSE)
new <- rd(file.path(root, "manifest.json"))
old <- rd(seeded)
bare <- function(l) lapply(l, function(e) e[setdiff(names(e), "version_id")])
of <- function(m, what) bare(Filter(function(e) !identical(e$config, C), m[[what]]))
by_key <- function(l) l[order(vapply(l, `[[`, "", "key"), method = "radix")]
for (what in c("parts", "group_parts")) {
  a <- by_key(of(old, what)); b <- by_key(of(new, what))
  bad(length(a) == 0L || !identical(a, b), paste("another config's", what, "changed"))
}
nm <- function(l) l[order(vapply(l, `[[`, "", "config"), method = "radix")]
bad(!identical(nm(of(old, "configs")), nm(of(new, "configs"))), "another config's entry changed")
md5s <- function(m) stats::setNames(vapply(m$files, `[[`, "", "md5"), vapply(m$files, `[[`, "", "key"))
bad(length(old$files) == 0L || !identical(unname(md5s(new)[names(md5s(old))]), unname(md5s(old))),
    "a provenance or config file left the manifest or changed")
bad(!all(old$dependencies$groups %in% new$dependencies$groups), "the dependency map covers fewer groups")
bad(old$dependencies$rows != new$dependencies$rows, "the dependency map has another number of pairs")
bad(unname(tools::md5sum(deps)) != old$dependencies$md5, "--deps is not the live dependency map")
dep <- lapply(c(deps, file.path(root, new$dependencies$key)), function(p) {
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  d <- DBI::dbGetQuery(con, sprintf("SELECT * FROM read_parquet('%s')", p))
  d <- d[do.call(order, c(unname(as.list(d)), method = "radix")), , drop = FALSE]
  rownames(d) <- NULL
  d
})
bad(nrow(dep[[1]]) == 0L || !identical(dep[[1]], dep[[2]]), "the dependency map has other pairs")
for (what in c("tiles", "tiles_diff", "rollup")) {
  bad(!identical(old[[what]], new[[what]]), paste(what, "changed"))
}
cfg <- Filter(function(e) identical(e$config, C), new$configs)
bad(length(cfg) != 1L, "the manifest does not list the config once")
bad(!setequal(unlist(cfg[[1]]$wsgs), wsgs), "the config's groups are not the four")
bad(!identical(unlist(cfg[[1]]$tokens[c("cut", "acc", "grad", "flow")], use.names = FALSE),
               unname(lnk_vocabulary_resolve(lnk_config(C))[c("cut", "acc", "grad", "flow")])),
    "the config's tokens are not the bundle's")

# --- the parts against the database --------------------------------------------
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L, user = "postgres", password = "postgres")
DBI::dbExecute(conn, "SET client_min_messages = warning")
DBI::dbExecute(conn, "DROP TABLE IF EXISTS zz540_minimal.export")
cat <- lnk_catalog(file.path(root, "manifest.json"))
lnk_db_load(conn, cat, configs = C, table = "zz540_minimal.export", cache_dir = tempfile("parts"))
sp <- DBI::dbGetQuery(conn, "SELECT DISTINCT species FROM zz540_minimal.export ORDER BY 1")$species
bad(!setequal(sp, unlist(cfg[[1]]$species)), "species loaded are not the manifest's")
log <- DBI::dbGetQuery(conn, sprintf(
  "SELECT l.watershed_group_code::text AS wsg, unnest(l.species)::text AS sp FROM %s.log l
    WHERE l.date_end IS NOT NULL AND l.watershed_group_code IN ('BULK', 'MORR', 'PINE', 'SETN')", S))
got <- DBI::dbGetQuery(conn, "SELECT DISTINCT watershed_group_code::text AS wsg, species::text AS sp FROM zz540_minimal.export")
bad(nrow(log) == 0L || !setequal(paste(log$wsg, log$sp), paste(got$wsg, got$sp)),
    "the exported groups and species are not the ones the build modelled")
cols <- c("accessible", "spawning", "rearing", "lake_rearing", "wetland_rearing")
res <- do.call(rbind, lapply(sp, function(x) {
  l <- tolower(x)
  db <- sprintf(
    "SELECT s.watershed_group_code::text AS wsg, s.blue_line_key, s.downstream_route_measure AS dm,
            s.upstream_route_measure AS um, s.length_metre AS len, s.gradient::double precision AS g, %s, a.access_%s::integer AS access
       FROM %s.streams s
       LEFT JOIN %s.streams_habitat_%s h USING (id_segment, watershed_group_code)
       LEFT JOIN %s.streams_access a USING (id_segment, watershed_group_code)
      WHERE s.watershed_group_code IN (%s)",
    paste(sprintf("coalesce(h.%1$s, false) AS %1$s", cols), collapse = ", "), l, S, S, l, S,
    paste(sprintf("'%s'", unique(log$wsg[log$sp == x])), collapse = ", "))
  ex <- sprintf(
    "SELECT watershed_group_code::text AS wsg, blue_line_key, downstream_route_measure AS dm,
            upstream_route_measure AS um, length_metre AS len, gradient AS g, %s, access
       FROM zz540_minimal.export WHERE species = '%s'", paste(cols, collapse = ", "), x)
  d <- DBI::dbGetQuery(conn, sprintf(
    "SELECT (SELECT count(*) FROM (%1$s) a)::integer AS n_db, (SELECT count(*) FROM (%2$s) b)::integer AS n_export,
            (SELECT count(*) FROM ((%1$s) EXCEPT ALL (%2$s)) c)::integer AS db_only,
            (SELECT count(*) FROM ((%2$s) EXCEPT ALL (%1$s)) d)::integer AS export_only", db, ex))
  cbind(species = x, d)
}))
utils::write.csv(res, file.path(out, "export_check.csv"), row.names = FALSE)
print(res)
bad(nrow(res) == 0L || any(res$n_db == 0L), "a species has no rows to compare")
bad(any(res$db_only != 0L | res$export_only != 0L), "the parts differ from the database")
DBI::dbExecute(conn, "DROP TABLE zz540_minimal.export")
DBI::dbDisconnect(conn)
if (length(fail)) {
  writeLines(c("fail", fail), verdict)
  stop(paste(fail, collapse = "; "), call. = FALSE)
}
writeLines("pass", verdict)
message("check_export: pass")
