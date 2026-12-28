#!/usr/bin/env Rscript
# habitat_review_tiles_publish.R — build and publish the habitat review set's
# map tiles (link#694).
#
# BUILD (default): lnk_review_tiles_build() into a local directory, from
# whatever review set is published. Reads the bucket with the caller's aws
# credentials; needs tippecanoe and no database.
#
#   Rscript data-raw/habitat_review_tiles_publish.R --dir=<dir> \
#     [--set=s3://fresh-bc/habitat/review_segment]
#
# PUBLISH (LNK_PUBLISH=1): upload a built directory. Nothing is rebuilt.
#
#   LNK_PUBLISH=1 Rscript data-raw/habitat_review_tiles_publish.R --dir=<dir> \
#     [--set=s3://fresh-bc/habitat/review_segment] \
#     [--target=s3://fresh-bc/habitat/review_tiles]
#
#   1. The directory must match its receipt, the receipt must say link's tree
#      was clean, the tiles must be made from the review set in --set as it is
#      now, and the bucket must keep versions.
#   2. review.pmtiles and keys.json go up, then receipt.json. Over tiles already
#      there, a failed upload leaves the old receipt beside new files, whose
#      sha256 it does not match: run PUBLISH again.
#   3. All three are read back by SHA-256, and an unsigned request for each must
#      be refused (HTTP 403): the tiles are private.
#
# When the review set is replaced, run both again: the tiles name the set they
# were made from, and nothing else makes them follow it.
#
# Build from a commit with nothing uncommitted, an untracked file included, or
# PUBLISH refuses the tiles. Give a directory outside the checkout, as
# data-raw/habitat_review_publish.R says.

suppressPackageStartupMessages({
  pkgload::load_all(quiet = TRUE)
})

args <- commandArgs(trailingOnly = TRUE)
publish <- identical(Sys.getenv("LNK_PUBLISH"), "1")
known <- if (publish) c("dir", "set", "target") else c("dir", "set")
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
set <- opt("set", "s3://fresh-bc/habitat/review_segment")

if (publish) {
  target <- opt("target", "s3://fresh-bc/habitat/review_tiles")
  stamp("PUBLISH ", basename(dir), " -> ", target)
  ver <- .lnk_review_tiles_publish(dir, set, target, say = stamp)
  for (f in names(ver)) stamp(f, " version ", ver[[f]])
  stamp("published")
  quit(save = "no")
}

stamp("BUILD from ", set)
t0 <- Sys.time()
tiles <- lnk_review_tiles_build(set, dir)
stamp(sprintf("built %.0f features, %.1f MB in %.1f min",
              tiles$summary$features,
              file.size(file.path(dir, "review.pmtiles")) / 1e6,
              as.numeric(difftime(Sys.time(), t0, units = "mins"))))
r <- crate::crt_receipt_read(dir)
stamp("review set recipe_id ", r$recipe$inputs$review_segment$recipe_id)
stamp("recipe_id ", tiles$recipe_id)
if (!isFALSE(r$recipe$code$link$dirty)) {
  stamp("link's tree has uncommitted changes: PUBLISH will refuse these tiles")
}
