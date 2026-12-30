# measure.R — what an outlet-drop scenario's crossing rules change against the
# bundle it extends, on BULK and MORR (link#711), read from two persisted
# builds. #630's measure.R, taking the two configs' names. Run it once per pair:
# default with default_xing, default_tuned with default_tuned_xing.
#
#   same.csv       rows of one build with no equal row in the other, each way,
#                  per table and column set, over every group both builds
#                  modelled (`modelled`) or both hold (`held`): 0 but for
#                  PSCIS crossings, the marks they set and the second token
#   expected.csv   PSCIS barriers in each build against the set worked out here
#                  from the assessment, its status and the correction, over the
#                  groups both modelled
#   marks.csv      has_barriers_pscis_dnstr in each build against the PSCIS
#                  barriers it holds, worked out here per BULK and MORR segment
#                  with fwa_downstream()
#   crossings.csv  PSCIS crossings that leave or join the barrier set, one row
#                  each, with the drop, status and correction behind it, over
#                  the groups both modelled
#   crossings_reason.csv  the crossings placed on main flow, counted by group,
#                  what decides each, and whether each build holds it (the
#                  crossing layer also holds those on side channels, which are
#                  in no build's barriers)
#   tokens_km.csv  km per species, habitat and barrier token under each config;
#                  `rearing` leaves lake connection lines out, as link's
#                  rearing_km does (#319), and `rearing_lake_connection` holds
#                  them
#   tokens_moved.csv  segments and accessible km by token under each config
#   log.csv        the newest build of each group
#
# Exits 1 when a compared table differs in anything but PSCIS barriers, the
# marks they set and the mapping code's second token; when a build's PSCIS
# barriers are not the expected set; when a PSCIS mark does not follow from
# them, or a group's recompute did not finish after its model; or when the
# groups were not built clean at one commit with the same tokens. The log tables
# are not compared. The tuned pair modelled BULK and MORR alone and holds the
# seven groups they read as seeded rows, so those are compared in barriers and
# their overrides only.
#
# From the repository root:
#   Rscript data-raw/logs/crossing_rule_711/measure.R \
#     <config>:<schema> <scenario config>:<schema> <out dir>

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 3L, dir.exists(a[3]),
          grepl("^[a-z0-9_]+:[a-z0-9_]+$", a[1:2]))
pair <- strsplit(a[1:2], ":", fixed = TRUE)
cf_base <- pair[[1]][1]
cf_scen <- pair[[2]][1]
base <- pair[[1]][2]
scen <- pair[[2]][2]
out <- a[3]
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L, user = "postgres",
                       password = "postgres", bigint = "numeric")
on.exit(DBI::dbDisconnect(conn))
pkgload::load_all(".", quiet = TRUE)   # link's own lake-connection predicate
q <- function(...) DBI::dbGetQuery(conn, sprintf(...))
wr <- function(x, f) utils::write.csv(x, file.path(out, f), row.names = FALSE,
                                      na = "")
w2 <- "watershed_group_code IN ('BULK','MORR')"
fail <- character(0)

# ---- the groups both modelled, finished, clean and at one commit ------------
lg <- q("SELECT * FROM (
   SELECT DISTINCT ON (s, watershed_group_code) *
     FROM (SELECT '%1$s' AS s, watershed_group_code, config_name, config_hash,
                  link_sha, link_dirty, fresh_sha, date_start, date_end,
                  token_cut, token_acc, token_grad, token_flow
             FROM %1$s.log
           UNION ALL
           SELECT '%2$s', watershed_group_code, config_name, config_hash,
                  link_sha, link_dirty, fresh_sha, date_start, date_end,
                  token_cut, token_acc, token_grad, token_flow
             FROM %2$s.log) l
    ORDER BY s, watershed_group_code, date_start DESC) n
  ORDER BY s, watershed_group_code", base, scen)
wr(lg, "log.csv")
modelled <- intersect(lg$watershed_group_code[lg$s == base],
                      lg$watershed_group_code[lg$s == scen])
