#!/usr/bin/env Rscript
# measure.R — what one build of link#584 credits, for the before/after tables.
# Usage: LNK_LOAD=loadall Rscript measure.R <schema> <config> <label> <G1,G2,...>
# Writes into this directory:
#   km_<label>.csv        per group and species: accessible, spawning, rearing km
#   morr_st_<label>.csv   MORR steelhead rearing against bcfishpass's
#                         habitat_linear_st: the total, then the ten blue lines
#                         with the largest gap (when MORR was built)
#   babl_sk_<label>.csv   BABL sockeye known spawning: km of the union of known
#                         ranges per blue line on BABL's segments, by how each
#                         segment matches a known range and whether the build
#                         credits it as spawning (when BABL was built)
# The reference's bcfishpass.habitat_linear_st for MORR is read once into
# ref_morr_st.csv (with its model_run_id and model_version), then reused.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 4L)
schema <- args[1]; config <- args[2]; label <- args[3]
groups <- toupper(strsplit(args[4], ",")[[1]])
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])))
suppressPackageStartupMessages({ pkgload::load_all(quiet = TRUE); library(DBI) })
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, sql)
out <- function(x, f) utils::write.csv(x, file.path(here, f), row.names = FALSE)

# -- km per group and species ------------------------------------------------
hab <- q(sprintf("SELECT table_name FROM information_schema.tables WHERE table_schema = '%s'
                    AND table_name LIKE 'streams_habitat\\_%%' AND table_type = 'BASE TABLE'", schema))[[1]]
km <- do.call(rbind, lapply(hab, function(t) {
  q(sprintf(
    "SELECT h.watershed_group_code AS wsg, '%s' AS species,
            round((sum(s.length_metre) FILTER (WHERE h.accessible))::numeric / 1000, 3) AS accessible_km,
            round((sum(s.length_metre) FILTER (WHERE h.spawning))::numeric / 1000, 3) AS spawning_km,
            round((sum(s.length_metre) FILTER (WHERE h.rearing))::numeric / 1000, 3) AS rearing_km
     FROM %s.%s h JOIN %s.streams s USING (id_segment, watershed_group_code)
     WHERE h.watershed_group_code IN (%s) GROUP BY 1",
    toupper(sub("streams_habitat_", "", t)), schema, t, schema,
    paste0("'", groups, "'", collapse = ",")))
}))
km$label <- label
out(km[order(km$wsg, km$species), ], sprintf("km_%s.csv", label))

# -- MORR steelhead rearing against bcfishpass --------------------------------
if ("MORR" %in% groups) {
  ref_f <- file.path(here, "ref_morr_st.csv")
  if (!file.exists(ref_f)) {
    # the bcfishpass reference database: REF_PGHOST, REF_PGPORT, REF_PGUSER (password from ~/.pgpass)
    ref <- DBI::dbConnect(RPostgres::Postgres(), dbname = "bcfishpass", host = Sys.getenv("REF_PGHOST"),
                          port = Sys.getenv("REF_PGPORT"), user = Sys.getenv("REF_PGUSER"))
    lg <- DBI::dbGetQuery(ref, "SELECT model_run_id, model_version FROM bcfishpass.log
                                ORDER BY model_run_id DESC LIMIT 1")
    r <- DBI::dbGetQuery(ref,
      "SELECT s.blue_line_key, min(s.gnis_name) AS gnis_name,
              sum(s.length_metre) FILTER (WHERE h.rearing) / 1000 AS ref_km
       FROM bcfishpass.streams s JOIN bcfishpass.habitat_linear_st h USING (segmented_stream_id)
       WHERE s.watershed_group_code = 'MORR' GROUP BY 1")
    r$ref_km[is.na(r$ref_km)] <- 0
    r$model_run_id <- lg$model_run_id; r$model_version <- lg$model_version
    utils::write.csv(r, ref_f, row.names = FALSE)
    DBI::dbDisconnect(ref)
  }
  ref <- utils::read.csv(ref_f)
  link <- q(sprintf(
    "SELECT s.blue_line_key, min(s.gnis_name) AS gnis_name,
            coalesce(sum(s.length_metre) FILTER (WHERE h.rearing), 0) / 1000 AS link_km
     FROM %1$s.streams_habitat_st h JOIN %1$s.streams s USING (id_segment, watershed_group_code)
     WHERE h.watershed_group_code = 'MORR' GROUP BY 1", schema))
  m <- merge(link, ref[, c("blue_line_key", "gnis_name", "ref_km")], by = "blue_line_key",
             all = TRUE, suffixes = c("", "_ref"))
  m$gnis_name <- ifelse(is.na(m$gnis_name), m$gnis_name_ref, m$gnis_name)
  m$link_km[is.na(m$link_km)] <- 0; m$ref_km[is.na(m$ref_km)] <- 0
  m$gap_km <- m$link_km - m$ref_km
  top <- m[order(-abs(m$gap_km)), ][1:10, c("blue_line_key", "gnis_name", "link_km", "ref_km", "gap_km")]
  tot <- data.frame(blue_line_key = NA, gnis_name = "TOTAL", link_km = sum(m$link_km),
                    ref_km = sum(m$ref_km), gap_km = sum(m$link_km) - sum(m$ref_km))
  res <- rbind(tot, top)
  res[, 3:5] <- round(res[, 3:5], 3)
  res$label <- label; res$reference <- paste(ref$model_version[1], "run", ref$model_run_id[1])
  out(res, sprintf("morr_st_%s.csv", label))
}

# -- BABL sockeye known spawning ---------------------------------------------
if ("BABL" %in% groups) {
  cfg <- lnk_config(config)
  k <- lnk_load_overrides(cfg)$user_habitat_classification
  truthy <- function(v) tolower(trimws(as.character(v))) %in% c("1", "t", "true")
  k <- k[toupper(k$species_code) == "SK" & truthy(k$spawning),
         c("blue_line_key", "downstream_route_measure", "upstream_route_measure")]
  DBI::dbWriteTable(conn, "zz584_known_sk", as.data.frame(k), temporary = TRUE, overwrite = TRUE)
  pred <- function(m) link:::.lnk_range_pred(m)
  res <- q(sprintf(
    "WITH k AS (SELECT DISTINCT * FROM zz584_known_sk),
     -- the union of known ranges per blue line (rows repeat and overlap)
     g AS (SELECT *, sum(brk) OVER (PARTITION BY blue_line_key ORDER BY downstream_route_measure, upstream_route_measure) AS grp
           FROM (SELECT *, CASE WHEN downstream_route_measure > max(upstream_route_measure) OVER (
                   PARTITION BY blue_line_key ORDER BY downstream_route_measure, upstream_route_measure
                   ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) THEN 1 ELSE 0 END AS brk FROM k) x),
     u AS (SELECT blue_line_key, min(downstream_route_measure) AS d, max(upstream_route_measure) AS u
           FROM g GROUP BY blue_line_key, grp),
     seg AS (SELECT s.id_segment, s.blue_line_key, s.downstream_route_measure, s.upstream_route_measure,
                    h.spawning IS TRUE AS credited, a.access_sk,
                    EXISTS (SELECT 1 FROM k WHERE k.blue_line_key = s.blue_line_key AND %2$s) AS m_contain,
                    EXISTS (SELECT 1 FROM k WHERE k.blue_line_key = s.blue_line_key AND %3$s) AS m_round,
                    EXISTS (SELECT 1 FROM k WHERE k.blue_line_key = s.blue_line_key AND %4$s) AS m_overlap
             FROM %1$s.streams s
             JOIN %1$s.streams_habitat_sk h USING (id_segment, watershed_group_code)
             JOIN %1$s.streams_access a USING (id_segment, watershed_group_code)
             WHERE s.watershed_group_code = 'BABL'),
     cov AS (SELECT seg.*, greatest(0, least(seg.upstream_route_measure, u.u) - greatest(seg.downstream_route_measure, u.d)) AS m
             FROM seg JOIN u ON u.blue_line_key = seg.blue_line_key)
     SELECT CASE WHEN m_contain AND credited THEN 'contained, credited'
                 WHEN m_contain AND access_sk = 0 THEN 'contained, not credited, SK inaccessible'
                 WHEN m_contain THEN 'contained, not credited, SK accessible'
                 WHEN m_round THEN 'sub-metre end'
                 WHEN m_overlap THEN 'straddling'
                 ELSE 'under 1 cm of overlap' END AS category,
            credited, round(sum(m)::numeric / 1000, 3) AS km, count(DISTINCT id_segment)::int AS n_segments
     FROM cov WHERE m > 0 GROUP BY 1, 2 ORDER BY 1, 2",
    schema, pred("contain"), pred("contain_round"), pred("overlap")))
  lines <- q(sprintf("SELECT DISTINCT blue_line_key FROM %s.streams WHERE watershed_group_code = 'BABL'", schema))[[1]]
  kb <- k[k$blue_line_key %in% lines, ]
  # Union km of the known ranges on BABL's lines, whether a segment covers them or not.
  uni <- do.call(rbind, lapply(split(kb, kb$blue_line_key), function(x) {
    x <- x[order(x$downstream_route_measure), ]; tot <- 0; d <- x$downstream_route_measure[1]; up <- x$upstream_route_measure[1]
    for (i in seq_len(nrow(x))[-1]) {
      if (x$downstream_route_measure[i] > up) { tot <- tot + up - d; d <- x$downstream_route_measure[i]; up <- x$upstream_route_measure[i] }
      else up <- max(up, x$upstream_route_measure[i])
    }
    data.frame(km = (tot + up - d) / 1000)
  }))
  res <- rbind(data.frame(category = "known spawning on BABL's lines (union)", credited = NA,
                          km = round(sum(uni$km), 3), n_segments = NA), res)
  res$label <- label
  out(res, sprintf("babl_sk_%s.csv", label))
}
DBI::dbDisconnect(conn)
cat("measured", label, "\n")
