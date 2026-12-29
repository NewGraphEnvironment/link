# data-raw/source_tests_run.R
#
# Runs link's test suite from the checkout and exits non-zero when a test
# fails, errors, or skips for a reason not on the list below. Two workflows
# run it: `source-tests` in .github/workflows/R-CMD-check.yaml, on every pull
# request and push, and .github/workflows/sync-bcfishpass-csvs.yml, on the
# files a week's sync brought in.
#
# link must be installed from this checkout first (R CMD INSTALL --no-docs .),
# since the data-raw/ scripts that tests start run library(link), and the
# checkout must hold origin/main: the vocabulary's append-only test reads it.
#
# Usage: Rscript data-raw/source_tests_run.R

# A test that skips for want of origin/main reads green, which is the failure this script
# exists to remove.
if (system2("git", c("rev-parse", "--verify", "origin/main:inst/extdata/vocabulary.csv")) != 0L) {
  stop("origin/main is not readable in this checkout", call. = FALSE)
}

# devtools::test() does not stop on a failure, so run it once, list every skip with its
# reason, and stop here on a failure, an error, or a skip for a reason not on the list.
res <- devtools::test(stop_on_failure = FALSE)
df <- as.data.frame(res)
cat("\n== tests:", nrow(df), " failed:", sum(df$failed), " errors:", sum(df$error),
    " skipped:", sum(df$skipped), "\n")

skips <- do.call(rbind, lapply(res, function(t) {
  do.call(rbind, lapply(t$results, function(r) {
    if (inherits(r, "expectation_skip")) {
      data.frame(file = t$file, reason = trimws(conditionMessage(r)))
    }
  }))
}))
if (!is.null(skips) && nrow(skips)) {
  tab <- as.data.frame(table(skips$file, skips$reason), stringsAsFactors = FALSE)
  tab <- tab[tab$Freq > 0, ]
  names(tab) <- c("file", "reason", "n")
  cat("\n== skips by file and reason\n")
  for (i in seq_len(nrow(tab))) cat(sprintf("%3d  %s: %s\n", tab$n[i], tab$file[i], tab$reason[i]))
  # A skip is fine only for a reason on this list: no database, a tool or sibling
  # checkout the runner lacks, a locale. Any other reason, one that names a missing
  # source file or ref included, stops the job, so a path that stops resolving
  # cannot read green. A new accepted reason is added here.
  known <- paste("No database connection", "On CI$", "tippecanoe not installed",
                 "no local fwapg", "LNK_FWAPG_CURRENT is not set",
                 "no fresh checkout beside link", "collation not installed",
                 "GDAL has no Parquet driver", "python3 not installed",
                 sep = "|")
  unknown <- !grepl(known, tab$reason)
  if (any(unknown)) {
    cat("\n== skips for a reason not on the list\n")
    for (i in which(unknown)) cat(sprintf("%3d  %s: %s\n", tab$n[i], tab$file[i], tab$reason[i]))
  }
} else {
  unknown <- FALSE
  cat("no skips\n")
}

# The test the missing-checkout skips used to hide: it must have run, not skipped.
app <- df[df$test == "the vocabulary only grows against the default branch", ]
if (nrow(app) != 1 || app$skipped || app$nb < 1) {
  stop("the vocabulary append-only test did not run", call. = FALSE)
}

bad <- df[df$failed > 0 | df$error, ]
if (nrow(bad)) {
  stop("failed or errored: ", paste(unique(bad$file), collapse = ", "), call. = FALSE)
}
if (any(unknown)) {
  stop("a test skipped for a reason not on the list: ",
       paste(unique(tab$file[unknown]), collapse = ", "), call. = FALSE)
}
