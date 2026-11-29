# Task: Gates before a floodplain item pins a habitat build: run_uid, dirty trees, versioning, public read (#334)

**If done:** before a published floodplain item pins a habitat build, PUBLISH refuses builds that cannot be
named or reproduced, `habitat/` keeps history, and opening it to the public is a reviewed config change.
**If never:** a consumer can record a build that has no `run_uid`, was built from a dirty tree, or has since
been overwritten in place.

PR #496 (0.85.0) landed the refusals, versioning and the streams digest. What is left is the public read:
one prefix in fresh-bc's bucket policy (an infrastructure change), `s3:GetObjectVersion` for readers of the
versions a manifest names, and the owner's word that the account's budget and anomaly alerts are in place.

## Decided at the gate

No plan gate in this pane: a park dispatched by a running coordinator (the coordinator's plan gate decides
at the resume). A Plan review ran before the baseline (`review-plan.md`); its corrections are folded in.
Decisions made while planning, mechanism only:

- **Old versions under `habitat/` expire 30 days after they are superseded.** The bucket carries
  `noncurrent-30d-habitat` (prefix `habitat/`, `NoncurrentVersionExpiration` 30 days, `Enabled`), read live
  on 2026-11-28. It is a time rule, not the keep-the-last-N count the issue asked for, and it covers the
  manifest's own old versions too, so a build pinned by a manifest can be fetched from the bucket for at
  least 30 days after the next republish and not reliably after. Whether that is enough history is Open
  decision 3; Phase 1 only makes the text say what the bucket does today (expiry is asynchronous, so "at
  least 30 days"). The issue's "the listing grows with every publish" is stale either way: the listing is
  bounded.
- **No link code is needed for the read itself** (review-confirmed): a manifest read over https gives https
  hrefs (`.lnk_manifest_base`), `.lnk_fetch_file()` reads `https://` with `?versionId=`, every fetch path
  (`lnk_db_load()`, `lnk_downstream_files()`'s dependency map, `lnk_downstream_load()`'s per-group parts)
  goes through `.lnk_part_fetch()`, whose `tryCatch(error =)` falls back to the current object on any error
  from the versioned read, and `aws` is called only for an `s3://` src. Missing: a test of the https
  version URL and the fallback (none runs in CI today), and an end-to-end read with no credentials.
- **Two pull requests, not one.** Phase 1 (docs and the test) ships as its own PR whatever the decisions
  say, so it does not wait on an infrastructure apply. Under decision 1(b), Phases 2 and 3 are a second PR
  after the owner's `tofu apply`, carrying `Closes #334`.
- **The infrastructure change follows the earlier public-prefix precedent:** an issue and PR in the
  infrastructure repository, `tofu plan` run here and checked to change only fresh-bc's policy, and the
  owner runs `tofu apply`. Link's public text names that repository only as "the infrastructure
  repository".
- **Release size:** docs and one test, so `Bump: patch` for the first PR.

## Open decisions

1. **Open `habitat/` now, or wait.** On 2026-11-22 the owner judged the public read not ready: it waits on
   account-wide S3 cost guardrails (budget and anomaly alerts, tested), which the infrastructure
   repository's issue for them still lists as open on 2026-11-28. Cost of opening: anonymous egress past
   the account's free tier, plus Standard-IA retrieval fees, because the bucket-wide
   `transition-to-standard-ia` rule moves current objects of 128 KB and up (every habitat part) to
   Standard-IA after 30 days. (a) Wait (recommended unless the guardrails have landed): build Phase 1 only;
   #334 stays open on the public read. (b) Go now: Phase 1's PR, then Phases 2 and 3 as a second PR that
   closes #334.
2. **Which readers may name a version.** The public statement grants only `s3:GetObject`, so an anonymous
   reader cannot read the versions a manifest names; it falls back to the current object, which the md5
   refuses once a republish changes the part. (a) Grant `s3:GetObjectVersion` on `habitat/` only, as a
   second statement from a new optional module variable (recommended: no other prefix changes exposure).
   (b) Grant it on every public prefix (every public prefix then serves its noncurrent versions while they
   are kept). (c) Grant neither: anonymous readers read the current tree only. And the scoped IAM readers
   the issue names: grant them `s3:GetObjectVersion` too (list which exist first), or leave them on the
   fallback. Only matters under 1(b).
3. **How much history `habitat/` keeps.** The issue asks that `habitat/` keep history so a floodplain item
   can pin a build. Today a superseded build is fetchable for about 30 days after the next republish (the
   scheduled provincial run republishes). (a) Accept 30 days and say in the docs that a consumer pinning a
   build keeps its own copy of the parts it relies on (recommended while no floodplain item pins one yet).
   (b) Ask the infrastructure repository for a true keep-the-last-N (`NewerNoncurrentVersions`) or a longer
   window under `habitat/`, accepting the storage cost.

## Phase 1: The text matches the bucket, and the https version read is tested (PR 1, whatever the decisions)

- [ ] Before editing, read the owner's answers in #334's body (its last `### Answered at the plan gate`
      subsection), record them under "Decided at the gate", and move them out of `## Open decisions`
- [ ] Re-read the lifecycle rules live (`aws s3api get-bucket-lifecycle-configuration --bucket fresh-bc`),
      record `noncurrent-30d-habitat` and `transition-to-standard-ia` in `findings.md`; if either is gone or
      changed, stop and write what changed under `## Open decisions`
- [ ] RUNBOOK §6d "Versions (#334)": replace "That listing grows with every publish until a rule keeps the
      last N versions", "even after a republish" and "How many versions to keep (a lifecycle rule) is the
      bucket owner's call" with the measured behaviour: noncurrent versions under `habitat/` (the
      manifest's included) expire at least 30 days after they are superseded, so the per-group listing is
      bounded, and a reader pinned to an older manifest reads its parts for at least 30 days after the
      republish that replaced them; past that the versioned read fails and the fallback reads the current
      object, which the md5 refuses unless the part's content is unchanged (a part deleted as stale at the
      republish fails outright). Under decision 3(a), add that a consumer pinning a build keeps its own copy
