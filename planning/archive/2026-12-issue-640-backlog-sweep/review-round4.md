# Code-check round 4: #640 backlog pass (planning/backlog.md)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (14 mechanisms, evidence blocks and `|` table rows skipped); the index's other headings by name only.
- `code-check-shell.md`: "`git diff a..b` compares TIPS", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A failed `git fetch` leaves the comparison you make next reading stale refs" (3 of 77 headings; the diff is Markdown, the only tools behind its claims are git and `gh`; 74 not read).
- `code-check-r.md`: no heading names a tool, shape or pattern this diff uses (Markdown only); 0 of 136 read.
- `code-check-spatial.md`: as above; 0 of 101 read.

index, diff and changed files read from file

## The rewritten Verified sentence against run 50331514001

Skip report of Actions run 50331514001 (`main` at 3c1f97f5, 2026-12-18), 618 skips, bucketed by reason:

| cause | skips |
|---|---|
| `data-raw/` file absent (incl. `file.exists(p)` = `data-raw/snapshot_bcfp.sh`) | 360 |
| `scripts/update_hosts.sh` | 7 |
| `R/` source (`R/ source not available` 2, `R/lnk_vocabulary.R absent` 2, `source tree not available` 2, both read `R/`) | 6 |
| source-tree `inst/` (`default thresholds absent`, `test-thresholds_knowledge_fill.R` via `test_path("..","..","inst",…)`) | 4 |
| `research/bcfp_divergence_taxonomy.yml` | 1 |
| git checkout (`test-lnk_stamp.R` "not a git checkout", `test-lnk_pkg_git_state.R` "link is not loaded from a git checkout here") | 2 |
| **subtotal (the sentence's 380)** | **380** |
| database (219 no connection, 3 no local fwapg, 1 `LNK_FWAPG_CURRENT`) | 223 |
| On CI | 7 |
| tippecanoe | 7 |
| locale (cs_CZ collation) | 1 |
| **total** | **618** |

The rewritten sentence at `planning/backlog.md:203-206` now covers all 380 (every cause is in `data-raw/`, `scripts/`, `R/`, `research/`, source `inst/`, or the git checkout). Holds.

## Findings

- **[severity: bug, minor]** `planning/backlog.md:1319` (batch 61, "Why here") — "On `main`'s run of 2026-12-18, 380 of the 618 skips were for a missing source file." Two of those 380 are not for a missing source file but for the absence of a git checkout: `test-lnk_stamp.R:189` (`skip_if_not(file.exists(file.path(root, ".git")), "not a git checkout")`) and `test-lnk_pkg_git_state.R:175` ("link is not loaded from a git checkout here"). The count by the sentence's own category is 378. Round 3's fix made the `**Verified:**` sentence name "a source file … or the git checkout" for the same 380, so the file now gives two causes for one number in two places, and the batch's copy is the narrower, wrong one. The same sentence is in #645's body (filed from this batch), and in `task_plan.md:127` and `findings.md:142` (accepted as the plan's record). It matters because batch 61's Done-when ("no skip for a file this repository holds") and its "whether any of the 380 fails or still skips" are read against this population; the git-checkout pair behaves differently on a runner (the checkout has `.git`) from the 378 file skips. Fix: "380 of the 618 skips were for a missing source file or the git checkout" (or "378 … for a missing source file, 2 for the git checkout"), in the file and in #645's body.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

## The mechanism, and where else it reaches

Round 3's defect: an enumerated cause list in a claim written from memory of the mechanism ("source files aren't in the built package") rather than from the population it summarises (the run's skip report). This round's finding is the same mechanism surviving one place over: the fix was applied to the sentence the reviewer named and not to the sibling restatement of the same number. Every sentence the diff adds that enumerates members of a set, each checked against its population:

| line(s) | enumeration | population checked | verdict |
|---|---|---|---|
| 200 | 32 open issues | open issues now (31) − filed after the read (#641, #644, #645) + closed since (#623, #626, #627, #637) = 32 | holds |
| 200-201 | the two unplaced (#635, #636) | `backlog_moves.sh unplaced` on 3c1f97f5's file with those 32: #635, #636, #640 (the pass's own) | holds |
| 201 | #616 is the one #636 names; "none carried any" comments | #636 body "Relates to #616"; comments 0 on #635, #636, #616 | holds |
| 202-203 | CI runs R CMD check alone | workflows at 3c1f97f5: R-CMD-check (shared), pkgdown, sync-bcfishpass-csvs, update-citation-cff; only the first runs tests | holds |
| 203-206 | 380 causes: data-raw/, scripts/, R/, research/, inst/ source, git checkout | skip report (table above) | holds |
| 206-207 | rest: database 223, CI 7, tippecanoe 7, locale 1 | skip report | holds (238 = 618 − 380) |
| 207-208 | `.frs_connected_waterbody()` same at v0.58.0, v0.60.1, v0.61.2; v0.61.2 latest | function body md5 identical at the three tags (`b80d5364…`); releases/latest = v0.61.2 | holds |
| 209 | BABL `default` 5.7 to 5.9 min on v0.60.1 | `known_habitat_573/run_serial.log`: 5.8, 5.9, 5.8, 5.7 (all fresh 0.60.1 per `stamps.csv`) | holds |
| 210-211 | kokanee 1,176 vs sockeye 1,276 rearing segments (zz608_main) | not checkable from here | accepted |
| 212-214 | KO blank / SK `no` in `default`; arm = clustering + lake distance | `default/dimensions.csv` at 3c1f97f5 (KO '', SK 'no'); `R/lnk_rules_build.R:681-685` writes `lake_adjacent` only for a non-blank cell; fresh v0.60.1 `la <- if (is.null(...)) TRUE` | holds |
| 214-215 | SK takes the arm under bcfishpass; BABL 70 to 73 min | `bcfishpass/dimensions.csv` SK 'yes'; logs 73.2, 70.2, 71.1 | holds |
| 215-216 | SHUL INSERT ≥ 41 of 43.7 min | `before_bcfishpass_SHUL.log`: query_start 16:29:23Z, last sample 17:10:31Z (41.1 min), done 43.7 | holds |
| 216-220 | peer searches and what each found | re-run 2026-12-19: fresh `kokanee` none; fresh `connected` #352, #355 (move 10, Touches `R/frs_habitat.R`), #362, #275; knowledge `kokanee` none; flows `tests` #3, #4 | holds |
| 220-222 | outside waits: crate (move 15), fwapg (#366), fresh (#203) | every open move's and single's peer wait in the file (move 15 crate#66, #366 fwapg#36, #203 fresh; #270 is an FWA reload, not a peer issue) | holds |
| 222-224 | research check: 2 flagged | `research_check.sh` on `research/` at 3c1f97f5: `provincial_parity_2026_05_11.md` (sections), `upstream_input_provenance.md` (age) | holds |
| 225-226 | #626 and #637 closed at the go; #641 after the report | #626/#637 closed 2026-12-18T18:38Z by PR #642; #623/#627 closed 2026-12-19T08:30Z, after #644/#645 were filed (08:25Z), so not yet at the go; #641 created 16:46Z | holds |
| 266 (move 17) | waits-on list gains 45 | parser `list` | holds |
| 290-291 | moves 45 (2 issues), 46 (1 issue), lanes Q, R | members #636+#616; #635; `lanes` with BACKLOG_ROOT: only CLASH 17/45 (ordered) and 44/45 (unordered, recorded in task_plan) | holds |
| 296 | #616 placed in batch 60 | batch 60 Members | holds |
| 367 | Order row 60: 2 issues; row 61: 1 | Members lines | holds |
| 726 | "stopped 13 groups" | #636, #616 bodies list 13 | holds |
| 1283 | Touches (60): DESCRIPTION, preflight, dictionary, configs README, pretest_inputs, RUNBOOK, CLAUDE.md, log dir | files changed by the last fresh-pin PRs (#576, #599, #541) less NEWS.md, which 52 of 53 Touches lines omit by convention | holds |
| 1285-1287 | 13 groups, each in `frs_qual_spawn_ko`; KOTL one of them | #636 list (BABL … UNRS, KOTL included) | holds |
| 1289-1290 | three parts of the statement | fresh v0.61.2 Phase 2: `spawn_upstream` EXISTS, `ST_ClusterDBSCAN`, `ST_DWithin` to `.frs_waterbody_tables("L")` | holds (the polygon set is lakes and reservoirs at the rule's floor; "lake polygon" is the rule's own word) |
| 1293-1295 | SHUL 44 to 46; BABL 5.7 to 6.9 before kokanee | 43.7 / 45.6; 5.7–5.9 at 0.60.1 and 6.9 at 0.58.0 | holds |
| 1298-1299 | dictionary refs move; no test reads them | 11 `R/frs_habitat.R` refs; the only ref test reads five other stems and `R/` prefixes | holds |
| 1305-1306 | BABL 5.7 to 6.9, KOTL 4.8 | logs above; `kokanee_return_516/build.log` 4.8 | holds |
| 1306-1308 | the other 11; KOTL 24.7 | 13 − BABL − KOTL; build.log 24.7 | holds |
| 1317-1318 | #635: a test reading `R/`, `data-raw/` or git history skips | a summary of #635's own text; says these skip, not that only these do | holds |
| **1319** | **380 … for a missing source file** | **skip report: 378 source file + 2 git checkout** | **finding above** |
| 1321-1322 | append-only test reads `origin/main` | `test-lnk_vocabulary.R:161` | holds |
| 1327 | `dictionary_presence_groups.csv` line refs are tested | `test-dictionaries.R:281` stems include `presence_groups` | holds |
| 1343-1344 | #637, #626 closed 2026-12-18 by PR #642 (0.112.3) | PR merged 18:38Z; tag v0.112.3 contains it | holds |

Parser on a scratch copy: `list`, `next` (`/planning-init #638`), `free` (#638, #644, #645), `unplaced` over the 31 open issues (#641, #640 only), `lanes` with `BACKLOG_ROOT` set to the worktree (no UNKNOWN). Nothing private in the added lines.
