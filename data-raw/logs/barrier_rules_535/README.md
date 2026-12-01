# What the province's crossing result reads (link#341, #535)

Run 2026-12-01 on m4's local fwapg, against the PSCIS assessment load of
2026-11-30 (`whse_fish.pscis_assessment_svw`, 19,905 rows, content md5
`23b82a50aa0c7beb1b1db5c6151bc9fd`, bc2pg, no version handle). Read-only.

| file | what |
|---|---|
| `province.sql` / `province.out` | the result against the final score by structure type; which measurements are present; remediated or re-assessed crossings; how many assessed crossings leave or join the set the province's current result gives, under each rule set put to the owner (decision 2 of #535) |
| `protocol.sql` / `protocol.out` | the five component scores recomputed from the measurements by the province's protocol (BC Ministry of Environment 2011, Table 2), read as its text says and as the stored scores apply it |

`province.out` reproduces the planning probe of 2026-11-30 (#535's
`findings.md`) on every number.

Results:

- The original result is the final score's class on 12,948 of 12,949 scored
  assessments (one `UNKNOWN` scores 34).
- Recomputed by the document's text, 1,792 of the 11,963 assessments carrying
  every measurement get another final score, all at a class bound or on
  embedment. Read as the stored scores apply it (a bound goes to the higher
  class; full embedment needs both 30 cm and 20 % of the diameter), 2 differ.
- Outlet drop above 0.6 m or slope times length above 120, in place of the
  result: 9,429 of the 11,997 assessed crossings the province's current result
  puts in the barrier set leave, 41 join. Added to the result: 41 join. Score 20
  or more only: 1,667 leave. These read the province's result as published;
  `default` applies `user_pscis_barrier_status.csv` first, which takes 34
  assessed crossings out of the set and puts 243 in.

Decided 2026-12-01 (owner, #535): `default` keeps the province's result as its
one crossing rule. No crossing rule file changed. Write-up: `research/barrier_rules.md`,
"Which crossings are human-made barriers".

Usage: `psql -h localhost -U postgres -d fwapg -f province.sql > province.out`,
and the same for `protocol.sql`.
