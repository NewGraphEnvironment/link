#!/usr/bin/env Rscript
# proof.R: does the province-wide default_parent build differ from default only
# where the parent gradient reaches (link#490)? Adapted from
# data-raw/logs/tuned_parent_540/proof.R, one group at a time so that several
# copies can share the province:
#
#   R_LIBS=<the run's library> Rscript proof.R --share=1/4 --out=<dir> \
#     [--control=fresh_default] [--parent=fresh_default_parent] [--wsgs=A,B]
#
# Share i/n takes every n-th group of the control schema, largest first. Each
# writes <out>/groups_<i>.csv and <out>/habitat_<i>.csv, and exits 1 naming every
# group that fails. Run all n, then read the files together: a province-wide
# pass is n clean exits and every group of the control in groups_*.csv.
#
# Segments are keyed by line and both measures to the millimetre, never by
# id_segment. Per group it requires:
#   builds    the newest build of each schema closed, clean, at one link and one
#             fresh commit, with default's and default_parent's own tokens
#   segments  the same segments on both sides, each matched once
#   gradient  the parent build's gradient is streams_parent's gradient_minimal
#   access    no streams_access value differs
#   habitat   every flag that differs sits on a segment whose gradient changed
#             (own_gradient), or in a cluster of 10 km links that holds one
#             (connectivity). Anything else, and any `accessible` difference, is
#             unexplained and fails.

suppressPackageStartupMessages(library(DBI))
argv <- commandArgs(trailingOnly = TRUE)
opt <- function(name, default = "") {
  hit <- grep(sprintf("^--%s=", name), argv, value = TRUE)
  if (length(hit)) sub(sprintf("^--%s=", name), "", hit[length(hit)]) else default
}
here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])))
repo <- normalizePath(file.path(here, "..", "..", ".."))
S_CONTROL <- opt("control", "fresh_default")
S_PARENT <- opt("parent", "fresh_default_parent")
stopifnot(all(grepl("^[a-z_][a-z0-9_]*$", c(S_CONTROL, S_PARENT))))
share <- as.integer(strsplit(opt("share", "1/1"), "/", fixed = TRUE)[[1]])
stopifnot(length(share) == 2L, !anyNA(share), share[1] >= 1L, share[1] <= share[2])
out <- opt("out")
stopifnot(nzchar(out))
dir.create(out, recursive = TRUE, showWarnings = FALSE)

suppressPackageStartupMessages(pkgload::load_all(repo, helpers = FALSE, quiet = TRUE))
SPECIES <- tolower(lnk_config("default_parent")$species)
FLAGS <- c("accessible", "spawning", "rearing", "lake_rearing", "wetland_rearing")
REACH_M <- 10000L

conn <- dbConnect(RPostgres::Postgres(), dbname = "fwapg", host = "localhost", port = 5432L,
                  user = "postgres", password = "postgres", bigint = "numeric")
invisible(dbExecute(conn, "SET client_min_messages = warning"))
q <- function(...) dbGetQuery(conn, sprintf(...))
x <- function(...) invisible(dbExecute(conn, sprintf(...)))
lit <- function(v) paste0("'", gsub("'", "''", v), "'")

groups <- q("SELECT watershed_group_code AS wsg, count(*) AS n FROM %s.streams GROUP BY 1 ORDER BY 2 DESC, 1",
            S_CONTROL)$wsg
groups <- groups[(seq_along(groups) - 1L) %% share[2] == share[1] - 1L]
pick <- opt("wsgs")
if (nzchar(pick)) groups <- intersect(groups, strsplit(toupper(pick), ",", fixed = TRUE)[[1]])
stopifnot(length(groups) > 0)

