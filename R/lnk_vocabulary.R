# Output vocabulary (#414): one tracked table of permanent tokens that say
# what an output is, and the resolver that derives a build's tokens from its
# config. Four axes, each an input choice, never a result or a data vintage:
#
#   cut   how streams were cut: break sources in order, observation breaks,
#         gradient classes
#   acc   the access rules that decide which gradient positions cut (#326):
#         modelled species, per-species access gradients and observation
#         lifts, species presence
#   grad  how a segment's gradient was measured
#   flow  where a stream's discharge came from
#
# Threshold tuning, width against flow, and data vintage (observation records,
# the bcfishpass correction CSVs, FWA) get no token: the build record carries
# them (`config_hash`, `log_input`).

#' Read link's output vocabulary
#'
#' The table of tokens that name what an output is: how its streams were cut
#' (`cut`), which access rules decided where gradient barriers cut them
#' (`acc`), how its gradient was measured (`grad`) and where its discharge came
#' from (`flow`). [lnk_vocabulary_resolve()] matches a config against it, and
#' every [lnk_pipeline_run()] records the four tokens in its `<schema>.log`
#' row.
#'
#' Tokens are lowercase, never renamed and never reused. A changed definition
#' is a new token, and a retired token stays in the table so old names still
#' decode. Consumers read this table (or `inst/extdata/vocabulary.csv` at a
#' release tag) rather than copying it.
#'
#' A row added or retired on a branch names the release it ships in as
#' `next`: the merge cuts the version, and the release writes it into every
#' `next` before tagging (`data-raw/vocabulary_version_fill.R`), so a release
#' tag holds versions only.
#'
#' @return A data frame, one row per token, with columns `token`, `axis`
#'   (`cut`, `acc`, `grad` or `flow`), `definition` (prose), `spec` (the
#'   canonical string or digest [lnk_vocabulary_resolve()] matches),
#'   `introduced` (the link version that added it, or `next` before its
#'   release) and `retired` (the link version that retired it, `next` before
#'   that release, `NA` while live).
#'
#' @family vocabulary
#' @export
#'
#' @examples
#' v <- lnk_vocabulary_read()
#' v[, c("token", "axis", "introduced")]
lnk_vocabulary_read <- function() {
  path <- system.file("extdata", "vocabulary.csv", package = "link")
  if (!nzchar(path)) {
    stop("link's vocabulary.csv not found: is link installed?", call. = FALSE)
  }
  .lnk_vocabulary_read_path(path)
}

.lnk_vocabulary_read_path <- function(path) {
  v <- utils::read.csv(path, colClasses = "character", na.strings = "",
                       strip.white = FALSE, encoding = "UTF-8")
  cols <- c("token", "axis", "definition", "spec", "introduced", "retired")
  if (!identical(names(v), cols)) {
    stop("vocabulary.csv columns must be ", paste(cols, collapse = ", "),
         "; found ", paste(names(v), collapse = ", "), call. = FALSE)
  }
  # A blank key cell would match nothing and everything (NA comparisons), so
  # the table refuses it here rather than letting a resolve return NA.
  for (col in c("token", "axis", "spec", "introduced")) {
    bad <- which(is.na(v[[col]]) | !nzchar(trimws(v[[col]])))
    if (length(bad) > 0L) {
      stop("vocabulary.csv: blank ", col, " in row(s) ",
           paste(bad, collapse = ", "), call. = FALSE)
    }
  }
  # Any non-NA `retired` retires its token in the resolver, so a typo there
  # would retire one silently: both columns take a version or `next` (#523).
  for (col in c("introduced", "retired")) {
    x <- v[[col]]
    bad <- which(!is.na(x) & !.lnk_vocabulary_version_ok(x, next_ok = TRUE))
    if (length(bad) > 0L) {
      stop("vocabulary.csv: ", col, " must be a version (x.y.z) or next; ",
           "row(s) ", paste(bad, collapse = ", "), " hold ",
           paste0("'", x[bad], "'", collapse = ", "), call. = FALSE)
    }
  }
  v
}

