# Code-check round 5 (enumeration): what changed between `ec5020db` and `f314b65f`

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python; nothing applies).
- `code-check-r.md`: read by heading: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "`sort()` and `order()` collate by `LC_COLLATE`", "`system2(stdout = TRUE)` warns on a non-zero exit", "`utils::URLencode()` returns its input unchanged", "chromote waits on a private event loop". 136 of 142 not read.
- `code-check-shell.md`: read by heading: "Quoting", "`mktemp` template needs enough X's", "BSD vs GNU sed/grep portability", "A second `trap … EXIT` replaces the first", "`grep -c` prints the count AND exits 1", "A variable in a sed replacement is parsed", "`a && b || c` runs `c`", "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE". 71 of 79 not read.
- `code-check-spatial.md`: read by heading: "Headless Chrome's `--screenshot` captures a MapLibre map before it draws", "tippecanoe stamps its command line", "sf: `st_join(largest = TRUE)` ignores the join predicate". 100 of 103 not read.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (tables skipped), and "Documentation Staleness", "Gitleaks pre-commit hook", "An assertion that matches an interpolated value cannot see the claim around it". 22 of 39 not read.
- index, diff and changed files read from file

## Enumeration

Set size: **137 members** = 100 sentences or rows (A), 17 stale-copy searches (B), 14 code questions (C), 6 kinds of private text (D). A member marked **F1** to **F6** has a finding below.

### A. Sentences and rows (100)

**`data-raw/logs/elk_review_700/README.md` (54)**

| # | claim | verdict |
|---|---|---|
| 1-2 | question: tuned beside `default` in four groups, none models WCT | true: WCT rows in the export are ELKR's 38,402 only |
| 3-6 | 2,514.9 / 2,049.3; both 1,935.6; 579.3 and 113.7 | true, `review/wct_km.csv` and `review_set/elk.csv` |
| 7-8 | only the map reads the bundle; nothing but WCT rearing and its mapping code moves, +630.2, none lost | true, `review/checks.csv` |
| 9 | five groups exported, graded, published | true, the three publish logs |
| 10 | one clean commit `ca2a9ba1`, fresh 0.62.0, one host | true, `builds.csv`, `verify/` |
| 11-15 | the five run rows: groups, run_uid, minutes (73, 10, under 1, 11, 44) | true, `steps.tsv`, `_run_wsgs.tsv`; "11 its walk reads and the 3 those read": the dependency map gives ELKR 11, and outside those only DUNC, KETL and SLOC |
| 16 | `cuts.R` holds 38,402 segments and access to the export first | true, `cuts.csv`, `steps.tsv` order |
| 17-19 | a newer version at the source refused the next step; the rest ran on the version `default` and `tuned` read; nothing reloaded | true: observations version and etag are equal in the published `default`'s run record, `tuned`'s and `review`'s `log_input` |
| 20 | two refused starts, neither built anything | true, `steps.tsv`, both `_phases.tsv` |
| 21-22 | verify passes for each run; minimal's downstream check overridden by design | true, four `verify/` files |
| 23 | launched with a written pre-run-gate note | true |
| 24-26 | the three rows of the WCT table | true, `wct_km.csv` |
| 27-29 | 530.8 = 74.3 (Elk River, 45 to 56 m³/s, drawn by `default`) + 456.5 | true: 197 segments, all named Elk River, 45.49 to 55.47 m³/s, `default` draws all 197 |
| 30 | 150.0, 253.9, 47.8, 4.8 by slope | true, sums of `wct_gains.csv` |
| 31 | 99.4 km pass the old limits or a rule that takes none, and join | true as numbers (99.378); see F1 for 1.07 km of it |
| 32 | little above 20 %, since access treats steeper as a barrier | true, `parameters_fresh.csv` WCT 0.2 |
| 33-35 | spawning 269.4 / 21.5; 263.1 under the minimum flow; same limits by flow and by width | true, `wct_spawning.csv` (269.42, 21.51, 263.07) |
| 36-37 | six groups; grades withheld because the curve does no better than no rule | true, the knowledge repository's grading rule |
| 38-39 | review: 18 checks; control equal, ELKR only WCT | true |
| 40-41 | parent: 13 checks; 11,455; +1.1, +19.7, −5.8 | true, `parent/habitat.csv` |
| 42 | four altered copies each fail | true (`gain` also fails the mapping check) |
| 43 | six gained segments, wetlands of 2.3 to 6.4 ha, "pass no tuned limit" | sizes true (2.32 to 6.42); the last clause false: **F2** |
| 44 | the control draws 124 such lines under the minimum flow | true: 121 of edge type 1000 and 3 of 1100, wetland of 1 ha or more |
| 45 | the export check, the four groups, no other entry changed, 3,110 md5s | true, `publish/` |
| 46-47 | 902,391 rows; ELKR's four graded keys and their reasons | true: 1,055,999 − 4 × 38,402; `elk.csv` |
| 48-49 | made at `5e98708b`; 1,941,640 rows, 237,591 segments, 77.0 MB, 26 checks, 1,711,228 unchanged | true, receipt, `build.log`, `verdict.csv` |
| 50 | tiles: 78.1 MB, 18 checks, fails on the altered set | true |
| 51 | opened "for five keys", every segment equal | equality true; five screens on four keys: **F3** |
| 52 | read back as sent, unsigned refused | true, both publish logs |
| 53 | scripts say how they are run; `elk.csv` has "every species and stage" | first true for all eight; second false: **F4** |
| 54 | `habitat_classes.csv` counts and does not judge | true |

