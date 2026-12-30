# The output vocabulary (#414): the table's invariants, the append-only rule
# against the default branch, and the resolver on every shipped config.

vocab_path <- function() system.file("extdata", "vocabulary.csv", package = "link")

test_that("the vocabulary table holds its invariants", {
  v <- lnk_vocabulary_read()
  expect_gt(nrow(v), 0)
  expect_true(all(grepl("^[a-z0-9]+(-[a-z0-9]+)*$", v$token)))
  expect_false(anyDuplicated(v$token) > 0)
  expect_true(all(v$axis %in% c("cut", "acc", "grad", "flow")))
  prefix <- c(cut = "cut-", acc = "acc-", grad = "grad-", flow = "q-")
  expect_true(all(startsWith(v$token, prefix[v$axis])))
  for (col in c("definition", "spec", "introduced")) {
    expect_true(all(!is.na(v[[col]]) & nzchar(trimws(v[[col]]))), info = col)
  }
  # A version, or `next` until the release that ships the row fills it
  # (#523).
  ver <- "^[0-9]+\\.[0-9]+\\.[0-9]+$"
  expect_true(all(grepl(ver, v$introduced) | v$introduced == "next"))
  expect_true(all(is.na(v$retired) | grepl(ver, v$retired) |
                    v$retired == "next"))
  live <- v[is.na(v$retired), ]
  expect_false(anyDuplicated(paste(live$axis, live$spec)) > 0)
  ret <- v[!is.na(v$retired) & grepl(ver, v$retired) &
             grepl(ver, v$introduced), ]
  expect_true(all(package_version(ret$retired) >=
                    package_version(ret$introduced)))
  # A row introduced at the coming release cannot be retired at an earlier
  # one.
  expect_false(any(v$introduced == "next" & !is.na(v$retired) &
                     v$retired != "next"))
  # A branch names its release `next`: a version above the package's own is
  # one a branch guessed, and two branches guessing collide (#523). The
  # release writes its own version, which equals it.
  pkg <- utils::packageVersion("link")
  for (col in c("introduced", "retired")) {
    x <- v[[col]][!is.na(v[[col]]) & grepl(ver, v[[col]])]
    expect_true(all(package_version(x) <= pkg),
                info = paste(col, "above", format(pkg), "(write next)"))
  }
})

vocab_write <- function(lines) {
  f <- withr::local_tempfile(fileext = ".csv", .local_envir = parent.frame())
  writeLines(lines, f, useBytes = TRUE)
  f
}

vocab_header <- '"token","axis","definition","spec","introduced","retired"'

test_that("introduced and retired take a version or next, nothing else (#523)", {
  ok <- vocab_write(c(vocab_header,
                      '"cut-a","cut","d","s1","0.1.0","next"',
                      '"cut-b","cut","d","s2","next",',
                      '"cut-c","cut","d","s3","0.1.0","0.2.0"'))
  v <- link:::.lnk_vocabulary_read_path(ok)
  expect_identical(v$introduced, c("0.1.0", "next", "0.1.0"))
  expect_identical(v$retired, c("next", NA, "0.2.0"))
  for (bad in c('"cut-a","cut","d","s1","0.1","0.2.0"',
                '"cut-a","cut","d","s1","v0.1.0",',
                '"cut-a","cut","d","s1","Next",',
                '"cut-a","cut","d","s1","0.1.0","0.2"',
                '"cut-a","cut","d","s1","0.1.0","nxt"',
                '"cut-a","cut","d","s1","0.1.0"," 0.2.0"')) {
    f <- vocab_write(c(vocab_header, bad))
    expect_error(link:::.lnk_vocabulary_read_path(f),
                 "a version \\(x\\.y\\.z\\) or next", info = bad)
  }
})

test_that("a token retired at the coming release reads as retired (#523)", {
  vocab <- data.frame(token = c("acc-a", "acc-b"), axis = "acc",
                      definition = "d", spec = c("s1", "s2"),
                      introduced = c("0.1.0", "next"),
                      retired = c("next", NA))
  expect_identical(link:::.lnk_vocabulary_match(c(acc = "s2"), vocab),
                   c(acc = "acc-b"))
  expect_error(link:::.lnk_vocabulary_match(c(acc = "s1"), vocab, "x"),
               "retired token acc-a")
})

