# The two rule_proof.R outputs side by side: crossings per group, bundle,
# source and rule under main's code and this branch's. Stops if `default` or
# `default_tuned` gives any crossing another rule, or a side lacks a crossing.
#
#   Rscript proof_compare.R <main csv> <branch csv> <out csv>
a <- commandArgs(TRUE)
m <- utils::read.csv(a[1], na.strings = "NA")
b <- utils::read.csv(a[2], na.strings = "NA")
key <- c("wsg", "bundle", "source", "id")
x <- merge(m, b, by = key, all = TRUE, suffixes = c("_main", "_branch"))
stopifnot(all(c("default", "default_tuned") %in% m$bundle))
both <- x$bundle %in% unique(m$bundle)
for (s in c("main", "branch")) {
  v <- x[[paste0("rule_", s)]]
  x[[paste0("rule_", s)]] <- ifelse(is.na(v), "(no rule)", v)
}
stopifnot(nrow(m) == nrow(b[b$bundle %in% m$bundle, ]), sum(both) == nrow(m),
          identical(x$rule_main[both], x$rule_branch[both]))
n <- stats::aggregate(id ~ wsg + bundle + source + rule_branch, x, length)
names(n) <- c("wsg", "bundle", "source", "rule", "crossings")
n$equal_to_main <- ifelse(n$bundle %in% m$bundle, "yes", "not on main")
n <- n[order(n$bundle, n$wsg, n$source, n$rule, method = "radix"), ]
utils::write.csv(n, a[3], row.names = FALSE)
cat("compared", sum(both), "crossing rows of", toString(unique(m$bundle)), ": 0 differ\n")
