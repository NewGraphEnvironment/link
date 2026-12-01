# For three focal sets, the outlet closure, the groups the line rule adds
# transitively (and at one level), and the seconds (link#531, Phase 4).
# Reads FWA only. Run from the repo root:
#   Rscript data-raw/logs/study_area_531/closure_line_rule.R
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
cfg <- lnk_config("default"); loaded <- lnk_load_overrides(cfg)
modelled <- suppressMessages(lnk_wsg_resolve(cfg, loaded, wsgs = NULL))
ld <- getFromNamespace(".lnk_wsg_line_deps", "link")
sets <- list(
  FINA = "FINA",
  `PARS+BULK` = c("PARS", "BULK"),
  `527_14` = c("KAKC","UPET","TSEA","MUSK","PITR","CHES","SAHD","UTRE",
               "LSAL","SALR","MIDR","LNRS","EUCL","EUCH"))
cache <- list()
deps_of <- function(w) {
  if (is.null(cache[[w]])) cache[[w]] <<- intersect(ld(conn, w), modelled)
  cache[[w]]
}
rows <- lapply(names(sets), function(nm) {
  t0 <- proc.time()[["elapsed"]]
  clo <- suppressMessages(lnk_wsg_resolve(cfg, loaded, wsgs = sets[[nm]], expand = TRUE))
  t_clo <- proc.time()[["elapsed"]] - t0
  one <- setdiff(unique(unlist(lapply(clo, deps_of))), clo)
  t1 <- proc.time()[["elapsed"]]
  s <- clo; frontier <- clo
  while (length(frontier)) {
    add <- setdiff(unique(unlist(lapply(frontier, deps_of))), s)
    s <- c(s, add); frontier <- add
  }
  data.frame(set = nm, n_focal = length(sets[[nm]]), n_closure = length(clo),
             n_add_one_level = length(one), n_transitive = length(s),
             s_closure = round(t_clo, 1),
             s_line_rule = round(proc.time()[["elapsed"]] - t1, 1),
             added_one_level = paste(sort(one), collapse = " "))
})
out <- do.call(rbind, rows)
write.csv(out, "data-raw/logs/study_area_531/closure_line_rule.csv", row.names = FALSE)
print(out[, 1:7])
