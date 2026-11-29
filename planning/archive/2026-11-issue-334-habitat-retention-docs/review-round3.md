# Code-check round 3, #334 (branch diff against origin/main at 8e5facf9)

## Checklist read

- code-check.md: every H3 under `## Mechanisms` (prose, table rows skipped): A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice. Also: Percent-encode a URL at construction, not at consumption; An assertion that matches an interpolated value cannot see the claim around it. Not read: the remaining standalone and security sections (about 20).
- code-check-r.md: testthat 3e `expect_message()` returns the condition, not the expression's value; `expect_message(expr, regexp)` checks only the FIRST condition, so a progress line hides the message under test; A `function(...)` mock hides arguments the real callee no longer accepts; `tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one; Tests that silently do not run; A URL handed to a reader goes through R's 60 s connection timeout; Under `R CMD check`, tests run from a temp dir against the INSTALLED package. Not read: the other headings (about 150), which name tools or shapes this diff does not use.
- code-check-shell.md: none read in full (the diff has no shell; the `aws` calls it describes are unchanged code). Not read: all (about 120).
- code-check-spatial.md: none read (no spatial code). Not read: all (about 110).

## Mechanism

Rounds 1 and 2 both wrote a claim about **which objects under `habitat/` a lifecycle rule
reaches** from a mental model of the tree (parts, per-group parts, provenance, the
dependency map) and of the rule's text, not from a listing of the bucket checked member by
member. Round 1 assumed the rule's prefix meant every part; round 2 assumed per-group parts
were small. The same assumption survives a third time in the fix: the RUNBOOK
parenthetical classifies habitat/'s objects but its category list is the export's *part*
families, so the directories that are not parts (`manifest.json`, `inputs/`, `config/`)
were never sized. A second, related shape: sentences written about the *rule* ("is gone",
"refuses once replaced") stated as certainties where the code or the rule's async
semantics make them conditional.

Evidence base for every row: the lifecycle JSON (`noncurrent-30d-habitat` prefix
`habitat/` NoncurrentDays 30; `transition-to-standard-ia` prefix "" Transitions 30 days,
current versions only; `TransitionDefaultMinimumObjectSize: all_storage_classes_128K`;
`expired-object-delete-markers`); `get-bucket-versioning` = Enabled; a read-only
`list-objects-v2 --prefix habitat/` (1,345 objects, all STANDARD, all last modified
2026-11-14): segment 108 of 108 at or above 128 KB, barriers 214 of 241, barrier_overrides
0 of 241, provenance 0 of 726, dependencies 0 of 1, **manifest.json 1 of 1, inputs 2 of 2,
config 5 of 25**; `list-object-versions` of the manifest: one version.

## Enumeration (table)

