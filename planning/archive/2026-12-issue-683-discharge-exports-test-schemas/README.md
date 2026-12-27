# Filled-discharge exports, test schemas named per run, remote drops that report failure (#683)

## Outcome

Backlog move 52, batches 69 to 71. An export of a bundle that fills discharge reads each group's filled discharge once, into a temp table every species joins, and runs that query with nested loops off (#681); the rows are identical and a bundle that does not fill keeps its SQL. The live tests that made a schema under a fixed name take it from `local_test_schema()`, named for the run, and `test-schema_names.R` refuses a fixed name in live code (#676). `data-raw/state_clean.sh` judges each remote drop and reload by the status the remote shell prints, names each failure by host and exits 1 (#677); while it was reviewed it also came to refuse a cloud host named by hand that has no address, and a list option that is empty, malformed, spread over lines or given twice. What was learned: a check that recognises shapes misses the next one, so the refusing test is itself tested by making every per-run name fixed in turn; a random draw is not a name of the run's own once any test sets a seed; and `withr::defer()` is lost to a later `on.exit()` without `add = TRUE`. No token, bundle or persisted value moves.

## Measurement

- **Exports:** 36 of 36 group and species row sets identical before and after. On a group the statistics lack (23,859 segments) the old query passed a 60 s limit; now 1.4 to 1.6 s a species. The temp table alone left it at 36.4 and 35.3 s, so the nested loops are off for that query.
- **Two suites at once:** the 57 live test files, run twice side by side, 5,242 expectations each and 0 failures; later the 59 files that name a database, each twice at once with a random seed set first, 0 failures and no schema of the run's own made by both sides (164 on each).
- **Whole suite:** 8,592 expectations before the branch, 8,945 at `27ca1ec1`, 0 failures and the same 10 skips. After it only `test-schema_names.R` changed (165 expectations, 0 failures).
- **Proof that the tests fail when they should:** the script before the branch fails 23 of its expectations, and before review round 5's fix 68.
- **Review:** six rounds: 7, 1, 2, 2, 1 and 1 findings, all fixed. Rounds 2 to 6 each found a defect in a line an earlier round had changed, so the loop ended on an enumeration: 48 option states and 11 calls that draw or read a clock. No reviewer read the last fix, a narrowed rule in the refusing test; its cases and the enumeration test check it.

## Evidence

`data-raw/logs/export_discharge_681/`

## Owed

- `fresh_default_tuned` is no longer needed by this proof; dropping it stays on the owner's word
- Show the owner a drafted issue: the clean-up script's closing check prints blank counts for a remote host, since the query's words are joined on the way and the remote shell refuses its parentheses

Closed by: the pull request for branch 683-backlog-move-52-filled-discharge-exports
