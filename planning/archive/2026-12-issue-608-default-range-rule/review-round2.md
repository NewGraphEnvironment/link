# /code-check branch, round 2 — #608 (base 98975d2b)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of every H3 under `## Mechanisms` (14), table rows skipped; the `## Rules that stand alone`, Security and Spreadsheets headings not read (about 25).
- code-check-shell.md: read "`mktemp` template needs enough X's, and a failed `mktemp` leaves an empty var", "A failed `cd` lets every later command run in the directory you were already in", "`a && b || c` runs `c` when any step before the `||` fails", "`grep -c` prints the count AND exits 1 when it is zero"; about 120 headings not read.
- code-check-r.md: by index only, for "`$` on a list partial-matches, so a longer sibling key answers for a missing one" and "A `data-raw/` script must load the source tree, not the installed package" (checked against `.lnk_range_mode()`, which reads `[[`, and the scripts, which `load_all()`); about 145 headings not read.
- code-check-spatial.md: no heading applies (no spatial code in the diff); none read.

## Round 1's fixes, checked

- README.md's BABL paragraph: now says what `run_1.log` holds (11 samples, 14:31:32 to 14:41:32, statement start 14:11:51; `n_active` 1 in each, which `R/lnk_stall.R:60-62` counts over active backends in the current database other than the sampler) and that `run_2.log` cannot time the step. Holds.
- The `df` field: gone from `run.sh`, `run_2.sh` and line 1 of both logs. Holds; nothing else in either log describes the host's disk.
- CLAUDE.md "the five bundles that extend it": holds, since `default_minimal_mad` extends `default` through `default_minimal`.
- seed.R header now cites `seeds.csv`, which exists. Holds.
- findings.md "MORR 4.7 and 4.6": see finding 2. The committed logs and `stamps.csv` give different numbers for the same build.

## Findings

- **[severity: fragile]** data-raw/logs/known_habitat_603/run_2.sh:2-4 — the header says main's BABL took the kokanee step past the 30 min bound "alone on the database". That is the claim round 1 found unsupported. The fix removed it from CLAUDE.md ("ran 30 min alone") and NEWS.md ("alone in a first attempt"), but this copy, one file over, still carries it. `run_1.log` keeps samples only for the statement's last 10 min (14:31:32 to 14:41:32 of 14:11:51 to about 14:41:51), and `n_active` counts the fwapg database only (`R/lnk_stall.R:60-62`), not the server. The README and findings.md wordings ("in the stall samples `run_1.log` keeps … its last 10 min") are the supported form.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (enumerating every restatement of a claim, not only the place that was fixed)

- **[severity: fragile]** data-raw/logs/known_habitat_603/README.md:48 and :56, CLAUDE.md:28, planning/active/findings.md:70 — the build minutes come from two sources that disagree, and the text does not say which one it quotes. `stamps.csv` (read from each schema's `log`) gives BABL branch 121.8 and MORR main 4.7 and branch 4.6. The committed `run_2.log` prints `[wsg_run_one] BABL done in 121.9 min (persist=zz608_branch)` and `MORR done in 4.7 min (persist=zz608_branch)`, and `run_1.log:8` prints MORR main 4.7. So the log in the directory, the only other record a reader can check, shows 121.9 and "4.7 each", which is what findings.md said before round 1's fix #4. The README also lists "MORR … took 4.6 and 4.7 min" right after "123.9 min at main and 121.8 at the branch". Read in that order it pairs 4.6 with main, while `stamps.csv` has main at 4.7. The fix: name `stamps.csv` (`log` minutes) as the source of the minutes, and give MORR in main-then-branch order (4.7 and 4.6), or "about 4.7".
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** NEWS.md:4 — "exact containment, the earlier rule, missed segments whose ends lie under a metre outside one". This reads as saying `contain_round` credits any such segment, and it does not. `.lnk_range_pred("contain_round")` (`R/lnk_habitat_gate.R:245-248`) compares `round()`ed ends. A segment whose end lies 0.6 m past a reach end at 100.0 (100.6 rounds to 101) is still refused. In practice the rule reaches ends up to about half a metre outside, depending on where the measures fall against the rounding. The measured segments all lie 0.09 to 0.36 m outside (`moved_main_vs_branch.csv`, length minus `known_overlap_m_summed`), so the data is unaffected. The sentence is user-facing, though, and the plan review had already corrected the same overstatement in the option text to "within half a metre" (`review-plan.md`, Assumption finding). The README's "two segments whose ends lie under a metre outside a listed reach" is descriptive of those two segments and holds.
  - **Rule:** none

Checked and holding (beyond round 1's list):
- The km deltas, 96.641 / 97.730 / 97.760, the six differing table-groups (MORR 10 + 2 + 12, BABL 1 + 2 + 2) and the 15 moved rows, recomputed from the CSVs. The MORR CO moved lengths sum to 2.472 km against +2.471.
- `known_habitat_573/km_default_arms.csv`'s `contain_round` arm equals this move's deltas. The 5.7 to 6.9 min BABL `default` builds come from #584's logs (5.7, 5.8, 5.8, 5.9, 6.9).
- fresh v0.60.1 `R/frs_habitat.R:2034-2159`: `.frs_connected_waterbody()`, `pg_temp.frs_qual_spawn_<sp>`, the `spawn_upstream` CTE and `fwa_upstream()` are as findings.md's draft describes.
- The `REAR`/`ACCESS`/`SPAWN` tokens (`R/lnk_pipeline_mapping_code.R:216-221`).
- `vocabulary.txt`: every bundle's tokens are equal at main and the branch. No shipped child sets `habitat_range_mode`.
- RUNBOOK §3 (line 430 on) and §7 (line 1876 on) hold the two edited paragraphs. No roxygen or other prose still says `default` uses exact containment (NEWS 0.107.x's line is history).
- Tests: each "no key" case now uses a child with `~` or a NULL'd loaded `default`, and each override sets a mode other than the one it replaces. `.lnk_range_mode()` reads `[[`, so partial matching cannot answer for an absent key. The `~` merge drop is at `R/lnk_config.R:271-273`.

index, diff and changed files read from file
