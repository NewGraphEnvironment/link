# Review round 1 (#690, diff at 6c3ec95a)

## Tokens the scripts judge by

| token | computed from | what the guarded code reads | not covered |
|---|---|---|---|
| `pass` in `export_verdict.txt` (`publish.sh:43`) | one export root, the database at the moment of the check, the seeded manifest and dependency map, the config's four output tokens | `publish` uploads `LNK690_ROOT` | which run or `config_hash` was exported; `proof.R`'s verdict; which root or manifest was judged; a rebuild after the check. See the finding |
| live manifest md5 = `seeded.json` md5 (`publish.sh:30`, `:44`) | the manifest's bytes | the live export that is replaced | the objects themselves; the manifest names each one's md5, and `readback` lists the store |
| `config_hash` (`proof.R:125-126`) | the bundle's files | the rows of the logged habitat thresholds | code and data; the other logged parameters are not compared. Checked by hand: between the old builds' commit and HEAD only `default_tuned`'s own files moved on the modelling path |
| `link_sha` (`proof.R:108-112`) | the build worktree's HEAD | that the four new builds share one commit | whether code moved between the old commit and the new. No modelling change today; one brought in by a merge would show only in the outcomes |
| `fresh_sha` and the four output tokens (`proof.R:110-111`) | the installed fresh; the bundle's cut, access, gradient and flow specs | that old and new are comparable | they are equal in both builds by design, so they never tell the new build from the old |
| input identity, `log_input` (`proof.R:113-118`) | version id, ETag, content md5, load time and table comment per input | that both builds read the same data | FWA is a probe of the published object, not of the loaded table; one FWA table has no identity; the discharge table is known by its comment only. 0 of 52 rows differ from what is loaded today |
| newest `run_uid` (`run.sh:106`, `:113`) | the schema's newest `log` row | which run `study_area_verify.sql` judges | that the run is this issue's: run before `parent`, `verify` passes on the old build. `proof.R:108-109` refuses an old run |
| `keep`'s count match (`run.sh:88-91`) | segment id, line and start measure | the discharge `proof.R` and `check_export.R` read | the discharge value itself. Both builds take it from the same table |
| `PASS` from `study_area_verify.sql` (`run.sh:108-109`) | the run's rows and the script's exit status | the three builds | nothing found: the script raises, and its status is read as well |
| run ids in `streams_parent` | both networks' newest builds | the parent slopes | a later rebuild; covered by `--verify` and by `proof.R:171-180` |

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 headings under Mechanisms, and "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if it previews", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it", "Process Visibility", "Secrets in Committed Files", "Credentials"; 16 of 39 not read.
- `code-check-r.md`: 27 of 139 read, 112 not. Read: `on.exit()` at top level; `data-raw/` loads the source tree; `$` partial-matches; database driver's value; compared as `::text`; `paste()` zero-length; `identical()` on two reader results; tests under `R CMD check`; `sort()` and `LC_COLLATE`; `match()` and NA; `expect_false(identical())`; `tolerance` is relative; Postgres row order; a CTE used once; `sprintf("%g")`; `information_schema` lookup; Rscript reads as it runs; `system2(stdout = TRUE)`; `read.delim()` quotes; `load_all()` and the `Imports:` floor; `ifelse()` all-NA; read-back shape; `nzchar(NA)`; `tryCatch(warning = )`; `[[` on an atomic vector; `data.frame()` recycling; `c(name = x)`.
- `code-check-shell.md`: 26 of 78 read, 52 not. Read: last line without a newline; bash 3.2 traps; quoting; heredoc delimiter; paths; GNU `stat` and `date`; pathspec excludes; `pgrep -f` waiter; `aws s3 cp` missing key; multipart ETag; shadowed command; psql `:'var'` and `\quit`; second EXIT trap; `local` in one statement; `exit` in a loop condition; `grep -c`; failed `cd`; the two apostrophe rules; cleanup on EXIT; `for x in $(cmd ...)`; `aws s3` progress lines; `a && b || c`; `pipefail` and SIGPIPE; `wait` with no argument; `if ! cmd`.
- `code-check-spatial.md`: 6 of 103 read, 97 not. Read: canonicalize geometry; `upstream_route_measure`; main flow edge types; `GNIS_NAME`; relation between watershed codes; ogr2ogr column order.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** `data-raw/logs/rearing_limits_690/publish.sh:43`, with `check_export.R:67-69`, `:79-84` and `:154` — the publish gate cannot tell the new build from the one it replaces, and does not ask whether `proof.R` passed. `check_export.R` compares the export with whatever `fresh_default_tuned_parent` holds at that moment, takes the expected species from every finished `log` row of the four groups, and identifies the config by its tokens, which are the same for both builds. `publish.sh` then needs only the word `pass`. So once `keep` has run, `build` started before `parent` has finished all four groups, or after a `proof.R` that failed, writes `pass`, and `publish` replaces the live export with the old build, a mix of old and new groups, or a build the proof refused. The exporter's own regression check does not stop it: it refuses an older build, not the same one, and an unproven new one is newer. Only the order the operator types the steps in prevents this. Read from the code, not run. The export manifest already lists each group's run id and `run_uid`, and `proof.R` writes `new_run` and `verdict` to `verdict.csv`, so requiring a passing `verdict.csv` for this bundle whose `new_run` is the `run_uid` of all four groups in the manifest closes it.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

## Script against plan

One difference, which lets no wrong result pass: the plan says a lost segment stops the proof "printing the segments and their cluster". `proof.R:266-267` and `:287-288` stop on it and write the segments to `losses.csv`, with no cluster. If a loss appears, the cluster has to be looked up by hand before it can be explained. The other proof conditions, the three altered copies, and the run and publish steps match the plan.

## What was run

- `proof.R` in a scratch copy, for both bundles, with the 540 builds standing in for the new ones and a stand-in discharge and limits. No SQL error, about 1 to 1.5 minutes each. The "one new run" check fails, as it should on old builds, and so does the "gained" check when there is no gain; every other check passes with 0 differences, so none stops falsely on identical data.
- With gains planted on two named rivers, the "gained" check passes, and `--alter=far_gain` fails it alone. `loss` and `pine` were read, not run.
- The fill script reproduces the committed CSV byte for byte, and its sha256 is the one in `config.yaml`. `test-thresholds_knowledge_fill.R` and `test-lnk_config.R`: 0 failed, 0 skipped.
- The driver's downstream pre-check finds nothing missing for either tuned bundle, the loaded inputs are within the 7 day window (oldest 2.9 days), and the installed fresh is the old builds' commit.
- Private text in the added lines: searched for host names, home paths, remote access, tunnels, local env files, credentials and private repository names; nothing found.
