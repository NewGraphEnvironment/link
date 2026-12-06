# The record rule (link#470): which fish records count, as which species.

presence_rr <- function() {
  data.frame(
    watershed_group_code = c("LFRA", "SQAM"),
    bt = "t", ch = "t", cm = "", co = "", ct = "t", dv = "t", pk = "",
    rb = "", sk = "", st = "t", wct = "", notes = "",
    stringsAsFactors = FALSE)
}

tracker_rr <- function() {
  rbind(
    data.frame(species_code = "BT", species_obs = "DV", scope_level = "region",
               scope = "Fraser", pool = "yes"),
    data.frame(species_code = "BT", species_obs = "BT/DV",
               scope_level = "region", scope = "Fraser", pool = "yes"),
    data.frame(species_code = "CT", species_obs = "CCT",
               scope_level = "province", scope = "BC", pool = "yes"),
    data.frame(species_code = "ST", species_obs = "SST",
               scope_level = "province", scope = "BC", pool = "yes"))
}

pf_rr <- function() {
  data.frame(species_code = c("BT", "CH", "ST", "CT", "DV"),
             observation_date_min = c(NA, "1990-01-01", "1990-01-01", NA, NA),
             stringsAsFactors = FALSE)
}

cfg_rr <- function(record_date = NULL) {
  list(name = "rr", pipeline = list(observation_record_date = record_date))
}

codes_for <- function(m, w, sp) {
  sort(m$species_obs[m$watershed_group_code == w & m$species_code == sp])
}

test_that("without a tracker each species counts its own code only", {
  m <- .lnk_observation_species_map(
    cfg_rr(), list(wsg_species_presence = presence_rr()), c("LFRA", "SQAM"))
  expect_true(all(m$species_obs == m$species_code))
  expect_equal(codes_for(m, "LFRA", "CT"), "CT")
  expect_true(all(is.na(m$date_min)))
})

test_that("the tracker adds aliases everywhere and pooling only where it applies", {
  ld <- list(wsg_species_presence = presence_rr(),
             species_pooling = tracker_rr(), parameters_fresh = pf_rr())
  m <- .lnk_observation_species_map(cfg_rr(), ld, c("LFRA", "SQAM"))
  expect_equal(codes_for(m, "LFRA", "BT"), c("BT", "BT/DV", "DV"))
  expect_equal(codes_for(m, "SQAM", "BT"), "BT")
  expect_equal(codes_for(m, "SQAM", "CT"), c("CCT", "CT"))
  expect_equal(codes_for(m, "SQAM", "ST"), c("SST", "ST"))
  # a pooled DV still counts as DV too
  expect_equal(codes_for(m, "LFRA", "DV"), "DV")
})

test_that("lift_floor holds each target species to its own lift floor", {
  ld <- list(wsg_species_presence = presence_rr(),
             species_pooling = tracker_rr(), parameters_fresh = pf_rr())
  m <- .lnk_observation_species_map(cfg_rr("lift_floor"), ld, "SQAM")
  d <- function(sp, obs) m$date_min[m$species_code == sp & m$species_obs == obs]
  expect_equal(d("ST", "SST"), as.Date("1990-01-01"))
  expect_equal(d("CH", "CH"), as.Date("1990-01-01"))
  expect_true(is.na(d("BT", "BT")))
  m_any <- .lnk_observation_species_map(cfg_rr("any"), ld, "SQAM")
  expect_true(all(is.na(m_any$date_min)))
  expect_error(.lnk_observation_species_map(
    cfg_rr("lift_floor"), ld[c("wsg_species_presence", "species_pooling")],
    "SQAM"), "parameters_fresh")
})

test_that("the observation tables refuse a call with no bundle", {
  expect_error(
    .lnk_pipeline_prep_observations("mock", "W1",
      list(wsg_species_presence = presence_rr()), "w_x"),
    "needs cfg")
})

test_that("an alias reads as one species in the zones only if every group lists it", {
  ld <- list(wsg_species_presence = presence_rr(),
             species_pooling = tracker_rr())
  a <- .lnk_record_aliases(ld, c("LFRA", "SQAM"))
  ev <- .lnk_record_aliases_everywhere(a)
  # CCT and SST are province rows; BT/DV is the Fraser's alone (LFRA)
  expect_setequal(ev$species_obs, c("CCT", "SST"))
  # resolved for LFRA only, BT/DV is listed in every group resolved
  ev1 <- .lnk_record_aliases_everywhere(.lnk_record_aliases(ld, "LFRA"))
  expect_true("BT/DV" %in% ev1$species_obs)
  # with only the regional row, BT/DV is not everywhere when SQAM is resolved
  ld2 <- ld
  ld2$species_pooling <- tracker_rr()[tracker_rr()$species_obs == "BT/DV", ]
  ev2 <- .lnk_record_aliases_everywhere(.lnk_record_aliases(ld2, c("LFRA", "SQAM")))
  expect_equal(nrow(ev2), 0L)
})

