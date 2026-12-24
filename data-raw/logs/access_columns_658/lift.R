# link#658: whether the grayling and kokanee barriers that blocked whole groups
# (data-raw/logs/access_disagree_349/groups_blocked.csv) lift at `default`'s
# rules as they stand, through the build's own lift step.
#
#   R_LIBS=<library holding fresh at DESCRIPTION's pin, where the shared one is
#     older> Rscript data-raw/logs/access_columns_658/lift.R
#
# For each group holding one of those barriers, prepares a scratch schema
# zz658_<wsg> up to the barrier overrides (load aux, observations, gradient,
# natural, overrides), reads it, and drops it. Nothing persisted is written:
# the lift step creates indexes on the barrier table it is given, so it is
# only ever given the scratch one. Loads the source tree, never the installed
# link.
#
# Writes lift.csv, one row per species and barrier:
#   held            the barrier is in the scratch natural_barriers
#   n_counting      distinct records above it that the rule counts: the rule's
#                   species, on or after its date, in observations_province
#                   (every group's records, each kept by its own group's
#                   species presence)
#   n_any_date      the same with no date floor
#   n_raw           records in bcfishobs.observations of those species on or
#                   after the date, with no presence filter, and raw_groups
#                   the groups they are filed under
#   lifted, lift_rule   what lnk_barrier_overrides() wrote
#   persisted_lift  whether fresh_default.barrier_overrides holds the lift (the
#                   build of link 0.78.2, at the thresholds of that day)

suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
out <- "data-raw/logs/access_columns_658"

blocked <- utils::read.csv(
  "data-raw/logs/access_disagree_349/groups_blocked.csv",
  stringsAsFactors = FALSE)
blocked <- blocked[blocked$species %in% c("gr", "ko"), ]
bar <- unique(data.frame(
  species = toupper(blocked$species),
  wsg = blocked$fwa_wsg,
  blue_line_key = blocked$blue_line_key,
  drm = blocked$downstream_route_measure))
bar <- bar[order(bar$species, bar$wsg, bar$drm, method = "radix"), ]

conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
cfg <- lnk_config("default")
loaded <- lnk_load_overrides(cfg)
rules <- .lnk_lift_rules(cfg, loaded)
rules <- rules[rules$species_code %in% c("GR", "KO"), ]
stopifnot(all(c("GR", "KO") %in% rules$species_code),
          all(rules$rule == "own"), !anyDuplicated(rules$species_code))
q <- function(sql, ...) DBI::dbGetQuery(conn, sprintf(sql, ...))
quoted <- function(x) paste0("'", x, "'", collapse = ", ")

res <- list()
for (w in sort(unique(bar$wsg), method = "radix")) {
  schema <- paste0("zz658_", tolower(w))
  # Refuse rather than overwrite a schema of this name someone else holds.
  if (nrow(q("SELECT 1 FROM pg_namespace WHERE nspname = '%s'", schema)) > 0) {
    stop("schema ", schema, " already exists", call. = FALSE)
  }
  lnk_pipeline_setup(conn, schema, overwrite = FALSE)
  .lnk_pipeline_prep_load_aux(conn, w, loaded, schema)
  .lnk_pipeline_prep_observations(conn, w, loaded, schema, cfg = cfg)
  .lnk_pipeline_prep_gradient(conn, w, loaded, schema,
                              .lnk_resolve_classes(NULL, cfg))
  .lnk_pipeline_prep_natural(conn, w, cfg, loaded, schema)
  .lnk_pipeline_prep_overrides(conn, cfg, loaded, schema)

  for (i in which(bar$wsg == w)) {
    b <- bar[i, ]
    r <- rules[rules$species_code == b$species, ]
    obs_sp <- toupper(trimws(strsplit(r$observation_species, ";",
                                      fixed = TRUE)[[1]]))
    since <- as.character(r$observation_date_min)
    at <- sprintf(
      "b.blue_line_key = %d AND b.downstream_route_measure = round(%s::numeric)",
      b$blue_line_key, format(b$drm, nsmall = 1, scientific = FALSE))
    upstream <- sprintf(
      "whse_basemapping.fwa_upstream(
         b.blue_line_key, b.downstream_route_measure,
         b.wscode_ltree, b.localcode_ltree,
         o.blue_line_key, o.downstream_route_measure,
         o.wscode, o.localcode, false, %s)", r$observation_buffer_m)
    count <- function(table, floor) {
      q("SELECT count(DISTINCT o.observation_key)::int AS n,
                string_agg(DISTINCT o.watershed_group_code, ' ') AS groups
           FROM %s.natural_barriers b JOIN %s o ON %s
          WHERE %s AND o.species_code IN (%s) %s",
        schema, table, upstream, at, quoted(obs_sp),
        if (floor) sprintf("AND o.observation_date >= '%s'", since) else "")
    }
    held <- q("SELECT 1 FROM %s.natural_barriers b WHERE %s", schema, at)
    counting <- count(paste0(schema, ".observations_province"), TRUE)
    any_date <- count(paste0(schema, ".observations_province"), FALSE)
    raw <- count("bcfishobs.observations", TRUE)
    lift <- q(
      "SELECT DISTINCT e.lift_rule FROM %s.barrier_override_evidence e
        WHERE e.species_code = '%s' AND e.blue_line_key = %d
          AND e.downstream_route_measure = round(%s::numeric)",
      schema, b$species, b$blue_line_key,
      format(b$drm, nsmall = 1, scientific = FALSE))
    lifted <- q(
      "SELECT 1 FROM %s.barrier_overrides b
        WHERE b.species_code = '%s' AND %s", schema, b$species, at)
    persisted <- q(
      "SELECT 1 FROM fresh_default.barrier_overrides b
        WHERE b.species_code = '%s' AND b.blue_line_key = %d
          AND abs(b.downstream_route_measure - %s) < 1", b$species,
      b$blue_line_key, format(b$drm, nsmall = 1, scientific = FALSE))
    res[[length(res) + 1L]] <- data.frame(
      species = b$species, wsg = w, blue_line_key = b$blue_line_key,
      downstream_route_measure = b$drm, held = nrow(held) > 0,
      threshold = r$observation_threshold, date_min = since,
      n_counting = counting$n, n_any_date = any_date$n, n_raw = raw$n,
      raw_groups = raw$groups, lifted = nrow(lifted) > 0,
      lift_rule = paste(sort(lift$lift_rule), collapse = " "),
      persisted_lift = nrow(persisted) > 0)
  }
  DBI::dbExecute(conn, sprintf("DROP SCHEMA %s CASCADE", schema))
  message(w, " done")
}
DBI::dbDisconnect(conn)
res <- do.call(rbind, res)
utils::write.csv(res, file.path(out, "lift.csv"), row.names = FALSE, na = "")
print(res)
