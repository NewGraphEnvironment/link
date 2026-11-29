# Code-check round 2 (#534): review of round 1's fixes and the main merge

## Checklist read

- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), read in full for "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "Restore the bug and prove the guard fires", "Zero-length, empty, and unset are three different things" and "Serialization loses meaning silently"; the other mechanisms skimmed. Not read: the 16 stand-alone rules, Security, Spreadsheets and PDFs.
- code-check-r.md: read "`strsplit()` drops a trailing empty field, so a trailing separator vanishes", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests", "`nzchar(NA)` is TRUE — non-empty checks silently pass NA", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `data-raw/` script must load the source tree, not the installed package", "`package_version()` errors on a pre-release version string", "`deparse()` re-encodes non-ASCII…", "bcdata: `filter()` translates the calls inside it…" (spatial). Did not read the other ~150.
- code-check-shell.md: read "`grep -c` prints the count AND exits 1 when it is zero"; did not read the other ~95.
- code-check-spatial.md: read "bcdata: `filter()` translates the calls inside it, so build strings, value lists and transforms before the query", "`sf::st_make_valid()` rewrites geometry that was already valid"; did not read the other ~110.

## The guards, what each compares, and what it leaves out

| guard | compares | protects | inputs not covered |
|---|---|---|---|
| reader (`.lnk_vocabulary_read_path()`) | each non-NA `introduced` / `retired` cell against `^x.y.z$` or `next` | a typo in `retired` retiring a token silently in the resolver | a well-formed wrong version (accepted) |
| version ceiling (invariants test) | each x.y.z in both columns against `utils::packageVersion("link")` | a branch guessing the next version | versions at or below the package's own (accepted). Measured: under `load_all()` it reads the source DESCRIPTION (0.95.2); under R CMD check, the installed copy built from it. At a release the fill writes the bumped version, which equals the ceiling; a branch that merges a released main takes main's DESCRIPTION with its table, so it does not wrongly fail. It could only fail on a merge whose conflict resolution keeps the branch's DESCRIPTION below main's while taking main's table, which the new convention (no version change in a PR) leaves no reason to do |
| append-only (vs `origin/main`, git checkout only) | per token: token/axis/spec equal; introduced same or `next`→version; retired same, filled from NA, or `next`→version; version→`next` named "merge main" | rename, edit, unretire, regress | skipped without git (accepted); a stale local `origin/main` compares against what was last fetched; a row added on main but not merged reads "removed or renamed" (pre-existing) |
| fill re-read | the whole re-read temp table against the original with only `next` cells set | the line regex rewriting a wrong cell | nothing: `identical()` covers every cell. Probed: UTF-8 non-ASCII prose, a multi-line quoted definition, an unquoted line with a comma inside a quoted field and a BOM all fill correctly; a Latin-1 byte errors before the file is written |
| fill script | argument against DESCRIPTION Version and NEWS.md's first heading, then no `next` left | filling the old version before the bump | — |
| "a release tag holds versions only" | nothing mechanical: a manual step until `/gh-pr-merge` gains the hook (CLAUDE.md, Owed) | a row shipped as `next` and later stamped with a later release's version | the whole input; the documented manual check is the finding below |

Ran `test-lnk_vocabulary.R` in a detached worktree: 117 pass, 0 fail. The six tracker rows, decision counts (121 add / 86 keep / 11 remove / 138 pending, all KO), the presence cells the stories cite (TURN RB, CLRH and DUNC WCT present), and the Liard evidence (35 groups, exotic share 0.99 to 1, RB marked in 15) agree with the files. NEWS's dev heading sits above `# link 0.95.2`; no conflict markers in NEWS, CLAUDE.md, RUNBOOK or the research file, and its header carries the #515 counts.

## Findings

- **[severity: fragile]** CLAUDE.md:1845 — the tag check the convention prescribes, `git show v<version>:inst/extdata/vocabulary.csv | grep -c next` reads 0, counts every line containing the word `next` anywhere, including `definition` prose. The branch's own fill test uses a definition `"next, then more"` and a spec `"next"` as legitimate, unfilled cells, so a correctly filled table whose prose says "the next barrier" makes the check read non-zero. It is the only check on "a release tag holds versions only" until the release hook exists, and a check that cries wolf on a correct tag teaches the operator to ignore it. Count the cells instead, e.g. `Rscript -e 'v <- link:::.lnk_vocabulary_read_path(pipe("git show v<version>:inst/extdata/vocabulary.csv")); …'`, or read the last two fields (`grep -cE '(^|,)"?next"?,"?(next)?"?\r?$'`).
  - **Rule:** code-check.md "A proxy is not the property"

No other issues found: round 1's three fixes hold (the ceiling refuses a hand-written version above the package's, the fill test injects and fills a `next` in each column of the shipped table, the Liard README names bcfishpass's copy).

index, diff and changed files read from file
