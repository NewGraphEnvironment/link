#!/usr/bin/env python3
"""The backlog pass of 2026-12-30 (#721), as edits to planning/backlog.md.

    python3 planning/active/backlog_edits.py <path to a copy of the file>

Edits the file in place. Each anchor must match exactly once, or nothing is written and the exit
is 1. The new move carries a stand-in umbrella number (#90001) until the build files it; a file
that already holds it, or this pass's Verified block, is refused. An edit to the row of a move
that has ticked since is skipped and printed.
"""
import re
import sys

VERIFIED = """**Verified:** 2026-12-30 against 31 open issues · **Produced by:** a read of the six open issues the file did
not place (#720, #719, #718, #717, #715, #707) and their comments (#717's claim alone) and of the bodies of the placed ones; each premise against
`origin/main` (4ad4bb03, link 0.127.0): the old bucket address stands in five places, one more than #720 lists, and the
two addresses gave the same bytes, ETag and version for the files tried; `RUNBOOK.md` asks for public read on `habitat/` one
paragraph below the one that says what must stay out of it; no working rule in `CLAUDE.md` says that fresh's `gq` tag follows
link's; the function behind `.lnk_sql_locate()` still returns no point for the gap on this pass's database, so #715's test
runs there today; the tests #707 names still take their order from sleeps; open work in the organization's other repositories
on the same subjects (`org:NewGraphEnvironment is:open fresh-bc address`, `... FWA_LocateAlong`, `... link-tests`): the same
address change is open in the wet and knowledge repositories, and fresh's half of #719 is an open pull request in fresh; the
outside waits re-read: crate's snapshot contract (move 15), fwapg's decision on the default downstream walk (#366) and the
map that reads the review set (move 25), all still open; fresh's latest release is v0.68.0, past link's pin of v0.62.0,
which no open issue here asks for; the operator's word for move 17's runs, given on 2026-12-30, is in its row and its
batch; moves 53 and 54 and #717 were claimed at this read, their plans written and nothing built; the research check (3 files
flagged: the 2026-05-11 parity record on sections, a historical file move 24 left as it is, `research/recompute_cost.md`,
which is #689, and `research/observation_breaks.md` on age, for which one issue is filed) · the pass's own issue, #721 · one
umbrella filed, for move 55

"""

ROW = """| - [ ] 55 | #90001 | 75, 76, 77: the published files read at their new address, two tests that depend on the machine they run on, two lines of documentation (5 issues) | open | W | — | sonnet |
"""

ORDER = """| 75 | #90001 | the published files read at their new address: #720 | 1 | — | likely | one address in five places; its one line in `R/lnk_log.R` merges before move 17's pre-run gate or after its runs |
| 76 | #90001 | two tests that depend on the machine they run on: #707, #715 | 2 | — | likely | both are test-only fixes to a result that changes with the machine or the database, and batch 75 needs the same full suite run |
| 77 | #90001 | two lines of documentation: #718, #719 | 2 | — | likely | a sentence or two each, too small for a move of their own |
"""

