# side.R: what each bundle resolves to and loads, and the crossings it builds
# on a group that holds misc rows (link#611). Run once per side:
#   Rscript side.R <main|branch> <link tree> <out dir> [group]
# Run from this directory, with a library holding fresh at the pin on R_LIBS.
# Reads the local docker fwapg and writes only its own schema,
# zz611_<side>_<bundle>, which it refuses to reuse and drops at the end.
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) %in% 3:4, a[1] %in% c("main", "branch"))
side <- a[1]
tree <- normalizePath(a[2], mustWork = TRUE)
out <- normalizePath(a[3], mustWork = TRUE)
wsg <- if (length(a) == 4L) a[4] else "USKE"
git <- function(...) system2("git", c("-C", shQuote(tree), ...), stdout = TRUE)
dirty <- length(git("status", "--porcelain", "--untracked-files=no", "--", "R", "inst",
                    "DESCRIPTION", "NAMESPACE")) > 0L
if (dirty) stop(tree, " has uncommitted changes under what load_all() reads", call. = FALSE)
pkgload::load_all(tree, quiet = TRUE, helpers = FALSE)
sha <- function(x) digest::digest(x, algo = "sha256")
write <- function(d, name) {
  utils::write.csv(d, file.path(out, sprintf("%s_%s.csv", name, side)), row.names = FALSE)
}

bundles <- sort(basename(dirname(list.files(file.path(tree, "inst/extdata/configs"),
                                            "^config\\.yaml$", recursive = TRUE))),
                method = "radix")
b <- do.call(rbind, lapply(bundles, function(x) {
  cfg <- lnk_config(x)
  loaded <- lnk_load_overrides(cfg)
  specs <- link:::.lnk_vocabulary_specs(cfg, loaded)
  # every file config_hash covers, and the whole parsed manifest (pipeline
  # settings, species, each files: and provenance: entry), paths without the tree
  f <- link:::.lnk_config_files(cfg)
  bare <- function(v) rapply(list(v), function(s) gsub(tree, "", s, fixed = TRUE),
                             classes = "character", how = "replace")
  flat <- c(cfg[setdiff(names(cfg), c("files", "provenance"))],
            stats::setNames(cfg$files, paste0("files: ", names(cfg$files))),
            stats::setNames(cfg$provenance, paste0("provenance: ", names(cfg$provenance))))
  token <- tryCatch(paste(lnk_vocabulary_resolve(cfg, loaded), collapse = " "),
                    error = function(e) "refused: no vocabulary row")
  rbind(
    data.frame(bundle = x, kind = "spec", item = names(specs), value = unname(specs)),
    data.frame(bundle = x, kind = "token", item = "all", value = token),
    data.frame(bundle = x, kind = "config_hash", item = "all",
               value = link:::.lnk_config_hash(cfg)),
    data.frame(bundle = x, kind = "file", item = f$rel, value = f$digest),
    data.frame(bundle = x, kind = "manifest", item = names(flat),
               value = vapply(flat, function(v) sha(bare(v)), "")),
    data.frame(bundle = x, kind = "loaded", item = names(loaded),
               value = vapply(loaded, sha, "")))
}))
write(b, "bundles")

conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
q <- function(...) DBI::dbGetQuery(conn, sprintf(...))
invisible(DBI::dbExecute(conn, "SET client_min_messages = warning"))
invisible(DBI::dbExecute(conn, "SET statement_timeout = '30min'"))
tabs <- do.call(rbind, lapply(c("default", "bcfishpass"), function(x) {
  s <- sprintf("zz611_%s_%s", side, x)
  if (q("SELECT count(*)::int n FROM pg_namespace WHERE nspname = '%s'", s)$n > 0L) {
    stop("schema ", s, " exists: drop it first if it is this script's", call. = FALSE)
  }
  cfg <- lnk_config(x)
  loaded <- lnk_load_overrides(cfg)
  lnk_pipeline_setup(conn, s)
  on.exit(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s)))
  lnk_pipeline_load(conn, aoi = wsg, cfg = cfg, loaded = loaded, schema = s)
  lnk_pipeline_prepare(conn, aoi = wsg, cfg = cfg, loaded = loaded, schema = s,
                       conn_tunnel = conn)
  lnk_pipeline_crossings(conn, aoi = wsg, cfg = cfg, loaded = loaded, schema = s)
  t <- q("SELECT tablename FROM pg_tables WHERE schemaname = '%s' ORDER BY 1", s)$tablename
  do.call(rbind, lapply(t, function(n) {
    # every column of every row, as text, in an order the content fixes
    r <- q("SELECT count(*)::int n, md5(coalesce(string_agg(x, E'\\n' ORDER BY x COLLATE \"C\"), '')) d
              FROM (SELECT t::text x FROM %s.%s t) y", s, n)
    data.frame(bundle = x, group = wsg, table = n, rows = r$n, md5 = r$d)
  }))
}))
write(tabs, "tables")
write(data.frame(side = side, link_sha = git("rev-parse", "HEAD"),
                 link_version = as.character(utils::packageVersion("link")),
                 fresh_version = as.character(utils::packageVersion("fresh")),
                 crate_version = as.character(utils::packageVersion("crate")),
                 group = wsg,
                 run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")), "stamp")
DBI::dbDisconnect(conn)
