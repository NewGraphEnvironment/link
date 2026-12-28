#!/usr/bin/env python3
"""The backlog pass of 2026-12-27 (#688), as edits to planning/backlog.md.

    python3 planning/active/backlog_edits.py <path to a copy of the file>

Edits the file in place. Each anchor must match exactly once, or nothing is written and the exit
is 1. The pass adds no move, so a second run refuses on the anchors its own edits changed.
"""
import sys

VERIFIED = """**Verified:** 2026-12-27 against 21 open issues · **Produced by:** a read of the one open issue the file did
not place (#687, no comments) and of the bodies of the placed ones; #687's premise against `origin/main` (d0045d3c,
link 0.117.1): five bundles read wet's flow (`default_mad`, `default_minimal_mad`, `default_tuned`, `default_tuned_xing`
and `default_tuned_parent`), `data-raw/discharge_wet_load.R` exits without loading where any load of it is present, and
wet's loader refuses a table that lacks the new `area_source` column, so no host reloads it unasked and #687 is open;
the wet release link pins (v0.4.7) reads the new build's manifest; open work in the organization's other repositories on
the subject (`org:NewGraphEnvironment is:open area_source`): the same reload is open in two of them, against the same
table, and the knowledge repository's next flow retune waits on a province-wide `default_minimal_mad` build, owed since
#601 and named by no open issue here until this pass; the outside waits re-read: crate's snapshot contract (move 15),
fwapg's decision on the default downstream walk (#366) and the habitat review map (move 25), all still open; fresh's
latest release is v0.67.0, past link's pin of v0.62.0, which no open issue here asks for; every move in move 17's
`waits on` is ticked, so it waits on the operator's word alone; no open move is claimed and no pull request is open, and
#332 on the publish track is claimed, its plan written and its build not begun at this read; the research check (2 files
flagged: the 2026-05-11 parity record on sections, a historical file move 24 left as it is, and
`research/recompute_cost.md` on age, for which one issue is filed) · the pass's own issue, #688 · no umbrella filed

"""

WET = """#687 (reload wet's published flow) is a host step of this move: the `default_mad` run reads wet, so the reload comes
before that bundle's pre-run gate. It may also be done alone, ahead of the move, and must be before any build of a bundle
that reads wet that starts sooner: a run on the dispatcher and persistent workers gives no warning that the load is old,
and one with cloud hosts stops at their prep, once they are already running. A build uploaded on 2026-12-27 gives 20,497
segments the flow at the segment in place of the flow further down their river. In order:
(1) Read the comment on `discharge.fwa_v1_segment_monthly`: it names the load. Two other repositories have the same
reload of this table open, so one of them may have done it. Where one has, skip to the next host and take the old annual
pick from the side table that session left, from a host not yet reloaded, or from the bucket's earlier versions of the
monthly parts, kept for 30 days after a publish replaces them (to about 2027-01-14 for the load the December builds read).
With none of these left the count cannot be made: write that in #687's body.
(2) Where it is older, copy its annual pick (`scenario = 'historical' and month = 0 and pick`, about 4.5 M rows) to a side
table that names its load, since #687's count needs the old flow and wet replaces its published parts in place.
(3) Confirm that `wet::wet_catalog()` reads the manifest, then drop the table by hand at a time nothing reads it: a load
that fails after the drop leaves no table. `data-raw/discharge_wet_load.R` alone does not reload (it exits where any load is
present, and under `--force` wet's loader refuses the old table for its missing `area_source` column).
(4) **Load back what the host held.** A comment that ends in `; subset` and a filter means a part, and the script restores
the annual pick; without it the table holds every month and source, which other work reads, and only
`wet::wet_db_load(conn, wet::wet_catalog())` restores it.
The dispatcher goes first, then each persistent worker by hand, since a worker's prep only checks that its load is the
dispatcher's. A cloud host loads at its prep, and stops if the published build is not the dispatcher's.
After the reload, export no build that read the old load: an export takes the flow from the table as it is now, so new
flow would sit beside old habitat flags (the manifest's `wet_load.matches` then reads false). The builds of December 2026
in `fresh_default_mad`, `fresh_default_tuned` and `fresh_default_tuned_parent` are such builds: they read a load built on
2026-10-24, before wet's blended water balance (live 2026-12-15) too. So #687's second ask, how many segments change habitat
class, is answered as the segments whose flow crosses one of the bundle's discharge floors between the copied pick and the
new one, per species and stage, with both changes to the flow counted together and said so; the plan may choose better.
The plan also asks at its gate whether the province-wide `default_minimal_mad` run rides these runs: owed since #601 on the
operator's word, it reads wet too, and the knowledge repository's next flow retune waits on it. If it does not, the plan
files it as its own issue.
#332, on the publish track, plans rows in `data-raw/pretest_inputs.csv`, and any change to that file voids a gate record,
so it merges before this move's gate or after its runs.
"""

EDITS = [
    ("the Verified block",
     "How to use this file: `/backlog-sweep` writes it.",
     VERIFIED + "How to use this file: `/backlog-sweep` writes it."),
    ("move 17's row",
     "and the host steps before them (2 issues; #389's `default_mad` run folded in 2026-12-11)",
     "and the host steps before them (3 issues; #389's `default_mad` run folded in 2026-12-11)"),
    ("batch 25's Order row",
     "province-wide builds at the new tokens: #490, #510 | 2 | the run decisions; whether move 11's `acc` row goes first |",
     "province-wide builds at the new tokens: #490, #510, #687 | 3 | the run decisions; whether move 11's `acc` row goes "
     "first; whether the `default_minimal_mad` run rides these runs |"),
    ("batch 25's Touches",
     "a new `data-raw/logs/default_run_502/`, a new `data-raw/logs/streams_parent_502/`, `CLAUDE.md`\n",
     "a new `data-raw/logs/default_run_502/`, a new `data-raw/logs/streams_parent_502/`, a new "
     "`data-raw/logs/wet_reload_687/`, `research/habitat_discharge.md`, `research/minimal_network.md`, `CLAUDE.md`\n"),
    ("batch 25's prose",
     "knowledge waits on it: its publish umbrella,\n",
     WET + "knowledge waits on it: its publish umbrella,\n"),
    ("move 52's sentence",
     "if batch 69 edits `R/lnk_discharge.R`, which the gate watches.\n",
     "if batch 69 edits `R/lnk_discharge.R`, which the gate watches (merged 2026-12-26, PR #685).\n"),
    ("batch 25's members", "Members: #490, #510.\n", "Members: #490, #510, #687.\n"),
]


def main():
    if len(sys.argv) != 2:
        sys.exit("usage: backlog_edits.py <file>")
    path = sys.argv[1]
    with open(path, encoding="utf-8") as f:
        text = f.read()
    if "the pass's own issue, #688" in text:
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
