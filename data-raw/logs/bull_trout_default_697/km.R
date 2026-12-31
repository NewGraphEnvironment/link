# link#712 (#697): spawning, rearing and accessible km per focal group and
# species at both values, by lnk_rollup_wsg()'s rule (lake connection lines
# apart), on the two bases: score712p_ (PARS) and score712c_ (Columbia).
#   R_LIBS=<lib> Rscript data-raw/logs/bull_trout_default_697/km.R
suppressMessages(pkgload::load_all(quiet = TRUE))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
sets <- list(score712p_ = "PARS",
             score712c_ = c("ELKR", "BULL", "REVL", "UARL", "CLRH", "KOTL"))
cols <- c("accessible_km", "spawning_km", "rearing_km", "rearing_lake_connection_km")
out <- do.call(rbind, lapply(names(sets), function(p) {
  one <- function(v) {
    s <- paste0(p, v)
    sp <- toupper(sub("^streams_habitat_", "", DBI::dbGetQuery(conn, sprintf(
      "SELECT table_name FROM information_schema.tables WHERE table_schema = '%s'
         AND table_name ~ '^streams_habitat_[a-z]{2,3}$'", s))$table_name))
    # one group and species at a time: a species with no row in a group is left out
    do.call(rbind, lapply(sets[[p]], function(w) {
      as.data.frame(lnk_rollup_wsg(conn, aoi = w, species = sort(sp), schema = s))
    }))[c("wsg", "species", cols)]
  }
  m <- merge(one("default_before"), one("default"), by = c("wsg", "species"),
             all = TRUE, suffixes = c("_before", "_after"))
  m
}))
stopifnot(!anyDuplicated(out[c("wsg", "species")]))
for (k in cols) {
  out[[paste0(k, "_change")]] <- round(out[[paste0(k, "_after")]] - out[[paste0(k, "_before")]], 2)
}
out <- out[order(out$wsg, out$species), ]
utils::write.csv(out, "data-raw/logs/bull_trout_default_697/km.csv", row.names = FALSE)
chg <- grep("_change$", names(out), value = TRUE)
moved <- out[rowSums(abs(out[chg]) > 0, na.rm = TRUE) > 0, ]
print(moved[c("wsg", "species", "rearing_km_before", "rearing_km_after", chg)], row.names = FALSE)
other <- moved[moved$species != "BT" | abs(moved$spawning_km_change) > 0 |
                 abs(moved$accessible_km_change) > 0, ]
if (nrow(other) > 0L) stop("something other than BT rearing moved")
cat("only BT rearing moves\n")
DBI::dbDisconnect(conn)
