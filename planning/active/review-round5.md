# Code-check round 5: backlog pass for #620 (`/code-check branch`, after #622 and #623 were filed)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (table rows skipped). I read no standalone-rule heading: the diff is planning markdown, and none of them names a tool, shape or pattern it uses.
- `code-check-shell.md`: "`gh` CLI" and "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`" (the review read issues with `gh`). The other headings, about 110, were not read: the diff adds no shell.
- `code-check-r.md`: no heading read, because the diff adds no R code. About 150 headings were not read.
- `code-check-spatial.md`: no heading read, because nothing in the diff is spatial. About 110 headings were not read.

## What holds

- **#622 against the reviewed draft.** The filed body is byte-identical (after trimming) to the `umbrella_41.md` draft that rounds 3 and 4 reviewed. Its "Why here" equals batch 55's prose in `planning/backlog.md` word for word (whitespace normalised), and so does its Touches line. The #615 title in its table matches `gh issue view 615`.
- **#623 against the reviewed draft.** Its title and body match the `research_provenance.md` draft exactly.
- **`#622` placement.** It appears at exactly three places: the Moves row 41 (`backlog.md:219`), the Order row 55 (`:291`) and batch 55's carry line (`:1098`). These are the three places the stand-in stood. No `#99041` remains in `planning/backlog.md`. The only copies are in `planning/active/findings.md` (the accepted pre-review draft) and in the round 2, 3 and 4 records. The repo's CSVs hold unrelated numeric matches, none of them `#99041`.
- **The parser.** `list` parses move 41 as `open 41 #622 … open M — sonnet`, between moves 39 and 40. `lanes` prints `FREE` for 41 against 15, 17, 25, 37, 38 and 40; every `CLASH` is between other moves and was already there. `next` prints `/planning-init #601`. `unplaced`, given the 31 listed numbers, prints only `#620`. All four exit 0.
- **The #616 attach.** #616 carries `track:speed`, and the speed track's umbrella table in the skills repository has a `link#616` row whose title matches.
- **Facts the added text states.** #593 closed 17:47:08Z by PR #618, merged 17:47:06Z. #615 and #616 are open.
- **Checkboxes.** Phases 1 to 4 are ticked. Phase 5 and Validation are not, which matches the state of the work.
- **Other repositories.** Every repository named by number in the added lines (crate, fwapg, fresh, knowledge) is public. The skills repository and the private one are named in words.

## Findings

- **[severity: fragile]** `planning/active/task_plan.md:29`, `:74`, `:78`. The approved report still carries the pre-review wording. "Every reader in the package passes lower-case codes" appears twice. Round 2 showed this false for outside callers of the exported `lnk_pipeline_access()`, `lnk_pipeline_mapping_code()` and `lnk_mapping_code()`. "Mapping code, which lower-cases its species before it asks" was also false: the lowering happens in the persist path's caller. The report's umbrella draft also ends "the plan picks fold or refuse" without "and puts a refusal to the owner". #622 and batch 55 both carry the corrected text. Unlike findings.md, task_plan.md is not exempted as a pre-review record, and nothing in it says the filed body differs from the report. Once archived, a reader who compares the approved report with #622 meets two bodies and no reason for the difference, and one of them makes a claim the review disproved. Fix: add one line under the report saying that rounds 1 to 4 corrected those passages and that #622 and batch 55 hold the reviewed text.
  - **Rule:** code-check.md "Written data outlives the fix"
- **[severity: security]** `planning/active/progress.md:13`, `:17`. These added lines in the public repo contain a path under a home directory: the Resume block's checkout location. It names no user or host, and 84 archived `progress.md` files on `origin/main` carry the same form, because the `/planning-init` park template writes it. So the fix belongs to that template, or the owner accepts the form. It is reported because this round's brief lists home-directory paths as private.
  - **Rule:** none
- **[severity: fragile]** `planning/active/progress.md`. The file has no entry for Phases 1 to 4. Its last line still reads "Next: parked 2026-12-14; paste the block…". The task plan ticks four phases, but `progress.md` records none of them, nor their commit refs (eda70fd1, 40da4734). This is the record the archive README will be built from.
  - **Rule:** none
- **[severity: fragile]** Commit 40da4734's message says the loop "ended on round 3's 47-claim enumeration". `review-round3.md`'s table has 49 rows: V1–V15, M1, O1, T1–T3, B1–B15, C1, U1–U7 and R1–R6. History cannot be corrected here, so do not copy "47" into the PR body or the archive README.
  - **Rule:** code-check.md "One fact derived twice"

index, diff and changed files read from file
