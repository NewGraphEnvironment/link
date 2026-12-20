# link's test suite against whichever fresh R_LIBS holds (link#644, fresh's
# merge gate: fresh main against the fix branch, compared test by test).
# Writes link_suite_<label>.csv: file, test, passes, failed, skipped, error.
#
#   R_LIBS=<lib> NOT_CRAN=true Rscript \
#     data-raw/logs/kokanee_connect_636/link_suite.R <label>
label <- commandArgs(trailingOnly = TRUE)[1]
stopifnot(grepl("^[a-z0-9_]+$", label))
cat("fresh", as.character(utils::packageVersion("fresh")), "from",
    find.package("fresh"), "\n")
r <- as.data.frame(devtools::test(reporter = "silent", stop_on_failure = FALSE))
out <- data.frame(file = r$file, test = r$test, nb = r$nb,
                  failed = r$failed, skipped = r$skipped, error = r$error)
utils::write.csv(out, sprintf("data-raw/logs/kokanee_connect_636/link_suite_%s.csv",
                              label), row.names = FALSE)
cat(label, "tests", nrow(out), "expectations", sum(out$nb), "failed",
    sum(out$failed > 0 | out$error), "skipped", sum(out$skipped), "\n")
