#!/usr/bin/env python3
"""The backlog pass of 2027-01-02 (#746), as edits to planning/backlog.md.

    python3 planning/active/backlog_edits.py <path to a copy of the file>

Edits the file in place. Each anchor must match exactly once, or nothing is written and the exit
is 1. Two stand-in numbers hold until the build files the umbrellas: #90001 (move 57) and #90002
(move 58). A file that already holds either, or this pass's Verified block, is refused.
"""
import sys

VERIFIED = """**Verified:** 2027-01-02 against 26 open issues · **Produced by:** a read of the six open issues the file did
not place (#746, #745, #744, #743, #741, #740) and their comments (#745's claim alone) and of the bodies of the placed ones; each premise against
`origin/main` (b9bcb58b, link 0.130.0): link pins fresh v0.68.1 and fresh's latest release is v0.69.0; nothing compares a reduced barrier
table with the one it came from; the dictionary's text on the parent stream is as #741 quotes it; `RUNBOOK.md` asks for new `cut` tokens whenever
`frs_barriers_minimal()` changes, which #744 does not say; of the minimal network a parent build reads the log rows alone, so less has to be
copied than #743 lists, while the driver refuses cloud machines on an earlier load of the source data, which #743 does not say; open work in the organization's fresh, knowledge, crate and infrastructure repositories on the same subjects
(`is:open frs_barriers_minimal`, `... barriers minimal`, `... default_parent`, `... streams_parent`, `... statement timeout`, `... species paused`): two
faults in how fresh places and walks barriers, and one on the near-river walk that stalls, all open in fresh, and two issues in the knowledge repository that wait for
link's new builds; the outside waits re-read: crate's snapshot contract (move 15), fwapg's decision on the default downstream walk (#366) and the
map that reads the review set (move 25), all still open; move 17 was claimed at this read, with its `default_parent` run going, and #745 was claimed on a branch of its own; the
research check (2 files flagged: the 2026-05-11 parity record on sections, a historical file move 24 left as it is, and
`research/species_paused.md` on age, for which one issue is filed) · the pass's own issue, #746 · two umbrellas filed, for moves 57 and 58

"""

ROWS = """| - [ ] 57 | #90001 | 81, 82: fresh 0.69.0 and the tokens it moves, a check that the reduced barriers hold (3 issues) | open | Y | 17 | opus |
| - [ ] 58 | #90002 | 83: cloud machines in a province-wide build under a parent bundle (1 issue) | open | Z | 17 | opus |
"""

ORDER = """| 81 | #90001 | fresh 0.69.0 and the tokens it moves: #744, #741 | 2 | — | likely | one pin; the dictionary's text stops being true at it, and the next province-wide rebuild needs it |
| 82 | #90001 | a check that the reduced barriers hold: #740 | 1 | — | likely | it stops groups on the old fresh, so it comes after the pin; one pre-run gate on the branch serves both |
| 83 | #90002 | cloud machines in a province-wide build under a parent bundle: #743 | 1 | whether one cloud machine is rented for the measurement and the proof | — | it edits the driver and the cloud prep, which the other two batches leave alone |
"""

