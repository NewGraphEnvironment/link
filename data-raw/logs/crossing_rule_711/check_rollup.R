#!/usr/bin/env Rscript
# nolint start: indentation_linter
# Check the four-config roll-up table against the schemas its parts were
# exported from (link#711): #631's check.R, over four configs.
#
#   km       for each config, group and species, the table's km in every cell of
#            habitat x access x waterbody, and the three totals, against
#            lnk_rollup_wsg() on the config's own schema, unrounded
#   token    km per barrier token at access 1 or 2, against the mapping codes
#            in each config's schema, and against measure.R's own kilometres
#            (tokens_km.csv of each pair, three decimals)
#   scenario each config's barrier scenario, against the rule ids written here
#
# lnk_rollup_wsg() and the table share link's lake and connection rules
# (R/lnk_rollup_wsg.R), so this shows the table applies them as the package
# does, not that the rules are right.
#
# Then the same checks run on copies edited by hand, each of which must fail:
# a check that cannot fail says nothing.
#
# From the repository root, with the local fwapg up:
#   Rscript data-raw/logs/crossing_rule_711/check_rollup.R \
#     <root>/rollup/v1/habitat_km.csv <measure.R's out dir>/{default,default_tuned}/tokens_km.csv
# Exits 1 when the table differs or an edited copy passes.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 3L, file.exists(a))
suppressMessages(pkgload::load_all(".", quiet = TRUE))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")

schemas <- c(default = "zz711_default",
             default_xing = "zz711_default_xing",
             default_tuned = "zz711_default_tuned",
             default_tuned_xing = "zz711_default_tuned_xing")
groups <- c("BULK", "MORR")
by_result <- "dam_status;field_assessment;status_unassessed"
by_drop <- paste0("dam_status;field_assessment;outlet_drop;status_corrected;",
                  "status_modelled;status_unmeasured")
scenario <- c(default = by_result, default_xing = by_drop,
              default_tuned = by_result, default_tuned_xing = by_drop)
codes <- c(-9L, 0L, 1L, 2L)
waters <- c("stream", "lake", "wetland", "lake_connection")

# ---- what the schemas say ---------------------------------------------------
cells <- expand.grid(waterbody = waters, access = codes,
                     habitat = c("spawning", "rearing"),
                     stringsAsFactors = FALSE)
cells$name <- sprintf("c%02d", seq_len(nrow(cells)))
water_sql <- c(stream = "waterbody = 'stream'",
               lake = "waterbody = 'lake' AND NOT connection",
               wetland = "waterbody = 'wetland'",
               lake_connection = "connection")
metrics <- c(
  stats::setNames(sprintf(
    "sum(length_metre) FILTER (WHERE %s AND access = %d AND %s)::float8 / 1000",
    cells$habitat, cells$access, water_sql[cells$waterbody]), cells$name),
  spawning = "sum(length_metre) FILTER (WHERE spawning)::float8 / 1000",
  rearing =
    "sum(length_metre) FILTER (WHERE rearing AND NOT connection)::float8 / 1000",
  rearing_lake_connection =
    "sum(length_metre) FILTER (WHERE rearing AND connection)::float8 / 1000")
