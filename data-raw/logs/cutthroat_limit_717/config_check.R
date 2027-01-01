# Config checks for link#717: lnk_config_verify(), the four output tokens
# and config_hash of every shipped bundle, read from the tree given (load_all()).
#   R_LIBS=<lib> Rscript data-raw/logs/cutthroat_limit_717/config_check.R <tree> <out.csv>
args <- commandArgs(trailingOnly = TRUE)
tree <- args[1]; out <- args[2]
suppressMessages(pkgload::load_all(tree, quiet = TRUE))
bundles <- sort(basename(list.dirs(file.path(tree, "inst/extdata/configs"),
                                   recursive = FALSE)))
rows <- lapply(bundles, function(b) {
  cfg <- lnk_config(b)
  v <- lnk_config_verify(cfg)
  tok <- tryCatch(
    paste(lnk_vocabulary_resolve(cfg)[c("cut", "acc", "grad", "flow")], collapse = " "),
    error = function(e) paste("refused:", conditionMessage(e)))
  data.frame(bundle = b,
             verify_drift_rows = sum(v$byte_drift | v$shape_drift | v$missing, na.rm = TRUE),
             verify_rows = nrow(v), tokens = tok,
             config_hash = link:::.lnk_config_hash(cfg),
             wct_rear_mad_max = {
               th <- utils::read.csv(cfg$files$parameters_habitat_thresholds$path)
               th$rear_mad_max[th$species_code == "WCT"]
             })
})
res <- do.call(rbind, rows)
utils::write.csv(res, out, row.names = FALSE)
print(res[c("bundle", "verify_drift_rows", "wct_rear_mad_max", "config_hash")], right = FALSE)
