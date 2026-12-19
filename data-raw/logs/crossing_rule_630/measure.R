# measure.R — what default_tuned_xing's crossing rules change against
# default_tuned on BULK and MORR (link#630), read from the two persisted
# builds.
#
#   same.csv       rows of one build with no equal row in the other, each way,
#                  per table and column set: 0 for segments, access and
#                  habitat, and for every barrier that is not a PSCIS crossing
#   crossings.csv  PSCIS crossings that leave or join the barrier set, one row
#                  each, with the drop, status and correction behind it
#   crossings_kept.csv  the PSCIS barriers the scenario keeps, by reason
#   status.csv     measured PSCIS crossings of the 13 modelled groups by
#                  assessment status
#   tokens_km.csv  km per species, habitat and barrier token under each config
#   tokens_moved.csv  segments and accessible km by token under default_tuned
#                  and under the scenario
#
# Exits 1 when the two builds differ in anything but PSCIS barriers, the marks
# they set and the mapping code's second token.
#
#   Rscript measure.R <default_tuned schema> <scenario schema> <out dir>

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 3L, dir.exists(a[3]), grepl("^[a-z0-9_]+$", a[1:2]))
base <- a[1]
scen <- a[2]
out <- a[3]
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L, user = "postgres",
                       password = "postgres", bigint = "numeric")
on.exit(DBI::dbDisconnect(conn))
q <- function(...) DBI::dbGetQuery(conn, sprintf(...))
wr <- function(x, f) utils::write.csv(x, file.path(out, f), row.names = FALSE,
                                      na = "")
w2 <- "watershed_group_code IN ('BULK','MORR')"
fail <- character(0)

# ---- both builds are finished, clean and at one commit ----------------------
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
l2 <- lg[lg$watershed_group_code %in% c("BULK", "MORR"), ]
stopifnot(nrow(l2) == 4L, !anyNA(l2$date_end), !any(l2$link_dirty),
          length(unique(l2$link_sha)) == 1L, length(unique(l2$fresh_sha)) == 1L)
if (nrow(unique(l2[, grep("^token_", names(l2))])) != 1L) fail <- c(fail, "tokens")

# ---- what must not move -----------------------------------------------------
cols <- function(schema, t) {
  q("SELECT column_name FROM information_schema.columns
      WHERE table_schema = '%s' AND table_name = '%s'
      ORDER BY ordinal_position", schema, t)$column_name
}
same <- list()
# rows of one with no equal row in the other; EXCEPT ALL keeps duplicates
compare <- function(what, table, sel, where = w2) {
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
  same[[length(same) + 1L]] <<- cbind(what = what, n)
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
                            base, t, w2)$n > 0, hab)
for (t in hab) must(t, t, quoted(cols(base, t)))
ac <- cols(base, "streams_access")
marks <- c("has_barriers_anthropogenic_dnstr", "has_barriers_pscis_dnstr",
           "has_barriers_dams_dnstr", "has_barriers_remediations_dnstr",
           "dam_dnstr_ind", "remediated_dnstr_ind")