test_that("observation_record_date is checked", {
  expect_identical(.lnk_observation_record_date(list()), "any")
  expect_error(.lnk_observation_record_date(cfg_rr("since_1990")),
               "observation_record_date")
  expect_identical(lnk_config("default")$pipeline$observation_record_date,
                   "lift_floor")
  expect_null(lnk_config("bcfishpass")$pipeline$observation_record_date)
})

test_that("default's two-way char codes count as BT exactly where DV does", {
  cfg <- lnk_config("default")
  ld <- suppressWarnings(lnk_load_overrides(cfg))
  m <- .lnk_observation_species_map(
    cfg, ld, ld$wsg_species_presence$watershed_group_code)
  bt <- m[m$species_code == "BT", ]
  where <- function(code) sort(bt$watershed_group_code[bt$species_obs == code])
  expect_gt(length(where("DV")), 0L)
  expect_identical(where("BT/DV"), where("DV"))
  expect_identical(where("DV/BT"), where("DV"))
  # RB/CT counts as nothing; the steelhead aliases count as ST wherever ST is
  expect_false("RB/CT" %in% m$species_obs)
  st <- m[m$species_code == "ST", ]
  expect_identical(sort(st$watershed_group_code[st$species_obs == "SST"]),
                   sort(st$watershed_group_code[st$species_obs == "ST"]))
  # BT's lift no longer lists DV: DV counts only through the tracker
  expect_identical(
    ld$parameters_fresh$observation_species[ld$parameters_fresh$species_code == "BT"],
    "BT")
})

test_that("the observation table holds model species and the walk reads aliases (DB)", {
  skip_if_no_db()
  conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                      user = "postgres", password = "postgres")
  on.exit(DBI::dbDisconnect(conn), add = TRUE)
  ex <- function(sql) DBI::dbExecute(conn, sql)
  # One segment of SQAM on line 10; upstream of it a CCT record (CT's alias),
  # an SST record, a 1985 CH record and a BT/DV record.
  ex("CREATE TEMP TABLE seg470 (id_segment int, watershed_group_code text,
        blue_line_key int, downstream_route_measure float8,
        wscode_ltree ltree, localcode_ltree ltree)")
  ex("INSERT INTO seg470 VALUES (1, 'SQAM', 10, 100, '100.200', '100.200')")
  ex("CREATE TEMP TABLE src470 (observation_key text,
        watershed_group_code text, species_code text, observation_date date,
        blue_line_key int, downstream_route_measure float8,
        wscode ltree, localcode ltree)")
  ex("INSERT INTO src470 VALUES
        ('k1', 'SQAM', 'CCT', '2001-06-01', 10, 500, '100.200', '100.200'),
        ('k2', 'SQAM', 'SST', '2001-06-01', 10, 600, '100.200', '100.200'),
        ('k3', 'SQAM', 'CH', '1985-06-01', 10, 700, '100.200', '100.200'),
        ('k4', 'SQAM', 'BT/DV', '2001-06-01', 10, 800, '100.200', '100.200')")
  ex("CREATE TEMP TABLE barriers_none (barriers_none_id text,
        watershed_group_code text, blue_line_key int,
        downstream_route_measure float8, wscode_ltree ltree,
        localcode_ltree ltree)")
  ld <- list(wsg_species_presence = presence_rr(),
             species_pooling = tracker_rr(), parameters_fresh = pf_rr())
  build <- function(cfg, loaded) {
    m <- .lnk_observation_species_map(cfg, loaded, "SQAM")
    .lnk_observation_table_build(conn, "pg_temp.obs470", "pg_temp.src470", m)
    DBI::dbGetQuery(conn, "SELECT observation_key, species_code,
                             species_code_recorded
                           FROM pg_temp.obs470 ORDER BY 1")
  }
  walk <- function() {
    withCallingHandlers(
      lnk_pipeline_access(
        conn, segments = "pg_temp.seg470", aoi = "SQAM",
        barriers_per_sp = list(ct = "pg_temp.barriers_none",
                               st = "pg_temp.barriers_none",
                               ch = "pg_temp.barriers_none",
                               bt = "pg_temp.barriers_none"),
        observations = "pg_temp.obs470",
        wsg_presence = list(ct = TRUE, st = TRUE, ch = TRUE, bt = TRUE)),
      warning = function(w) {
        if (grepl("simple features geometry column", conditionMessage(w))) {
          invokeRestart("muffleWarning")
        }
      })
  }

  # default's rule: aliases fold, the 1985 CH record is below CH's floor,
  # BT/DV counts as nothing in SQAM (DV does not pool into BT there)
  got <- build(cfg_rr("lift_floor"), ld)
  expect_equal(got$species_code, c("CT", "ST"))
  expect_equal(got$species_code_recorded, c("CCT", "SST"))
  a <- walk()
  expect_identical(c(a$access_ct, a$access_st, a$access_ch, a$access_bt),
                   c(2L, 2L, 1L, 1L))

  # exact codes (no tracker), any date: the CCT record no longer makes CT
  # known; this is the reading before #470, and the bcfishpass bundle's
  got <- build(cfg_rr("any"), ld[c("wsg_species_presence", "parameters_fresh")])
  expect_equal(got$species_code, "CH")
  a <- walk()
  expect_identical(c(a$access_ct, a$access_st, a$access_ch),
                   c(1L, 1L, 2L))
})

test_that("default's resident floors leave undated records counting", {
  cfg <- lnk_config("default")
  ld <- suppressWarnings(lnk_load_overrides(cfg))
  m <- .lnk_observation_species_map(cfg, ld,
                                    ld$wsg_species_presence$watershed_group_code)
  for (sp in c("BT", "RB", "WCT", "CT", "DV")) {
    expect_true(all(is.na(m$date_min[m$species_code == sp])), info = sp)
  }
  for (sp in c("CH", "CO", "SK", "ST")) {
    expect_true(all(m$date_min[m$species_code == sp] == as.Date("1990-01-01")),
                info = sp)
  }
})

test_that("lift_floor refuses a lift list that mixes date floors", {
  pf <- data.frame(species_code = c("ST", "BT"),
                   observation_threshold = c(1, 1),
                   observation_date_min = c("1990-01-01", NA),
                   observation_species = c("ST;BT", "BT"),
                   stringsAsFactors = FALSE)
  ld <- list(wsg_species_presence = presence_rr(), parameters_fresh = pf)
  expect_error(.lnk_observation_species_map(cfg_rr("lift_floor"), ld, "SQAM"),
               "ST's lift counts BT")
  pf$observation_species[1] <- "ST"
  ld$parameters_fresh <- pf
  expect_silent(.lnk_observation_species_map(cfg_rr("lift_floor"), ld, "SQAM"))
})

test_that("every alias code default's tracker names is a code bcfishobs uses (DB)", {
  skip_if_no_db()
  conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                      user = "postgres", password = "postgres")
  on.exit(DBI::dbDisconnect(conn), add = TRUE)
  ld <- suppressWarnings(lnk_load_overrides(lnk_config("default")))
  a <- unique(.lnk_record_aliases(
    ld, ld$wsg_species_presence$watershed_group_code)$species_obs)
  expect_gt(length(a), 0L)
  have <- DBI::dbGetQuery(conn, sprintf(
    "SELECT DISTINCT species_code FROM bcfishobs.observations
     WHERE species_code IN (%s)",
    paste(vapply(a, .lnk_quote_literal, character(1)), collapse = ", ")))
  expect_setequal(have$species_code, a)
})

