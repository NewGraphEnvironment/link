# /code-check branch, round 4 (#553): round 3's fixes, 71c72b00..2c27e454

## Checklist read

- code-check-shell.md, by heading for what `build.sh` uses: two bash 3.2 traps under `set -u`; `if ! cmd; then rc=$?`; a failed `cd` lets every later command run; `a && b || c`; `pipefail` with `head`; `grep -c` exit 1; `mktemp` templates; `&` binding to an `&&` list.
- code-check.md: "A wrapper's exit is not the work", "One fact derived twice", "A proxy is not the property".
- round 3's findings and 72-row enumeration (`review-round3.md`) read in full; diff read from file.

Checked against committed sources, no database:

- `presence_check_516/measures.csv` and `presence_check_542/measures.csv`: both md5 `554af23ae736…`, so the README's byte-identical claim holds; the dropped run id, load date, loader id and "(two changed text)" have no other copy in CLAUDE.md, NEWS.md, RUNBOOK.md, research/, the `_516` logs, `presence_literature_590/` or planning/active (the run id survives only in CLAUDE.md's own older status blocks, about #454 and #566, which are correct there).
- `kokanee_return_516/build.log`: `KOTL done in 24.7 min (persist=zz553_ship)`, `4.8` on main, so progress.md now agrees with the README and CLAUDE.md.
- `wsg_species_presence_check.R:90` is `conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", ...)`; task_plan.md's ref is right, and the `lnk_presence_measures.R` reference without lines is no longer wrong.
- `presence_check_516/after/stamp.txt` (2026-12-13 04:17 UTC, flagged 95) and `after/disagreements.csv` (95 rows): species_presence.md's Status clause now agrees with its body (line 121); no other copy says "2026-12-12 check".
- `build.sh`'s `mk()`: a REFUSE runs `exit 1` inside the command substitution, so `D_MAIN=$(mk …)` returns 1 and the top-level `set -e` stops the script before any build (tested on bash 3.2 and the shell's `bash`: `REFUSE` on stderr, exit 1, nothing after it ran). The REFUSE text goes to stderr, so it is never captured as the directory. A bad ref makes `git rev-parse` fail inside the test, which then refuses: fail-closed.

## Findings

- **[severity: fragile]** data-raw/logs/presence_literature_590/README.md:26 — round 3's NO-SOURCE is reworded, not fixed. "(where the records give a life stage, none is a spawning stage)" is the same universal over the eleven cells' records as "none of the eleven cells holds a spawning record": a spawning record is one whose stage is spawning. `calls.csv`'s `records` column still gives a stage for six cells only (OKAN ST, TESR CM, BEAV/LIAR/LMUS CM "no spawning stage" / "none of a spawning stage", ATLL CH "rearing location") and says nothing about the stages of KUSR CH, SIML ST, TUTR ST, ULRD CH and ULRD CM, and no committed file in `presence_literature_590/` or `presence_check_516/` carries a life stage. Either scope the sentence to what `calls.csv` records ("for the six cells `calls.csv` gives a stage for, none is a spawning stage"), or say the other five were read live from `bcfishobs.observations` and not committed.
  - **Rule:** code-check.md, "One fact derived twice" (the claim and the per-cell evidence it summarises come from two places, and the summary covers members the evidence does not)
- **[severity: fragile]** data-raw/logs/kokanee_return_516/build.sh:14-15 — the new guard checks that a reused worktree's `HEAD` is the ref, which is still a stand-in for "this tree is the ref's tree": a reused `wt_<state>` left with uncommitted or untracked edits passes and builds code the README's sha does not hold, the case the comment says it prevents. Add `[ -z "$(git -C "$d" status --porcelain)" ]` to the reuse condition (refuse otherwise).
  - **Rule:** code-check.md, "A proxy is not the property"
