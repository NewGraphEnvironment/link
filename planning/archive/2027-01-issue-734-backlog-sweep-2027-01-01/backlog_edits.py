#!/usr/bin/env python3
"""The backlog pass of 2027-01-01 (#734), as edits to planning/backlog.md.

    python3 planning/active/backlog_edits.py <path to a copy of the file>

Edits the file in place. Each anchor must match exactly once, or nothing is written and the exit
is 1. Two stand-in numbers hold until the build files the issues: #90001, the new move's umbrella,
and #90002, the issue split from #725. A file that already holds either, or this pass's Verified
block, is refused.
"""
import sys

VERIFIED = """**Verified:** 2027-01-01 against 24 open issues · **Produced by:** a read of the four open issues the file did
not place (#732, #731, #725, #723; no comments on any) and of the bodies of the placed ones; each premise against `origin/main`
(9557e8be, link 0.129.3): the driver's token check still reads one file; `recompute_parity.sh` takes three functions out of that
driver, and its test copies it; the release hook #725 asks for is supported by the merge procedure now; four files are read by path
where #725 names three; #203's audit finds one live join on `id_segment` alone, in a script that builds views for QGIS; #725's first two boxes wait for a book, so they become an issue of their own; `research/known_suspected_km.md`
is flagged on age too, and #723 already names part of it; open work in the organization's other repositories on the same subjects
(`org:NewGraphEnvironment is:open do_token`, `... barrier_override_evidence` and `... barrier override evidence`, `... release_hook`,
`... McPhail 2007`): requests in the infrastructure repository on the same credential, one of which waits on #731, and one in the
knowledge repository that reads the lift evidence from a build's own tables; link's fresh pin is v0.68.1 (#730), so the condition
#203 was waiting on is met, and its line says what is left; the outside waits re-read: crate's snapshot contract (move 15), fwapg's
decision on the default downstream walk (#366) and the map that reads the review set (move 25), all still open; move 17 was claimed
at this read, both its pre-run gates passed and no run started; the research check (3 files flagged: the 2026-05-11 parity record on
sections, a historical file move 24 left as it is, and the two files of batch 79 on age) · the pass's own issue, #734 · one umbrella
filed, for move 56, and one issue split from #725

"""

ROW = """| - [ ] 56 | #90001 | 78, 79, 80: the driver's token check and a test that fails on a busy machine, two research files on fish records, six small steps from the `CLAUDE.md` cut (4 issues) | open | X | — | opus |
"""

ORDER = """| 78 | #90001 | the driver's token check, and a test that fails on a busy machine: #731, #732 | 2 | — | likely | the test copies the driver, and the script it tests takes its pool from it, so both are proved by stub tests of the driver's scripts |
| 79 | #90001 | two research files on fish records re-read against the code: #723 | 1 | — | likely | both files rest on the same rule for which records count, and both still call closed issues work to come; no code moves |
| 80 | #90001 | six small steps from the `CLAUDE.md` cut: #725 | 1 | whether the habitat export carries the records behind each lifted barrier | — | each is too small for a move of its own, and batch 78 needs the same full suite run |
"""

