# Rainbow trout range codes ("Provincial Fish Ranges - Generalized",
# WHSE_FISH.FISS_FISH_RANGES_SP) over every BC Liard group (wsg_regions.csv
# code 200.692231), beside the RB cell of bcfishpass's copy of the presence
# table, read without default's overlay (which removes RB in LPRO and UPET).
# Group polygons from local fwapg. Run from the repository root:
# Rscript data-raw/logs/presence_range_515/ranges_liard.R
suppressMessages({
  library(sf)
  library(dplyr)
  library(bcdata)
})
sf_use_s2(FALSE)

reg <- read.csv("inst/extdata/wsg_regions.csv", colClasses = "character")
codes <- reg[grepl("^200\\.692231", reg[[4]]), 1]

con <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                      host = "localhost", port = 5432L,
                      user = "postgres", password = "postgres")
q <- paste0("select watershed_group_code, watershed_group_name, geom ",
            "from whse_basemapping.fwa_watershed_groups_poly ",
            "where watershed_group_code in ('",
            paste(codes, collapse = "','"), "')")
g <- st_read(con, query = q, quiet = TRUE)
DBI::dbDisconnect(con)

# bcdata translates the filter's calls, so the geometry comes from a variable.
bb <- st_as_sfc(st_bbox(g))
r <- local(
  bcdc_query_geodata("WHSE_FISH.FISS_FISH_RANGES_SP") |>
    filter(SPECIES_CODE == "RB", INTERSECTS(bb)) |>
    collect()
)
r <- st_make_valid(st_transform(r, st_crs(g)))

p <- read.csv("inst/extdata/configs/default/overrides/wsg_species_presence.csv",
              colClasses = "character")
names(p) <- tolower(names(p))

share <- function(x, k, a) {
  i <- suppressWarnings(st_intersection(st_union(x), st_geometry(g[k, ])))
  round(sum(as.numeric(st_area(i))) / a, 2)
}
row_k <- function(k) {
  a <- as.numeric(st_area(g[k, ]))
  sh <- vapply(split(r, r$RANGE_CODE), share, numeric(1), k = k, a = a)
  w <- g$watershed_group_code[k]
  data.frame(wsg = w, name = g$watershed_group_name[k],
             rb_cell = p$rb[p$watershed_group_code == w], t(sh))
}
out <- do.call(rbind, lapply(seq_len(nrow(g)), row_k))
out <- out[order(out$wsg), ]
print(out, row.names = FALSE)
write.csv(out, "data-raw/logs/presence_range_515/ranges_liard.csv",
          row.names = FALSE)
