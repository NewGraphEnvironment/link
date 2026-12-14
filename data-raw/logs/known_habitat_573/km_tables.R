#!/usr/bin/env Rscript
# km_tables.R — link#584: the two derived km tables from measure.R's per-build km_<label>.csv.
#   km_bcfp_before_vs_after.csv  per group and species, the bcfishpass before and after km and their differences
#   km_default_arms.csv          per default arm, group and species, the change against the branch build
# Usage: Rscript km_tables.R   (run in this directory)
a <- read.csv("km_bcfp_before.csv"); b <- read.csv("km_bcfp_after.csv")
m <- merge(a, b, by = c("wsg", "species"), suffixes = c("_before", "_after"))
for (v in c("accessible_km", "spawning_km", "rearing_km"))
  m[[paste0("d_", v)]] <- round(m[[paste0(v, "_after")]] - m[[paste0(v, "_before")]], 3)
write.csv(m[, c("wsg", "species", grep("_km", names(m), value = TRUE))], "km_bcfp_before_vs_after.csv", row.names = FALSE)
br <- read.csv("km_default_branch.csv"); out <- list()
for (arm in c("contain_round", "overlap", "trigger")) {
  x <- do.call(rbind, lapply(c("MORR", "BABL"), function(g) read.csv(sprintf("km_default_%s_%s.csv", arm, g))))
  mm <- merge(br, x, by = c("wsg", "species"), suffixes = c("_branch", "_arm"))
  for (v in c("accessible_km", "spawning_km", "rearing_km"))
    mm[[paste0("d_", v)]] <- round(mm[[paste0(v, "_arm")]] - mm[[paste0(v, "_branch")]], 3)
  mm$arm <- arm
  out[[arm]] <- mm[, c("arm", "wsg", "species", "spawning_km_branch", "rearing_km_branch",
                       "d_accessible_km", "d_spawning_km", "d_rearing_km")]
}
write.csv(do.call(rbind, out), "km_default_arms.csv", row.names = FALSE)
