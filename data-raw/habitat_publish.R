#!/usr/bin/env Rscript
# habitat_publish.R — build and publish the habitat export (link#308).
#
# Two modes, as wet's discharge publish (NewGraphEnvironment/wet#7):
#
# BUILD (default): lnk_scenario_export() into a local root, then check the
# tree against its own manifest. Reads persisted runs; writes only files.
#
#   Rscript data-raw/habitat_publish.R --root=<dir> \
#     --configs=default:fresh_default[,bcfishpass:fresh] \
#     [--wsgs=DUNC,KOTL] [--species=BT,RB] [--replace] [--report=<dir>] \
#     [--tiles] [--tiles-diff=<to>~<from>,...] [--rollup]
#   Rscript data-raw/habitat_publish.R --root=<dir> --rollup [--report=<dir>]
#
# --tiles: after the export, build each exported config's PMTiles
# (lnk_tiles_build(), link#335; tippecanoe on the PATH) at
# tiles/v2/config=<config>.pmtiles and list them in the manifest. Without it
# an exported config has no tiles: they were built from the parts it
# replaced, and PUBLISH refuses to drop live tiles.
# --tiles-diff=<to>~<from>: after that, build the change tiles of config <to>
# against config <from> (lnk_tiles_diff_build(), link#593) at
# tiles/diff/v1/<to>~<from>.pmtiles; both configs' parts must be in the root.
# An export naming either config drops its change tiles, as it drops tiles.
# PUBLISH puts, versions, deletes and reads back change tiles as it does tiles,
# and refuses to drop a live change tiles key unless LNK_PUBLISH_REPLACE=1.
# --rollup: last, write the roll-up table of every config in the root
# (lnk_scenario_rollup(), link#631) at rollup/v1/habitat_km.csv and list it in
# the manifest. With no --configs it works on a root already built and exports
# nothing: the root must match its manifest first, and any argument but --root
# and --report stops the run. An export of any config drops the table, and
# PUBLISH handles it as it does change tiles.
#
# --wsgs / --species into a root that already holds more of a config stop
# unless --replace: an export replaces each config it names wholesale.
#
# A root holds every config published to it. An export replaces only the
# configs it names and carries the others forward from the root's manifest,
# so build into the same root the bucket was published from.
#
# PUBLISH (LNK_PUBLISH=1): upload a built root. Nothing is rebuilt.
#
#   LNK_PUBLISH=1 Rscript data-raw/habitat_publish.R --root=<dir> \
#     --target=s3://<bucket>/<prefix> [--first]
#
# --target has no default (the live export is s3://fresh-bc/habitat/fwa/v1).
# --first says that nothing need be published there yet: it allows a target
# with no manifest and does not ask for one, so with a manifest there the
# comparison in step 2 runs as always.
#
#   1. The local tree must still match its manifest (every part, file, tiles
#      file and the roll-up table).
#   2. Before anything is written: this root must not lose anything live
#      (a config, a group:species pair, a group's newer build, a config's
#      tiles or the roll-up table; LNK_PUBLISH_REPLACE=1 to remove or roll back on purpose,
#      which prints each loss and records it in the manifest, publish_replaced; the
#      same root published again keeps that record), and each
#      provenance/ and config/ key must be absent or carry the same md5 (its
#      single-PUT ETag under the bucket's SSE-S3). The current ETags come from
#      one listing of the prefix (list-objects-v2), not a call per key.
#      Then the live manifest's ETag is read again: if it is no longer the one
#      compared with, PUBLISH stops with nothing written.
#   3. Every put goes on one pool of LNK_PUBLISH_JOBS aws processes (default
#      8; link#488, where one at a time took 53 min for a province): parts,
#      per-group parts whose ETag is not already their md5 (barriers/,
#      barrier_overrides/, #465; barrier_override_evidence/, #725), tiles whose ETag is not already their md5
#      (tiles/, #335), the roll-up table under the same test (rollup/, #631),
#      the dependency map (replaced), and the new
#      provenance/ and config/ keys, which go with --if-none-match, so they are
#      written once and never deleted. Each put carries --content-md5, so S3
#      refuses a body that does not hash to the manifest's md5, and answers
#      with its VersionId. The pool returns only when every put has, and a
#      failed put stops PUBLISH before the manifest.
#   4. Each part's, tiles file's and the roll-up table's VersionId goes into the manifest: from its
#      put, or for an unchanged one from one list-object-versions of its
#      prefix.
#   5. manifest.json goes up last, no-cache, and only over the one compared
#      with (--if-match its ETag, or --if-none-match where there was none). If
#      another publish got there first, PUBLISH stops before step 6: this
#      root's parts are already up, and the message says what repairs that. A
#      publish whose own manifest is not up yet is not seen: run one at a time.
#   6. Keys under segment/, barriers/, barrier_overrides/,
#      barrier_override_evidence/, tiles/ and rollup/
#      that the manifest no longer names are deleted (on the pool). Nothing outside
#      them is ever deleted.
#   7. The published manifest is read back and must list the same parts,
#      per-group parts, tiles, roll-up table and md5s.
#
# Each step prints its seconds, and the end the minutes in all.
#
# Before step 2 (link#334): a build in the tree with no run_uid, a dirty
# link or fresh tree, or no logged thresholds, a recompute with no run_uid or
# a dirty tree, a config exported from a dirty tree, or tiles or a roll-up
# table built from a dirty tree, from other parts than the manifest lists or
# under another contract (#335, #631), refuses the publish
# (.lnk_publish_refusals()). LNK_PUBLISH_ALLOW="<reason>" publishes past it,
# and the manifest records the reason and the refusals (publish_allowed). The
# bucket's versioning must be Enabled: each part's and per-group part's S3
# VersionId is written into the manifest (atomically, locally) before the
# manifest goes up, so a reader can pin the exact bytes.
#
# The prefix is private (link#308, "Staged private first"): every call uses
# the caller's aws credentials, and readers need theirs too.
#
# Database for BUILD: local docker fwapg by default; override with
# LNK_EXPORT_DB / LNK_EXPORT_HOST / LNK_EXPORT_PORT / LNK_EXPORT_USER /
# LNK_EXPORT_PASSWORD.

