# Backlog move 50: a built package out of the repository, and the access research re-read (link#664)

## Outcome

The tracked `link_0.48.0.tar.gz` (7,396,008 bytes) is removed and `link_*.tar.gz` is ignored (link#660); the
file stays in git history. `research/access_columns.md` was re-read against the code and the persisted schemas
(link#658): the schemas measured are settled where a group has a run log, the tolerance it expected from fresh
was closed as not planned, grayling and kokanee lift at two records, and `default` marks kokanee in 129 groups.
The same stale statements were corrected in `RUNBOOK.md`, `CLAUDE.md` and other research files. No R code under
`R/` changed. The review ran six rounds: the corrections were made file by file and wording by wording, so
copies of a changed fact under another topic kept surviving, and one note retired a validator refusal because a
table existed when the refusal is about a missing column (`review-round1.md` to `review-round6.md`).

## Measurement

Read 2026-12-24 in the local database and through the build's own lift step; the verdicts are in
[`research/access_columns.md`](../../../research/access_columns.md).

- Settled groups: `fresh_default` 241 of 241 (7 of them with no habitat rows to gate), `fresh_default_minimal`
  241 of 241, `fresh_default_mad` 19 of 19, `fresh_default_parent` 4 of 4, `fresh` 12 of 217 with the other 205
  unknown. No row in a settled group is `accessible` where `access_<sp>` = 0.
- Lifts at `default`'s rules now: the grayling falls in UKEC lifts on 3 records, the three KOTL grayling
  barriers stay (0 counting records), and the three Peace kokanee barriers lift (172 to 244 records).

## Evidence

`data-raw/logs/access_columns_658/`

Closed by: the pull request for branch 664-backlog-move-50-a-built-package-out-of-t
