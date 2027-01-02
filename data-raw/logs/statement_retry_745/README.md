# A stuck group is built once more: the proof on real groups (#745)

Run on 2027-01-02, 19:31 to 20:06 UTC, on the local database with no other build on it, into a scratch schema
(`fresh_745`, dropped since). link 0.130.0 at `7a9bfd96`, fresh 0.68.1 at `4102bbc9`, bundle `default`, bcfishpass
reference `v0.7.15-60-gff36d9f`, statement bound 2 minutes. The groups are NBNK and EUCH, in that order. The stuck
statement is `LNK_TEST_STALL_WSG`'s sleep in the two driver runs, and a real `DELETE` held by another session's lock in
the third proof.

EUCH reads 23 groups that are not in the schema, so its access is not a product; NBNK reads no other group. Home
paths and host names are redacted, and the host logs are cut to the lines that tell the order of events.

| proof | what it showed | files |
|---|---|---|
| NBNK stuck on its first try alone (`NBNK:1`) | cancelled after 2.0 min, built on the second try in 1.1 min, then EUCH; run complete, exit 0; the summary names NBNK with both tries | `driver_first_try.out`, `20270102_193154_*`, `verify_20270102_193154-393728bb.txt` |
| NBNK stuck on both tries, same schema | two tries, each cancelled after 2.0 min, and no third; EUCH still built; INCOMPLETE, exit 1; NBNK named as holding an earlier run's rows; its one sample file holds two backend pids (60167, 60371) | `driver_both_tries.out`, `20270102_194241_*` |
| EUCH cancelled part way through saving its rows | the first try replaced 4 of the 12 tables that hold rows for the group and left 8 as they were; after the second try all 19 tables match a clean build, and no other group's rows moved | `persist_proof.out`, `persist_*.log`, `verify_20270102_195829-745proof.txt` |

`study_area_verify.sql` passes on the first and third run. Two things to know when reading those files:

- the third proof builds without recomputing, so EUCH was recomputed by hand before the check. Before that the check
  refused, rightly: EUCH "modelled but not recomputed", and 24 segments not settled on access
- the first run was checked after the third proof, so the EUCH rows its file judged are the third proof's
- the third proof's log holds the first try's open row, which the check reads as superseded by the second try's

To run them again: `driver_proof.sh <NBNK:1|NBNK> <out file>` and `persist_proof.R`. Both refuse beside
another build, known by its process name or by a statement or transaction it has open.