test_that("the release fills next in introduced and retired only (#523)", {
  lines <- c(vocab_header,
             '"cut-a","cut","next, then more","next","0.1.0","next"',
             '"cut-b","cut","d","s2","next",',
             '"cut-c","cut","d","s3","next","next"',
             '"cut-d","cut","d","s4","0.1.0","0.2.0"')
  f <- vocab_write(lines)
  n <- link:::.lnk_vocabulary_fill(f, "0.96.0")
  expect_identical(n, 4L)
  filled <- c(vocab_header,
              '"cut-a","cut","next, then more","next","0.1.0","0.96.0"',
              '"cut-b","cut","d","s2","0.96.0",',
              '"cut-c","cut","d","s3","0.96.0","0.96.0"',
              '"cut-d","cut","d","s4","0.1.0","0.2.0"')
  expect_identical(readLines(f), filled)
  # Unquoted cells keep their quoting, and CRLF its line endings.
  g <- withr::local_tempfile(fileext = ".csv")
  writeBin(charToRaw(paste0(vocab_header, "\r\n",
                            "cut-a,cut,d,s1,next,\r\n")), g)
  link:::.lnk_vocabulary_fill(g, "1.2.3")
  expect_identical(rawToChar(readBin(g, "raw", file.size(g))),
                   paste0(vocab_header, "\r\n", "cut-a,cut,d,s1,1.2.3,\r\n"))
})

test_that("a fill with no next leaves the file byte-identical (#523)", {
  f <- vocab_write(c(vocab_header,
                     '"cut-a","cut","next","s1","0.1.0","0.2.0"',
                     '"cut-b","cut","d","next","0.1.0",'))
  before <- tools::md5sum(f)
  expect_identical(link:::.lnk_vocabulary_fill(f, "9.9.9"), 0L)
  expect_identical(unname(tools::md5sum(f)), unname(before))
  # The shipped table with a `next` in each column, filled, keeps every
  # other cell. A branch carrying its own `next` rows (a token in flight)
  # adds to the count, so it is counted, not assumed.
  w <- lnk_vocabulary_read()
  live <- which(is.na(w$retired))[1]
  w$retired[live] <- "next"
  w$introduced[nrow(w)] <- "next"
  n_next <- sum(w$retired %in% "next") + sum(w$introduced %in% "next")
  expect_gte(n_next, 2L)
  g <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv(w, g, row.names = FALSE, na = "", fileEncoding = "UTF-8")
  expect_identical(link:::.lnk_vocabulary_fill(g, "9.9.9"), as.integer(n_next))
  want <- w
  want$retired[want$retired %in% "next"] <- "9.9.9"
  want$introduced[want$introduced %in% "next"] <- "9.9.9"
  expect_identical(link:::.lnk_vocabulary_read_path(g), want)
})

test_that("the fill refuses a malformed version and leaves the file (#523)", {
  f <- vocab_write(c(vocab_header, '"cut-b","cut","d","s2","next",'))
  before <- tools::md5sum(f)
  for (bad in list("0.96", "v0.96.0", "next", NA_character_, c("1.0.0", "2.0.0"),
                   0.96)) {
    expect_error(link:::.lnk_vocabulary_fill(f, bad), "version",
                 info = paste(bad, collapse = " "))
  }
  expect_identical(unname(tools::md5sum(f)), unname(before))
})

test_that("a vocabulary file with other columns is refused", {
  f <- withr::local_tempfile(fileext = ".csv")
  writeLines(c("token,axis,definition,spec,introduced",
               "cut-x,cut,d,s,0.1.0"), f)
  expect_error(link:::.lnk_vocabulary_read_path(f), "columns must be")
})

# A token is never renamed, removed or reused: against the default branch's
# copy, every row survives with its token, axis, spec and introduced version,
# and only an empty `retired` may be filled. Runs from a git checkout only.
vocab_base <- function() {
  root <- tryCatch(
    system2("git", c("-C", shQuote(testthat::test_path()), "rev-parse",
                     "--show-toplevel"), stdout = TRUE, stderr = FALSE),
    error = function(e) character(0), warning = function(w) character(0))
  if (length(root) != 1L) return(NULL)
  base <- tryCatch(
    system2("git", c("-C", shQuote(root), "show",
                     "origin/main:inst/extdata/vocabulary.csv"),
            stdout = TRUE, stderr = FALSE),
    error = function(e) character(0), warning = function(w) character(0))
  if (length(base) == 0L) return(NULL)
  f <- tempfile(fileext = ".csv")
  writeLines(base, f)
  list(base = link:::.lnk_vocabulary_read_path(f),
       head = link:::.lnk_vocabulary_read_path(
         file.path(root, "inst", "extdata", "vocabulary.csv")))
}