builds <- function(s, bundle) {
  b <- q("SELECT DISTINCT ON (watershed_group_code) watershed_group_code AS wsg, config_name, date_end,
                 link_sha, link_dirty, fresh_sha, fresh_dirty, token_cut, token_acc, token_grad, token_flow
            FROM %s.log ORDER BY watershed_group_code, date_start DESC", s)
  tok <- lnk_vocabulary_resolve(lnk_config(bundle))
  b$ok <- !is.na(b$date_end) & b$config_name %in% bundle & b$link_dirty %in% FALSE & b$fresh_dirty %in% FALSE &
    b$token_cut %in% tok[["cut"]] & b$token_acc %in% tok[["acc"]] &
    b$token_grad %in% tok[["grad"]] & b$token_flow %in% tok[["flow"]]
  b
}
bc <- builds(S_CONTROL, "default")
bp <- builds(S_PARENT, "default_parent")
key <- "blue_line_key, round(downstream_route_measure::numeric, 3) AS dm, round(upstream_route_measure::numeric, 3) AS um"
acc_cols <- q("SELECT column_name FROM information_schema.columns
                WHERE table_schema = %s AND table_name = 'streams_access'
                  AND column_name NOT IN ('id_segment', 'watershed_group_code') ORDER BY ordinal_position",
              lit(S_CONTROL))$column_name
stopifnot(length(acc_cols) > 0)
acc_any <- paste(sprintf("a.%1$s IS DISTINCT FROM b.%1$s", acc_cols), collapse = " OR ")

one <- function(w) {
  why <- character()
  c1 <- bc[bc$wsg == w, ]
  p1 <- bp[bp$wsg == w, ]
  if (nrow(c1) != 1L || nrow(p1) != 1L || !c1$ok || !p1$ok) why <- c(why, "builds: not closed, clean and on its own tokens")
  else if (!identical(c1$link_sha, p1$link_sha) || !identical(c1$fresh_sha, p1$fresh_sha)) {
    # Records committed between the runs move the commit and no code.
    moved <- suppressWarnings(system2("git", c("-C", shQuote(repo), "diff", "--name-only", c1$link_sha, p1$link_sha,
                                               "--", "R", "inst", "DESCRIPTION"), stdout = TRUE))
    if (!is.null(attr(moved, "status")) || length(moved) || !identical(c1$fresh_sha, p1$fresh_sha)) {
      why <- c(why, "builds: the code differs between the two")
    }
  }
  x("DROP TABLE IF EXISTS pg_temp.k_c, pg_temp.k_p, pg_temp.s")
  for (t in list(c("k_c", S_CONTROL), c("k_p", S_PARENT))) {
    x("CREATE TEMP TABLE %s AS SELECT id_segment, %s, gradient, length_metre%s FROM %s.streams
        WHERE watershed_group_code = %s", t[1], key, if (t[1] == "k_c") ", geom" else "", t[2], lit(w))
    x("ANALYZE pg_temp.%s", t[1])
  }
  x("CREATE TEMP TABLE s AS
     SELECT c.id_segment AS id_c, p.id_segment AS id_p, c.length_metre, c.geom,
            c.gradient AS g_control, p.gradient AS g_parent, pr.gradient_minimal AS g_minimal,
            p.gradient IS DISTINCT FROM c.gradient AS changed
       FROM pg_temp.k_c c JOIN pg_temp.k_p p USING (blue_line_key, dm, um)
       LEFT JOIN %s.streams_parent pr ON pr.id_segment = c.id_segment AND pr.watershed_group_code = %s",
    S_CONTROL, lit(w))
  x("CREATE INDEX ON pg_temp.s (id_c)")
  x("CREATE INDEX ON pg_temp.s (id_p)")
  x("ANALYZE pg_temp.s")
  g <- q("SELECT (SELECT count(*) FROM pg_temp.k_c) AS n_control, (SELECT count(*) FROM pg_temp.k_p) AS n_parent,
                 count(*) AS n_matched, count(DISTINCT id_c) AS n_c, count(DISTINCT id_p) AS n_p,
                 count(*) FILTER (WHERE g_minimal IS NULL OR g_parent IS DISTINCT FROM g_minimal) AS n_not_minimal,
                 count(*) FILTER (WHERE changed) AS n_changed,
                 coalesce(sum(length_metre) FILTER (WHERE changed), 0) / 1000 AS km_changed,
                 coalesce(sum(length_metre), 0) / 1000 AS km FROM pg_temp.s")
  if (g$n_control == 0 || any(g[c("n_parent", "n_matched", "n_c", "n_p")] != g$n_control)) why <- c(why, "segments: not the same")
  if (g$n_not_minimal > 0) why <- c(why, "gradient: not the minimal parent's")
  a <- q("SELECT count(a.id_segment) AS n_a, count(b.id_segment) AS n_b, count(*) FILTER (WHERE %s) AS n_access
            FROM pg_temp.s s
            LEFT JOIN %s.streams_access a ON a.id_segment = s.id_c AND a.watershed_group_code = %s
            LEFT JOIN %s.streams_access b ON b.id_segment = s.id_p AND b.watershed_group_code = %s",
         acc_any, S_CONTROL, lit(w), S_PARENT, lit(w))
  if (a$n_a != g$n_matched || a$n_b != g$n_matched) why <- c(why, "access: a segment has no row")
  if (a$n_access > 0) why <- c(why, "access: differs")

  hab <- do.call(rbind, lapply(SPECIES, function(sp) {
    sel <- paste(sprintf("coalesce(hc.%1$s, false) AS c_%1$s, coalesce(hp.%1$s, false) AS p_%1$s", FLAGS), collapse = ", ")
    any_diff <- paste(sprintf("c_%1$s <> p_%1$s", FLAGS), collapse = " OR ")
    x("DROP TABLE IF EXISTS pg_temp.h, pg_temp.d")
    x("CREATE TEMP TABLE h AS SELECT s.id_c, s.length_metre, s.changed, %s FROM pg_temp.s s
         LEFT JOIN %s.streams_habitat_%s hc ON hc.id_segment = s.id_c AND hc.watershed_group_code = %s
         LEFT JOIN %s.streams_habitat_%s hp ON hp.id_segment = s.id_p AND hp.watershed_group_code = %s",
      sel, S_CONTROL, sp, lit(w), S_PARENT, sp, lit(w))
    # The cluster is read only where a segment that kept its gradient differs.
    lone <- q("SELECT count(*) AS n FROM pg_temp.h WHERE NOT changed AND (%s)", any_diff)$n
    x("CREATE TEMP TABLE d AS SELECT h.*, %s AS cid FROM pg_temp.h h %s WHERE h.changed OR %s",
      if (lone > 0) sprintf("ST_ClusterDBSCAN(s.geom, eps := %d, minpoints := 1) OVER ()", REACH_M) else "0",
      if (lone > 0) "JOIN pg_temp.s s USING (id_c)" else "", gsub("([cp]_)", "h.\\1", any_diff))
    do.call(rbind, lapply(FLAGS, function(fl) {
      r <- q("WITH m AS (SELECT cid, bool_or(changed) AS has_changed FROM pg_temp.d GROUP BY 1),
                   k AS (SELECT coalesce(sum(length_metre) FILTER (WHERE c_%1$s), 0) / 1000 AS km_control,
                                coalesce(sum(length_metre) FILTER (WHERE p_%1$s), 0) / 1000 AS km_parent,
                                coalesce(sum(length_metre) FILTER (WHERE p_%1$s AND NOT c_%1$s), 0) / 1000 AS km_gained,
                                coalesce(sum(length_metre) FILTER (WHERE c_%1$s AND NOT p_%1$s), 0) / 1000 AS km_lost
                           FROM pg_temp.h)
              SELECT k.*, count(d.id_c) FILTER (WHERE d.changed) AS n_own_gradient,
                     count(d.id_c) FILTER (WHERE NOT d.changed AND m.has_changed) AS n_connectivity,
                     count(d.id_c) FILTER (WHERE NOT d.changed AND NOT m.has_changed) AS n_unexplained
                FROM k LEFT JOIN pg_temp.d d ON d.c_%1$s <> d.p_%1$s LEFT JOIN m ON m.cid = d.cid
               GROUP BY 1, 2, 3, 4", fl)
      if (fl == "accessible") r$n_unexplained <- r$n_own_gradient + r$n_connectivity + r$n_unexplained
      cbind(data.frame(wsg = w, species = sp, flag = fl), r)
    }))
  }))
  if (sum(hab$n_unexplained) > 0) why <- c(why, sprintf("habitat: %d differences unexplained", as.integer(sum(hab$n_unexplained))))
  list(group = cbind(data.frame(wsg = w), g, a, verdict = if (length(why)) "fail" else "pass",
                     why = paste(why, collapse = " | ")), habitat = hab)
}

g_out <- h_out <- NULL
for (w in groups) {
  r <- tryCatch(one(w), error = function(e) list(error = conditionMessage(e)))
  if (!is.null(r$error)) {
    message("[proof] ", w, " ERROR: ", r$error)
    quit(status = 1, save = "no")
  }
  g_out <- rbind(g_out, r$group)
  h_out <- rbind(h_out, r$habitat)
}
num <- vapply(h_out, is.numeric, NA)
h_out[num] <- lapply(h_out[num], round, 3)
utils::write.csv(g_out, file.path(out, sprintf("groups_%d.csv", share[1])), row.names = FALSE)
utils::write.csv(h_out, file.path(out, sprintf("habitat_%d.csv", share[1])), row.names = FALSE)
bad <- g_out[g_out$verdict != "pass", ]
if (nrow(bad)) {
  message("[proof] FAILED:\n  ", paste(bad$wsg, bad$why, collapse = "\n  "))
  quit(status = 1, save = "no")
}
message(sprintf("[proof] share %d of %d: %d groups pass", share[1], share[2], nrow(g_out)))
