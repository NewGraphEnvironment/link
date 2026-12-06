# Code-check round 6 (#585): round 5's four fixes verified

## Checklist read

The four sentences and their sources. No checklist files were read this round: it is a narrow check of round 5's fixes (commit b7a99438).

## Clean

All four fixed sentences hold against their sources, and the fix broke no neighbouring sentence.

Each was re-counted from the source files, not taken from round 5:

- **Sentence 1, KO (line 50).** `presence_check_402/summary.csv` gives KO 4 cells present and 137 absent-recorded. `cells.csv` shows KO counting records in 140 groups: the 137, plus KOTL (147), NATR (5) and PARS (18). CARP, the fourth marked group, has none, so "137 more" is exact. From `disagreements.csv`, over the 137 KO absent-recorded cells: median `n_counting` is 11, 52 have `n_releases > 0`, and 92 of the 156 cells with five or more records are KO. The overlay's `ko` rows are the same four groups.
- **Sentence 2, promotion (line 50).** `summary.csv` gives CT `absent_recorded_promoted` = 2. `disagreements.csv` shows promoted absent cells only for CH (12), CM (17), CO (17), PK (32), SK (34) and CT (2). `species_modelled.csv` lists no CT row, and the file's line 7 says `default` does not model CT. Every other promoted species is modelled. "No group promotes steelhead" still holds: ST shows 0 promoted.
- **Sentence 3, 2026-11-23 decisions (line 94).** The tracker has exactly 16 rows with `review_date` 2026-11-23 (10 add, 4 keep, 2 remove):
  - 8 BT (CHIL, CLWR, EUCH, LKEC, LSAL, MUSK, SALR, STUL) plus CT FINL and LOMI: the ten in `decision_session/decisions.md` line 27, "Pending, to look into";
  - RB LPRO and UPET (`n_releases` = `n_records` at the first run; decisions.md line 21, deferred);
  - VICT DV, FINA ST, MFRA BT, UFRT ST: `presence_check_501/README.md` lines 12 to 14 (alias-code records, and VICT DV re-read as `absent_recorded`).

  10 + 2 + 4 = 16. The neighbouring "six … on 2026-11-29" matches the tracker's 6 `keep` rows on that date.
- **Sentence 4, the 24 cells (line 117).** `disagreements.csv` has 24 `present_unsupported` rows, and the paragraph now accounts for all 24:
  - **Removed (9):** UDEN ×6, then THOM CT, LNTH CT and BULL GR (releases only).
  - **VICT DV (1):** releases only; removed on 2026-11-01, added on 2026-11-23.
  - **Kept (9):**
    - KTSU CH and ST;
    - undated-only BT and DV: UEUT BT, UEUT DV, GUIC DV;
    - UEUT CT;
    - no records: DRIR CH, BBAR SK, TAYR ST.
  - **CLRH and DUNC CT (2):** releases only. "Held for the Columbia literature" (decisions.md line 23); tracker `keep` on 2026-11-29 (#515). Both are `t` in bcfishpass's copy and have no overlay row, so "kept present" holds.
  - **CARP KO (1):** pending, #516.
  - **LPRO and UPET RB (2):** removed on 2026-11-23.

  9 + 1 + 9 + 2 + 1 + 2 = 24. Line 47's split (12 with no record; 8 release-only; 4 undated-only) re-counts the same.

Note, not a finding: sentence 3's "the ten the first review had left pending" uses decisions.md's word, where "Pending, to look into" names exactly those ten. Counted as tracker rows, the first review left 13 pending outside kokanee and rainbow (`presence_check_501/README.md` line 10, "13 others on #402"). The other three are TURN ST, CLRH CT and DUNC CT, held for the literature and decided on 2026-11-29. The sentence is true against its cited source. "the ten the first review had left to look into" would leave no second reading.

Rule: none.

| sentence | source | verdict |
|---|---|---|
| 1. "KO is marked in four groups and recorded in 137 more, median 11 records; 52 of the 137 also hold release records" | `presence_check_402/summary.csv`, `cells.csv`, `disagreements.csv`; overlay `ko` rows | true |
| 2. "A promoted absent cell of a species the bundle models … (the 2 promoted CT cells change nothing: `default` does not model CT)" | `summary.csv` (CT promoted 2), `disagreements.csv`, `species_modelled.csv` | true |
| 3. "16 more on 2026-11-23: the ten … pending, the two rainbow cells …, and four … since #470 (VICT DV, FINA ST, MFRA BT, UFRT ST)" | tracker `review_date`/`decision`; `decisions.md` lines 21, 27; `presence_check_501/README.md` | true (wording note above) |
| 4. "CT in CLRH and DUNC were held, then kept present … 2026-11-29" completing the 24 | `disagreements.csv` (`present_unsupported`, 24 rows); tracker; `decisions.md` line 23; presence copy; overlay | true; all 24 accounted for |