vocab_append_only <- function(base, head) {
  ver <- "^[0-9]+\\.[0-9]+\\.[0-9]+$"
  keep <- c("token", "axis", "spec")
  gone <- setdiff(base$token, head$token)
  m <- match(base$token, head$token)
  b <- base[!is.na(m), , drop = FALSE]
  h <- head[m[!is.na(m)], , drop = FALSE]
  edited <- b$token[rowSums(b[keep] != h[keep]) > 0]
  # A version the release filled in on the default branch never goes back to
  # `next`: the branch is behind and needs main merged in (#523).
  back <- function(bc, hc) {
    !is.na(bc) & grepl(ver, bc) & !is.na(hc) & hc == "next"
  }
  same_or_filled <- function(bc, hc) {
    (is.na(bc) & is.na(hc)) |
      (!is.na(bc) & !is.na(hc) &
         (bc == hc | (bc == "next" & grepl(ver, hc))))
  }
  intro_back <- back(b$introduced, h$introduced)
  intro_bad <- !intro_back & !same_or_filled(b$introduced, h$introduced)
  # `retired` may be filled from empty (a retirement) or from `next`.
  ret_back <- back(b$retired, h$retired)
  ret_bad <- !ret_back & !is.na(b$retired) &
    !same_or_filled(b$retired, h$retired)
  back_any <- intro_back | ret_back
  out <- c(
    if (length(gone)) paste0(gone, ": removed or renamed"),
    if (length(edited)) paste0(edited, ": token, axis or spec edited"),
    if (any(intro_bad)) paste0(b$token[intro_bad], ": introduced changed"),
    if (any(ret_bad)) paste0(b$token[ret_bad], ": unretired or retired changed"),
    if (any(back_any)) {
      paste0(b$token[back_any],
             ": a version on the default branch reads next here; merge main")
    }
  )
  as.character(out)
}

test_that("the append-only check catches a rename, an edit and an unretire", {
  base <- data.frame(token = c("cut-a", "acc-b"), axis = c("cut", "acc"),
                     definition = "d", spec = c("s1", "s2"),
                     introduced = "0.1.0", retired = c(NA, "0.2.0"))
  expect_length(vocab_append_only(base, base), 0)
  renamed <- base
  renamed$token[1] <- "cut-z"
  expect_identical(vocab_append_only(base, renamed),
                   "cut-a: removed or renamed")
  respec <- base
  respec$spec[1] <- "s9"
  expect_identical(vocab_append_only(base, respec),
                   "cut-a: token, axis or spec edited")
  reintro <- base
  reintro$introduced[1] <- "0.1.1"
  expect_identical(vocab_append_only(base, reintro),
                   "cut-a: introduced changed")
  unret <- base
  unret$retired[2] <- NA
  expect_identical(vocab_append_only(base, unret),
                   "acc-b: unretired or retired changed")
  retire <- base
  retire$retired[1] <- "0.3.0"
  added <- rbind(retire, data.frame(token = "q-c", axis = "flow",
                                    definition = "d", spec = "s3",
                                    introduced = "0.3.0", retired = NA))
  expect_length(vocab_append_only(base, added), 0)
})

test_that("next may become a version, never the reverse (#523)", {
  base <- data.frame(token = c("cut-a", "acc-b", "q-c"),
                     axis = c("cut", "acc", "flow"), definition = "d",
                     spec = c("s1", "s2", "s3"),
                     introduced = c("next", "0.1.0", "0.1.0"),
                     retired = c(NA, "next", NA))
  expect_length(vocab_append_only(base, base), 0)
  filled <- base
  filled$introduced[1] <- "0.3.0"
  filled$retired[2] <- "0.3.0"
  filled$retired[3] <- "next"
  expect_length(vocab_append_only(base, filled), 0)
  expect_identical(vocab_append_only(filled, base),
                   c("q-c: unretired or retired changed",
                     paste0(c("cut-a", "acc-b"), ": a version on the default ",
                            "branch reads next here; merge main")))
  unret <- base
  unret$retired[2] <- NA
  expect_identical(vocab_append_only(base, unret),
                   "acc-b: unretired or retired changed")
})

test_that("the vocabulary only grows against the default branch", {
  x <- vocab_base()
  skip_if(is.null(x), "no git checkout, or the default branch has no table")
  expect_identical(vocab_append_only(x$base, x$head), character(0))
})

