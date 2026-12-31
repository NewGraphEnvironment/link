# Code review, round 5: the enumeration round (link#717, branch diff)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under "Mechanisms", table rows and evidence blocks skipped; and "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it". The other headings: index line only.
- `code-check-r.md`, 10 headings, evidence blocks skipped: "A `data-raw/` script must load the source tree, not the installed package", "Tests that silently do not run", "`strsplit()` drops a trailing empty field, so a trailing separator vanishes", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "A database driver's value is not a base R type — and it fails twice", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires". The other 132: index line only.
- `code-check-shell.md`: none of its 79 headings read in full. The diff changes no shell script.
- `code-check-spatial.md`, 2 headings: "A name is not a key: `GNIS_NAME` matches features all over BC", "FWA main flow is not edge type 1000 alone". The other 101: index line only.
- index, diff and changed files read from file, with limits: the index and the diff in full; the changed files at every hunk, and beyond the hunks where a claim needed it. The resume block in `planning/active/progress.md` and the earlier review files were read in the diff, not re-verified.

## Findings

- **[severity: fragile]** tests/testthat/test-lnk_review_tiles.R:294 (piece 287) — The new comment says the two sentences are "what the fish records show for the other two species drawn there". They are not the only two left. The fourth limit already named chinook, coho and steelhead; the review set also draws Arctic grayling rearing on large rivers: 167.9 km of the Pine River (flow to 182 m³/s) and 46.9 km of the Sukunka (to 53 m³/s), read from the `default_tuned_review` build outside lakes and reservoirs, above 40 m³/s. So three more species are drawn there and the limit speaks for two of them. Nothing fails and the assertions are right, and neither contract nor `NEWS.md` claims to cover every species, so only the comment is wrong. It matters because it tells the next reader that the limit is complete, which would hide that nothing is said of grayling. Fix: name them, "what the fish records show for westslope cutthroat and bull trout (#717)". The sentence is the branch's first text, not an earlier round's fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The enumeration, 1 to 323

"Write-up" is the knowledge repository's `research/large_rivers.md`, with its two logs; the copy given is byte-identical to that repository's default branch. "Files" are the thresholds, method and rules files and the manifests.

