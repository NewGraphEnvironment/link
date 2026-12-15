# Code-check round 6: backlog pass for #620 (terminal enumeration of F1 to F5, and the round 5 fixes)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (table rows and evidence blocks skipped). No standalone-rule heading names a tool or shape this diff uses (planning markdown only); none read beyond the index.
- `code-check-r.md`: "Cross-function consistency for label/string normalization" (the subject of F3 is where species codes are lower-cased). The other headings (about 135) not read: the diff adds no R code.
- `code-check-shell.md`: "`gh` CLI" (issues #622 and #623 were read with `gh issue view`). The other headings not read: the diff adds no shell.
- `code-check-spatial.md`: no heading read; nothing spatial in the diff.

## Method

The search covered every added line of `git diff 49f183f2...HEAD` (all of `planning/active/*.md`, which are new files, and the added lines of `planning/backlog.md`) and the bodies of #622 and #623. It looked for the subject words of each fact, not only for the corrected wording: `lower`, `refus`, `headless`, `owner`, `step-timed`, `which step`, `per-group`, `47`, `49`, `reader`, `as given`, `persist caller`, `route`. It also checked each copy against the code at the worktree's HEAD (`R/lnk_mapping_code_rules.R`, `R/lnk_mapping_code.R`, `R/lnk_pipeline_mapping_code.R`, `NAMESPACE`) and against git (`git log`, commit dates in UTC, `git diff c53bfc39 eda70fd1^2` over the planned paths).

## Enumeration

Verdicts: **ok** means the copy matches the corrected form. **pre-review** means it carries the old form inside a record marked or accepted as pre-review: findings.md's draft, a round file quoting what it found, or task_plan.md's report under its correction note. **wrong** means anything else.

### F1: a refusal goes to the owner, and the build is then not headless

| where | text | verdict |
|---|---|---|
| `backlog.md:291` (Order row 55) | "a refusal goes to the owner, and the build is then not headless" | ok |
| `backlog.md:1105-1106, 1113-1115` (batch 55) | "A mechanism, so the plan decides it and names it; … Should the plan choose to refuse, … the plan puts that choice to the owner, and the build is no longer one to run headless" | ok (the condition is stated in the same passage) |
| #622, "Why here" | same as batch 55, word for word | ok |
| #622, "Decided at the gate" | "the plan picks fold or refuse, and puts a refusal to the owner" | ok |
| `task_plan.md:15` (`## Decided at the gate`) | "folding case or refusing an upper-case code is a mechanism, so move 41's own plan decides it and names it" | **wrong**: this is the old form, without the condition. It sits above the line-20 note, which covers only "passages below", so nothing marks it as pre-review. |
| `task_plan.md:28` (report) | "Order table `headless`: `likely` (gate `—`)" | ok: line 33 in the same passage gives the refusal-to-owner condition, and it is under the note |
| `task_plan.md:33` (report, Gate) | "Should that plan choose to refuse … that plan puts it to the owner then, and the `likely` headless note no longer holds" | ok |
| `task_plan.md:80` (report, umbrella draft) | "nothing yet; the plan picks fold or refuse." | pre-review (under the note: "A refusal goes to the owner, and the umbrella says so") |
| `task_plan.md:20` (note) | "A refusal goes to the owner, and the umbrella says so." | ok: #622's Decided line says so |
| `findings.md:97` (draft Order row) | "every reader in the package passes lower case, so no output moves", with no condition | pre-review (findings.md's draft) |
| `findings.md:112-118` (draft batch) | "A mechanism, so the plan decides it and names it", with no condition | pre-review |
| `review-round1.md:25` | finding quoting the uncorrected text | pre-review (round record) |
| `review-round3.md` O1, B14, U6 | the corrected text, checked | ok (round record) |
| `review-round5.md:24` | quotes the report's "the plan picks fold or refuse" | pre-review (round record) |
| `progress.md:68` | "round 1 restored the report's refusal-goes-to-the-owner condition" | ok (`review-round1.md:25`) |
| `progress.md:52-55` (Resume block) | "this run is headless …" | not a copy of F1 (the resume instruction) |
| `review-plan.md:4` | "Owner forks: 0" | not a copy of F1 (the plan review, before the go) |

### F2: the step-timed KOTL rebuild says which step; the next provincial run's per-group minutes say whether other kokanee groups slowed

| where | text | verdict |
|---|---|---|
| `backlog.md:225` (speed track) | "a step-timed rebuild of KOTL says which step, and the next provincial run's per-group minutes whether other kokanee groups slowed" | ok (matches #616's body) |
| `task_plan.md:14` (Decided) | "a measurement of provincial-run minutes (a step-timed KOTL rebuild, then the next provincial run's per-group minutes)" | ok: it gives each measurement no role, so it does not carry the old form |
| `task_plan.md:36` (report) | "KOTL's `default` build took 24.7 min … no step timed … Its second half reads move 17's provincial-run minutes" | ok |
| `findings.md:91` (draft track line) | "a step-timed rebuild of KOTL and the next provincial run's per-group minutes say which step" | pre-review (findings.md's draft) |
| `findings.md:51` | "No step timing recorded." | ok |
| `review-round1.md:28` | finding quoting the old form | pre-review (round record) |
| `review-round2.md:14`, `review-round3.md` T2 | the split, checked | ok |
| `progress.md:68` | "split #616's measurements" | ok |

### F3: the package's own runs pass lower-case codes; three exported functions pass species as given; mapping code does not lower-case species itself, its persist caller does

| where | text | verdict |
|---|---|---|
| `backlog.md:150-151` (Verified) | "the package's own runs pass its readers (three calls …, and mapping code through `.lnk_presence_fn()` …) lower-case codes" | ok |
| `backlog.md:1108-1111` (batch 55) | "The package's own runs pass lower-case codes … `lnk_pipeline_access()`, `lnk_pipeline_mapping_code()` and `lnk_mapping_code()`, all exported, pass their species to `is_present()` as given" | ok: NAMESPACE:38, :44, :50 export all three. Species a caller passes reach `present_fn(sp)` unchanged (`R/lnk_pipeline_mapping_code.R:180`). |
| `backlog.md:291` (Order row 55) | "the package's own runs pass lower case" | ok |
| #622, "Why here" | same as batch 55 | ok |
| `task_plan.md:20` (note) | "holds only for the package's own runs: … are exported and pass species to `is_present()` as given. Mapping code does not lower-case its species itself; its persist caller does." | first two sentences ok. **The third is wrong:** see finding 2. |
| `task_plan.md:31` (report, Why here) | "Every reader in the package passes lower-case codes" | pre-review (under the note) |
| `task_plan.md:76` (report, umbrella draft) | "Every reader … (…, and mapping code, which lower-cases its species before it asks)" | pre-review (under the note) |
| `findings.md:50` | "Readers: … (species lower-cased upstream, `R/lnk_pipeline_run.R`, `R/lnk_access.R`)" | pre-review |
| `findings.md:69-70` (draft Verified) | "its readers … pass lower-case codes" | pre-review |
| `findings.md:97`, `:115-116` | "every reader in the package passes lower case"; "mapping code, which lower-cases its species before it asks" | pre-review |
| `review-round1.md:14` | "The package's one path into mapping code (`.lnk_mapping_code_persist()`) lower-cases species before it calls." | ok (round record; true of the persist path) |
| `review-round2.md:22` | "`.lnk_mc_species()` … lower-cases only for its own both-sets check"; "the lowering happens in the persist path's caller, not in mapping code itself" | pre-review (round record; this is the origin of finding 2's overstatement) |
| `review-round3.md` V7, B10, B11 | B11: "`.lnk_mc_species()` returns caller species unchanged (cfg-derived ones lower-cased)" | ok (round record; contradicts the note's third sentence) |
| `review-round4.md:22`, B9′ | the routes table | ok (round record) |
| `review-round5.md:24` | "the lowering happens in the persist path's caller" | pre-review (round record) |
| `progress.md:68` | "round 2 corrected which callers lower-case species (inside round 1's fix)" | **wrong in its parenthetical**: see finding 3 |

### F4: no sentence lists the routes by which the package lower-cases species

| where | text | verdict |
|---|---|---|
| `backlog.md:150-151` | lists the readers (the call sites of `is_present()`), not the routes | ok (round 4, Task 1) |
| `backlog.md:1108` | "The package's own runs pass lower-case codes", with no route list | ok |
| #622 | same | ok |
| `task_plan.md:20` (note) | "its persist caller does" names one route, as the fact's own wording does; it is not a list of the routes | ok as F4. Its accuracy is finding 2. |
| `task_plan.md:76` | "(three calls …, and mapping code, which lower-cases its species before it asks)" | pre-review (under the note) |
| `findings.md:50` | "species lower-cased upstream, `R/lnk_pipeline_run.R`, `R/lnk_access.R`" | pre-review |
| `review-round3.md:19, :23`, `review-round4.md:19-29` | route enumerations used as evidence | ok (round records) |
| `progress.md:68` | "found the route list short a second time, so it was cut" | ok (rounds 2 and 3) |

### F5: round 3's table holds 49 rows; commit 40da4734's message says 47

| where | text | verdict |
|---|---|---|
| `review-round3.md` table | V1-V15, M1, O1, T1-T3, B1-B15, C1, U1-U7, R1-R6 | 49 rows, counted (15+1+1+3+15+1+7+6) |
| commit 40da4734 message | "round 3's 47-claim enumeration" | history; this is the old figure, recorded as such |
| `progress.md:68` | "round 3 enumerated 49 claims" | ok |
| `progress.md:70` | "40da4734 (its message says 47 claims; round 3's table holds 49)" | ok |
| `review-round5.md:30` | the finding | ok (round record) |
| `backlog.md:215, :285` | "47, 48" and "49" are batch numbers | not copies of F5 |
| #622, #623 | no count of claims | n/a |

### The round 5 fixes against git and the round files

| claim | source | verdict |
|---|---|---|
| note: "code-check rounds 1 to 3, `review-round1.md` to `review-round3.md`" | round 1 (refusal), round 2 (callers), round 3 (route cut); round 4 was clean | ok |
| note: "three passages below read as first drafted" | `task_plan.md:31`, `:76`, `:80` | ok: three under the report. Line 15 above the note is a fourth copy it does not reach (finding 1). |
| note: "The filed text, #622 and batch 55 …, carries the corrections" | #622 and `backlog.md:1096-1115` | ok |
| progress: "Phases 1 to 4, 2026-12-15 (UTC)" | eda70fd1 03:46:08Z, 40da4734 04:03:43Z, a7c75c99 04:06:53Z (all 2026-12-15) | ok |
| progress: "merged origin/main (v0.110.0, #593's archive the only planned path that moved): eda70fd1" | eda70fd1's parents are 1a517b23 and 49f183f2; `eda70fd1^2:DESCRIPTION` is 0.110.0; `git diff --name-only c53bfc39 eda70fd1^2` over every planned path prints only `planning/archive/2026-12-issue-593-…/` | ok |
| progress: "the frozen set (31)" | `findings.md:15-45` | ok |
| progress: "#593 closed since the report (PR #618), written to `## Closed and transferred` and its publish-track mention updated" | `backlog.md:225` "(closed by PR #618)", `:1127` | ok |
| progress: "four rounds … round 4 re-checked clean" | `review-round4.md`, "Clean" | ok |
| progress: "round 2 corrected which callers lower-case species (inside round 1's fix)" | `review-round2.md:17, :22`; `findings.md:115-116` | **half wrong** (finding 3) |
| progress: "round 3 … found the route list short a second time, so it was cut" | `review-round3.md:23`, `review-round4.md:15` | ok |
| progress: "filed #622 … and #623"; "#616 attached to the speed track's umbrella" | #622 and #623 open; #616 carries `track:speed` | ok |
| progress: "committed the pass: 40da4734" | the commit subject is "Backlog pass: 1 move, 1 batch, 0 closures" | ok |

Private facts: none found in the added lines or either issue body, apart from the Resume block's home-relative checkout path. That path was accepted, as the brief says, and is not flagged.

## Findings

- **[severity: fragile]** `planning/active/task_plan.md:15` (the `## Decided at the gate` bullet on batch 55's gate). It reads: "folding case or refusing an upper-case code is a mechanism, so move 41's own plan decides it and names it". This is F1's old form. It says a refusal is the move's plan's call, with no condition, and round 1 showed a refusal goes to the owner. Round 5's note fixes only "three passages below" it, under `## The report`, so it does not reach this bullet, which sits above the note. Once archived, the plan's own decisions list says the opposite of #622, batch 55 and the report's Gate bullet (line 33), and nothing says which one stands. Fix: append the condition to the bullet ("…; a refusal goes to the owner, and the build is then not headless"), or widen the note to "four passages, one above".
  - **Rule:** code-check.md "Written data outlives the fix"
- **[severity: fragile]** `planning/active/task_plan.md:20` (round 5's note). It says "Mapping code does not lower-case its species itself; its persist caller does." The code contradicts this for species that mapping code derives itself. When a caller of `lnk_pipeline_mapping_code()` or `lnk_mapping_code()` leaves the species sets `NULL` and passes `cfg`, `.lnk_mc_species()` (`R/lnk_mapping_code_rules.R:192-198`) takes them from `.lnk_species_residence()`, which runs `unique(tolower(species))` (`R/lnk_mapping_code.R:320`). Those lower-cased sets are what reach `present_fn(sp)` (`R/lnk_pipeline_mapping_code.R:129-133`, `:177-180`). With no `cfg`, the defaults are lower-case literals. Round 3's own evidence for B11 says the same: "cfg-derived ones lower-cased". The statement goes back to round 2's "lower-cases only for its own both-sets check" (`review-round2.md:22`), which missed the cfg derivation. The filed text is not affected, because "pass their species to `is_present()` as given" is about the sets a caller passes. Only the note overstates. Fix: "Mapping code uses the species sets it is passed as given (it lower-cases only those it derives from `cfg`); the persist caller lower-cases the sets it passes."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression runs both ways: a restatement that drops its condition)
- **[severity: fragile]** `planning/active/progress.md:68`: "round 2 corrected which callers lower-case species (inside round 1's fix)". The sentence round 2 corrected on that subject, "mapping code, which lower-cases its species before it asks", was in the original draft (`findings.md:115-116`, `task_plan.md:76`), not in round 1's fix. Round 2 records that round 1's fixes held (`review-round2.md:17`). The part of round 2's finding that did sit in round 1's fix is the other half: the refusal sentence round 1 added understated whom a refusal reaches (`review-round2.md:22`, "the next sentence understates what a refusal reaches"). The archive README will be built from this entry, and "inside round 1's fix" reads as a defect that a fix introduced, which is the count the repo's status blocks report ("two of them finding a defect inside the previous fix"). Fix: "round 2 corrected which callers lower-case species, and named whom round 1's refusal sentence reaches".
  - **Rule:** none

index, diff and changed files read from file
