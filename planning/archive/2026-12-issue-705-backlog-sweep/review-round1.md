## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under "Mechanisms" (table rows and evidence blocks skipped), plus "Documentation Staleness", "Credentials", "Secrets in Committed Files", "An assertion that matches an interpolated value cannot see the claim around it", "A link to a repo-hosted artifact must be *tracked*, not merely present", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it"; the other 19 of 39 not read.
- code-check-r.md: "Regenerated binaries churn git even when nothing changed"; the other 141 not read.
- code-check-shell.md: "`gh` CLI" (its first part), "A list read page by page repeats an item when the list grows between pages"; the other 77 not read.
- code-check-spatial.md: none of 103 read (the diff uses no spatial tool).
- index, diff and changed files read from file.

## Findings

- **[severity: bug]** planning/backlog.md:1743 (batch 72; the same omission in its `## Order` row, in move 53's `waits on` cell `—`, and in #712) — batch 72 has PARS measured "with `default` and `default_tuned` classified on one segmentation", and nowhere mentions wet's flow. `default_tuned` reads wet (`inst/extdata/configs/default_tuned/config.yaml:65`, `discharge_source: wet`). Batch 25 (planning/backlog.md, its "#687 (reload wet's published flow)" paragraph) and #687's own first box say the flow table is reloaded "before any build of a bundle that reads wet that starts sooner" than move 17. Move 53 is exactly that build: move 17 waits on it. So the two batches give different orders, and a session that opens #712 is not told. Read as written, it builds `default_tuned` on the old load, against #687. If it reloads instead, the PARS `default_tuned` km move for the flow as well as the gradient, the old table has to be renamed aside first (owner, 2026-12-28), and the review grades cannot be made again on that database until the knowledge repository's next promotion. The database this was checked on still holds the 2026-10-24 load. Batch 72 needs to say which it is: the reload first, or this build named as an exception on the old load (or `default_tuned` left as cached, if it can be).
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: bug]** planning/backlog.md:1731 and 1743 — the batch says `data-raw/wsg_vignette_data.R` is run after the build, but Touches lists only two of the six files a run rewrites. The script has no option for the tuned part alone: it also writes `inst/vignette-data/pars.gpkg`, `pars_parity.rds`, `pars_accessible.rds` and `pars_overlap.rds`, from whatever `fresh`, `fresh_default` and the bcfishpass snapshot hold that day (its `saveRDS()` calls and its closing write of `gpkg`). The commit that last ran it (3567eba4b) changed all six. A session following the batch either commits four files the batch does not name, which move the parity and grayling numbers for reasons that are not #697, or finds them dirty and unexplained. The same script reads two fixed scratch schemas (line 148, `score480_default` and `score480_default_tuned`), which still exist on the database checked. Run without re-pointing that line, it caches the old km again with no error, and the vignette's own `stopifnot()`s on the km still pass. The batch says neither.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/backlog.md:1744 — the batch names "`README.md`'s PARS km" as what that file holds at the old value. `README.md:40` also prints `default`'s bull trout row, `rear_gradient_max` 0.1049, as example output. No test or vignette check reads it, so a session working from the prose leaves the README showing a value `default` no longer has. Batch 43, the precedent this batch follows, said this of grayling's row ("`README.md` prints GR's values in force").
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** planning/backlog.md:1747 (and #712) — the owner's question says "Published studies support 15 %" with no qualifier. #697's body gives published evidence on both sides: two papers read Idaho's bull trout as rare or absent above 10 %, one fitted juvenile occupancy nears zero at 10 %, and the 15 % source "does not test where young bull trout stop". It also says that for bull trout alone link's held-out test does not settle whether to go past 10.49 %, because the two Babine groups' records are nearly all Dolly Varden; the gate's "supports about 13.5 %" drops that. This is the only decision in the move, and it is put to the owner with the literature against it left out.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Claims table

| claim | source | verdict |
|---|---|---|
| `planning/backlog.md` is the edit script's output on origin's file, with the two umbrella numbers put in | `backlog_edits.py` run on a copy of origin/main's file (14 edits), then compared byte for byte | held |
| `default`'s bull trout `rear_gradient_max` is 0.1049; both tuned files read the same | the `BT` row of each file | held |
| the edit leaves both tuned files as they are | the fill was not re-run; its test passes on the edited copy | not re-checked in full |
| five tests fail, all in `test-lnk_config.R` | that file and three of the other five run on an edited copy: 5 of 54, then 0, 0, 0 | held for the four files run |
| the PARS vignette stops at the new value | the `tuned-load` chunk's comparison run on the copy: `rear_gradient_max` joins the four expected cells | held |
| the vignette's "Four bull-trout cells" sentence | vignettes/pars-habitat-connectivity.Rmd:570 | held |
| five bundles read `default`'s file; `config_hash` moves for nine | the `extends:` lines and each bundle's `files:` | held |
| the register has bull trout's three rearing rows, 0.15 among them, and no spawning row; merge commit d32fe530, 2026-12-28 | the register on that repository's main; the commit | held |
| 0.15 exactly, not 0.1549; other values stay | #697 | held |
| link's test: about 13.5 %, 8 found against 25 expected | `research/habitat_scoring.md`, verdict table | held |
| "Published studies support 15 %" | #697 | false as an unqualified statement (finding 4) |
| batch 72's Touches covers its prose | `data-raw/wsg_vignette_data.R` | false (finding 2) |
| move 53 waits on nothing and can start | batch 25, #687, `default_tuned/config.yaml:65` | contradicted (finding 1) |
| `RUNBOOK.md` compares the two size models in PARS | RUNBOOK.md, the `mad` reads 12–14 % above `cw` passage | held |
| batch 43 measured with a before-and-after build; grayling's and chinook's basis is in `research/habitat_baselines.md` | batch 43; that file | held |
| words: 2,987, 2,991 and 2,955 of 3,000; two files flagged | the research check, re-run | held |
| `CLAUDE.md`: 337,747 bytes, 2,251 lines, 118 Status sections of 292,122 bytes, 68 "Owed"; 335,165 / 2,234 / 117 / 289,585 at 53a97613 | recounted at both commits | held |
| `RUNBOOK.md`, two `data-raw/` scripts and four `research/` files point into `CLAUDE.md`; one names a heading that is gone | `git grep` outside planning, NEWS and run logs; the heading reads "reference", the citation "tunnel" | held |
| batch 73's three stale statements; 156.2 and 126.8 min | `research/recompute_cost.md`; `research/study_area_run.md`:93 and 101; `R/lnk_pipeline_access.R`:335 | held |
| an export carries recompute rows and a publish never deletes `provenance/` | `R/lnk_scenario_export.R` now and at v0.82.0; `data-raw/habitat_publish.R` header | held in the code; no published file opened |
| #689's and #695's asks; "the four items" | the live bodies | held |
| batch 25: five schemas read the load of 2026-10-24; the rename and its name; no grades after the reload | each schema's `log` (wet) and the table comment; #687 | held |
| batch 25's sentence on move 53 | #697; the knowledge repository's retune issue | held |
| move 25 and batch 34: builds, grades, layer and tiles landed; map open | #332, #694, #700 closed completed; #678 | held (the map's issue not re-read) |
| the closed lines and the publish track: PRs #693, #698, #699, #701 | the four pull requests, the four issues, NEWS | held |
| the bodies of #712, #713, #502, #537 match batches 72 to 74, 25 and 34 | read against the file | held |
| #510, #490 as batch 25 states them | the live bodies | held |
| crate's contract and fwapg's walk still open; seven more sources open | the three issues | held |
| fresh v0.68.0 latest, link pins v0.62.0 | the release; DESCRIPTION | held |
| 23 issues frozen, all placed; #707 and #711 filed after | the open list; the frozen set counted | held |
| no pull request open at the second read; four releases since the park | the pulls list; NEWS | held |
| four clashes: 54 with 17, 25 and 53; 25 with 53 | the backlog script's `lanes`, re-run | held |
| `next` names #712 | the backlog script's `next` on a copy | held |

Private text: the added lines were searched for host names and addresses, home-directory paths, connection details, credentials, client names and private repository references. None found.