.lnk_vocabulary_version_ok <- function(x, next_ok = FALSE) {
  grepl("^[0-9]+\\.[0-9]+\\.[0-9]+$", x) | (next_ok & x == "next")
}

# Write `version` into every `next` in the `introduced` and `retired` columns
# of the vocabulary file at `path`, keeping each cell's quoting and the file's
# line endings (#523). The release runs it once the version is cut
# (`data-raw/vocabulary_version_fill.R`). Only the last two fields of a line
# are rewritten, and the file is re-read afterwards: every other cell must be
# unchanged and no `next` left, or nothing is written. Returns the number of
# cells filled; with none the file is not touched.
.lnk_vocabulary_fill <- function(path, version) {
  ok <- is.character(version) && length(version) == 1L && !is.na(version) &&
    .lnk_vocabulary_version_ok(version)
  if (!ok) {
    stop("the version to fill must be one string x.y.z; got ",
         paste(format(version), collapse = ", "), call. = FALSE)
  }
  before <- .lnk_vocabulary_read_path(path)
  is_next <- function(x) !is.na(x) & x == "next"
  n <- sum(is_next(before$introduced)) + sum(is_next(before$retired))
  if (n == 0L) return(0L)
  txt <- rawToChar(readBin(path, "raw", file.size(path)))
  ends_nl <- endsWith(txt, "\n")
  lines <- strsplit(txt, "\n", fixed = TRUE)[[1]]
  fill <- function(f) {
    ifelse(f == "\"next\"", paste0("\"", version, "\""),
           ifelse(f == "next", version, f))
  }
  pat <- "^(.*,)(\"[^\"]*\"|[^,\"]*),(\"[^\"]*\"|[^,\"]*)(\r?)$"
  hit <- grepl(pat, lines, perl = TRUE, useBytes = TRUE)
  parts <- regmatches(lines[hit],
                      regexec(pat, lines[hit], perl = TRUE, useBytes = TRUE))
  lines[hit] <- vapply(parts, function(p) {
    paste0(p[2], fill(p[3]), ",", fill(p[4]), p[5])
  }, character(1))
  out <- paste(lines, collapse = "\n")
  if (ends_nl) out <- paste0(out, "\n")
  tmp <- tempfile(fileext = ".csv")
  on.exit(unlink(tmp), add = TRUE)
  writeBin(charToRaw(out), tmp)
  after <- .lnk_vocabulary_read_path(tmp)
  want <- before
  want$introduced[is_next(want$introduced)] <- version
  want$retired[is_next(want$retired)] <- version
  if (!identical(after, want)) {
    stop("vocabulary fill: re-reading the filled file did not give the ",
         "table with only its next cells filled; ", path, " is unchanged",
         call. = FALSE)
  }
  writeBin(charToRaw(out), path)
  n
}

