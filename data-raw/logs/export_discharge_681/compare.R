# Rows before against after, per group and species, and against the parts of one
# whole export (link#681).
#
# Rscript compare.R <before dir> <after dir> <copy dir> <export root> <out.csv>
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 5L)
con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
part <- function(w, sp) {
  f <- Sys.glob(file.path(a[4], "segment", "config=*", paste0("species=", sp),
                          "part-*.parquet"))
  stopifnot(length(f) == 1L)
  x <- DBI::dbGetQuery(con, sprintf(
    "SELECT * FROM read_parquet('%s', hive_partitioning = false)
      WHERE watershed_group_code = '%s'
      ORDER BY blue_line_key, downstream_route_measure", f, w))
  x
}
bare <- function(x) {
  x <- as.data.frame(lapply(x, as.vector), optional = TRUE)
  rownames(x) <- NULL
  x
}
rows <- lapply(list.files(a[1], pattern = "[.]rds$"), function(f) {
  k <- strsplit(sub("[.]rds$", "", f), "_")[[1]]
  b <- readRDS(file.path(a[1], f))
  side <- if (file.exists(file.path(a[2], f))) a[2] else a[3]
  x <- readRDS(file.path(side, f))
  data.frame(
    wsg = k[1], species = k[2],
    after_from = if (side == a[2]) "source schema" else "scratch copy",
    rows = nrow(b), columns = ncol(b), identical = identical(b, x),
    filled_rows = sum(startsWith(b$mad_m3s_source, "fill"), na.rm = TRUE),
    no_flow_rows = sum(is.na(b$mad_m3s)),
    part_identical = if (side == a[2]) identical(bare(b), bare(part(k[1], k[2]))) else NA)
})
rows <- do.call(rbind, rows)
DBI::dbDisconnect(con, shutdown = TRUE)
write.csv(rows, a[5], row.names = FALSE, na = "")
print(rows)
stopifnot(all(rows$identical), all(rows$part_identical, na.rm = TRUE),
          any(rows$filled_rows > 0))
