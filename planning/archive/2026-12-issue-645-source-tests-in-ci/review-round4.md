## Checklist read
index, diff and changed files read from file

## Clean
No issues found.

Checked the only non-planning change since f14a7995, the three added header-comment lines in `.github/workflows/R-CMD-check.yaml`:

- **"13.0 to 15.9 over four runs, the last 15.9"** is supported. Minutes from `started_at` to `completed_at` of source-tests on the runs listed: 50583773810 13.0, 50585060358 14.3, 50586350690 15.8 (proof, failed), 50587799141 12.8 (proof, failed), 50588921808 14.6, 50589395367 15.9. The four passing runs span 13.0 to 15.9, and the last run is 15.9. Which four count is the author's call. Counting all six, the range would be 12.8 to 15.9.
- **"about 8 for the shared check"** is supported. The shared job took 6.8, 8.6, 9.2, 8.6, 6.5 and 7.9 minutes on the same runs. The mean is 7.9 over all six, 7.4 over the four passing runs.
- **"runs beside it"** is true. Neither job has `needs:`, and the start times are within a second of each other in every run.
- **"on the pull request that added it"** is true. Both the first and the last run are `pull_request` events on branch 645-backlog-move-46-tests-that-need-the-sour.
- **"its own job, not an input of the shared workflow"** matches the file. `R-CMD-check` is a bare `uses:` of the shared workflow, and `source-tests` is a separate job.

Nothing else in the workflow contradicts the comment. Its other statements (advisory, full-history checkout, no PG* variable) match the job's steps.