SECTIONS = """### 75. The published files read at their new address

- [ ] Carried by move 55, #90001

**Touches:** `R/lnk_bucket_get.R`, `R/lnk_bucket_log.R`, `R/lnk_log.R`, `man/lnk_bucket_get.Rd`, `man/lnk_bucket_log.Rd`, `data-raw/sync_bcfishpass_csvs.R`, `data-raw/sync_bcfishpass_csvs_verify.py`, `tests/testthat/test-lnk_bucket.R`, `RUNBOOK.md`

#720 (link's anonymous reads of the published bcfishpass files and of the flow manifest name the bucket's S3 address; the
same files are served at `https://fresh-bc.data.a11s.one/`). What the plan has to know:
(1) The address stands in five places, not the four #720 lists: the fifth is `PREFIX` in
`data-raw/sync_bcfishpass_csvs_verify.py`, through which the weekly sync's second job fetches the files again to check what
the first job handed it. Both move together. The two help pages are generated.
(2) On 2026-12-30 the flow manifest, `log.json` and one CSV gave the same ETag and version id at both addresses, and the
manifest and the CSV the same bytes. Two reads in a row of each came from the bucket, not a cache. That does not show that nothing is ever
cached: `log.json` and the CSV carry no `Cache-Control`. Before the sync moves, read the address's cache settings, or see a new
`log.json` there soon after a weekly dump: a cached old copy would record one week's bcfishpass commit beside another week's
file. `data-raw/snapshot_bcfp.sh` reads `log.json` through the same default, to decide whether to skip a load and to stamp it.
(3) #720's second box, read here: yes, two proof scripts compare `log_input.artifact_url`, where a run writes this address, between
two builds, the flow table's row included: `data-raw/logs/rearing_limits_690/proof.R`, which `RUNBOOK.md` §6b names, and
`data-raw/logs/elk_review_700/proof.R`. A copy of either, run on a build from before the change and one from after, fails on the
address though both read the same load. The two scripts are dated records and stay as they are; `RUNBOOK.md`, where it names the first,
gains a sentence: a later copy reads the two addresses as one. The package compares the address nowhere: `.lnk_export_inputs()`
reads that column only for the dams, PSCIS, the observations and the modelled crossings.
`tests/testthat/test-lnk_preflight_discharge.R` matches the path alone.
The flow table's comment, which wet's loader writes, names a manifest address too, and that one is compared
(`.lnk_discharge_wet_load_id()`). This batch does not change it; a move to the new address in wet would make one load read as two.
(4) `R/lnk_log.R` is mapped `any` in `data-raw/pretest_inputs.csv`, so a change to it voids the pre-run gate's record. It merges before move
17's gate or after its runs; if the gate has run by then, that one line is held back as an issue of its own, naming move 55, with (3)'s sentence, and the rest goes ahead (the two bucket
files are mapped `none`, and the gate does not watch the sync scripts).
No test holds the default address today: every call in `tests/testthat/test-lnk_bucket.R` passes its own. The `s3://` paths stay.
Gate: none. Closes when #720's three boxes are met, with the fifth place done too; what (4) holds back is met by the issue filed for it.
Members: #720.

### 76. Two tests that depend on the machine they run on

- [ ] Carried by move 55, #90001

**Touches:** `tests/testthat/test-study_area_legs.R`, `tests/testthat/test-lnk_barriers_unify.R`

#707 (`test-study_area_legs.R` runs the driver over stubs and orders its events by clock time, so a busy machine fails it).
One of its tests failed the same way in two of seven runs under load in October, so this is a recurrence. The order comes from
the stubs instead: a long leg waits, up to a deadline under `run_legs()`'s 60 s limit, for what the early host leaves. In the first
test that is the host's line in `burn_times`. In the other two the early host is refused and never burned, so it is that host's row in
`T0_kept_hosts.tsv`, not the file alone, whose header is written first. #707 names four lines in three tests; the plan reads the file's other tests for an order that rests on sleeps too. The proof is the file passing while the
machine is loaded, and still failing on a broken copy of the library (`LNK_TEST_LEGS_LIB`).
#715 (the test of `.lnk_sql_locate()`'s fallback skips once a database's `FWA_LocateAlong()` returns a point in the gap between
two segments). Of its two ways, the stand-in is the one open now: the fallback can go only once every database link runs on has
that fix, and the one read on 2026-12-30 does not. Tried there in a transaction rolled back: a function of the same name that
returns no row, in a schema put first on the search path, is the one the SQL calls, and the fallback gives the gap the point it
gives today. The schema takes its name from `local_test_schema()`. Test the fallback only at the gap measures: it takes the segment with
the nearest end, so in the middle of a segment it can be far off (168 m at measure 1500 of the test's line), where the real function
always answers.
Gate: none. Closes when each issue's own proposal is met: #707's order comes from the stubs, with a
deadline so the test can fail and cannot hang, and #715's fallback is tested
whatever the database's version. No file the package runs changes.
Members: #707, #715.

### 77. Two lines of documentation

- [ ] Carried by move 55, #90001

**Touches:** `RUNBOOK.md`, `CLAUDE.md`

#718 (`RUNBOOK.md` §6d, "Not yet": public read is to be granted on `habitat/fwa/v1/`, not `habitat/`, which would take in the
review sets the paragraph above keeps out). The new sentence also says that the two tuned configs in that prefix,
`default_tuned_parent` and `default_tuned_review`, need a decision before the grant. Both were there on 2026-12-30.
#719 (one line: when link's `gq` tag in `Remotes:` moves, open the matching change in fresh, whose test of link's suite installs
both packages at once and takes one tag). `CLAUDE.md` has no working rule on `Remotes:` to put it beside, only dated sections and
the shared conventions, which are generated, so it goes under "Working Conventions".
Gate: none. Closes when the paragraph names `habitat/fwa/v1/` and says the two tuned configs need a decision first, and the `gq`
line is in.
Members: #718, #719.

"""

