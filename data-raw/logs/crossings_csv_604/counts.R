#!/usr/bin/env Rscript
# counts.R — how many override rows each bundle holds for the proof's groups:
# what the builds exercised. Usage (from the repo root): Rscript counts.R <out csv>
out <- commandArgs(trailingOnly = TRUE)
stopifnot(length(out) == 1L)
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
keys <- c("user_modelled_crossing_fixes", "user_pscis_barrier_status", "user_crossings_misc")
res <- do.call(rbind, lapply(c("default", "bcfishpass"), function(cf) {
  loaded <- lnk_load_overrides(lnk_config(cf))
  do.call(rbind, lapply(c("BULK", "USKE"), function(w) {
    n <- vapply(keys, function(k) sum(loaded[[k]]$watershed_group_code == w, na.rm = TRUE),
                integer(1))
    data.frame(config = cf, wsg = w, file = keys, rows = unname(n))
  }))
}))
utils::write.csv(res, out, row.names = FALSE)
print(res, row.names = FALSE)