- [ ] The same 30-day clause in the roxygen that promises a pinned read: `R/lnk_catalog.R` `@return`
      (`version_id`), `R/lnk_db_load.R` (the `version_id` sentence, lines 13-14), `R/lnk_downstream.R`
      (`version_id`, lines 41-42); `devtools::document()`
- [ ] Test in `tests/testthat/test-lnk_catalog.R` (no DB, so it runs in CI; `test-lnk_db_load.R` skips
      without Postgres): call `.lnk_part_fetch()` on a tempfile fixture part (real bytes and md5, an
      `https://` href, `version_id = "a+b/c="`, `cache_dir` a `withr::local_tempdir()`), with `GET`,
      `status_code` and `write_disk` mocked (`.package = "httr"`, `write_disk = function(path, overwrite)
      path`, `fake_response()` copied from `test-lnk_artifact.R:59` or moved to a helper). The versioned URL
      answers 404, the bare URL writes the fixture and answers 200. Assert the exact URL
      `<href>?versionId=a%2Bb%2Fc%3D`, the order (versioned, then bare), `expect_message("not readable")`,
      and the returned path's md5; a second case where the fallback's bytes differ errors with
      "does not match". Mutation: drop the `URLencode()` and the URL assert goes red; drop the `tryCatch`
      and the fallback case goes red
- [ ] Edit #334's body: the "One related cost" paragraph (the listing is bounded by the 30-day rule) and
      the History bullet's "A keep-the-last-N lifecycle rule is the bucket owner's call" (what exists, and
      decision 3)
