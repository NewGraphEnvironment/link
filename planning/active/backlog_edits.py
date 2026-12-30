#!/usr/bin/env python3
"""The backlog pass of 2026-12-29 (#705), as edits to planning/backlog.md.

    python3 planning/active/backlog_edits.py <path to a copy of the file>

Edits the file in place. Each anchor must match exactly once, or nothing is written and the exit
is 1. The two new moves carry stand-in umbrella numbers (#90001, #90002) until the build files
them; a file that already holds one, or this pass's Verified block, is refused.
"""
import sys

VERIFIED = """**Verified:** 2026-12-29 against 23 open issues, and again at 0.126.0 (c5152d18) before it was written · **Produced by:** a read of the three open issues the file did
not place (#697, #695, #689; no comments on any) and of the bodies of the placed ones; each premise against `origin/main`
(53a97613, link 0.122.0): `default`'s bull trout row still holds `rear_gradient_max` at 0.1049, and the edit #697 asks
for, tried on a copy, moves no output token and leaves both tuned bundles' threshold files byte for byte as they are (six
test files run on it: five tests fail, all in `tests/testthat/test-lnk_config.R`; the PARS vignette's own check fails
too); the evidence it cites merged in
the knowledge repository on 2026-12-28 (merge commit d32fe530), whose register now reads 0.15; `CLAUDE.md` holds 337,747
bytes in 2,251 lines above the conventions marker at 0.126.0, 292,122 of them in 118 dated Status sections; and
`research/recompute_cost.md` still says the provincial share is not measured; open work in the knowledge repository on
bull trout (`repo:NewGraphEnvironment/knowledge is:open bull trout`): a read of seven more sources on the same three
rearing values, and a retune that starts from 15 % only if the link build it runs on holds it; the outside waits re-read:
crate's snapshot contract (move 15), fwapg's decision on the default downstream walk (#366) and the habitat review map
(move 25), all still open, the map's habitat layer, tiles and fifth group having landed on 2026-12-28 and 2026-12-29
(#332, #694, #700); fresh's latest release is v0.68.0, past link's pin of v0.62.0, which no open issue here asks for; no
open move was claimed at either read, and no pull request was open at the second; two issues filed after the first read,
#707 and #711, are left for the next pass; the owner's
decision of 2026-12-28 on the old flow load, in #687's body, is now in batch 25; the research check (2 files flagged: the
2026-05-11 parity record on sections, a historical file move 24 left as it is, and `research/recompute_cost.md` on age,
which is #689) · the pass's own issue, #705 · two umbrellas filed, for moves 53 and 54

"""

ROWS = """| - [ ] 53 | #90001 | 72: bull trout's rearing gradient in `default` from the literature (1 issue) | open: start here | E | — | opus |
| - [ ] 54 | #90002 | 73, 74: `research/recompute_cost.md` re-read, and `CLAUDE.md` cut to its working rules (2 issues) | open | F | — | opus |
"""

ORDER = """| 72 | #90001 | bull trout's rearing gradient in `default`: #697 | 1 | the owner's yes to 15 %, shown beside the published evidence against it and link's own held-out test, which stops short of it; or to wait for the knowledge repository's read of seven more sources, and whether move 17's builds wait too | — | one threshold cell and one measured build, before move 17's provincial runs, which would otherwise be built at the old value and owed again |
| 73 | #90002 | `research/recompute_cost.md` re-read against the code: #689 | 1 | — | likely | first in the move: batch 74 moves `CLAUDE.md`'s findings on the same subject into this file |
| 74 | #90002 | `CLAUDE.md` cut to its working rules: #695 | 1 | — | likely | every session loads the file, and every move adds to it |
"""

