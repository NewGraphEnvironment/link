## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: the prose of the 14 H3s under Mechanisms, tables skipped, long lines read to their first 900 characters; also "Documentation Staleness", "Percent-encode a URL at construction, not at consumption" and "\"Public bucket\" ≠ listable: GetObject vs ListBucket". 22 of 39 headings not read.
- `code-check-r.md`: "Two repos pinning the same remote at different tags is an unsolvable install", "A `skip_if_not()` skips only its own `test_that()` block". 140 of 142 not read.
- `code-check-shell.md`: "A failed `git fetch` leaves the comparison you make next reading stale refs". 78 of 79 not read.
- `code-check-spatial.md`: "FWA `upstream_route_measure` misses the next segment's start". 102 of 103 not read.

index, diff and changed files read from file: the index in part by its opening and by each file's headings; the diff in full, some of it as `git diff`; `planning/backlog.md` through the diff, its usage paragraph, its open rows and batches 73 and 74, and the rest of it not re-read.

## Claims

Read against `origin/main` 4ad4bb03 (still main's head on GitHub), the live issues, public HEAD requests and read-only queries, 2026-12-30.

| claim | read against | verdict |
|---|---|---|
| **Changed since round 1** | | |
| (3) two proof scripts compare `log_input.artifact_url` between two builds | `rearing_limits_690/proof.R` lines 124 to 129, `elk_review_700/proof.R` lines 161 to 166: `EXCEPT ALL` both ways over the column | held. `grad_parent_463/after.sh` also reads the column, but joins one build to the host's current ledger, which never holds the flow table |
| (3) the flow table's row is among them, and a mixed pair fails on the address | `.lnk_input_primitives_run()` adds it for a bundle that reads wet; both scripts compare such bundles; neither requires the two builds to share one link commit throughout | held |
| (3) `RUNBOOK.md` §6b names the first script | lines 1365 and 1366, between the §6b and §6c headings | held |
| (3) the package compares the address nowhere | `git grep` in `R/`: written in `R/lnk_log.R`, read in `R/lnk_export_inputs.R` alone; the ledger join in `.lnk_log_inputs()` has no flow-table row to lose | held |
| (3) `.lnk_export_inputs()` reads it only for four tables | `.lnk_export_input_tables()` and the query's filter | held |
| (4) a change to `R/lnk_log.R` voids the gate's record; the bucket files are `none`; the sync scripts are not watched | `pretest_inputs.csv` lines 11, 74, 75; `PRETEST_LINK_PATHS` | held |
| (4) the held-back line is an issue of its own naming move 55 | the file's usage paragraph; #722's head | held, the same rule |
| (4), "Closes when", the Order row and batch 25's sentence agree | each other | held |
| #720's boxes read consistently with "Closes when" | #720 | held: box 1's `R/lnk_log.R` line is the part the filed issue meets; box 2 is met by the `RUNBOOK.md` sentence |
| Touches holds `RUNBOOK.md`, and `lanes` still names the same three clashes | the clash check, run on the file | held: 25, 53 and 54 |
| `findings.md`'s row on the column | the same greps | held |
| **The rest of the diff** | | |
| the old address stands in five places, plus two generated help pages | `git grep` over code, tests, workflows and pages | held |
| same ETag and version at both addresses; only the manifest carries `Cache-Control`; reads miss the cache | HEAD of the three files at both | held; bodies not compared here |
| the second sync job fetches again through `PREFIX` | `sync_bcfishpass_csvs_verify.py` | held |
| `snapshot_bcfp.sh` reads `log.json` through the default, to skip and to stamp | lines 218 and 442 | held |
| the flow table's comment names a manifest address and is compared | `.lnk_discharge_wet_load_id()` strips only the subset suffix; read by the driver, worker prep and the loader | held |
| `test-lnk_preflight_discharge.R` matches the path alone; every call in `test-lnk_bucket.R` passes its own prefix | both files | held |
| #707: four lines in three tests; `burn_times` in the first, a kept-hosts row in the other two, header first | lines 146, 147, 242, 291; the stubs; `hosts_kept_report()` | held |
| waiting on those signals cannot deadlock the three tests | the early host is handled while the waiting legs run; in the third, `b` is refused while `a` waits its turn | held |
| the 60 s limit, `LNK_TEST_LEGS_LIB`, two of seven runs in October | the test file; `CLAUDE.md` line 995 | held |
| #715's test runs on this pass's database; the fallback is 168 m off at measure 1500 | 0 rows at 1153.64; the fallback's SQL alone gave 168.56 m | held |
| the SQL calls the function unqualified, so a schema first on the search path answers | `.lnk_sql_locate()` | held by reading; not run, since it writes |
| `RUNBOOK.md`'s two adjacent paragraphs on `habitat/` | lines 2152 to 2161 | held |
| `CLAUDE.md` mentions `Remotes:` only in dated sections and generated text; "Working Conventions" exists above the marker | every match | held |
| both tuned configs are in the export prefix | not listed here (private) | not checked |
| fresh's half of #719 is an open pull request; the address change is open in wet and knowledge | the open lists | held |
| fresh's latest release and link's pin | v0.68.0; `DESCRIPTION` v0.62.0 | held |
| moves 53 and 54 and #717 hold plans only | the three branches against main | held |
| the outside waits still open | not read | not checked |
| the operator's word is in #502's Decisions | #502 | held |
| batch 25's two new orders | #717's options, #720, batch 75 | held |
| #711's closed line | #711 and PR #716, both closed 2026-12-30 | held |
| **Bodies, plan files, script** | | |
| #722 and #502 carry the file's text | every line of batches 75 to 77 and 25 found in the body | held |
| #723's three stale statements | `research/observation_breaks.md` "Owed"; the four issues are closed | held |
| `findings.md`, `progress.md` | the sources above | held |
| `task_plan.md` | the sources above | **false** in one bullet (finding 1) |
| `backlog_edits.py` over main's file, #90001 read as #722, equals `planning/backlog.md` | run on a copy; `cmp` | held: 9 edits, byte for byte |
| a second run, and a run over the finished file, are refused with exit 1; move 17 ticked skips and prints its three edits | run on copies | held |

Private text: addresses, home paths, credential words, machine names and private repository names were searched in the diff's added lines; none found.

## Findings

- **[severity: fragile]** planning/active/task_plan.md:37 — the last sentence of the #720 bullet still says of the logged address that "nothing compares the column it is written to between runs". That is the claim round 1 found false; it was corrected in batch 75, in `findings.md`, in #722 and in the script, and this copy was missed (hits a round 1 fix). Two proof scripts compare the column between two builds, so the plan now contradicts the batch it describes, and it is archived as this pass's record. Say instead that two dated proof scripts compare it, the package does not, and `RUNBOOK.md` gains a sentence.
  - **Rule:** code-check.md "Documentation Staleness"