suppressPackageStartupMessages({
  pkgload::load_all(quiet = TRUE)
})

opt <- function(name, default = NULL) {
  a <- grep(paste0("^--", name, "="), commandArgs(trailingOnly = TRUE),
            value = TRUE)
  if (length(a) == 0L) return(default)
  sub(paste0("^--", name, "="), "", a[length(a)])
}
split_csv <- function(x) {
  if (is.null(x)) return(NULL)
  v <- trimws(strsplit(x, ",")[[1]])
  v[nzchar(v)]
}
stamp <- function(...) {
  cat(format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), " ", ..., "\n",
      sep = "")
}

root <- opt("root")
if (is.null(root)) stop("--root=<dir> is required", call. = FALSE)
root <- normalizePath(root, mustWork = FALSE)

# Every part and file the manifest lists, checked on disk. `rollup = FALSE`
# leaves the roll-up table out: before it is written again, a lost or changed
# one must not block its own replacement.
verify_tree <- function(root, rollup = TRUE) {
  m <- jsonlite::fromJSON(file.path(root, "manifest.json"),
                          simplifyVector = FALSE)
  ent <- c(m$parts, m$group_parts, m$files, m$tiles, m$tiles_diff,
           if (rollup) m$rollup,
           if (!is.null(m$dependencies)) list(m$dependencies))
  bad <- Filter(Negate(is.null), lapply(ent, function(e) {
    f <- file.path(root, .lnk_key_check(e$key))
    if (!file.exists(f)) return(paste(e$key, "missing"))
    if (!identical(as.numeric(file.size(f)), as.numeric(e$bytes))) {
      return(paste(e$key, "size differs"))
    }
    if (!identical(unname(tools::md5sum(f)), e$md5)) {
      return(paste(e$key, "md5 differs"))
    }
    NULL
  }))
  list(manifest = m, n = length(ent), bad = unlist(bad))
}

