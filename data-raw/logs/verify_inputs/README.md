# The verify asks for the inputs' load times and every stream's access row

**Question.** Do the verify's new rules pass on healthy runs, and fail, each on its own message, when the one thing it asks for is missing?

**Answer.** Yes. On a province run of 241 groups from five hosts, `study_area_verify_negative.sh` passes: the healthy copy passes before and after the cases, and each of 6u to 6y fails on the message of the rule it tests. A group modelled again with its load times passes beside an older build that has none (6z).

Produced by `data-raw/study_area_verify_negative.sh <run_uid> <schema>` on 2026-12-29, read against persisted runs. It works on a scratch copy, which it drops.

| file | run | result |
|---|---|---|
| `20261229_verify_negative_province.txt` | `20261103_163715-269b585a` in `fresh_default`: 241 groups, five hosts, link 0.78.2 | passes; the three groups of cases that need a newer build are left unjudged |
| `20261229_verify_negative_newest-run.txt` | `20261229_065028-3e7a75b1` in `fresh_default_tuned_review`: 5 groups, one host, link 0.120.0 | every case but 6a and 6c, which need a second host and count as wrong without one |
| `20261229_verify_negative_rules-absent.txt` | the same 5 groups, against the verify from before the rules | 6u to 6y pass where they should fail: the cases do see the rules' absence |

The third file was made before 6z was written, so 6z is not in it.

**Do healthy runs pass?** Of the newest three labelled runs in each local schema, no finished group from 2026-10-27 on lacks a load time for the dams or the assessments. In five runs, two of the whole province, no stream lacks an access row (5,546,370 and 4,987,761 streams in those two schemas).

**Cost.** The whole verify on the province run, old and new in turn: 10.7 and 8.8 s before, 12.1 and 12.4 s with the rules.

Naming: `yyyymmdd_noun_verb-detail_target.txt`.
