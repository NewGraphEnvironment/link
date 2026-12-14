# same_seg_lines.R — where KOTL's BT and WCT rearing moved on segments identical in
# both proof states (compare.R's same_seg.csv), and whether each sits on, or joins,
# a line whose segments KO's new cuts split. Run after build.sh, before the drop.
#   R_LIBS=<lib> Rscript data-raw/logs/kokanee_return_516/same_seg_lines.R
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L, user = "postgres", password = "postgres")
q <- function(s) DBI::dbGetQuery(conn, s)
get <- function(sc, sp) q(sprintf("SELECT s.blue_line_key, round(s.downstream_route_measure::numeric,3) drm, round(s.length_metre::numeric,3) len, s.gradient, coalesce(h.rearing,false) r, coalesce(h.spawning,false) sp
  FROM %s.streams s LEFT JOIN %s.streams_habitat_%s h ON h.id_segment=s.id_segment AND h.watershed_group_code=s.watershed_group_code WHERE s.watershed_group_code='KOTL'", sc, sc, sp))
for (sp in c("bt","wct")) {
  a <- get("zz553_main", sp); b <- get("zz553_ship", sp)
  m <- merge(a, b, by = c("blue_line_key","drm","len"), suffixes = c(".a",".b"))
  d <- m[m$r.a != m$r.b, ]
  keyA <- paste(a$blue_line_key, a$drm, a$len); keyB <- paste(b$blue_line_key, b$drm, b$len)
  recut <- unique(c(a$blue_line_key[!keyA %in% keyB], b$blue_line_key[!keyB %in% keyA]))
  cat(sp, "differing:", nrow(d), "on a re-cut line:", sum(d$blue_line_key %in% recut),
      "| main->ship TRUE:", sum(d$r.b), "FALSE:", sum(!d$r.b), "\n")
  # rearing km per line among differing lines, and the line's re-cut segments' rearing
  for (l in unique(d$blue_line_key)) {
    na <- a[a$blue_line_key == l & !keyA %in% keyB, ]; nb <- b[b$blue_line_key == l & !keyB %in% keyA, ]
    cat("  line", l, "differ", sum(d$blue_line_key==l), "recut main", nrow(na), "ship", nrow(nb),
        "rear km recut main", round(sum(na$len[na$r])/1000,3), "ship", round(sum(nb$len[nb$r])/1000,3), "\n")
  }
}
lines <- c(356462323, 356462521, 356542002, 356460074)
a <- q("SELECT DISTINCT blue_line_key, wscode_ltree::text w FROM zz553_main.streams WHERE watershed_group_code='KOTL'")
keyset <- function(sc) q(sprintf("SELECT blue_line_key, round(downstream_route_measure::numeric,3) drm, round(length_metre::numeric,3) len FROM %s.streams WHERE watershed_group_code='KOTL'", sc))
A <- keyset("zz553_main"); B <- keyset("zz553_ship")
kA <- paste(A$blue_line_key,A$drm,A$len); kB <- paste(B$blue_line_key,B$drm,B$len)
recut <- unique(c(A$blue_line_key[!kA %in% kB], B$blue_line_key[!kB %in% kA]))
rw <- unique(a$w[a$blue_line_key %in% recut])
for (l in lines) {
  w <- unique(a$w[a$blue_line_key == l])
  par <- sub("\\.[^.]*$", "", w)
  near <- rw[rw == par | sub("\\.[^.]*$", "", rw) == w]
  cat(l, w, "parent or child recut lines:", length(near), "\n")
}