if (identical(Sys.getenv("LNK_PUBLISH"), "1")) {
  # ---- PUBLISH ---------------------------------------------------------------
  target <- opt("target")
  if (is.null(target)) {
    stop("--target=s3://<bucket>/<prefix> is required: say where to publish",
         call. = FALSE)
  }
  target <- sub("/$", "", target)
  first <- "--first" %in% commandArgs(trailingOnly = TRUE)
  if (!grepl("^s3://[a-z0-9.-]+/.+", target)) {
    stop("--target must be s3://<bucket>/<prefix>", call. = FALSE)
  }
  bucket <- sub("^s3://([^/]+)/.*$", "\\1", target)
  prefix <- sub("^s3://[^/]+/", "", target)
  stamp("PUBLISH ", root, " -> ", target)

  v <- verify_tree(root)
  if (length(v$bad) > 0L) {
    stop("the local tree no longer matches its manifest: ",
         paste(v$bad, collapse = "; "), call. = FALSE)
  }
  m <- v$manifest

  jobs <- .lnk_publish_jobs()
  t_all <- Sys.time()
  t_step <- Sys.time()
  step_done <- function(what) {
    now <- Sys.time()
    stamp(sprintf("%s in %.1f s", what, as.numeric(difftime(now, t_step,
                                                             units = "secs"))))
    t_step <<- now
  }
  aws_ok <- function(...) {
    a <- c(...)
    .lnk_publish_run(list(list(label = paste(a[1:2], collapse = " "),
                               args = a)))[[1]]$out
  }
  # ETag of one existing key, or NA when it is absent (404). Any other failure
  # (403, network) stops: absence must be proven, not assumed.
  etag <- function(key) {
    r <- .lnk_publish_aws(list(label = key, args = c(
      "s3api", "head-object", "--bucket", bucket, "--key", key,
      "--query", "ETag", "--output", "text")))
    if (r$status == 0L) return(gsub('"', "", r$out[length(r$out)]))
    if (any(grepl("\\(404\\)|Not Found", r$out))) return(NA_character_)
    stop("aws s3api head-object ", key, " failed: ",
         paste(r$out, collapse = " "), call. = FALSE)
  }

  # The builds a floodplain item can name and rebuild (link#334), and the
  # bucket keeping every version a manifest will name.
  allowed <- .lnk_publish_gate(.lnk_publish_refusals(m, root),
                               Sys.getenv("LNK_PUBLISH_ALLOW", ""))
  if (!is.null(allowed)) {
    stamp("PUBLISH past ", length(allowed$refusals), " refusal(s): ",
          allowed$reason)
  }
  vs <- aws_ok("s3api", "get-bucket-versioning", "--bucket", bucket,
               "--query", "Status", "--output", "text")
  if (!identical(trimws(vs[length(vs)]), "Enabled")) {
    stop("bucket ", bucket, " versioning is '", vs[length(vs)], "', not ",
         "Enabled: the manifest's version ids would not pin anything",
         call. = FALSE)
  }

  # The manifest goes up on a condition (below), so an aws that cannot send one
  # is refused here. A skeleton is printed without a request being made, and an
  # option aws does not know stops it.
  r <- .lnk_publish_aws(list(label = "put-object --if-match", args = c(
    "s3api", "put-object", "--bucket", bucket, "--key", "x", "--if-match", "x",
    "--generate-cli-skeleton", "output")))
  if (r$status != 0L) {
    stop("this aws does not know put-object --if-match, which PUBLISH needs ",
         "to replace only the manifest it compared with; install a newer aws ",
         "command line: ", paste(r$out[nzchar(r$out)], collapse = " "),
         call. = FALSE)
  }

  # Every check before the first write, so a refusal leaves the bucket as it
  # was. (a) The root must not lose anything live (.lnk_manifest_regressions:
  # a config, a pair, a newer build or recompute, a newer export); the root is
  # the whole published tree. (b) Each write-once key is absent or already
  # these bytes. Current ETags come from one listing of the prefix, not one
  # head-object per key (link#488).
  live <- paste(prefix, "manifest.json", sep = "/")
  # The ETag of the manifest judged here, NA where there is none: what is there
  # at the first put and at the manifest's own put must still be this one.
  judged <- etag(live)
  replaced <- NULL
  if (is.na(judged)) {
    stamp("no manifest.json is published at ", target, ", so there is nothing ",
          "to compare this root with",
          if (first) ": the first publish there (--first)" else
            " (--first says that is expected)")
  } else {
    live_f <- tempfile(fileext = ".json")
    .lnk_fetch_file(paste0(target, "/manifest.json"), live_f)
    # a single put's ETag under the bucket's SSE-S3 is its md5
    if (grepl("^[0-9a-f]{32}$", judged) &&
          !identical(unname(tools::md5sum(live_f)), judged)) {
      stop("the published manifest.json changed while it was read. Nothing ",
           "was written: run PUBLISH again", call. = FALSE)
    }
    live_cfg <- attr(lnk_catalog(live_f), "configs")
    live_m <- jsonlite::fromJSON(live_f, simplifyVector = FALSE)
    live_names <- vapply(live_cfg, function(x) x$config, character(1))
    lost <- .lnk_manifest_regressions(live_m, m, live_names)
    # tiles lines carry their own remedies (#335)
    tl_lost <- .lnk_manifest_tiles_lost(live_m, m, live_names)
    td_lost <- .lnk_manifest_tiles_diff_lost(live_m, m)
    ru_lost <- .lnk_manifest_rollup_lost(live_m, m)
    lost_tiles <- c(tl_lost, .lnk_manifest_tiles_redefined(live_m, m),
                    td_lost)
    # a later contract version's key, which a newer link published: not this
    # link's to drop, REPLACE or not
    later <- c(tl_lost[attr(tl_lost, "later") %||% logical(0)],
               td_lost[attr(td_lost, "later") %||% logical(0)])
    if (length(later) > 0L) {
      stop("this root would drop tiles a newer link published: ",
           paste(later, collapse = "; "), call. = FALSE)
    }
    if (any(attr(ru_lost, "later"))) {
      stop("this root would drop a roll-up table a newer link published: ",
           paste(ru_lost[attr(ru_lost, "later")], collapse = "; "),
           call. = FALSE)
    }
    any_lost <- (length(lost) + length(lost_tiles) + length(ru_lost)) > 0L
    if (any_lost && !identical(Sys.getenv("LNK_PUBLISH_REPLACE"), "1")) {
      stop("this root would replace what is published: ",
           if (length(lost)) paste0(paste(lost, collapse = "; "),
                                    ". Seed the root from the bucket (aws s3 ",
                                    "sync) and re-export"),
           if (length(lost) && length(lost_tiles)) ". Tiles: ",
           if (length(lost_tiles)) paste(lost_tiles, collapse = "; "),
           if (length(ru_lost) && length(lost) + length(lost_tiles)) ". ",
           if (length(ru_lost)) paste(ru_lost, collapse = "; "),
           ". LNK_PUBLISH_REPLACE=1 publishes past all of these.",
           call. = FALSE)
    }
    if (any_lost) {
      # what the refusal would have named, for the log and the manifest
      replaced <- Filter(length, list(configs = as.character(lost),
                                      tiles = as.character(lost_tiles),
                                      rollup = as.character(ru_lost)))
      stamp("PUBLISH past ", length(unlist(replaced)), " loss(es) ",
            "(LNK_PUBLISH_REPLACE=1)")
      for (x in unlist(replaced)) stamp("  replaces: ", x)
      replaced <- lapply(replaced, I)
    } else if (.lnk_manifest_same_build(live_m, m)) {
      # this publish run again (its deletes failed, say): it loses nothing now,
      # so what it replaced the first time is kept rather than forgotten
      replaced <- live_m$publish_replaced
    }
  }
  etags <- .lnk_publish_list(bucket, paste0(prefix, "/"), "etag")
  have <- function(key) {
    e <- etags[paste(prefix, key, sep = "/")]
    if (is.na(e)) NA_character_ else unname(e)
  }
  new_files <- Filter(function(f) {
    e <- have(f$key)
    if (!is.na(e) && !identical(e, f$md5)) {
      stop(f$key, " is already published with ETag ", e, ", not md5 ", f$md5,
           ". provenance/ and config/ are written once; seed the root's ",
           "copies from the bucket (aws s3 sync) rather than rebuilding them.",
           call. = FALSE)
    }
    is.na(e)
  }, m$files)
  # one part per group per config, most unchanged between runs: an ETag that
  # is already the md5 (a single PUT under SSE-S3) is these bytes
  gp_same <- vapply(m$group_parts, function(p) identical(have(p$key), p$md5),
                    logical(1))
  # tiles are the same bytes from the same parts (tippecanoe writes the same
  # file twice from one input, #335), so an ETag already their md5 is them
  tl_same <- vapply(m$tiles, function(p) identical(have(p$key), p$md5),
                    logical(1))
  # The change tiles' clause in a summary line; empty when the manifest has none.
  td_clause <- function(n, of = NULL) {
    if (length(m$tiles_diff) == 0L) return("")
    paste0(", ", if (is.null(of)) n else sprintf("%d of %d", n, of),
           " change tiles")
  }
  td_same <- vapply(m$tiles_diff, function(p) identical(have(p$key), p$md5),
                    logical(1))
  # the roll-up table is the same bytes from the same parts too (#631)
  ru_same <- vapply(m$rollup, function(p) identical(have(p$key), p$md5),
                    logical(1))
  ru_clause <- function(what) {
    if (length(m$rollup) == 0L) "" else paste0(", the roll-up table", what)
  }
  step_done(sprintf("checks: %d keys listed, %d of %d files new, %d of %d per-group parts and %d of %d tiles unchanged",
                    length(etags), length(new_files), length(m$files),
                    sum(gp_same), length(m$group_parts), sum(tl_same),
                    length(m$tiles)))
  if (length(m$tiles_diff) > 0L) {
    step_done(sprintf("checks: %d of %d change tiles unchanged", sum(td_same),
                      length(m$tiles_diff)))
  }
  if (length(m$rollup) > 0L) {
    step_done(paste("checks: the roll-up table is",
                    if (all(ru_same)) "unchanged" else "new or changed"))
  }

  # The checks above take minutes on a full tree, and a second publish can
  # finish in them. From here on the bucket changes.
  if (!identical(etag(live), judged)) {
    stop("the manifest.json published at ", target, " changed since this root ",
         "was compared with it. Nothing was written: run PUBLISH again, which ",
         "compares with the new one", call. = FALSE)
  }

  # Every put on one pool (LNK_PUBLISH_JOBS at once), each with --content-md5
  # so S3 refuses a body that does not hash to the manifest's md5, and each
  # answering with its VersionId. provenance/ and config/ go with
  # --if-none-match: the write is the check, a key that appeared since is a 412
  # and stops PUBLISH. The pool returns only when every put has, and every
  # result is checked, so a failed put stops before the manifest.
  pq <- "application/vnd.apache.parquet"
  calls <- c(
    lapply(new_files, function(f) {
      type <- if (grepl("\\.parquet$", f$key)) pq else "text/plain"
      .lnk_publish_put_call(bucket, paste(prefix, f$key, sep = "/"),
                            file.path(root, f$key), type, f$md5,
                            c("--if-none-match", "*"))
    }),
    lapply(c(m$parts, m$group_parts[!gp_same],
             if (!is.null(m$dependencies)) list(m$dependencies)),
           function(p) {
             .lnk_publish_put_call(bucket, paste(prefix, p$key, sep = "/"),
                                   file.path(root, p$key), pq, p$md5)
           }),
    lapply(c(m$tiles[!tl_same], m$tiles_diff[!td_same]), function(p) {
      .lnk_publish_put_call(bucket, paste(prefix, p$key, sep = "/"),
                            file.path(root, p$key), "application/vnd.pmtiles",
                            p$md5)
    }),
    lapply(m$rollup[!ru_same], function(p) {
      .lnk_publish_put_call(bucket, paste(prefix, p$key, sep = "/"),
                            file.path(root, p$key), "text/csv", p$md5)
    }))
  res <- .lnk_publish_run(calls, jobs)
  put_version <- vapply(res, .lnk_publish_put_version, character(1))
  names(put_version) <- vapply(calls, function(x) sub("^put ", "", x$label),
                               character(1))
  step_done(sprintf("put %d new files, %d parts, %d of %d per-group parts, %d of %d tiles%s%s%s (%d at once)",
                    length(new_files), length(m$parts), sum(!gp_same),
                    length(m$group_parts), sum(!tl_same), length(m$tiles),
                    td_clause(sum(!td_same), length(m$tiles_diff)),
                    if (all(ru_same)) "" else ru_clause(""),
                    if (!is.null(m$dependencies)) ", the dependency map" else "",
                    min(jobs, length(calls))))

  # Name each part's version in the manifest before it goes up (link#334):
  # from its put's reply, or for an unchanged per-group part from one listing
  # of the per-group prefixes. Rewritten locally first, atomically, so the
  # local copy is what is read back; the manifest cannot name its own version
  # (list-object-versions).
  latest <- character(0)
  if (any(gp_same) || any(tl_same) || any(td_same) || any(ru_same)) {
    dirs <- unique(sub("/.*$", "", vapply(c(m$group_parts[gp_same],
                                            m$tiles[tl_same],
                                            m$tiles_diff[td_same],
                                            m$rollup[ru_same]),
                                          function(p) p$key, character(1))))
    for (d in dirs) {
      latest <- c(latest, .lnk_publish_list(bucket, paste0(prefix, "/", d, "/"),
                                            "version"))
    }
  }
  version <- function(key) {
    k <- paste(prefix, key, sep = "/")
    v <- if (k %in% names(put_version)) put_version[[k]] else
      if (k %in% names(latest)) latest[[k]] else NA_character_
    if (is.na(v) || !nzchar(v) || v %in% c("None", "null")) {
      stop(k, " has no VersionId", call. = FALSE)
    }
    v
  }
  for (i in seq_along(m$parts)) {
    m$parts[[i]]$version_id <- version(m$parts[[i]]$key)
  }
  for (i in seq_along(m$group_parts)) {
    m$group_parts[[i]]$version_id <- version(m$group_parts[[i]]$key)
  }
  for (i in seq_along(m$tiles)) {
    m$tiles[[i]]$version_id <- version(m$tiles[[i]]$key)
  }
  for (i in seq_along(m$tiles_diff)) {
    m$tiles_diff[[i]]$version_id <- version(m$tiles_diff[[i]]$key)
  }
  for (i in seq_along(m$rollup)) {
    m$rollup[[i]]$version_id <- version(m$rollup[[i]]$key)
  }
  if (!is.null(m$dependencies)) {
    m$dependencies$version_id <- version(m$dependencies$key)
  }
  m$publish_allowed <- allowed
  m$publish_replaced <- replaced
  f_man <- file.path(root, "manifest.json")
  tmp_man <- tempfile(tmpdir = root, fileext = ".json")
  jsonlite::write_json(m, tmp_man, auto_unbox = TRUE, pretty = TRUE,
                       digits = NA, null = "null", na = "null")
  if (!file.rename(tmp_man, f_man)) {
    unlink(tmp_man)
    stop("could not write the versioned manifest", call. = FALSE)
  }
  step_done(sprintf("versions recorded for %d parts, %d per-group parts and %d tiles%s%s",
                    length(m$parts), length(m$group_parts), length(m$tiles),
                    td_clause(length(m$tiles_diff)), ru_clause("")))
  # Only over the manifest judged above. This root's parts are up, so a refusal
  # here prevents the deletes and does not undo the parts.
  md5_man <- unname(tools::md5sum(f_man))
  r <- .lnk_publish_aws(.lnk_publish_put_call(
    bucket, live, f_man, "application/json", md5_man,
    c("--cache-control", "no-cache",
      if (is.na(judged)) c("--if-none-match", "*") else c("--if-match", judged))))
  if (r$status != 0L) {
    # aws sends a put again when its reply is lost, and the second is then
    # refused by the first: these bytes being there is this put having landed.
    # A failed read-back is no answer, and is said as one.
    why <- paste(utils::tail(r$out[nzchar(r$out)], 3L), collapse = " ")
    now <- tryCatch(etag(live), error = function(e) e)
    if (inherits(now, "error")) {
      stop("whether manifest.json was put is not known: ", why, "; and ",
           conditionMessage(now), ". Nothing was deleted, and this root's ",
           "parts are already at ", target, ". Run this PUBLISH again with ",
           "this root as it is: it reads what is there first", call. = FALSE)
    }
    # What is there now says what happened, whatever the error was called.
    if (!identical(now, md5_man)) {
      up <- paste0(" (", why, "). Nothing was deleted, but this root's parts ",
                   "are already at ", target)
      if (identical(now, judged)) {
        stop("manifest.json was not put", up, ": run this PUBLISH again",
             call. = FALSE)
      }
      if (is.na(now)) {
        stop("the published manifest.json was removed while the parts went ",
             "up, so this one was not put", up, ", with no manifest: run this ",
             "PUBLISH again", call. = FALSE)
      }
      stop("the published manifest.json changed while the parts went up, so ",
           "this one was not written over it", up, ", under a manifest that ",
           "does not list them. To repair it: PUBLISH the other tree again, ",
           "or restore the parts' older versions; then compare this root with ",
           "what is there by running its PUBLISH again", call. = FALSE)
    }
  }
  step_done("put manifest.json")

  named <- paste(prefix, vapply(c(m$parts, m$group_parts, m$tiles,
                                  m$tiles_diff, m$rollup),
                                function(p) p$key, character(1)), sep = "/")
  stale <- character(0)
  for (d in c("segment", "barriers", "barrier_overrides",
              "barrier_override_evidence", "tiles", "rollup")) {
    seg <- paste0(prefix, "/", d, "/")
    keys <- names(.lnk_publish_list(bucket, seg, "etag"))
    st <- setdiff(keys, named)
    stopifnot(all(startsWith(st, seg)))
    stale <- c(stale, st)
  }
  .lnk_publish_run(lapply(stale, function(k) {
    list(label = paste("delete", k),
         args = c("s3api", "delete-object", "--bucket", bucket, "--key", k))
  }), jobs)
  for (k in stale) stamp("deleted stale ", k)
  step_done(sprintf("%d stale keys deleted", length(stale)))

  pub <- lnk_catalog(paste0(target, "/manifest.json"))
  loc <- lnk_catalog(f_man)
  if (!identical(pub$key, loc$key) || !identical(pub$md5, loc$md5)) {
    stop("the published manifest does not list the local parts",
         call. = FALSE)
  }
  gp_keys <- function(mf) {
    vapply(mf$group_parts, function(p) paste(p$key, p$md5), character(1))
  }
  pub_m <- jsonlite::fromJSON(.lnk_fetch_text(paste0(target, "/manifest.json")),
                              simplifyVector = FALSE)
  if (!identical(gp_keys(pub_m), gp_keys(m)) ||
      !identical(pub_m$dependencies$md5, m$dependencies$md5)) {
    stop("the published manifest does not list the local per-group parts",
         call. = FALSE)
  }
  tl_keys <- function(mf) {
    vapply(mf$tiles, function(p) paste(p$key, p$md5), character(1))
  }
  if (!identical(tl_keys(pub_m), tl_keys(m))) {
    stop("the published manifest does not list the local tiles",
         call. = FALSE)
  }
  td_keys <- function(mf) {
    vapply(mf$tiles_diff, function(p) paste(p$key, p$md5), character(1))
  }
  if (!identical(td_keys(pub_m), td_keys(m))) {
    stop("the published manifest does not list the local change tiles",
         call. = FALSE)
  }
  ru_keys <- function(mf) {
    vapply(mf$rollup, function(p) paste(p$key, p$md5), character(1))
  }
  if (!identical(ru_keys(pub_m), ru_keys(m))) {
    stop("the published manifest does not list the local roll-up table",
         call. = FALSE)
  }
  step_done("read back")
  stamp(sprintf("published %d parts, %d per-group parts and %d tiles%s%s; %d stale keys deleted; %.1f min in all",
                nrow(pub), length(m$group_parts), length(m$tiles),
                td_clause(length(m$tiles_diff)), ru_clause(""),
                length(stale),
                as.numeric(difftime(Sys.time(), t_all, units = "mins"))))
  quit(save = "no")
}

