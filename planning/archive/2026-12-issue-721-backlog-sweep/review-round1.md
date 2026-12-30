## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under Mechanisms, tables skipped; also "Documentation Staleness", "\"Public bucket\" ≠ listable: GetObject vs ListBucket" and "Percent-encode a URL at construction, not at consumption". 22 of 39 headings not read.
- `code-check-r.md`: "Two repos pinning the same remote at different tags is an unsolvable install", "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block". 139 of 142 not read.
- `code-check-shell.md`: "`gh` CLI" (its first 60 lines) and "A failed `git fetch` leaves the comparison you make next reading stale refs". 77 of 79 not read.
- `code-check-spatial.md`: "FWA `upstream_route_measure` misses the next segment's start". 102 of 103 not read.

The index was read by heading, the diff in full from file. Of the changed files, the `planning/active/` files were read through the diff, and `planning/backlog.md` through the diff plus batches 25 and 72 to 77, the usage paragraph and every Touches line; the rest of it was not re-read.

## Claims

Each read against `origin/main` 4ad4bb03, the live issues, and read-only queries, 2026-12-30.

| claim | read against | verdict |
|---|---|---|
| 31 open issues, six the file did not place | the frozen list; the open list now is those 31 plus #722 and #723 | held |
| only #717 of the six has a comment | issue comment counts | held |
| the old address stands in five places, plus two generated help pages | `git grep` for the bucket host outside `planning/` and `data-raw/logs/` | held |
| the two addresses gave the same bytes, ETag and version for the files tried | HEAD of all three files at both addresses: ETag and version equal. The pass's own notes compared bytes for two of the three | held for ETag and version; bytes by ETag alone for `log.json` |
| no `Cache-Control` on `log.json` and the CSV; reads came from the bucket | the same HEADs: only the manifest carries the header, `x-cache` a miss on each | held |
| the weekly sync's second job fetches again through `PREFIX` | `sync_bcfishpass_csvs_verify.py`, the workflow's `commit` job | held |
| `snapshot_bcfp.sh` reads `log.json` through the default, to skip and to stamp | lines 218 and 442 | held |
| **nothing compares `log_input.artifact_url` between runs** | `data-raw/logs/rearing_limits_690/proof.R`, `data-raw/logs/elk_review_700/proof.R` | **false** (finding 1) |
| `.lnk_export_inputs()` reads the column only for the dams, PSCIS, observations and modelled crossings | `.lnk_export_input_tables()` and the query's table filter | held |
| `lnk_artifact_record()` takes only the tables of `.lnk_input_primitives()`, which leaves the flow table out | `R/lnk_artifact.R`, `R/lnk_log.R` | held |
| `test-lnk_preflight_discharge.R` matches the path alone | line 95 | held |
| the flow table's comment names a manifest address and is compared | `.lnk_discharge_wet_load_id()` and its callers | held |
| `R/lnk_log.R` is mapped `any`, the bucket files `none`, the sync scripts are not watched | `pretest_inputs.csv` rows 11, 74, 75; `PRETEST_LINK_PATHS` | held |
| every call in `test-lnk_bucket.R` passes its own prefix | the file, in full | held |
| batch 75 closes when #720's three boxes and the fifth place are done | #720, against the batch's own item (4) | conflicts with item (4) (finding 2) |
| #707 names four lines in three tests | lines 146, 147, 242, 291 | held |
| the same failure in two of seven runs in October | `CLAUDE.md`, status of 2026-10-24 | held |
| first test: the early host's line in `burn_times`; other two: the early host is refused, never burned | the `refuse:dest_log_newer` stubs; `host_finish_leg()` | held (in the third test the refused host is `b`; `a` waits its turn and is burned later) |
| the kept-hosts file's header is written before its rows | `hosts_kept_report()` | held |
| `run_legs()` has a 60 s limit; `LNK_TEST_LEGS_LIB` points at a broken copy | the test file | held |
| #715's test runs on this pass's database | `FWA_LocateAlong(360611439, 1153.64)` returns no row | held |
| the fallback takes the segment with the nearest end; 168 m off at measure 1500 | `.lnk_sql_locate()`; the fallback's own SQL gave 168.56 m | held |
| `local_test_schema()` names the schema | `tests/testthat/helper-schema.R` | held |
| `RUNBOOK.md` asks for public read on `habitat/` one paragraph below what must stay out | lines 2152 to 2161 | held |
| both tuned configs are in `habitat/fwa/v1/` | a listing of `segment/` | held |
| `CLAUDE.md` mentions `Remotes:` only in dated sections and generated conventions | every match | held |
| fresh's half of #719 is an open pull request; the address change is open in the wet and knowledge repositories | organization search | held |
| fresh's latest release is v0.68.0, link's pin v0.62.0 | the release, `DESCRIPTION` | held |
| the outside waits are still open | the crate and fwapg issues | held; the review map was not checked |
| moves 53 and 54 and #717 are claimed, plans only | the three branches change `planning/active/` files alone | held |
| the operator's word for the runs is in #502's Decisions | #502 | held |
| #717's answer (c) moves the `default` family's `config_hash` and what `default_mad` draws | #717; `default_mad` extends `default` and carries no thresholds of its own; the WCT row holds 40 | held |
| move 17, #717, move 55 and move 53 orders agree | the row, batch 25, batches 72 and 75, #502, #717, #720, #722 | held: no contradiction |
| batch 76 closes on each issue's own proposal | #707, #715 | held |
| batch 77 closes on both issues' own proposals | #718, #719 | held |
| Touches of 75 to 77 cover the files their members name | the issues; no other test or page holds the default address | held (#720's NEWS box is not in the line; the file leaves `NEWS.md` off nearly every batch) |
| lanes: move 55 clashes with 25, 53 and 54 as written | the lanes command on the file | held |
| the closed line for #711 | #711, PR #716 | held |
| #502's and #722's bodies carry the file's text | a line-by-line compare of batches 25 and 75 to 77 | held, the "Carried by" lines aside |
| #723's three stale statements | `research/observation_breaks.md`, the four issues' states | held |
| `backlog_edits.py`: each anchor once or nothing written, a second run refused | read | held |

Private text: addresses, local paths and credential words were searched in the diff's added files and lines; none found.

## Findings

- **[severity: bug]** planning/backlog.md, batch 75 item (3) (from line 1846; the same text in #722, and `findings.md`'s row "nothing compares `log_input.artifact_url` for the flow table", which adds that no script under `data-raw/` reads the column) — "nothing compares `log_input.artifact_url` ... between runs" is false. `data-raw/logs/rearing_limits_690/proof.R` (its `ident` columns, from line 124) and `data-raw/logs/elk_review_700/proof.R` (from line 161) select `artifact_url` for every `log_input` row of two builds, compare them both ways with `EXCEPT ALL`, and fail the check "every input is the one the other build read" on any difference. The flow table is among those rows: `elk_review_700`'s check for the one-group comparison counted 13, the 12 primitives and wet's table. `RUNBOOK.md` (lines 1358 to 1366) names the first script as the proof that goes with the chain for a changed threshold, and #700 used the same check a day later. So once `R/lnk_log.R` names the new address, a build made after it, compared this way with one made before it, fails on the address though both read the same load. #720's second box asks exactly this and says what to do if so (treat the two addresses as one source). The batch tells its session the box is answered "no", so that work would be skipped and the box ticked wrongly.
  - What would make it true: say that the package compares it nowhere, that these two proof scripts do, and that box 2's "treat the two addresses as one" stays open for the next such proof.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md, batch 75 item (4) against its "Closes when" (same text in #722) — item (4) says that if move 17's gate has run by then, the `R/lnk_log.R` line "is held back and the rest goes ahead". The closing condition needs all three of #720's boxes, and the first of them includes that file. On the held-back path the batch cannot close, but merging the pull request ticks move 55, and nothing says that #720 stays open or who carries the line after the runs. The session either closes #720 with a box unmet or leaves an issue under a ticked move. Say what happens on that path: the line becomes its own issue, or #720 stays open for it and the batch closes without it.
  - **Rule:** none