SECTIONS = """### 72. Bull trout's rearing gradient in `default` from the literature

- [ ] Carried by move 53, #90001

**Touches:** `inst/extdata/configs/default/parameters_habitat_thresholds.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `README.md`, `tests/testthat/test-lnk_config.R`, `research/habitat_baselines.md`, `research/habitat_thresholds.md`, `research/habitat_scoring.md`, `research/README.md`, `data-raw/habitat_score/README.md`, a new `data-raw/habitat_score/variants_697.csv`, a new `data-raw/habitat_score/wsg_roles_697.csv`, a new `data-raw/logs/bull_trout_default_697/`, `vignettes/pars-habitat-connectivity.Rmd`, `data-raw/wsg_vignette_data.R`, `inst/vignette-data/pars_tuned.rds`, `inst/vignette-data/pars_tuned.gpkg`, `man/figures/readme-pars.png`, `RUNBOOK.md`, `CLAUDE.md`

#697 (BT `rear_gradient_max` 0.1049 to 0.15 in `default`, exactly 0.15 and not 0.1549; the other two rearing values and
spawning stay). The value reaches `default`, `default_minimal`, `default_parent`, `default_mad` and
`default_minimal_mad`, which read `default`'s thresholds file. `default_tuned` and the three bundles that extend it keep
0.1049, knowledge's fitted value, which the fill copies over `default`'s: tried on a copy, the fill writes both tuned
files byte for byte as they are. `config_hash` moves for all nine, since each hashes `default`'s `config.yaml`, which
holds the thresholds file's checksum. No output token moves. In `tests/testthat/test-lnk_config.R` the table of the cells
where `default_tuned` departs from `default` gains this one, and `default`'s three bull trout rearing cells are held to
the knowledge repository's register in a check of their own, since the register has no spawning row for the species.
The PARS vignette compares the two bundles' bull trout rows as it builds, and stops once `rear_gradient_max` differs. Its
check, its "Four bull-trout cells" sentence, its cached km and the README figure all change here, so PARS is one of the
groups measured, with `default` and `default_tuned` classified on one segmentation, and `data-raw/wsg_vignette_data.R`
and `data-raw/readme_figure.R` run after it. Three things to know before that build:
(1) `default_tuned` reads wet's flow, and #687 has that table reloaded before any new build that reads it (batch 25). Its
own thresholds do not move here, but the vignette compares the two bundles on one segmentation, and its cache is from a
build at link 0.105.0. So the plan first settles whether `default_tuned` is built again. If it is, #687's reload comes
first, with batch 25's steps for the old table and what they stop. Whatever is built at the current commit also moves for
what changed in link, fresh and the inputs since 0.105.0, so the gradient's share is read from `default` built at the old
value and at 0.15 from one commit, never from new km against the cached ones.
(2) `data-raw/wsg_vignette_data.R` names its two source schemas in `tuned_schemas`, scratch ones from #480. Point that
line at the new build first: left alone, it caches the old km again with no error.
(3) The script also rewrites the other four files in `inst/vignette-data/` from whatever the persist schemas hold that
day. Commit only the two `pars_tuned` files, and restore the four.
`README.md` prints `default`'s bull trout row, 0.1049 among its values, and PARS km measured at the old value, and
`RUNBOOK.md`'s comparison of the two size models in PARS was measured there too.
Gate, in the owner's words: should the default maps show bull trout rearing in streams up to 15 % steep, instead of about
10.5 %? The published evidence reads both ways (#697 lists it): one study cut its streams at 15 % because under 1 % of
the fish records in its database were steeper, and bull trout have been found to about 16 %; two papers call them rare or absent above 10 %
in Idaho, and one fitted model of young bull trout nears zero at 10 % in a Northwest Territories watershed, where its
author says it did poorly. link's own check against fish records (`research/habitat_scoring.md`)
supports about 13.5 % and not beyond (8 locations found where 25 were expected), counting bull trout and Dolly Varden
together; for bull trout alone it does not settle going past 10.5 %. Yes; no; or wait for the knowledge repository's
open read of seven more sources, and then whether move 17's builds wait too.
What each answer does here: a yes merges this move and frees move 17. On a no, or a wait that move 17 is not to share, a
small pull request takes 53 out of move 17's `waits on` cell and its sentence out of batch 25, since closing an umbrella
frees nothing; on a no it closes #697 and this move too, and on a wait this move's state becomes `**waiting**` on that
read. A value other than 0.15 goes into the knowledge repository's register first, since its test compares the two.
The evidence is cited at that repository's merge commit (d32fe530), not the branch commit the issue
names. `research/habitat_thresholds.md` is 13 words under the research check's limit (2,987 of 3,000), so the value's
basis goes in `research/habitat_baselines.md`, where grayling's and chinook's went.
A before-and-after build of a few bull trout groups measures what moves, as batch 43's did. Move 17 waits on this move.
Until `default` is exported again, the published maps keep drawing `default` at the old value.
Closes when `default` holds 0.15 with its basis in `research/habitat_baselines.md`, the tests and the vignette pass and
the measured build is recorded; or when the owner says no.
Members: #697.

### 73. `research/recompute_cost.md` re-read against the code

- [ ] Carried by move 54, #90002

**Touches:** `research/recompute_cost.md`, `research/README.md`

#689 (the file's `**Verified:**` line reads 2026-10-27, and three of its statements are out of date). Read against
`origin/main` on 2026-12-29: "The provincial share is not measured here" is out of date, since
`research/study_area_run.md` records two provincial recomputes after it (156.2 and 126.8 min summed, on builds of about half the segments, so the fall is not the
walks' alone); the upstream
observation walk is still listed among the walks that keep arrays, while `R/lnk_pipeline_access.R` asks it for the
distinct species; and the row counts come from a build that held a gradient barrier once per group on its line. The issue
also asks for the recompute minutes of two later `default` builds, exported on 2026-11-14 and 2026-12-25: an export
carries its builds' recompute rows (`log_recompute.parquet` under `provenance/`), and a publish replaces the first export's
parts but never deletes `provenance/`, so both builds' rows should still be in the published root, found by their
recompute ids (not opened by this pass). The 2026-10 measurements stay, as dated measurements. Gate: none. Closes when each section is re-read, its own list is met and the research check no
longer flags the file.
Members: #689.

### 74. `CLAUDE.md` cut to its working rules

- [ ] Carried by move 54, #90002

**Touches:** `CLAUDE.md`, `RUNBOOK.md`, `research/`, `data-raw/recompute_schedule_sim.R`, and the comment of one host-prep script that cites this file

#695 (keep working rules, commands and one-line pointers above the conventions marker; move a finding that still holds
to `research/`; drop a dated status another file already records, after checking that it does). What the plan has to know:
(1) Most of the text is dated Status sections (118 at 0.126.0). Each goes only once its content is found elsewhere (`NEWS.md`,
`research/`, `RUNBOOK.md`, the issue's archive) or moved there, and the plan's notes keep one line per section saying
which.
(2) 68 paragraphs open with "Owed". An owed step that is still open goes into the issue or batch that will do it, or an
issue of its own, before its section goes. A line about one machine's scratch goes to that machine's own notes, never
into an issue here.
(3) `RUNBOOK.md`, comments in two `data-raw/` scripts and four `research/` files point into `CLAUDE.md`; search for its name and set each
pointer right (`research/provincial_run_runbook.md` already names a heading that is gone).
(4) `research/habitat_thresholds.md`, `research/barrier_rules.md` and `research/species_presence.md` are within 50 words
of the research check's limit, so a finding for one of them needs room made first.
(5) The local database section names `docker start` for a stopped container, and `docker compose up` for the first start
alone.
(6) The file says where a release's record goes from now on, or the sections come back.
A finding moved to a new research file gets its row in `research/README.md`. Gate: none. Closes when the four items of its proposed solution are
met; the pull request gives the size before and after.
Members: #695.

"""

