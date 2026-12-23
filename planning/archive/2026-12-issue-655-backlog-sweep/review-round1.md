## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, and "Documentation Staleness"; 24 headings not read in full.
- code-check-shell.md: "git pathspec excludes: use the long form", "A variable in a sed replacement is parsed, so its `\` and `&` are not literal"; 75 not read in full.
- code-check-r.md: "Inserting a helper between a roxygen block and its function rebinds `@export`", "`expect_gt()` and friends take no `info` argument"; 134 not read in full.
- code-check-spatial.md: none; the diff is prose and names no spatial tool; 101 not read.
- Changed files: the four planning files in full (all new, so the diff holds them); `planning/backlog.md` as every added line, the Moves table, the Order rows, batches 25, 26, 58 to 60, the Singles, and the last two earlier Verified paragraphs, not every older section.
- Index: every one of its lines was matched, by script, to the copy of the index already loaded in this session.

index, diff and changed files read from file, to the extent the two lines above state

## Clean

No issues found.

What was checked, against `origin/main` (c5acfc0f) and the live issues on 2026-12-22:

- **Touches lines.** Batch 63: 18 named files exist, 5 marked "a new" do not. Batch 64: all 14 exist. The seven man pages of batch 63 are the whole `export` family. A search for the three internals' names across the package, tests, scripts, research and runbook finds no live file batch 64 leaves out (older NEWS and status text aside). Both lines are identical in #656 and #657.
- **Batch 64's claims.** `R/` holds three `getFromNamespace()` calls on fresh, in the three files named. `names(list())` is `NULL` and `stopifnot(is.character(NULL))` stops. Every line `dictionary_species_modelled.csv` cites in `R/lnk_config.R` (551, 568, 575, 580) is below the call at 428, and `test-dictionaries.R` checks both the cited lines and the rendered `README.md`. fresh's open pull request exports all three with the internals' arguments in order; the latest release and link's pin are v0.61.3.
- **Batch 63's claims.** `mapping_code_barrier` entered the export in 0.114.0. The evidence README names the three schemas and the published prefix. On this host the three schemas exist, and the trial root's manifest lists the three configs, each with a barrier rules file in its config copy. `lnk_rollup_wsg()` has the three metrics named.
- **States and counts.** The 24 frozen issues are the 24 open before the pass filed its three. #630, #638, #480 and #531 are closed. The outside waits (crate#66, fwapg#36, fresh#322) are open. Every move in move 17's `waits on` is ticked. The tolerance issue #658 cites closed 2026-12-03 as not planned; `default` holds 2 observations for grayling and kokanee; the research check flags the two files named, at 1,445 words for the first.
- **Parsing.** `list` reads 48 as open and 49 as waiting, `next` gives #656, `lanes` prints one clash (48 and 49, `RUNBOOK.md`), both moves tick on a copy with their batch lines, and the new Order rows have the header's columns. Only #655 and #658 read as unplaced, as the pass says.
- **Private text.** Searched the added lines for home paths, host names, addresses and private repository names. The one hit is a private repository name at `planning/active/progress.md` in the generated Resume block, accepted by the review's conventions.
