#!/usr/bin/env Rscript
# records.R — what the second BT rule's lifts rest on (link#520, #535).
#
# Run after analyze.R, on its `a_count2` (the added lifts at a position that
# blocks BT) and `a_region` / `a_segs` tables in `zz535`. For each count-2
# lift, its counting records (the candidate's evidence rows) joined to the raw
# `bcfishobs.observations` on `observation_key`, and:
#   - salmon or steelhead: how many of its records are each; a lift with fewer
#     than two salmon records rests on steelhead;
#   - are the steelhead adults: each steelhead record's life stage and activity;
#   - steelhead or rainbow trout: rainbow trout records at the same point or on
#     the same waterbody, and upstream of the lift; the steelhead records'
#     source system and agency;
#   - whether any bull trout or char record of any kind sits upstream in the raw
#     records (BT, DV, their aliases and hybrids, excluded records too);
#   - whether a salmon species' own rule (no ST in its list) lifts the position;
#   - which salmon species and steelhead are marked present where it opens water.
# Province-wide context: the life stage mix of steelhead records against
# rainbow trout records, and the bundle's `data_error` steelhead exclusions.
#
# Usage: Rscript records.R <out dir> [--zz=<schema>]
args <- commandArgs(trailingOnly = TRUE)
zz_arg <- grep("^--zz=", args, value = TRUE)
zz <- if (length(zz_arg)) sub("^--zz=", "", zz_arg) else "zz535"
out <- args[!grepl("^--", args)][[1]]
stopifnot(grepl("^zz535[a-z0-9_]*$", zz))
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, gsub("\\bZZ\\b", zz, sql))
dir.create(out, showWarnings = FALSE, recursive = TRUE)
wcsv <- function(d, f) utils::write.csv(d, file.path(out, f), row.names = FALSE)

salmon <- c("CH", "CM", "CO", "PK", "SK")
steelhead <- c("ST", "SST", "WST")
char_codes <- c("BT", "DV", "ABT", "ADV", "BT/DV", "DV/BT", "DVxBT", "BTxDV")
rb_codes <- c("RB", "CT/RB", "RB/CT")
lit <- function(v) paste(sprintf("'%s'", v), collapse = ", ")
# Adult by the record's own life stage or activity. A summer- or winter-run
# code (SST, WST) names a run, not a life stage: such records sit at rearing
# locations too, so the code alone does not make an adult.
adult_sql <- "coalesce(o.life_stage ILIKE '%adult%' OR o.life_stage ILIKE '%spawn%'
               OR o.activity ILIKE '%spawn%' OR o.activity ILIKE '%holding%', false)"

