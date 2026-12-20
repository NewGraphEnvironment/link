# Loaded through R_PROFILE_USER by the in-place builds (link#644, Phases 1
# and 4), so data-raw/wsg_run_one.R runs unmodified: once fresh's namespace
# loads, trace .frs_connected_waterbody (the step's minutes per species) and
# .frs_db_execute (each statement's minutes while inside it), appending to
# KC_TRACE_OUT with KC_WSG and KC_BUNDLE as row labels. Without
# KC_TRACE_OUT set it does nothing. The stall sampler wsg_run_one.R starts
# inherits the variables and loads the traces too, and writes no row because
# it never calls .frs_connected_waterbody().
local({
  out <- Sys.getenv("KC_TRACE_OUT")
  if (!nzchar(out)) return(invisible())
  setHook(packageEvent("fresh", "onLoad"), function(...) {
    kc <- new.env()
    kc$out <- out
    kc$wsg <- Sys.getenv("KC_WSG"); kc$bundle <- Sys.getenv("KC_BUNDLE")
    kc$in_cwb <- FALSE
    kc$row <- function(species, statement, minutes, t0) {
      x <- data.frame(wsg = kc$wsg, bundle = kc$bundle, species = species,
                      statement = statement, minutes = round(minutes, 3),
                      started_utc = format(t0, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
                      load1 = as.numeric(strsplit(trimws(gsub("[{}]", "",
                        system2("sysctl", c("-n", "vm.loadavg"), stdout = TRUE))),
                        "\\s+")[[1]][1]),
                      fresh_version = as.character(utils::packageVersion("fresh")),
                      fresh_git_sha = Sys.getenv("FRESH_GIT_SHA", NA_character_))
      utils::write.table(x, kc$out, sep = ",", row.names = FALSE,
                         col.names = !file.exists(kc$out),
                         append = file.exists(kc$out), quote = TRUE)
    }
    assign("kc_trace", kc, envir = globalenv())
    suppressMessages(trace(".frs_connected_waterbody",
      where = asNamespace("fresh"), print = FALSE,
      tracer = quote({ kc_trace$sp <- species; kc_trace$t <- Sys.time()
                       kc_trace$in_cwb <- TRUE }),
      exit = quote({ kc_trace$in_cwb <- FALSE
        kc_trace$row(kc_trace$sp, "step_whole",
          as.numeric(difftime(Sys.time(), kc_trace$t, units = "mins")),
          kc_trace$t) })))
    suppressMessages(trace(".frs_db_execute", where = asNamespace("fresh"),
      print = FALSE,
      tracer = quote(if (isTRUE(kc_trace$in_cwb)) {
        kc_trace$sql <- sql; kc_trace$ts <- Sys.time() }),
      exit = quote(if (isTRUE(kc_trace$in_cwb)) {
        s <- gsub("\\s+", " ", kc_trace$sql)
        lab <- if (grepl("rearing_segs", s)) "spawn_insert" else
          if (grepl("INSERT INTO pg_temp.frs_trace_lfid", s)) "trace_downstream" else
          if (grepl("^ ?INSERT INTO pg_temp.frs_qual_spawn", s)) "trace_to_segments" else
          if (grepl("SET spawning = FALSE", s)) "subtractive" else
          if (grepl("^ ?UPDATE", s)) "additive" else substr(trimws(s), 1, 40)
        kc_trace$row(kc_trace$sp, lab,
          as.numeric(difftime(Sys.time(), kc_trace$ts, units = "mins")),
          kc_trace$ts) })))
    message("[trace_profile] tracing fresh's connected-waterbody step into ", out)
  })
})