| numbers | checked against | verdict |
|---|---|---|
| 1 | heading | no claim |
| 2, 4 | files (WCT 40 to 9999 in both; every group of `default` on `cw`); write-up | hold |
| 3 | write-up: 71 other visits above 40 m³/s, 62 of them in groups that could hardly show it | holds |
| 5 | method tables and `extends:` of the 13 bundles; `above_limit.csv`, 896.2 + 144.5 = 1,040.7 km | holds |
| 6, 7 | `config_check.R` run on the branch head and on `origin/main`: both committed csv files reproduced byte for byte; ten hashes move, three do not, tokens equal | hold |
| 8 | the file named | holds |
| 9, 10 | both contracts against `origin/main`'s; `keys.json` takes its limits from the tiles contract | hold |
| 11, 12 | the review bundle's and the tuned bundles' files; the fill script, run | hold |
| 13 to 17 | files; the issue's answer of 2026-12-31; the fill script; `habitat_baselines.md` | hold |
| 18 to 21 | the two csv files, reproduced; `origin/main`'s version is 0.128.0. Two bundles have no token before or after: refused both times | hold |
| 22 to 24 | the script and its csv | hold |
| 25 | pointer | no claim |
| 26 | the build's run log: all 14 groups last built 2026-12-29 in one run, link 0.120.0, limit 40 in the logged thresholds | holds |
| 27 | a query of my own, not the script: 1,844.8 accessible, 948.6 drawn (937.8 lake or reservoir), 896.2 not | holds |
| 28 | run log: both groups last built 2026-11-03, link 0.78.2; no other build under a `default_tuned` name holds them | holds |
| 29 | the same query: 144.5 km outside lakes and reservoirs | holds |
| 30, 31 | the flow table's comment; `discharge_fill` in the manifest; the script's join | hold |
| 32 to 34 | `default_tuned`'s and `default_tuned_review`'s files against `origin/main`'s: one cell, none; the script reproduces both byte for byte; the test that does so ran | hold |
| 35, 36 | the script | hold |
| 37 | pointer | no claim |
| 38 to 40 | the script; the csv has one row per group and river | hold |
| 41 to 47 | code: arguments, limit, connection, timeout, transaction | hold |
| 48 to 53 | code; the pick has one row per line above 40 (53,770 of 53,770), so the join gives one row per segment. The comment heads the two queries together | hold |
| 54, 55 | code: read-only is set once the temporary table is made | hold |
| 56 to 75 | code; its totals equal my query's | hold |
| 76, 77 | the lake rule reads no flow; 0.03 km of lake line is not drawn in the 14 groups | hold |
| 78 to 109 | code: an unnamed river keeps an empty name, order is radix, sums are rounded once for print and once for the csv | hold |
| 110 | heading | no claim |
| 111 to 135 | code, run on two trees; it reads the tree it is given | hold |
| 136, 137 | the script, run with the base open, and at 40, blank and 9999 through its tests | hold |
| 138, 139 | `open_cells`; the test with 40 back in the base | hold |
| 140 to 150 | code; `fresh`'s range builder reads a blank maximum beside a minimum as `Inf`; a blank still stops the script | hold |
| 151, 152 | thresholds file (model, 3 m³/s, 15 m, 1,000 m); `rules.yaml`: only chinook's 1050 / 1150 rule takes the pair; `habitat_rearing_rules.md` | hold |
| 153 | pointer | no claim |
| 154 to 156 | files; write-up | hold |
| 157 | pointer | no claim |
| 158 | method table, all `cw` | holds |
| 159 to 163 | cell-by-cell comparison with `bcfishpass`: 23 cells differ, and the lists account for each | hold |
| 164 | the file's checksum, computed | holds |
| 165 to 168 | every flow cell of the seven species against `bcfishpass`'s; every finite maximum in `default`'s file (100, 40, 60, 59.15) | hold |
| 169 to 173 | `default_tuned` against `default`: 20 cells differ, none WCT's; every other maximum is 9999 or blank in both; both links resolve | hold |
| 174 to 176 | the same comparison; the file's checksum, computed | hold |
| 177 to 184 | `default_tuned_review` against `default_tuned`: one cell, 0.0849 to 0.25; the fill script's output; the published rule | hold |
| 185 | pointer | no claim |
| 186 | `default`'s file; the script prints "already open" | holds |
| 187 to 190 | write-up, Elk River and bull trout tables; limit 9999 in the review build's logged thresholds, 40 in every other build that logged them | hold |
| 191 to 193 | the same | hold |
| 194, 195 | the two files described | hold |
| 196 to 204 | the 23 differing cells, each traced to the file named for it | hold |
| 205 to 208 | the file's own sections; the write-up's date | hold |
| 209 | issue numbers | no claim |
| 210 to 212 | the paths exist; the thresholds file | hold |
| 213 to 223 | files of all 13 bundles; `derived_from`; the evidence README of #690; the write-up on what is known of the 40 | hold |
| 224 to 226 | write-up, definition of unregulated and its Limits section | hold |
| 227 to 229 | write-up's log by kilometre: 21 visits and 5 catches in the pond, 7 and 4 at three places above it; lengths | hold |
| 230 to 232 | write-up's log by group: 6 + 11 + 36 + 9 = 62 (0 of 105, 4 of 206, 0 of 106, 0 of 155 on smaller water), 2 + 7 = 9 (106 of 267) | hold |
| 233 to 235 | write-up: 693 regulated visits; the bar and which species met it | hold |
| 236 to 238 | write-up's answer and "What this is not" | hold |
| 239, 240 | method table and `rules.yaml` | hold |
| 241 to 243 | `above_limit.csv`, summed by river and group; the script's own statement of what it counts. "Leaves out" describes the build held | hold |
| 244 | `rules.yaml`; the run at 25 % drew what joined | holds |
| 245 | #690's evidence README: every added km is above an old limit | holds |
| 246 | my query: 937.8 km drawn, 0.03 not | holds |
| 247 | the thresholds logged by every build in the database; on the Elk River 85.2 km drawn, none left out, 74.3 more than at 40 | holds |
| 248, 249 | files: 0.164 and 0.03 in both rows, rearing caps 40 and 40 before | hold |
| 250 to 252 | every finite maximum in `default` and `default_tuned` | hold |
| 253 to 258 | files; `open_cells`; #690's evidence | hold |
| 259, 260 | every finite maximum in the same files | hold |
| 261, 262 | #700's evidence README | hold |
| 263 to 273 | the tests, run; the bundle lists hold 4 + 6 + 3 = all 13 bundles | hold |
| 274 to 286 | the test, run; the contract's comment lines | hold |
| 287 | the review build's rearing on lines above 40 m³/s, by species | **fails: the finding** |
| 288 to 295 | the test, run | hold |
| 296 to 300 | code of the helper | hold |
| 301 to 308 | the tests, run; the script | hold |
| 309 to 313 | the same | hold |
| 314 to 323 | the same; `fresh`'s range builder | hold |

Of 323: 314 hold, 8 carry no claim (1, 25, 37, 110, 153, 157, 185, 209) and 1 fails (287).

## Other copies of each changed fact

Every tracked file outside `planning/`, `data-raw/logs/` and `CLAUDE.md` was searched line by line. The searches also return the branch's new statements, which is the control.

| fact | searched for | stale copies |
|---|---|---|
| WCT's rearing maximum in `default` | cutthroat or WCT with 40, with the column's name, and with limit, cap, maximum, open or upper; lists of the rearing maxima; "no fish record"; README and manifest of every bundle that extends `default` | none. 40 remains in the three bundles that keep it, in the test that pins them, in the tests that put the old limit back, and in text that says it was the old value |
| the same in `default_tuned` | the same, and "three open maxima", which still counts chinook, coho and steelhead alone | none |
| the review bundle's one cell | "two cells"; every mention of the bundle in `R/`, `man/`, `RUNBOOK.md`, `research/`, `data-raw/` and the tests | none |
| the two contracts' words | "not checked", "part of that count", large rivers, margins, Elko Dam, "seven limits" | none. There are still seven limits |

## Checked, with nothing else found

- The four changed test files and `test-dictionaries.R`, run on a scratch copy of the branch head: 456, 223, 147, 118 and 536 expectations, none failed, one test skipped in `test-lnk_review_build.R`.
- The checksums of the three thresholds files match their manifests.
- The earlier rounds' fixes, each at its source: "unregulated" and the Elk's caveat, the lines the 896.2 km counts, the build date and version, section 8 of `default_vs_bcfishpass.md`, the comments on a blank maximum, chinook's near-river pair, cutthroat's and coho's minima, and "what it rests on is not known". All hold.
- Private text in the added lines, searched for home and scratch paths, network and email addresses, ports, host labels, tunnels and credentials: none added. One host label sits in a research header line this diff edits (`research/habitat_baselines.md:3`) and was there before.
- The whole suite was not run again. All database reads were read-only.
