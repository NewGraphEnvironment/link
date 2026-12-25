## Checklist read

- `code-check-python.md`: in full.
- `code-check-shell.md`: "`gh` CLI"; 76 headings not read, the diff holding no shell of its own beyond the pasted resume block.
- `code-check-r.md`: none of 138; the diff holds no R.
- `code-check-spatial.md`: none of 103; the diff holds no spatial code.
- `code-check.md`: the prose of all 14 headings under Mechanisms, "A preview flag is only safe if it previews", "Documentation Staleness"; 23 not read.
- Older passes' text in `planning/backlog.md` was read only where the diff touches it or contradicts it.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:1545-1547 (batch 67, "Done when"; the same words in the body of #674, and in planning/active/findings.md and planning/active/task_plan.md) — the presence-check run is given with `--seed-tracker` and `--evidence=data-raw/logs/presence_check_402/evidence` and no `--out`. Run as written, it overwrites the first run's committed record.
  - **Evidence:** `data-raw/wsg_species_presence_check.R:64` sets `dir_out <- arg("out", file.path("data-raw", "logs", "presence_check_402"))`, and the script writes `disagreements.csv`, `cells.csv`, `groups.csv`, `summary.csv`, `measures.csv`, `recall.csv` and `stamp.txt` there. All seven are tracked in `data-raw/logs/presence_check_402/`, and `research/species_presence.md` rests its dated 2026-10-31 figures on them (351 flagged cells, `summary.csv`, `recall.csv`). `--evidence` defaults to `<out>/evidence`, so it is needed only when `--out` is given: the line names the dependent flag and not the one it depends on. The two earlier seeded runs both passed `--out` (`data-raw/logs/presence_check_501/README.md:4`, `data-raw/logs/presence_check_516/README.md:10`). An earlier batch in this same file (planning/backlog.md:1045) gives both flags for this script and says why: so the 2026-10-31 record stays as dated.
  - **Why it matters:** the build replaces the 2026-10-31 evidence with a run on today's tables and leaves the new `data-raw/logs/presence_check_669/`, which the batch's Touches line names, empty. Git keeps the old files, so it is recoverable if noticed.
  - **Fix:** add `--out=data-raw/logs/presence_check_669` to the run in batch 67 and in #674's body.
  - **Rule:** code-check.md "A guard that fails toward pass"

## Checked, no defect

- **Premises:** NAZR `co` is empty in the copy and absent from the overlay and the tracker; the check counts 0 coho records there in every committed run, so `present_unsupported` follows. Open issues are the 25 named plus #674. The sync's last ten runs took 2.38 to 4.78 minutes, and it has one job and no timeout.
- **Vocabulary and tests:** seven bundles are in the `default` family; `acc-v10` is their live row; the three READMEs, the two test files and `research/habitat_thresholds.md` are the only live places naming it as the current token. `default_parent` has no `acc` expectation in the test. The presence digest and the overlay checksum are where the batch says.
- **Word counts:** 2,840 and 2,997 by the research check, one file flagged, as written.
- **Outside waits and releases:** crate #66 and fwapg #36 open; fresh v0.64.0 and v0.64.1 as described, link's pin v0.62.0; #661 closed by PR #663, released as 0.114.2; PR #672 open, mergeable, checks green; knowledge #301 open, #220 closed 2026-11-29, PR #523 open, #520 waiting on #669.
- **#674 against batches 67 and 68:** no contradiction. #502, #510 and #540 agree with the file.
- **Structure:** the changed rows have their tables' column counts; every changed hunk is one of the intended edits, and each block of the append is in the file as written. `next` gives #674, `lanes` gives only the ordered 17 and 51 clash, `members` reads the three added lines, `unplaced` names only #673, and `tick 674` on a copy ticks the row and both sections.
- **Private text:** searched the added lines for home paths, network addresses, host names, ports and credentials; nothing found.
