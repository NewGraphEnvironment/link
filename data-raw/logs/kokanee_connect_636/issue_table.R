# Print the timing table for fresh#382 and the README from the committed CSVs,
# so no cell is rounded by hand. Seconds to one decimal under 10 s, whole above.
# Run from this directory: Rscript issue_table.R
ce <- read.csv("capture_entry.csv")
tp <- read.csv("time_parts.csv")
er <- read.csv("equivalence_runs.csv")
fc <- read.csv("final_check.csv")
cc <- read.csv("capture_connect.csv")

sec <- function(min) {
  s <- min * 60
  ifelse(s < 10, sprintf("%.1f s", s), sprintf("%.0f s", s))
}
last <- function(x) if (length(x)) x[length(x)] else NA

cases <- data.frame(
  wsg = c("KOTL", "SHUL", "BABL", "SHUL", "BABL"),
  bundle = c("default", "default", "default", "bcfishpass", "bcfishpass"),
  species = c("KO", "KO", "KO", "SK", "SK")
)

cat("| group | species | bundle | statement in a build | its parts (spawn_upstream, cluster, lake test) | with `valid_clusters AS MATERIALIZED` | connect step, v0.60.1 then the fix | habitat identical |\n")
cat("|---|---|---|---|---|---|---|---|\n")
for (i in seq_len(nrow(cases))) {
  w <- cases$wsg[i]; b <- cases$bundle[i]; s <- cases$species[i]
  st <- ce$minutes[ce$wsg == w & ce$bundle == b & ce$species == s &
                     ce$statement == "spawn_insert"]
  p <- tp[tp$wsg == w & tp$bundle == b & tp$species == s, ]
  p <- p[match(c("a_spawn_upstream", "b_cluster", "c_lake_test"), p$part), ]
  nw <- er[er$wsg == w & er$bundle == b & er$species == s & er$arm == "new", ]
  cv <- cc$connect_minutes_v0601[cc$wsg == w & cc$bundle == b]
  f <- fc[fc$wsg == w & fc$bundle == b, ]
  stopifnot(length(st) == 1, nrow(p) == 3, !anyNA(p$minutes), nrow(nw) >= 1,
            length(cv) == 1, nrow(f) >= 1)
  cat(sprintf("| %s | %s | %s | %.1f min | %s | %s (%d segments) | %.1f min, %.1f min | %s |\n",
              w, s, b, st, paste(sec(p$minutes), collapse = ", "),
              sec(last(nw$minutes)), last(nw$rows), cv,
              last(f$connect_minutes_fix), last(f$identical)))
}