| # | Where | Claim | Verdict | Evidence |
|---|---|---|---|---|
| 1 | RUNBOOK §6d | "That listing stays bounded, because noncurrent versions under `habitat/` expire (below)." | holds | `noncurrent-30d-habitat`; stale-delete markers under barriers/ are cleared by `expired-object-delete-markers` once their version expires, so the per-directory listing (`habitat_publish.R`, one `.lnk_publish_list(..., "version")` per directory) is bounded by 30 days of publishes |
| 2 | RUNBOOK §6d | `lnk_db_load()` / `lnk_downstream_load()` fetch the named version (`s3api get-object --version-id`, `?versionId=` over https) | holds | `.lnk_s3_cp()` and `.lnk_fetch_file()` (R/lnk_catalog.R:106-157); `.lnk_part_fetch()` called from R/lnk_db_load.R:75 and R/lnk_downstream.R:84, 326 |
| 3 | RUNBOOK §6d | "so a reader pinned to a manifest reads exactly the parts it lists, for as long as the bucket keeps them" | holds (for a reader allowed to name versions; next sentence covers the rest) | same code |
| 4 | RUNBOOK §6d | "Naming a version needs `s3:GetObjectVersion`, which a reader granted only `s3:GetObject` (a scoped user) lacks" | holds | S3 permission model; the public-read clause was correctly removed |
| 5 | RUNBOOK §6d | "such a reader falls back to the current object" | holds | `tryCatch` falls back on any error (R/lnk_db_load.R:205-210) |
| 6 | RUNBOOK §6d | "and the md5 check then refuses it once a republish has replaced it" | **false as written** (F3) | PUBLISH re-puts every segment part on every publish (`calls` includes all of `m$parts`, data-raw/habitat_publish.R ~229-238) and parts are byte-reproducible, so a republish routinely replaces the object with identical bytes, which `check()` accepts; contradicts row 12 |
| 7 | RUNBOOK §6d | the manifest is pinned with `list-object-versions` and read with `get-object --version-id` | holds | unchanged instruction; versioning Enabled |
| 8 | RUNBOOK new ¶ | `noncurrent-30d-habitat` expires a version under `habitat/` 30 days after a publish supersedes it | holds | lifecycle JSON |
| 9 | RUNBOOK new ¶ | "the manifest's own old versions included" | holds | manifest key is under `habitat/fwa/v1/` |
| 10 | RUNBOOK new ¶ | "(read live on 2026-11-28; the rule lives in the infrastructure repository)" | date **unverifiable** (F5); location holds | the rule is defined in the infrastructure repository's prod env (checked read-only); the planning files date the reads by local day and the plan gate by UTC day |
| 11 | RUNBOOK new ¶ | "Expiry runs asynchronously, so a superseded version is readable for at least 30 days ... and not reliably after" | holds | S3 counts NoncurrentDays to the next UTC midnight and queues expiry |
| 12 | RUNBOOK new ¶ | "Past that the versioned read fails and the reader falls back to the current object: the md5 check refuses it unless that part's content is unchanged" | holds | R/lnk_db_load.R:205-215 (size and md5) |
| 13 | RUNBOOK new ¶ | "a part deleted as stale at the republish fails outright" | holds | stale keys deleted with `s3api delete-object` (no version id) → delete marker → current GET 404 → the fallback's error is not caught |
| 14 | RUNBOOK new ¶ | "A consumer that pins a build for longer (a published floodplain item) keeps its own copy ... (owner, 2026-11-29, #334)" | holds | issue body, decision 3 and History bullet |
| 15 | RUNBOOK new ¶ | "It is a time rule, not a count" | holds | NoncurrentVersionExpiration has no NewerNoncurrentVersions |
| 16 | RUNBOOK new ¶ | "a version superseded more than 30 days ago is gone however few publishes followed it" | **false at the boundary** (F2) | contradicts row 11: expiry is async and rounded to the next UTC midnight, so a version 30-31 days superseded can still be read |
| 17 | RUNBOOK new ¶ | `transition-to-standard-ia` is bucket-wide and moves current objects of 128 KB and up to Standard-IA after 30 days | holds | prefix "", `Transitions` (current versions), `all_storage_classes_128K` |
| 18 | RUNBOOK new ¶ | "(every segment part and most per-group barrier parts" | holds | 108 of 108; 214 of 241 |
| 19 | RUNBOOK new ¶ | "the override parts, provenance and the dependency map are smaller and stay Standard)" | holds for the members named; **the classification is incomplete** (F1) | 0 of 241, 0 of 726, 0 of 1; but manifest.json (1 of 1), inputs/ (2 of 2) and config/ (5 of 25) are at or above 128 KB and are named on neither side |
| 20 | RUNBOOK new ¶ | "a Standard-IA object bills a retrieval fee per read" | holds | Standard-IA per-GB retrieval charge on every GET |
| 21 | RUNBOOK Not yet | public read after the account's budget and anomaly alerts; will grant `s3:GetObjectVersion` beside `s3:GetObject` on `habitat/` only (owner 2026-11-29) | holds | accepted; issue decisions 1 and 2 |
| 22 | lnk_catalog roxygen + .Rd | "reads the parts it lists while the bucket keeps them: at least 30 days after a republish supersedes them, after which a part reads only if its content is unchanged" | holds for the time qualification; **conditional** on permission (F6) | "only if" is a necessary condition, correct (a stale-deleted part fails too); a scoped GetObject-only reader reads the current object even inside the 30 days, which this help does not say (lnk_db_load's does) |
| 23 | lnk_db_load roxygen + .Rd | "The bucket keeps a superseded version for at least 30 days after the republish that replaced it" | holds | lifecycle |
| 24 | lnk_db_load roxygen + .Rd | "past that, or for a reader not allowed to name versions, the current object is read, and it loads only if its md5 still matches the manifest's" | holds | R/lnk_db_load.R:205-215 |
| 25 | lnk_downstream_files roxygen + .Rd | version "fetched as named while the bucket keeps it, at least 30 days after a republish supersedes it; NA before it" | holds | `lnk_downstream_load()` fetches through `.lnk_part_fetch()` (R/lnk_downstream.R:326) |
| 26 | .Rd copies | the three .Rd hunks equal their roxygen | holds | compared line by line |
| 27 | NEWS | `habitat/` keeps a superseded version at least 30 days after the republish that replaced it, not indefinitely | holds | lifecycle |
| 28 | NEWS | "past that, a reader pinned to an older manifest falls back to the current object, which loads only if its md5 still matches" | holds | code row 12 |
| 29 | NEWS | RUNBOOK §6d and the help for the three functions now say so | holds | RUNBOOK edit is in "## 6d. Publishing habitat" (line 1396 heading); three roxygen hunks |
| 30 | NEWS | "a consumer that pins a build for longer keeps its own copy of the parts" | holds | RUNBOOK row 14 |
| 31 | NEWS | a test covers the pinned read over https (encoded `?versionId=`, the fallback) with no database, so CI runs it | holds | the two new tests have no skip and no connection; httr in Imports, withr in Suggests; R-CMD-check workflow present |
| 32 | NEWS | the public read stays open on #334, waiting on the account's cost guardrails | holds | issue decision 1 |
| 33 | test-lnk_catalog.R comment | version named in the URL; refused versioned read falls back to the current object, which must match the manifest's md5; runs with no database | holds | code; tests use only temp files and mocks |
| 34 | test names | "names its version, then falls back to the current object"; "a fallback whose bytes differ from the manifest's is refused" | holds | assertions on `urls()` and the error; mock signatures accept the positional call `GET(src, write_disk(dest, overwrite = TRUE))` |
| 35 | helper-http.R comment | a stand-in for an httr response read through mocked `status_code()` and `headers()` (test-lnk_artifact.R, test-lnk_catalog.R) | holds | artifact tests mock both, catalog tests mock `status_code` |
| 36 | Issue, History bullet | "fresh-bc versioning is now Enabled, and PUBLISH asserts it" | holds | `get-bucket-versioning` = Enabled; data-raw/habitat_publish.R ~163-167 |
| 37 | Issue, History bullet | PUBLISH writes each part's, per-group part's and dependency map's `VersionId` into the manifest | holds | data-raw/habitat_publish.R `version()` loop |
| 38 | Issue, History bullet | "and `lnk_catalog()`, `lnk_db_load()` and the one-group loader fetch that version" | **false for `lnk_catalog()`** (F4) | `lnk_catalog()` reads only the manifest (`.lnk_fetch_text()`, no version) and returns `version_id`; RUNBOOK says "`lnk_catalog()` returns `version_id`" |
| 39 | Issue, History bullet | `noncurrent-30d-habitat` expires a superseded version under `habitat/` (the manifest's included) at least 30 days after the republish that replaced it | holds | lifecycle |
| 40 | Issue, History bullet | "a time rule, not a keep-the-last-N count" | holds | lifecycle |
| 41 | Issue, History bullet | "The owner accepted that window (decision 3, below)" | holds | Decisions section, 3a |
| 42 | Issue, History bullet | "a consumer that pins a build for longer keeps its own copy of the parts" | holds | as row 14 |
| 43 | Issue, History bullet | "RUNBOOK §6d says so since this issue's docs PR" | holds once this PR merges | RUNBOOK diff |
| 44 | Issue, One related cost | PUBLISH names an unchanged per-group part's version from one `list-object-versions` of its prefix | holds | one `.lnk_publish_list(..., "version")` per per-group directory |
| 45 | Issue, One related cost | "which stays bounded because the 30-day rule above expires noncurrent versions" | holds | as row 1 |

## Findings

**F1 (medium-low, documentation; the round-1/round-2 mechanism a third time).** RUNBOOK.md,
the new "How long a version is kept" paragraph, the `transition-to-standard-ia` sentence's
parenthetical. It classifies habitat/'s objects into those that move to Standard-IA
("every segment part and most per-group barrier parts") and those that are smaller and stay
Standard ("the override parts, provenance and the dependency map"). The bucket listing has
three more kinds at or above 128 KB that are named on neither side: `manifest.json` (1 of
1), the input snapshots under `inputs/` (2 of 2) and five of the 25 bundle files under
`config/`. `config/` and `inputs/` are written once and never re-put (`--if-none-match`;
content-addressed), so they move to Standard-IA 30 days after 2026-11-14 whatever the
publish schedule. The manifest is re-put by every publish, so it moves whenever 30 days pass
without one, and it is the object every reader fetches first, so the retrieval-fee clause
lands on it most. Fix: list them, e.g. "(every segment part, most per-group barrier parts,
the manifest, the input snapshots and the larger bundle files; the override parts,
provenance and the dependency map are smaller and stay Standard)", or drop the
classification and say "objects of 128 KB and up". Rule: code-check.md, "A guard's scope,
escape hatches, and remedies" (a member list is a population claim; terminate by
enumerating against the source).

