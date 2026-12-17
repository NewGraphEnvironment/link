# Code check, round 3: branch `617-backlog-move-40-the-misc-crossings-in-th` against `51c8cac4`

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "A link to a repo-hosted artifact must be *tracked*, not merely present" and "An assertion that matches an interpolated value cannot see the claim around it". The other 20 or so headings not read beyond the index.
- `code-check-r.md`: the opening (up to 2,600 characters each) of eight headings: "A `data-raw/` script must load the source tree, not the installed package"; "`identical()` on two reader results tests the reader, not the file"; "`on.exit()` at a script's top level never fires"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`data.frame()` recycles a scalar against a zero-length column"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included"; "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete". The other headings (about 128) not read beyond the index.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's". The others (about 76) not read beyond the index.
- `code-check-spatial.md`: the opening of "FWA `upstream_route_measure` misses the next segment's start", and "A relation between FWA watershed codes is not a place". The others (about 99) not read beyond the index.

index, diff and changed files read from file

## The mechanism behind round 1

**A sentence names a set, and only the members in front of the author were checked.** The proof said "nothing else moved" over the parts it had digested; 42 rows was said of four copies after counting two; a file was said to list what one sentence about it implied. The three findings below are the same shape in text the diff adds: each is true of the case it came from and is worded for a wider or narrower set.

## Findings

- **[severity: fragile]** data-raw/logs/crossings_misc_611/README.md:29: "At two beaver dams link holds no crossing at all" is false as a count. link holds none at any of the seven beaver dams, nor at the two log jams or the sediment plug. Read-only queries on the local fwapg: the nearest crossing of any other source on the same stream in `fresh.crossings_vw_bcfp` is 157 m away (sediment plug) and 360 m away (nearest beaver dam), `fresh_default.barriers` holds no PSCIS, CABD or modelled barrier within 50 m of any of the 42 rows, and `fresh.modelled_stream_crossings` has a crossing within 50 m of a natural row only at ids 34 and 35, the two fixed to `NONE`. What is special about those two is that link *had* a modelled crossing at the spot and the shared fixes file takes it out, so link loses a crossing there instead of only lacking bcfishpass's. `planning/active/findings.md` says it correctly ("today it holds no crossing at either place"); the README's compression turned it into a count. As written, a reader concludes link has a crossing at the other eight obstructions. Suggested: "At two of the beaver dams link also drops its own modelled crossing: 12600461 … and 20000182 … are fixed to `NONE` …".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** CLAUDE.md:27: "A file deleted from a bundle keeps its row in `data-raw/pretest_inputs.csv`, as `none`" is stated for every deleted file and holds only for one nothing on the modelling path read. `none` means "off the modelling path" (RUNBOOK §8d, "Which input each file drives"). The map's other deleted-file rows (`R/lnk_(score|source|thresholds)`, `thresholds_default.csv`, the export schemas) each give that as the reason. Followed for a file a run does read, a crossing-fixes CSV for example, it would map a deletion that changes output to `none`: the gate would not pick the groups that deletion affects, and nothing else would say so, because the static check of `none` rows walks `R/` functions, not data files. This is a section later sessions are told not to re-derive. Suggested: "keeps its row …; as `none` only where no run read it, else on the input it drove".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/logs/crossings_misc_611/misc_reach.R:4: "Reads the file from the last commit whose bundles held it" is false. Two descendants of it on this branch (`7b6049ff`, `3dcc7e53`) still hold it; `51c8cac4` is the main commit the branch is compared with. Nothing computed is affected (same file). Suggested: "from `51c8cac4`, the main commit this branch was proved against".
  - **Rule:** none

## Checked and holding

Each sentence the diff adds or changes, against its source:

- **NEWS.md:** four declaring bundles, five inheriting, nine moved hashes (`compare_bundles.csv`, recounted). 31 culverts, 10 natural obstructions, 1 weir and 14 groups, recounted from the file at `51c8cac4`. "bcfishpass counts" 42: a local copy of its reference view holds 42 `USER_CROSSINGS_MISC` rows, so none is lost to its `on conflict do nothing`.
- **CLAUDE.md:** 26 rows in 11 groups for the older copies; 129 crossings in USKE under both bundles; `2c34747e` is an ancestor and holds the ids, placement, rules, tokens, proof groups and each option's size; `planning/backlog.md` names moves 17 and 25 as the ones waiting on this move.
- **RUNBOOK.md:** USKE and MSKE hold 22, by the CSV's group or by the segment's. Ids 45 and 52 swap groups between the two readings, so 14 and 8 hold either way; `misc_reach.txt` lists the segment's group.
- **research/bcfp_table_map.md:** 259 and 283 km are `misc_reach.txt`'s 259.4 and 282.8; the older "link and bcfishpass read the same files" is followed by the exception.
- **NOTICE.md, `data-raw/pretest_inputs.csv`, `data-raw/crossings_parity.R`:** hold. bcfishpass's source name and offset match its `load_crossings.sql`.
- **The evidence README's other numbers:** 198, 249, 517, 49, 45 and 129; 26 `POTENTIAL` and 16 `BARRIER`; the km table; both commits and versions (`stamp_*.csv`).

Elsewhere in the repo (outside `planning/archive`, dated logs and older NEWS entries) no statement is left false by the deletion: `README.md`, the bundles' READMEs, `research/bcfishpass_parity.md` (its crossing comparison is ADMS and BULK, which hold no misc row), the `R/` comments, `man/` and the workflows were searched for the file, its key, its source name, its id offset and counts of bundle files. `planning/backlog.md` still describes the open batch, which the merge ticks.

No host, address or credential in the added text. Not re-run: `side.R`, `compare.R`, `misc_reach.R` and the tests.
