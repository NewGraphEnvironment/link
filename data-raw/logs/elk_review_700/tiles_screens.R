#!/usr/bin/env Rscript
# tiles_screens.R — #700: open the review tiles' check page on the Elk River in a
# headless Chrome, five screens on four keys, and hold what the page reads to the review
# set. A copy of data-raw/logs/review_tiles_694/screens.R with other screens; the
# page is that folder's.
#
#   Rscript data-raw/logs/elk_review_700/tiles_screens.R <set dir> <png dir> <out csv> \
#     [<tiles>]
#
# <tiles> is the published directory (s3://fresh-bc/habitat/review_tiles, the
# default), whose two files are opened through addresses signed for 15 minutes,
# or an http address that answers range requests and allows any origin (a CORS
# header, as the page is opened from a file). The signed addresses go in the
# page's fragment and are never printed or written. The PNGs show grades, which
# are private: give a directory outside the checkout.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) >= 3L)
set <- file.path(args[1], "segments.parquet")
png <- normalizePath(args[2], mustWork = TRUE)
tiles <- if (length(args) > 3L) args[4] else "s3://fresh-bc/habitat/review_tiles"
page <- normalizePath("data-raw/logs/review_tiles_694/page.html", mustWork = TRUE)
address <- function(f) {
  if (!startsWith(tiles, "s3://")) return(paste(tiles, f, sep = "/"))
  b <- sub("^s3://([^/]+)/.*$", "\\1", tiles)
  region <- system2("aws", c("s3api", "get-bucket-location", "--bucket", b,
                             "--query", "LocationConstraint", "--output",
                             "text"), stdout = TRUE)
  u <- system2("aws", c("s3", "presign", paste(tiles, f, sep = "/"),
                        "--expires-in", "900", "--region", region), stdout = TRUE)
  stopifnot(length(u) == 1L, startsWith(u, "https://"))
  u
}
# `repeated`: a signed address already holds %xx, and URLencode() otherwise
# returns one unencoded
esc <- function(x) utils::URLencode(x, reserved = TRUE, repeated = TRUE)
at <- sprintf("tiles=%s&keys=%s", esc(address("review.pmtiles")),
              esc(address("keys.json")))

# Fernie, and the river's largest stretch, below Elko.
fernie <- "-115.05,49.52,9.6"
screens <- data.frame(
  screen = c("tuned rule beside default", "spawning, no tuned rule", "spawning, largest stretch",
             "graded", "nothing accessible"),
  rule_id = c("WCT_rear_v1", "WCT_spawn_v1", "WCT_spawn_v1", "BT_rear_v1", "GR_rear_v1"),
  prefix = c("wct_rear_", "wct_spawn_", "wct_spawn_", "bt_rear_", "gr_rear_"),
  place = c("Fernie", "Fernie", "Elko", "Fernie", "Fernie"),
  view = c(fernie, fernie, "-115.13,49.21,11", fernie, fernie))
duck <- DBI::dbConnect(duckdb::duckdb())
q <- function(...) DBI::dbGetQuery(duck, sprintf(...))
b <- chromote::ChromoteSession$new(width = 1440, height = 900)
invisible(b$Page$navigate(paste0("file://", page, "#", at, "&key=BT_rear_v1")))
wait <- function(js, what, secs = 60) {
  end <- Sys.time() + secs
  while (Sys.time() < end) {
    err <- b$Runtime$evaluate("window.pageError || ''")$result$value
    # an address can sit in the message: say only that there was one
    if (nzchar(err)) stop("the page met an error", call. = FALSE)
    if (isTRUE(b$Runtime$evaluate(js)$result$value)) return(invisible())
    Sys.sleep(0.5)
  }
  stop(what, " did not happen in ", secs, " s", call. = FALSE)
}
wait("window.pageReady === true", "loading the page")
out <- list()
for (i in seq_len(nrow(screens))) {
  s <- screens[i, ]
  v <- strsplit(s$view, ",")[[1]]
  b$Runtime$evaluate(sprintf(paste0(
    "window.settled = false; document.getElementById('key').value = '%s'; ",
    "map.jumpTo({center: [%s, %s], zoom: %s}); show('%s'); ",
    "map.once('idle', () => { window.settled = true; })"),
    s$rule_id, v[1], v[2], v[3], s$rule_id))
  wait("window.settled === true", s$screen)
  stopifnot(b$Runtime$evaluate("window.shown")$result$value == s$prefix)
  got <- jsonlite::fromJSON(b$Runtime$evaluate(sprintf(
    "JSON.stringify(readSegments('%s'))", s$prefix))$result$value)
  # a column blank in all of them comes back logical
  for (c in c("grade_class", "no_grade")) got[[c]] <- as.character(got[[c]])
  for (c in setdiff(names(got), c("grade_class", "no_grade")))
    got[[c]] <- as.numeric(got[[c]])
  duckdb::duckdb_register(duck, "got", got, overwrite = TRUE)
  n <- q("SELECT count(*) AS n, count(s.blue_line_key) AS found,
                 count(*) FILTER (WHERE g.habitat_tuned = 1) AS tuned,
                 count(*) FILTER (WHERE g.habitat_default = 1) AS dflt,
                 count(g.grade) AS graded,
                 count(*) FILTER (WHERE s.blue_line_key IS NOT NULL
                   AND g.habitat_tuned IS NOT DISTINCT FROM s.habitat_tuned::INTEGER
                   AND g.habitat_default IS NOT DISTINCT FROM s.habitat_default::INTEGER
                   AND g.stream_branch IS NOT DISTINCT FROM s.stream_branch::INTEGER
                   AND g.grade_class IS NOT DISTINCT FROM s.grade_class
                   AND g.no_grade IS NOT DISTINCT FROM s.no_grade
                   AND (g.grade IS NULL) = (s.grade IS NULL)
                   AND coalesce(abs(g.grade - s.grade) <= 5e-5 + 1e-9, true))
                   AS equal
            FROM got g LEFT JOIN (
              SELECT * FROM read_parquet('%s') WHERE species_code || '_' || stage || '_v1' = '%s') s
              ON s.blue_line_key = g.blue_line_key
             AND abs(s.downstream_route_measure - g.downstream_route_measure) < 1e-6",
         set, s$rule_id)
  out[[i]] <- data.frame(
    screen = s$screen, rule_id = s$rule_id, near = s$place, zoom = v[3],
    segments_read = n$n, equal_to_the_set = n$equal, drawn_by_tuned = n$tuned,
    drawn_by_default = n$dflt, with_a_grade = n$graded)
  f <- file.path(png, sprintf("%d_%s.png", i, s$rule_id))
  writeBin(jsonlite::base64_dec(b$Page$captureScreenshot()$data), f)
}
b$close()
out <- do.call(rbind, out)
write.csv(out, args[3], row.names = FALSE)
print(out)
DBI::dbDisconnect(duck, shutdown = TRUE)
if (any(out$segments_read == 0 | out$equal_to_the_set != out$segments_read))
  quit(status = 1L, save = "no")
