#!/usr/bin/env Rscript
# predicates.R — the habitat predicates lnk_habitat_validate() reads, written
# out for every bundle and size model, and each species with both a habitat
# threshold row and a parameters_fresh.csv row, so two fresh versions can be
# compared (#730). No build runs that function. Reads no database.
#
# Usage, from a link tree with its library:
#   R_LIBS=<library> Rscript <this file> <link tree> <out csv>
# Then: Rscript <this file> compare <before csv> <after csv>
args <- commandArgs(trailingOnly = TRUE)
if (args[1] == "compare") {
  b <- utils::read.csv(args[2], colClasses = "character")
  a <- utils::read.csv(args[3], colClasses = "character")
  if (!nrow(b) || !identical(b, a)) stop("the predicates differ", call. = FALSE)
  if (length(unique(b$text)) < 20L) stop("too few distinct predicates to tell", call. = FALSE)
  cat(sprintf("%d bundles, %d cases (bundle, species, size model, with and without the near-river table), %d of them refused without the table; %d distinct texts: identical\n",
              length(unique(b$config)),
              nrow(unique(b[c("config", "species", "model", "match")])),
              sum(b$part == "refused"), length(unique(b$text))))
  quit(status = 0)
}
suppressPackageStartupMessages(pkgload::load_all(args[1], quiet = TRUE, helpers = FALSE))
configs <- list.dirs(file.path(args[1], "inst/extdata/configs"), full.names = FALSE,
                     recursive = FALSE)
out <- NULL
for (cf in configs) {
  cfg <- lnk_config(cf)
  loaded <- lnk_load_overrides(cfg)
  params <- fresh::frs_params(csv = .lnk_habitat_thresholds_csv(cfg), rules_yaml = cfg$rules)
  for (sp in names(params)) {
    if (!sp %in% loaded$parameters_fresh$species_code) next
    spp <- .lnk_hv_sp_params(params, loaded$parameters_fresh, sp)
    for (model in c("cw", "mad")) for (match in c("none", "line")) {
      p <- if (match == "none") {
        # a rule with a near_river pair is refused without its table: the
        # refusal is the answer compared
        tryCatch(fresh::frs_habitat_predicates(spp, model = model),
                 error = function(e) list(refused = conditionMessage(e)))
      } else {
        fresh::frs_habitat_predicates(spp, model = model, near_river_table = "x.near",
                                      near_river_lfid = TRUE)
      }
      txt <- vapply(p, function(v) paste(as.character(v), collapse = " || "), "")
      out <- rbind(out, data.frame(config = cf, species = sp, model = model, match = match,
                                   part = names(p), text = unname(txt)))
    }
  }
}
utils::write.csv(out, args[2], row.names = FALSE)
