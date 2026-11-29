# Code-check round 4, #334 (branch diff against origin/main at 8e5facf9; fix commit ec9e66b3)

## Checklist read

- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped): A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice. Not read: the standalone and security sections (about 20); the fix commit is prose only (RUNBOOK, roxygen, .Rd, a planning header).
- code-check-r.md: none read in full this round (ec9e66b3 changes no R code, only a roxygen comment and its .Rd); round 3 read the testthat and mocking headings for the test files, which this commit does not touch. Not read: all (about 155).
- code-check-shell.md: none read (no shell in the diff). Not read: all (about 120).
- code-check-spatial.md: none read (no spatial code). Not read: all (about 110).

index, diff and changed files read from file

## Evidence base

- `/tmp/codecheck.TRSwWa/lifecycle.json`: `noncurrent-30d-habitat` (prefix `habitat/`, NoncurrentDays 30); `transition-to-standard-ia` (prefix "", `Transitions` 30 days to STANDARD_IA, current versions only, no size filter of its own); `TransitionDefaultMinimumObjectSize: all_storage_classes_128K`; `expired-object-delete-markers`.
- Read-only `aws s3api list-objects-v2 --bucket fresh-bc --prefix habitat/`, run this round (2026-11-29 UTC): 1,345 objects, not truncated, all STANDARD, all last modified 2026-11-14. Objects at or above 131,072 bytes per family: segment 108 of 108 (smallest 333,516 bytes), barriers 214 of 241, barrier_overrides 0 of 241, provenance 0 of 726, dependencies 0 of 1, manifest.json 1 of 1, inputs 2 of 2, config 5 of 25. Same counts as round 3.
- The issue body file `/tmp/codecheck.TRSwWa/issue334.md` equals the live body (`gh issue view 334`, diff empty).
- Code: `.lnk_fetch_file()` / `.lnk_s3_cp()` / `.lnk_fetch_text()` (R/lnk_catalog.R:107-181); `.lnk_part_fetch()` (R/lnk_db_load.R:178-219, size and md5 `check()`, versioned read in `tryCatch` falling back to the current object); callers R/lnk_db_load.R:75, R/lnk_downstream.R:84 (dependency map, with `version_id`) and :326; `lnk_catalog()` builds `version_id` at R/lnk_catalog.R:67.
- Commit times: fc1c0402 (park baseline) 2026-11-28T17:13-07:00 = 2026-11-29 00:13 UTC; fb0887d0 (first commit carrying the Resume section) 2026-11-28T23:32-07:00 = 2026-11-29 06:32 UTC.

## Enumeration (table)

### Part 1: the round-3 false or unverifiable rows, after the fix, and every sentence ec9e66b3 wrote or changed

