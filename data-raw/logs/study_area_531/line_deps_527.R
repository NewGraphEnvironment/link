# The line-rule groups each of #527's 14 failed groups reads, less the 14
# (link#531, Phase 1). Reads FWA only. Run from the repo root:
#   Rscript data-raw/logs/study_area_531/line_deps_527.R
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L, user = "postgres", password = "postgres")
cfg <- lnk_config("default"); loaded <- lnk_load_overrides(cfg)
modelled <- suppressMessages(lnk_wsg_resolve(cfg, loaded, wsgs = NULL))
failed <- c("KAKC","UPET","TSEA","MUSK","PITR","CHES","SAHD","UTRE","LSAL","SALR","MIDR","LNRS","EUCL","EUCH")
ld <- getFromNamespace(".lnk_wsg_line_deps", "link")
out <- do.call(rbind, lapply(failed, function(w) {
  t0 <- proc.time()[["elapsed"]]
  d <- intersect(ld(conn, w), modelled)
  data.frame(wsg = w, n_deps = length(d), outside_14 = paste(setdiff(d, failed), collapse = " "),
             s = round(proc.time()[["elapsed"]] - t0, 1))
}))
write.csv(out, "data-raw/logs/study_area_531/line_deps_527.csv", row.names = FALSE)
cat("union outside the 14:", paste(sort(unique(unlist(strsplit(out$outside_14, " "))))), "\n")
cat("n modelled:", length(modelled), "\n")