# Rainbow trout and steelhead (link#501): ST records count as RB where RB is
# present; RB records never count as ST; SST and WST count as both.
tracker_rb <- function() {
  rbind(tracker_rr(),
        data.frame(species_code = "RB", species_obs = "ST",
                   scope_level = "province", scope = "BC", pool = "yes"),
        data.frame(species_code = "RB", species_obs = "SST",
                   scope_level = "province", scope = "BC", pool = "yes"))
}

presence_rb <- function() {
  p <- presence_rr()
  p$rb[p$watershed_group_code == "SQAM"] <- "t"
  p
}

test_that("a steelhead record counts as rainbow trout only where RB is present", {
  ld <- list(wsg_species_presence = presence_rb(),
             species_pooling = tracker_rb(), parameters_fresh = pf_rr())
  m <- .lnk_observation_species_map(cfg_rr(), ld, c("LFRA", "SQAM"))
  expect_equal(codes_for(m, "SQAM", "RB"), c("RB", "SST", "ST"))
  expect_equal(codes_for(m, "LFRA", "RB"), character(0))
  # an RB record never counts as ST, and SST still counts as ST
  expect_equal(codes_for(m, "SQAM", "ST"), c("SST", "ST"))
  expect_equal(codes_for(m, "LFRA", "ST"), c("SST", "ST"))
})

test_that("a steelhead record counted as RB takes RB's date floor, not ST's", {
  pf <- rbind(pf_rr(), data.frame(species_code = "RB", observation_date_min = NA))
  ld <- list(wsg_species_presence = presence_rb(),
             species_pooling = tracker_rb(), parameters_fresh = pf)
  m <- .lnk_observation_species_map(cfg_rr("lift_floor"), ld, "SQAM")
  d <- function(sp, obs) m$date_min[m$species_code == sp & m$species_obs == obs]
  # undated and pre-1990 ST records cut and set code 2 for RB ...
  expect_true(is.na(d("RB", "ST")))
  expect_true(is.na(d("RB", "SST")))
  # ... and stay held to 1990 for ST
  expect_equal(d("ST", "ST"), as.Date("1990-01-01"))
  expect_equal(d("ST", "SST"), as.Date("1990-01-01"))
})