- [ ] NEWS bullet (no version change; `Bump: patch` in the PR body); `/code-check branch`;
      `/planning-archive` only under decision 1(a), then `/gh-pr-push` with #334 staying open on the public
      read (under 1(b) keep the PWF open across both PRs, or archive and start Phase 2 from a fresh branch)

## Phase 2: Open the prefix (only on decision 1(b))

- [ ] In the infrastructure repository, an issue and a branch: add `"habitat"` to fresh-bc's
      `public_read_prefixes`; under decision 2(a), a `public_read_version_prefixes` variable (default empty)
      adding a statement Sid `PublicReadVersionPrefixes`, Effect Allow, Principal `*`, Action
      `s3:GetObjectVersion`, Resource one `arn:aws:s3:::<bucket>/<prefix>/*` per prefix (the slash, as the
      existing statement has), set to `["habitat"]` for fresh-bc (under 2(b), the action added to the
      existing statement; 2(c), nothing); the scoped readers per decision 2
- [ ] `tofu plan`: the only change is fresh-bc's bucket policy (and any scoped readers decision 2 named);
      hand the owner the bare `tofu apply`
- [ ] After the apply: anonymous `curl -sI` of `habitat/fwa/v1/manifest.json` answers 200 and carries
      `x-amz-version-id`; `fwapg/dumps/` still answers 403; under 2(a) or 2(b), an anonymous GET of one part
      with `?versionId=<its x-amz-version-id>` answers 200, and under 2(a) the same on a public
      non-`habitat/` object, with that object's real id, answers 403

## Phase 3: Read it with no credentials (only on decision 1(b))

- [ ] With `aws` off PATH and `env -u AWS_PROFILE -u AWS_DEFAULT_PROFILE -u AWS_ACCESS_KEY_ID
      -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN AWS_CONFIG_FILE=/dev/null
      AWS_SHARED_CREDENTIALS_FILE=/dev/null`, and `cache_dir` a fresh tempdir on every call (a cached part
      is returned before any fetch): `lnk_catalog("https://fresh-bc.s3.amazonaws.com/habitat/fwa/v1/manifest.json")`;
      `lnk_db_load()` of one small part into a scratch table on local fwapg (`table = "scratch_334.fwa_v1_segment"`,
      dropped after; the loader's SQL is Postgres-only); `lnk_downstream_files()` + `lnk_downstream_load()`
      for one small group into a scratch persist schema (set through `cfg$pipeline$schema`, dropped after).
      Capture messages: none says "not readable" under 2(a)/(b), and one does under 2(c)
- [ ] Commit the evidence under `data-raw/logs/public_read_334/` (commands, outputs, `date -u`)
- [ ] RUNBOOK §6d: replace "**Not yet:** public read (#334, …)" with the public URL, who can read which
      versions, and how a public reader pins a manifest (record the GET's `x-amz-version-id`, or keep a
      local copy: `list-object-versions` needs `s3:ListBucketVersions`, which no public statement grants;
      `lnk_catalog()` of a `manifest.json?versionId=` URL is untested and not offered); `lnk_catalog()`'s
      example gains the https form; CLAUDE.md's owed lines for the public read go (lines 116, 189)
- [ ] NEWS bullet, CLAUDE.md status block, `/code-check branch`, `/planning-archive`, `/gh-pr-push` with
      `Closes #334`

## Owed at the end (reported, done after merge)

- [ ] Under decision 1(a): the public read (Phases 2 and 3) once the owner says the cost guardrails are in;
      #334 stays open on it
- [ ] Under decision 3(b): the retention change in the infrastructure repository
- [ ] The pre-run gate runs again before the next provincial run (`R/` changed; already owed from earlier
      releases)

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: Phase 1's test proves the https version URL and the fallback by mutation, in CI; the docs
claims are read against the live lifecycle rules. Phases 2 and 3 are proved by anonymous requests and a
credential-free, cache-free load, with the 403s that show nothing else opened.
