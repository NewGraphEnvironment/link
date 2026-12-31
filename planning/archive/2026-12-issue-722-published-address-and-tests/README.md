## Outcome

Backlog move 55 landed its three batches. link's anonymous reads of the published bcfishpass files and of the flow manifest go to `https://fresh-bc.data.a11s.one/` (#720), in five places, with a test that holds the two sync scripts to the package default. The legs tests take their order from what the stubs leave instead of from sleeps (#707), and the segment-gap fallback is tested on any database through a stand-in function (#715). `RUNBOOK.md` names `habitat/fwa/v1/` as what a public read grant should cover (#718), and `CLAUDE.md` says a move of the `gq` tag moves fresh's too (#719). The change to `R/lnk_log.R` voids the pre-run gate's record, so it merges before move 17's gate or after its runs; move 17 was still parked when this was archived.

What review caught: the first rewrite of one legs test passed a broken library that the old test had failed, and a further second on one stub leg restored it; a sentence in `RUNBOOK.md` described a later copy of a proof script as though it existed.

## Measurement

- Full suite (`data-raw/source_tests_run.R`, at `013e3a5d`): 2011 tests, 0 failed, 0 errors, 5 skipped. Two of the skips have reasons the script does not list, both from the checkout and database it ran against, so it exited non-zero there; the pull request's `source-tests` job is the run that counts.
- Legs tests before: a 6 s delay in the consolidate stub failed 4 assertions. After: 85 expectations pass in about 30 s, with the same delay (about 3 min), and with twice as many busy loops running as the machine has cores. Six broken copies of `study_area_legs.sh` each fail a paired test.
- Published files read at the new address: `log.json` and the 14 copies are byte for byte what the S3 address serves. `habitat/fwa/v1/manifest.json` and the two review receipts answer 403 to an anonymous read at both addresses, `bcfishpass/log.json` 200.
- Lint on the changed R files: 122 lints against 129 before, none new but the object-name lint on a line whose value changed.

The wrong turns, and each proof, are in `findings.md`.

Closed by: the pull request for branch 722-backlog-move-55-published-files-at-their