#' Name a config's output in the vocabulary
#'
#' Derives each axis's specification from what a build under `cfg` would
#' actually read, and matches it against [lnk_vocabulary_read()]:
#'
#' - **cut:** the break sources in the order applied (`pipeline:
#'   break_order`, or its default), the observation breaks (`all` or
#'   `top_per_species`, and a digest of the record rule that decides which
#'   records cut, resolved as if every species were present; only when
#'   `observations` is a source) and the
#'   gradient classes streams are broken at (`pipeline: gradient_classes`,
#'   or bcfishpass's 15 / 20 / 25 / 30 %), and which of the definite
#'   barrier, barrier control and habitat classification files the bundle
#'   declares (their rows are data, which the build record carries).
#' - **acc:** a sha256 digest of the access rules, which decide where
#'   gradient barriers cut streams as well as what is accessible: the
#'   species the rules model, each species' `access_gradient_max` and
#'   `observation_*` lift parameters, the species presence table, which fish
#'   records make code 2 (`pipeline: observation_upstream`, resolved), the
#'   record rule resolved for every group in the presence table (which
#'   recorded codes count as which species, with their date floors and year
#'   limits: the pooling tracker, its species groups, the region lookup and
#'   `pipeline: observation_record_date`, link#470), and the
#'   access rules held elsewhere: the gradient class each access label maps
#'   to (in code) and the presence groups ([lnk_presence()]'s groups as the
#'   bundle's `presence_groups.csv` gives them, link#292). The
#'   digest is over the parsed values, so a change in quoting or column
#'   order is not a new rule set.
#' - **grad:** how a segment's gradient is read (`pipeline: gradient:`):
#'   `gradient=segment`, the segment's own (the value when absent), or for
#'   `source: parent` `gradient=parent;parent_cut=<cut token>`, the gradient
#'   of the segment of `minimal_config`'s network it lies in, where
#'   `<cut token>` is the token `minimal_config` resolves to. A
#'   `minimal_config` whose acc or flow spec differs from `cfg`'s is refused.
#' - **flow:** `pipeline: discharge_source` and `pipeline: discharge_fill`.
#'
#' A config whose specification matches no token, or only a retired one,
#' is refused: the new output gets a name (a row in
#' `inst/extdata/vocabulary.csv`) before anything is built.
#'
#' @param cfg An `lnk_config` object from [lnk_config()].
#' @param loaded Named list from [lnk_load_overrides()]. Loaded from `cfg`
#'   when `NULL`.
#'
#' @return A named character vector `c(cut = , acc = , grad = , flow = )`.
#'
#' @family vocabulary
#' @export
#'
#' @examples
#' lnk_vocabulary_resolve(lnk_config("default"))
#' lnk_vocabulary_resolve(lnk_config("bcfishpass"))
lnk_vocabulary_resolve <- function(cfg, loaded = NULL) {
  stopifnot(inherits(cfg, "lnk_config"))
  if (is.null(loaded)) loaded <- lnk_load_overrides(cfg)
  stopifnot(is.list(loaded))
  .lnk_vocabulary_match(.lnk_vocabulary_specs(cfg, loaded),
                        lnk_vocabulary_read(), cfg$name)
}

# The four specification strings for `cfg`, named by axis.
.lnk_vocabulary_specs <- function(cfg, loaded) {
  s <- c(cut  = .lnk_vocabulary_spec_cut(cfg, loaded),
         acc  = .lnk_vocabulary_spec_acc(cfg, loaded),
         flow = .lnk_vocabulary_spec_flow(cfg))
  # The parent gradient's spec reads the minimal config's specs, and refuses
  # one whose access or flow differ from these (R/lnk_gradient_parent.R).
  c(s[c("cut", "acc")], grad = .lnk_vocabulary_spec_grad(cfg, s),
    flow = s[["flow"]])
}

.lnk_vocabulary_spec_cut <- function(cfg, loaded) {
  order <- .lnk_break_order(cfg)
  # Names and values as the pipeline reads them: the name is the class a
  # gradient break is labelled with, which classify parses as its threshold.
  classes <- .lnk_resolve_classes(NULL, cfg)
  parts <- c(
    paste0("break_order=", paste(order, collapse = ",")),
    if ("observations" %in% order) {
      c(paste0("observation_breaks=", .lnk_observation_breaks(cfg)),
        # which records cut: the record rule (link#470)
        paste0("observation_records=", .lnk_record_rule_digest(cfg, loaded)))
    },
    paste0("gradient_classes=",
           paste(names(classes), .lnk_vocabulary_num(classes), sep = ":",
                 collapse = ",")),
    paste0("barrier_inputs=",
           paste(Filter(function(k) !is.null(loaded[[k]]),
                        .lnk_vocabulary_barrier_inputs),
                 collapse = ",")))
  paste(parts, collapse = ";")
}

