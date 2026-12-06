#!/usr/bin/env Rscript
# Regenerate stale config artifacts:
# 1. rules.yaml in the bcfishpass, default and default_tuned bundles via
#    lnk_rules_build()
# 2. provenance:checksum + shape_checksum in the bcfishpass, default and
#    default_tuned config.yaml for the files that can drift (rules.yaml,
#    dimensions.csv, parameters_fresh.csv, parameters_habitat_thresholds.csv,
#    overrides/wsg_species_presence.csv, its overlay, presence_groups.csv,
#    overrides/observation_exclusions_link.csv).
#    default_tuned extends default and holds its own thresholds, method
#    table, dimensions and rules (link#480); a key a bundle does not hold is
#    reported and skipped.
#
# Algorithm matches R/lnk_config_verify.R::.lnk_shape_fingerprint and
# the byte-checksum digest::digest(file=...) call there.
#
# Usage: Rscript data-raw/regen_provenance.R  (from any directory)

suppressPackageStartupMessages({
  library(digest)
})

# The repo root from this script's own location, as data-raw/audit_configs.R
# does; every path below is relative to it.
script_path <- local({
  hit <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(hit) > 0) return(sub("^--file=", "", hit[1]))
  for (i in seq_len(sys.nframe())) {
    of <- sys.frames()[[i]]$ofile
    if (!is.null(of)) return(of)
  }
  NULL
})
if (is.null(script_path)) {
  stop("Cannot resolve this script's location. Run it as:\n",
       "  Rscript data-raw/regen_provenance.R", call. = FALSE)
}
repo_root <- normalizePath(file.path(dirname(script_path), ".."),
                           mustWork = TRUE)
setwd(repo_root)
devtools::load_all(repo_root, quiet = TRUE)

byte_csum <- function(p) paste0("sha256:", digest::digest(file = p, algo = "sha256"))

shape_csum <- function(p) {
  first <- readLines(p, n = 1, warn = FALSE)
  if (length(first) == 0L) return(NA_character_)
  norm <- sub("\\s+$", "", first)
  paste0("sha256:", digest::digest(norm, algo = "sha256", serialize = FALSE))
}

# 1. Regenerate rules.yaml for the bundles that hold their own
for (b in c("bcfishpass", "default", "default_tuned")) {
  dim_csv  <- sprintf("inst/extdata/configs/%s/dimensions.csv", b)
  out_yaml <- sprintf("inst/extdata/configs/%s/rules.yaml", b)
  cat(sprintf("[regen] %s rules.yaml ← %s\n", b, dim_csv))
  lnk_rules_build(dim_csv, out_yaml, edge_types = "explicit",
                  thresholds = sprintf(
                    "inst/extdata/configs/%s/parameters_habitat_thresholds.csv", b))
}

# 2. Update provenance for the four drifted files in each bundle.
# Surgical line-replace to preserve comments + key order in config.yaml.
update_provenance <- function(cfg_path, file_keys) {
  lines <- readLines(cfg_path)
  out <- lines
  for (key in file_keys) {
    abs_path <- file.path(dirname(cfg_path), key)
    if (!file.exists(abs_path)) {
      cat(sprintf("  !! missing: %s\n", abs_path))
      next
    }
    new_byte  <- byte_csum(abs_path)
    new_shape <- shape_csum(abs_path)

    # Find the block: a line "  <key>:" at the start of a 2-space-indented
    # provenance entry, then replace its `checksum:` and `shape_checksum:` lines.
    key_re <- sprintf("^  %s:$", gsub("/", "\\/", key, fixed = TRUE))
    key_idx <- grep(key_re, out)
    if (length(key_idx) != 1L) {
      cat(sprintf("  !! could not find unique provenance block for %s\n", key))
      next
    }
    # Walk forward until we hit the next 2-space-indented top-level key
    # (line matching "^  [^ ]") or end of file.
    end_idx <- length(out)
    for (j in (key_idx + 1):length(out)) {
      if (grepl("^  [^ ]", out[j])) { end_idx <- j - 1; break }
    }
    block <- out[(key_idx + 1):end_idx]

    byte_pos  <- grep("^    checksum: sha256:",       block)
    shape_pos <- grep("^    shape_checksum: sha256:", block)

    if (length(byte_pos)  == 1L) block[byte_pos]  <- sprintf("    checksum: %s", new_byte)
    if (length(shape_pos) == 1L) block[shape_pos] <- sprintf("    shape_checksum: %s", new_shape)

    out[(key_idx + 1):end_idx] <- block
    cat(sprintf("  %-50s -> %s | %s\n",
                paste0(basename(dirname(cfg_path)), "/", key),
                substr(new_byte, 8, 19), substr(new_shape, 8, 19)))
  }
  writeLines(out, cfg_path)
}

drifted_files <- c(
  "rules.yaml",
  "parameters_habitat_method.csv",
  "dimensions.csv",
  "parameters_fresh.csv",
  "parameters_habitat_thresholds.csv",
  "overrides/wsg_species_presence.csv",
  "overrides/wsg_species_presence_overlay.csv",
  "presence_groups.csv",
  "overrides/observation_exclusions_link.csv",
  "overrides/observations_link.csv",
  "overrides/crossing_assessments_link.csv",
  "parameters_barrier_rules.csv"
)

for (b in c("bcfishpass", "default", "default_tuned")) {
  cfg_path <- sprintf("inst/extdata/configs/%s/config.yaml", b)
  cat(sprintf("\n[provenance] %s\n", cfg_path))
  update_provenance(cfg_path, drifted_files)
}

cat("\n[verify] re-running lnk_config_verify on each bundle\n")
for (b in c("bcfishpass", "default", "default_tuned")) {
  # Force re-load to pick up updated config.yaml
  cfg <- lnk_config(b)
  v <- lnk_config_verify(cfg)
  drifted_n <- sum(v$byte_drift | v$shape_drift)
  cat(sprintf("  %-12s drifted=%d / %d\n", b, drifted_n, nrow(v)))
}