SECTIONS = """### 78. The driver's token check, and a test that fails on a busy machine

- [ ] Carried by move 56, #90001

**Touches:** `data-raw/study_area_run.sh`, `data-raw/study_area_hosts.sh`, `tests/testthat/test-study_area_hosts.R`, `tests/testthat/helper-study_area_hosts.R`, `tests/testthat/test-recompute_parity.R`

#731 (the pre-run check in `data-raw/study_area_run.sh` reads `do_token` from `terraform.tfvars` alone, while `tofu` prefers a value in
any `*.auto.tfvars` beside it). What the plan has to know:
(1) The read sits inside `preflight_local()`, which no test runs. A test for each row of the issue's table needs the read in a
function of its own; `data-raw/study_area_hosts.sh` is the driver's library whose tests already run over stub directories.
(2) The token stays out of the command line and out of every message: the message names the file, never the value. The tests write made-up
tokens to a temporary directory and never read a real one.
(3) The check covers the two kinds of file the issue names. Where a JSON variable file lies beside them, it stops and names that file rather
than guess. Where no file has a token, its message says whether `TF_VAR_do_token` is set. Confirm the order of these in OpenTofu's documentation.
(4) `data-raw/recompute_parity.sh` takes `csv_lines()`, `recompute_one()` and `run_recompute_pool()` out of the driver by their first lines, so
those three keep their shape.
(5) A request open in the infrastructure repository asks the same pre-flight to compare the accounts behind the two credentials. It is
not part of this batch.
#732 (`tests/testthat/test-recompute_parity.R` failed in four tests on a busy machine and passed alone). Which lines failed was not
recorded. Three things in the file rest on the clock, read on 2027-01-01 and not run under load: the wait for the line that says where
to send the signal gives up after 100 tries 0.1 s apart and sends it anyway; some stubs hold a step open for only 1 or 2 s and the signal
has to land inside that; and two tests cap the whole run at 18 and 20 s. Move 55 settled the same fault in `tests/testthat/test-study_area_legs.R` by having
the stubs wait, up to a deadline, for what they need (#707). The proof is the file passing while the machine is loaded, and still failing on a
broken copy of the script (`LNK_TEST_PARITY`).
Neither this load proof nor the full test suite runs on the machine that is building move 17 while one of its gates or runs is going: the
live tests use the same database, and the runs' minutes set how the next one is packed. Use another machine, or the time between runs.
Move 17's runs start from its own branch, and its plan takes nothing from `main` until the last run's checks pass, so this move's code
reaches none of them. **One order holds all the same:** merging #731 lets the place the token is kept be changed, and that branch's driver still
reads the old place. That change waits until move 17's last cloud run has launched, or until its branch carries #731.
Gate: none. Closes when #731's four proposals and (3) are met and #732's file waits for what it needs, with a deadline so that it can fail and
cannot hang.
Members: #731, #732.

### 79. Two research files on fish records re-read against the code

- [ ] Carried by move 56, #90001

**Touches:** `research/observation_breaks.md`, `research/known_suspected_km.md`, `research/README.md`

#723 (`research/observation_breaks.md` lists work as owed that is done, and its measurements are from before the rule that a species' records
include its alias codes). The research check flags `research/known_suspected_km.md` on age too, last verified 2026-10-31, and #723 takes it
in whole since 2027-01-01, so the batch re-reads both files and dates both. Stale in the second file at this read: its header says #398 and #400
block it, and "What will move these numbers" has them to come, while both closed on 2026-11-17; the same section leaves `fresh_default` to be modelled again at "the next provincial run"; "Not done, and not filed" still has the export's
access column to build, which #423 added. Read them against `R/lnk_pipeline_break.R`, `R/lnk_observation_records.R`, `R/lnk_pipeline_access.R`,
`R/lnk_rollup_wsg.R` and `RUNBOOK.md` §2c. The October measurements stay, as dated measurements of the builds they name. Nothing is built again for
this: each file says which link version its tables were built at, and that the record rule of 0.84.0 came after them.
A build is named by its date and version, never as "the next run", since move 17's `default` run is about to be one.
`research/README.md` changes only where a file's row no longer describes it.
Gate: none. Closes when #723's list is met for the first file and the second carries a current date with its stale statements corrected.
Members: #723.

### 80. Six small steps from the `CLAUDE.md` cut

- [ ] Carried by move 56, #90001

**Touches:** `R/lnk_config.R`, `tests/testthat/test-lnk_config.R`, a new `.claude/release_hook`, `data-raw/habitat_variants_score.R`, `data-raw/build_species_views.R`, `research/habitat_scoring.md`, `RUNBOOK.md`, `CLAUDE.md`, `R/lnk_export_groups.R`, `R/lnk_downstream.R`, `data-raw/habitat_publish.R`, `R/lnk_scenario_export.R`, `tests/testthat/test-lnk_export_groups.R`, `tests/testthat/test-lnk_downstream.R`, `tests/testthat/helper-export.R`, `man/lnk_scenario_export.Rd`, `man/lnk_downstream_files.Rd`, `man/lnk_downstream_load.Rd`

#725 (small steps that stood in the old `CLAUDE.md` or came out of its reviews, and were in no other issue). The two that wait for a book were split from it as #90002; the six it
holds are this batch. What the plan has to know:
(1) **The release hook.** The merge procedure runs a tracked `.claude/release_hook` once the version is written: a `run:` line with
`{version}` and a `writes:` line. `data-raw/vocabulary_version_fill.R` takes the version as its one argument and refuses a version already tagged, which
fits. A global ignore rule can hide `.claude/`, so the file is added with `git add -f`. `.Rbuildignore` leaves the folder out of the package
already. The hand step in `CLAUDE.md`'s rule on `next` goes; the check on the tag can stay.
(2) **The overlay refusal.** The model reads four files by path: the thresholds, the method table, `species_modelled.csv` and
`parameters_mapping_code_rules` (`.lnk_mc_rules()` in `R/lnk_mapping_code_rules.R`), which `bcfishpass` and `default` declare, neither with an overlay. The
refusal covers all four where a bundle is loaded, a parent bundle's overlay included. `RUNBOOK.md` §7 ("Never put an overlay on the thresholds or the method
table") and one sentence of `CLAUDE.md` then say that it is refused.
(3) `R/lnk_config.R` and the driver (batch 78) are both on the modelling path in `data-raw/pretest_inputs.csv`, so each voids the pre-run gate's
record for the next run from `main`. Move 17's runs are not touched (batch 78 says why).
(4) **The scoring floor.** `data-raw/habitat_variants_score.R` defaults to `--floor=found`, which `research/habitat_scoring.md` says can hardly ever
reject a loosening. Since #480 the script refuses ladder rows, and the flag sets only the label "floor of record" in a run's `stamp_score.txt`: a model or
bundle variant is decided on the expected count whatever the flag says. The default becomes `expected`, so that the label names the count that decides; no
verdict moves. The research file states the default and says that the flag picks the reading a run reports, and both sentences change with it.
(5) Two passages of `RUNBOOK.md`: §8d's `--minutes-exclude=KTSU,OKAN` is said to be an example, since both groups have been measured again, and the last sentence of §6d's "Not yet" paragraph, on discharge from wet, goes, since
the export has read it since #331.
(6) With them, one line #203's audit turns up: the `--bcfp` views of `data-raw/build_species_views.R` join the mapping codes on `id_segment`
alone, so on a schema that holds more than one group a segment repeats once for each group that uses its number. The join takes `watershed_group_code` too, and a view then has as many
rows as `streams`, shown in a scratch schema and never in one move 17 is building. An old map helper, `data-raw/maps/_lnk_map_compare.R`, has the same join on
a table link no longer writes, and is left. #203 stays open, a single: the pull request names it without closing it.

**Gate:** whether the habitat export carries the records behind each lifted barrier (`barrier_override_evidence`). (a) Recommended: no. The records stay in the database
of the machine that built them, where the one reader found, in the knowledge repository, takes them, and `RUNBOOK.md` §6d, which says nothing of them today, gains a sentence that they are left out on purpose. Nothing
published changes. (b) yes, as a third table for each group from the next export on. Someone who reads the published barriers can then see which
fish records lifted one; the records' keys and dates become public with the rest when `habitat/fwa/v1/` is opened, link's own sightings among them.
A link from before the change refuses a one-group run against an export that holds the third table, so every machine is updated first. `default`, as
move 17 publishes it, will not hold it until it is exported again, and move 25 may change the table's columns once more. For the builder: one-group runs
fetch every table in `.lnk_export_group_tables()` and refuse a manifest that lists others, so the new reader takes both kinds of export and does not load
this table; its two `date` columns have no Parquet mapping yet; and the last ten files on the Touches line are edited for this answer alone. If it proves more than a small change, it becomes an issue of its own.

**Done when:** #725's six boxes are ticked, the export's by the owner's answer, and (6)'s view has as many rows as `streams` on two or more
groups.
Members: #725.

"""

