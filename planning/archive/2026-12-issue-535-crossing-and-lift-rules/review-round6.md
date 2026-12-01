# Code-check round 6 — branch 535-backlog-move-23-which-crossing-and-lift (commit bf3a566f)

## Checklist read

- code-check.md: "One fact derived twice" and "A guard's scope, escape hatches, and remedies", both read in full.
- No other heading was read. The commit changes prose in two files and adds one review file. It touches no code, SQL or shell.

index, diff and changed files read from file

## What was checked

**The sentences bf3a566f leaves**

- **research/barrier_rules.md:43.** It says "102 of the 123 rest on two or more salmon records and open 1,402 km alone; the other 21 need a steelhead record (224 km more)". This holds.
  - `run/subset_salmon/candidate_totals.csv` gives count3 102 and 1401.945 km.
  - `run/candidate_totals.csv` gives 123 and 1626.235 km. 1626.235 − 1401.945 = 224.29.
  - In `run/count2_lifts.csv`, restricted to `opens_bt_water & bt_present_in_holder`, all 102 `salmon` lifts have `n_salmon` ≥ 2.
  - Each of the other 21 has `n_salmon` ≤ 1 and `n_steelhead` ≥ 1, so it needs a steelhead record to reach two.
- **The README table "What the 123 rest on".** It now reads "two or more salmon records | 102 | 1,402" and "... and the lifts that need a steelhead record | +21 | 1,626". The rows add up (102 + 21 = 123), and the cumulative km is the full candidate total.
- **Other text in the same paragraphs.**
  - "The 21 lifts not resting on salmon stand on 28 of them, 3 adult or spawning" agrees with `run/steelhead_records_distinct.csv` (28, 3). The 3 are Shakan Creek's 2 and HOMA's 1, the latter shared by four nested lifts.
  - The 402 / 6 figure is unchanged and agrees with the same file.

**Remnants in the branch's added text.** I grepped `git diff 153f6154...HEAD` (planning/ excluded) for the following strings:

- `1,443`, `1443`, `+20`, `Shakan`, `183`;
- `juvenile, other`, `unstaged`, `adult steelhead`, `resting on adult`, `41 km`;
- `steelhead_other`, `steelhead_adults`, `subset_salmon_adults`, `only_salmon_adults`.

Every hit is a data row in a committed CSV, or the class literal in `records.R:98`. None is a sentence in:

- NEWS.md, CLAUDE.md or RUNBOOK.md;
- research/barrier_rules.md;
- either log README;
- the acc-v9 vocabulary row;
- the lift CSV's notes.

No written sentence quotes a class name (`steelhead_adults`, `steelhead_other`) or a file (`split_rests_on.csv`, `only_salmon_adults.csv`, `subset_salmon_adults/`) that the text no longer defines.

**Copies elsewhere.** These still agree with the data:

- NEWS.md: "the 21 lifts resting on steelhead stand on 28 steelhead records, 3 of them adult or spawning".
- CLAUDE.md:22's 253 / 102 / 1,402.
- The 102 / 1,402 in the vocabulary row and the CSV notes.

**Not wrong, noted only.** `run/only_salmon_adults.csv` and `run/subset_salmon_adults/` stay committed, and no text describes them any more. Neither does any committed script write them; `only_salmon.csv` is in the same position, as before. No claim rests on either.

## Clean

No issues found.