**`CLAUDE.md` (18)**

| # | claim | verdict |
|---|---|---|
| 55-56 | the bundle; the set and tiles read it | true, `config.yaml`, `keys.json` `config_tuned` |
| 57 | underpowered, "so" no other bundle takes it "and its grades are withheld" | the cause of the second is another: **F5** |
| 58-59 | the set's counts, 14 keys; the km | true |
| 60 | published; `keys.json` carries seven limits | true, 7 in the file |
| 61 | no token, no other `config_hash` moves | true: no other bundle's file but a README changed; `default_tuned_parent`'s hash equals the 2026-12-28 builds' |
| 62-64 | owed | consistent with the task plan |
| 65 | 263 of 269 km | true |
| 66 | lake and wetland rules take no limit | true, fresh 0.62.0 |
| 67 | the input check compares at each launch | true, `minimal_refused.log` |
| 68 | 38 groups at the old limits, all but the four and the 15 | true: 57 groups, 19 at the current hash, 38 at the older |
| 69 | young chinook and coho above the limits, steelhead not told, two reports | true, `research/large_rivers.md` in the (public) knowledge repository |
| 70-72 | the tiles and set blocks: counts, sizes, groups, config | true |

**`RUNBOOK.md` (15)**

| # | claim | verdict |
|---|---|---|
| 73 | "every bundle but three" | true, by the resolved tokens in the tests |
| 74-76 | inherits the second's networks; the review bundle's paragraph; what `run.sh` does | true (`run.sh`, `cuts.R`); the config name tells the two apart as well, harmless |
| 77 | a gain outside the limits is not yet a fault | true |
| 78-79 | the set's two configs, five groups; four, six and ten rows | true: 4, 6, 10 by group in the parquet |
| 80 | no rows for CM, KO, PK, RB; WCT in ELKR alone, drawn whole, withheld | true, `keys.parquet` |
| 81-82 | the order after a new build; what a new build stops | true, both renamed to the config now read |
| 83 | 61 MB against 442 for the first four | true, 60.9 at the first build |
| 84 | 1,276 of 78,273 km | true, 1,276.2 of 78,273.2 |
| 85 | 66 rows of 1,941,640; none draws or is graded | true, 66 and 0 |
| 86 | `keys.json` and its seven limits | true |
| 87 | the threshold file's origin; the config list's new row | true |

**`NEWS.md` (6), `research/` (4), `default_tuned/README.md` (1), `.gitleaksignore` (1), `tiles_screens.R`'s header (1)**

| # | claim | verdict |
|---|---|---|
| 88-93 | NEWS: groups, bundle, 2,515 / 2,049 / 1,936, set and tiles, seven limits with three new, `--underpowered=`, nothing else moves | true; withholding is listed after a comma and not as an effect, so it stands |
| 94 | `minimal_network.md` header | true |
| 95 | "The same holds in a fifth group" | its own figures true; what it points back to is not: **F6** |
| 96 | the cutthroat paragraph | true |
| 97 | `research/README.md` row | true |
| 98 | `default_tuned/README.md` WCT parenthesis | true |
| 99 | `.gitleaksignore` | true: line 5, and the value is `keys.parquet`'s sha256 as the set's proof read it |
| 100 | "one screen per key" | false: **F3** |

### B. Other copies of the changed facts (17 searches over tracked files)

