# Build a watershed group once more when a stuck statement is cancelled at the bound (#745)

## Outcome

A run now builds a group a second time, at once, in a new R process and a new database session, when its first try was cancelled by the statement bound, and only then. `wsg_run_one.R` says so with exit status 75, and one loop, `data-raw/wsg_run_bucket.sh`, serves the dispatcher, the cloud hosts and the workers. The summary names every group whose first try was stopped, and a group stopped twice fails as it did before. Three runs on real groups prove it, the last one with the first try cancelled part way through saving its rows.

What was learned: a cancelled statement has four fates, not one (caught in silence, caught with a warning, raised inside the script's handler, raised outside it), and a group can now have two builds in a run, with a log row for none, one or both. Nearly every review finding was a sentence written for the single case, several of them inside an earlier round's fix, so the review ended on a list of every claim rather than on a quiet round.

## Measurement

- **Stuck on the first try alone:** cancelled after 2.0 min at a 2 minute bound, built on the second try in 1.1 min; the run complete, exit 0.
- **Stuck on both tries:** two tries, no third; the other group still built; INCOMPLETE, exit 1, the group named. The one sample file holds both backend pids.
- **Cancelled while saving:** the first try replaced 4 of the 12 tables that hold rows for the group and left 8. After the second try all 19 tables match a clean build and no other group's rows moved. So a second try needs no cleaning up between.
- **Tests:** the whole suite against the database, six files at a time in 8 minutes: 120 files, 2,060 tests, 0 failed, 5 skipped, 11,832 expectations passed.
- **Review:** four rounds. Round 3 walked 97 claims and 22 readers of the logs, round 4 the 85 sentences, numbers, boxes and code lines changed after it.
- **Wrong turns:** the plan for the pin on `recompute_landed` left out an older closed row behind an open one, and breaking the code showed it. The report first blamed the bound for a group that had finished on its second try on a host that was not consolidated; a review round found it.

## Evidence

`data-raw/logs/statement_retry_745/`, its README first. The mechanics are in `RUNBOOK.md`, "A stuck group is built once more". The review is in `review-round1.md` to `review-round4.md` here.

## Owed

- Run the pre-run gate again before the next provincial run (its record is void once this merges)
- Tell the session holding #502 that this has merged, since its later runs wait for it, and that a parent
  table built afterwards needs both of its networks built on the same side of this merge

Closed by: the pull request for branch 745-try-a-watershed-group-once-more-when-a-s
