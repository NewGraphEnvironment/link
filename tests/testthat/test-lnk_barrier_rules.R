# Which crossings are human-made barriers, as rules (link#341).

rules_df <- function(...) {
  rows <- list(...)
  do.call(rbind, lapply(rows, function(r) {
    d <- data.frame(rule_id = "status", applies_to = "*",
                    source_table = "crossings", column_name = "barrier_status",
                    operator = "in", value = "BARRIER;POTENTIAL", species = "*",
                    outcome = "barrier", date = "2026-11-24", source = "test",
                    notes = "", stringsAsFactors = FALSE)
    for (k in names(r)) d[[k]] <- r[[k]]
    d
  }))
}

test_that("a bundle with no rules table runs the built-in status rule", {
  r <- .lnk_barrier_rules(list(), list())
  expect_equal(r$rule_id, "status")
  expect_equal(r$value, "BARRIER;POTENTIAL")
})

test_that("bcfishpass ships the one reproducing row", {
  for (b in c("bcfishpass")) {
    cfg <- lnk_config(b)
    r <- .lnk_barrier_rules(cfg, lnk_load_overrides(cfg))
    expect_equal(nrow(r), 1L, info = b)
    for (k in c("rule_id", "applies_to", "source_table", "column_name", "operator",
                "value", "species", "outcome")) {
      expect_identical(r[[k]], .lnk_barrier_rules_builtin[[k]], info = paste(b, k))
    }
  }
})

test_that("a bad rule is refused at load", {
  ld <- function(...) list(parameters_barrier_rules = rules_df(list(...)))
  expect_error(.lnk_barrier_rules(list(), ld(source_table = "dams")),
               "unknown source_table: dams")
  expect_error(.lnk_barrier_rules(list(), ld(operator = "like")),
               "unknown operator: like")
  expect_error(.lnk_barrier_rules(list(), ld(species = "BT")),
               "species must be '\\*'")
  expect_error(.lnk_barrier_rules(list(), ld(outcome = "blocks")),
               "outcome must be 'barrier'")
  expect_error(.lnk_barrier_rules(list(), ld(applies_to = "PSCIS;FOO")),
               "applies_to")
  expect_error(.lnk_barrier_rules(list(), ld(value = "")),
               "a value is needed")
  expect_error(.lnk_barrier_rules(list(), ld(column_name = "x; DROP")),
               "column_name must be a lower-case name")
  expect_error(.lnk_barrier_rules(list(), ld(rule_id = "1x")), "rule_id")
  expect_error(.lnk_barrier_rules(list(), list(parameters_barrier_rules =
                                                 rules_df(list())[0, ])),
               "no rows")
})

