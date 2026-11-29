# Plan review for #334 (2026-11-29, Plan agent, before the baseline)

Blockers raised: 1
Owner forks: 2

Each finding was probed against the code or the bucket before it was folded in.

1. **Assumption / owner fork.** `noncurrent-30d-habitat` is a time rule, not the keep-the-last-N count;
   it covers the manifest's old versions too, so a pinned build is fetchable for about 30 days after the
   next republish. Verdict: confirmed; written as Open decision 3, and Phase 1 states the behaviour
   without calling it the rule the issue asked for.
2. **Gap.** "The md5 refuses it" is not always true: an unchanged part passes, a deleted part fails
   outright. Verdict: confirmed; Phase 1's RUNBOOK text says both.
3. **Gap.** The pinned-read promise without the limit also sits in `R/lnk_db_load.R:13-14`,
   `R/lnk_downstream.R:41-42`, RUNBOOK "even after a republish", and the issue's History bullet.
   Verdict: confirmed; all listed in Phase 1.
4. **Acceptance.** Every test in `test-lnk_db_load.R` calls `skip_if_no_db()` (9 of 9), and CI has no
   Postgres, so the test belongs in `test-lnk_catalog.R` calling `.lnk_part_fetch()` directly. Verdict:
   confirmed; folded.
5. **Acceptance.** The encoding mutation goes red only with an id holding reserved characters. Verdict:
   folded (`"a+b/c="`).
6. **Blocker.** `lnk_db_load()` writes Postgres-only SQL (`= ANY($1)` with a `{...}` literal, `ANALYZE`),
   so "a scratch duckdb" in Phase 3 fails. Verdict: confirmed (`R/lnk_db_load.R:117-119`, `:166`);
   Phase 3 loads into a scratch table on local fwapg.
7. **Acceptance.** A cached part is returned before any fetch, so Phase 3 could pass with no request.
   Verdict: folded (fresh `cache_dir`, `aws` off PATH, two more env vars, message assertions).
8. **Gap.** An anonymous client takes version ids from `x-amz-version-id`; the 2(a) statement's shape and
   its Resource slash. Verdict: folded into Phase 2.
9. **Gap.** A public reader cannot pin through `list-object-versions`. Verdict: folded into Phase 3's
   RUNBOOK text; the `?versionId=` manifest URL is not offered.
10. **Gap / owner fork.** The issue names scoped IAM readers too. Verdict: added to Open decision 2.
11. **Gap.** `transition-to-standard-ia` (bucket-wide, 30 days, 128 KB and up) adds retrieval fees to
    public reads. Verdict: confirmed live; named in Open decision 1.
12. **Ordering.** Phase 3 waits on the owner's apply mid-branch. Verdict: folded as two PRs (Phase 1 alone,
    then Phases 2-3 closing #334).
13. **Assumption, minor.** A 403 does not show the answering region. Verdict: sentence dropped.
14. **Open decisions check.** 1 and 2 are real forks; retention added as 3. Verdict: folded.

## Files the plan names

RUNBOOK.md
R/lnk_catalog.R
R/lnk_db_load.R
R/lnk_downstream.R
man/lnk_catalog.Rd
man/lnk_db_load.Rd
man/lnk_downstream_files.Rd
tests/testthat/test-lnk_catalog.R
tests/testthat/test-lnk_artifact.R
tests/testthat/test-lnk_db_load.R
tests/testthat/test-lnk_downstream.R
NEWS.md
CLAUDE.md
data-raw/logs/public_read_334/