CLOSED = """- #700: closed 2026-12-29 by PR #701 (0.121.0), on the publish track: the Elk River in the habitat review groups, with westslope cutthroat's tuned rearing rule drawn (`default_tuned_review`).
- #690: closed 2026-12-28 by PR #699 (0.120.0), on the publish track: no upper flow limit on chinook, coho and steelhead rearing in the tuned bundles.
- #694: closed 2026-12-28 by PR #698 (0.119.0), on the publish track: map tiles of the habitat review set.
- #332: closed 2026-12-28 by PR #693, on the publish track: the habitat review set, two configs, the grades and the lines in one GeoParquet file.
"""

EDITS = [
    ("the Verified block",
     "How to use this file: `/backlog-sweep` writes it.",
     VERIFIED + "How to use this file: `/backlog-sweep` writes it."),
    ("move 17's waits",
     "| C | 3, 13, 14, 16, 18, 19, 21, 22, 23, 24, 26, 27, 30, 31, 32, 33, 34, 39, 40, 45, 51 | opus |",
     "| C | 3, 13, 14, 16, 18, 19, 21, 22, 23, 24, 26, 27, 30, 31, 32, 33, 34, 39, 40, 45, 51, 53 | opus |"),
    ("move 25's state",
     "(its target-group build and its grades landed 2026-12-26; its habitat layer, #332, is to come)",
     "(its builds, grades, habitat layer and tiles have landed, the last on 2026-12-29; the map that reads them, in "
     "another repository, is to come)"),
    ("the new moves' rows",
     "\nRows are in the order to take them",
     ROWS + "\nRows are in the order to take them"),
    ("the publish track",
     "#332, the habitat layer the review map reads, a GeoParquet file (the grades it reads were uploaded on 2026-12-26, "
     "and its body gives their path and columns), #566,",
     "#332, the habitat layer the review map reads, a GeoParquet file (closed by PR #693), its tiles, #694 (closed by PR "
     "#698), the upper flow limits, #690 (closed by PR #699), the Elk River group, #700 (closed by PR #701), #566,"),
    ("what knowledge waits on",
     "and chinook's rearing MAD floor (#588) in batch 43.",
     "and chinook's rearing MAD floor (#588) in batch 43; bull trout's proposed rearing gradient (#697) in batch 72, "
     "which its next retune starts from only if the build it runs on holds it."),
    ("the new batches' Order rows",
     "useful before move 17's host steps, and not a wait |\n",
     "useful before move 17's host steps, and not a wait |\n" + ORDER),
    ("batch 25's wait on move 53",
     "Move 52 merges before this move's pre-run gate",
     "Move 53 (bull trout's rearing gradient in `default`, #697) lands before it too: it moves the `default` family's\n"
     "`config_hash` and what `default` draws, and the knowledge repository's next retune starts from the new value only on a\n"
     "build that holds it.\n"
     "Move 52 merges before this move's pre-run gate"),
    ("batch 25's builds and the old load",
     """(2) The builds of December 2026 in `fresh_default_mad`, `fresh_default_tuned` and `fresh_default_tuned_parent` read the
load built on 2026-10-24. On a host whose comment still names that load, copy its annual pick (`scenario = 'historical'
and month = 0 and pick`, about 4.5 M rows) to a side table that names it before the drop: the published parts have been
replaced since, more than once, and #687's count needs the old flow.
(3) Confirm that `wet::wet_catalog()` reads the manifest, then drop the table by hand at a time nothing reads it: a load
that fails after the drop leaves no table.""",
     """(2) The builds of December 2026 in `fresh_default_mad`, `fresh_default_minimal_mad`, `fresh_default_tuned`,
`fresh_default_tuned_parent` and `fresh_default_tuned_review` read the load built on 2026-10-24. On the host that holds
that load whole, it is kept (owner, 2026-12-28, in #687's body): rename the table aside as
`fwa_v1_segment_monthly_20261024` rather than drop it, and delete it only on the owner's word. #687's count reads the old
flow there. On another host whose comment names that load, copy its annual pick (`scenario = 'historical' and month = 0
and pick`, about 4.5 M rows) to a side table of another name before the drop: the published parts have been replaced
since, more than once.
(3) Confirm that `wet::wet_catalog()` reads the manifest, then rename or drop the table by hand at a time nothing reads
it: a load that fails after that leaves no table under the name the builds read."""),
    ("batch 25's sentence on #332",
     """#332, on the publish track, plans rows in `data-raw/pretest_inputs.csv`, and any change to that file voids a gate record,
so it merges before this move's gate or after its runs.
""",
     """After the reload the knowledge repository's review grades cannot be made again on that database until its next
promotion (#687's body), so a new round of the habitat review map comes before the reload or after that promotion.
"""),
    ("batch 34's wait",
     "It waits until the habitat review map is out: the map's target-group build, #540, landed on 2026-12-26 (0.117.0) and\n"
     "its grades the same day, and its habitat layer (#332) is still to come.",
     "It waits until the habitat review map is out: the map's builds, grades, habitat layer and tiles have landed (#540,\n"
     "#332, #694, #700), and the map that reads them, in another repository, is still to come."),
    ("batch 34's gate",
     "Gate: the questions #678 lists; a deliberate departure from bcfishpass.",
     "Gate: the questions #678 lists; a deliberate departure from bcfishpass, and what it does to the exact-reproduction bar."),
    ("the new batch sections", "Members: #677.\n\n## Singles\n", "Members: #677.\n\n" + SECTIONS + "## Singles\n"),
    ("the closed lines",
     "## Closed and transferred\n\n",
     "## Closed and transferred\n\n" + CLOSED),
]


def main():
    if len(sys.argv) != 2:
        sys.exit("usage: backlog_edits.py <file>")
    path = sys.argv[1]
    with open(path, encoding="utf-8") as f:
        text = f.read()
    if "#90001" in text or "#90002" in text or "the pass's own issue, #705" in text:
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