| # | Where | Claim (after ec9e66b3) | Verdict | Evidence |
|---|---|---|---|---|
| F1 | RUNBOOK §6d, "How long a version is kept" | "the bucket-wide `transition-to-standard-ia` rule moves current objects of 128 KB and up to Standard-IA after 30 days, every segment part among them" | holds | rule prefix "", `Transitions` (current versions), `all_storage_classes_128K`; segment 108 of 108 at or above 128 KB (smallest 333,516 bytes). The sentence no longer classifies the other families, so the incomplete member list of round 3 is gone; "objects of 128 KB and up" is the rule's own population |
| F1b | same | "and a Standard-IA object bills a retrieval fee per read" | holds | Standard-IA's per-GB retrieval charge (unchanged clause, round-3 row 20) |
| F2 | same | "It is a time rule, not a count: a version superseded more than 30 days ago is no longer reliably readable, however few publishes followed it." | holds | NoncurrentVersionExpiration with no NewerNoncurrentVersions (time, not count); "no longer reliably readable" now agrees with the earlier sentence ("readable for at least 30 days ... and not reliably after"): expiry is rounded to the next UTC midnight and queued |
| F3 | RUNBOOK §6d | "such a reader falls back to the current object, and the md5 check then refuses it once a republish has changed it" | holds | R/lnk_db_load.R:200-216: the fallback reads the current object, then `check()` compares size and md5 with the manifest's; an identical re-put passes, a changed object is refused. Now consistent with the later "refuses it unless that part's content is unchanged". A stale-deleted part fails at the GET instead (covered by the next paragraph's "fails outright"), which does not make this sentence false |
| F4 | Issue #334, History bullet | "PUBLISH writes each part's, per-group part's and dependency map's `VersionId` into the manifest, `lnk_catalog()` returns it, and `lnk_db_load()` and the one-group loader fetch that version." | holds | `lnk_catalog()` reads only the manifest (`.lnk_fetch_text()`, no version) and returns `version_id` (R/lnk_catalog.R:67); `lnk_db_load()` (R/lnk_db_load.R:75) and `lnk_downstream_load()` (R/lnk_downstream.R:84, 326) fetch through `.lnk_part_fetch()`, which names the version |
| F5 | RUNBOOK §6d | "(read live on 2026-11-29 UTC; the rule lives in the infrastructure repository)" | holds | the re-read is recorded in findings.md's Resume section, which came after the park (baseline fc1c0402, 2026-11-29 00:13 UTC) and was first committed in fb0887d0 (2026-11-29 06:32 UTC), so it falls on 2026-11-29 UTC; the read this round (also 2026-11-29 UTC) returns the same rule. Location held in round 3 |
| F5b | planning/active/findings.md | header "## Resume, 2026-11-29 UTC (the plan gate's answers: 1a, 2a, 3a)" | holds | same bounds as F5; task_plan.md dates the plan gate 2026-11-29 |
| F6 | R/lnk_catalog.R @return and man/lnk_catalog.Rd | "[lnk_db_load()] fetches that version, so a reader pinned to a manifest, and allowed to name versions, reads the parts it lists while the bucket keeps them: at least 30 days after a republish supersedes them; otherwise a part reads only if its content is unchanged" | holds | versioned read inside the window succeeds (a noncurrent version stays readable by id even behind a stale-delete marker until it expires); "otherwise" covers both the GetObject-only reader and the expired version, and "only if" is a necessary condition, true also for a stale-deleted part (which fails). `.lnk_part_fetch()` is the path (R/lnk_db_load.R:178-219) |
| F6b | man/lnk_catalog.Rd | the .Rd hunk equals its roxygen | holds | compared line by line in `git show ec9e66b3` (only `\code{}` / `\link` markup differs) |

### Part 2: rows round 3 marked "holds" that ec9e66b3 touched

| Round-3 row | Change in ec9e66b3 | Verdict | Evidence |
|---|---|---|---|
| 2, 3, 4, 5, 7 (RUNBOOK §6d fetch sentences) | none; only the clause after "such a reader falls back to the current object" changed (F3) | still hold | diff hunk @@ -1658 |
| 8, 9, 11, 12, 13, 14, 15 (retention paragraph) | none apart from the date in the row-10 parenthetical (F5) and the row-16 clause (F2) | still hold | diff hunks @@ -1666, @@ -1674; re-read in the file at lines 1666-1681 |
| 17 (bucket-wide rule moves current objects of 128 KB and up after 30 days) | sentence re-flowed; rule description unchanged | holds | lifecycle JSON |
| 18 ("every segment part and most per-group barrier parts") | replaced by "every segment part among them"; the barrier clause dropped | holds (narrower) | 108 of 108 |
| 19 (the "smaller and stay Standard" list) | removed | n/a | no longer claimed |
| 20 (retrieval fee) | unchanged | holds | as F1b |
| 22 (lnk_catalog help) | rewritten as F6 | holds | as F6 |
| 23-45 (lnk_db_load, lnk_downstream_files, .Rd copies, NEWS, tests, issue rows other than 38) | not touched by ec9e66b3 (lnk_db_load.R, lnk_downstream.R, their .Rd, NEWS.md, tests and the rest of the issue body are outside the commit; the issue diff is the one F4 sentence) | still hold | `git show ec9e66b3 --stat`; issue body line 17 only |

## Clean

Every row round 3 marked false or unverifiable now holds against its source, every sentence
ec9e66b3 wrote or changed holds, and no row round 3 marked "holds" was broken by the fix. The
enumeration ends here: the Standard-IA sentence now names only the rule's population and one
family measured member by member (108 of 108), so the round-1/round-2 mechanism has no member
list left to be wrong about.