test_that("an alias can count as two species, in the records and the zones", {
  ld <- list(wsg_species_presence = presence_rr(),
             species_pooling = tracker_rb())
  a <- .lnk_record_aliases(ld, c("LFRA", "SQAM"))
  sst <- a[a$species_obs == "SST", ]
  # resolved as if every species were present, in both groups
  expect_setequal(paste(sst$watershed_group_code, sst$species_code),
                  c("LFRA RB", "LFRA ST", "SQAM RB", "SQAM ST"))
  ev <- .lnk_record_aliases_everywhere(a)
  expect_equal(ev$species_code[ev$species_obs == "SST"], c("RB", "ST"))
  expect_false("BT/DV" %in% ev$species_obs)
})

test_that("the RB rows move the record-rule digest", {
  cfg <- cfg_rr("lift_floor")
  pf <- rbind(pf_rr(), data.frame(species_code = "RB", observation_date_min = NA))
  ld <- list(wsg_species_presence = presence_rr(),
             species_pooling = tracker_rr(), parameters_fresh = pf)
  ld_rb <- ld
  ld_rb$species_pooling <- tracker_rb()
  expect_false(identical(.lnk_record_rule_digest(cfg, ld),
                         .lnk_record_rule_digest(cfg, ld_rb)))
})

test_that("default counts ST, SST and WST as RB wherever RB is present, and RB never as ST", {
  cfg <- lnk_config("default")
  ld <- suppressWarnings(lnk_load_overrides(cfg))
  pres <- ld$wsg_species_presence
  m <- .lnk_observation_species_map(cfg, ld, pres$watershed_group_code)
  rb_groups <- sort(pres$watershed_group_code[pres$rb %in% c("t", TRUE)])
  rb <- m[m$species_code == "RB", ]
  for (code in c("RB", "ST", "SST", "WST")) {
    expect_identical(sort(rb$watershed_group_code[rb$species_obs == code]),
                     rb_groups, info = code)
  }
  expect_false("RB" %in% m$species_obs[m$species_code == "ST"])
  # SST and WST still count as ST wherever ST is present
  st <- m[m$species_code == "ST", ]
  expect_identical(sort(st$watershed_group_code[st$species_obs == "WST"]),
                   sort(st$watershed_group_code[st$species_obs == "ST"]))
})

# -- several lift rules per species (link#236) --------------------------------

lifts_rr <- function(...) {
  d <- data.frame(species_code = "BT", rule = "salmon",
                  barrier_kinds = "natural", observation_species = "CH;ST",
                  observation_threshold = 2, observation_date_min = "1990-01-01",
                  observation_buffer_m = 20, observation_control_apply = TRUE,
                  date = "2026-11-24", source = "test", notes = "",
                  stringsAsFactors = FALSE)
  mods <- list(...)
  for (k in names(mods)) d[[k]] <- mods[[k]]
  d
}

pf_lift <- function() {
  data.frame(species_code = c("BT", "CH", "ST"),
             observation_threshold = c(1, 2, 2),
             observation_date_min = c(NA, "1990-01-01", "1990-01-01"),
             observation_buffer_m = 20,
             observation_species = c("BT", "CH;ST", "ST"),
             observation_control_apply = c(FALSE, TRUE, TRUE),
             stringsAsFactors = FALSE)
}

test_that("the lift rules are each species' own row, then its further rules", {
  ld <- list(parameters_fresh = pf_lift(), parameters_barrier_lifts = lifts_rr())
  r <- .lnk_lift_rules(cfg_rr(), ld)
  expect_equal(paste(r$species_code, r$rule),
               c("BT own", "BT salmon", "CH own", "ST own"))
  expect_equal(r$observation_species[2], "CH;ST")
  expect_equal(r$barrier_kinds, rep("natural", 4))
  # with no lifts table, parameters_fresh alone, first row per species
  pf <- rbind(pf_lift(), pf_lift()[1, ])
  pf$observation_threshold[4] <- 99
  r0 <- .lnk_lift_rules(cfg_rr(), list(parameters_fresh = pf))
  expect_equal(r0$rule, rep("own", 3))
  expect_equal(r0$observation_threshold, c(1, 2, 2))
})

