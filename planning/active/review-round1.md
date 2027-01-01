## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: 21 of 144 headings read, 123 not. Read: Tests that silently do not run; testthat counts an uncaught error under `error`; A `skip_if_not()` skips only its own `test_that()` block; A database driver's value is not a base R type; A value compared as `::text` in SQL; `$` on a list partial-matches; `paste()` with a zero-length argument; `sort()` and `order()` collate by `LC_COLLATE`; `system2(stdout = TRUE)` warns on a non-zero exit; `expect_message(expr, regexp)` checks only the FIRST condition; Postgres row order is never fixed; An `information_schema` lookup by the literal table name; Verify a float-formatting fix in its consumer; `data.frame()` recycles a scalar; `[[` on a named ATOMIC vector; `normalizePath()` renames through a symlink; Under `R CMD check`, tests run from a temp dir; `expect_false(identical(x, y))` cannot fail; `sprintf("%g", x)` writes `Inf` and `NA`; Inserting a helper between a roxygen block and its function; A testthat helper file cannot call a function defined in `setup.R`.
- `code-check-shell.md`: 14 of 81 headings read, 67 not. Read: Two bash 3.2 traps under `set -u`; Reading a file line-by-line; Quoting; Put cleanup on the EXIT trap, not RETURN; A second `trap … EXIT` replaces the first; awk reads escapes in a `-v` value; macOS `/usr/bin/awk` aborts when a regex meets a byte slice; An apostrophe in a comment inside a single-quoted program; `exit` inside a loop condition; A failed `cd`; awk `==` compares version strings as numbers; BSD vs GNU sed/grep portability; `timeout` is GNU coreutils; `a && b || c`.
- `code-check-spatial.md`: 2 of 103 headings read (An ogr2ogr load's column order; A relation between FWA watershed codes is not a place), 101 not: the diff writes no raster or geometry code.
- `code-check.md`: the prose of all 14 H3 under Mechanisms, tables skipped. Of the other 25, Documentation Staleness, Secrets in Committed Files, Process Visibility and "An assertion that matches an interpolated value…" were read in part, 21 not.

index, diff and changed files read from file

## Findings

- **[severity: bug]** `R/lnk_export_groups.R:112` (`.lnk_export_group_rows()`, called for the third table at `:128`) — the export now stops on a persist schema whose evidence table was made between link 0.84.0 and 0.93.0. That table has no `lift_rule` column (`R/lnk_persist_init.R`, "leaves a table built before 0.93.0 as it is"). The export selects every name in `cols_barrier_override_evidence`, `lift_rule` included, so Postgres answers that the column does not exist and the whole export ends, for every config. Only `lnk_persist_init()` adds the column, and nothing in `R/lnk_scenario_export.R` calls it. Such a schema exported before this branch. The code handles "no table" and "no rows", not "older table"; `study_area_verify.sql` (`v_rulecol`) and `schema_consolidate.R` (`consolidate_evidence_unmigrated()`) both allow for it. Found by reading; no database was used. Either name the remedy in an error, or select `CASE WHEN evidence = 'habitat' THEN 'habitat' ELSE 'own' END` as the migration does.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** `R/lnk_export_groups.R:155`, and the message at `R/lnk_scenario_export.R:1175` — a group with overrides and no evidence rows at all is taken for a build from before 0.84.0, whatever link built it. A later build whose evidence rows were lost whole (deleted, or not copied) is therefore exported without the part, and the message states a cause nobody checked: "whose builds (before link 0.84.0) did not record them". Partial loss stops the export and total loss passes. `NEWS.md:3` and `RUNBOOK.md:1729` say an export whose records and overrides disagree stops. The run's `link_version` is in the log row the export already holds, and `study_area_verify.sql` decides the same question by it. The reverse is also untrue as written: a group built before 0.84.0 that lifted nothing, in a schema that has the table, gets an empty part and is not named, where `NEWS.md:3` and `RUNBOOK.md:1728-1729` say such a group "has no such part" and is named.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `data-raw/study_area_hosts.sh:489-496` — `.hosts_token_scan` can answer NONE for a file that does assign `do_token`, and the check then probes the earlier file's token. Its comment (`:462`) says anything that may assign it is "a doubt, never 'not there'". The bracket count goes wrong when a string holds a nested template string: with `x = "${"{"}"` on line 1 and `do_token = "made_new"` on line 2 of `x.auto.tfvars`, the function returned 0 with `made_base` from `terraform.tfvars`, under both the first awk on PATH and a PATH of system folders only; OpenTofu, run offline on the same files, read `made_new`. The input is unusual. The same missing end test lets an unclosed `x = [` above the assignment pass with the earlier token, where OpenTofu stops on the file, so the comment at `:507` ("as does a file tofu itself stops on") is wider than the code. One test in `END` covers both: where the file names `do_token` and the depth is not 0, print DOUBT.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: bug]** `research/known_suspected_km.md:159-177` — the list headed "What changed the access or the records after the last table, by release" leaves out changes that touch these five groups:
  - Link 0.75.0 (#402, `acc-v4`) added CM in BULK and SK in LKEL (`git show v0.75.0:inst/extdata/configs/default/overrides/wsg_species_presence.csv`). The baseline has neither pair (`known_suspected_403/rollup.csv`), yet line 173 gives kokanee alone as the rows the baseline lacks.
  - Link 0.76.0 (#432, `acc-v5`) paused kokanee and rainbow trout. RB came back at 0.91.0, KO at 0.109.0.
  - Link 0.93.0 (#386, `acc-v8`) made barrier controls apply by position.
  - Under 0.84.0, DV records stopped lifting BT barriers where DV is not pooled into BT. LKEL is one of those groups (the `Skeena above Hazelton` row of `species_pooling.csv`), so BT's accessible km there can fall; the text gives only the changes that add lifts.

  The closing claim that the 2026-11-03 build (0.78.2) has "none of the changes listed here" holds only because of the gaps: that build has the two added species and models neither RB nor KO, which five RB rows and one KO row of the baseline rest on. A reader would compare the two as like with like.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** `research/observation_breaks.md:238` — "its breaks and its code 2 still count pre-1990 salmon records and give each alias a top of its own" is not true of each alias. `NEWS.md`, 0.84.0: before it "the cutthroat aliases cut streams but never made CT read 2 …, and the steelhead and char aliases counted nowhere". So at 0.78.2 `SST`, `WST`, `ADV` and `ABT` had no top, and no alias made code 2. Say the cutthroat aliases, and the breaks only.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** `research/observation_breaks.md:151` — the split in `lnk_rollup_wsg()` is dated "#403, link 0.71.0". It shipped in 0.71.1: `accessible_observed_km` does not occur in `R/lnk_rollup_wsg.R` at tag `v0.71.0`, commit `735349e0` is in `v0.71.1` and not in `v0.71.0`, and `NEWS.md` lists it under 0.71.1. The number was read from `DESCRIPTION` at the development commit, which still names the release before. (The build tables, which give the version at a commit, are right.)
  - **Rule:** code-check.md "A proxy is not the property"

## Checked and found sound

- **Token handling:** the value reaches `curl` on standard input from a builtin, is in no message, and both variables are unset after. 21 made-up variable files were run through the function under two PATHs; only the forms in the third finding were misread.
- **Parity test:** five of its tests, the new ones included, pass here (56 expectations), and no process was left.
- **Other tests run, with every Postgres connection refused:** the token tests whose names matched (4), the overlay and bundle tests (3), the lister (1), the evidence comparison and Parquet forms (2), the roll-up publish test (1). No failures. Database-backed tests skipped.
- **By-path reads in `R/`:** the four refused keys are all of them, and only `wsg_species_presence` has an overlay in a shipped bundle.
- **Numbers walked to their source:** the nine commits' versions, the 0.84.0 measurements, the segment counts for BULK, PARS and SQAM, the run id, the kokanee groups, and the 13 and 7 view rows.
- **Not checked:** that KTSU and OKAN have been measured again since 2026-10-23 (`RUNBOOK.md` §8d).
- **Private text in the added lines:** a search for home paths, `ssh` command lines, address-like numbers and cloud token prefixes found none. Host names and private repository names were not searched for.