test_that("each shipped config resolves to its tokens", {
  expect_identical(
    lnk_vocabulary_resolve(lnk_config("default")),
    c(cut = "cut-full-top-5", acc = "acc-v11", grad = "grad-seg",
      flow = "q-fwapg"))
  expect_identical(
    lnk_vocabulary_resolve(lnk_config("default_tuned")),
    c(cut = "cut-full-top-5", acc = "acc-v11", grad = "grad-seg",
      flow = "q-wet-fill"))
  # A barrier rule reaches no token, so the scenario shares default_tuned's (#630).
  expect_identical(
    lnk_vocabulary_resolve(lnk_config("default_tuned_xing")),
    c(cut = "cut-full-top-5", acc = "acc-v11", grad = "grad-seg",
      flow = "q-wet-fill"))
  # default_xing shares default's, for the same reason (#711).
  expect_identical(
    lnk_vocabulary_resolve(lnk_config("default_xing")),
    c(cut = "cut-full-top-5", acc = "acc-v11", grad = "grad-seg",
      flow = "q-fwapg"))
  # default_mad shares default_tuned's four tokens (its README says so).
  expect_identical(
    lnk_vocabulary_resolve(lnk_config("default_mad")),
    c(cut = "cut-full-top-5", acc = "acc-v11", grad = "grad-seg",
      flow = "q-wet-fill"))
  expect_identical(
    lnk_vocabulary_resolve(lnk_config("default_minimal")),
    c(cut = "cut-min-2", acc = "acc-v11", grad = "grad-seg",
      flow = "q-fwapg"))
  # default_minimal_mad shares default_minimal's cut and default_tuned's flow.
  expect_identical(
    lnk_vocabulary_resolve(lnk_config("default_minimal_mad")),
    c(cut = "cut-min-2", acc = "acc-v11", grad = "grad-seg",
      flow = "q-wet-fill"))
  # default_parent shares default's cut, access and flow; it reads the
  # minimal parent's gradient.
  expect_identical(lnk_vocabulary_resolve(lnk_config("default_parent")),
                   c(cut = "cut-full-top-5", acc = "acc-v11",
                     grad = "grad-parent-2", flow = "q-fwapg"))
  expect_identical(
    lnk_vocabulary_resolve(lnk_config("bcfishpass")),
    c(cut = "cut-full-ssf-all-4", acc = "acc-bcfp-6", grad = "grad-seg",
      flow = "q-fwapg"))
})

test_that("the record rule is in the cut and acc specs (#470)", {
  cfg <- lnk_config("default")
  ld <- suppressWarnings(lnk_load_overrides(cfg))
  s0 <- .lnk_vocabulary_specs(cfg, ld)
  expect_match(s0[["cut"]], "observation_records=sha256:", fixed = TRUE)
  # a tracker row that counts another alias moves both
  ld2 <- ld
  ld2$species_pooling <- rbind(ld$species_pooling, transform(
    ld$species_pooling[ld$species_pooling$species_obs == "SST", ],
    species_obs = "XST"))
  s2 <- .lnk_vocabulary_specs(cfg, ld2)
  expect_false(identical(s0[["cut"]], s2[["cut"]]))
  expect_false(identical(s0[["acc"]], s2[["acc"]]))
  # a rationale edit moves neither
  ld3 <- ld
  ld3$species_pooling$rationale <- "edited"
  s3 <- .lnk_vocabulary_specs(cfg, ld3)
  expect_identical(s0[c("cut", "acc")], s3[c("cut", "acc")])
  # the date rule moves both
  cfg4 <- cfg
  cfg4$pipeline$observation_record_date <- "any"
  s4 <- .lnk_vocabulary_specs(cfg4, ld)
  expect_false(identical(s0[["cut"]], s4[["cut"]]))
  expect_false(identical(s0[["acc"]], s4[["acc"]]))
  # the minimal network does not cut at records, so its cut spec has no digest
  m <- lnk_config("default_minimal")
  expect_no_match(.lnk_vocabulary_specs(m, suppressWarnings(
    lnk_load_overrides(m)))[["cut"]], "observation_records", fixed = TRUE)
})

test_that("default_minimal differs from default only in its cut token (#415)", {
  minimal <- lnk_vocabulary_resolve(lnk_config("default_minimal"))
  def <- lnk_vocabulary_resolve(lnk_config("default"))
  expect_identical(minimal[["cut"]], "cut-min-2")
  # Compared with default, not named: the two networks are compared because
  # only the cuts differ, and that must hold when default's acc token moves.
  others <- c("acc", "grad", "flow")
  expect_identical(minimal[others], def[others])
})

test_that("default_minimal_mad differs from default_minimal only in its flow token (#598)", {
  mm <- lnk_vocabulary_resolve(lnk_config("default_minimal_mad"))
  minimal <- lnk_vocabulary_resolve(lnk_config("default_minimal"))
  expect_identical(mm[["flow"]], "q-wet-fill")
  # Compared with default_minimal, not named: the two networks are compared
  # because only the discharge and size model differ, and that must hold
  # when default_minimal's other tokens move.
  others <- c("cut", "acc", "grad")
  expect_identical(mm[others], minimal[others])
})