expect_km <- list()
expect_token <- list()
for (cf in names(schemas)) {
  sc <- schemas[[cf]]
  sp <- DBI::dbGetQuery(conn, sprintf(
    "SELECT upper(replace(tablename, 'streams_habitat_', '')) AS sp
       FROM pg_tables WHERE schemaname = '%s'
        AND tablename ~ '^streams_habitat_[a-z]{2,3}$' ORDER BY 1", sc))$sp
  for (g in groups) {
    x <- lnk_rollup_wsg(conn, g, sp, schema = sc, metrics = metrics)
    x[is.na(x)] <- 0
    expect_km[[paste(cf, g)]] <- cbind(config = cf, x)
    # the mapping code is ACCESS;BARRIER[;INTERMITTENT]
    tk <- paste(sprintf(
      "SELECT '%1$s' AS species, split_part(m.mapping_code_%2$s, ';', 2) AS token,
              sum(s.length_metre) FILTER (WHERE h.spawning) / 1000 AS spawning,
              sum(s.length_metre) FILTER (WHERE h.rearing) / 1000 AS rearing
         FROM %3$s.streams s
         JOIN %3$s.streams_habitat_%2$s h USING (id_segment, watershed_group_code)
         JOIN %3$s.streams_access a USING (id_segment, watershed_group_code)
         JOIN %3$s.streams_mapping_code m USING (id_segment, watershed_group_code)
        WHERE s.watershed_group_code = '%4$s' AND a.access_%2$s IN (1, 2)
        GROUP BY 2", x$species, tolower(x$species), sc, g),
      collapse = " UNION ALL ")
    expect_token[[paste(cf, g)]] <- cbind(config = cf, wsg = g,
                                          DBI::dbGetQuery(conn, tk))
  }
}
expect_km <- do.call(rbind, expect_km)
expect_token <- do.call(rbind, expect_token)
DBI::dbDisconnect(conn)
measured <- do.call(rbind, lapply(a[2:3], utils::read.csv, na.strings = "",
                                  stringsAsFactors = FALSE))
stopifnot(setequal(measured$config, names(schemas)))
measured <- measured[measured$habitat != "accessible", ]

# ---- the checks -------------------------------------------------------------
# Every problem found in table `x`, and the largest difference.
check <- function(x) {
  bad <- character(0)
  worst <- 0
  n <- 0L
  near <- function(got, want, rows, what, slack = 0) {
    d <- abs(got - want)
    worst <<- max(worst, if (slack == 0) d else 0)
    n <<- n + 1L
    if (is.na(d) || d > rows * 5e-7 + 1e-9 + slack) {
      bad <<- c(bad, sprintf("%s: table %.6f, schema %.6f", what, got, want))
    }
  }
  is_zero <- is.na(x$waterbody)
  if (any(x$km[is_zero] != 0) || any(!is.na(x$access[is_zero]))) {
    bad <- c(bad, "a row with no waterbody that is not a zero row")
  }
  who <- unique(paste(x$config, x$watershed_group_code, x$species))
  want <- paste(expect_km$config, expect_km$wsg, expect_km$species)
  if (!setequal(who, want)) {
    bad <- c(bad, paste("held on one side only:", paste(
      c(setdiff(who, want), setdiff(want, who)), collapse = ", ")))
  }
  for (i in seq_len(nrow(expect_km))) {
    e <- expect_km[i, ]
    t <- x[x$config == e$config & x$watershed_group_code == e$wsg &
             x$species == e$species, ]
    id <- paste(e$config, e$wsg, e$species)
    for (h in c("spawning", "rearing")) {
      hr <- t[t$habitat == h, ]
      if (nrow(hr) == 0L) bad <- c(bad, paste(id, h, "has no row"))
      lc <- hr$waterbody %in% "lake_connection"
      if (h == "spawning") {
        near(sum(hr$km), e$spawning, nrow(hr), paste(id, "spawning_km"))
      } else {
        near(sum(hr$km[!lc]), e$rearing, nrow(hr), paste(id, "rearing_km"))
        near(sum(hr$km[lc]), e$rearing_lake_connection, nrow(hr),
             paste(id, "rearing_lake_connection_km"))
      }
    }
    for (j in seq_len(nrow(cells))) {
      cl <- cells[j, ]
      k <- t$habitat == cl$habitat & t$access %in% cl$access &
        t$waterbody %in% cl$waterbody
      near(sum(t$km[k]), e[[cl$name]], max(sum(k), 1L),
           paste(id, cl$habitat, "access", cl$access, cl$waterbody))
    }
  }
  # tokens: every one on either side, over accessible habitat
  acc <- x[x$access %in% c(1L, 2L), ]
  key <- function(cf, g, sp, tk) paste(cf, g, sp, tk)
  ak <- key(acc$config, acc$watershed_group_code, acc$species,
            acc$mapping_code_barrier)
  ek <- key(expect_token$config, expect_token$wsg, expect_token$species,
            expect_token$token)
  for (k in union(ak, ek)) {
    for (h in c("spawning", "rearing")) {
      r <- ak == k & acc$habitat == h
      w <- expect_token[[h]][ek == k]
      near(sum(acc$km[r]), if (length(w) == 0L || is.na(w)) 0 else w,
           max(sum(r), 1L), paste(k, h))
    }
  }
  hab <- ifelse(acc$habitat == "rearing" &
                  acc$waterbody == "lake_connection",
                "rearing_lake_connection", acc$habitat)
  mk <- key(measured$config, measured$watershed_group_code, measured$species,
            paste(measured$token, measured$habitat))
  tk <- paste(ak, hab)
  for (k in union(tk, mk)) {
    w <- measured$km[mk == k]
    near(sum(acc$km[tk == k]), if (length(w) == 0L) 0 else w,
         sum(tk == k), paste("measured", k), slack = 5e-4)
  }
  s <- unique(x[, c("config", "barrier_scenario")])
  if (!setequal(paste(s$config, s$barrier_scenario),
                paste(names(scenario), scenario))) {
    bad <- c(bad, "barrier_scenario is not each config's rules")
  }
  list(bad = bad, worst = worst, n = n)
}

x <- utils::read.csv(a[1], na.strings = "", stringsAsFactors = FALSE)
r <- check(x)
cat(sprintf("%d rows, %d config-group-species, %d comparisons, %d differ; ",
            nrow(x), nrow(expect_km), r$n, length(r$bad)),
    sprintf("largest difference %.2g mm\n", r$worst * 1e6), sep = "")
if (length(r$bad) > 0L) print(utils::head(r$bad, 20))

# ---- edited copies, each of which must fail ---------------------------------
# one row of the scenario config: accessible rearing on a stream line above a
# modelled crossing
i <- which(x$config == "default_tuned_xing" & x$habitat == "rearing" &
             x$access %in% 1L & x$waterbody %in% "stream" &
             x$mapping_code_barrier %in% "MODELLED")[1]
edit <- function(col, v) {
  y <- x
  y[[col]][i] <- v
  y
}
swap <- x
swap$config <- unname(c(default = "default", default_xing = "default_xing",
                        default_tuned = "default_tuned_xing",
                        default_tuned_xing = "default_tuned")[x$config])
# the tuned model's rows under the untuned scenario's name, and the reverse
model <- x
model$config <- unname(c(default = "default", default_tuned = "default_tuned",
                         default_xing = "default_tuned_xing",
                         default_tuned_xing = "default_xing")[x$config])
swap_km <- swap
swap_km$barrier_scenario <- unname(scenario[swap$config])
edits <- list(
  "km, by 3 mm" = edit("km", x$km[i] + 3e-6),
  "access, 1 to 2" = edit("access", 2L),
  "token, MODELLED to NONE" = edit("mapping_code_barrier", "NONE"),
  "waterbody, stream to wetland" = edit("waterbody", "wetland"),
  "default_tuned and default_tuned_xing swapped" = swap,
  "the same swap with the scenarios put right" = swap_km,
  "default_xing and default_tuned_xing swapped" = model,
  "one species of one group left out" =
    x[!(x$config == "default" & x$watershed_group_code == "MORR" &
          x$species == "CH"), ])
missed <- 0L
for (nm in names(edits)) {
  b <- check(edits[[nm]])$bad
  cat(sprintf("edited copy, %s: %s\n", nm,
              if (length(b) > 0L) sprintf("fails (%d)", length(b)) else
                "PASSES, and must not"))
  missed <- missed + (length(b) == 0L)
}
ok <- length(r$bad) == 0L && missed == 0L
cat(if (ok) "PASS\n" else "FAIL\n")
if (!ok) quit(status = 1L)
# nolint end: indentation_linter
