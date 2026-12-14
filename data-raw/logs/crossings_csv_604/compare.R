#!/usr/bin/env Rscript
# compare.R — #604's verdict over digest.R's outputs, before against after.
# Stops on a failed or missing build, a table or group present on one side
# only, or any digest, row count or column count that differs.
#
# Usage: Rscript compare.R <dir holding the csv and tsv files>
dir <- commandArgs(trailingOnly = TRUE)
stopifnot(length(dir) == 1L, dir.exists(dir))
read <- function(f) utils::read.csv(file.path(dir, f), colClasses = "character")

configs <- c("default", "bcfishpass")
wsgs <- c("BULK", "USKE")
status <- do.call(rbind, lapply(c("before", "after"), function(s) {
  utils::read.delim(file.path(dir, paste0("status_", s, ".tsv")))
}))
for (s in c("before", "after")) for (cf in configs) for (w in wsgs) {
  r <- status[status$step == s & status$config == cf & status$wsg == w, ]
  stopifnot(nrow(r) >= 1L, r$exit[nrow(r)] == 0)
}

pairs <- c(
  sprintf("persist_%s", configs),
  as.vector(t(outer(configs, wsgs, function(cf, w) paste0("working_", cf, "_", w)))))
out <- do.call(rbind, lapply(pairs, function(p) {
  f <- function(step) {
    if (startsWith(p, "persist_")) paste0(p, "_", step, ".csv")
    else sub("^working_", paste0("working_", step, "_"), paste0(p, ".csv"))
  }
  m <- merge(read(f("before")), read(f("after")), by = c("table", "wsg"),
             all = TRUE, suffixes = c("_before", "_after"))
  same <- !is.na(m$md5_before) & !is.na(m$md5_after) &
    m$md5_before == m$md5_after & m$n_before == m$n_after &
    m$cols_before == m$cols_after
  data.frame(set = p, m, same = same)
}))
utils::write.csv(out, file.path(dir, "compare.csv"), row.names = FALSE)

# Each named working table is there for BULK, and for USKE but for
# pscis_fixes, which no USKE override makes: an absence the two sides share
# would otherwise read as equal.
w <- out[startsWith(out$set, "working_"), ]
absent <- w[w$n_before == "-1" | w$n_after == "-1", c("set", "table")]
expected <- data.frame(set = paste0("working_", configs, "_USKE"), table = "pscis_fixes")
stopifnot(setequal(paste(absent$set, absent$table), paste(expected$set, expected$table)))

cat(sprintf("[compare] %d table digests, %d differ\n", nrow(out), sum(!out$same)))
if (any(!out$same)) {
  print(out[!out$same, ], row.names = FALSE)
  quit(status = 1)
}
