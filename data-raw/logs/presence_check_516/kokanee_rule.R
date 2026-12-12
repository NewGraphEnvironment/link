# kokanee_rule.R — the knowledge repository's kokanee presence rule, applied to
# default's pending KO rows (link#516, backlog move 29, #553). No database.
#
#   Rscript data-raw/logs/presence_check_516/kokanee_rule.R   (repo root)
#
# The rule (knowledge research/kokanee_sockeye.md at eea8bb0a, "The rule, in
# link's fields"), over the groups whose KO row is absent_recorded:
#   present        n_lake_records - n_known_sockeye_lake > 0  (a record in a lake
#                  not on DFO's list of known sockeye lakes), or
#                  n_above_barrier - n_ko_no_lake > 0  (a record above a barrier
#                  that blocks O. nerka, with a lake above that barrier);
#   not supported  every counting record above a barrier with no lake above it;
#   undecided      otherwise.
# The owner adopted it at #553's plan gate (2026-12-12): KO records only (no SK
# records above a barrier), introduced kokanee counted (no historical-zone
# filter), the undecided groups kept absent.
#
# First it reproduces knowledge's published counts from the measures knowledge
# read (presence_check_501/measures.csv, held to its md5) and stops on any miss,
# so the rule below reads the columns as knowledge did. Then it applies the rule
# to this move's measures (presence_check_516/measures.csv) and writes
# kokanee_calls.csv: one row per pending KO group, the call, the columns read,
# and the call on the earlier measures.

dir_out <- file.path("data-raw", "logs", "presence_check_516")
f_old <- file.path("data-raw", "logs", "presence_check_501", "measures.csv")
f_new <- file.path(dir_out, "measures.csv")
md5_old <- "234bf7d848428d2fde292946b9cac88d"
if (!identical(unname(tools::md5sum(f_old)), md5_old)) {
  stop(f_old, " is not md5 ", md5_old)
}

read_meas <- function(f) {
  m <- utils::read.csv(f, stringsAsFactors = FALSE, na.strings = c("", "NA"))
  cols <- c("watershed_group_code", "species_code", "flag", "n_counting",
            "n_sites", "n_above_barrier", "n_ko_no_lake", "n_lake_records",
            "n_known_sockeye_lake", "n_hist_zone")
  miss <- setdiff(cols, names(m))
  if (length(miss) > 0L) stop(f, " lacks ", paste(miss, collapse = ", "))
  m
}

# The rule and its variants on one measures file's pending KO rows.
judge <- function(m) {
  ko <- m[m$species_code == "KO", ]
  sk <- m[m$species_code == "SK", ]
  p <- ko[!is.na(ko$flag) & ko$flag == "absent_recorded", ]
  p <- p[order(p$watershed_group_code, method = "radix"), ]
  if (any(p$n_known_sockeye_lake > p$n_lake_records) ||
      any(p$n_ko_no_lake > p$n_above_barrier)) {
    stop("a subset count exceeds its set")
  }
  lake_other <- p$n_lake_records - p$n_known_sockeye_lake > 0
  above_lake <- p$n_above_barrier - p$n_ko_no_lake > 0
  classify <- function(present) {
    nolake_only <- !present & p$n_ko_no_lake > 0 & p$n_ko_no_lake == p$n_counting
    cls <- ifelse(present, "present",
                  ifelse(nolake_only, "not supported", "undecided"))
    stopifnot(length(cls) == nrow(p), !anyNA(cls))
    cls
  }
  rule <- lake_other | above_lake
  a1 <- p$n_lake_records > 0 | p$n_sites >= 2
  list(
    p = p, lake_other = lake_other, above_lake = above_lake,
    call = classify(rule),
    variants = c(
      rule = sum(rule),
      sk_above = sum(rule | p$watershed_group_code %in%
                       sk$watershed_group_code[sk$n_above_barrier > 0]),
      hist_zone = sum(rule & p$n_hist_zone > 0),
      lake_or_two_sites = sum(a1),
      above_with_lake = sum(above_lake),
      lake_or_two_sites_less_sockeye_only = sum(
        a1 & !(p$n_lake_records > 0 & p$n_lake_records == p$n_known_sockeye_lake))
    ),
    a1 = a1
  )
}