test_that("default_tuned_parent differs from default_tuned only in its grad token (#540)", {
  tp <- lnk_vocabulary_resolve(lnk_config("default_tuned_parent"))
  tuned <- lnk_vocabulary_resolve(lnk_config("default_tuned"))
  expect_identical(tp[["grad"]], "grad-parent-2")
  others <- c("cut", "acc", "flow")
  expect_identical(tp[others], tuned[others])
  # Its parents' network shares acc and flow, or the spec would refuse.
  mm <- lnk_vocabulary_resolve(lnk_config("default_minimal_mad"))
  expect_identical(mm[c("acc", "flow")], tuned[c("acc", "flow")])
})

test_that("default_tuned_review shares default_tuned_parent's tokens (#700)", {
  # A habitat threshold reaches no token: the config hash tells the two apart.
  expect_identical(lnk_vocabulary_resolve(lnk_config("default_tuned_review")),
                   lnk_vocabulary_resolve(lnk_config("default_tuned_parent")))
})

test_that("grad-parent-2 is live and only the parent bundles resolve to it (#444, #463, #386, #540)", {
  v <- lnk_vocabulary_read()
  row <- v[v$token == "grad-parent-2", ]
  expect_equal(nrow(row), 1L)
  expect_true(is.na(row$retired))
  expect_identical(row$axis, "grad")
  expect_identical(row$spec, "gradient=parent;parent_cut=cut-min-2")
  configs <- list.files(system.file("extdata", "configs", package = "link"))
  resolved <- 0L
  for (cf in configs) {
    tok <- tryCatch(lnk_vocabulary_resolve(lnk_config(cf)), error = function(e) NULL)
    if (is.null(tok)) next
    resolved <- resolved + 1L
    parents <- c("default_parent", "default_tuned_parent",
                 "default_tuned_review")
    want <- if (cf %in% parents) "grad-parent-2" else "grad-seg"
    expect_identical(tok[["grad"]], want, info = cf)
  }
  # Five bundles resolve today; none resolving would pass the loop vacuously.
  expect_gte(resolved, 5L)
})

test_that("grad-fwa is live, its spec unique, and no shipped bundle resolves to it (#460)", {
  v <- lnk_vocabulary_read()
  row <- v[v$token == "grad-fwa", ]
  expect_equal(nrow(row), 1L)
  expect_true(is.na(row$retired))
  expect_identical(row$axis, "grad")
  expect_identical(row$spec, "gradient=fwa_segment")
  expect_equal(sum(v$axis == "grad" & v$spec == row$spec), 1L)
  expect_match(row$definition, "fwa_stream_networks_sp.gradient", fixed = TRUE)
  configs <- list.files(system.file("extdata", "configs", package = "link"))
  resolved <- 0L
  for (cf in configs) {
    tok <- tryCatch(lnk_vocabulary_resolve(lnk_config(cf)), error = function(e) NULL)
    if (is.null(tok)) next
    resolved <- resolved + 1L
    expect_false(identical(tok[["grad"]], "grad-fwa"), info = cf)
  }
  expect_gte(resolved, 4L)
})

test_that("the two stale gradient-class bundles have no tokens and refuse", {
  for (n in c("default_extrabreaks", "default_rearbreaks")) {
    expect_error(lnk_vocabulary_resolve(lnk_config(n)),
                 "no cut token .* has the spec", info = n)
  }
})

test_that("an edited break order or access gradient needs a new token", {
  cfg <- lnk_config("default")
  loaded <- lnk_load_overrides(cfg)

  moved <- cfg
  moved$pipeline$break_order <- rev(cfg$pipeline$break_order)
  expect_error(lnk_vocabulary_resolve(moved, loaded),
               "no cut token .* has the spec\n  break_order=crossings")

  steeper <- loaded
  steeper$parameters_fresh$access_gradient_max[
    steeper$parameters_fresh$species_code == "BT"] <- 0.18
  expect_error(lnk_vocabulary_resolve(cfg, steeper),
               "no acc token .* has the spec\n  sha256:")

  no_control <- loaded
  no_control$user_barriers_definite_control <- NULL
  expect_error(lnk_vocabulary_resolve(cfg, no_control),
               "no cut token .*barrier_inputs=user_barriers_definite,user_habitat")

  fewer <- cfg
  fewer$species <- setdiff(cfg$species, "GR")
  expect_error(lnk_vocabulary_resolve(fewer, loaded), "no acc token")

  present <- loaded
  present$wsg_species_presence$gr[1] <-
    if (identical(present$wsg_species_presence$gr[1], "t")) "" else "t"
  expect_error(lnk_vocabulary_resolve(cfg, present), "no acc token")
})

