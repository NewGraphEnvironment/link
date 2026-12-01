# data-raw/vocabulary_version_fill.R
#
# Write the release's version into every `next` in inst/extdata/vocabulary.csv
# (its `introduced` and `retired` columns), link#523. A row added or retired on
# a branch names its release `next`, because the merge cuts the version; this
# fill runs at the release, in the release tree, once DESCRIPTION and NEWS.md
# carry the new version and before the release commit, which stages
# inst/extdata/vocabulary.csv with them. A merge that cuts no version leaves
# `next` for the next release.
#
# Usage:
#   Rscript data-raw/vocabulary_version_fill.R <version>
#
# <version> must equal DESCRIPTION's Version and NEWS.md's first heading, and
# must not be tagged yet (`v<version>`), so a run before the bump refuses
# rather than filling the last release's version: before the bump DESCRIPTION
# and a NEWS without a development heading both still name a tagged release.
# The tag check reads local tags, so fetch them first. Prints
# `FILLED <n> <version>` (n may be 0) and exits non-zero on any refusal. The
# work is `.lnk_vocabulary_fill()` (R/lnk_vocabulary.R), which this script
# loads with source() of that one file: base R and utils only, so the release
# host needs git and R and no installed dependency (no load_all(), so no
# Imports floor), link#545.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L) {
  stop("usage: Rscript data-raw/vocabulary_version_fill.R <version>",
       call. = FALSE)
}
version <- args[[1]]

desc <- read.dcf("DESCRIPTION", fields = c("Package", "Version"))
if (!identical(unname(desc[1, "Package"]), "link")) {
  stop("run from link's repository root", call. = FALSE)
}
if (!identical(unname(desc[1, "Version"]), version)) {
  stop("DESCRIPTION's Version is ", desc[1, "Version"], ", not ", version,
       ": bump the version first", call. = FALSE)
}
news <- grep("^# ", readLines("NEWS.md", n = 50L), value = TRUE)[1]
if (!identical(news, paste("# link", version))) {
  stop("NEWS.md's first heading is '", news, "', not '# link ", version,
       "'", call. = FALSE)
}

tag_args <- c("tag", "-l", paste0("v", version))
tags <- suppressWarnings(system2("git", tag_args, stdout = TRUE, stderr = TRUE))
if (!is.null(attr(tags, "status"))) {
  stop("git tag -l failed: ", paste(tags, collapse = " "), call. = FALSE)
}
if (length(tags) > 0L) {
  stop("v", version, " is already tagged: bump the version first",
       call. = FALSE)
}

source(file.path("R", "lnk_vocabulary.R"), local = TRUE)
path <- file.path("inst", "extdata", "vocabulary.csv")
n <- .lnk_vocabulary_fill(path, version)
v <- .lnk_vocabulary_read_path(path)
left <- sum(v$introduced == "next") + sum(v$retired == "next", na.rm = TRUE)
if (left > 0L) stop(left, " next cell(s) left in ", path, call. = FALSE)
cat("FILLED", n, version, "\n")
