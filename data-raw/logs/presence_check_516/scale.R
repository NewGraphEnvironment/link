# scale.R — how far kokanee's return reaches province-wide, from the presence
# table and the records alone (link#516, #553). Read-only against docker fwapg.
#
#   R_LIBS=<lib with fresh >= the floor> Rscript data-raw/logs/presence_check_516/scale.R
#
# Run after the overlay holds this move's KO decisions, so the loaded presence
# table is the one that ships. Writes scale.csv (one row per group where KO is
# present) and scale.txt.
#
# Two ways KO moves segments when it is modelled again:
#   - its gradient barriers: KO's access gradient is 0.15. Where no other present
#     modelled species has 0.15 (CH, CM, CO, PK, SK, GR, after the presence
#     groups expand), KO's gradient barriers are new cuts. Where one does, the
#     positions are the same before lifts, and differ only where KO's lifts
#     (KO records alone) differ from that species' (not counted here).
#   - its record tops: each modelled species' farthest-upstream record per line
#     cuts (observation_breaks: top_per_species). A paused species adds none, so
#     every line holding a KO record in a KO-present group gains KO's top, and
#     it is a new cut unless another present modelled species' top lies within
#     1 m. Counted on bcfishobs records with a line and measure, before
#     exclusions, releases and date floors, so it is a count of the lines
#     involved, not of exact cuts.

pkgload::load_all(quiet = TRUE)
suppressPackageStartupMessages(library(DBI))

dir_out <- file.path("data-raw", "logs", "presence_check_516")
cfg <- lnk_config("default")
loaded <- lnk_load_overrides(cfg)
pres <- loaded$wsg_species_presence
pf <- loaded$parameters_fresh
modelled <- union(cfg$species, "KO")
grad <- stats::setNames(pf$access_gradient_max, pf$species_code)
groups <- .lnk_presence_groups(loaded)

rows <- lapply(pres$watershed_group_code, function(g) {
  p <- lnk_presence(pres, g, groups = groups)
  if (!isTRUE(p$is_present("ko"))) return(NULL)
  present <- intersect(modelled, toupper(p$present))
  same <- setdiff(present[grad[present] == grad[["KO"]]], "KO")
  data.frame(watershed_group_code = g,
             present = paste(sort(present), collapse = ";"),
             same_gradient = paste(sort(same), collapse = ";"),
             gradient_alone = length(same) == 0L,
             stringsAsFactors = FALSE)
})
sc <- do.call(rbind, rows)

conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
on.exit(DBI::dbDisconnect(conn))
present_long <- do.call(rbind, lapply(seq_len(nrow(sc)), function(i) {
  data.frame(watershed_group_code = sc$watershed_group_code[i],
             species_code = strsplit(sc$present[i], ";")[[1]])
}))
DBI::dbWriteTable(conn, "ko_scale_present", present_long, temporary = TRUE,
                  overwrite = TRUE)
lines <- DBI::dbGetQuery(conn, "
  WITH tops AS (
    SELECT o.watershed_group_code, o.blue_line_key, o.species_code,
           max(o.downstream_route_measure) AS m
    FROM bcfishobs.observations o
    JOIN ko_scale_present p
      ON p.watershed_group_code = o.watershed_group_code
     AND p.species_code = o.species_code
    WHERE o.blue_line_key IS NOT NULL
      AND o.downstream_route_measure IS NOT NULL
    GROUP BY 1, 2, 3
  )
  SELECT k.watershed_group_code,
         count(*)::int AS ko_lines,
         count(*) FILTER (WHERE NOT EXISTS (
           SELECT 1 FROM tops t
           WHERE t.watershed_group_code = k.watershed_group_code
             AND t.blue_line_key = k.blue_line_key
             AND t.species_code <> 'KO'
             AND abs(t.m - k.m) <= 1))::int AS ko_top_alone
  FROM tops k
  WHERE k.species_code = 'KO'
  GROUP BY 1")
sc <- merge(sc, lines, all.x = TRUE)
sc$ko_lines[is.na(sc$ko_lines)] <- 0L
sc$ko_top_alone[is.na(sc$ko_top_alone)] <- 0L
utils::write.csv(sc, file.path(dir_out, "scale.csv"), row.names = FALSE)

out <- c(
  sprintf("KO present after this move: %d groups", nrow(sc)),
  sprintf("KO's 0.15 gradient alone (no other present modelled species at 0.15): %d groups: %s",
          sum(sc$gradient_alone),
          paste(sc$watershed_group_code[sc$gradient_alone], collapse = ", ")),
  sprintf("groups with a KO record on a line: %d; lines with a KO record: %d",
          sum(sc$ko_lines > 0), sum(sc$ko_lines)),
  sprintf("lines whose KO top lies more than 1 m from every other present modelled species' top: %d, in %d groups",
          sum(sc$ko_top_alone), sum(sc$ko_top_alone > 0))
)
writeLines(out, file.path(dir_out, "scale.txt"))
writeLines(out)