test_that("observation_breaks counts only when observations cut", {
  cfg <- lnk_config("default")
  no_obs <- cfg
  no_obs$pipeline$break_order <- setdiff(cfg$pipeline$break_order,
                                         "observations")
  a <- link:::.lnk_vocabulary_spec_cut(no_obs, lnk_load_overrides(cfg))
  no_obs$pipeline$observation_breaks <- "all"
  expect_identical(link:::.lnk_vocabulary_spec_cut(no_obs, lnk_load_overrides(cfg)), a)
  expect_false(grepl("observation_breaks", a))
})

test_that("the acc digest ignores how the files were written", {
  cfg <- lnk_config("default")
  loaded <- lnk_load_overrides(cfg)
  ref <- link:::.lnk_vocabulary_spec_acc(cfg, loaded)

  shuffled <- loaded
  pf <- shuffled$parameters_fresh
  pf <- pf[rev(seq_len(nrow(pf))), rev(names(pf))]
  pf$access_gradient_max <- as.character(pf$access_gradient_max)
  shuffled$parameters_fresh <- pf
  pres <- shuffled$wsg_species_presence
  pres$notes <- "edited free text"
  shuffled$wsg_species_presence <- pres[rev(seq_len(nrow(pres))), ]
  expect_identical(link:::.lnk_vocabulary_spec_acc(cfg, shuffled), ref)

  # A column the rules do not read (cluster geometry) is not access.
  clustered <- loaded
  clustered$parameters_fresh$cluster_bridge_distance <- 1
  expect_identical(link:::.lnk_vocabulary_spec_acc(cfg, clustered), ref)
})

test_that("a spelling the pipeline reads differently digests differently", {
  # .lnk_wsg_species_present() counts only "t": "TRUE" or " t" drops the
  # species from the model, so the rule set has changed.
  cfg <- lnk_config("default")
  loaded <- lnk_load_overrides(cfg)
  ref <- link:::.lnk_vocabulary_spec_acc(cfg, loaded)
  i <- which(loaded$wsg_species_presence$bt == "t")[1]
  for (v in c("TRUE", " t", "t ")) {
    l2 <- loaded
    l2$wsg_species_presence$bt[i] <- v
    expect_false(identical(link:::.lnk_vocabulary_spec_acc(cfg, l2), ref),
                 info = v)
  }
  na_vs_blank <- loaded
  j <- which(loaded$parameters_fresh$observation_species %in% NA)[1]
  na_vs_blank$parameters_fresh$observation_species[j] <- ""
  expect_false(identical(link:::.lnk_vocabulary_spec_acc(cfg, na_vs_blank),
                         ref))
})

test_that("the acc digest does not depend on the session's collation", {
  cfg <- lnk_config("default")
  loaded <- lnk_load_overrides(cfg)
  ref <- link:::.lnk_vocabulary_spec_acc(cfg, loaded)
  # Under a Czech collation "CH" sorts after "H", so after "GR".
  ok <- suppressWarnings(Sys.setlocale("LC_COLLATE", "cs_CZ.UTF-8"))
  skip_if(!nzchar(ok), "cs_CZ.UTF-8 collation not installed")
  withr::defer(Sys.setlocale("LC_COLLATE", "C"))
  skip_if(identical(sort(c("CH", "GR")), c("CH", "GR")),
          "this platform's cs_CZ collation does not reorder CH")
  expect_identical(link:::.lnk_vocabulary_spec_acc(cfg, loaded), ref)
})

test_that("what the pipeline reads exactly, the specs keep exactly", {
  cfg <- lnk_config("default")
  loaded <- lnk_load_overrides(cfg)
  cut <- link:::.lnk_vocabulary_spec_cut(cfg, loaded)
  acc <- link:::.lnk_vocabulary_spec_acc(cfg, loaded)

  # A gradient class's name is its label, which classify parses as the
  # threshold: the same values under another name are another cut.
  renamed <- cfg
  renamed$pipeline$gradient_classes <- list("1400" = 0.15, "2000" = 0.20,
                                            "2500" = 0.25, "3000" = 0.30)
  expect_false(identical(link:::.lnk_vocabulary_spec_cut(renamed, loaded),
                         cut))

  # Species codes are matched case-sensitively.
  lower <- cfg
  lower$species <- tolower(cfg$species)
  expect_false(identical(link:::.lnk_vocabulary_spec_acc(lower, loaded), acc))

  # A double that as.character() rounds is still another value.
  nudged <- loaded
  i <- which(nudged$parameters_fresh$species_code == "CH")
  nudged$parameters_fresh$access_gradient_max[i] <- 0.15000000000000002
  expect_false(identical(link:::.lnk_vocabulary_spec_acc(cfg, nudged), acc))

  # A date column (a classed double) is written as a date, not a number.
  dated <- loaded
  dated$parameters_fresh$observation_date_min <-
    as.Date(dated$parameters_fresh$observation_date_min)
  expect_identical(link:::.lnk_vocabulary_spec_acc(cfg, dated), acc)

  # Rows are sorted before hashing, so a duplicate key, whose first row the
  # pipeline reads, is refused.
  dup <- loaded
  dup$parameters_fresh <- rbind(dup$parameters_fresh,
                                dup$parameters_fresh[1, ])
  expect_error(link:::.lnk_vocabulary_spec_acc(cfg, dup),
               "duplicate parameters_fresh species_code")
  dup <- loaded
  dup$wsg_species_presence <- rbind(dup$wsg_species_presence,
                                    dup$wsg_species_presence[1, ])
  expect_error(link:::.lnk_vocabulary_spec_acc(cfg, dup),
               "duplicate wsg_species_presence")
})

