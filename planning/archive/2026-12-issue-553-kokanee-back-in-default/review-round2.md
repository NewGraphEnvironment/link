# Code check round 2 for #553 (`git diff 5532336b...HEAD`)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: every H3 under `## Mechanisms` read in prose (all 14); of the standalone rules, "Documentation Staleness", "Do not edit files a long test run is reading" and "Bare `y`, `n`… are booleans in YAML 1.1" read by heading; the Security and Spreadsheets sections not read (nothing in the diff touches them).
- `code-check-r.md`: read by heading for the shapes this diff uses: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree", "CSV whitespace", "`sort()` and `order()` collate by `LC_COLLATE`", "Tests that silently do not run", "A `pkg::` call in a test…", "`read.delim()` quotes by default", "`identical()` on two reader results tests the reader", "`expect_message`…" headings; about 140 headings not read (no tool or shape in the diff).
- `code-check-shell.md`: by heading: "A failed `cd`…", "`a && b || c`…", "`for x in $(cmd | grep … || true)` hides a failing `cmd`", "`pipefail` fails `cmd | head -N | grep -q`", "Paths"; about 85 not read.
- `code-check-spatial.md`: by heading: "bcdata: `filter()` translates the calls inside it", "`sf::st_make_valid()` rewrites geometry that was already valid"; about 130 not read.
- index, diff and changed files read from file.

## What I verified (holds)

- Overlay checksums and `species_modelled.csv` checksum in `config.yaml` equal `shasum -a 256` of the files; `lnk_config_verify()` reports no byte, shape or missing drift for the five `default`-family bundles (database-free, from a detached worktree with a scratch library and `PG*` unset).
- `lnk_vocabulary_resolve()` gives `acc-v10` with unchanged `cut`/`grad`/`flow` for `default`, `default_tuned`, `default_minimal`, `default_parent`, `default_mad`; `bcfishpass` `acc-bcfp-6`; the two `extends: ~` bundles refuse as before.
- Presence copy plus overlay, before and after: exactly 128 cells move (126 KO added, CARP KO removed, KUSR CH added), matching the re-pinned digest's comment.
- Overlay: 262 rows = 120 non-KO adds + 13 blank cells + 129 `ko,t`; non-KO rows byte-unchanged. Tracker: 248 add / 12 remove / 96 keep, none pending; every one of `after/disagreements.csv`'s 95 rows is a `keep` row with the same flag.
- `kokanee_calls.csv`: 126 present, 11 undecided, split 5 / 6 as every write-up says; `km.csv`, `lifts.csv`, `same_seg.csv` and `same_seg_lines.txt` give every number in `kokanee_return_516/README.md`, NEWS and CLAUDE.md (BRID 546.2 (93.2), KUSR 1,337.8, KOTL 1,997.9 (504.7), BT 13 / 5.0 km, WCT 4 / 1.4 km, KO lifts 0/15 and 55/55).
- `ranges_eleven.csv` matches `calls.csv`'s range column for all eleven cells; `scale.txt` matches README, NEWS and `kokanee_presence.md`.
- Round 1's fixes: both `stamp.txt` paths are repo-relative; the task plan's "Decided at the gate" bullets are restored from `0ee6d496`, generalized.

## Findings

- **[severity: security]** planning/active/review-plan.md:10-11, planning/active/task_plan.md:44, planning/active/progress.md:66, planning/active/findings.md:52 — round 1's machine-state fix is partial. These lines still record one machine's state rather than the package's: a named host's installed dependency version in its shared library (review-plan.md:10), the database's health and the disk being nearly full (:11), the count and health of the database containers on a date, with the container listing command and a fallback host (task_plan.md:44), and the database wedging and the container runtime being restarted (progress.md:66, findings.md:52). Round 1 named these places (its line numbers predate the restoration) and the fix generalized some wording but kept the state. Older archives carry the same kind of line, so this is consistency with a pattern the owner's rule says to stop, not a new leak; the remedy is to drop the state and keep the mechanism ("R runs from a library at the fresh floor; the database is checked before each build").
  - **Rule:** none
- **[severity: bug]** planning/active/findings.md:46 — an orphaned `-.` bullet: round 1's edit deleted the free-disk line's text and left the marker and a full stop. It reads as a truncated finding.
  - **Rule:** none
- **[severity: bug]** research/species_presence.md:3 (Status: "the 2026-12-12 check flags 95 cells, all kept") and :121 ("The 2026-12-12 check flags 95 cells, every one decided `keep`") — the only check stamped 2026-12-12 is `presence_check_516/stamp.txt` (15:53 UTC), which flags 223; the 95 come from `presence_check_516/after/`, stamped 2026-12-13 04:17 UTC. The header's own "Verified" list also dates `presence_check_516/after/` 2026-12-12. A reader following the date to the stamp finds 223. Name it as the check after the decisions (`after/`, 2026-12-13 UTC).
  - **Rule:** none
- **[severity: bug]** planning/active/findings.md:42 — "from link's `presence_check_501/measures.csv` (link 0.95.1)": that file's `stamp.txt` reads link 0.89.0 @ `4a3df5ed`, as review-plan.md A2 found and every shipped text (README, CLAUDE.md, task_plan.md) now says. The archived findings will contradict the rest of the record.
  - **Rule:** none
- **[severity: fragile]** data-raw/logs/kokanee_return_516/build.sh:21-24 — `( cd "$D" && … Rscript data-raw/wsg_run_one.R … ) 2>&1 | grep -E "…" || true` discards each build's exit status, so under `set -euo pipefail` a failed or killed group only lacks its `done` line and the loop builds the next one; `compare.R` would then read whatever the scratch schema holds and write `same_seg.csv` from a partial build. This run's `build.log` holds all six `done` lines, so its results stand; a re-run of the script as committed is the exposure. Capture the status (`… > "$log" 2>&1; rc=$?`) and stop on non-zero before grepping.
  - **Rule:** code-check.md "A wrapper's exit is not the work"
- **[severity: bug]** data-raw/logs/kokanee_return_516/README.md:52 — "KOTL took 24.6 min … by its `log` row; `build.log` rounds the first to 24.7": the 24.6 is in no committed artifact (the scratch schemas were dropped), and a value that reads 24.6 to one decimal cannot round to 24.7; the two are different timers (the driver's own clock against the `log` row's start and end). Say that, or quote only `build.log`'s 24.7.
  - **Rule:** none