# ---- BUILD -------------------------------------------------------------------
configs_arg <- opt("configs")
flags <- commandArgs(trailingOnly = TRUE)
rollup <- "--rollup" %in% flags
# --rollup with no --configs: the table of a root already built, no export
rollup_only <- rollup && is.null(configs_arg)
if (rollup_only) {
  # every argument but these, so a misspelled --configs is not a silent no-op
  other <- flags[!grepl("^--(rollup$|root=|report=)", flags)]
  if (length(other) > 0L) {
    stop("--rollup with no --configs exports nothing and takes only --root ",
         "and --report, so ", paste(other, collapse = ", "), " would be ",
         "ignored: leave it out, or name --configs", call. = FALSE)
  }
  if (!file.exists(file.path(root, "manifest.json"))) {
    stop("no manifest.json in ", root, ": --rollup with no --configs works ",
         "on a root already built", call. = FALSE)
  }
  v <- verify_tree(root, rollup = FALSE)
  if (length(v$bad) > 0L) {
    stop("the root no longer matches its manifest: ",
         paste(v$bad, collapse = "; "), call. = FALSE)
  }
} else {
  if (is.null(configs_arg)) {
    stop("--configs=<config>:<schema>[,...] is required: say which persist ",
         "schema holds each config's build", call. = FALSE)
  }
  pairs <- strsplit(split_csv(configs_arg), ":", fixed = TRUE)
  if (!all(lengths(pairs) == 2L)) {
    stop("bad --configs: want <config>:<schema>[,<config>:<schema>]",
         call. = FALSE)
  }
  configs <- stats::setNames(vapply(pairs, `[`, character(1), 2L),
                             vapply(pairs, `[`, character(1), 1L))
}

