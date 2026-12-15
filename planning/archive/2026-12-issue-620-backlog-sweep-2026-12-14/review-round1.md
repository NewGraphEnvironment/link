## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, with the `|` table rows and the `<!-- evidence -->` blocks left out. I read no H3 under the other H2s: the diff is markdown prose and table rows, and none of those headings names a tool or shape it uses.
- code-check-r.md: 0 headings read (the diff has no R code), 0 of its headings skipped as relevant.
- code-check-shell.md: 0 headings read. The diff has no shell. I ran the parser's `list`, `lanes` and `unplaced` read-only.
- code-check-spatial.md: 0 headings read (nothing spatial).

## What I checked and found to hold

- `R/lnk_presence.R` at origin/main: line 126 is `is_present = function(sp) sp %in% present`. `present` comes from the species column names, and every bundled `wsg_species_presence.csv` header is lower case (the overlay's `ko` is lower case too).
- `R/lnk_pipeline_access.R` has exactly three `is_present` calls (lines 175, 218 and 239).
- `.lnk_presence_fn()` (`R/lnk_pipeline_mapping_code.R`, lines 269-279): its named-logical branch folds case, and its roxygen cites link#351. `tests/testthat/test-lnk_pipeline_mapping_code.R` holds that branch equal to `lnk_presence()`.
- The package's one path into mapping code (`.lnk_mapping_code_persist()`) lower-cases species before it calls.
- No package reader other than these calls `is_present`. `lnk_pipeline_prepare.R` and `lnk_presence_check.R` read `$present`.
- `kokanee_return_516/README.md:52` says 24.7 min against 4.8 min, about five times.
- #615's title, body and options match the text: folding is the smaller change, and the evidence script was in #553, which is move 29. #616 is open, has no comments and no label yet.
- PR #618 merged and closed #593. v0.110.0 was released.
- `research_check.sh` gives `words=1027 sections=1 verified=2026-10-13 FLAG age`, with a 60-day threshold. The provenance file's pins table names `bcfishobs_sha`. NEWS 0.82.0 and 0.88.0 back the research body's claims.
- Every file in the Touches list exists. Move rows and Order rows each have 7 cells. Lane M is used by no other move. `lanes` gives FREE for move 41 against moves 15, 17, 25, 37, 38 and 40. `unplaced`, run on the 30 issues open now, names only #620, which is this pass's own issue and exempt.
- Nothing private is in the added lines or the two bodies.

## Findings

- **[severity: fragile]** planning/backlog.md:291 (Order row 55, `headless` = `likely`), planning/backlog.md:1096-1111 (batch 55), and the umbrella_41.md body ("**Decided at the gate:** nothing yet; the plan picks fold or refuse"). The approved report in task_plan.md ("Gate: `—`") says this: if move 41's plan chooses to refuse, the exported function starts raising an error where outside callers got `FALSE`, so that plan puts the choice to the owner, and the `likely` headless note no longer holds. None of the written text carries that condition. The Order row says `likely` with no qualifier. The batch section and the umbrella both say "the plan decides it and names it". A headless build of move 41 reads only the umbrella and the batch, so it would take refuse as a mechanism it may decide alone. Under the repo's agent-operations rules, an exported function's change of behaviour is the owner's decision. Restore the condition in the batch section and the umbrella, for example: "should the plan choose to refuse, it puts that to the owner first".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** planning/backlog.md:225 (the #616 entry on the speed track). The entry says "a step-timed rebuild of KOTL and the next provincial run's per-group minutes say which step". #616's body gives those two measurements different jobs. The step-timed rebuild "says which" step took the time. The next provincial run's per-group minutes "show whether other KO groups slowed". Per-group minutes in `log` are whole-group totals and cannot name a step. Reword to something like "a step-timed rebuild of KOTL says which step; the next provincial run's per-group minutes say whether other KO groups slowed".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
