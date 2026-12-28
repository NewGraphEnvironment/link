# Review round 2 (#690, diff at 5c875557)

## Tokens the scripts judge by

| token | computed from | what the guarded code reads | not covered |
|---|---|---|---|
| `new_run` in `default_tuned_parent/verdict.csv`, against the manifest's `run_uids` (`check_export.R:80`) | the newest `log` row of each group when `proof.R` ran | the export, and through it the persisted tables when `build` ran | anything written later under the same `run_uid`: a re-modelled group, a second recompute. Finding 1 |
| `new_run` in `default_tuned/verdict.csv` (`check_export.R:73-79`) | the same, for `default_tuned` | `zz690_kept`'s discharge and the parent slopes | everything: it is only tested for not being missing, never compared with a build. Finding 1 |
| `altered`, `bundle`, `verdict` (`check_export.R:77`) | `proof.R`'s arguments and checks | whether the proof counts | the version of `proof.R` that wrote them. A stopped proof leaves no file, since it is removed at the start |
| `pass <md5>` (`publish.sh:43`) | the bytes of the root's `manifest.json` at the check | every file PUBLISH uploads | nothing found: the manifest lists each file's md5, and PUBLISH checks the tree against it before the first put. PUBLISH then rewrites the manifest, so a second `publish` needs `check` again, which is the safe side |
| live manifest md5 = `seeded.json` md5 (`publish.sh:45`) | the live manifest's bytes | the live export that is replaced | a change between this read and the first put; the objects themselves (`readback` lists those) |
| `config_hash` (`proof.R:126-127`) | the bundle's files | the logged thresholds of each build | code and data. `check_export.R` compares the four tokens, never the hash |
| `link_sha`, `fresh_sha` (`proof.R:109-113`) | the build worktree's HEAD, the installed fresh | that one commit built all four groups | `link_sha` is written to `verdict.csv` and nothing reads it there |
| `log_input` identity (`proof.R:114-119`) | version id, ETag, content md5, load time, table comment | that both builds read the same data | two NULL identities compare equal; one FWA table has none, as round 1 found |
| `date_end` in `log` (`proof.R:105-108`) | the end of modelling | the access, mapping code and gated habitat rows | the recompute that rewrites them: `proof.R` never reads `log_recompute`. Against the recomputed old build an unfinished one should show as differing access or `accessible` rows, and `run.sh verify` counts the four recomputes, but `publish` does not ask whether `verify` ran |
| `run_uid` given to `grade_views.sql` | the operator's `-v` | the views: the log rows of that run, and whatever the habitat tables hold now | a later write under the same run, as above. A run finished by `--recompute-only` has two recompute rows for a group, which the grading script refuses |
| `keep`'s count match (`run.sh:88-91`) | segment id, line and start measure | the discharge both checks read | the discharge itself; `check_export.R` compares it with the export's own fill |

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms, and "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if it previews", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Process Visibility", "Secrets in Committed Files", "Credentials"; the other headings outside Mechanisms not read.
- `code-check-r.md`: 18 headings, the other 121 not. Long sections were read for their first 32 lines only. Read: `on.exit()` at top level; `data-raw/` loads the source tree; `$` partial-matches; database driver's value; compared as `::text`; `paste()` zero-length; `identical()` on two reader results; Postgres row order; a CTE used once; `sprintf("%g")`; `information_schema` lookup; `match()` and NA; `nzchar(NA)`; `system2(stdout = TRUE)`; `expect_false(identical())`; tests that silently do not run; `sort()` and `LC_COLLATE`; `ifelse()` all-NA.
- `code-check-shell.md`: 12 headings, the other 66 not. Long sections were read for their first 45 lines only. Read: psql `:'var'` and `\quit`; second EXIT trap; bash 3.2 traps; failed `cd`; `a && b || c`; `aws s3 cp` missing key; multipart ETag; `grep -c`; GNU `stat` and `date`; git plumbing defaults; shadowed command; `for x in $(cmd ...)`.
- `code-check-spatial.md`: 3 headings, the other 100 not. Read: canonicalize geometry; `upstream_route_measure`; `GNIS_NAME`.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** `data-raw/logs/rearing_limits_690/check_export.R:73-80` — the guard added after round 1 ties the export to `proof.R` by `run_uid` alone, and a `run_uid` names a dispatch, not a build. link's own recovery path re-models a group under the same `run_uid` and then runs `--recompute-only --run-uid=<uid>` (RUNBOOK, the coverage section). If either happens after `proof.R` passed, the tables change, the export and the database still agree, the manifest's `run_uids` is unchanged, and `check_export.R` writes `pass` for rows the proof never read. The other half is weaker still: `default_tuned`'s `new_run` is read into `proved[[1]]` and compared with nothing, so a passing verdict from any earlier `default_tuned` build satisfies it. Read from the code, not run. The manifest's `configs[].runs[]` already carries each group's `run_id` and `recompute_keys`: have `proof.R` write the four `run_id`s and newest `recompute_id`s it read, and compare those; and compare `default_tuned`'s `new_run` with the newest run of the four groups in `fresh_default_tuned`. This hits the round 1 change (the `--proof` argument); it narrows that hole and does not close it.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** `data-raw/logs/rearing_limits_690/grade_views.sql:16` — `\quit 3` does not exit 3. psql warns that the extra argument is ignored and exits 0. Run here with psql 18.6 on a copy of lines 12 to 17: it printed the warning and `rc=0`. So a call without `-v run_uid=` reports success and makes no view, and a grading step chained to it with `&&` goes on, against a `zz690_grade` left by an earlier run where one exists. Raise instead: `DO $$ BEGIN RAISE EXCEPTION 'give -v run_uid='; END $$;` under the `ON_ERROR_STOP` already set. The file is new since round 1.
  - **Rule:** code-check-shell.md "psql does not interpolate `:'var'` inside a dollar-quoted string, and `\quit N` exits 0"
