args <- commandArgs(TRUE)
suppressMessages(pkgload::load_all(args[1], quiet = TRUE))
bundles <- basename(list.dirs(file.path(args[1], "inst/extdata/configs"), recursive = FALSE))
out <- lapply(bundles, function(b) {
  cfg <- lnk_config(b)
  tok <- tryCatch({
    v <- suppressMessages(lnk_vocabulary_resolve(cfg, suppressMessages(lnk_load_overrides(cfg))))
    paste(unlist(v[c("cut", "acc", "grad", "flow")]), collapse = " ")
  }, error = function(e) paste("no row:", conditionMessage(e)))
  data.frame(bundle = b, range_mode = cfg$pipeline$habitat_range_mode %||% "(absent)",
             tokens = substr(tok, 1, 80))
})
write.csv(do.call(rbind, out), args[2], row.names = FALSE)
