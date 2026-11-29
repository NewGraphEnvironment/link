# Code-check round 1 (#334, branch diff against origin/main at 8e5facf9)

## Checklist read

- **code-check.md**: prose of every H3 under `## Mechanisms` (table rows skipped), read in full for
  "A guard that fails toward pass" and "A fixture that cannot reach the failure mode", skimmed for the
  rest; also "A guard's scope, escape hatches, and remedies" and "Documentation Staleness". The other
  stand-alone rules, Security, and Spreadsheets and PDFs were not read (about 25 headings).
- **code-check-r.md**: "`expect_message(expr, regexp)` checks only the FIRST condition, so a progress
  line hides the message under test", "A `function(...)` mock hides arguments the real callee no longer
  accepts", "testthat 3e `expect_message()` returns the condition, not the expression's value",
  "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one". Index lines for
  "Tests that silently do not run" and "`tempfile()` lives in the session tempdir…" checked against the
  diff; neither applies. About 175 headings not read.
- **code-check-shell.md**: none read in full (the diff has no shell); index only. 0 of about 120 read.
- **code-check-spatial.md**: none read in full (no spatial code); index only. 0 of about 130 read.

## Findings

- **[severity: fragile]** RUNBOOK.md:1678-1680 (the "How long a version is kept" paragraph) and the
  same sentence's claim that the Standard-IA transition covers "every habitat part" — false as written.
  The rule's 128 KB minimum (`TransitionDefaultMinimumObjectSize: all_storage_classes_128K`, confirmed in
  the lifecycle file) leaves the small per-group parts in Standard. A read-only
  `aws s3api list-objects-v2 --bucket fresh-bc --prefix habitat/fwa/v1/` on 2026-11-29 gives 1,015 of 1,345
  objects under 128 KB: all 241 `barrier_overrides/` parts (largest 8.7 KB), 27 of the `barriers/` parts,
  and the `dependencies/` map (3.8 KB), besides config and provenance files. Only the segment parts (and
  most barrier parts) are all at or above 128 KB. Since the paragraph's point is that a read of a part
  bills a retrieval fee, "every habitat part" overstates it; "every segment part" (or "the segment parts
  and most barrier parts") is what the bucket holds.
  - **Rule:** none

Everything else checked out:

- `noncurrent-30d-habitat` (prefix `habitat/`, `NoncurrentDays` 30, Enabled) matches the RUNBOOK, the
  manifest key sits under the prefix, "at least 30 days … not reliably after" matches S3's asynchronous
  expiry, and `expired-object-delete-markers` makes a stale-deleted part 404 once its last noncurrent
  version expires ("fails outright").
- The roxygen and NEWS sentences match `.lnk_part_fetch()`: the versioned read is tried first, any error
  (https 4xx or a non-zero `aws` exit in `.lnk_s3_cp()`) falls back to the current object, and the size
  and md5 check decides. The dependency map goes through the same path (`R/lnk_downstream.R:84`).
- The tests reach the claimed behaviour: the encoded `?versionId=a%2Bb%2Fc%3D` URL (fails if
  `reserved = TRUE` or `URLencode()` is dropped), the order versioned-then-bare (fails if reversed or
  the `tryCatch` is removed), and a same-size, different-bytes fallback refused by md5 alone (fails if
  the md5 check is dropped). The `GET` mock's positional second argument receives the mocked
  `write_disk()` result; the only message emitted is the "not readable" one, so `expect_message()`
  matches it; the value is assigned inside the call. `fake_response()` moved to a helper and its only
  other user is `test-lnk_artifact.R`. No top-level skip in `test-lnk_catalog.R`, and these two tests
  need neither duckdb nor a database, so CI runs them.

index, diff and changed files read from file
