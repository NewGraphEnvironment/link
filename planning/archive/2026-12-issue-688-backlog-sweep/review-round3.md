## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 mechanisms (table rows skipped), "Documentation Staleness" and "A link to a repo-hosted artifact must be *tracked*, not merely present"; 23 other headings not read.
- `code-check-shell.md`: "A failed `git fetch` leaves the comparison you make next reading stale refs", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A `git push` can land and still report failure, so confirm the ref rather than the exit code", "A destructive setup and its undo must not share one timeout-able command", "Over Tailscale SSH to a Mac, `ssh` exits 0 whatever the remote command returned", "`aws s3 cp` cannot tell a missing key from a missing bucket", "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count"; 71 other headings not read.
- `code-check-r.md`: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it" (first part); 138 other headings not read.
- `code-check-spatial.md`: none of its 103 headings; the diff uses no spatial tool.
- index, diff and changed files read from file (past its first third, the index by headings only; of the changed files, `planning/backlog.md` in the parts the diff changes)

## Findings

- **[severity: fragile]** `planning/backlog.md:866` (source `planning/active/backlog_edits.py`; the same text is in #502's body), inside an earlier fix (passage 3) — "with neither, #687's count cannot be made" is false today, and stays false until mid-January 2027.
  - The bucket that holds wet's published parts keeps object versions. `RUNBOOK.md`, "Versions (#334)", says versioning is on bucket-wide. The bucket's lifecycle rules, read live 2026-12-28 UTC, keep a replaced version under `discharge/` for 30 days.
  - Listed live: each of the 43 monthly segment parts still has its version from before 2026-12-15 (38 dated 2026-10-24, 3 dated 2026-10-19, 2 dated 2026-11-14).
  - The clock: 30 of those versions were replaced on 2026-12-15, so they can expire from 2027-01-14. The other 13 were replaced on 2026-12-27, so from 2027-01-26. Once the first ones expire, the sentence is true.
  - Why it matters: a later session that finds the table reloaded everywhere and no side table is told the count is lost, while the old flow can still be read. Nothing tells it, or a session before it, that there is a deadline.
  - Fix: name the third source in step (1): the object versions of the monthly parts, kept 30 days after a publish replaces them (until about 2027-01-14 for the load the December builds read). Say the count cannot be made only when none of the three is left. `planning/active/task_plan.md:28` carries the same claim. Rewrite #502's section from the file afterwards.
  - Not checked: whether the 2 parts dated 2026-11-14 hold the same rows as the 2026-10-24 build. Round 1 records that rebuild as byte-identical.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: fragile]** `planning/backlog.md:866` (and `backlog_edits.py`, #502's body), inside an earlier fix (passage 3) — "and #687 says so" is false as written: #687 does not say so.
  - #687's body, read live, asks for the copy before the drop and says nothing about a count that cannot be made. It has no comments.
  - Round 2's wording was an instruction ("else say in #687 that …"). As a statement it tells a later session the record already exists, so that session can skip writing it, and #687's second box stays open with no reason given.
  - Fix: make it an instruction, for example "with none of these, the count cannot be made: write that in #687's body".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Mechanism

The shared assumption: **an absence is stated from the one place that was read.** Round 1's "nothing warns" came from the dispatcher and worker path alone, and its "two have run since" from one research file. Round 2's missing branch assumed this procedure is the only thing that touches the table. This round's "cannot be made" looked at the databases alone, not at the bucket.

The sentences of that kind (nothing, none, no, only, cannot, neither) that I found in the diff, outside the earlier review files:

| place | absence claimed | other places that could hold it | verdict |
|---|---|---|---|
| batch 25, before step (1) | no warning on the dispatcher and workers that the load is old | the discharge gate, worker prep | held: the gate tests that a load is there, not its age; a worker is refused only for a load that differs from the dispatcher's |
| batch 25, step (1) | with neither source the count cannot be made | the bucket's object versions | **false** (finding 1) |
| batch 25, step (1) | #687 says so | #687's body and comments | **false** (finding 2) |
| batch 25, step (2) | wet replaces its published parts in place | the same versions | held as the reason to copy first: the current object is replaced and the old version expires |
| batch 25, step (3) | a failed load leaves no table | `wet_db_load()` creates and loads in one transaction | held |
| batch 25, step (3) | the script alone does not reload | its `--force` and `--expect-load` paths | held: both reach wet's column check, which refuses the old table |
| batch 25, step (4) | only the full call restores every month and source | the script's arguments | held: it always loads `months = 0, pick_only = TRUE` |
| batch 25, after the reload | export no build that read the old load | `.lnk_export_wet_load()` and its documentation | held: the flow is read from the table as it is now |
| Verified line | no open issue here named the `default_minimal_mad` run | the bodies of the open issues, read in one call | held: only #502 names it, and this pass edited it |
| Verified line | no open issue asks for fresh past v0.62.0 | the same bodies; the file's note on #203 | held: #203 is to be read again at a later pin and asks for none |
| Verified line | no host reloads unasked | the script, both prep scripts | held |
| findings, research issue | no row for the 2026-11-14 and 2026-12-25 builds | `research/study_area_run.md` | held |
| task plan, the fold | without the copy the count cannot be made | the bucket's object versions | **false** until they expire (finding 1) |

The comments on the two sibling issues say the old flow is gone "from that database" after the drop. That holds: they name the database, not the bucket.

## Claims checked

The reload procedure, walked per case from the code (nothing was run against a database):

| case | what the steps do | verdict |
|---|---|---|
| Nobody reloaded, annual pick held | (1) older, (2) copy, (3) drop, (4) `; subset`, so the script, which loads once the table is gone | held; both asks answerable |
| Nobody reloaded, full load held | the same, with the full call in (4) | held |
| Another session reloaded and left a side table | take the pick from it, go to the next host | held |
| Reloaded, no side table, another host still old | take the pick from that host before its own reload | held |
| Reloaded everywhere, no copy | told the count is lost and already recorded | **wrong** (findings 1 and 2) |
| Persistent worker | reloaded by hand by the same steps; prep then compares it with the dispatcher | held. Worker prep's failure text names the script, which the old table refuses, but the batch says by hand |
| Cloud host | loads at prep, exits on another build than the dispatcher's | held |

| sentence | source | verdict |
|---|---|---|
| Passage 1: a run with cloud hosts stops at their prep, once they are running | `cypher_prep.sh`, `discharge_wet_load.R` (exit 1 on another load), `study_area_run.sh` (FATAL without the ready line) | held |
| Passage 2: two runs recorded since; 156.2, 126.8 and 839 min | `research/study_area_run.md` | held |
| Passage 2: 241-group `default` builds exported 2026-11-14 and 2026-12-25; the second is after 0.93.0 | `CLAUDE.md` | held |
| Passage 4: a comment on each sibling issue asks for the copy | fresh#420 and knowledge#541, read live | held |
| #502's copy of the #687 passage equals the file's; #689's body equals `findings.md`'s text | GitHub, compared by script | held |
| `backlog_edits.py` on origin's file gives the committed file; a second run refuses with exit 1 | run on a copy | held |
| #687's two edited asks match `findings.md` | GitHub | held |
| The live manifest: built 2026-12-27, 512 parts | read live | held |
| The December builds read the 2026-10-24 load | `data-raw/logs/minimal_wet_598/wet_load.csv` shows that load in use in December; the three schemas' logs not read | not contradicted |
| `fresh_default_mad` holds a December build | `data-raw/logs/default_mad_389/README.md` (19 groups, 2026-12-05) | held |
| Private text | searched the seven planning files for addresses, home paths, ssh use and credentials; the address and home-path patterns tested on a known positive | none found |