check <- function(label, got, want) {
  if (!identical(as.integer(got), as.integer(want))) {
    stop(label, ": ", got, ", knowledge states ", want)
  }
}

# -- knowledge's counts, reproduced from the measures it read ------------------
old <- judge(read_meas(f_old))
p <- old$p
in_sk <- p$n_known_sockeye_lake > 0
check("KO rows absent_recorded", nrow(p), 137L)
check("records in known sockeye lakes", sum(in_sk), 37L)
check("of those, none above a barrier", sum(in_sk & p$n_above_barrier == 0), 10L)
check("a lake record or two sites", sum(old$a1), 132L)
check("above a barrier with no lake above it",
      sum(p$n_above_barrier > 0 & p$n_ko_no_lake > 0), 15L)
check("rule: in a lake not on the sockeye list", sum(old$lake_other), 117L)
check("rule: above a barrier with a lake above", sum(old$above_lake), 91L)
check("rule: both", sum(old$lake_other & old$above_lake), 82L)
check("rule: present", sum(old$call == "present"), 126L)
check("rule: undecided", sum(old$call == "undecided"), 11L)
check("rule: not supported", sum(old$call == "not supported"), 0L)
want <- c(rule = 126L, sk_above = 128L, hist_zone = 54L, lake_or_two_sites = 132L,
          above_with_lake = 91L, lake_or_two_sites_less_sockeye_only = 126L)
for (v in names(want)) check(paste("variant", v), old$variants[[v]], want[[v]])
undecided_old <- p$watershed_group_code[old$call == "undecided"]
check_set <- c("ADMS", "DRIR", "KISP", "LHAF", "LPCE", "MCGR", "MORR", "STUR",
               "SUST", "TABR", "UTRE")
if (!identical(sort(undecided_old, method = "radix"), check_set)) {
  stop("the undecided groups are not knowledge's eleven: ",
       paste(undecided_old, collapse = ", "))
}

# -- the rule on this move's measures ------------------------------------------
new <- judge(read_meas(f_new))
q <- new$p
earlier <- stats::setNames(old$call, p$watershed_group_code)
calls <- data.frame(
  watershed_group_code = q$watershed_group_code,
  call = new$call,
  n_counting = q$n_counting,
  n_lake_records = q$n_lake_records,
  n_known_sockeye_lake = q$n_known_sockeye_lake,
  n_above_barrier = q$n_above_barrier,
  n_ko_no_lake = q$n_ko_no_lake,
  n_sites = q$n_sites,
  n_hist_zone = q$n_hist_zone,
  lake_not_sockeye = new$lake_other,
  above_barrier_lake_above = new$above_lake,
  call_earlier = unname(earlier[q$watershed_group_code]),
  stringsAsFactors = FALSE
)
utils::write.csv(calls, file.path(dir_out, "kokanee_calls.csv"), row.names = FALSE,
                 na = "")
moved <- calls[is.na(calls$call_earlier) | calls$call != calls$call_earlier, ]
lines <- c(
  sprintf("kokanee rule (#516): %s md5 %s reproduces knowledge's counts", f_old, md5_old),
  sprintf("new measures: %s md5 %s", f_new, unname(tools::md5sum(f_new))),
  sprintf("pending KO groups (absent_recorded): %d", nrow(q)),
  sprintf("calls: %s", paste(sprintf("%s %d", names(table(calls$call)),
                                      as.integer(table(calls$call))),
                              collapse = "; ")),
  sprintf("undecided: %s",
          paste(calls$watershed_group_code[calls$call == "undecided"],
                collapse = ", ")),
  sprintf("groups whose call moved from the earlier measures: %s",
          if (nrow(moved) == 0L) "none" else
            paste(moved$watershed_group_code, collapse = ", "))
)
writeLines(lines, file.path(dir_out, "kokanee_rule.txt"))
writeLines(lines)