# Bundle files whose presence, not just their rows, switches a cut or a lift
# on: definite barriers join every species' barrier set and cut streams, the
# control table prunes gradient barriers and lifts, and the habitat
# classification adds habitat lifts and the habitat end points cuts. Their
# rows are data vintage (the build record); whether the run has them is
# method, read from `loaded` as prepare reads it (`!is.null(loaded$<key>)`).
.lnk_vocabulary_barrier_inputs <- c(
  "user_barriers_definite", "user_barriers_definite_control",
  "user_habitat_classification")

.lnk_vocabulary_spec_flow <- function(cfg) {
  sprintf("discharge_source=%s;discharge_fill=%s",
          .lnk_discharge_source(cfg),
          tolower(as.character(.lnk_discharge_fill(cfg))))
}

# The access columns of parameters_fresh that move barriers: each species'
# access gradient and the observation lifts (RUNBOOK §7, "Who owns which
# parameters_fresh column").
.lnk_vocabulary_acc_cols <- c(
  "species_code", "access_gradient_max", "observation_threshold",
  "observation_date_min", "observation_buffer_m", "observation_species",
  "observation_control_apply")

.lnk_vocabulary_spec_acc <- function(cfg, loaded) {
  pf <- loaded$parameters_fresh
  pres <- loaded$wsg_species_presence
  if (is.null(pf) || is.null(pres)) {
    stop("config '", cfg$name, "': the acc axis needs parameters_fresh and ",
         "wsg_species_presence", call. = FALSE)
  }
  miss <- setdiff(.lnk_vocabulary_acc_cols, names(pf))
  if (length(miss) > 0L) {
    stop("config '", cfg$name, "': parameters_fresh lacks ",
         paste(miss, collapse = ", "), call. = FALSE)
  }
  pres <- pres[, c("watershed_group_code",
                   .lnk_presence_species_cols(pres)), drop = FALSE]
  # Rows are sorted before hashing, which is safe only while each key is
  # unique: the pipeline takes a species' first parameters_fresh row and
  # refuses a group with two presence rows (lnk_presence()).
  for (k in list(list(pf$species_code, "parameters_fresh species_code"),
                 list(pres$watershed_group_code,
                      "wsg_species_presence watershed_group_code"))) {
    dup <- unique(k[[1]][duplicated(k[[1]])])
    if (length(dup) > 0L) {
      stop("config '", cfg$name, "': duplicate ", k[[2]], ": ",
           paste(dup, collapse = ", "), call. = FALSE)
    }
  }
  # Two more rules decide access: the gradient classes a species' access
  # label maps to (in code), and which present species make another present
  # (the bundle's presence_groups.csv, #292). A change to either is a new
  # rule set.
  groups <- .lnk_presence_groups(loaded)
  # The record rule as the pipeline resolves it, so a tracker row, a species
  # group, a region boundary or a date floor that moves which records count
  # is a new rule set (link#470).
  records <- .lnk_observation_species_map(cfg, loaded,
                                          pres$watershed_group_code)
  # Further lift rules (link#236): each species' own rule is its
  # parameters_fresh row, digested above. Rule columns only, never date,
  # source or notes.
  lifts <- .lnk_lift_rules(cfg, loaded)
  lifts <- lifts[lifts$rule != "own",
                 c("species_code", "rule", "barrier_kinds",
                   .lnk_lift_rules_params), drop = FALSE]
  # Of the barrier rules (link#341), only those whose outcome can move access:
  # a `barrier` row moves barrier-below marks and per-crossing totals, never
  # access, and is named by config_hash and the logged rule set. None can yet.
  brules <- .lnk_barrier_rules(cfg, loaded)
  brules <- brules[brules$outcome != "barrier",
                   setdiff(names(.lnk_barrier_rules_builtin),
                           c("date", "source", "notes")), drop = FALSE]
  payload <- paste(
    paste0("species=", paste(cfg$species, collapse = ",")),
    paste0("observation_upstream=", .lnk_observation_upstream(cfg)),
    paste0("observation_record_date=", .lnk_observation_record_date(cfg)),
    paste0("access_classes=",
           paste(names(.lnk_classes_bcfp),
                 .lnk_vocabulary_num(.lnk_classes_bcfp), sep = ":",
                 collapse = ",")),
    paste0("presence_groups=",
           paste(names(groups),
                 vapply(groups, paste, character(1), collapse = ","),
                 sep = ":", collapse = ";")),
    .lnk_vocabulary_canonical(pf[, .lnk_vocabulary_acc_cols, drop = FALSE]),
    .lnk_vocabulary_canonical(pres),
    .lnk_vocabulary_canonical(records),
    .lnk_vocabulary_canonical(lifts),
    .lnk_vocabulary_canonical(brules),
    sep = "\n--\n")
  paste0("sha256:",
         digest::digest(payload, algo = "sha256", serialize = FALSE))
}

