# known_rows_diff.R — MORR steelhead rows of the reference's bcfishpass.user_habitat_classification
# against the bcfishpass bundle's copy (link#584, 1a). Run from the branch tree with LNK_LOAD=loadall.
suppressPackageStartupMessages({pkgload::load_all(quiet=TRUE); library(DBI)})
# the bcfishpass reference database: REF_PGHOST, REF_PGPORT, REF_PGUSER (password from ~/.pgpass)
ref <- dbConnect(RPostgres::Postgres(), dbname = "bcfishpass", host = Sys.getenv("REF_PGHOST"),
                 port = Sys.getenv("REF_PGPORT"), user = Sys.getenv("REF_PGUSER"))
r <- dbGetQuery(ref, "select blue_line_key::bigint as blue_line_key, downstream_route_measure::numeric as d, upstream_route_measure::numeric as u, spawning::text, rearing::text from bcfishpass.user_habitat_classification where watershed_group_code = 'MORR' and species_code = 'ST'")
k <- lnk_load_overrides(lnk_config("bcfishpass"))$user_habitat_classification
k <- k[k$watershed_group_code == "MORR" & k$species_code == "ST", ]
l <- data.frame(blue_line_key = as.numeric(k$blue_line_key), d = as.numeric(k$downstream_route_measure), u = as.numeric(k$upstream_route_measure), spawning = as.character(k$spawning), rearing = as.character(k$rearing))
r$blue_line_key <- as.numeric(r$blue_line_key); r$d <- as.numeric(r$d); r$u <- as.numeric(r$u)
norm <- function(x) { x[is.na(x)] <- ""; sub("^t$|^true$|^TRUE$","1",sub("^f$|^false$|^FALSE$","0",x)) }
key <- function(x) paste(x$blue_line_key, round(x$d,3), round(x$u,3), norm(x$spawning), norm(x$rearing))
cat("reference rows", nrow(r), " link rows", nrow(l), "\n")
cat("only in reference:", sum(!key(r) %in% key(l)), " only in link:", sum(!key(l) %in% key(r)), "\n")
print(head(r[!key(r) %in% key(l),])); print(head(l[!key(l) %in% key(r),]))
