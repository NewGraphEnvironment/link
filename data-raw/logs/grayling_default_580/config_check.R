# Config checks for link#583 (#580, #588): lnk_config_verify() on every shipped
# bundle, output tokens and config_hash per default-family bundle, run against
# the tree given as the first argument (load_all()).
#   Rscript data-raw/logs/grayling_default_580/config_check.R <tree> <out.csv>
args <- commandArgs(trailingOnly = TRUE)
tree <- args[1]; out <- args[2]
suppressMessages(pkgload::load_all(tree, quiet = TRUE))
bundles <- c("bcfishpass", "default", "default_extrabreaks", "default_mad",
             "default_minimal", "default_parent", "default_rearbreaks", "default_tuned")
rows <- lapply(bundles, function(b) {
  cfg <- lnk_config(b)
  v <- lnk_config_verify(cfg)
  drift <- sum(v$byte_drift | v$shape_drift | v$missing, na.rm = TRUE)
  tok <- tryCatch({
    paste(lnk_vocabulary_resolve(cfg)[c("cut", "acc", "grad", "flow")], collapse = " ")
  }, error = function(e) paste("refused:", conditionMessage(e)))
  data.frame(bundle = b, verify_drift_rows = drift, verify_rows = nrow(v), tokens = tok,
             config_hash = link:::.lnk_config_hash(cfg))
})
res <- do.call(rbind, rows)
write.csv(res, out, row.names = FALSE)
print(res, right = FALSE)