# analyze.R --only leaves a_count2 holding a subset; read only the full set.
chk <- q("SELECT (SELECT count(*) FROM ZZ.a_count2)::int AS n2,
                 (SELECT count(*) FROM ZZ.a_added WHERE blocks_bt)::int AS nb")
if (chk$n2 != chk$nb) {
  stop(zz, ".a_count2 holds ", chk$n2, " lifts, not the ", chk$nb,
       " BT-blocking ones: run analyze.R without --only first", call. = FALSE)
}

# Every counting record under each count-2 lift.
rec <- q(sprintf(
  "SELECT c.wsg, c.blue_line_key, c.downstream_route_measure, c.held_as,
          (SELECT s.gnis_name FROM whse_basemapping.fwa_stream_networks_sp s
            WHERE s.blue_line_key = c.blue_line_key AND s.gnis_name IS NOT NULL
            LIMIT 1) AS stream_name,
          e.evidence_key AS observation_key, e.species_code_recorded,
          e.evidence_wsg, e.observation_date,
          o.species_code AS species_code_raw, o.life_stage, o.activity,
          o.agency_name, split_part(o.source, ':', 1) AS source_system,
          o.point_type_code, o.wbody_id, o.utm_zone, o.utm_easting, o.utm_northing,
          o.species_code IN (%s) AS is_steelhead,
          (%s) AS adult_or_spawning,
          (o.life_stage IS NULL OR o.life_stage IN ('', 'Unknown')) AS stage_unknown
     FROM ZZ.a_count2 c
     JOIN ZZ.ev_cand e
       ON e.wsg = c.wsg AND e.blue_line_key = c.blue_line_key
      AND e.downstream_route_measure = c.downstream_route_measure
      AND e.species_code = 'BT' AND e.lift_rule = 'salmon'
     LEFT JOIN bcfishobs.observations o ON o.observation_key = e.evidence_key
    ORDER BY c.wsg, c.blue_line_key, c.downstream_route_measure, e.observation_date,
             e.evidence_key",
  lit(steelhead), adult_sql))
stopifnot(!anyNA(rec$species_code_raw))
wcsv(rec, "added_lifts_records.csv")

key <- c("wsg", "blue_line_key", "downstream_route_measure")
per <- unique(rec[, c(key, "held_as", "stream_name")])
agg <- function(f, nm) {
  a <- stats::aggregate(list(v = f), rec[, key], sum)
  names(a)[names(a) == "v"] <- nm
  a
}
per <- Reduce(function(a, b) merge(a, b, by = key), list(
  per,
  agg(rep(1L, nrow(rec)), "n_records"),
  agg(rec$species_code_recorded %in% salmon, "n_salmon"),
  agg(rec$is_steelhead, "n_steelhead"),
  agg(rec$is_steelhead & rec$adult_or_spawning, "n_steelhead_adult"),
  agg(rec$is_steelhead & rec$stage_unknown & !rec$adult_or_spawning,
      "n_steelhead_stage_unknown")))
per$n_steelhead_juvenile_or_other <- per$n_steelhead - per$n_steelhead_adult -
  per$n_steelhead_stage_unknown
per$rests_on <- ifelse(per$n_salmon >= 2, "salmon",
                       ifelse(per$n_salmon + per$n_steelhead_adult >= 2,
                              "steelhead_adults", "steelhead_other"))
per$record_count_class <- ifelse(per$n_records == 2, "two", "three_or_more")
per$barrier_kind <- ifelse(grepl("FALLS", per$held_as), "falls", "gradient")

# Raw records upstream of each lift (any group, excluded ones too): char, and
# rainbow trout. fwa_upstream with the lift's 20 m buffer, as the rule counts.
up <- q(sprintf(
  "SELECT c.wsg, c.blue_line_key, c.downstream_route_measure,
          count(*) FILTER (WHERE o.species_code IN (%1$s)) AS n_char_upstream,
          count(*) FILTER (WHERE o.species_code IN (%2$s)) AS n_rb_upstream,
          count(*) FILTER (WHERE o.species_code IN (%3$s)) AS n_steelhead_upstream_raw
     FROM ZZ.a_count2 c
     JOIN bcfishobs.observations o
       ON o.wscode <@ c.wscode_ltree
      AND fwa_upstream(c.blue_line_key, c.downstream_route_measure,
            c.wscode_ltree, c.localcode_ltree,
            o.blue_line_key, o.downstream_route_measure, o.wscode, o.localcode,
            false, 20)
    GROUP BY 1, 2, 3", lit(char_codes), lit(rb_codes), lit(steelhead)))
per <- merge(per, up, by = key, all.x = TRUE)
for (v in c("n_char_upstream", "n_rb_upstream", "n_steelhead_upstream_raw")) {
  per[[v]][is.na(per[[v]])] <- 0
}

# Rainbow trout at the same point (same UTM coordinates) or on the same
# waterbody as one of the lift's steelhead records.
rbsite <- q(sprintf(
  "SELECT c.wsg, c.blue_line_key, c.downstream_route_measure,
          count(DISTINCT r.observation_key) FILTER (WHERE r.utm_easting = o.utm_easting
             AND r.utm_northing = o.utm_northing AND r.utm_zone = o.utm_zone)
            AS n_rb_same_point,
          count(DISTINCT r.observation_key) FILTER (WHERE r.wbody_id = o.wbody_id)
            AS n_rb_same_waterbody
     FROM ZZ.a_count2 c
     JOIN ZZ.ev_cand e
       ON e.wsg = c.wsg AND e.blue_line_key = c.blue_line_key
      AND e.downstream_route_measure = c.downstream_route_measure
      AND e.species_code = 'BT' AND e.lift_rule = 'salmon'
     JOIN bcfishobs.observations o ON o.observation_key = e.evidence_key
      AND o.species_code IN (%s)
     JOIN bcfishobs.observations r ON r.species_code = 'RB'
      AND (r.wbody_id = o.wbody_id
           OR (r.utm_easting = o.utm_easting AND r.utm_northing = o.utm_northing))
    GROUP BY 1, 2, 3", lit(steelhead)))
per <- merge(per, rbsite, by = key, all.x = TRUE)
for (v in c("n_rb_same_point", "n_rb_same_waterbody")) per[[v]][is.na(per[[v]])] <- 0

# Does a salmon species' own rule lift the position too?
sal <- q(sprintf(
  "SELECT c.wsg, c.blue_line_key, c.downstream_route_measure,
          string_agg(DISTINCT o.species_code, ';') AS salmon_own_lifts
     FROM ZZ.a_count2 c
     JOIN ZZ.lift_own o
       ON o.wsg = c.wsg AND o.blue_line_key = c.blue_line_key
      AND abs(o.downstream_route_measure - c.downstream_route_measure) < 1
      AND o.species_code IN (%s)
    GROUP BY 1, 2, 3", lit(salmon)))
per <- merge(per, sal, by = key, all.x = TRUE)

# Which salmon and steelhead are marked present in the groups the opened water
# lies in (segments the rule opens).
opened <- q("SELECT DISTINCT r.lift_wsg AS wsg, r.lift_blk AS blue_line_key,
                    r.lift_m AS downstream_route_measure, r.watershed_group_code
               FROM ZZ.a_region r")
pres <- q("SELECT wsg, species_code FROM ZZ.presence")
if (nrow(opened)) {
  opened$present <- vapply(opened$watershed_group_code, function(g) {
    p <- intersect(c(salmon, "ST"), pres$species_code[pres$wsg == g])
    if (length(p)) paste(p, collapse = ";") else ""
  }, "")
  op <- stats::aggregate(list(
    opened_groups = opened$watershed_group_code,
    salmon_st_present_where_opened = opened$present), opened[, key],
    function(v) paste(unique(v[nzchar(v)]), collapse = "|"))
  per <- merge(per, op, by = key, all.x = TRUE)
}
lifts <- utils::read.csv(file.path(out, "added_lifts.csv"))
per <- merge(per, lifts[, c(key, "added_km", "opens_bt_water", "bt_present_in_holder")],
             by = key, all.x = TRUE)
wcsv(per[order(-per$added_km, per$wsg), ], "count2_lifts.csv")

# Distinct steelhead records (one record can count under several nested lifts,
# so the per-lift columns above count (lift, record) pairs): under the lifts
# that open BT water, and under those of them not resting on salmon.
st_distinct <- function(lifts, set) {
  m <- merge(rec[rec$is_steelhead, ], lifts[, key], by = key)
  u <- unique(m[, c("observation_key", "adult_or_spawning", "stage_unknown")])
  data.frame(set = set, records = nrow(u),
             adult_or_spawning = sum(u$adult_or_spawning),
             no_stage = sum(u$stage_unknown & !u$adult_or_spawning),
             other_stage = sum(!u$adult_or_spawning & !u$stage_unknown))
}
op <- per[per$opens_bt_water %in% TRUE, ]
wcsv(rbind(st_distinct(op, "lifts opening BT water"),
           st_distinct(op[op$rests_on != "salmon", ], "of those, not resting on salmon")),
     "steelhead_records_distinct.csv")

split_tab <- function(by) {
  t <- stats::aggregate(list(lifts = rep(1L, nrow(per)), added_km = per$added_km),
                        per[, by, drop = FALSE], sum)
  t[order(-t$lifts), ]
}
wcsv(split_tab(c("barrier_kind", "record_count_class")), "split_kind_count.csv")
wcsv(split_tab("rests_on"), "split_rests_on.csv")

# Province-wide context.
ctx <- q(sprintf(
  "SELECT CASE WHEN species_code IN (%s) THEN 'steelhead' ELSE 'rainbow trout' END AS species,
          CASE WHEN (%s) THEN 'adult or spawning'
                      WHEN o.life_stage IS NULL OR o.life_stage IN ('', 'Unknown') THEN 'unknown'
               ELSE 'juvenile or other' END AS stage,
          count(*) AS n
     FROM bcfishobs.observations o
    WHERE species_code IN (%s, 'RB')
    GROUP BY 1, 2 ORDER BY 1, 2", lit(steelhead), adult_sql, lit(steelhead)))
wcsv(ctx, "context_stage_mix.csv")
cfg <- lnk_config("default")
loaded <- suppressWarnings(lnk_load_overrides(cfg))
ex <- .lnk_observation_exclusion_rows(loaded)
ex_st <- q(sprintf("SELECT observation_key, species_code FROM bcfishobs.observations
                     WHERE species_code IN (%s)", lit(steelhead)))
ex <- merge(ex, ex_st, by = "observation_key")
ex$data_error <- ex$data_error %in% c("TRUE", "t", "true")
ex$cites_rainbow <- grepl("rainbow|\\bRB\\b|resident", ex$notes, ignore.case = TRUE)
wcsv(stats::aggregate(list(n = rep(1L, nrow(ex))),
                      ex[, c("data_error", "cites_rainbow")], sum),
     "context_steelhead_exclusions.csv")
print(split_tab("rests_on"))
print(split_tab(c("barrier_kind", "record_count_class")))
print(ctx)