# A scratch crossings table: three real PSCIS crossings (49: outlet drop 1.3 m,
# BARRIER; 433: no measurements, PASSABLE; 99: no drop, slope x length 260,
# POTENTIAL), a modelled crossing (POTENTIAL) and a dam (PASSABLE).
local_crossings <- function(conn, env = parent.frame()) {
  s <- paste0("zz_lnk_t341_", Sys.getpid(), "_", sample.int(1e6, 1))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", s))
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s)),
               envir = env)
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.crossings AS
     SELECT * FROM (VALUES
       ('49', 'PSCIS', 'BARRIER', 'ASSESSED'),
       ('433', 'PSCIS', 'PASSABLE', 'ASSESSED'),
       ('99', 'PSCIS', 'POTENTIAL', 'ASSESSED'),
       ('1000000001', 'MODELLED_CROSSINGS', 'POTENTIAL', NULL),
       ('d1', 'CABD', 'PASSABLE', NULL))
       v(aggregated_crossings_id, crossing_source, barrier_status, pscis_status)", s))
  DBI::dbExecute(conn, sprintf(
    "ALTER TABLE %1$s.crossings
       ADD COLUMN crossing_feature_type text, ADD COLUMN dam_name text,
       ADD COLUMN linear_feature_id bigint, ADD COLUMN blue_line_key integer,
       ADD COLUMN watershed_key integer,
       ADD COLUMN downstream_route_measure double precision,
       ADD COLUMN wscode_ltree ltree, ADD COLUMN localcode_ltree ltree,
       ADD COLUMN watershed_group_code text,
       ADD COLUMN geom geometry(PointZ, 3005)", s))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.crossings SET blue_line_key = 1, watershed_key = 1,
            downstream_route_measure = 10, watershed_group_code = 'TEST',
            geom = ST_SetSRID(ST_MakePoint(1, 1, 0), 3005)", s))
  s
}

rule_ids <- function(conn, s) {
  d <- DBI::dbGetQuery(conn, sprintf(
    "SELECT aggregated_crossings_id AS id, barrier_rule_id AS r
       FROM %s.crossings ORDER BY 1", s))
  stats::setNames(d$r, d$id)
}

test_that("the reproducing row selects exactly the status set (DB)", {
  conn <- skip_if_no_db()
  s <- local_crossings(conn)
  .lnk_barrier_rules_apply(conn, s, .lnk_barrier_rules_builtin)
  r <- rule_ids(conn, s)
  expect_equal(names(r)[!is.na(r)], c("1000000001", "49", "99"))
  expect_true(all(r[!is.na(r)] == "status"))
})

test_that("AND within a rule_id, OR across, scoped by source, NULL only by is_null (DB)", {
  conn <- skip_if_no_db()
  s <- local_crossings(conn)
  rules <- rules_df(
    # measured: outlet drop over 0.6 m, or slope x length over 120, PSCIS only
    list(rule_id = "drop", applies_to = "PSCIS", source_table = "pscis_assessment",
         column_name = "outlet_drop", operator = ">", value = "0.6"),
    list(rule_id = "slope", applies_to = "PSCIS", source_table = "pscis_assessment",
         column_name = "slope_length", operator = ">", value = "120"),
    # unassessed in the view: keep the province's result (both rows of one rule)
    list(rule_id = "unmeasured", applies_to = "PSCIS",
         source_table = "pscis_assessment", column_name = "outlet_drop",
         operator = "is_null", value = NA),
    list(rule_id = "unmeasured", applies_to = "PSCIS"),
    # the rest keep the modelled or dam status
    list(rule_id = "status", applies_to = "MODELLED_CROSSINGS;CABD"))
  .lnk_barrier_rules_apply(conn, s, rules)
  r <- rule_ids(conn, s)
  expect_identical(r[["49"]], "drop")        # drop 1.3; slope x length 22
  expect_identical(r[["99"]], "slope")       # drop 0, slope x length 260
  expect_true(is.na(r[["433"]]))             # no measurements, and PASSABLE
  expect_identical(r[["1000000001"]], "status")
  expect_true(is.na(r[["d1"]]))              # a passable dam
  # order of rows means nothing, and a crossing matching two rules names both
  both <- rules_df(
    list(rule_id = "zz", applies_to = "PSCIS", source_table = "pscis_assessment",
         column_name = "outlet_drop", operator = ">=", value = "1"),
    list(rule_id = "aa"))
  .lnk_barrier_rules_apply(conn, s, both[2:1, ])
  r1 <- rule_ids(conn, s)
  .lnk_barrier_rules_apply(conn, s, both)
  expect_identical(rule_ids(conn, s), r1)
  expect_identical(r1[["49"]], "aa;zz")
})

test_that("a rule cannot reach a column its source lacks, nor inject SQL (DB)", {
  conn <- skip_if_no_db()
  s <- local_crossings(conn)
  expect_error(.lnk_barrier_rules_apply(conn, s, rules_df(list(column_name = "nope"))),
               "crossings has no column nope")
  expect_error(.lnk_barrier_rules_apply(conn, s, rules_df(list(
    source_table = "pscis_assessment", column_name = "outlet_drop", operator = ">",
    value = "0; DROP TABLE x"))), "not a number")
  # a text value is quoted, so it is compared, never run
  .lnk_barrier_rules_apply(conn, s, rules_df(list(
    operator = "=", value = "BARRIER'; DROP TABLE crossings; --")))
  expect_true(all(is.na(rule_ids(conn, s))))
})

test_that("a non-reproducing rule file moves the four barrier sets alike (DB)", {
  conn <- skip_if_no_db()
  s <- local_crossings(conn)
  # Only crossing 49 is a barrier under this file; under status 49, 99 and the
  # modelled crossing are.
  .lnk_barrier_rules_apply(conn, s, rules_df(list(
    rule_id = "drop", applies_to = "PSCIS", source_table = "pscis_assessment",
    column_name = "outlet_drop", operator = ">", value = "0.6")))
  lnk_barriers_emit(conn, s)
  ids <- function(t, col) DBI::dbGetQuery(conn, sprintf(
    "SELECT %s AS id FROM %s.%s ORDER BY 1", col, s, t))$id
  expect_equal(ids("barriers_anthropogenic", "barriers_anthropogenic_id"), "49")
  expect_equal(ids("barriers_pscis", "barriers_pscis_id"), "49")
  expect_equal(ids("barriers_dams", "barriers_dams_id"), character(0))
  # unify's anthropogenic source reads the same predicate
  expect_identical(.lnk_sql_barrier_selected(conn, s),
                   "barrier_rule_id IS NOT NULL")
})

test_that("a caller's crossings with no barrier_rule_id falls back to status (DB)", {
  conn <- skip_if_no_db()
  s <- local_crossings(conn)
  expect_identical(.lnk_sql_barrier_selected(conn, s, alias = "c"),
                   "c.barrier_status IN ('BARRIER', 'POTENTIAL')")
  lnk_barriers_emit(conn, s)
  expect_equal(nrow(DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM %s.barriers_anthropogenic", s))), 3L)
})

test_that("a pscis_assessment row must be scoped to PSCIS (round 1)", {
  ld <- list(parameters_barrier_rules = rules_df(list(
    source_table = "pscis_assessment", column_name = "outlet_drop",
    operator = "is_null", value = NA, applies_to = "*")))
  expect_error(.lnk_barrier_rules(list(), ld), "must have applies_to PSCIS")
  ld$parameters_barrier_rules$applies_to <- "PSCIS;CABD"
  expect_error(.lnk_barrier_rules(list(), ld), "must have applies_to PSCIS")
  ld$parameters_barrier_rules$applies_to <- "PSCIS"
  expect_no_error(.lnk_barrier_rules(list(), ld))
})


# -- our own field assessments (link#557) ------------------------------------

fa_row <- function(...) {
  r <- list(stream_crossing_id = "", modelled_crossing_id = "1",
            assessment_date = "2025-08-01", barrier_result_code = "PASSABLE",
            crossing_type_code = "", crossing_subtype_code = "",
            diameter_or_span = "", length_or_width = "", outlet_drop = "",
            culvert_slope = "", stream_width_ratio = "", final_score = "",
            assessor = "", source = "", source_ref = "form 1",
            reviewer_name = "", review_date = "", notes = "")
  over <- list(...)
  r[names(over)] <- over
  as.data.frame(r, stringsAsFactors = FALSE)
}

# default's three rules, written out (decision 6 of link#552)
rules_field <- function() {
  rules_df(
    list(rule_id = "dam_status", applies_to = "CABD"),
    list(rule_id = "status_unassessed", applies_to = "PSCIS;MODELLED_CROSSINGS"),
    list(rule_id = "status_unassessed", applies_to = "PSCIS;MODELLED_CROSSINGS",
         source_table = "field_assessment", column_name = "barrier_result_code",
         operator = "is_null", value = NA),
    list(rule_id = "field_assessment", applies_to = "PSCIS;MODELLED_CROSSINGS",
         source_table = "field_assessment", column_name = "barrier_result_code"))
}

test_that("default ships the three field-assessment rules; its family inherits them (#557)", {
  for (b in c("default", "default_tuned", "default_parent", "default_minimal")) {
    cfg <- lnk_config(b)
    ld <- lnk_load_overrides(cfg)
    r <- .lnk_barrier_rules(cfg, ld)
    expect_identical(sort(unique(r$rule_id)),
                     c("dam_status", "field_assessment", "status_unassessed"),
                     info = b)
    r$value[!is.na(r$value) & !nzchar(r$value)] <- NA_character_
    expect_identical(r[, c("rule_id", "applies_to", "source_table", "column_name",
                           "operator", "value")],
                     .lnk_barrier_rules(list(), list(
                       parameters_barrier_rules = rules_field(),
                       crossing_assessments_link = fa_row()))[
                       , c("rule_id", "applies_to", "source_table",
                           "column_name", "operator", "value")], info = b)
    expect_identical(nrow(.lnk_crossing_assessments_link(ld)), 0L, info = b)
  }
})

test_that("a field_assessment row is scoped to PSCIS and modelled crossings, and needs the table (#557)", {
  ld <- function(scope, table = fa_row()) {
    list(parameters_barrier_rules = rules_df(list(
      source_table = "field_assessment", column_name = "barrier_result_code",
      operator = "is_null", value = NA, applies_to = scope)),
      crossing_assessments_link = table)
  }
  expect_error(.lnk_barrier_rules(list(), ld("*")), "field_assessment row must")
  expect_error(.lnk_barrier_rules(list(), ld("CABD")), "field_assessment row must")
  expect_error(.lnk_barrier_rules(list(), ld("PSCIS;CABD")),
               "field_assessment row must")
  expect_no_error(.lnk_barrier_rules(list(), ld("PSCIS;MODELLED_CROSSINGS")))
  expect_no_error(.lnk_barrier_rules(list(), ld("MODELLED_CROSSINGS")))
  expect_error(.lnk_barrier_rules(list(), ld("PSCIS", table = NULL)),
               "declares no crossing_assessments_link")
})

test_that("a bad field assessment row is refused before a run opens (#557)", {
  chk <- function(t) {
    .lnk_barrier_rules(list(), list(parameters_barrier_rules = rules_field(),
                                    crossing_assessments_link = t))
  }
  expect_no_error(chk(fa_row()))
  expect_error(chk(fa_row()[, -4]), "lacks column\\(s\\): barrier_result_code")
  expect_error(chk(rbind(fa_row(), fa_row())), "two rows for one crossing")
  expect_error(chk(rbind(fa_row(stream_crossing_id = "9"),
                         fa_row(stream_crossing_id = "9",
                                modelled_crossing_id = "2"))),
               "two rows for one crossing")
  expect_error(chk(fa_row(modelled_crossing_id = "")), "needs a stream_crossing_id")
  expect_error(chk(fa_row(modelled_crossing_id = "1.5")), "whole numbers")
  # link's aggregated id copied by mistake, and an id past 2^31 (code-check)
  expect_error(chk(fa_row(modelled_crossing_id = "1001800041")),
               "own id: modelled_crossing_id 1001800041")
  expect_error(chk(fa_row(stream_crossing_id = "3000000000")),
               "not a crossing's own id")
  expect_no_error(chk(fa_row(modelled_crossing_id = "24764263")))
  expect_error(chk(fa_row(barrier_result_code = "")), "barrier_result_code")
  expect_error(chk(fa_row(barrier_result_code = "blocked")), "barrier_result_code")
  expect_error(chk(fa_row(assessment_date = "")), "assessment_date")
  expect_error(chk(fa_row(assessment_date = "2025-13-01")), "assessment_date")
  expect_error(chk(fa_row(review_date = "soon")), "review_date")
  expect_error(chk(fa_row(outlet_drop = "0.4 m")), "outlet_drop")
  expect_error(chk(fa_row(source_ref = "")), "source_ref")
  got <- .lnk_crossing_assessments_link(list(
    crossing_assessments_link = fa_row(outlet_drop = "0.4")))
  expect_identical(got$outlet_drop, 0.4)
  expect_identical(got$modelled_crossing_id, 1L)
  expect_true(is.na(got$stream_crossing_id))
  # and through the vocabulary, so a run never opens
  cfg <- lnk_config("default")
  l <- lnk_load_overrides(cfg)
  l$crossing_assessments_link <- fa_row(barrier_result_code = "blocked")
  expect_error(lnk_vocabulary_resolve(cfg, l), "barrier_result_code")
})

# The fixture again, with a dam that is a barrier, a passable modelled crossing,
# and the PSCIS build's matches: PSCIS 99 is matched to modelled crossing 7,
# so 7 is not in crossings.
local_crossings_fa <- function(conn, rows, env = parent.frame()) {
  s <- local_crossings(conn, env = env)
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.crossings (aggregated_crossings_id, crossing_source,
            barrier_status, blue_line_key, watershed_key,
            downstream_route_measure, watershed_group_code, geom)
     VALUES ('1000000005', 'MODELLED_CROSSINGS', 'PASSABLE', 1, 1, 10, 'TEST',
             ST_SetSRID(ST_MakePoint(1, 1, 0), 3005)),
            ('d2', 'CABD', 'BARRIER', 1, 1, 10, 'TEST',
             ST_SetSRID(ST_MakePoint(1, 1, 0), 3005))", s))
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.pscis AS SELECT * FROM (VALUES
       (49, NULL::integer), (433, NULL), (99, 7))
       v(stream_crossing_id, modelled_crossing_id)", s))
  .lnk_crossing_assessments_link_stage(
    conn, s, list(crossing_assessments_link = rows))
  s
}

test_that("default's rules on an empty table select exactly the status set (#557, DB)", {
  conn <- skip_if_no_db()
  s <- local_crossings_fa(conn, fa_row()[0, ])
  .lnk_barrier_rules_apply(conn, s, .lnk_barrier_rules_builtin)
  status <- rule_ids(conn, s)
  .lnk_barrier_rules_apply(conn, s, rules_field())
  r <- rule_ids(conn, s)
  expect_identical(names(r)[!is.na(r)], names(status)[!is.na(status)])
  expect_identical(r[["d2"]], "dam_status")
  expect_identical(r[["49"]], "status_unassessed")
})

test_that("a field assessment rules its crossing, in all four barrier sets (#557, DB)", {
  conn <- skip_if_no_db()
  rows <- rbind(
    fa_row(modelled_crossing_id = "1", barrier_result_code = "PASSABLE"),
    fa_row(modelled_crossing_id = "5", barrier_result_code = "BARRIER"),
    fa_row(stream_crossing_id = "433", modelled_crossing_id = "",
           barrier_result_code = "BARRIER"),
    fa_row(modelled_crossing_id = "7", barrier_result_code = "PASSABLE"))
  s <- local_crossings_fa(conn, rows)
  sets <- function() {
    ids <- function(t, col) DBI::dbGetQuery(conn, sprintf(
      "SELECT %s AS id FROM %s.%s ORDER BY 1", col, s, t))$id
    lnk_barriers_emit(conn, s)
    list(anth = ids("barriers_anthropogenic", "barriers_anthropogenic_id"),
         pscis = ids("barriers_pscis", "barriers_pscis_id"),
         dams = ids("barriers_dams", "barriers_dams_id"))
  }
  .lnk_barrier_rules_apply(conn, s, .lnk_barrier_rules_builtin)
  before <- sets()
  expect_identical(before$anth, c("1000000001", "49", "99", "d2"))
  expect_identical(before$pscis, c("49", "99"))

  .lnk_barrier_rules_apply(conn, s, rules_field())
  r <- rule_ids(conn, s)
  expect_identical(r[["49"]], "status_unassessed")    # no row of ours: PSCIS's
  expect_identical(r[["433"]], "field_assessment")    # PSCIS PASSABLE, ours BARRIER
  expect_true(is.na(r[["99"]]))                       # matched to modelled 7: ours PASSABLE
  expect_true(is.na(r[["1000000001"]]))               # modelled POTENTIAL, ours PASSABLE
  expect_identical(r[["1000000005"]], "field_assessment")  # modelled PASSABLE, ours BARRIER
  expect_identical(r[["d2"]], "dam_status")
  expect_true(is.na(r[["d1"]]))
  after <- sets()
  expect_identical(after$anth, c("1000000005", "433", "49", "d2"))
  expect_identical(after$pscis, c("433", "49"))
  expect_identical(after$dams, before$dams)
  expect_identical(after$dams, "d2")

  # scoped to modelled crossings only, our row for modelled 7 no longer reads
  # once PSCIS 99 stands in its place: the province's result does
  .lnk_barrier_rules_apply(conn, s, rules_df(
    list(rule_id = "pscis_status", applies_to = "PSCIS"),
    list(rule_id = "mod_status", applies_to = "MODELLED_CROSSINGS"),
    list(rule_id = "mod_status", applies_to = "MODELLED_CROSSINGS",
         source_table = "field_assessment", column_name = "barrier_result_code",
         operator = "is_null", value = NA),
    list(rule_id = "mod_field", applies_to = "MODELLED_CROSSINGS",
         source_table = "field_assessment", column_name = "barrier_result_code")))
  r <- rule_ids(conn, s)
  expect_identical(r[["99"]], "pscis_status")
  expect_true(is.na(r[["1000000001"]]))  # left unmatched, ours still rules it
  expect_identical(r[["1000000005"]], "mod_field")

  # a crossing with no row of ours reads NULL: only is_null matches it
  .lnk_barrier_rules_apply(conn, s, rules_df(list(
    rule_id = "nofield", applies_to = "PSCIS;MODELLED_CROSSINGS",
    source_table = "field_assessment", column_name = "barrier_result_code",
    operator = "is_null", value = NA)))
  r <- rule_ids(conn, s)
  expect_identical(names(r)[!is.na(r)], "49")
})

test_that("two field rows joining one crossing are refused (#557, DB)", {
  conn <- skip_if_no_db()
  s <- local_crossings_fa(conn, rbind(
    fa_row(stream_crossing_id = "99", modelled_crossing_id = ""),
    fa_row(modelled_crossing_id = "7")))
  expect_error(.lnk_barrier_rules_apply(conn, s, rules_field()),
               "two rows join PSCIS crossing 99")
})

test_that("one field row joining two crossings is refused (#557, DB)", {
  # the PSCIS build can match two PSCIS crossings to one modelled crossing
  # (an xref row beside a snap); a row naming only that modelled crossing
  # would then rule both
  conn <- skip_if_no_db()
  s <- local_crossings_fa(conn, fa_row(modelled_crossing_id = "7"))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.pscis SET modelled_crossing_id = 7 WHERE stream_crossing_id = 433",
    s))
  expect_error(.lnk_barrier_rules_apply(conn, s, rules_field()),
               "row for modelled crossing 7 joins 2 crossings")
})

test_that("a rule reading field_assessment needs the staged table (#557, DB)", {
  conn <- skip_if_no_db()
  s <- local_crossings(conn)
  expect_error(.lnk_barrier_rules_apply(conn, s, rules_field()),
               "crossing_assessments_link does not exist")
})


# -- an outlet drop decides an assessed crossing (link#630) -------------------

# default_tuned_xing's own rules against crossings whose drops are exact: one
# row per case, the PSCIS view stood in for by a scratch table.
local_crossings_xing <- function(conn, fixes = NULL, field = fa_row()[0, ],
                                 env = parent.frame()) {
  s <- paste0("zz_lnk_t630_", Sys.getpid(), "_", sample.int(1e6, 1))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", s))
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s)),
               envir = env)
  x <- utils::read.csv(text = "id,source,status,pscis_status,drop
1,PSCIS,BARRIER,ASSESSED,0.49
2,PSCIS,PASSABLE,ASSESSED,0.5
3,PSCIS,BARRIER,ASSESSED,0
4,PSCIS,BARRIER,ASSESSED,
5,PSCIS,POTENTIAL,ASSESSED,
6,PSCIS,PASSABLE,ASSESSED,
7,PSCIS,POTENTIAL,ASSESSED,0.3
8,PSCIS,POTENTIAL,DESIGN,0.9
9,PSCIS,PASSABLE,REMEDIATED,1.2
10,PSCIS,PASSABLE,REMEDIATED,
11,PSCIS,UNKNOWN,ASSESSED,0.6
1000000001,MODELLED_CROSSINGS,POTENTIAL,,
1000000002,MODELLED_CROSSINGS,PASSABLE,,
d1,CABD,BARRIER,,
d2,CABD,PASSABLE,,", colClasses = c(drop = "numeric"), na.strings = "",
    stringsAsFactors = FALSE)
  DBI::dbWriteTable(conn, DBI::Id(schema = s, table = "crossings"), data.frame(
    aggregated_crossings_id = x$id, crossing_source = x$source,
    barrier_status = x$status, pscis_status = x$pscis_status))
  p <- x[x$source == "PSCIS", ]
  DBI::dbWriteTable(conn, DBI::Id(schema = s, table = "pa"), data.frame(
    stream_crossing_id = as.integer(p$id), outlet_drop = p$drop,
    culvert_slope = NA_real_, length_or_width = NA_real_))
  DBI::dbWriteTable(conn, DBI::Id(schema = s, table = "pscis"), data.frame(
    stream_crossing_id = as.integer(p$id), modelled_crossing_id = NA_integer_))
  .lnk_crossing_assessments_link_stage(
    conn, s, list(crossing_assessments_link = field))
  if (!is.null(fixes)) {
    DBI::dbWriteTable(conn, DBI::Id(schema = s, table = "pscis_fixes"), fixes)
    .lnk_crossings_apply_overrides(conn, s)
  }
  s
}

