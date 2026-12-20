# Helpers shared by the kokanee_connect_636 scripts (link#644, #636, #616):
# the connection to the local fwapg, and the stamps each timing row carries
# (host load, other active client sessions, link and fresh identity), as
# data-raw/logs/grayling_default_580/variant_timing.csv does.

kc_conn <- function() {
  DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg", host = "localhost",
                 port = 5432L, user = "postgres", password = "postgres")
}

kc_load1 <- function() {
  x <- system2("sysctl", c("-n", "vm.loadavg"), stdout = TRUE)
  as.numeric(strsplit(trimws(gsub("[{}]", "", x)), "\\s+")[[1]][1])
}

kc_active <- function(conn) {
  DBI::dbGetQuery(conn, "
    SELECT count(*)::int AS n FROM pg_stat_activity
    WHERE backend_type = 'client backend' AND state <> 'idle'
      AND pid <> pg_backend_pid()")$n
}

kc_stamp <- function(conn) {
  data.frame(
    at_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    load1 = kc_load1(),
    active_other = kc_active(conn),
    link_sha = system2("git", c("rev-parse", "--short=8", "HEAD"), stdout = TRUE),
    fresh_version = as.character(utils::packageVersion("fresh")),
    fresh_git_sha = Sys.getenv("FRESH_GIT_SHA", NA_character_),
    stringsAsFactors = FALSE)
}

kc_append <- function(row, path) {
  utils::write.table(row, path, sep = ",", row.names = FALSE,
                     col.names = !file.exists(path), append = file.exists(path),
                     quote = TRUE)
}
