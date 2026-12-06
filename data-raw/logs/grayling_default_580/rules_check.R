# Rules unchanged by link#583's thresholds (#580, #588): build each rules file
# the bundle thresholds feed into a tempfile and compare its body (without the
# `# Generated:` line) with the committed file.
#   Rscript data-raw/logs/grayling_default_580/rules_check.R
suppressMessages(pkgload::load_all(quiet = TRUE))
pairs <- list(
  c("inst/extdata/configs/default/dimensions.csv", "inst/extdata/configs/default/rules.yaml",
    "inst/extdata/configs/default/parameters_habitat_thresholds.csv"),
  c("inst/extdata/parameters_habitat_dimensions.csv", "inst/extdata/parameters_habitat_rules.yaml",
    "inst/extdata/configs/default/parameters_habitat_thresholds.csv"),
  c("inst/extdata/configs/default_tuned/dimensions.csv", "inst/extdata/configs/default_tuned/rules.yaml",
    "inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv"))
body <- function(f) grep("^# Generated:", readLines(f), value = TRUE, invert = TRUE)
for (p in pairs) {
  tmp <- tempfile(fileext = ".yaml")
  suppressMessages(lnk_rules_build(csv = p[1], to = tmp, thresholds = p[3], edge_types = "explicit"))
  same <- identical(body(tmp), body(p[2]))
  cat(sprintf("%-55s body identical: %s\n", p[2], same))
  if (!same) stop("rules body moved: ", p[2])
}