test_that("default declares BT's salmon rule, and the default family inherits it (#535)", {
  for (b in c("default", "default_tuned", "default_parent", "default_minimal")) {
    cfg <- lnk_config(b)
    ld <- suppressWarnings(lnk_load_overrides(cfg))
    r <- .lnk_lift_rules(cfg, ld)
    bt <- r[r$species_code == "BT", ]
    expect_equal(bt$rule, c("own", "salmon"), info = b)
    s <- bt[bt$rule == "salmon", ]
    # salmon only: steelhead is not counted (owner, 2026-12-01)
    expect_equal(s$observation_species, "CH;CM;CO;PK;SK", info = b)
    expect_equal(as.numeric(s$observation_threshold), 2, info = b)
    expect_equal(as.character(s$observation_date_min), "1990-01-01", info = b)
    expect_true(as.logical(s$observation_control_apply), info = b)
    # no other species gains a rule
    expect_equal(sum(r$rule != "own"), 1L, info = b)
  }
  # bcfishpass declares none
  cfg <- lnk_config("bcfishpass")
  r <- .lnk_lift_rules(cfg, suppressWarnings(lnk_load_overrides(cfg)))
  expect_true(all(r$rule == "own"))
})

test_that("a bad lift rule is refused at load (#236)", {
  ld <- function(l) list(parameters_fresh = pf_lift(), parameters_barrier_lifts = l)
  expect_error(.lnk_lift_rules(cfg_rr(), ld(rbind(lifts_rr(), lifts_rr()))),
               "duplicate \\(species, rule\\): BT salmon")
  expect_error(.lnk_lift_rules(cfg_rr(), ld(lifts_rr(rule = "own"))),
               "may not be named 'own'")
  expect_error(.lnk_lift_rules(cfg_rr(), ld(lifts_rr(species_code = "KO"))),
               "absent from parameters_fresh: KO")
  expect_error(.lnk_lift_rules(cfg_rr(), ld(lifts_rr(barrier_kinds = "natural;dam"))),
               "barrier_kinds must be 'natural'")
  expect_error(.lnk_lift_rules(cfg_rr(), ld(lifts_rr(observation_threshold = 0))),
               "positive whole number")
  expect_error(.lnk_lift_rules(cfg_rr(), ld(lifts_rr()[, -2])),
               "lacks column\\(s\\): rule")
})

test_that("under lift_floor a further rule's floor must equal its species' floors (#236)", {
  ld <- list(parameters_fresh = pf_lift(), parameters_barrier_lifts = lifts_rr())
  expect_silent(.lnk_lift_rules(cfg_rr("lift_floor"), ld))
  ld$parameters_barrier_lifts <- lifts_rr(observation_date_min = "2000-01-01")
  expect_error(.lnk_lift_rules(cfg_rr("lift_floor"), ld),
               "BT rule salmon's lift counts CH, ST")
  # without lift_floor the same rule is accepted (bcfishpass mixes floors)
  expect_silent(.lnk_lift_rules(cfg_rr(), ld))
  # the record rule's readers refuse it too
  ld$wsg_species_presence <- presence_rr()
  expect_error(.lnk_observation_species_map(cfg_rr("lift_floor"), ld, "SQAM"),
               "BT rule salmon's lift counts")
})

test_that("a rule name lnk_barrier_overrides() would refuse is refused at load (round 1)", {
  ld <- list(parameters_fresh = pf_lift(),
             parameters_barrier_lifts = lifts_rr(rule = "salmon 2"))
  expect_error(.lnk_lift_rules(cfg_rr(), ld), "a rule name holds")
})

test_that("a further rule's blank date is no floor, a bad one refused, and yes/no reads (round 3)", {
  ld <- function(...) list(parameters_fresh = pf_lift(),
                           parameters_barrier_lifts = lifts_rr(...))
  r <- .lnk_lift_rules(cfg_rr(), ld(observation_date_min = ""))
  expect_true(is.na(r$observation_date_min[r$rule == "salmon"]))
  expect_error(.lnk_lift_rules(cfg_rr(), ld(observation_date_min = "1990'; --")),
               "is not a date")
  expect_error(.lnk_lift_rules(cfg_rr(), ld(observation_control_apply = "maybe")),
               "observation_control_apply must be")
  expect_no_error(.lnk_lift_rules(cfg_rr(), ld(observation_control_apply = "yes")))
})

test_that("a further rule's buffer must be a number (enumeration)", {
  ld <- list(parameters_fresh = pf_lift(),
             parameters_barrier_lifts = lifts_rr(observation_buffer_m = "wide"))
  expect_error(.lnk_lift_rules(cfg_rr(), ld), "observation_buffer_m must be")
})

# -- a bundle's own fish records (link#542) ----------------------------------