**F2 (low).** RUNBOOK.md, same paragraph: "a version superseded more than 30 days ago is
gone however few publishes followed it" states a certainty the paragraph's own earlier
sentence denies ("Expiry runs asynchronously ... readable for at least 30 days ... and not
reliably after"). S3 rounds NoncurrentDays up to the next UTC midnight and queues the
expiry, so a version superseded 30 days and some hours ago can still be read. Fix: "is no
longer reliably readable" or "may already be gone". Rule: code-check.md, "A guard's scope,
escape hatches, and remedies" (a sentence that gained a certainty is unsupported until the
source is checked).

**F3 (low; pre-existing clause in a sentence this diff edited).** RUNBOOK.md §6d: "such a
reader falls back to the current object, and the md5 check then refuses it once a
republish has replaced it." PUBLISH re-puts every segment part on every publish
(data-raw/habitat_publish.R, the `calls` list includes all of `m$parts`), and parts are
byte-reproducible, so a republish routinely replaces the object with the same bytes, which
the size and md5 check in `.lnk_part_fetch()` accepts. The new paragraph two sentences later
says the opposite ("refuses it unless that part's content is unchanged"). Fix: "once a
republish has changed it". Rule: code-check.md, "A guard's scope, escape hatches, and
remedies" (execute the claim against the code).

