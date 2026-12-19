# Enumeration of the branch's sentences (#638)

**It did not end the review.** Round 4 ran beside it and found two sentences wrong that the table below marks as holding: `NEWS.md` on how long stale mapping codes stay (a recompute clears them too), and `research/barrier_rules.md` on user-definite barriers at a crossing that counts (57 under `default_tuned`, 9 under the scenario). Both are corrected. Reading a sentence against what it names, by its own author, was not enough; round 5 goes over the set again with fresh eyes.

**The mechanism** (rounds 1 to 3): a narrower set stands for the wider one a sentence names, and the check is written over the same narrow set, so the two agree.

**The set:** every sentence the branch wrote or changed outside `planning/`, evidence tables and generated man pages, taken from the diff against the merge base by script, not by a word filter: 169 sentences in 26 files, at `4ddbac3f`. Each was read against what it names.

| where | sentences | read against | result |
|---|---:|---|---|
| `CLAUDE.md` | 11 | the measured tables, `lnk_barriers_unify()`, the publish driver, the bundle tables | 1 reworded: a token other than `NONE` was said to name "the next one that counts", which `REMEDIATED` does not |
| `NEWS.md` | 16 | the code of each bullet, crate's release, the unmoved change-tiles contract | hold |
| `R/` comments and help | 18 | the functions they document | hold |
| `RUNBOOK.md` | 17 | the rules file, the export SQL, the publish driver; `barriers_seed.R` run against the scenario (it refuses, naming `parameters_barrier_rules`) | hold |
| `data-raw/habitat_publish.R` | 1 | the key it writes | holds |
| evidence README | 33 | `measure/*.csv`, `builds/`, `tiles_check.txt`, `readback.txt`, by script | hold |
| evidence scripts' headers | 19 | each script's checks, and its outputs | hold |
| bundle README, `config.yaml`, configs README | 19 | the 14 rule rows, one by one | hold |
| `tiles_habitat_v2.yaml` | 12 | the builder and the three files read back | hold |
| `research/` | 13 | the measured tables; the user-definite count from the database | hold |
| test comments | 10 | the assertions beside them | hold |