| # | searched | verdict |
|---|---|---|
| 1-5 | the old row count, segment count, key count, atlas km, set and tile sizes | left only in #332's, #690's and #694's evidence folders, released NEWS entries, and #700's own scripts and README, where they describe the replaced set. Allowed |
| 6 | 64 rows accessible false | #332's evidence only. Allowed |
| 7 | 45 groups | #690's evidence only (and unrelated run logs). Allowed |
| 8 | four or fourth limit | the dated #690 status block. Allowed |
| 9 | every bundle but one or two | an old review file. Allowed |
| 10 | `default_tuned_parent` as what the set reads | released NEWS entries, and CLAUDE's "until then". Allowed |
| 11 | `default_tuned_parent` in R, man, drivers, bundle READMEs | current |
| 12 | "four groups" for the grades or the map | dated blocks (#540, #690) and research rows on their own four. Allowed |
| 13 | WCT "has keys and no groups" | none left |
| 14 | "large rivers not studied yet" | none left |
| 15 | the contracts' km, groups and limits | current; the seven limits equal those in the published `keys.json` |
| 16 | the parent-gradient bundles listed elsewhere | `research/output_vocabulary.md`'s table is dated by its tokens. Allowed |
| 17 | the reason WCT's grades are withheld | both contracts, the README and the published limits agree; `CLAUDE.md` does not: **F5** |

### C. Code changed (14)

| # | question | verdict |
|---|---|---|
| 1 | does the review config resolve its rules to the file `proof.R` reads | yes, `default_tuned/rules.yaml`, for the review and the parent bundle; unchanged since `ca2a9ba1` |
| 2 | does fresh's rule function pick the limit-free rules | yes: of five rear rules only the wetland and lake ones |
| 3 | is the compiled condition right (alias, areas, edge types) | yes: 1000 and 1100 in wetlands of 1 ha or more; the lake list in lakes and reservoirs of 10 ha or more |
| 4 | a NULL waterbody key | coalesced to false |
| 5 | can the gain check fail | yes: it failed on the first run, and on the altered copy with 1 |
| 6 | does the alteration still test it | yes: it takes a segment that fails both conditions |
| 7 | does it see every gain no rule admits | no: **F1** |
| 8 | the nearness check | can fail; unchanged but for the renamed column |
| 9 | `tiles.sh` `build`, `publish`, `screens` | under `pipefail` a failed driver stops the step |
| 10 | `tiles.sh` `prove` | the altered run must fail, and must print a FAIL line or the step stops |
| 11 | the temp folder and its trap | one trap, made before use |
| 12 | `tiles_screens.R` join and count | a missing or unequal segment, or none read, exits 1 |
| 13 | signed addresses | never printed; a page error is reported without its text |
| 14 | chromote waits | on the page's own flags, not a fixed delay |

### D. Private text in what was added (6 kinds)

Home paths, host addresses, private repository names and URLs, e-mail addresses, credentials, connection details, over every added line, the run logs and planning files included. Nothing found beyond the shortened home folder and the host label the repository's logs already carry.

## Findings

- **[severity: fragile]** `data-raw/logs/elk_review_700/proof.R:257` (used at 269 and 314) — F1. The gain check still names some of the sources of rearing and not all. `pass_new` tests slope and flow and never whether a limited rule reads the segment's edge type, so a gain on a line no rearing rule reads passes. Three gains do: segments on `blue_line_key` 356528437, edge type 1410, 1.07 km. No WCT rear rule reads 1410. They rear because known habitat (`user_habitat_classification.csv`, 0 to 1,075 m on that line) is set before connection, and the new rule connects them. The gains are right, but the proof reports "0 do not" without having tested it, and `--alter=gain` cannot show the gap, since it picks a segment that fails the limits. Compile the limited rules' edge types too, and name known habitat as the third source. Rounds before this one, and the rebuild since, changed this check already.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** `data-raw/logs/elk_review_700/README.md:53` — F2. "Six gained segments … pass no tuned limit" is false. All six pass the tuned slope limit (0 to 5.6 % against 25 %) and there is no upper flow limit; they fail one, the minimum flow (0.0006 to 0.0127 against 0.03 m³/s). A reader would look for steep lines. `planning/active/findings.md:53` has the same words. Say they are under the minimum flow.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** `data-raw/logs/elk_review_700/README.md:65`, `data-raw/logs/elk_review_700/tiles_screens.R:3` — F3. "for five keys" and "one screen per key": there are five screens on four keys (WCT rearing, WCT spawning twice, bull trout rearing, grayling rearing; `tiles/screens.csv`). Ten of the 14 keys were not opened, not nine.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** `data-raw/logs/elk_review_700/README.md:70` — F4. `review_set/elk.csv` does not have "every species and stage". It has the six with a key (bull trout, grayling and WCT, two stages each). ELKR's build also models rainbow trout, which rears on 2,014 km there, and kokanee; both are absent. A reader would take rainbow trout as not modelled. Say "every species and stage with a key".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** `CLAUDE.md:22` — F5. "The rule is underpowered (six groups), so no other bundle takes it and its grades are withheld" gives the wrong cause for the second half. Grades are withheld when a key's curve predicts held-out visits no better than no rule does, whatever its status: coho rearing is `tuned` and withheld in the same set. Both contracts, the evidence README and the published limits give the right cause. As written, a retune on more groups would be expected to release the grades.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** `research/minimal_network.md:110` — F6. "The same holds in a fifth group" follows, in the same list, "Every habitat difference is explained: … none otherwise", and that does not hold in ELKR. `parent/habitat_classes.csv` counts 7 segments (5 WCT, 2 bull trout) whose rearing moved on an unchanged gradient in a cluster that holds no changed one. The proof counts these and does not judge them, which is accepted; the research file claims the opposite by reference. Limit the sentence to segments and access, or give the 7.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
