#!/usr/bin/env Rscript
# compare.R — #730's verdict: moving fresh from 0.62.0 to 0.68.1 moves no
# persisted output. Stops on anything outside that:
#   1. a build that did not end with exit 0, or was stamped with another link
#      commit or fresh version than its arm's;
#   2. a pair of builds that read different inputs (log_input);
#   3. a table, group, row count, column count, digest or log column that
#      differs between the arms;
#   4. a path the new fresh changed that the after builds did not exercise
#      (exercised.csv, one count a row, each above 0). Two of them show only
#      that the path had something to work on, not what it did: the
#      known-spawning trigger's input, and the log's discharge_fill flag;
#   5. a planted change the digest does not see, or sees in another table.
# Writes compare.csv, log_compare.csv, inputs.csv, exercised.csv, planted.csv
# and builds.csv beside it.
#
# Usage (from the repo root): Rscript data-raw/logs/fresh_pin_730/compare.R
dir <- "data-raw/logs/fresh_pin_730"
source(file.path(dir, "digest.R"))
want <- list(before = c(link = "dcf443449eaeb45651c0c9ca74caf75815cf0d71", fresh = "0.62.0",
                        sha = "3ad8dea66737e5de329fa9515d487875cd78a446"),
             after = c(link = "ef5620920e9fb1a1ceabd5ec92c67acca8c1481a", fresh = "0.68.1",
                       sha = "958b6f938d62a822fd68b29e9b2378fdaa7fc6b8"))
cases <- data.frame(
  config = c("default", "default_minimal", "default", "default", "default_mad",
             "default_tuned", "bcfishpass"),
  wsg = c("ADMS", "ADMS", "BABL", "KOTL", "BULK", "MORR", "MORR"))
schema_of <- function(step, i) {
  sprintf("fresh_pin730_%s_%s_%s", step, cases$config[i], tolower(cases$wsg[i]))
}
write <- function(d, f) utils::write.csv(d, file.path(dir, f), row.names = FALSE)
halt <- function(...) stop(..., call. = FALSE)
connect <- function() {
  DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg", host = "localhost",
                 port = 5432L, user = "postgres", password = "postgres")
}
conn <- connect()
q <- function(sql) DBI::dbGetQuery(conn, sql)