xing_ids <- function(conn, s) {
  cfg <- lnk_config("default_tuned_xing")
  .lnk_barrier_rules_apply(conn, s, .lnk_barrier_rules(cfg, lnk_load_overrides(cfg)),
                           pscis_table = paste0(s, ".pa"))
  r <- rule_ids(conn, s)
  r[!is.na(r)]
}

test_that("0.5 m or more is a barrier, less is not, no drop keeps the status (#630, DB)", {
  conn <- skip_if_no_db()
  # a group with no corrections: pscis_fixes is absent, and reads as empty
  s <- local_crossings_xing(conn)
  r <- xing_ids(conn, s)
  # left out: 1 (0.49), 3 (a drop of 0 is measured), 7 (POTENTIAL, 0.3),
  # 6 (PASSABLE, no drop), 9 (remediated, an old drop of 1.2), 10, 1000000002, d2
  expect_identical(r[order(names(r), method = "radix")], c(
    "1000000001" = "status_modelled", "11" = "outlet_drop", "2" = "outlet_drop",
    "4" = "status_unmeasured", "5" = "status_unmeasured", "8" = "outlet_drop",
    "d1" = "dam_status"))
})

test_that("a reviewer's correction stands over the drop, each way (#630, DB)", {
  conn <- skip_if_no_db()
  s <- local_crossings_xing(conn, fixes = data.frame(
    aggregated_crossings_id = c("2", "1", "4", "6"),
    barrier_status = c("PASSABLE", "BARRIER", "PASSABLE", "POTENTIAL")))
  r <- xing_ids(conn, s)
  expect_false("2" %in% names(r))                    # 0.5 m, corrected to passable
  expect_identical(r[["1"]], "status_corrected")     # 0.49 m, corrected to a barrier
  expect_false("4" %in% names(r))                    # no drop, corrected to passable
  expect_identical(r[["6"]], "status_corrected")     # no drop, corrected to a barrier
  expect_identical(r[["8"]], "outlet_drop")          # no correction: the drop
})

