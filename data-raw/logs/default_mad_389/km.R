# Accessible, spawning and rearing km per species for the five focal groups
# under three bundles, each built into its own schema (link#480, batch 18),
# read by lnk_rollup_wsg()'s default metrics (rearing leaves lake connection
# lines out, #319).
#   R_LIBS=<lib with fresh 0.58.0> Rscript data-raw/logs/default_mad_389/km.R
suppressMessages(pkgload::load_all(quiet = TRUE))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
schemas <- c(default = "zz480_default", default_tuned = "zz480_default_tuned",
             default_mad = "fresh_default_mad")
wsgs <- c("BULK", "ELKR", "LNIC", "MORR", "PARS")
out <- list()
for (b in names(schemas)) {
  for (w in wsgs) {
    sp <- lnk_pipeline_species(lnk_config(b),
                               lnk_load_overrides(lnk_config(b)), w)
    r <- lnk_rollup_wsg(conn, w, sp, schema = schemas[[b]])
    r$bundle <- b
    out[[length(out) + 1L]] <- r
  }
}
DBI::dbDisconnect(conn)
km <- do.call(rbind, out)
cols <- intersect(c("species", "wsg", "bundle", "accessible_km", "spawning_km",
                    "rearing_km"), names(km))
km <- km[order(km$species, km$wsg, match(km$bundle, names(schemas))), cols]
utils::write.csv(km, "data-raw/logs/default_mad_389/km.csv", row.names = FALSE)
print(utils::head(km, 12))
