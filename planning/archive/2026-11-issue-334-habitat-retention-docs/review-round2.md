# Code-check round 2 (#334)

## Checklist read

- code-check.md: the prose of every H3 under `## Mechanisms` I reached ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness"; table rows skipped). 32 of 38 H3s not read.
- code-check-r.md: "Tests that silently do not run", "`expect_message(expr, regexp)` checks only the FIRST condition, so a progress line hides the message under test", "testthat 3e `expect_message()` returns the condition, not the expression's value", "A `function(...)` mock hides arguments the real callee no longer accepts", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one", "A fetcher's test helper must make the network fail, not just mock the reader". 127 of 134 not read.
- code-check-shell.md: "`aws s3 cp` cannot tell a missing key from a missing bucket". 74 of 75 not read.
- code-check-spatial.md: none apply (no spatial code). 99 of 99 not read.

## Verification done

- Lifecycle (/tmp/codecheck.TRSwWa/lifecycle.json): `noncurrent-30d-habitat` (prefix `habitat/`, NoncurrentDays 30), `transition-to-standard-ia` (prefix "", 30 days, current versions only), `TransitionDefaultMinimumObjectSize: all_storage_classes_128K`, `expired-object-delete-markers`. RUNBOOK's retention paragraph, the NEWS bullet and the three roxygen/Rd additions agree with it (S3 counts NoncurrentDays from the successor's creation, rounded up to the next UTC midnight, so "at least 30 days" holds).
- Code: `.lnk_part_fetch()` falls back to the current object on *any* error from the versioned read (expired version, 403 alike), then refuses on size/md5, so "past that, or for a reader not allowed to name versions, the current object is read, and it loads only if its md5 still matches" is accurate. `data-raw/habitat_publish.R` deletes stale keys with `s3api delete-object`, so "a part deleted as stale at the republish fails outright" (once its noncurrent version expires) is accurate. `lnk_downstream_load()` fetches through `.lnk_part_fetch()` (R/lnk_downstream.R:326), as the Rd says.
- Bucket (`list-objects-v2 --prefix habitat/`, 1,345 objects, all STANDARD today): segment 108 parts, 0 under 128 KB (smallest ~334 KB), so "every segment part" holds. barrier_overrides 241 of 241 under 128 KB. barriers: **27 of 241 under 128 KB**, median ~790 KB.
- Tests: the two new tests run unskipped (no DB), mock all of httr's transport (no network), and fail on each regression I tried mentally: no `?versionId=` (one URL, no message), unencoded id (URL mismatch), no fallback (error), no md5 check after fallback (test 2 would not error). `fake_response` moved to a helper; no other definition exists.

## Findings

- **[severity: bug]** RUNBOOK.md:1679-1680 — "(every segment part; per-group barrier and override parts are mostly smaller and stay Standard)" is false for barrier parts: 214 of the 241 `barriers` parts under `habitat/fwa/v1/barriers/` are 128 KB or larger (median ~790 KB), so they move to Standard-IA after 30 days like the segment parts and bill the retrieval fee on every `lnk_downstream_load()` read. Only the `barrier_overrides` parts (241 of 241) and the provenance / dependency-map objects are all below 128 KB. This is round 1's fix introducing a new false claim. Suggested wording: "every segment part and most per-group barrier parts; the override parts, provenance and the dependency map are smaller and stay Standard".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Not flagged, unverifiable from this repo: RUNBOOK.md:1677 "the scheduled provincial run republishes". PUBLISH is started by hand (`LNK_PUBLISH=1`, printed as a next step by `data-raw/study_area_finish.sh`); whether an infrastructure-side scheduled run publishes cannot be checked here. The author should confirm it, or reword to "each provincial run that publishes".

index, diff and changed files read from file