SINGLE_203_OLD = ("so what is left is link's own choice, best read again when link's fresh pin reaches v0.64.0.")
SINGLE_203_NEW = ("so what is left is link's own choice. link's pin passed that version on 2026-12-31 (v0.68.1, #730) and no output moved. "
                  "One live join still uses the number alone (batch 80 mends it), and the change would owe a new province-wide build of every schema, "
                  "so read it again before the provincial builds that follow move 17's.")

SINGLE_203_COST_OLD = "a globally unique `id_segment` re-models every persist schema and changes the export key."
SINGLE_203_COST_NEW = ("a globally unique `id_segment` re-models every persist schema; the exp"
                       "ort's key is the stream line and its measures, and stays.")

SINGLE_BOOK = """- #90002: eleven presence calls to check against McPhail (2007), and the native-or-introduced table; split from #725, and waits for the book, which the owner would have to get.
"""

CLOSED = """- #730: closed 2026-12-31 by PR #733 (0.129.3), on its own: fresh v0.68.1 and crate v0.29.0 pinned before move 17's runs, no output moved.
- #717: closed 2026-12-31 by PR #728 (0.129.0), on the publish track: no upper flow limit on westslope cutthroat rearing in `default` and `default_tuned`.
"""

HOW = "How to use this file: `/backlog-sweep` writes it."
# (name, anchor, replacement)
EDITS = [
    ("the Verified block", HOW, VERIFIED + HOW),
    ("the new move's row", "\nRows are in the order to take them",
     ROW + "\nRows are in the order to take them"),
    ("the publish track", "#717 (its plan is on its own branch)", "#717 (closed by PR #728)"),
    ("the new batches' Order rows", "\n### 1. The parent gradient and the grad tokens",
     ORDER + "\n### 1. The parent gradient and the grad tokens"),
    ("the new batch sections", "\n## Singles\n", "\n" + SECTIONS + "## Singles\n"),
    ("single #203", SINGLE_203_OLD, SINGLE_203_NEW),
    ("single #203's cost", SINGLE_203_COST_OLD, SINGLE_203_COST_NEW),
    ("the new single", "\n## Closed and transferred\n\n",
     SINGLE_BOOK + "\n## Closed and transferred\n\n" + CLOSED),
]


def main():
    if len(sys.argv) != 2:
        sys.exit("usage: backlog_edits.py <file>")
    path = sys.argv[1]
    with open(path, encoding="utf-8") as f:
        text = f.read()
    if "#90001" in text or "#90002" in text or "the pass's own issue, #734" in text:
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