CLOSED = """- #711: closed 2026-12-30 by PR #716 (0.127.0), on the publish track: the Bulkley and Morice rebuilt under the 0.5 m outlet-drop rule for `default` and `default_tuned`, with a roll-up table and a crossing layer.
"""

# (name, anchor, replacement, move whose tick makes the edit moot or None)
EDITS = [
    ("the Verified block", "How to use this file: `/backlog-sweep` writes it.",
     VERIFIED + "How to use this file: `/backlog-sweep` writes it.", None),
    ("move 17's state", "| **waiting** on move 53 | C |",
     "| open: the operator's word was given on 2026-12-30 | C |", 17),
    ("the new move's row", "\nRows are in the order to take them",
     ROW + "\nRows are in the order to take them", None),
    ("the publish track",
     "the Elk River group, #700 (closed by PR #701), #566,",
     "the Elk River group, #700 (closed by PR #701), the 0.5 m outlet-drop rule under both models, #711 (closed by PR #716), "
     "what fish records show for cutthroat and bull trout on the large rivers, #717 (its plan is on its own branch), #566,", None),
    ("the new batches' Order rows", "\n### 1. The parent gradient and the grad tokens",
     ORDER + "\n### 1. The parent gradient and the grad tokens", None),
    ("batch 25's gate",
     "Gate: the operator's word, and the run\ndecisions stated per run;",
     "Gate: the run\ndecisions stated per run (the operator's word was given on 2026-12-30, in #502's Decisions);", 17),
    ("batch 25's orders",
     "Move 52 merges before this move's pre-run gate",
     "#717, on the publish track, asks whether westslope cutthroat's upper flow limit stays. If its answer opens the limit in\n"
     "`default` too, it moves the `default` family's `config_hash` and what `default_mad` draws, so it merges before this\n"
     "move's pre-run gate, or these builds are owed again. If #717 is still open when this move is planned, get its answer\n"
     "before the gate runs.\n"
     "Batch 75's line in `R/lnk_log.R` (the flow manifest's new address, #720) merges before that gate or after the runs: the\n"
     "gate watches the file.\n"
     "Move 52 merges before this move's pre-run gate", 17),
    ("the new batch sections", "\n## Singles\n", "\n" + SECTIONS + "## Singles\n", None),
    ("the closed line", "## Closed and transferred\n\n", "## Closed and transferred\n\n" + CLOSED, None),
]


def main():
    if len(sys.argv) != 2:
        sys.exit("usage: backlog_edits.py <file>")
    path = sys.argv[1]
    with open(path, encoding="utf-8") as f:
        text = f.read()
    if "#90001" in text or "the pass's own issue, #721" in text:
        sys.exit("REFUSE: this pass is already in the file; nothing written")
    done = 0
    for name, old, new, move in EDITS:
        if move and re.search(r"^\| - \[x\] %d \|" % move, text, re.M):
            print(f"SKIPPED: {name}: move {move} has ticked since")
            continue
        n = text.count(old)
        if n != 1:
            sys.exit(f"REFUSE: {name}: its anchor matches {n} times, not once; nothing written")
        text = text.replace(old, new)
        done += 1
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"EDITED: {done} edits applied to {path}")


if __name__ == "__main__":
    main()
