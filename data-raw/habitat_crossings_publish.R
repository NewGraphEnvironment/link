#!/usr/bin/env Rscript
# habitat_crossings_publish.R — build and publish the crossing layer: each
# assessed crossing's outlet drop, the province's result and which of two builds
# counts it as a human-made barrier (link#711). Contract:
# inst/extdata/crossing_layer_v1.yaml.
#
# BUILD (default): .lnk_crossing_layer_build() into a local directory, from two
# persisted builds of the same watershed groups. Reads the database and writes
# files.
#
#   Rscript data-raw/habitat_crossings_publish.R --dir=<dir> \
#     --province=<config>:<schema>   the build that takes the province's result
#     --rule=<config>:<schema>       the build that takes the outlet drop
#     --wsgs=A,B,...
#
# PUBLISH (LNK_PUBLISH=1): upload a built directory. Nothing is rebuilt.
#
#   LNK_PUBLISH=1 Rscript data-raw/habitat_crossings_publish.R --dir=<dir> \
#     --target=s3://<bucket>/<prefix>
#
# What a publish checks, and in what order, is habitat_review_publish.R's: the
# directory against its receipt, a clean tree, a bucket that keeps versions,
# each file read back, and an unsigned request for each refused.
#
# Build from a commit with nothing uncommitted, an untracked file included, or
# PUBLISH refuses the layer. Give a directory outside the checkout.
#
# Database for BUILD: local docker fwapg by default; override with
# LNK_EXPORT_DB / LNK_EXPORT_HOST / LNK_EXPORT_PORT / LNK_EXPORT_USER /
# LNK_EXPORT_PASSWORD, as data-raw/habitat_publish.R.

args <- commandArgs(trailingOnly = TRUE)
publish <- identical(Sys.getenv("LNK_PUBLISH"), "1")
known <- if (publish) c("dir", "target") else c("dir", "province", "rule", "wsgs")
# a misspelled option, or one of the other mode's, would otherwise be ignored
other <- args[!grepl(sprintf("^--(%s)=.", paste(known, collapse = "|")), args)]
if (length(other) > 0L) {
  stop(if (publish) "PUBLISH" else "BUILD", " does not take ",
       paste(other, collapse = ", "), "; it takes ",
       paste0("--", known, "=", collapse = ", "), call. = FALSE)
}
opt <- function(name) {
  a <- grep(paste0("^--", name, "="), args, value = TRUE)
  if (length(a) != 1L) stop("--", name, "= is required, once", call. = FALSE)
  sub(paste0("^--", name, "="), "", a)
}
pair <- function(name) {
  p <- strsplit(opt(name), ":", fixed = TRUE)[[1]]
  if (length(p) != 2L || !nzchar(p[1]) || !grepl("^[a-z_][a-z0-9_]*$", p[2])) {
    stop("--", name, " must be <config>:<schema>, the schema a bare ",
         "lower-case name", call. = FALSE)
  }
  p
}
stamp <- function(...) {
  cat(format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), " ", ..., "\n",
      sep = "")
}

dir <- opt("dir")
if (publish) {
  target <- opt("target")
} else {
  province <- pair("province")
  rule <- pair("rule")
  wsgs <- strsplit(opt("wsgs"), ",", fixed = TRUE)[[1]]
}
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))

if (publish) {
  stamp("PUBLISH ", basename(dir), " -> ", target)
  ver <- .lnk_review_publish(dir, target, say = stamp,
                             output = .lnk_crossing_layer_output())
  for (f in names(ver)) stamp(f, " version ", ver[[f]])
  stamp("published")
  quit(save = "no")
}

stamp("BUILD ", paste(province, collapse = ":"), " against ",
      paste(rule, collapse = ":"))
conn <- lnk_db_conn(
  dbname = Sys.getenv("LNK_EXPORT_DB", "fwapg"),
  host = Sys.getenv("LNK_EXPORT_HOST", "localhost"),
  port = as.integer(Sys.getenv("LNK_EXPORT_PORT", "5432")),
  user = Sys.getenv("LNK_EXPORT_USER", "postgres"),
  password = Sys.getenv("LNK_EXPORT_PASSWORD", "postgres"))
layer <- .lnk_crossing_layer_build(conn, dir, province[2], rule[2],
                                   config = province[1], config_rule = rule[1],
                                   groups = wsgs)
DBI::dbDisconnect(conn)
for (n in names(layer$summary)) stamp(sprintf("%-18s %d", n, layer$summary[[n]]))
stamp("recipe_id ", layer$recipe_id)
if (!isFALSE(crate::crt_receipt_read(dir)$recipe$code$link$dirty)) {
  stamp("link's tree has uncommitted changes: PUBLISH will refuse this layer")
}
