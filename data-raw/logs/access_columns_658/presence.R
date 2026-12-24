# link#658: which groups each bundle marks for grayling and kokanee, for the
# groups research/access_columns.md names. No database.
#
#   R_LIBS=<library holding fresh at DESCRIPTION's pin, where the shared one is
#     older> Rscript data-raw/logs/access_columns_658/presence.R
#
# Writes presence.csv: one row per bundle, species and group, `marked` as the
# bundle's loaded wsg_species_presence has it, with the count of all groups
# marking the species in `n_groups_marked`. Loads the source tree.

suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
out <- "data-raw/logs/access_columns_658"

groups <- c("BULL", "ELKR", "TURN", "KOTL", "UKEC", "CARP", "NATR", "PARS",
            "PCEA", "FINA", "FINL", "UPCE")
res <- list()
for (config in c("default", "bcfishpass")) {
  loaded <- lnk_load_overrides(lnk_config(config))
  p <- loaded$wsg_species_presence
  for (sp in c("gr", "ko")) {
    if (!sp %in% names(p)) next
    marked <- p$watershed_group_code[.lnk_flag_true(p[[sp]]) %in% TRUE]
    res[[length(res) + 1L]] <- data.frame(
      config = config, species = toupper(sp), wsg = groups,
      marked = groups %in% marked, n_groups_marked = length(marked))
  }
}
res <- do.call(rbind, res)
utils::write.csv(res, file.path(out, "presence.csv"), row.names = FALSE)
print(res)