test_that("our field assessment stands over the drop and the correction (#630, DB)", {
  conn <- skip_if_no_db()
  psc <- function(id, res) fa_row(stream_crossing_id = id, modelled_crossing_id = "",
                                  barrier_result_code = res)
  s <- local_crossings_xing(
    conn,
    fixes = data.frame(aggregated_crossings_id = c("3", "4"),
                       barrier_status = c("BARRIER", "BARRIER")),
    field = rbind(psc("8", "PASSABLE"), psc("1", "BARRIER"), psc("3", "PASSABLE"),
                  psc("5", "PASSABLE"), fa_row(modelled_crossing_id = "1"),
                  fa_row(modelled_crossing_id = "2", barrier_result_code = "BARRIER")))
  r <- xing_ids(conn, s)
  expect_false("8" %in% names(r))                    # 0.9 m, ours passable
  expect_identical(r[["1"]], "field_assessment")     # 0.49 m, ours a barrier
  expect_false("3" %in% names(r))                    # corrected to a barrier, ours passable
  expect_false("5" %in% names(r))                    # no drop, ours passable
  expect_false("1000000001" %in% names(r))
  expect_identical(r[["1000000002"]], "field_assessment")
  expect_identical(r[["4"]], "status_corrected")
})

test_that("two corrections of one crossing are refused (#630, DB)", {
  conn <- skip_if_no_db()
  s <- local_crossings_xing(conn, fixes = data.frame(
    aggregated_crossings_id = c("2", "2"), barrier_status = c("PASSABLE", "BARRIER")))
  expect_error(xing_ids(conn, s), "two rows correct PSCIS crossing 2")
})

test_that("a status_correction row is scoped to PSCIS and needs the file (#630)", {
  ld <- function(scope, fixes = data.frame()) {
    list(parameters_barrier_rules = rules_df(list(
      source_table = "status_correction", operator = "is_null", value = NA,
      applies_to = scope)), user_pscis_barrier_status = fixes)
  }
  for (scope in c("*", "CABD", "PSCIS;MODELLED_CROSSINGS")) {
    expect_error(.lnk_barrier_rules(list(), ld(scope)),
                 "status_correction row must have applies_to PSCIS", info = scope)
  }
  expect_no_error(.lnk_barrier_rules(list(), ld("PSCIS")))
  expect_error(.lnk_barrier_rules(list(), ld("PSCIS", NULL)),
               "declares no user_pscis_barrier_status")
})
