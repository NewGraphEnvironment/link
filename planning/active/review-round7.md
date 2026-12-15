# Code-check round 7: backlog pass for #620 (the three round 6 fixes, commit 3f183f68)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the fourteen H3s under `## Mechanisms` (table rows skipped). No standalone-rule heading names a tool or shape this diff uses (planning markdown only); none read beyond the index.
- `code-check-r.md`: "Cross-function consistency for label/string normalization" (the note's subject is where species codes are lower-cased). The other headings not read: the diff adds no R code.
- `code-check-shell.md`: "`gh` CLI" (#622 read with `gh issue view`). The other headings not read: the diff adds no shell.
- `code-check-spatial.md`: no heading read; nothing spatial in the diff.

## What was checked

1. `task_plan.md:15` ("Decided at the gate", batch 55's gate): "a refusal goes to the owner, and the build is then not headless (added after the go, code-check round 6)". Matches #622's "Why here" ("the plan puts that choice to the owner, and the build is no longer one to run headless") and "Decided at the gate" ("puts a refusal to the owner"), which are the same as batch 55 in `planning/backlog.md`. The marker is accurate: round 6 found it.
2. `task_plan.md:20` (the correction note, read in full):
   - "holds only for the package's own runs: `lnk_pipeline_access()`, `lnk_pipeline_mapping_code()` and `lnk_mapping_code()` are exported and pass species to `is_present()` as given". NAMESPACE on origin/main exports all three (lines 38, 44, 50). `lnk_pipeline_access()` asks `presence$is_present()` about the names the caller gave `barriers_per_sp`. `.lnk_mc_species()` uses each set passed as given. `.lnk_presence_fn()` returns `presence$is_present` unchanged for an `lnk_presence` object (`R/lnk_pipeline_mapping_code.R:271-272`). Holds.
   - "The clause saying mapping code lower-cases its species before it asks was cut." The clause is in the draft (`findings.md`'s batch: "mapping code, which lower-cases its species before it asks") and in the report's umbrella draft (`task_plan.md:76`). Neither batch 55 in `backlog.md` nor #622 carries it or any replacement. The new sentence makes no claim about the code, so round 6's cfg-derivation objection does not apply to it. Holds.
   - "A refusal goes to the owner, and the umbrella says so." #622 says so. Holds.
   - "three passages below read as first drafted": the passages the note describes are `:31` ("Every reader in the package passes lower-case codes"), `:76` (the same, with the mapping-code clause) and `:80` ("the plan picks fold or refuse" with no owner). Still three, and none of them changed.
   - "code-check rounds 1 to 3": the refusal fix is round 1, the mapping-code clause round 2 (reworded) and round 3 (cut). Holds.
3. `progress.md:68`: "round 2 corrected which callers lower-case species, and the reach of round 1's restored refusal sentence (that half inside round 1's fix)". Round 2's finding (`review-round2.md`) has two halves. (a) "mapping code, which lower-cases its species before it asks" is true of the persist path only. That clause is in the draft (`findings.md`), so it is outside round 1's fix. (b) "the next sentence understates what a refusal reaches … That sentence is what the owner is asked to decide on". The draft has no refusal-to-owner sentence: after "no token moves" it goes straight to "Done when". Round 1 added that sentence (`review-round1.md`, finding 1). So (b) is the half inside round 1's fix. The filed batch 55 (40da4734) carries the widened reach ("those outside callers of `lnk_presence()` and of the three functions"). Holds.
4. `git diff 3f183f68~1 3f183f68`: changes only those three lines (`task_plan.md:15`, `:20`, `progress.md:68`) and adds `review-round6.md`, the round's findings file. Nothing else changed.

Private facts: none in the changed lines.

## Clean

No issues found.

index, diff and changed files read from file