test_that("a blank key cell in the table is refused, not matched", {
  f <- withr::local_tempfile(fileext = ".csv")
  writeLines(c("token,axis,definition,spec,introduced,retired",
               "cut-a,cut,d,,0.1.0,"), f)
  expect_error(link:::.lnk_vocabulary_read_path(f), "blank spec in row")
})

test_that("a retired match or two live matches refuse", {
  vocab <- data.frame(token = c("cut-a", "cut-b", "cut-c"), axis = "cut",
                      definition = "d", spec = c("s1", "s2", "s2"),
                      introduced = "0.1.0", retired = c("0.2.0", NA, NA))
  expect_error(link:::.lnk_vocabulary_match(c(cut = "s1"), vocab, "x"),
               "matches only the retired token cut-a")
  expect_error(link:::.lnk_vocabulary_match(c(cut = "s2"), vocab, "x"),
               "2 live cut tokens share one spec")
  vocab$retired[1] <- NA
  expect_identical(link:::.lnk_vocabulary_match(c(cut = "s1"), vocab, "x"),
                   c(cut = "cut-a"))
  # A retired token and its live successor share a spec when the code changed
  # the output and the spec did not (acc-v1 -> acc-v2, #399): the live one wins.
  vocab$retired[2] <- "0.2.0"
  expect_identical(link:::.lnk_vocabulary_match(c(cut = "s2"), vocab, "x"),
                   c(cut = "cut-c"))
})

test_that("the acc digest moves with observation_upstream (#401)", {
  cfg <- lnk_config("default")
  loaded <- lnk_load_overrides(cfg)
  a <- .lnk_vocabulary_spec_acc(cfg, loaded)
  cfg$pipeline$observation_upstream <- "group_gated"
  expect_false(identical(a, .lnk_vocabulary_spec_acc(cfg, loaded)))
  # Absent reads as group_gated, so it is the same rule set.
  g <- .lnk_vocabulary_spec_acc(cfg, loaded)
  cfg$pipeline$observation_upstream <- NULL
  expect_identical(.lnk_vocabulary_spec_acc(cfg, loaded), g)
})

test_that("pausing a species moves the acc spec (#432)", {
  cfg <- lnk_config("default")
  loaded <- lnk_load_overrides(cfg)
  modelled <- .lnk_vocabulary_spec_acc(cfg, loaded)
  # default pauses nothing since #516, so pause KO by hand.
  cfg$species <- setdiff(cfg$species, "KO")
  cfg$species_paused <- "KO"
  expect_false(identical(modelled, .lnk_vocabulary_spec_acc(cfg, loaded)))
})

test_that("a mixed-floor lift rule refuses before a run opens; bcfishpass still resolves (#236)", {
  cfg <- lnk_config("default")
  loaded <- lnk_load_overrides(cfg)
  loaded$parameters_barrier_lifts <- data.frame(
    species_code = "BT", rule = "salmon", barrier_kinds = "natural",
    observation_species = "CH;ST", observation_threshold = 2,
    observation_date_min = "2000-01-01", observation_buffer_m = 20,
    observation_control_apply = TRUE, date = "2026-11-24", source = "test",
    notes = "", stringsAsFactors = FALSE)
  expect_error(lnk_vocabulary_resolve(cfg, loaded),
               "BT rule salmon's lift counts")
  # bcfishpass's BT rule mixes floors without lift_floor, and resolves
  expect_no_error(lnk_vocabulary_resolve(lnk_config("bcfishpass")))
})