obs_link_row <- function(...) {
  r <- list(observation_key = "lnk_000001", species_code = "BT",
            observation_date = "2001-06-01", blue_line_key = "356569776",
            downstream_route_measure = "8100", watershed_group_code = "DUNC",
            utm_zone = "", utm_easting = "", utm_northing = "",
            life_stage = "", activity = "",
            source = "link survey: dunc-2001", source_ref = "report 1",
            observer = "", observation_key_province = "",
            reviewer_name = "", review_date = "", notes = "")
  over <- list(...)
  r[names(over)] <- over
  as.data.frame(r, stringsAsFactors = FALSE)
}

obs_link_loaded <- function(rows) {
  list(wsg_species_presence = presence_rr(), species_pooling = tracker_rr(),
       parameters_fresh = pf_rr(), observations_link = rows)
}

test_that("a bad link record is refused by name (#542)", {
  chk <- function(...) .lnk_observations_link(obs_link_loaded(obs_link_row(...)))
  expect_silent(chk())
  expect_error(.lnk_observations_link(obs_link_loaded(
    obs_link_row()[, -2])), "lacks column\\(s\\): species_code")
  expect_error(chk(observation_key = "0a1b2c3d4e"), "'lnk_' and six digits")
  expect_error(.lnk_observations_link(obs_link_loaded(
    rbind(obs_link_row(), obs_link_row()))), "duplicate observation_key")
  expect_error(chk(observation_date = "2001/06/01"), "observation_date")
  expect_error(chk(observation_date = "2001-02-30"), "observation_date")
  expect_error(chk(review_date = "June"), "review_date")
  expect_error(chk(species_code = "ZZ"), "species_code")
  expect_silent(chk(species_code = "SST"))
  expect_error(chk(source = ""), "source must be")
  expect_error(chk(source = "survey 1"), "source must be")
  expect_error(chk(source_ref = ""), "source_ref is required")
  expect_error(chk(downstream_route_measure = "8,100"), "downstream_route_measure")
  expect_error(chk(blue_line_key = "35.5"), "blue_line_key")
  expect_error(chk(watershed_group_code = "dunc"), "watershed_group_code")
  expect_error(chk(utm_zone = "eleven"), "utm_zone")
  expect_error(chk(observation_key_province = "lnk_000009"),
               "observation_key_province")
  expect_error(.lnk_observations_link(obs_link_loaded(rbind(
    obs_link_row(observation_key_province = "aaaaaaaaaa"),
    obs_link_row(observation_key = "lnk_000002",
                 observation_key_province = "aaaaaaaaaa")))),
    "named by two rows")
  # typed, with empty text as NA
  got <- chk(utm_zone = "11")
  expect_identical(got$utm_zone, 11L)
  expect_identical(got$observation_date, as.Date("2001-06-01"))
  expect_true(is.na(got$observation_key_province))
})

test_that("no file, or a header only, reads as no rows and the plain table (#542)", {
  expect_identical(nrow(.lnk_observations_link(list())), 0L)
  expect_identical(nrow(.lnk_observations_link(
    obs_link_loaded(obs_link_row()[0, ]))), 0L)
  # no database is reached for a bundle with no row
  expect_identical(.lnk_observation_source(NULL, "w", "bcfishobs.observations",
                                           list()), "bcfishobs.observations")
  expect_identical(.lnk_observation_source(
    NULL, "w", "bcfishobs.observations",
    obs_link_loaded(obs_link_row()[0, ])), "bcfishobs.observations")
})

test_that("every shipped bundle's own records pass their reader (#542)", {
  for (b in c("default", "default_tuned", "default_parent", "default_minimal",
              "bcfishpass")) {
    cfg <- lnk_config(b)
    ld <- lnk_load_overrides(cfg)
    expect_s3_class(.lnk_observations_link(ld), "data.frame")
  }
  expect_false(is.null(lnk_config("default")$files$observations_link))
  expect_null(lnk_config("bcfishpass")$files$observations_link)
})

test_that("a bad link record stops the vocabulary, so a run never opens (#542)", {
  cfg <- lnk_config("default")
  ld <- lnk_load_overrides(cfg)
  ld$observations_link <- obs_link_row(species_code = "ZZ")
  expect_error(lnk_vocabulary_resolve(cfg, ld), "species_code")
})

test_that("a link record moves no output token (#542)", {
  cfg <- lnk_config("default")
  ld <- lnk_load_overrides(cfg)
  before <- .lnk_vocabulary_specs(cfg, ld)
  ld$observations_link <- rbind(
    obs_link_row(),
    obs_link_row(observation_key = "lnk_000002", species_code = "CT"))
  expect_identical(.lnk_vocabulary_specs(cfg, ld), before)
})