# 1. Every build ended, at its arm's code.
st <- utils::read.delim(file.path(dir, "status.tsv"), stringsAsFactors = FALSE)
for (step in names(want)) for (i in seq_len(nrow(cases))) {
  r <- st[st$step == step & st$config == cases$config[i] & st$wsg == cases$wsg[i], ]
  if (!nrow(r) || r$exit[nrow(r)] != 0L) {
    halt(step, " ", cases$config[i], " ", cases$wsg[i], ": no successful build")
  }
  l <- q(sprintf("SELECT link_sha, link_dirty, fresh_version, fresh_sha, config_name,
                         watershed_group_code AS wsg
                    FROM %s.log WHERE date_end IS NOT NULL
                   ORDER BY date_start DESC LIMIT 1", schema_of(step, i)))
  w <- want[[step]]
  if (!identical(unname(unlist(l[c("link_sha", "fresh_version", "fresh_sha")])),
                 unname(w)) || !isFALSE(l$link_dirty) ||
      l$config_name != cases$config[i] || l$wsg != cases$wsg[i]) {
    halt(schema_of(step, i), " is stamped with other code: ", paste(unlist(l), collapse = " "))
  }
}

# 2. Both builds of a pair read the same inputs.
input_cols <- "table_name, source, source_at::text, artifact_url, artifact_version_id,
  artifact_etag, artifact_content_md5, table_comment, row_count::text"
inputs <- do.call(rbind, lapply(seq_len(nrow(cases)), function(i) {
  rd <- function(step) q(sprintf(
    "SELECT %1$s FROM %2$s.log_input JOIN (SELECT run_id FROM %2$s.log
      WHERE date_end IS NOT NULL ORDER BY date_start DESC LIMIT 1) l USING (run_id)
      ORDER BY table_name", input_cols, schema_of(step, i)))
  b <- rd("before")
  a <- rd("after")
  if (!nrow(b) || !identical(b, a)) {
    halt(cases$config[i], " ", cases$wsg[i], ": the two builds read different inputs; build the pair again")
  }
  data.frame(cases[i, ], inputs = nrow(b), same = TRUE)
}))
write(inputs, "inputs.csv")

# 3. Digests and log columns. A connection per schema, four at a time.
n_case <- nrow(cases)
jobs <- expand.grid(i = seq_len(n_case), step = names(want), stringsAsFactors = FALSE)
cl <- parallel::makePSOCKcluster(4L)
res <- tryCatch(parallel::clusterApplyLB(
  cl, lapply(seq_len(nrow(jobs)), function(j) schema_of(jobs$step[j], jobs$i[j])),
  function(schema, digest_r) {
    source(digest_r)
    con <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg", host = "localhost",
                          port = 5432L, user = "postgres", password = "postgres")
    on.exit(DBI::dbDisconnect(con))
    list(tables = digest_tables(con, schema), log = log_facts(con, schema))
  }, normalizePath(file.path(dir, "digest.R"))),
  finally = parallel::stopCluster(cl))
got <- function(step, i) res[[which(jobs$step == step & jobs$i == i)]]
pair <- function(b, a, by, i, what) {
  k <- function(d) do.call(paste, d[by])
  if (!setequal(k(b), k(a))) {
    halt(cases$config[i], " ", cases$wsg[i], ": ", what, " in one arm only: ",
         paste(c(setdiff(k(b), k(a)), setdiff(k(a), k(b))), collapse = "; "))
  }
  cbind(cases[rep(i, nrow(b)), ], merge(b, a, by = by, suffixes = c("_before", "_after")),
        row.names = NULL)
}
tab <- do.call(rbind, lapply(seq_len(n_case), function(i) {
  pair(got("before", i)$tables, got("after", i)$tables, c("table", "grp"), i, "table or group")
}))
tab$same <- tab$n_before == tab$n_after & tab$shape_before == tab$shape_after &
  tab$md5_before == tab$md5_after
write(tab, "compare.csv")
lg <- do.call(rbind, lapply(seq_len(n_case), function(i) {
  pair(got("before", i)$log, got("after", i)$log, "key", i, "log column")
}))
lg$same <- mapply(identical, lg$value_before, lg$value_after)
write(lg, "log_compare.csv")
if (!all(tab$same) || !all(lg$same)) {
  print(tab[!tab$same, ], row.names = FALSE)
  print(lg[!lg$same, ], row.names = FALSE)
  halt(sum(!tab$same), " table digests and ", sum(!lg$same), " log columns moved")
}

# 4. What the after builds exercised.
s <- function(config, wsg) schema_of("after", which(cases$config == config & cases$wsg == wsg))
n <- function(sql) q(sprintf("SELECT count(*)::int AS n FROM (%s) x", sql))$n
hab <- function(sc, sp) sprintf(
  "%1$s.streams st JOIN %1$s.streams_habitat_%2$s h USING (id_segment, watershed_group_code)", sc, sp)
ex <- NULL
add <- function(path, config, wsg, what, count) {
  ex <<- rbind(ex, data.frame(path = path, config = config, wsg = wsg, what = what, n = count))
}
# The log names the bundle's pairs whatever the group's species, and the walk
# runs only for a species that reads one: KOTL has no chinook, so none there.
readers <- list(default_tuned = c("BT", "CH", "CO", "ST"))
no_reader <- "near river, no species here reads the pair"
for (i in seq_len(n_case)) {
  sc <- schema_of("after", i)
  l <- q(sprintf("SELECT near_river, array_to_string(species, ',') AS species
                    FROM %s.log WHERE date_end IS NOT NULL
                   ORDER BY date_start DESC LIMIT 1", sc))
  pairs <- l$near_river
  if (is.na(pairs)) halt(sc, ": log.near_river is NULL")
  reads <- readers[[cases$config[i]]]
  if (is.null(reads)) reads <- "CH"
  walked <- any(reads %in% strsplit(l$species, ",", fixed = TRUE)[[1]])
  for (p in setdiff(strsplit(pairs, ";", fixed = TRUE)[[1]], "")) {
    v <- strsplit(p, ":", fixed = TRUE)[[1]]
    add(if (walked) "near river, walked" else no_reader, cases$config[i], cases$wsg[i], p, n(sprintf(
      "SELECT 1 FROM %s.streams_near_river WHERE measure = '%s' AND threshold = %s AND distance_max = %s",
      sc, v[1], v[2], v[3])))
  }
  add("lake rearing", cases$config[i], cases$wsg[i], "segments, any species", sum(vapply(
    q(sprintf("SELECT table_name t FROM information_schema.tables WHERE table_schema = '%s'
                AND table_type = 'BASE TABLE' AND table_name LIKE 'streams\\_habitat\\_%%'", sc))$t,
    function(t) n(sprintf("SELECT 1 FROM %s.%s WHERE lake_rearing", sc, t)), 1L)))
  add("wetland rearing", cases$config[i], cases$wsg[i], "segments, any species", sum(vapply(
    q(sprintf("SELECT table_name t FROM information_schema.tables WHERE table_schema = '%s'
                AND table_type = 'BASE TABLE' AND table_name LIKE 'streams\\_habitat\\_%%'", sc))$t,
    function(t) n(sprintf("SELECT 1 FROM %s.%s WHERE wetland_rearing", sc, t)), 1L)))
}
sc <- s("default", "ADMS")
add("near river, used", "default", "ADMS",
    "chinook rearing on through-wetland lines under 1.5 m or of no width, within the pair's distance",
    n(sprintf("SELECT DISTINCT st.id_segment FROM %s
                 JOIN %s.streams_near_river nr USING (id_segment, watershed_group_code)
                WHERE h.rearing AND st.edge_type IN (1050, 1150)
                  AND (st.channel_width IS NULL OR st.channel_width < 1.5)
                  AND nr.measure = 'channel_width' AND nr.dist_m <= nr.distance_max",
              hab(sc, "ch"), sc)))
for (z in list(c("ADMS", "sk"), c("BABL", "sk"), c("BABL", "ko"), c("KOTL", "ko"))) {
  add("connected spawning", "default", z[1], paste(toupper(z[2]), "spawning segments"),
      n(sprintf("SELECT 1 FROM %s WHERE h.spawning", hab(s("default", z[1]), z[2]))))
}
# known habitat: the bundle's file, matched by contain_round as the bundles do
known <- function(config) {
  b <- if (config == "bcfishpass") config else "default"
  k <- utils::read.csv(file.path("inst/extdata/configs", b,
                                 "overrides/user_habitat_classification.csv"),
                       stringsAsFactors = FALSE)
  k[c("spawning", "rearing")] <- lapply(k[c("spawning", "rearing")], function(v) {
    tolower(trimws(as.character(v))) %in% c("1", "t", "true")
  })
  k
}
DBI::dbWriteTable(conn, "k730", cbind(set = "default", known("default")), temporary = TRUE)
DBI::dbAppendTable(conn, "k730", cbind(set = "bcfishpass", known("bcfishpass")))
in_range <- "k.blue_line_key = st.blue_line_key
  AND round(st.downstream_route_measure::numeric) >= round(k.downstream_route_measure::numeric)
  AND round(st.upstream_route_measure::numeric) <= round(k.upstream_route_measure::numeric)"
for (z in list(c("default", "ADMS"), c("default", "BABL"), c("default_mad", "BULK"))) {
  sc <- s(z[1], z[2])
  sp <- q(sprintf("SELECT unnest(species) sp FROM %s.log WHERE date_end IS NOT NULL", sc))$sp
  add("known habitat, overlaid", z[1], z[2], "segments TRUE inside a known range, any species",
      sum(vapply(tolower(sp), function(p) n(sprintf(
        "SELECT DISTINCT st.id_segment FROM %s JOIN k730 k ON %s
          WHERE k.set = 'default' AND k.species_code = '%s'
            AND ((k.spawning AND h.spawning) OR (k.rearing AND h.rearing))",
        hab(sc, p), in_range, toupper(p))), 1L)))
}
sc <- s("bcfishpass", "MORR")
for (p in c("ch", "co", "st")) {
  add("known-spawning trigger, given", "bcfishpass", "MORR",
      paste(toupper(p), "segments in a known spawning range, not modelled as spawning"),
      n(sprintf("SELECT DISTINCT st.id_segment FROM %s JOIN k730 k ON %s
                  WHERE k.set = 'bcfishpass' AND k.species_code = '%s' AND k.spawning
                    AND h.spawning IS NOT TRUE", hab(sc, p), in_range, toupper(p))))
}
add("order-1 exception", "bcfishpass", "MORR",
    "CH rearing on order-1 stream lines under 1.5 m wide, parent order 5 or more",
    n(sprintf("SELECT 1 FROM %s WHERE h.rearing AND st.stream_order = 1
                 AND st.stream_order_parent >= 5 AND st.channel_width < 1.5
                 AND st.edge_type IN (1000, 1100, 2000, 2300)", hab(sc, "ch"))))
fill <- q(sprintf("SELECT discharge_fill, discharge_source FROM %s.log WHERE date_end IS NOT NULL",
                  s("default_mad", "BULK")))
add("filled discharge, on", "default_mad", "BULK", "log.discharge_fill TRUE, from wet",
    as.integer(isTRUE(fill$discharge_fill) && identical(fill$discharge_source, "wet")))
write(ex, "exercised.csv")
print(ex, row.names = FALSE)
# lake and wetland rearing have to be exercised somewhere, not in every build
one <- ex$path %in% c("lake rearing", "wetland rearing")
bad <- c(which(ex$n < 1 & !one & ex$path != no_reader),
         if (!any(ex$path == "near river, walked")) 1L,
         if (sum(ex$n[ex$path == "lake rearing"]) < 1) which(ex$path == "lake rearing"),
         if (sum(ex$n[ex$path == "wetland rearing"]) < 1) which(ex$path == "wetland rearing"))
if (length(bad)) halt("not exercised: ", paste(unique(ex$path[bad]), collapse = "; "))

# 5. A planted change is seen, in its table alone, and rolled back. And two
# bundles that differ give digests that differ.
sc <- s("default", "ADMS")
base <- got("after", 1L)$tables
DBI::dbBegin(conn)
planted <- tryCatch({
  k <- DBI::dbExecute(conn, sprintf(
    "UPDATE %1$s.streams_habitat_ch SET rearing = NOT rearing WHERE id_segment =
       (SELECT min(id_segment) FROM %1$s.streams_habitat_ch WHERE rearing)", sc))
  if (k != 1L) halt("the planted change touched ", k, " rows")
  digest_tables(conn, sc)
}, finally = DBI::dbRollback(conn))
stopifnot(identical(planted$table, base$table))
seen <- planted$table[planted$md5 != base$md5]
if (!identical(seen, "streams_habitat_ch")) {
  halt("the planted change was seen in: ", paste(seen, collapse = ", "))
}
if (!identical(digest_tables(conn, sc), base)) halt("the planted change was not rolled back")
mini <- merge(base, got("after", 2L)$tables, by = c("table", "grp"))
differ <- mini$table[mini$md5.x != mini$md5.y]
if (!"streams" %in% differ) halt("default and default_minimal digest alike in ADMS")
write(data.frame(check = c("one chinook rearing flag turned over in ADMS default",
                           "default against default_minimal in ADMS"),
                 tables_that_differ = c(paste(seen, collapse = " "), paste(differ, collapse = " "))),
      "planted.csv")
DBI::dbDisconnect(conn)

ok <- st[st$exit == 0L, ]
tm <- function(x) as.POSIXct(x, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
ok$minutes <- round(as.numeric(difftime(tm(ok$end_utc), tm(ok$start_utc), units = "mins")), 2)
write(ok[, c("step", "config", "wsg", "start_utc", "end_utc", "minutes",
             "load_start", "load_end")], "builds.csv")
message(sprintf("[compare] %d builds an arm: %d table digests (%d with rows) identical, and %d log columns in each pair",
                n_case, nrow(tab), sum(tab$n_after > 0), length(unique(lg$key))))
