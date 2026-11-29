## Outcome

The first of #334's two pull requests: the docs and a test, while the public read waits. The owner
answered the plan's three decisions in #334 on 2026-11-29 UTC: wait for the account's cost guardrails
before opening `habitat/` (1a), grant `s3:GetObjectVersion` on `habitat/` only when it opens (2a), and
accept the bucket's 30-day noncurrent window (3a). The fact the work turned on: the keep-the-last-N rule
the issue and RUNBOOK waited for already existed as a time rule, `noncurrent-30d-habitat`, so the docs
promised a pinned read "even after a republish" that the bucket keeps for only about 30 days. RUNBOOK §6d,
the help for `lnk_catalog()`, `lnk_db_load()` and `lnk_downstream_files()`, NEWS and #334's body now say
how long a superseded version is readable, what the fallback does after that, and that a consumer pinning
a build for longer keeps its own copy. A test in `test-lnk_catalog.R` covers the pinned https read and
its fallback with no database, so CI now runs it. #334 stays open on the public read (Phases 2 and 3 of
the archived plan). The review ran five rounds. Rounds 1 and 2 each wrote a wrong claim about which
objects the Standard-IA rule reaches, because the claims came from a picture of the export's part
families instead of a listing of the objects. The sentence was cut to the one family checked object by
object, and the loop ended on an enumeration of the 45 claims the diff makes.

## Measurement

- Lifecycle, read live 2026-11-29 UTC: `noncurrent-30d-habitat` (prefix `habitat/`, 30 days, Enabled), and
  `transition-to-standard-ia` (bucket-wide, 30 days, minimum size 128 KB).
- `habitat/` objects at or above 128 KB, by directory (1,345 objects): segment 108/108, barriers
  214/241, barrier_overrides 0/241, provenance 0/726, dependencies 0/1, manifest 1/1, inputs 2/2,
  config 5/25. So every segment part moves to Standard-IA after 30 days. Round 1's "every habitat part"
  and round 2's "barrier parts mostly stay" were both wrong.
- Mutations: dropping `URLencode()` fails the URL assert (1 failure). Dropping the `tryCatch` in
  `.lnk_part_fetch()` fails both https cases (2 failures).
- Full suite `[ FAIL 1 | WARN 7 | SKIP 4 | PASS 6966 ]`. The one error came from crate being reinstalled
  during the run; the file passes 90 of 90 on re-run.

## Owed

- Under decision 1(a): the public read (Phases 2 and 3) once the owner says the cost guardrails are in;
  #334 stays open on it
- The pre-run gate runs again before the next provincial run (`R/` changed; already owed from earlier
  releases)

Closed by: the pull request for branch 334-gates-before-a-floodplain-item-pins-a-ha
