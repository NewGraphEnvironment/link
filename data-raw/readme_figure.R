# README figure: bull trout habitat in the Table River, a Parsnip River
# tributary, under link's `default` config and `default_tuned`, side by side on
# one segmentation.
#
# Reads only the cached vignette artifact (inst/vignette-data/pars_tuned.gpkg,
# made by data-raw/wsg_vignette_data.R), so it needs no database. The colours
# are the vignette's own for this comparison (the gq registry colours a reach
# by the barrier below it, not by habitat).
#
#   Rscript data-raw/readme_figure.R
#
# Writes man/figures/readme-pars.png, published at the README's full width
# (about 700 px on GitHub and the pkgdown home page).

sf::sf_use_s2(FALSE)

gpkg <- "inst/vignette-data/pars_tuned.gpkg"
out  <- "man/figures/readme-pars.png"

basin   <- sf::st_read(gpkg, layer = "basin", quiet = TRUE)
streams <- sf::st_read(gpkg, layer = "streams", quiet = TRUE)
water   <- sf::st_read(gpkg, layer = "waterbodies", quiet = TRUE)

col_sp <- "#d95f02"
col_re <- "#1b9e77"

panel <- function(spawn, rear, title) {
  plot(sf::st_geometry(basin), col = "#f4f1ea", border = "black", lwd = 1.2)
  title(title, line = 0.2, cex.main = 1.1)
  if (nrow(water) > 0L) {
    plot(sf::st_geometry(water), col = "#a3cdb9", border = "#2171B5",
         lwd = 0.3, add = TRUE)
  }
  plot(sf::st_geometry(streams[!spawn & !rear, ]), col = "#cfcfcf", lwd = 0.5,
       add = TRUE)
  plot(sf::st_geometry(streams[rear & !spawn, ]), col = col_re, lwd = 1.6,
       add = TRUE)
  plot(sf::st_geometry(streams[spawn, ]), col = col_sp, lwd = 2.2, add = TRUE)
}

bb <- sf::st_bbox(basin)
asp <- (bb[["ymax"]] - bb[["ymin"]]) / (bb[["xmax"]] - bb[["xmin"]])
# two panels across, each the basin's own shape, plus a title line
png(out, width = 8, height = 4 * asp + 0.45, units = "in", res = 120)
op <- par(mfrow = c(1, 2), mar = c(0.1, 0.1, 1.4, 0.1))
panel(streams$spawn_default, streams$rear_default, "default")
panel(streams$spawn_tuned, streams$rear_tuned, "default_tuned")
legend("bottomright", legend = c("Spawning", "Rearing", "Other streams"),
       col = c(col_sp, col_re, "#cfcfcf"), lwd = c(2.2, 1.6, 0.8), cex = 0.85,
       bty = "n")
# 5 km scale bar in the right panel's empty upper-left corner
x0 <- bb[["xmin"]] + 0.03 * (bb[["xmax"]] - bb[["xmin"]])
y0 <- bb[["ymax"]] - 0.12 * (bb[["ymax"]] - bb[["ymin"]])
segments(x0, y0, x0 + 5000, y0, lwd = 3, lend = 1)
text(x0 + 2500, y0, "5 km", pos = 3, cex = 0.8)
par(op)
dev.off()

message("wrote ", out)