db <- list(
  dbname = Sys.getenv("LNK_EXPORT_DB", "fwapg"),
  host = Sys.getenv("LNK_EXPORT_HOST", "localhost"),
  port = as.integer(Sys.getenv("LNK_EXPORT_PORT", "5432")),
  user = Sys.getenv("LNK_EXPORT_USER", "postgres"))
stamp("BUILD reads database ", db$dbname, " at ", db$host, ":", db$port, " as ",
      db$user)
conn <- lnk_db_conn(
  dbname = db$dbname, host = db$host, port = db$port, user = db$user,
  password = Sys.getenv("LNK_EXPORT_PASSWORD", "postgres"))

t0 <- Sys.time()
# link's checkout as the export reads it, before the root is written (a root
# inside the checkout would read dirty afterwards); the tiles record the same
link_state <- list(sha = .lnk_pkg_git_sha("link"),
                   dirty = .lnk_pkg_git_dirty("link"))
if (rollup_only) {
  stamp("BUILD the roll-up table of ", root)
} else {
  stamp("BUILD ", paste(names(configs), configs, sep = ":", collapse = ","),
        " -> ", root)
  lnk_scenario_export(conn, configs, root, wsgs = split_csv(opt("wsgs")),
                      species = split_csv(opt("species")),
                      replace = "--replace" %in% flags)
}
if ("--tiles" %in% flags) {
  # from the parts just written, checked by md5, into a scratch table
  # lnk_tiles_build() owns and drops (link#335)
  cat_built <- lnk_catalog(file.path(root, "manifest.json"))
  tiles <- lapply(unique(names(configs)), function(cf) {
    t1 <- Sys.time()
    e <- lnk_tiles_build(conn, cat_built, cf, root, link_state = link_state)
    stamp(sprintf("tiles %s: %d segments, %.1f MB in %.1f min", e$key,
                  as.integer(e$features), e$bytes / 1e6,
                  as.numeric(difftime(Sys.time(), t1, units = "mins"))))
    e
  })
  .lnk_manifest_tiles_set(root, tiles)
}
pairs <- unique(split_csv(opt("tiles-diff")))
if (length(pairs) > 0L) {
  # change tiles of <to> against <from>, from the parts in the root (#593)
  cat_built <- lnk_catalog(file.path(root, "manifest.json"))
  diffs <- lapply(pairs, function(pr) {
    cf <- strsplit(pr, "~", fixed = TRUE)[[1]]
    if (length(cf) != 2L || !all(nzchar(cf))) {
      stop("--tiles-diff takes <to>~<from>, not '", pr, "'", call. = FALSE)
    }
    t1 <- Sys.time()
    e <- lnk_tiles_diff_build(conn, cat_built, from = cf[2], to = cf[1], root,
                              link_state = link_state)
    stamp(sprintf("change tiles %s: %d segments, %d changed, %.1f MB in %.1f min",
                  e$key, as.integer(e$features),
                  as.integer(e$segments_changed), e$bytes / 1e6,
                  as.numeric(difftime(Sys.time(), t1, units = "mins"))))
    e
  })
  .lnk_manifest_tiles_diff_set(root, diffs)
}
if (rollup) {
  # last, and over every config in the root, those carried forward too (#631)
  t1 <- Sys.time()
  e <- lnk_scenario_rollup(conn, lnk_catalog(file.path(root, "manifest.json")),
                           root, link_state = link_state)
  .lnk_manifest_rollup_set(root, e)
  stamp(sprintf("roll-up table %s: %d rows, %d builds, %.0f kB in %.1f s",
                e$key, as.integer(e$rows), length(e$barrier_rules),
                e$bytes / 1e3,
                as.numeric(difftime(Sys.time(), t1, units = "secs"))))
}
DBI::dbDisconnect(conn)