SECTIONS = """### 81. fresh 0.69.0, and the tokens it moves

- [ ] Carried by move 57, #90001

**Touches:** `DESCRIPTION`, `R/lnk_preflight_fresh.R`, `inst/extdata/vocabulary.csv`, `inst/extdata/configs/dictionary_parameters_fresh.csv`, `inst/extdata/configs/README.md`, `inst/extdata/configs/default_mad/README.md`, `inst/extdata/configs/default_minimal/README.md`, `inst/extdata/configs/default_minimal_mad/README.md`, `inst/extdata/configs/default_parent/README.md`, `inst/extdata/configs/default_tuned_xing/README.md`, `inst/extdata/configs/default_xing/README.md`, `tests/testthat/test-lnk_vocabulary.R`, `tests/testthat/test-lnk_gradient_parent.R`, `tests/testthat/test-lnk_log.R`, `research/output_vocabulary.md`, `research/habitat_thresholds.md`, `research/bcfp_segmentation_parity.md`, `RUNBOOK.md`, a new `data-raw/logs/fresh_pin_744/`

#744 (pin fresh v0.69.0, whose `frs_barriers_minimal()` keeps a barrier on every blocked path, so cuts come back in 19 groups). What the plan has to know:
(1) **After move 17's last run.** Its builds are on v0.68.1, and its branch takes `main` again before its next run that rents machines, so a pin merged before then would put two freshes in one set of builds.
(2) **New tokens, which #744 does not list.** `RUNBOOK.md` ("Code changes can need a token too") has a change to this function retire and replace the `cut`
tokens: `cut-full-top-5`, `cut-full-ssf-all-4` and `cut-min-2`, each with a successor on the same spec. `grad-parent-2` names `cut-min-2` in its spec, so it
gets a successor too. Both columns take `next`, and the pull request is a minor bump. What follows, for `NEWS.md`: stored builds stand, but a group built again under a parent bundle is refused until both its
networks are built at the new tokens, in any group and not in the 19 alone, and `data-raw/barriers_seed.R` refuses rows from an older build.
(3) **Which release.** v0.69.0, or a later one that moves no output of link's. Two faults still open in fresh move access by more than this one (about 52 and 33 km): a release that holds either goes to the owner first.
(4) **#744's last box, the rebuild of what is stored, is not this pull request's work.** The build files it as an issue of its own, naming move 57, before the pull request that closes #744. It is owed in the 19 groups #744 lists, in
every build made on fresh 0.68.1 or earlier. The issue quotes the owner's decision of 2027-01-01 that the fix goes into the next province-wide rebuild, asks the owner how much is built again and whether it waits for the two faults in
(3), and says that #203 is read before it.
(5) The test builds take the groups #744 names, none of which has been built on the fix: some of CLRH, FINL, LNTH, NASC and TAHR. They go into scratch schemas, while no other build runs on that database. The stored builds of
2027-01-01 can be the side before only where the source data is still what they read, and move 17's later runs load it again, so expect to build both sides.
#741 (two rows of the dictionary on the parent stream near a confluence, true up to fresh 0.68.2). `inst/extdata/configs/README.md` is generated from the dictionary. Eleven of its
rows, those two among them, name lines of fresh's `R/frs_habitat.R` that no longer hold what they cite, so read all eleven again at the new tag.
Gate: none. Closes when every box of #744 but the rebuild and both of #741's are ticked, every bundle resolves to live tokens, each changed flag in the test builds is explained, and the rebuild has its own
issue.
Members: #744, #741.

### 82. A check that the reduced barriers hold

- [ ] Carried by move 57, #90001

**Touches:** `R/lnk_pipeline_prepare.R`, `man/lnk_pipeline_prepare.Rd`, `tests/testthat/test-lnk_pipeline_prepare.R`, `tests/testthat/test-lnk_pipeline_load.R`, `RUNBOOK.md`, a new `data-raw/logs/barriers_hold_740/`

#740 (after each species' reduction, every barrier is in the reduced table or has a kept one at or below it, or the group stops). What the plan has to know:
(1) It comes after batch 81 in the same branch: on fresh 0.68.1 the check stops the groups that lost a cut.
(2) The place is the loop in `.lnk_pipeline_prep_minimal()`, right after the call to `fresh::frs_barriers_minimal()`, where `barriers_<sp>` and `barriers_<sp>_min` both still stand in the
working schema.
(3) The rule is the issue's. On one line the measures alone answer: the kept barrier is the same one, a lower one, or no more than the tolerance above. Between two lines `fwa_upstream()` answers. Asked on one line too, it
can contradict the measures, and the fault passes. On one line fresh itself wants both the function's yes and the lower measure, so the check is the looser of the two there.
(4) The tests of this step run on a stand-in connection that records statements and returns no rows, so the check is a function of its own that they can replace. The two new tests in the issue, the
reduction that drops a needed barrier and the one on ordinary codes, run on a database.
(5) `R/lnk_pipeline_prepare.R` voids the pre-run gate's record, as the pin does, so one gate on the branch, after both batches, serves #744's box. The release then fills `next` in the vocabulary, which voids that record too, so
the gate runs again at the release commit before the next provincial run (`RUNBOOK.md` §8d).
(6) The time it adds is measured on the largest groups, against each group's whole build, and goes into `RUNBOOK.md` with what to do when it stops a group.
Gate: none. Closes when #740's five boxes are ticked.
Members: #740.

### 83. Cloud machines in a province-wide build under a parent bundle

- [ ] Carried by move 58, #90002

**Touches:** `data-raw/study_area_run.sh`, `data-raw/study_area_hosts.sh`, `data-raw/schema_consolidate.R`, `data-raw/snapshot_bcfp.sh`, a new `data-raw/parent_inputs_ship.R`, `data-raw/pretest.R`, `data-raw/pretest_inputs.csv`, `data-raw/README.md`, `inst/extdata/configs/default_parent/README.md`, `tests/testthat/test-driver_config.R`, `tests/testthat/test-study_area_hosts.R`, `tests/testthat/test-schema_consolidate.R`, a new `tests/testthat/test-parent_inputs_ship.R`, `RUNBOOK.md`, a new `data-raw/logs/parent_hosts_743/`; also the cloud machines' prep script and its test, in words because the scan of public text refuses their names

#743 (send each cloud machine the rows a parent build reads, so that it can share the province with the machine that holds them). What the plan has to know:
(1) **After move 17, and after #745.** The copy is timed on a database that move 17's runs keep busy until they end, and the hours to compare with are those its `default_parent` run records. #745 changes the same driver files.
(2) **Measure first.** The issue's own rule: where the copy takes most of the hours it saves, it is closed and says so.
(3) **Less has to travel than the issue lists.** The two judgements read the minimal network's `log` rows and never its `streams` (`.lnk_streams_parent_builds()`, `.lnk_gradient_parent_apply()`), so that is one
`streams` table of about 9 GB for the province, and not two. Whether any barrier rows have to travel is the first box's question: a run on exact lists under another bundle sends none, and its recompute
settles access at the end.
(4) **The source data is the hard part.** This build needs the data its full network was built on. Today a cloud machine's prep loads that day's data, and the driver refuses a run with cloud machines unless the machine that starts it loads again too.
That load moves the crossings, and the build then refuses its groups. So the driver's rule gets an exception for a parent bundle, the machines take their source tables from the machine that starts the run, and the check compares them with what
the full build's `log_input` recorded, where today it compares machines with each other. `RUNBOOK.md` §8d says to build such a chain without cloud machines, and changes with it.
(5) **The proof builds one group new, and touches no stored build:** both networks, the parent rows, then the parent build on each of the two machines, all in scratch schemas and on one load of the source data. A parent bundle names its
minimal network by bundle and takes that bundle's own schema, so scratch schemas need a pair of bundles that stand on the branch for the test alone and are gone before the merge. Built so, the proof does not depend on whether
move 57 has merged.
(6) `R/lnk_gradient_parent.R` does not change. Both judgements are expected to pass on a cloud machine as they stand, and the proof shows whether they do.
(7) For `NEWS.md`: the driver and `data-raw/schema_consolidate.R` are files the pre-run gate watches, so the merge voids its record, and a parent table then pairs only two networks built on the same side of it.

**Gate:** whether one cloud machine is rented for the measurement and the proof. (a) Recommended: yes, one machine for up to a day, about 6 dollars at the 0.25 dollars an hour of the January runs. It
holds copies only, and is deleted at the end. (b) no. The time the copy would take is an estimate from its size, and the change is tested without a real machine. The group built both ways then becomes an issue of its own, and a province-wide run does not use
the change until that is done.

**Done when:** #743's boxes are ticked, the group built both ways in this move or, under (b), in an issue of its own; or the measured copy takes most of the hours it saves and #743 is closed with those numbers.
Members: #743.

"""