test_that("a link record counts as a provincial one does (#542, DB)", {
  conn <- local_fwapg()
  ex <- function(sql) DBI::dbExecute(conn, sql)
  s <- paste0("zz_lnk_obslink_", Sys.getpid())
  ex(sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s))
  ex(sprintf("CREATE SCHEMA %s", s))
  withr::defer(ex(sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s)))
  # One DUNC segment: line 356569776, [7953.68, 8192.91).
  seg <- DBI::dbGetQuery(conn,
    "SELECT linear_feature_id, wscode_ltree::text AS wscode,
            localcode_ltree::text AS localcode, downstream_route_measure
       FROM whse_basemapping.fwa_stream_networks_sp
      WHERE blue_line_key = 356569776
        AND 8100 >= downstream_route_measure AND 8100 < upstream_route_measure")
  skip_if(nrow(seg) != 1L, "the DUNC fixture segment is not in this database")
  ex(sprintf("CREATE TABLE %s.src (observation_key text,
        watershed_group_code varchar, species_code varchar,
        observation_date date, blue_line_key int,
        downstream_route_measure float8, wscode ltree, localcode ltree,
        linear_feature_id bigint, geom geometry(PointZ, 3005))", s))
  ex(sprintf("INSERT INTO %s.src VALUES ('aaaaaaaaaa', 'DUNC', 'BT',
        '2001-06-01', 356569776, 7000, %s, %s, NULL, NULL)", s,
        DBI::dbQuoteString(conn, seg$wscode),
        DBI::dbQuoteString(conn, seg$localcode)))
  pres <- data.frame(watershed_group_code = "DUNC", bt = "t", ch = "",
                     cm = "", co = "", ct = "t", dv = "t", pk = "", rb = "",
                     sk = "", st = "t", wct = "", notes = "",
                     stringsAsFactors = FALSE)
  rows <- rbind(
    obs_link_row(observation_key = "lnk_000001", species_code = "SST"),
    obs_link_row(observation_key = "lnk_000002", species_code = "CCT",
                 downstream_route_measure = "8150.7"),
    obs_link_row(observation_key = "lnk_000003", species_code = "CH"),
    obs_link_row(observation_key = "lnk_000004", species_code = "ST"),
    obs_link_row(observation_key = "lnk_000005", species_code = "ST",
                 observation_date = "1985-06-01"),
    obs_link_row(observation_key = "lnk_000006", species_code = "BT",
                 observation_key_province = "aaaaaaaaaa"))
  ld <- list(wsg_species_presence = pres, species_pooling = tracker_rr(),
             parameters_fresh = pf_rr(), observations_link = rows,
             observation_exclusions_link = data.frame(
               observation_key = "lnk_000004", data_error = "t",
               release_exclude = "", stringsAsFactors = FALSE))
  .lnk_pipeline_prep_observations(conn, "DUNC", ld, s,
                                  observations = paste0(s, ".src"),
                                  cfg = cfg_rr("lift_floor"))
  for (t in c("observations", "observations_province")) {
    got <- DBI::dbGetQuery(conn, sprintf(
      "SELECT observation_key, species_code, species_code_recorded
         FROM %s.%s ORDER BY 1", s, t))
    expect_identical(got$observation_key,
                     c("aaaaaaaaaa", "lnk_000001", "lnk_000002"), info = t)
    expect_identical(got$species_code, c("BT", "ST", "CT"), info = t)
    expect_identical(got$species_code_recorded, c("BT", "SST", "CCT"), info = t)
  }
  # placed on its segment, with Z, as the source's column
  st <- DBI::dbGetQuery(conn, sprintf(
    "SELECT observation_key, linear_feature_id, wscode::text AS wscode,
            ST_Z(geom) IS NOT NULL AS has_z,
            ST_SRID(geom) AS srid
       FROM %s.observations_link ORDER BY 1", s))
  expect_identical(st$observation_key, sprintf("lnk_00000%d", 1:5))
  expect_true(all(st$linear_feature_id == seg$linear_feature_id))
  expect_true(all(st$wscode == seg$wscode))
  expect_true(all(st$has_z))
  expect_true(all(st$srid == 3005L))

  # the record is its line's top break for its species
  .lnk_pipeline_break_obs(conn, "DUNC", ld, s, mode = "top_per_species")
  br <- DBI::dbGetQuery(conn, sprintf(
    "SELECT downstream_route_measure FROM %s.observations_breaks
      ORDER BY 1", s))$downstream_route_measure
  expect_identical(br, c(7000, 8100, 8151))

  # code 2 below it; BT's record is below the segment, and the BT row
  # naming the provincial record counts nowhere
  ex(sprintf("CREATE TABLE %s.seg (id_segment int, watershed_group_code text,
        blue_line_key int, downstream_route_measure float8,
        wscode_ltree ltree, localcode_ltree ltree)", s))
  ex(sprintf("INSERT INTO %s.seg VALUES (1, 'DUNC', 356569776, %s, %s, %s)",
             s, seg$downstream_route_measure,
             DBI::dbQuoteString(conn, seg$wscode),
             DBI::dbQuoteString(conn, seg$localcode)))
  ex(sprintf("CREATE TABLE %s.nb (nb_id text, blue_line_key int,
        downstream_route_measure float8, wscode_ltree ltree,
        localcode_ltree ltree, label text)", s))
  a <- withCallingHandlers(
    lnk_pipeline_access(
      conn, segments = paste0(s, ".seg"), aoi = "DUNC",
      barriers_per_sp = list(st = paste0(s, ".nb"), ct = paste0(s, ".nb"),
                             bt = paste0(s, ".nb")),
      observations = paste0(s, ".observations_province"),
      wsg_presence = list(st = TRUE, ct = TRUE, bt = TRUE)),
    warning = function(w) {
      if (grepl("simple features geometry column", conditionMessage(w))) {
        invokeRestart("muffleWarning")
      }
    })
  expect_identical(c(a$access_st, a$access_ct, a$access_bt), c(2L, 2L, 1L))

  # a link record above a natural barrier lifts it, and the evidence names it
  ex(sprintf("INSERT INTO %s.nb VALUES ('b1', 356569776, 8000, %s, %s, 'x')", s,
             DBI::dbQuoteString(conn, seg$wscode),
             DBI::dbQuoteString(conn, seg$localcode)))
  params <- data.frame(species_code = "ST", observation_threshold = 1L,
                       observation_date_min = "1990-01-01",
                       observation_buffer_m = 20, observation_species = "ST",
                       observation_control_apply = FALSE,
                       stringsAsFactors = FALSE)
  lnk_barrier_overrides(conn, barriers = paste0(s, ".nb"),
                        observations = paste0(s, ".observations_province"),
                        params = params, to = paste0(s, ".bo"),
                        evidence = paste0(s, ".ev"), verbose = FALSE)
  expect_identical(DBI::dbGetQuery(conn, sprintf(
    "SELECT downstream_route_measure FROM %s.bo", s))$downstream_route_measure,
    8000)
  expect_identical(DBI::dbGetQuery(conn, sprintf(
    "SELECT evidence_key, species_code_recorded FROM %s.ev", s)),
    data.frame(evidence_key = "lnk_000001", species_code_recorded = "SST"))

  # refusals that need the database
  src <- paste0(s, ".src")
  one <- function(...) {
    l <- ld
    l$observations_link <- obs_link_row(...)
    .lnk_observation_source(conn, s, src, l)
  }
  expect_error(one(observation_key_province = "bbbbbbbbbb"),
               "not in .*bbbbbbbbbb")
  expect_error(one(watershed_group_code = "ADMS"), "not its segment's")
  expect_error(one(downstream_route_measure = "99999999"),
               "on no Freshwater Atlas segment")
  # a row whose provincial key is held is left out: the plain table
  expect_identical(one(observation_key_province = "aaaaaaaaaa"), src)
  # a measure in FWA's millimetre gap between two segments (line 356568434:
  # one segment ends at 1221.9486, the next starts at 1221.9520) is placed on
  # the lower segment, with a point
  gap <- DBI::dbGetQuery(conn,
    "SELECT linear_feature_id, upstream_route_measure
       FROM whse_basemapping.fwa_stream_networks_sp
      WHERE blue_line_key = 356568434
        AND upstream_route_measure BETWEEN 1221.94 AND 1221.95")
  skip_if(nrow(gap) != 1L, "the DUNC gap fixture is not in this database")
  one(blue_line_key = "356568434", downstream_route_measure = "1221.95")
  got <- DBI::dbGetQuery(conn, sprintf(
    "SELECT linear_feature_id, geom IS NOT NULL AS has_geom
       FROM %s.observations_link", s))
  expect_identical(got$linear_feature_id, gap$linear_feature_id)
  expect_true(got$has_geom)
})

test_that("default holds the Duncan westslope cutthroat sighting, and it moves no token (#572)", {
  cfg <- lnk_config("default")
  ld <- lnk_load_overrides(cfg)
  rows <- .lnk_observations_link(ld)
  expect_identical(rows$observation_key, "lnk_000001")
  expect_identical(rows$species_code, "WCT")
  expect_identical(as.character(rows$observation_date), "2009-02-01")
  expect_identical(rows$watershed_group_code, "DUNC")
  expect_identical(as.character(rows$blue_line_key), "356561251")
  expect_identical(rows$observer, "Allan Irvine")
  expect_match(rows$notes, "estimate")
  bare <- ld
  bare$observations_link <- rows[0, ]
  expect_identical(.lnk_vocabulary_specs(cfg, ld),
                   .lnk_vocabulary_specs(cfg, bare))
  expect_identical(lnk_vocabulary_resolve(cfg, ld),
                   lnk_vocabulary_resolve(cfg, bare))
})