v <- verify_tree(root)
if (length(v$bad) > 0L) {
  stop("the tree does not match its own manifest: ",
       paste(v$bad, collapse = "; "), call. = FALSE)
}
cat_local <- lnk_catalog(file.path(root, "manifest.json"))
stamp(if (rollup_only) "holds " else "built ", nrow(cat_local), " parts, ",
      length(v$manifest$tiles), " tiles, ",
      if (length(v$manifest$tiles_diff) > 0L)
        paste0(length(v$manifest$tiles_diff), " change tiles, ") else "",
      if (length(v$manifest$rollup) > 0L) "the roll-up table, " else "",
      "and ",
      length(v$manifest$files), " provenance/bundle files in ",
      format(round(difftime(Sys.time(), t0, units = "mins"), 1)),
      "; all verify")

report <- opt("report")
if (!is.null(report)) {
  dir.create(report, recursive = TRUE, showWarnings = FALSE)
  utils::write.csv(cat_local[, c("config", "species", "code", "drainage",
                                 "wsgs", "rows", "bytes", "md5")],
                   file.path(report, "parts.csv"), row.names = FALSE)
  cfgs <- attr(cat_local, "configs")
  runs <- do.call(rbind, lapply(cfgs, function(cf) {
    do.call(rbind, lapply(cf$runs, function(r) {
      data.frame(config = cf$config, wsg = r$watershed_group_code,
                 run_id = r$run_id, run_uid = r$run_uid %||% NA_character_,
                 config_hash = r$config_hash,
                 thresholds_logged = isTRUE(cf$thresholds_logged[[
                   r$config_hash]]),
                 discharge_fill = r$discharge_fill %||% NA,
                 # NULL on a run from before #331, which read fwapg
                 discharge_source = r$discharge_source %||% "fwapg",
                 model = r$model %||% NA_character_,
                 link_dirty = r$link_dirty %||% NA,
                 recomputes = length(r$recompute_keys),
                 stringsAsFactors = FALSE)
    }))
  }))
  utils::write.csv(runs, file.path(report, "runs.csv"), row.names = FALSE)
  stamp("report in ", report)
}
