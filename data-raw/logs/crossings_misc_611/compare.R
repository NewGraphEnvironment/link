# compare.R: main against the branch (link#611). Rscript compare.R, from this
# directory, after side.R has run for both sides. Stops on any difference but
# those the change makes: the misc file and its entries gone, the four
# config.yaml files that declared it changed, and config_hash moved.
rd <- function(n) utils::read.csv(n, colClasses = "character")
cmp <- function(name, key) {
  m <- merge(rd(sprintf("%s_main.csv", name)), rd(sprintf("%s_branch.csv", name)),
             by = key, all = TRUE, suffixes = c("_main", "_branch"))
  stopifnot(nrow(m) > 0L)
  m
}
b <- cmp("bundles", c("bundle", "kind", "item"))
b$result <- ifelse(is.na(b$value_branch), "gone",
                   ifelse(is.na(b$value_main), "new",
                          ifelse(b$value_main == b$value_branch, "equal", "moved")))
cat("bundles:", length(unique(b$bundle)), "\n")
print(table(b$kind, b$result))
declared <- c("bcfishpass", "default", "default_extrabreaks", "default_rearbreaks")
# a child names its parent's file extends:<parent>/config.yaml
yaml_of <- ifelse(b$kind == "file" & basename(b$item) == "config.yaml",
                  ifelse(dirname(b$item) == ".", b$bundle,
                         sub("^extends:", "", dirname(b$item))), "")
want <- ifelse(grepl("user_crossings_misc", b$item, fixed = TRUE), "gone",
               ifelse(b$kind == "config_hash" | yaml_of %in% declared, "moved", "equal"))
stopifnot(all(declared %in% yaml_of))
if (any(b$result != want)) {
  print(b[b$result != want, ])
  stop("a difference the change does not explain", call. = FALSE)
}
t <- cmp("tables", c("bundle", "group", "table"))
t$result <- ifelse(is.na(t$md5_main) | is.na(t$md5_branch), "one side only",
                   ifelse(t$md5_main == t$md5_branch & t$rows_main == t$rows_branch,
                          "equal", "differs"))
print(table(t$bundle, t$result))
x <- t[t$table == "crossings", c("bundle", "group", "rows_main", "rows_branch", "result")]
print(x, row.names = FALSE)
stopifnot(nrow(x) == 2L, as.integer(x$rows_main) > 0L)
if (any(t$result != "equal")) {
  print(t[t$result != "equal", ])
  stop("a built table moved", call. = FALSE)
}
utils::write.csv(b[, c("bundle", "kind", "item", "result")], "compare_bundles.csv", row.names = FALSE)
utils::write.csv(t[, c("bundle", "group", "table", "rows_main", "result")], "compare_tables.csv",
                 row.names = FALSE)
cat("only the misc file went and config_hash moved\n")