SINGLE_203_OLD = "One live join still uses the number alone (batch 80 mends it), and the change would owe a new province-wide build of every schema, so read it again before the provincial builds that follow move 17's."
SINGLE_203_NEW = ("Move 56 mended the one live join that used the number alone (PR #742). The change would owe a new province-wide build of every schema, "
                  "so read it again before the provincial builds that follow move 17's; batch 81 files the issue for the next of them.")

SINGLE_745 = """- #745: a second try for a group whose statement hit its time limit. Its plan is on its own branch, parked on 2027-01-02, and its own pull request closes it. Move 17's later runs wait for it (the owner, 2027-01-02), and move 58 edits the same driver files after both.
"""

HOW = "How to use this file: `/backlog-sweep` writes it."
# (name, anchor, replacement)
EDITS = [
    ("the Verified block", HOW, VERIFIED + HOW),
    ("the new moves' rows", "\nRows are in the order to take them",
     ROWS + "\nRows are in the order to take them"),
    ("the new batches' Order rows", "\n### 1. The parent gradient and the grad tokens",
     ORDER + "\n### 1. The parent gradient and the grad tokens"),
    ("the new batch sections", "\n## Singles\n", "\n" + SECTIONS + "## Singles\n"),
    ("single #203", SINGLE_203_OLD, SINGLE_203_NEW),
    ("the new single", "\n## Closed and transferred\n\n",
     SINGLE_745 + "\n## Closed and transferred\n\n"),
]


def main():
    if len(sys.argv) != 2:
        sys.exit("usage: backlog_edits.py <file>")
    path = sys.argv[1]
    with open(path, encoding="utf-8") as f:
        text = f.read()
    if "#90001" in text or "#90002" in text or "the pass's own issue, #746" in text:
        sys.exit("REFUSE: this pass is already in the file; nothing written")
    for name, old, new in EDITS:
        n = text.count(old)
        if n != 1:
            sys.exit(f"REFUSE: {name}: its anchor matches {n} times, not once; nothing written")
        text = text.replace(old, new)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"EDITED: {len(EDITS)} edits applied to {path}")


if __name__ == "__main__":
    main()