**F4 (low; issue body).** The History bullet in "Landed in PR #496": "`lnk_catalog()`,
`lnk_db_load()` and the one-group loader fetch that version". `lnk_catalog()` fetches only
the manifest (`.lnk_fetch_text()`, R/lnk_catalog.R ~171-181, no version) and returns
`version_id`; it fetches no part at any version. The RUNBOOK puts it correctly
("`lnk_catalog()` returns `version_id`, and `lnk_db_load()` and `lnk_downstream_load()` ...
fetch that version"). Fix: "`lnk_catalog()` returns it, and `lnk_db_load()` and the
one-group loader fetch that version". Rule: none.

**F5 (low, unverifiable).** RUNBOOK.md, new paragraph: "(read live on 2026-11-28; ...)"
beside "(owner, 2026-11-29, #334)". planning/active/findings.md dates both live reads by
local day ("Exploration, 2026-11-28"; "Resume, 2026-11-28 (the plan gate's answers)") while
task_plan.md dates the plan gate "2026-11-29" (UTC); the resume re-read came after the
plan gate, so in one zone the read cannot precede the decision by a day. The exploration
read's time is not recorded, so whether any read fell on 2026-11-28 UTC cannot be checked.
Stored artifacts take UTC dates (agent-operations §1). Fix: date the read in UTC
(2026-11-29 for the re-read that the doc rests on), or drop the date. Rule: none.

**F6 (low, conditional).** R/lnk_catalog.R @return and man/lnk_catalog.Rd: "a reader pinned
to a manifest reads the parts it lists while the bucket keeps them". True only for a reader
allowed `s3:GetObjectVersion`; a scoped `s3:GetObject`-only reader reads the current object
even inside the 30 days and is refused after a content-changing republish (RUNBOOK §6d and
`lnk_db_load()`'s help say so; this help does not). The clause predates the diff, which only
added the time qualification. Fix (optional): "(for a reader allowed to name versions)".
Rule: none.

No defect in code or tests. The new tests' mocks match the real call shape, assign inside
`expect_message()`, and need no database.

index, diff and changed files read from file
