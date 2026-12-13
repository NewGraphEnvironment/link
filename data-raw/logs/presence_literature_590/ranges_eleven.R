# The share of each of #590's eleven cells' groups under each "Provincial Fish
# Ranges - Generalized" range code (WHSE_FISH.FISS_FISH_RANGES_SP, BC public WFS)
# for the species in question; #515's ranges_six.R with the cells changed. Group
# polygons from local fwapg. Run from the repository root:
# Rscript data-raw/logs/presence_literature_590/ranges_eleven.R
suppressMessages({
  library(sf)
  library(dplyr)
  library(bcdata)
})
sf_use_s2(FALSE)

con <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                      host = "localhost", port = 5432L,
                      user = "postgres", password = "postgres")
q <- paste("select watershed_group_code, geom",
           "from whse_basemapping.fwa_watershed_groups_poly",
           "where watershed_group_code in",
           "('OKAN','SIML','ATLL','KUSR','TESR','TUTR','BEAV','LIAR',",
           "'LMUS','ULRD')")
g <- st_read(con, query = q, quiet = TRUE)
DBI::dbDisconnect(con)

cells <- list(OKAN = "ST", SIML = "ST", ATLL = "CH", KUSR = "CH", TESR = "CM",
              TUTR = "ST", BEAV = "CM", LIAR = "CM", LMUS = "CM",
              ULRD = c("CH", "CM"))

share <- function(x, poly, a) {
  i <- suppressWarnings(st_intersection(st_union(x), st_geometry(poly)))
  round(sum(as.numeric(st_area(i))) / a, 3)
}

out <- list()
for (w in names(cells)) {
  poly <- g[g$watershed_group_code == w, ]
  # bcdata translates the filter's calls, so its values come from variables.
  sp <- cells[[w]]
  geom <- st_simplify(st_geometry(poly), dTolerance = 200)
  r <- local(
    bcdc_query_geodata("WHSE_FISH.FISS_FISH_RANGES_SP") |>
      filter(SPECIES_CODE %in% sp, INTERSECTS(geom)) |>
      collect()
  )
  if (nrow(r) == 0) {
    out[[w]] <- data.frame(wsg = w, species = paste(sp, collapse = "/"),
                           range_code = "(none)", share = 0)
    next
  }
  r <- st_make_valid(st_transform(r, st_crs(poly)))
  a <- as.numeric(st_area(poly))
  one <- function(x) {
    data.frame(wsg = w, species = x$SPECIES_CODE[1],
               range_code = x$RANGE_CODE[1], share = share(x, poly, a))
  }
  parts <- split(r, paste(r$SPECIES_CODE, r$RANGE_CODE))
  out[[w]] <- do.call(rbind, lapply(parts, one))
}
res <- do.call(rbind, out)
rownames(res) <- NULL
print(res)
write.csv(res, "data-raw/logs/presence_literature_590/ranges_eleven.csv",
          row.names = FALSE)
