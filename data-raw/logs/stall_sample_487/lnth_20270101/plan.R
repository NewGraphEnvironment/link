suppressPackageStartupMessages(library(DBI))
conn <- dbConnect(RPostgres::Postgres(), host="localhost", port=5432L, dbname="fwapg", user="postgres", password="postgres")
invisible(dbExecute(conn, "SET statement_timeout='20s'"))
src <- paste(deparse(fresh::frs_near_river), collapse = "\n")
# the connector lengths the walk is built with, by fresh's own query
body_calls <- Filter(function(e) is.call(e) && any(grepl("AS on_path", deparse(e))), as.list(body(fresh::frs_near_river)))
e <- new.env(parent = asNamespace("fresh")); e$conn <- conn; e$table <- "working_lnth.streams"; e$measure <- "channel_width"; e$threshold <- 15; e$distance_max <- 1000
for (b in body_calls) eval(b, e)
print(as.list(e)[setdiff(ls(e), c("conn"))])
lens <- get("lens", e)
on <- lens$on_path; side <- lens$side
sql <- fresh:::.frs_near_river_walk_sql("working_lnth.streams", "pg_temp.w", 15, 1000, conn_max = on + side, entry_max = side, col = "channel_width")
sel <- sub("^\\s*CREATE TEMP TABLE \\S+ AS", "", sql)
d <- "/private/tmp/claude-501/s/455914323079/scratchpad"
writeLines(sel, file.path(d, "walk_lnth.sql"))
p <- dbGetQuery(conn, paste("EXPLAIN", sel))[[1]]
writeLines(p, file.path(d, "plan_lnth.txt"))
cat(substr(p, 1, 190), sep = "\n")
