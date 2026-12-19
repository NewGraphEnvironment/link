# Task: Backlog move 42: `research/upstream_input_provenance.md` re-read against the code (#627)

`research/upstream_input_provenance.md` says what pins each upstream input as the code does today, with a current `**Verified:**` date, and the research check stops flagging it on age. Batch 56 closes #623. One file, edited in place; no code moves.

## Decided at the gate

- The batch has no gate (issue body). The owner said "start" to the drafted plan, 2026-12-19.

## Phase 1: the re-read, one section at a time

- [x] Before building: the move's member re-check for batch 56
- [x] Re-read each section against `origin/main` (60fd67d5) and the code it describes; date each section
- [x] (a) bcfishobs row: `bcfishobs_sha` is retired (#451); name what identifies the observations now
- [x] (b) bcfishpass row: add `bcfp_date_completed` and the one selection rule (#446, #266)
- [x] (c) `api` inputs carry a content md5 (#465); PSCIS/CABD section to match, with the one `cabd.dams` layout (#494)
- [x] (d) FWA row: the `load.sh` wrapper (#270) shipped and has not run against a real load
- [x] (e) Related list and the "never a baseline" / "evidence, not proof" lines: change detection shipped (#273)
- [x] (f) delete the stale `fwa_obstacles_sp` sentence
- [x] (g) fork section: re-probe and rewrite to what the numbers say, including the `fwapg_sha` row, whose "resolvable because 0-ahead" no longer holds
- [x] URL table: re-probe, and add the discharge object the table lacks

## Phase 2: checks and the PR

- [x] No new host or infrastructure identity in the added text (public repo)
- [x] `research_check.sh` reads the file `OK`
- [x] `research/README.md`'s row changes only if the file's scope moves (it did not)
- [x] Bump decided for the PR body: `Bump: patch` (`research/` is in `.Rbuildignore`)

## Not in scope

- Any R, shell or CSV change. No output or token moves; no pre-run gate owed.
- A piece that is more than this PR is filed as its own issue naming move 42, after the owner has read the draft.

## Validation

- [x] `/code-check` over the branch: 4 rounds, ended by enumerating the document's claims
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Proof: each changed statement is checked against the code, a live read-only probe, or a committed log, listed claim by claim in `findings.md`.
