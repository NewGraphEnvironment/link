suppressMessages({library(sf); library(dplyr); library(bcdata)})
sf_use_s2(FALSE)
con <- DBI::dbConnect(RPostgres::Postgres(), dbname="fwapg", host="localhost", port=5432L, user="postgres", password="postgres")
g <- st_read(con, query = "select watershed_group_code, geom from whse_basemapping.fwa_watershed_groups_poly where watershed_group_code in ('CLRH','DUNC','CRYL','UFRT','TURN','TUTR')", quiet = TRUE)
DBI::dbDisconnect(con)
cells <- list(CRYL="RB", UFRT="RB", TUTR="RB", TURN="ST", CLRH=c("CT","WCT","CCT"), DUNC=c("CT","WCT","CCT"))
out <- list()
for (w in names(cells)) {
  poly <- g[g$watershed_group_code == w, ]
  sp <- cells[[w]]
  geom <- st_simplify(st_geometry(poly), dTolerance = 200)
  r <- local(bcdc_query_geodata("WHSE_FISH.FISS_FISH_RANGES_SP") |>
    filter(SPECIES_CODE %in% sp, INTERSECTS(geom)) |> collect())
  if (nrow(r) == 0) { out[[w]] <- data.frame(wsg=w, species=paste(cells[[w]], collapse="/"), range_code="(none)", share=0); next }
  r <- st_make_valid(st_transform(r, st_crs(poly)))
  a <- as.numeric(st_area(poly))
  s <- do.call(rbind, lapply(split(r, paste(r$SPECIES_CODE, r$RANGE_CODE)), function(x) {
    i <- suppressWarnings(st_intersection(st_union(x), st_geometry(poly)))
    data.frame(wsg=w, species=x$SPECIES_CODE[1], range_code=x$RANGE_CODE[1], share=round(sum(as.numeric(st_area(i)))/a, 3))
  }))
  out[[w]] <- s
}
res <- do.call(rbind, out); rownames(res) <- NULL; print(res)
write.csv(res, "data-raw/logs/presence_range_515/ranges_six.csv", row.names = FALSE)