# The release fill sources one file and installs nothing (#545).
fill_script <- function() {
  d <- testthat::test_path("..", "..", "data-raw", "vocabulary_version_fill.R")
  testthat::skip_if_not(file.exists(d), "data-raw/vocabulary_version_fill.R absent")
  normalizePath(d)
}

fill_repo <- function(script_text = NULL, version = "9.9.9", tag = FALSE,
                      news_head = NULL, env = parent.frame()) {
  src <- testthat::test_path("..", "..", "R", "lnk_vocabulary.R")
  testthat::skip_if_not(file.exists(src), "R/lnk_vocabulary.R absent")
  testthat::skip_if(Sys.which("git") == "" || Sys.which("Rscript") == "",
                    "git or Rscript absent")
  d <- withr::local_tempdir(.local_envir = env)
  dir.create(file.path(d, "R"))
  dir.create(file.path(d, "inst", "extdata"), recursive = TRUE)
  file.copy(src, file.path(d, "R", "lnk_vocabulary.R"))
  writeLines(c("Package: link", paste("Version:", version)),
             file.path(d, "DESCRIPTION"))
  writeLines(c(paste("#", "link", news_head %||% version), "", "- x"),
             file.path(d, "NEWS.md"))
  writeLines(c(vocab_header,
               '"a-1","cut","d","s","0.1.0",',
               '"a-2","cut","d","s","next",',
               '"a-0","cut","d","s","0.0.1","next"'),
             file.path(d, "inst", "extdata", "vocabulary.csv"), useBytes = TRUE)
  system2("git", c("-C", shQuote(d), "init", "-q"))
  if (tag) {
    system2("git", c("-C", shQuote(d), "add", "."))
    system2("git", c("-C", shQuote(d), "-c", "user.name=t", "-c",
                     "user.email=t@t", "commit", "-q", "-m", "x"))
    system2("git", c("-C", shQuote(d), "tag", paste0("v", version)))
  }
  d
}

fill_run <- function(d, version = "9.9.9", loaded = NULL) {
  script <- fill_script()
  prof <- withr::local_tempfile(fileext = ".R", .local_envir = parent.frame())
  hook <- paste0("reg.finalizer(globalenv(), function(e) ",
                 "writeLines(loadedNamespaces(), '%s'), onexit = TRUE)")
  writeLines(sprintf(hook, loaded %||% tempfile()), prof)
  withr::local_dir(d)
  withr::local_envvar(c(R_PROFILE_USER = prof))
  out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                  c(shQuote(script), version),
                                  stdout = TRUE, stderr = TRUE))
  list(out = out, status = attr(out, "status") %||% 0L)
}

test_that("the fill script sources one file and loads no package (#545)", {
  txt <- readLines(fill_script())
  code <- txt[!grepl("^\\s*#", txt)]
  expect_false(any(grepl("load_all|pkgload|library\\(|requireNamespace",
                         code)))
  expect_true(any(grepl("lnk_vocabulary\\.R", code)))
})

test_that("the fill script fills next with no non-base namespace loaded (#545)", {
  d <- fill_repo()
  path <- file.path(d, "inst", "extdata", "vocabulary.csv")
  ns <- withr::local_tempfile()
  r <- fill_run(d, loaded = ns)
  expect_identical(r$status, 0L, info = paste(r$out, collapse = "\n"))
  expect_true(any(grepl("FILLED 2 9.9.9", r$out)))
  expect_identical(readLines(path),
                   c(vocab_header,
                     '"a-1","cut","d","s","0.1.0",',
                     '"a-2","cut","d","s","9.9.9",',
                     '"a-0","cut","d","s","0.0.1","9.9.9"'))
  base_ns <- c("base", "utils", "methods", "stats", "graphics", "grDevices",
               "datasets", "compiler", "tools")
  expect_identical(setdiff(readLines(ns), base_ns), character(0))
})

test_that("the fill script still refuses what it refused (#545)", {
  cases <- list(
    notbumped = function(e) fill_repo(version = "9.9.8", env = e),
    news = function(e) fill_repo(news_head = "9.9.8", env = e),
    tagged = function(e) fill_repo(tag = TRUE, env = e)
  )
  for (nm in names(cases)) {
    d <- cases[[nm]](environment())
    path <- file.path(d, "inst", "extdata", "vocabulary.csv")
    before <- unname(tools::md5sum(path))
    r <- fill_run(d, "9.9.9")
    expect_gt(r$status, 0L, label = nm)
    why <- c(notbumped = "bump the version", news = "first heading",
             tagged = "already tagged")[[nm]]
    expect_match(paste(r$out, collapse = "\n"), why, info = nm)
    expect_identical(unname(tools::md5sum(path)), before, info = nm)
  }
})
