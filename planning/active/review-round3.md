# Code-check round 3 (#534)

## Checklist read

- code-check.md: the prose (table rows skipped) of all 14 H3s under `## Mechanisms`: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice". Rules-that-stand-alone, Security and Spreadsheets sections: not read (none names a shape this diff uses), about 25 headings.
- code-check-r.md: read "Read-back shape must match write-back shape", "A `data-raw/` script must load the source tree, not the installed package"; checked against the index lines for `strsplit()` trailing empty field, `ifelse()` with an all-NA test, `package_version()` on a pre-release string, `expect_error`/message matching ("Restore the bug" covers it), `tempfile()`/`on.exit`. About 190 headings not read.
- code-check-shell.md: checked against the index lines for "awk `==` compares version strings as numbers", "`pipefail` fails `cmd | head -N | grep -q`", "A sed/awk range can run to EOF", "A failed `git fetch` leaves the comparison you make next reading stale refs". About 95 headings not read.
- code-check-spatial.md: checked against the index lines for "bcdata: `filter()` translates the calls inside it", "The BC WFS caps an un-paged `GetFeature` at 10,000 features", "`sf::st_make_valid()` rewrites geometry that was already valid", "`st_union()` fails after `st_transform()` of a source mixing XY and XYZ rings". About 110 headings not read.

## The mechanism

Rounds 1 and 2 share one assumption: **each check took the population it reads to be the population its claim names, because the two coincide in the state the author pictured.** The append-only check read "rows main already holds" for "rows this branch carries" (round 1, a new row's hand-written version); the fill test read "the shipped table" for "a table holding `next`" (round 1, a test that could not fail); the tag check read "the line" for "the two version fields" (round 2). The same assumption reaches two more places in this diff, below.

Every place it reaches, checked:

| place | population read | verdict |
|---|---|---|
| `.lnk_vocabulary_read_path()` version check | the two columns by name | ok |
| `.lnk_vocabulary_fill()` regex on a line's last two fields | a stand-in for the columns | ok: the re-read must equal the table with only its `next` cells filled, or nothing is written; tests reach it |
| `vocabulary_version_fill.R` DESCRIPTION / NEWS / `left` checks | the files themselves, `left` by column | ok; ran end to end in a worktree (`FILLED 1 0.96.0`, only the three expected files changed) |
| version ceiling, `utils::packageVersion("link")` | the package's own version | ok: under `load_all()` it reads the source DESCRIPTION (0.95.2 measured); a planted `"0.96.0"` row turns "the vocabulary table holds its invariants" red. The equal-version gap is the accepted tradeoff |
| append-only `back` / `same_or_filled` | rows on `origin/main` | ok for what it claims; new rows are the ceiling's (accepted) |
| CLAUDE.md's manual tag check | awk's input, standing in for the tag's file | **finding 1** |
| pre-run gate map and "a version bump keeps the record" | a release commit taken to touch only `DESCRIPTION` / `NEWS.md` | **finding 2** |
| evidence and tracker claims | — | checked: 35 Liard groups, RB marked in 15 (rows read), LSIK 1 % core (the research file says "core at most 1 %"), TURN ST 0.1 %, CLRH/DUNC WCT 99.8 / 99.9 %, TUTR no RB polygon, LPRO/UPET overlay rows exist, WCT marked present in CLRH and DUNC, RB in TURN; tracker counts 121 add / 86 keep / 138 pending (all KO, all `#516`) / 11 remove, 356 rows. All agree |

`devtools`-style run of `tests/testthat/test-lnk_vocabulary.R` in a detached worktree at HEAD: 27 expectations, 0 failed, 0 errors, 0 skipped.

## Findings

- **[severity: fragile]** CLAUDE.md:1845 — the release-tag check `git show v<version>:inst/extdata/vocabulary.csv | awk -F, '$NF ~ /next/ || $(NF-1) ~ /next/' | wc -l` "reads 0" both when the tag is clean and when `git show` fails: a typo'd version, a tag not created or fetched in the checkout it is run from. Measured: `git show v0.99.9:inst/extdata/vocabulary.csv | awk … | wc -l` prints `fatal: invalid object name 'v0.99.9'` on stderr, then `0`, exit 0. This is the only check that a release tag holds versions only until the release skill gains its hook, so its failure path reads as a pass. Fix: read the file first and gate on that (`f=$(git show "v<version>:inst/extdata/vocabulary.csv") && printf '%s\n' "$f" | awk -F, 'NR > 1 && ($NF ~ /next/ || $(NF-1) ~ /next/)' | wc -l`), or give it a positive control (the row count is above 1).
  - **Rule:** code-check.md "A guard that fails toward pass" (its "A pipe takes the check's status with it")

- **[severity: fragile]** data-raw/pretest_inputs.csv:191 with RUNBOOK.md:2567 and CLAUDE.md:514 — `inst/extdata/vocabulary.csv` maps to `any`, so a pre-run gate record is void once that file changes. Before #523 a token PR carried its version in the PR, and the release commit touched only `DESCRIPTION` and `NEWS.md` (mapped `none`): RUNBOOK and CLAUDE.md say "a version bump or a CITATION commit keeps the record". Now every token release's own release commit edits `vocabulary.csv` (`next` → the version), so a gate that passed at the PR head or the merge commit, the pattern #372's status records ("the gate passed at the branch head … its record holds after the merge only while nothing on the modelling path lands on main first"), is voided by that release and `study_area_run.sh`'s pre-flight refuses the next provincial launch until the gate runs again. The fill moves no token or spec. Nothing in the diff mentions it. Either map a change that is only `next` → a version as `none` (the gate's own scripts, so its own review), or say in the convention and RUNBOOK that a token release's gate runs after the release commit.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ("when you add a guarantee, grep the bypasses"; executing every claim the diff makes about behaviour elsewhere)

index, diff and changed files read from file