stopifnot(marks %in% ac)
must("access, every species", "streams_access", quoted(setdiff(ac, marks)))
for (m in marks) {
  compare(paste("mark:", m), "streams_access",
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
     paste(w2, "AND barrier_source <> 'PSCIS'"))
compare("barriers, PSCIS crossings", "barriers", bc,
        paste(w2, "AND barrier_source = 'PSCIS'"))
same <- do.call(rbind, same)
wr(same, "same.csv")

# ---- crossings that change --------------------------------------------------
fixes <- utils::read.csv(file.path(
  "inst/extdata/configs/default/overrides/user_pscis_barrier_status.csv"),
  stringsAsFactors = FALSE)
fixes <- data.frame(id_barrier = as.character(fixes$stream_crossing_id),
                    correction = fixes$user_barrier_status)
pb <- function(s) q("SELECT DISTINCT id_barrier, watershed_group_code
   FROM %s.barriers WHERE %s AND barrier_source = 'PSCIS'", s, w2)
b <- pb(base)
s <- pb(scen)
svw <- q("SELECT stream_crossing_id::text AS id_barrier, outlet_drop,
                 barrier_result_code, current_barrier_result_code,
                 current_pscis_status, final_score
            FROM whse_fish.pscis_assessment_svw")
flagged <- function(d, change) cbind(d, change = rep(change, nrow(d)))
ch <- rbind(flagged(b[!b$id_barrier %in% s$id_barrier, ], "leaves"),
            flagged(s[!s$id_barrier %in% b$id_barrier, ], "joins"))
ch <- merge(merge(ch, svw, all.x = TRUE), fixes, all.x = TRUE)
ch <- ch[order(ch$watershed_group_code, as.numeric(ch$id_barrier)), ]
wr(ch, "crossings.csv")
kept <- merge(merge(s, svw, all.x = TRUE), fixes, all.x = TRUE)
kept$reason <- ifelse(!is.na(kept$correction), "status_corrected",
               ifelse(is.na(kept$outlet_drop), "status_unmeasured",
               ifelse(kept$outlet_drop >= 0.5, "outlet_drop", "other")))
k <- stats::aggregate(id_barrier ~ watershed_group_code + reason, kept, length)
names(k)[3] <- "crossings"
wr(k, "crossings_kept.csv")
# what the rule says each crossing that leaves must look like
odd <- ch[ch$change == "leaves" &
            (is.na(ch$outlet_drop) | ch$outlet_drop >= 0.5 |
               !is.na(ch$correction)), ]
if (nrow(odd) > 0L) fail <- c(fail, paste(nrow(odd), "leave for no reason in the rule"))
if (any(k$reason == "other")) fail <- c(fail, "kept for no reason in the rule")

# ---- a status the rule would read as passable -------------------------------
grp <- unique(lg$watershed_group_code[lg$s == scen])
st <- q("SELECT p.watershed_group_code, v.current_pscis_status,
                count(*) AS measured
           FROM %s.pscis p
           JOIN whse_fish.pscis_assessment_svw v USING (stream_crossing_id)
          WHERE v.outlet_drop IS NOT NULL
          GROUP BY 1, 2 ORDER BY 1, 2", scen)
wr(st, "status.csv")
if (!setequal(unique(st$watershed_group_code), grp)) {
  message("groups with no measured PSCIS crossing: ",
          paste(setdiff(grp, st$watershed_group_code), collapse = ", "))
}
if (!all(st$current_pscis_status %in% c("ASSESSED", "DESIGN", "REMEDIATED"))) {
  fail <- c(fail, "a measured crossing has another status")
}

# ---- km by token ------------------------------------------------------------
sp <- sub("streams_habitat_", "", hab, fixed = TRUE)
one <- function(schema, x) q(
  "SELECT s.id_segment, s.watershed_group_code AS wsg, s.length_metre AS m,
          a.access_%1$s AS access, h.spawning, h.rearing,
          nullif(split_part(c.mapping_code_%1$s, ';', 2), '') AS token
     FROM %2$s.streams s
     JOIN %2$s.streams_access a USING (id_segment, watershed_group_code)
     JOIN %2$s.streams_habitat_%1$s h USING (id_segment, watershed_group_code)
     JOIN %2$s.streams_mapping_code c USING (id_segment, watershed_group_code)
    WHERE s.%3$s", x, schema, w2)
km <- mv <- list()
for (x in sp) {
  d <- merge(one(base, x), one(scen, x), by = c("id_segment", "wsg"),
             suffixes = c("", ".s"))
  open <- d$access %in% c(1L, 2L)
  if (anyNA(d$token[open]) || anyNA(d$token.s[open]) || any(!is.na(d$token[!open]))) {
    fail <- c(fail, paste(x, "token on a blocked segment, or none on an open one"))
  }
  for (h in c("accessible", "spawning", "rearing")) {
    i <- if (h == "accessible") open else open & d[[h]] %in% TRUE
    for (cf in c("default_tuned", "default_tuned_xing")) {
      if (!any(i)) next
      tk <- if (cf == "default_tuned") d$token[i] else d$token.s[i]
      r <- stats::aggregate(m ~ wsg + tk, data.frame(m = d$m[i], wsg = d$wsg[i], tk = tk), sum)
      km[[length(km) + 1L]] <- data.frame(
        species = toupper(x), habitat = h, watershed_group_code = r$wsg,
        config = cf, token = r$tk, km = round(r$m / 1000, 3))
    }
  }
  r <- stats::aggregate(cbind(m, n = 1) ~ token + token.s, d[open, ], sum)
  mv[[length(mv) + 1L]] <- data.frame(
    species = toupper(x), token_default_tuned = r$token,
    token_default_tuned_xing = r$token.s, segments = r$n,
    km = round(r$m / 1000, 3))
}
km <- do.call(rbind, km)
wr(km, "tokens_km.csv")
wr(do.call(rbind, mv), "tokens_moved.csv")

cat("\n== what differs\n"); print(same, row.names = FALSE)
cat("\n== PSCIS crossings\n")
print(table(ch$watershed_group_code, ch$change)); print(k, row.names = FALSE)
cat("\n== km by token, both groups\n")
print(stats::reshape(stats::aggregate(km ~ species + habitat + config + token, km, sum),
                     idvar = c("species", "habitat", "config"), timevar = "token",
                     direction = "wide"), row.names = FALSE)
if (length(fail) > 0L) {
  message("FAIL: ", paste(fail, collapse = "; "))
  quit(status = 1L)
}
cat("\nOK: segments, access, habitat and every other barrier are equal\n")