stopifnot(c("BULK", "MORR") %in% modelled)
if (anyNA(lg$date_end) || any(lg$link_dirty) ||
      length(unique(lg$link_sha)) != 1L || length(unique(lg$fresh_sha)) != 1L) {
  fail <- c(fail, "a group unfinished, dirty or at another commit")
}
if (nrow(unique(lg[, grep("^token_", names(lg))])) != 1L) fail <- c(fail, "tokens")
if (!all(lg$config_name == ifelse(lg$s == base, cf_base, cf_scen))) {
  fail <- c(fail, "a group built under another config than named")
}
held <- q("SELECT DISTINCT watershed_group_code AS w FROM %s.barriers
           INTERSECT SELECT DISTINCT watershed_group_code FROM %s.barriers",
          base, scen)$w
# what each schema should hold: the groups it modelled and those seeded into it
owned <- function(s) union(
  lg$watershed_group_code[lg$s == s],
  if (nrow(q("SELECT 1 FROM pg_tables WHERE schemaname = '%s'
               AND tablename = 'log_downstream_load'", s)) > 0L) {
    q("SELECT DISTINCT watershed_group_code AS w FROM %s.log_downstream_load", s)$w
  })
if (!setequal(owned(base), owned(scen)) || !setequal(held, owned(scen))) {
  fail <- c(fail, "the two do not hold the same groups")
}
rc <- q("SELECT l.s, l.watershed_group_code FROM (
   SELECT '%1$s' AS s, watershed_group_code, max(date_end) AS model_end
     FROM %1$s.log GROUP BY 2
   UNION ALL SELECT '%2$s', watershed_group_code, max(date_end)
     FROM %2$s.log GROUP BY 2) l
  WHERE NOT EXISTS (
    SELECT 1 FROM (SELECT '%1$s' AS s, watershed_group_code, date_start, date_end
                     FROM %1$s.log_recompute
                   UNION ALL SELECT '%2$s', watershed_group_code, date_start, date_end
                     FROM %2$s.log_recompute) r
     WHERE r.s = l.s AND r.watershed_group_code = l.watershed_group_code
       AND r.date_end IS NOT NULL AND r.date_start >= l.model_end)", base, scen)
if (nrow(rc) > 0L) {
  fail <- c(fail, paste("not recomputed after its model:",
                        paste(rc$s, rc$watershed_group_code, collapse = ", ")))
}
in_set <- function(x) sprintf("watershed_group_code IN (%s)",
                              paste(sprintf("'%s'", x), collapse = ","))
wm <- in_set(modelled)
wh <- in_set(held)

# ---- what must not move -----------------------------------------------------
cols <- function(schema, t) {
  q("SELECT column_name FROM information_schema.columns
      WHERE table_schema = '%s' AND table_name = '%s'
      ORDER BY ordinal_position", schema, t)$column_name
}
same <- list()
# rows of one with no equal row in the other; EXCEPT ALL keeps duplicates
compare <- function(what, table, sel, where = wm) {
  n <- q("SELECT (SELECT count(*) FROM %2$s.%1$s WHERE %4$s) AS n_base,
                 (SELECT count(*) FROM %3$s.%1$s WHERE %4$s) AS n_scenario,
                 (SELECT count(*) FROM (
                    SELECT %5$s FROM %2$s.%1$s WHERE %4$s EXCEPT ALL
                    SELECT %5$s FROM %3$s.%1$s WHERE %4$s) x) AS base_only,
                 (SELECT count(*) FROM (
                    SELECT %5$s FROM %3$s.%1$s WHERE %4$s EXCEPT ALL
                    SELECT %5$s FROM %2$s.%1$s WHERE %4$s) x) AS scenario_only",
         table, base, scen, where, sel)
  if (n$n_base == 0) stop(what, ": no rows in ", base, ".", table)
  same[[length(same) + 1L]] <<- cbind(
    what = what, groups = if (where == wm) "modelled" else "held", n)
  invisible(n$base_only + n$scenario_only)
}
must <- function(what, ...) {
  if (compare(what, ...) > 0) fail <<- c(fail, what)
  invisible()
}
quoted <- function(x) paste(sprintf('"%s"', x), collapse = ", ")

sc <- cols(base, "streams")
must("segments", "streams",
     sub('"geom"', "md5(ST_AsEWKB(geom)) AS geom", quoted(sc), fixed = TRUE))
hab <- q("SELECT table_name FROM information_schema.tables
           WHERE table_schema = '%s' AND table_name LIKE 'streams\\_habitat\\_%%'
             AND table_type = 'BASE TABLE' ORDER BY 1", base)$table_name
hab <- Filter(function(t) q("SELECT count(*) AS n FROM %s.%s WHERE %s",
                            base, t, wm)$n > 0, hab)
for (t in hab) must(t, t, quoted(cols(base, t)))
ac <- cols(base, "streams_access")
marks <- c("has_barriers_anthropogenic_dnstr", "has_barriers_pscis_dnstr",
           "has_barriers_dams_dnstr", "has_barriers_remediations_dnstr",
           "dam_dnstr_ind", "remediated_dnstr_ind")
stopifnot(marks %in% ac)
must("access, every species", "streams_access", quoted(setdiff(ac, marks)))
# a dam is no PSCIS crossing, so its own mark must not move either
for (m in marks) {
  f <- if (m == "has_barriers_dams_dnstr") must else compare
  f(paste("mark:", m), "streams_access",
    quoted(c("id_segment", "watershed_group_code", m)))
}
mc <- setdiff(cols(base, "streams_mapping_code"),
              c("id_segment", "watershed_group_code"))
tok <- function(i) {
  paste(c("id_segment", "watershed_group_code",
          sprintf("split_part(%s, ';', %d) AS %s", mc, i, mc)), collapse = ", ")
}
must("mapping code, first token", "streams_mapping_code", tok(1L))
must("mapping code, third token", "streams_mapping_code", tok(3L))
compare("mapping code, second token (the barrier)", "streams_mapping_code", tok(2L))
bc <- sub('"geom"', "md5(ST_AsEWKB(geom)) AS geom",
          quoted(cols(base, "barriers")), fixed = TRUE)
must("barriers other than PSCIS crossings", "barriers", bc,
     paste(wh, "AND barrier_source <> 'PSCIS'"))
compare("barriers, PSCIS crossings", "barriers", bc,
        paste(wh, "AND barrier_source = 'PSCIS'"))
must("barrier lifts", "barrier_overrides",
     quoted(cols(base, "barrier_overrides")), wh)
for (t in c("barrier_override_evidence", "pscis", "streams_near_river")) {
  must(t, t, quoted(cols(base, t)))
}
same <- do.call(rbind, same)
wr(same, "same.csv")

# ---- crossings that change --------------------------------------------------
fixes <- utils::read.csv(file.path(
  "inst/extdata/configs/default/overrides/user_pscis_barrier_status.csv"),
  stringsAsFactors = FALSE)
fixes <- data.frame(id_barrier = as.character(fixes$stream_crossing_id),
                    watershed_group_code = fixes$watershed_group_code,
                    correction = fixes$user_barrier_status)
stopifnot(!anyDuplicated(fixes$id_barrier), !anyNA(fixes$correction))
# no field assessment of ours yet; with one, the expected set below must read it
stopifnot(nrow(utils::read.csv(file.path(
  "inst/extdata/configs/default/overrides/crossing_assessments_link.csv"))) == 0L)
# every PSCIS crossing the build placed on a main line, with what the rules read
x <- q("SELECT DISTINCT p.stream_crossing_id::text AS id_barrier,
               p.watershed_group_code, v.outlet_drop,
               v.current_barrier_result_code AS result,
               v.current_pscis_status AS status
          FROM %s.pscis p
          JOIN whse_fish.pscis_assessment_svw v USING (stream_crossing_id)
         WHERE p.%s
           AND EXISTS (SELECT 1 FROM %s.streams s
                        WHERE s.blue_line_key = p.blue_line_key
                          AND s.watershed_key = s.blue_line_key)", scen, wm, scen)
# a build applies a correction in the group its row names
x <- merge(x, fixes, by = c("id_barrier", "watershed_group_code"), all.x = TRUE)
bars <- c("BARRIER", "POTENTIAL")
x$status_says <- ifelse(is.na(x$correction), x$result, x$correction) %in% bars
x$reason <- ifelse(!is.na(x$correction), "status_corrected",
            ifelse(is.na(x$outlet_drop), "status_unmeasured",
            ifelse(x$status %in% c("ASSESSED", "DESIGN"), "outlet_drop",
                   "remediated")))
x$drop_says <- ifelse(x$reason == "outlet_drop", x$outlet_drop >= 0.5,
               ifelse(x$reason == "remediated", FALSE, x$status_says))
pb <- function(s) q("SELECT DISTINCT id_barrier FROM %s.barriers
   WHERE %s AND barrier_source = 'PSCIS'", s, wm)$id_barrier
x$in_base <- x$id_barrier %in% pb(base)
x$in_scenario <- x$id_barrier %in% pb(scen)
stray <- setdiff(c(pb(base), pb(scen)), x$id_barrier)
expected <- rbind(
  data.frame(config = cf_base, expected = sum(x$status_says),
             persisted = sum(x$in_base),
             differ = sum(x$status_says != x$in_base)),
  data.frame(config = cf_scen, expected = sum(x$drop_says),
             persisted = sum(x$in_scenario),
             differ = sum(x$drop_says != x$in_scenario)))
wr(expected, "expected.csv")
wr(x[x$status_says != x$in_base | x$drop_says != x$in_scenario, ],
   "expected_differ.csv")
if (length(stray) > 0L) fail <- c(fail, paste(length(stray), "barriers on no placed crossing"))
if (any(expected$differ > 0L)) fail <- c(fail, "PSCIS barriers are not the expected set")
ch <- x[x$in_base != x$in_scenario, ]
ch$change <- ifelse(ch$in_scenario, "joins", "leaves")
ch <- ch[order(ch$watershed_group_code, as.numeric(ch$id_barrier)), ]
wr(ch[, c("id_barrier", "watershed_group_code", "change", "outlet_drop",
          "result", "status", "correction", "reason")], "crossings.csv")
k <- stats::aggregate(id_barrier ~ watershed_group_code + reason + in_base + in_scenario,
                      x, length)
names(k)[5] <- "crossings"
wr(k[order(k$watershed_group_code, k$reason, k$in_base, k$in_scenario), ],
   "crossings_reason.csv")

# ---- the marks follow from the persisted barriers ----------------------------
mark <- function(schema) q("WITH b AS MATERIALIZED (
    SELECT DISTINCT blue_line_key, downstream_route_measure, wscode_ltree,
                    localcode_ltree
      FROM %1$s.barriers WHERE %2$s AND barrier_source = 'PSCIS')
  SELECT count(*) AS segments, count(*) FILTER (WHERE m.mark) AS marked,
         count(*) FILTER (WHERE m.mark IS DISTINCT FROM m.below) AS differ
    FROM (SELECT a.has_barriers_pscis_dnstr AS mark, EXISTS (
            SELECT 1 FROM b WHERE b.wscode_ltree @> s.wscode_ltree
              AND whse_basemapping.fwa_downstream(
                s.blue_line_key, s.downstream_route_measure, s.wscode_ltree,
                s.localcode_ltree, b.blue_line_key, b.downstream_route_measure,
                b.wscode_ltree, b.localcode_ltree, true, 1)) AS below
            FROM %1$s.streams s
            JOIN %1$s.streams_access a USING (id_segment, watershed_group_code)
           WHERE s.%3$s) m", schema, wh, w2)
marks_chk <- rbind(cbind(config = cf_base, mark(base)),
                   cbind(config = cf_scen, mark(scen)))
wr(marks_chk, "marks.csv")
if (any(marks_chk$differ > 0)) fail <- c(fail, "PSCIS marks do not follow the barriers")

# ---- a status the rule would read as passable -------------------------------
st <- q("SELECT DISTINCT v.current_pscis_status
           FROM %s.pscis p
           JOIN whse_fish.pscis_assessment_svw v USING (stream_crossing_id)
          WHERE v.outlet_drop IS NOT NULL AND p.%s", scen, wm)
if (!all(st$current_pscis_status %in% c("ASSESSED", "DESIGN", "REMEDIATED"))) {
  fail <- c(fail, "a measured crossing has another status")
}

# ---- km by token ------------------------------------------------------------
sp <- sub("streams_habitat_", "", hab, fixed = TRUE)
one <- function(schema, x) q(
  "SELECT s.id_segment, s.watershed_group_code AS wsg, s.length_metre AS m,
          a.access_%1$s AS access, h.spawning,
          h.rearing AND NOT %4$s AS rearing,
          h.rearing AND %4$s AS rearing_lake_connection,
          nullif(split_part(c.mapping_code_%1$s, ';', 2), '') AS token
     FROM %2$s.streams s
     JOIN %2$s.streams_access a USING (id_segment, watershed_group_code)
     JOIN %2$s.streams_habitat_%1$s h USING (id_segment, watershed_group_code)
     JOIN %2$s.streams_mapping_code c USING (id_segment, watershed_group_code)
     %5$s
    WHERE s.%3$s", x, schema, w2, link:::.lnk_sql_lake_connection(),
  link:::.lnk_sql_waterbody_join())
km <- mv <- list()
for (x in sp) {
  d <- merge(one(base, x), one(scen, x), by = c("id_segment", "wsg"),
             suffixes = c("", ".s"))
  # modelled in another group of the closure run and in neither of these two
  if (nrow(d) == 0L) {
    message(toupper(x), ": not modelled in BULK or MORR")
    next
  }
  open <- d$access %in% c(1L, 2L)
  if (anyNA(d$token[open]) || anyNA(d$token.s[open]) || any(!is.na(d$token[!open])) ||
        any(!is.na(d$token.s[!open]))) {
    fail <- c(fail, paste(x, "token on a blocked segment, or none on an open one"))
  }
  for (h in c("accessible", "spawning", "rearing", "rearing_lake_connection")) {
    i <- if (h == "accessible") open else open & d[[h]] %in% TRUE
    for (cf in c(cf_base, cf_scen)) {
      if (!any(i)) next
      tk <- if (cf == cf_base) d$token[i] else d$token.s[i]
      r <- stats::aggregate(m ~ wsg + tk, data.frame(m = d$m[i], wsg = d$wsg[i], tk = tk), sum)
      km[[length(km) + 1L]] <- data.frame(
        species = toupper(x), habitat = h, watershed_group_code = r$wsg,
        config = cf, token = r$tk, km = round(r$m / 1000, 3))
    }
  }
  r <- stats::aggregate(cbind(m, n = 1) ~ token + token.s, d[open, ], sum)
  mv[[length(mv) + 1L]] <- data.frame(
    species = toupper(x), token = r$token,
    token_scenario = r$token.s, segments = r$n,
    km = round(r$m / 1000, 3))
}
km <- do.call(rbind, km)
wr(km, "tokens_km.csv")
wr(do.call(rbind, mv), "tokens_moved.csv")

cat("\n== what differs\n"); print(same, row.names = FALSE)
cat("\n== PSCIS crossings\n")
print(expected, row.names = FALSE)
print(marks_chk, row.names = FALSE)
print(table(ch$watershed_group_code, ch$change))
print(k[k$watershed_group_code %in% c("BULK", "MORR"), ], row.names = FALSE)
cat("\n== km by token, both groups\n")
print(stats::reshape(stats::aggregate(km ~ species + habitat + config + token, km, sum),
                     idvar = c("species", "habitat", "config"), timevar = "token",
                     direction = "wide"), row.names = FALSE)
if (length(fail) > 0L) {
  message("FAIL: ", paste(fail, collapse = "; "))
  quit(status = 1L)
}
cat("\nOK: segments, access, habitat and every other barrier are equal\n")
