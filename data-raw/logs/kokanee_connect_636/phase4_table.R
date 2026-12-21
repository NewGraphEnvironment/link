#!/usr/bin/env Rscript
# phase4_table.R: print the README's Phase 4 tables from log_minutes.csv
# (each build's minutes, from its log row), phase4_trace.csv and
# kotl_inplace.csv (the kokanee statement's minutes; KOTL's v0.60.1 build is
# the in-place one) and phase4_builds.csv (each build's exit status), so
# no number in them is typed by hand (#644).
# Usage, from this directory: Rscript phase4_table.R
lm <- utils::read.csv("log_minutes.csv")
tr <- rbind(utils::read.csv("phase4_trace.csv"), utils::read.csv("kotl_inplace.csv"))
bd <- utils::read.csv("phase4_builds.csv")
stopifnot(all(bd$rc == 0L))
arm <- ifelse(tr$fresh_version == "0.60.1", "before", "after")
ko <- tr[tr$species == "KO" & tr$statement == "spawn_insert", ]
ko$arm <- arm[tr$species == "KO" & tr$statement == "spawn_insert"]
stopifnot(!anyDuplicated(ko[, c("wsg", "arm")]))
lm$arm <- sub("^zz644_", "", lm$schema)
stopifnot(!anyDuplicated(lm[, c("wsg", "arm")]))
fmt <- function(m) ifelse(m < 1, sprintf("%.1f s", m * 60), sprintf("%.2f min", m))
row <- function(w, a) {
  b <- lm$minutes[lm$wsg == w & lm$arm == a]
  s <- ko$minutes[ko$wsg == w & ko$arm == a]
  stopifnot(length(b) == 1L, length(s) == 1L)
  c(fmt(b), fmt(s))
}
cat("| group | build, v0.60.1 | its kokanee statement | build at the fix | its kokanee statement |\n")
cat("|---|---|---|---|---|\n")
for (w in c("KOTL", "BABL")) {
  cat(sprintf("| %s | %s | %s |\n", w, paste(row(w, "before"), collapse = " | "),
              paste(row(w, "after"), collapse = " | ")))
}
cat("\n| group | build at the fix | its kokanee statement |\n|---|---|---|\n")
lost <- lm$wsg[lm$arm == "after" & !lm$wsg %in% c("KOTL", "BABL")]
for (w in lost) cat(sprintf("| %s | %s |\n", w, paste(row(w, "after"), collapse = " | ")))