- **[severity: fragile]** `research/habitat_thresholds.md:46-60` — the km table under "What it changes, and where each change comes from" now describes a bundle that no longer exists, and nothing there says so. Its opening line dates the build as "before #583" and names the cells that moved since; the three limits this diff opens moved too. The `default_tuned` rearing km it gives for BULK (CH 1,209, CO 1,786, ST 1,324) were built with the limits on, and `findings.md` estimates about 165 km of the Bulkley alone for each species. The use-rate rows for CH, CO and ST rearing below come from the same build. The section above it now says the maxima are open, so a reader takes the table as the open bundle's. Name #690 in that opening line beside #583.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** `research/habitat_thresholds.md:38` — "on `mad` they left the Bulkley and lower Morice main stems out" is said of all three limits, and is not true of chinook on the Morice. Its limit was 100 m³/s and the Morice reads 67 to 98 there (`findings.md`, the estimate table, which lists the Morice for coho and steelhead only). The bundle's `README.md` has it right: "and for coho and steelhead the lower Morice River".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## `research/habitat_thresholds.md`, sentence by sentence

- The three table rows (100, 40, 60, open, none published), the "but for three opened maxima" clause and `open_cells` agree with both CSVs and the fill script.
- "No fish record set `default`'s upper limits": nothing found against it. The knowledge repository's chinook file gives the chinook limit's origin as a published table, not a fish record, and says the tuning scored no ceiling.
- "its CH records are from the margins": supported by the same file ("Electrofishing samples river margins"). The folder the sentence cites does not hold that evidence yet; its README is still to be written (Phase 6).
- Removed text: the old 0.28 and 0.0349 are still named in the "Built before #583" line; the width error is still in "FISS site evidence"; the four rule changes are still listed, which `query_habitat_thresholds_obs.R` points to. No removed sentence was found that other text relies on.

## What was checked and held

- `proof.R`: each check stops on missing or duplicated rows as well as on differing ones, the verdict file is removed first, and an altered run writes `altered`, which `check_export.R` refuses. The new `nearest_gain` and `m_to_gain` columns are descriptive and decide nothing.
- `grade_views.sql` refuses a run that is not the newest finished build and recompute of exactly the four groups. The tables it exposes are the ones the grading script's build check and segment read name.
- `publish.sh`, `run.sh` and `check_export.R` against `tuned_parent_540/`: no guard of the originals was dropped except the statistics and planner settings that #681 made unnecessary.
- `run.sh verify`'s override pattern matches the text the recompute writes.
- Private text in the added lines: searched for home paths, host names, addresses, remote access, local env files, tokens and private repository names; nothing found.
- Not run: `proof.R`, `check_export.R`, `publish.sh`, any test suite. The new build had not logged a group when the database was read.
