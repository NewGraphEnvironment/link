# /code-check branch, round 5 (#553): round 4's fixes, 2c27e454..fa920c53 -- data-raw

## Checklist read

- code-check.md: "A wrapper's exit is not the work" and "A proxy is not the property", in full.
- round 4's findings (`review-round4.md`) read in full; diff read from file.

Checked without a database:

- `data-raw/logs/presence_literature_590/README.md:25-26`: the bullet now reads "The records: `presence_check_516/measures.csv` and their life stages in `bcfishobs.observations`." It is a complete list item that names two sources and asserts nothing about them; `presence_check_516/measures.csv` exists. The list it ends (four bullets under **Sources held**) and the **Calls** paragraph after it still read whole. No remaining sentence in lines 1-44 makes a universal claim over the eleven cells' life stages; the per-cell stage statements are now only in `calls.csv` and the table's "why" column (e.g. ATLL CH "one 1977 rearing record"), which round 4 did not dispute.
- `data-raw/logs/kokanee_return_516/build.sh` `mk()`, extracted verbatim into a scratch repo (`set -euo pipefail`, called as `D_MAIN=$(mk main "$MAIN")`), run under `/bin/bash` 3.2 and the shell's `bash`:
  - missing worktree: created, path returned, rc 0, script continues;
  - reused, clean, at the ref: reused, rc 0;
  - reused at another ref: `REFUSE: … is not at …` on stderr, rc 1, nothing after the assignment ran;
  - reused at the ref with an untracked file: `REFUSE: … has uncommitted changes`, rc 1, nothing after ran (a modified tracked file is the same `status --porcelain` test);
  - unknown ref: `git rev-parse` fails inside the comparison, which then refuses, rc 1 (fail-closed).
  The REFUSE text goes to stderr, so it is never captured as the directory. `status --porcelain` omits ignored files; none of `.gitignore`'s or `info/exclude`'s paths is read by `load_all()` or `wsg_run_one.R`, so that gap does not reach the build. Lines 21-33 are unchanged from round 4, where the per-build exit status and log were checked.

## Clean