# A double as text that reads back to the same double: as.character() where
# it round-trips (0.15), 17 significant digits where it does not
# (0.15000000000000002), so two values the pipeline compares differently
# never share a spec.
.lnk_vocabulary_num <- function(x) {
  out <- as.character(x)
  lossy <- !is.na(x) & as.numeric(out) != x
  out[lossy] <- sprintf("%.17g", x[lossy])
  unname(out)
}

# A data frame as text that does not depend on how its file was written:
# columns by name, rows sorted, each value as R reads it (doubles exactly), with
# NA kept apart from "" and the delimiters escaped. Values are never folded
# (no trimming, no "t" = "TRUE"): readers of these tables test values
# exactly (`.lnk_wsg_species_present()` counts only "t"), so two spellings
# can model different species and must digest differently. Radix sorts are
# C-locale, so the digest does not depend on the session's collation.
.lnk_vocabulary_canonical <- function(df) {
  df <- as.data.frame(df, stringsAsFactors = FALSE)
  cols <- sort(names(df), method = "radix")
  enc <- function(v) {
    num <- is.double(v) && !inherits(v, c("Date", "POSIXt", "difftime"))
    out <- if (num) .lnk_vocabulary_num(v) else as.character(v)
    out <- gsub("\\", "\\\\", out, fixed = TRUE)
    out <- gsub("\t", "\\t", out, fixed = TRUE)
    out <- gsub("\n", "\\n", out, fixed = TRUE)
    out[is.na(v)] <- "\\N"
    out
  }
  header <- paste(enc(cols), collapse = "\t")
  if (nrow(df) == 0L) return(header)
  txt <- matrix(vapply(cols, function(c) enc(df[[c]]), character(nrow(df))),
                nrow = nrow(df))
  rows <- apply(txt, 1L, paste, collapse = "\t")
  paste(c(header, sort(rows, method = "radix")), collapse = "\n")
}

# Match each axis's spec to one live token, or refuse with the spec that
# needs a row.
.lnk_vocabulary_match <- function(specs, vocab, name = "") {
  out <- vapply(names(specs), function(axis) {
    hit <- vocab[which(vocab$axis == axis & vocab$spec == specs[[axis]]), ,
                 drop = FALSE]
    live <- hit[is.na(hit$retired), , drop = FALSE]
    if (nrow(live) == 1L) return(live$token)
    if (nrow(live) > 1L) {
      stop("vocabulary.csv: ", nrow(live), " live ", axis, " tokens share ",
           "one spec (", paste(live$token, collapse = ", "), ")",
           call. = FALSE)
    }
    if (nrow(hit) > 0L) {
      stop("config '", name, "': its ", axis, " spec matches only the ",
           "retired token ", paste(hit$token, collapse = ", "),
           "; a build under a retired definition needs a new token in ",
           "inst/extdata/vocabulary.csv", call. = FALSE)
    }
    stop("config '", name, "': no ", axis, " token in ",
         "inst/extdata/vocabulary.csv has the spec\n  ", specs[[axis]],
         "\nAdd a row naming this output before building it ",
         "(RUNBOOK, \"Output vocabulary\")", call. = FALSE)
  }, character(1))
  names(out) <- names(specs)
  out
}
