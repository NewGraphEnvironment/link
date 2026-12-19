# copies #480's crossings into a scratch schema, applies a bundle's rules with the tree's code
a <- commandArgs(TRUE); tree <- a[1]; tag <- a[2]; bundles <- strsplit(a[3], ",")[[1]]
suppressMessages(pkgload::load_all(tree, quiet = TRUE))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L, user = "postgres", password = "postgres")
out <- list()
for (g in c("bulk", "morr")) for (b in bundles) {
  s <- paste0("zz638_proof_", tag); src <- paste0("working_score480_", g)
  DBI::dbExecute(conn, "SET client_min_messages = warning")
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s)); DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", s))
  for (t in c("crossings", "pscis", "pscis_fixes", "crossing_assessments_link"))
    DBI::dbExecute(conn, sprintf("CREATE TABLE %s.%s AS SELECT * FROM %s.%s", s, t, src, t))
  DBI::dbExecute(conn, sprintf("UPDATE %s.crossings SET barrier_rule_id = NULL", s))
  cfg <- lnk_config(b)
  link:::.lnk_barrier_rules_apply(conn, s, link:::.lnk_barrier_rules(cfg, lnk_load_overrides(cfg)))
  d <- DBI::dbGetQuery(conn, sprintf("SELECT aggregated_crossings_id AS id, crossing_source AS source, barrier_rule_id AS rule FROM %s.crossings ORDER BY aggregated_crossings_id COLLATE \"C\", crossing_source", s))
  out[[paste(g, b)]] <- cbind(wsg = toupper(g), bundle = b, d)
  DBI::dbExecute(conn, sprintf("DROP SCHEMA %s CASCADE", s))
}
write.csv(do.call(rbind, out), a[4], row.names = FALSE)
