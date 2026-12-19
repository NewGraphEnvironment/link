# tokens, config_hash and (given a DB) barrier_rule_id digest per bundle, from a source tree
a <- commandArgs(TRUE); tree <- a[1]; out <- a[2]
suppressMessages(pkgload::load_all(tree, quiet = TRUE))
root <- system.file("extdata", "configs", package = "link")
b <- sort(basename(dirname(list.files(root, "^config\\.yaml$", recursive = TRUE))), method = "radix")
r <- do.call(rbind, lapply(b, function(x) {
  cfg <- lnk_config(x)
  tok <- tryCatch(paste(lnk_vocabulary_resolve(cfg), collapse = " "), error = function(e) "refused")
  data.frame(bundle = x, tokens = tok, config_hash = link:::.lnk_config_hash(cfg))
}))
write.csv(r, out, row.names = FALSE); print(r)
