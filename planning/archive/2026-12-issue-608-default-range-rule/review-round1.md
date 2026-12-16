# /code-check branch, round 1 — #608 (base 98975d2b)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of every H3 under `## Mechanisms` (14), table rows skipped; none of the `## Rules that stand alone` / Security / Spreadsheets headings read (about 20 not read).
- code-check-shell.md: read "`mktemp` template needs enough X's…", "`a && b || c` runs `c`…", "A failed `cd` lets every later command run…", "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE"; about 115 headings not read.
- code-check-r.md: read by index only for "A `data-raw/` script must load the source tree…", "An `information_schema` lookup by the literal table name…", "`$` on a list partial-matches…"; the rest (about 140 headings) not read.
- code-check-spatial.md: no heading applies (no spatial code in the diff); none read.

## Findings

- **[severity: bug]** data-raw/logs/known_habitat_603/README.md:53-54 — "`run_2.sh` built BABL in both arms under a 180 min bound; no single statement then ran past the sampler's 90 min start." Both halves are unsupported. (1) The sampler does not start at 90 min: `data-raw/wsg_run_one.R:136-137` sets `stall_after_min <- min(10, bound_ms / 60000 / 2)` when `LNK_STALL_AFTER_MIN` is unset, so under a 180 min bound it starts at 10 min. (2) The committed `run_2.log` cannot show whether any statement ran past that start: `build.sh:27` keeps only lines matching `^\[wsg_run_one\]|rror|TIMEOUT|arn` on a successful build, which drops every `[wsg_stall]` line, and the "stall samples:" line `wsg_run_one.R:191-192` prints only on a TIMEOUT. The per-group logs that held the samples were `mktemp` files (`build.sh:25`) that were never committed. Given that run_1's KO statement ran the full 30 min, the step very likely did pass 10 min in run_2, so the sentence states the opposite of what probably happened. The same truncation affects the claim at README.md:52-53, "the only active backend in every stall sample" (repeated as "ran 30 min alone" in CLAUDE.md's new Facts bullet): on failure `build.sh:29` prints only `tail -15` of the group log, so `run_1.log` holds the 11 samples from 14:31:32 to 14:41:32, while the statement started at 14:11:51 and the sampler started at 10 min (about 14:21:51). The first ten samples are not committed. `findings.md`'s draft ("for its last 10 min") states what the log supports; README.md and CLAUDE.md do not.
  - **Rule:** code-check.md "Verification that reads its own output" ; code-check.md "A wrapper's exit is not the work"

- **[severity: security]** data-raw/logs/known_habitat_603/run_1.log:1 and run_2.log:1 — each opens with the `df -h /` output (`run.sh:12`, `run_2.sh:14`), which gives the measuring host's disk device, total size and free space. That is a host spec in a public repo. No other committed log under `data-raw/logs/` carries such a line. Drop the `disk:` field from both logs, or replace it with a statement that the free space passed a threshold.
  - **Rule:** none

- **[severity: fragile]** CLAUDE.md:22 — "inherited by its five children". `default_minimal_mad` extends `default_minimal`, not `default` (CLAUDE.md's #601 block calls it "the first shipped bundle three deep"). So the five bundles are four children and a grandchild. NEWS.md lists the five as "inherited by", which is accurate.
  - **Rule:** none

- **[severity: fragile]** planning/active/findings.md:70 (the BABL kokanee issue draft, to be filed) — "MORR 4.7 each". `stamps.csv` records MORR at 4.7 (main) and 4.6 (branch), and README.md:55 says "4.6 and 4.7". A minor point, but the draft goes out as an issue body.
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/known_habitat_603/seed.R:4-6 — the header copied from #584 says "schema_groups.csv records which is which", but there is no `schema_groups.csv` in `known_habitat_603/`, so the file it cites does not exist. The equivalent record here is `seeds.csv` and the README.
  - **Rule:** none

Checked and holding:
- Every km delta in CLAUDE.md, NEWS.md, the config comment, both READMEs and the RUNBOOK against `km_main.csv`/`km_branch.csv`. BABL PK +1.077 and SK +1.089, MORR CO +2.471 and SK +0.470; accessible and rearing km are equal for every species.
- The match with #584's `contain_round` arm in `../known_habitat_573/km_default_arms.csv`.
- The 96.641 / 97.730 / 97.76 / 100.467 km and the 0.03 km, the 0.89 km segment, the 1.089 km and the two segments, all against `babl_sk_*.csv` and 573's overlap arm.
- The 28 table-groups with six differing, and the 15 moved segment-species: all false to true spawning, all `m_contain` FALSE and `m_round` TRUE.
- Tokens equal at main and the branch (`vocabulary.txt`), and identical seed row counts in both arms (run_1.log:2-4, run_2.log).
- The fresh v0.60.1 names `.frs_connected_waterbody()` and `pg_temp.frs_qual_spawn_<sp>`.
- RUNBOOK §3 and §7 placement.
- Test edits: every override now differs from what it inherits, and no variable is shadowed in the connect and classify blocks.
- The `~` drop in `R/lnk_config.R:271-273`.

index, diff and changed files read from file
