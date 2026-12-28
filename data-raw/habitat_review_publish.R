#!/usr/bin/env Rscript
# habitat_review_publish.R — build and publish the habitat review set (link#332).
#
# BUILD (default): lnk_review_build() into a local directory, from the
# published habitat export and the published grades. Reads the bucket with the
# caller's aws credentials and the Freshwater Atlas from the database, where it
# writes one temporary table; the set goes to files.
#
#   Rscript data-raw/habitat_review_publish.R --dir=<dir> \
#     [--grades=s3://fresh-bc/habitat/review_grade/manifest.json] \
#     [--habitat=s3://fresh-bc/habitat/fwa/v1/manifest.json] \
#     [--config=default_tuned_parent] [--config-default=default]
#
# PUBLISH (LNK_PUBLISH=1): upload a built directory. Nothing is rebuilt.
#
#   LNK_PUBLISH=1 Rscript data-raw/habitat_review_publish.R --dir=<dir> \
#     [--target=s3://fresh-bc/habitat/review_segment]
#
#   1. The directory must match its receipt, the receipt must say link's tree
#      was clean, and the bucket must keep versions.
#   2. The two Parquet files go up, then receipt.json. Over a set already there,
#      a failed upload leaves the old receipt beside new files, whose sha256 it
#      does not match: run PUBLISH again.
#   3. All three are read back by SHA-256, and an unsigned request for each
#      must be refused (HTTP 403): the set is private.
#
# Build from a commit with nothing uncommitted, an untracked file included, or
# PUBLISH refuses the set. Give a directory outside the checkout: one inside it
# is itself an untracked file, so PUBLISH would refuse the next set built.
#
# Database for BUILD: local docker fwapg by default; override with
# LNK_EXPORT_DB / LNK_EXPORT_HOST / LNK_EXPORT_PORT / LNK_EXPORT_USER /
# LNK_EXPORT_PASSWORD, as data-raw/habitat_publish.R.

suppressPackageStartupMessages({
  pkgload::load_all(quiet = TRUE)
})

args <- commandArgs(trailingOnly = TRUE)
publish <- identical(Sys.getenv("LNK_PUBLISH"), "1")
known <- if (publish) c("dir", "target") else
  c("dir", "grades", "habitat", "config", "config-default")
# a misspelled option, or one of the other mode's, would otherwise be ignored
other <- args[!grepl(sprintf("^--(%s)=.", paste(known, collapse = "|")), args)]
if (length(other) > 0L) {
  stop(if (publish) "PUBLISH" else "BUILD", " does not take ",
       paste(other, collapse = ", "), "; it takes ",
       paste0("--", known, "=", collapse = ", "), call. = FALSE)
}
opt <- function(name, default = NULL) {
  a <- grep(paste0("^--", name, "="), args, value = TRUE)
  if (length(a) == 0L) return(default)
  sub(paste0("^--", name, "="), "", a[length(a)])
}
stamp <- function(...) {
  cat(format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), " ", ..., "\n",
      sep = "")
}

dir <- opt("dir")
if (is.null(dir)) stop("--dir=<dir> is required", call. = FALSE)

if (publish) {
  target <- opt("target", "s3://fresh-bc/habitat/review_segment")
  stamp("PUBLISH ", basename(dir), " -> ", target)
  ver <- .lnk_review_publish(dir, target, say = stamp)
  for (f in names(ver)) stamp(f, " version ", ver[[f]])
  stamp("published")
  quit(save = "no")
}

habitat <- opt("habitat", "s3://fresh-bc/habitat/fwa/v1/manifest.json")
grades <- opt("grades", "s3://fresh-bc/habitat/review_grade/manifest.json")
stamp("BUILD ", habitat, " + ", grades)
conn <- lnk_db_conn(
  dbname = Sys.getenv("LNK_EXPORT_DB", "fwapg"),
  host = Sys.getenv("LNK_EXPORT_HOST", "localhost"),
  port = as.integer(Sys.getenv("LNK_EXPORT_PORT", "5432")),
  user = Sys.getenv("LNK_EXPORT_USER", "postgres"),
  password = Sys.getenv("LNK_EXPORT_PASSWORD", "postgres"))
t0 <- Sys.time()
set <- lnk_review_build(conn, lnk_catalog(habitat), grades, dir,
                        config = opt("config", "default_tuned_parent"),
                        config_default = opt("config-default", "default"))
DBI::dbDisconnect(conn)
stamp(sprintf("built %.0f rows on %.0f segments, %.1f MB in %.1f min",
              set$summary$rows, set$summary$segments,
              file.size(file.path(dir, "segments.parquet")) / 1e6,
              as.numeric(difftime(Sys.time(), t0, units = "mins"))))
km <- set$summary[startsWith(names(set$summary), "km_tuned_")]
for (n in names(km)) {
  k <- sub("^km_tuned_", "", n)
  stamp(sprintf("%-10s %8.1f km tuned, %8.1f km default", k, km[[n]],
                set$summary[[paste0("km_default_", k)]]))
}
stamp("recipe_id ", set$recipe_id)
if (!isFALSE(crate::crt_receipt_read(dir)$recipe$code$link$dirty)) {
  stamp("link's tree has uncommitted changes: PUBLISH will refuse this set")
}
