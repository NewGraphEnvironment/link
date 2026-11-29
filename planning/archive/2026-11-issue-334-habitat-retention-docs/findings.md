# Findings — Gates before a floodplain item pins a habitat build: run_uid, dirty trees, versioning, public read (#334)

## Issue context

See the issue body (#334): PR #496 (0.85.0) landed the `run_uid`, dirty-tree and thresholds refusals,
versioning with per-part `VersionId` in the manifest, and `log.streams_md5`. Move 14 (#499) kept the public
read open on the owner's word (2026-11-22): an infrastructure change (one `public_read_prefixes` entry for
fresh-bc and a tofu apply, plus `s3:GetObjectVersion` for every reader) that waits on the account's budget
and anomaly alerts. No comments ask for anything (one claim comment).

## Exploration, 2026-11-28

- **Lifecycle, live:** `aws s3api get-bucket-lifecycle-configuration --bucket fresh-bc` returns
  `noncurrent-30d-habitat` (prefix `habitat/`, NoncurrentDays 30, Enabled). The infrastructure
  repository's config adds it for the scheduled provincial publish. So the keep-the-last-N rule the issue
  and RUNBOOK §6d wait for exists, as a 30-day noncurrent expiry.
- **Anonymous read, live:** `curl -sI https://fresh-bc.s3.amazonaws.com/habitat/fwa/v1/manifest.json` →
  `HTTP/1.1 403 Forbidden`.
- **The bucket policy module** grants a prefix-scoped public statement with `Action = "s3:GetObject"`
  only; fresh-bc's prefixes today: bcfishpass, bcgw, fwapg/extras, discharge, fdis, knowledge and six
  other open table prefixes. Adding `s3:GetObjectVersion` to that statement would serve every public prefix's
  noncurrent versions.
- **Readers:** `R/lnk_catalog.R` `.lnk_fetch_file()` reads `https://` with `?versionId=` (URL-encoded);
  `R/lnk_db_load.R` `.lnk_part_fetch()` wraps the versioned read in `tryCatch(error =)` and falls back to
  the current object, the md5 deciding (`test-lnk_db_load.R` covers the fallback's message). No test
  exercises the https version URL itself.
- **Cost guardrails:** the infrastructure repository's account-wide S3 cost-guardrail issue is open
  (updated 2026-10-29); a CloudFront issue there would make public egress cheaper. Neither is link work.
- **Track:** #334 is a member of the Wedzin Kwa webmap track, ahead of #335 (PMTiles webmap of published
  habitat).

## Resume, 2026-11-29 UTC (the plan gate's answers: 1a, 2a, 3a)

- **Lifecycle re-read live** (`aws s3api get-bucket-lifecycle-configuration --bucket fresh-bc`):
  `noncurrent-30d-habitat` (prefix `habitat/`, `NoncurrentVersionExpiration` 30 days, Enabled) and
  `transition-to-standard-ia` (prefix `""`, 30 days to STANDARD_IA, `TransitionDefaultMinimumObjectSize`
  `all_storage_classes_128K`) both unchanged since the plan. Also present and bucket-wide:
  `abort-incomplete-multipart-7d`, `expired-object-delete-markers`.
- No plan file moved on origin/main between the park (8e5facf) and the resume: the plan stood.
- **The https version read is tested in CI** (`test-lnk_catalog.R`, no database): the versioned URL is
  `<href>?versionId=a%2Bb%2Fc%3D`, read before the bare URL; the fallback's bytes must match the md5.
  Mutations, 2026-11-28: dropping `URLencode()` fails the URL assert (1 failure); dropping the `tryCatch`
  in `.lnk_part_fetch()` fails both cases (2 failures). `fake_response()` moved to `helper-http.R`.
- **Full suite, 2026-11-29 UTC:** `[ FAIL 1 | WARN 7 | SKIP 4 | PASS 6966 ]`. The one error,
  `test-lnk_gradient_parent.R:56` ("crate_registry.csv not found in installed package"), was crate being
  reinstalled under the run by another session: the file is present afterwards and the file re-run
  passes 90 of 90. Not this branch (its R/ change is roxygen only).
- **Lint:** compared per file, linter and line against origin/main for the six touched files; the branch
  adds only `object_usage_linter` notes for `local_mocked_bindings` and the helper `fake_response`
  (lintr cannot see testthat or helpers), the same kind the other test files carry.
