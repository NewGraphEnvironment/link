# Findings — Backlog sweep 2026-12-23 (#662)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## The append

As parked. The build wrote it with one umbrella (#664): batch 66 here is batch 65 in the file, 67 is 66, and batch 65 here is not in it (PR #663).

Each block goes into `planning/backlog.md` as written, `<move 50's umbrella>` and `<move 51's umbrella>` replaced by the numbers step 7 files.

Before the line that opens "How to use this file", with a blank line after it:

```markdown
**Verified:** 2026-12-23 against 29 open issues · **Produced by:** a read of the three open issues the file did
not place (#658, #660, #661) and their comments (none carried any); each premise against `origin/main` (750690a8,
link 0.114.1) or its source: four requests for the snapshot script's own CABD URL at one moment (2026-12-23) each
returned 2,593 dams, equal when matched on `cabd_id` (unique, none missing), in two different orders, and
`cabd_load()` (`data-raw/snapshot_bcfp_lib.sh`) still numbers them as they arrive while `.lnk_table_content_md5()`
hashes that number, so #661 is open and can stop any run on more than one host; `link_0.48.0.tar.gz` (7.4 MB) is
tracked at the root since 01686c904 and nothing in the repository names it, while `R CMD build` leaves a package's
own earlier builds out by itself, so #660 needs no `.Rbuildignore` row; `research/access_columns.md` still calls
`fresh_default` unsettled, points at a tolerance issue fresh closed as not planned (2026-12-03), as `RUNBOOK.md` §3
does, and gives a lift threshold of 5 records where `default`'s `parameters_fresh.csv` holds 2, so #658 is open;
open work in the other repositories on these subjects (`org:NewGraphEnvironment is:open cabd`, `... streams_access`,
`... "content md5"`): the infrastructure repository's scheduled provincial runs, stopped at the host pre-flight on
2026-12-22 by #661 and held until its fix is released, and crate's table snapshot contract; the outside waits
re-read: crate's contract (move 15), fwapg's decision on the default downstream walk (#366), fresh's move giving
`id_segment` its identity at assignment (#203) and fresh's exports, in an open pull request and in no release
(v0.61.3 is the latest; move 49), all still open; move 48 is claimed, its plan parked on its branch; the research
check (2 files flagged: `access_columns.md` on age, placed by this pass, and the 2026-05-11 parity record on
sections, a historical file move 24 left as it is) · the pass's own issue, #662 · two umbrellas filed, for moves 50
and 51
```

After move 49's row in `## Moves`:

```markdown
| - [ ] 50 | #<move 50's umbrella> | 65, 66: one digest for the dams whatever order they arrive in, and a built package out of the repository (2 issues) | open: before any run on more than one host | V | — | sonnet |
| - [ ] 51 | #<move 51's umbrella> | 67: `research/access_columns.md` re-read against the code (1 issue) | open | W | — | sonnet |
```

Move 17's `waits on` cell: `, 50` after `45`.

After batch 64's row in `## Order`:

```markdown
| 65 | #<move 50's umbrella> | one digest for `cabd.dams` whatever order the API answers in: #661 | 1 | — | likely | the second way hosts holding the same dams read as different (the first was #494's column order); it can stop any run on more than one host, the scheduled ones included, so it goes first |
| 66 | #<move 50's umbrella> | the built package out of the repository: #660 | 1 | — | likely | one file and one ignore line; it rides with batch 65's release rather than paying for its own |
| 67 | #<move 51's umbrella> | `research/access_columns.md` re-read against the code: #658 | 1 | — | likely | one research file, apart from batch 65 so that the fix's release does not wait on a re-read; no code moves |
```

In batch 25's section, after "Move 45 (the kokanee spawning step, which stopped 13 groups of the 2026-12-16 run) lands before it too.":

```markdown
Move 50 (the dams numbered by `cabd_id`) lands before it too: without it a run on more than one host can stop at the host pre-flight, and #510's `snapshot_bcfp.sh --force` on each host comes after it, since the dams' digest changes once at the first load with the fix.
```

Before `## Singles`:

```markdown
### 65. One digest for `cabd.dams` whatever order the API answers in

- [ ] Carried by move 50, #<move 50's umbrella>

**Touches:** `data-raw/snapshot_bcfp_lib.sh`, `tests/testthat/test-snapshot_bcfp_lib.R`, `RUNBOOK.md`, `research/upstream_input_provenance.md`, `CLAUDE.md`

#661 (`cabd_load()` keeps the `ogc_fid` GDAL gives each dam as it arrives, the CABD API no longer always sends one
order, and `.lnk_table_content_md5()` hashes the whole row, so two hosts holding the same dams record two digests and
the host pre-flight refuses the run). The rebuild numbers the dams by `cabd_id` in the `"C"` collation instead, as the
issue tested on three saved responses: one digest, `ogc_fid` still an integer primary key, the columns still starting
`ogc_fid, geom`. `cabd_id` was unique and never missing over the 2,593 dams on 2026-12-23; the plan says what a
repeated or missing one does, since the numbering would then follow arrival again. `test-snapshot_bcfp_lib.R` asserts
that the rebuild names no field and selects `ogc_fid, geom`, so both assertions change, and a new test loads its
fixture and a reordered copy and expects one digest. `RUNBOOK.md` §8d ("An API primitive loads in one column layout on
every host") and `research/upstream_input_provenance.md` (the paragraph on `content_md5`) say the layout alone settles
the digest, and `RUNBOOK.md` that recorded digests stay valid; both are corrected, the research section re-dated, and
so is the line in `CLAUDE.md` (move 14's status) that says every host's digest agrees. The recorded
digest changes once, at each host's first load with the fix: every host of a run loads with the new version, and an
export of a build made before it can no longer snapshot that build's dams from the reloaded table, as after any change
CABD makes to its data; `lnk_downstream_load()`'s comparison likewise reports the dams as differing for each build
published before it, a message and not a refusal. No modelled output moves on purpose, and no code outside `cabd_load()` reads `ogc_fid`. Gate:
none. The owner's two answers on #494 stand: it is fixed in link's loader (2026-11-17), and the layout is
`ogc_fid, geom` and then CABD's fields (2026-11-22). The second was chosen so that recorded digests stay valid while
CABD returns the same dams; they no longer do, since the arrival order is in them, and any digest that does not depend
on that order changes them once. Done when: the same
response in two orders gives one digest, the new test fails on the old rebuild, a repeated or missing `cabd_id` does what
the plan says, with a test, the documents say what numbers the rows, and the suite passes with the database tests run against a local database.
Members: #661.

### 66. The built package out of the repository

- [ ] Carried by move 50, #<move 50's umbrella>

**Touches:** `link_0.48.0.tar.gz`, `.gitignore`

#660 (a 7.4 MB built package is tracked at the root of `main` since 0.48.0, so every clone checks it out, and nothing
stops the next one). Remove the file and ignore `link_*.tar.gz`. `R CMD build` already leaves a package's own earlier
builds out of the one it makes, so `.Rbuildignore` needs nothing. The copy in history stays, as the issue says. Gate:
none. Done when: the file is out of the tree, and a package built at the root does not show in `git status`.
Members: #660.

### 67. `research/access_columns.md` re-read against the code

- [ ] Carried by move 51, #<move 51's umbrella>

**Touches:** `research/access_columns.md`, `research/README.md`, `RUNBOOK.md`

#658 (the research check flags the file on age: its `**Verified:**` line reads 2026-10-20). Re-read each section
against `R/lnk_habitat_gate.R`, `R/lnk_barrier_overrides.R`, `R/lnk_pipeline_access.R` and `RUNBOOK.md` §3 and §5, keep
the 2026-10 measurements as dated measurements, correct what moved in place, and date the line. Stale at the read:
(a) "Which schemas are settled" lists `fresh_default` as not settled, and it was rebuilt province-wide on 2026-10-23
and 2026-11-03, each run ending in a recompute (check whether the `default` run of 2026-12-16, which lost 13 groups,
wrote to it before calling it settled); (b) the tolerance in fresh for the near-equal case is an issue fresh
closed as not planned, and `RUNBOOK.md` §3 points at the same one as a fix that could come; (c) the lift thresholds of
5 records for grayling and kokanee are 2 in `default` now, so the conclusion that grayling's 1 to 3 records leave ELKR,
BULL and TURN blocked is read again at 2; (d) kokanee's presence, given as CARP, NATR and PARS, is 129 groups since
#553. `research/README.md`'s row changes only if the file's scope moves. Gate: none; the file says what the code does.
Done when: (a) to (d) are each corrected and the research check reads the file `OK`.
Members: #658.
```

## Probes, 2026-12-23

- The dams API, four requests at one moment: 2,593 features each, `cabd_id` unique, equal once sorted by it; the order's md5 differs for one of the four.
- `R CMD build` (`tools:::.build_packages`) leaves out files named `<package>_<version>.tar.gz` and the like.
- `default`'s `parameters_fresh.csv`: `observation_threshold` 2 for grayling and kokanee; its presence overlay holds 129 kokanee rows.
- fresh's tolerance issue: closed 2026-12-03, `not_planned`.

## Frozen set

#83
#201
#203
#224
#270
#332
#366
#377
#410
#411
#418
#466
#487
#490
#491
#500
#502
#510
#537
#540
#577
#631
#654
#656
#657
#658
#660
#661
#662
