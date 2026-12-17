## Outcome

Backlog move 38 (#608) landed batch 51, #603: `default` matches a segment to a range of
`user_habitat_classification` by `contain_round` (measures rounded to the metre, bcfishpass's
join), on the owner's answers at the plan gate (decision 1 a; the two standalone `default_*`
copies keep `contain`, 2 a; no further groups measured first, 3 a). Five tests that read
`default` as a bundle with no key now read a child writing `habitat_range_mode: ~` or a loaded
`default` with the key removed, and pin `default` to `contain_round`; removing the key fails 8
assertions. No token moves; `config_hash` moves for the `default` family. Learned on the way:
BABL under `default` now takes about two hours, because fresh's kokanee connected-waterbody
spawning step is slow there since kokanee returned (#553), and it fails the provincial runs'
30 min statement bound; an issue is drafted in `findings.md`, not filed. The review took three
rounds and ended on an enumeration of the 168 added prose sentences
(`review-enumeration.md`, `review-verdict.md`).

## Measurement

BABL and MORR built under `default` at main (no key) and the branch (`contain_round`), fresh
0.60.1: only spawning, and the mapping codes that follow it, move, on the 15 segment-species
that match a listed range on rounded measures and not exactly (0.09 to 0.41 m outside it).
Spawning km: BABL PK +1.077, SK +1.089; MORR CO +2.471, SK +0.470; accessible and rearing km
unchanged; equal to #584's `contain_round` arm built before `acc-v10` and kokanee. BABL's
listed sockeye spawning credited: 96.641 to 97.730 of 97.76 km on its segments. BABL took
123.9 and 121.8 min against 5.7 to 6.9 in #584's builds; its first attempt failed at the
30 min bound in `frs_qual_spawn_ko`, so it was rebuilt under 180 min.

## Evidence

`data-raw/logs/known_habitat_603/` (its README indexes it)

## Owed

- The pre-run gate before the next provincial run (`inst/extdata/` changed); move 17's runs re-model every `default`-family group at the new `config_hash`.
- The trial tiles for BULK and MORR under `default` at `s3://fresh-bc/habitat-trial/fwa/v1` (#593) were built before this rule; a rebuild of them, if wanted, waits on the owner's word.
- Drop the scratch schemas `zz608_main`, `zz608_branch` (and any BULK arm) and this move's worktrees on m4, on the owner's word.
- The BABL kokanee-step issue (draft in `findings.md`), filed on the owner's word.

Closed by: the pull request for branch 608-backlog-move-38-default-s-known-habitat
