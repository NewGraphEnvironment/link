# Findings — Backlog sweep 2027-01-02 (#746)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## The checks

Each claim the draft makes, with its source, read 2027-01-02 at `origin/main` b9bcb58b (link 0.130.0).

| claim | source | verdict |
|---|---|---|
| link pins fresh v0.68.1; the latest release is v0.69.0 | `DESCRIPTION` 33 and 45; fresh's releases, 2027-01-02 05:17 UTC | held |
| the function changed between the two | fresh's comparison of the two tags: `R/frs_barriers_minimal.R`, `R/frs_cluster.R`, `R/frs_habitat.R` | held |
| a change to it needs new `cut` tokens | `RUNBOOK.md` 1262 to 1273, "Code changes can need a token too" | held; #744 does not say it |
| three live `cut` tokens, and a grad token that names one | `inst/extdata/vocabulary.csv`: `cut-full-top-5`, `cut-full-ssf-all-4`, `cut-min-2`, `grad-parent-2` (`parent_cut=cut-min-2`) | held |
| a group built again under a parent bundle is refused where its networks are older | `.lnk_gradient_parent_judge()`, `R/lnk_gradient_parent.R` 308 to 322: the group's newest full and minimal builds must carry this build's tokens | held, group by group; stored builds stand |
| the rebuild is owed in the 19 groups | #744's last box, "in the groups above" | corrected in the Plan review: the first draft said the whole province |
| the seeding script refuses rows from an older build | `data-raw/barriers_seed.R` 158 to 160 | held |
| the files on batch 81's Touches line name a live token | `git grep` for the four tokens outside `NEWS.md`, the logs and `planning/` | held; `data-raw/streams_parent.R` accepts any numbered successor, so it is not edited |
| the configs' README is generated from the dictionary | `inst/extdata/configs/README.md` 139 and 151; `R/lnk_dictionary_readme.R` | held |
| eleven dictionary rows name lines that no longer hold what they cite | rows 2 and 6 to 15 of `dictionary_parameters_fresh.csv`, lines 1443 to 1522, against fresh's `R/frs_habitat.R` at v0.68.1 and v0.69.0 | held at both |
| move 17's branch takes `main` again | its plan, before its first later run that rents machines; #502, "Answered by the owner, 2027-01-02" | held |
| nothing compares a reduced table with its raw one | `R/lnk_pipeline_prepare.R` 860, the one call; its tests | held |
| both tables stand where the check goes | `R/lnk_pipeline_prepare.R` 800 to 862 | held |
| on one line the codes can contradict the measures, and fresh wants both | fresh's `.frs_barriers_reduce()` at v0.69.0, and its comment | held |
| a release that fills `next` voids the gate's record | `RUNBOOK.md` 3394 to 3397 | held |
| the step's tests run on a stand-in connection | `tests/testthat/test-lnk_pipeline_prepare.R` 293 to 325 | held |
| that file voids the gate's record | `data-raw/pretest_inputs.csv` 43 to 47; the pin's own files 156, 159 and 166 | held |
| the judgements read only the minimal network's log rows | `R/lnk_gradient_parent.R` 170 to 192, 207 to 250 and 365 to 400 | held |
| `streams` is about 9 GB a network | #743's body | held by its text; not measured again, since a run is using that database |
| a run on exact lists settles access in the recompute | `data-raw/study_area_run.sh` 53 to 63 | held |
| a cloud machine loads the source data at its prep | the prep script's header, step 5 | held |
| the driver refuses cloud machines without a reload, whatever the note | `data-raw/study_area_run.sh` 1393 to 1410; `RUNBOOK.md` 3585 to 3594 | held |
| a parent bundle takes the minimal network's schema from that bundle | `R/lnk_gradient_parent.R` 59 and 102 to 119; `LNK_SCHEMA` sets the leaf bundle's alone, `data-raw/wsg_run_one.R` 89 | held |
| the driver and the consolidate script are watched files | `data-raw/pretest_inputs.csv` 231 and the paths in `data-raw/pretest.R` | held |
| 0.25 dollars an hour a machine | #502's comment of 2027-01-01 06:44 UTC | held by its text |
| no bundle pauses a species now | `inst/extdata/configs/default/species_modelled.csv`, every row `t`; `RUNBOOK.md` 2338 | held |
| #745's plan is parked on its own branch | that branch on origin, one commit, its plan files alone | held |
| the one live join on the segment number alone is mended | PR #742 (0.130.0), batch 80's (6) | held |

## Umbrella bodies

Each head below, then the script's output for its move, copied from the draft.

**Backlog move 57: fresh 0.69.0 and the tokens it moves, a check that the reduced barriers hold**

> **If we do it:** builds keep the cuts they now lose in 19 watershed groups, and one that loses a barrier in the reduction stops in the group where it happened. **If we never do:** new builds go on losing cuts in 19 watershed groups, 2.5 to 2.9 km of stream reads accessible that is not, and the next such fault is found by reading code.
>
> Move 57 of link's backlog, [`planning/backlog.md`](../blob/main/planning/backlog.md). Start it with `/planning-init <this issue>` once move 17 is ticked: one phase per batch, one PR. `/gh-pr-merge` ticks the move on merge. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 57, and places it nowhere in the backlog file.
>
> **Waits on:** move 17, ticked in `planning/backlog.md` first.
>
> ## Batch 81: fresh 0.69.0, and the tokens it moves
>
> **Why here:** one pin; the dictionary's text stops being true at it, and the next province-wide rebuild needs it
>
> **Touches:** `DESCRIPTION`, `R/lnk_preflight_fresh.R`, `inst/extdata/vocabulary.csv`, `inst/extdata/configs/dictionary_parameters_fresh.csv`, `inst/extdata/configs/README.md`, `inst/extdata/configs/default_mad/README.md`, `inst/extdata/configs/default_minimal/README.md`, `inst/extdata/configs/default_minimal_mad/README.md`, `inst/extdata/configs/default_parent/README.md`, `inst/extdata/configs/default_tuned_xing/README.md`, `inst/extdata/configs/default_xing/README.md`, `tests/testthat/test-lnk_vocabulary.R`, `tests/testthat/test-lnk_gradient_parent.R`, `tests/testthat/test-lnk_log.R`, `research/output_vocabulary.md`, `research/habitat_thresholds.md`, `research/bcfp_segmentation_parity.md`, `RUNBOOK.md`, a new `data-raw/logs/fresh_pin_744/`
>
> #744 (pin fresh v0.69.0, whose `frs_barriers_minimal()` keeps a barrier on every blocked path, so cuts come back in 19 groups). What the plan has to know:
> (1) **After move 17's last run.** Its builds are on v0.68.1, and its branch takes `main` again before its next run that rents machines, so a pin merged before then would put two freshes in one set of builds.
> (2) **New tokens, which #744 does not list.** `RUNBOOK.md` ("Code changes can need a token too") has a change to this function retire and replace the `cut`
> tokens: `cut-full-top-5`, `cut-full-ssf-all-4` and `cut-min-2`, each with a successor on the same spec. `grad-parent-2` names `cut-min-2` in its spec, so it
> gets a successor too. Both columns take `next`, and the pull request is a minor bump. What follows, for `NEWS.md`: stored builds stand, but a group built again under a parent bundle is refused until both its
> networks are built at the new tokens, in any group and not in the 19 alone, and `data-raw/barriers_seed.R` refuses rows from an older build.
> (3) **Which release.** v0.69.0, or a later one that moves no output of link's. Two faults still open in fresh move access by more than this one (about 52 and 33 km): a release that holds either goes to the owner first.
> (4) **#744's last box, the rebuild of what is stored, is not this pull request's work.** The build files it as an issue of its own, naming move 57, before the pull request that closes #744. It is owed in the 19 groups #744 lists, in
> every build made on fresh 0.68.1 or earlier. The issue quotes the owner's decision of 2027-01-01 that the fix goes into the next province-wide rebuild, asks the owner how much is built again and whether it waits for the two faults in
> (3), and says that #203 is read before it.
> (5) The test builds take the groups #744 names, none of which has been built on the fix: some of CLRH, FINL, LNTH, NASC and TAHR. They go into scratch schemas, while no other build runs on that database. The stored builds of
> 2027-01-01 can be the side before only where the source data is still what they read, and move 17's later runs load it again, so expect to build both sides.
> #741 (two rows of the dictionary on the parent stream near a confluence, true up to fresh 0.68.2). `inst/extdata/configs/README.md` is generated from the dictionary. Eleven of its
> rows, those two among them, name lines of fresh's `R/frs_habitat.R` that no longer hold what they cite, so read all eleven again at the new tag.
> Gate: none. Closes when every box of #744 but the rebuild and both of #741's are ticked, every bundle resolves to live tokens, each changed flag in the test builds is explained, and the rebuild has its own
> issue.
> Members: #744, #741.
>
> | issue | title |
> |---|---|
> | #744 | Pin fresh v0.69.0, which restores barriers the builds lose in 19 watershed groups |
> | #741 | Say in the dictionary that the cluster check's parent stream needs a watershed code with a parent, at the next fresh pin |
>
> ## Batch 82: A check that the reduced barriers hold
>
> **Why here:** it stops groups on the old fresh, so it comes after the pin; one pre-run gate on the branch serves both
>
> **Touches:** `R/lnk_pipeline_prepare.R`, `man/lnk_pipeline_prepare.Rd`, `tests/testthat/test-lnk_pipeline_prepare.R`, `tests/testthat/test-lnk_pipeline_load.R`, `RUNBOOK.md`, a new `data-raw/logs/barriers_hold_740/`
>
> #740 (after each species' reduction, every barrier is in the reduced table or has a kept one at or below it, or the group stops). What the plan has to know:
> (1) It comes after batch 81 in the same branch: on fresh 0.68.1 the check stops the groups that lost a cut.
> (2) The place is the loop in `.lnk_pipeline_prep_minimal()`, right after the call to `fresh::frs_barriers_minimal()`, where `barriers_<sp>` and `barriers_<sp>_min` both still stand in the
> working schema.
> (3) The rule is the issue's. On one line the measures alone answer: the kept barrier is the same one, a lower one, or no more than the tolerance above. Between two lines `fwa_upstream()` answers. Asked on one line too, it
> can contradict the measures, and the fault passes. On one line fresh itself wants both the function's yes and the lower measure, so the check is the looser of the two there.
> (4) The tests of this step run on a stand-in connection that records statements and returns no rows, so the check is a function of its own that they can replace. The two new tests in the issue, the
> reduction that drops a needed barrier and the one on ordinary codes, run on a database.
> (5) `R/lnk_pipeline_prepare.R` voids the pre-run gate's record, as the pin does, so one gate on the branch, after both batches, serves #744's box. The release then fills `next` in the vocabulary, which voids that record too, so
> the gate runs again at the release commit before the next provincial run (`RUNBOOK.md` §8d).
> (6) The time it adds is measured on the largest groups, against each group's whole build, and goes into `RUNBOOK.md` with what to do when it stops a group.
> Gate: none. Closes when #740's five boxes are ticked.
> Members: #740.
>
> | issue | title |
> |---|---|
> | #740 | Check in every build that the reduced barriers still hold the barriers they came from |

**Backlog move 58: Cloud machines in a province-wide build under a parent bundle**

> **If we do it:** a province-wide build under a parent bundle shares its groups with cloud machines, as the other province-wide builds do. **If we never do:** each one runs on one machine for about 11 hours, and nothing else can use that database meanwhile.
>
> Move 58 of link's backlog, [`planning/backlog.md`](../blob/main/planning/backlog.md). Start it with `/planning-init <this issue>` once move 17 is ticked: one phase per batch, one PR. `/gh-pr-merge` ticks the move on merge. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 58, and places it nowhere in the backlog file.
>
> **Waits on:** move 17, ticked in `planning/backlog.md` first.
>
> ## Batch 83: Cloud machines in a province-wide build under a parent bundle
>
> **Why here:** it edits the driver and the cloud prep, which the other two batches leave alone
>
> **Touches:** `data-raw/study_area_run.sh`, `data-raw/study_area_hosts.sh`, `data-raw/schema_consolidate.R`, `data-raw/snapshot_bcfp.sh`, a new `data-raw/parent_inputs_ship.R`, `data-raw/pretest.R`, `data-raw/pretest_inputs.csv`, `data-raw/README.md`, `inst/extdata/configs/default_parent/README.md`, `tests/testthat/test-driver_config.R`, `tests/testthat/test-study_area_hosts.R`, `tests/testthat/test-schema_consolidate.R`, a new `tests/testthat/test-parent_inputs_ship.R`, `RUNBOOK.md`, a new `data-raw/logs/parent_hosts_743/`; also the cloud machines' prep script and its test, in words because the scan of public text refuses their names
>
> #743 (send each cloud machine the rows a parent build reads, so that it can share the province with the machine that holds them). What the plan has to know:
> (1) **After move 17, and after #745.** The copy is timed on a database that move 17's runs keep busy until they end, and the hours to compare with are those its `default_parent` run records. #745 changes the same driver files.
> (2) **Measure first.** The issue's own rule: where the copy takes most of the hours it saves, it is closed and says so.
> (3) **Less has to travel than the issue lists.** The two judgements read the minimal network's `log` rows and never its `streams` (`.lnk_streams_parent_builds()`, `.lnk_gradient_parent_apply()`), so that is one
> `streams` table of about 9 GB for the province, and not two. Whether any barrier rows have to travel is the first box's question: a run on exact lists under another bundle sends none, and its recompute
> settles access at the end.
> (4) **The source data is the hard part.** This build needs the data its full network was built on. Today a cloud machine's prep loads that day's data, and the driver refuses a run with cloud machines unless the machine that starts it loads again too.
> That load moves the crossings, and the build then refuses its groups. So the driver's rule gets an exception for a parent bundle, the machines take their source tables from the machine that starts the run, and the check compares them with what
> the full build's `log_input` recorded, where today it compares machines with each other. `RUNBOOK.md` §8d says to build such a chain without cloud machines, and changes with it.
> (5) **The proof builds one group new, and touches no stored build:** both networks, the parent rows, then the parent build on each of the two machines, all in scratch schemas and on one load of the source data. A parent bundle names its
> minimal network by bundle and takes that bundle's own schema, so scratch schemas need a pair of bundles that stand on the branch for the test alone and are gone before the merge. Built so, the proof does not depend on whether
> move 57 has merged.
> (6) `R/lnk_gradient_parent.R` does not change. Both judgements are expected to pass on a cloud machine as they stand, and the proof shows whether they do.
> (7) For `NEWS.md`: the driver and `data-raw/schema_consolidate.R` are files the pre-run gate watches, so the merge voids its record, and a parent table then pairs only two networks built on the same side of it.
>
> **Gate:** whether one cloud machine is rented for the measurement and the proof. (a) Recommended: yes, one machine for up to a day, about 6 dollars at the 0.25 dollars an hour of the January runs. It
> holds copies only, and is deleted at the end. (b) no. The time the copy would take is an estimate from its size, and the change is tested without a real machine. The group built both ways then becomes an issue of its own, and a province-wide run does not use
> the change until that is done.
>
> **Done when:** #743's boxes are ticked, the group built both ways in this move or, under (b), in an issue of its own; or the measured copy takes most of the hours it saves and #743 is closed with those numbers.
> Members: #743.
>
> | issue | title |
> |---|---|
> | #743 | Let cloud machines share a province-wide build under a parent bundle |

## Research issue

**Re-verify research/species_paused.md**

> **If we do it:** the file says what pausing a species does in link as it is now. **If we never do:** a reader takes it that `default` pauses kokanee and rainbow trout, and plans a tuning around it.
>
> `research/species_paused.md` was last verified on 2026-11-02, and the research check flags it on age (409 words, no dated sections).
>
> What to read it against:
>
> - [ ] It describes what "pausing KO and RB in `default` removes". Both are modelled again (#497 and #516), and no bundle pauses a species today. The measurements stay as dated measurements of the builds they name.
> - [ ] "73 groups", and the classes each species was alone at, against the presence table and access gradients of today.
> - [ ] "What does not move", against `R/lnk_barriers_unify.R`, `R/lnk_barrier_overrides.R` and `R/lnk_pipeline_break.R`.
> - [ ] `RUNBOOK.md`, "What a paused species does, and does not do", says the same things: one of the two carries each fact, and the other points to it.
> - [ ] A current `**Verified:**` date, and the file's row in `research/README.md` if it no longer describes it.
>
> No code moves and nothing is built again.

## Hand edits the build makes

Each through the issue's body, never a comment, after the umbrellas are filed.

- **#744**: a box under "Proposed" for the new tokens (retire and replace `cut-full-top-5`, `cut-full-ssf-all-4`, `cut-min-2` and `grad-parent-2`, as `RUNBOOK.md` asks), with what follows for a group built again under a parent bundle. Its last box keeps "in the groups above" and says that move 57's build files the rebuild as an issue of its own.
- **#743**: under "Problem" and the first box, the minimal network is read for its log rows alone. The third box gains the driver's rule that cloud machines need a fresh load, which has to make an exception here. The fifth says the group is built new in scratch schemas, both networks included. A line on order: after move 17 and #745.

## Frozen set

#203
#224
#270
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
#577
#678
#687
#735
#740
#741
#743
#744
#745
#746

frozen: 2027-01-02T13:56:00Z b9bcb58b65776bc05d8ef1a40c1619ada6bb855f
since: 2027-01-02T14:04:13Z b9bcb58b65776bc05d8ef1a40c1619ada6bb855f
state: MOVE-STATE: move 15 (#500) unclaimed
state: MOVE-STATE: move 17 (#502) claimed on 502-backlog-move-17-province-wide-builds-at
state: MOVE-STATE: move 25 (#537) unclaimed
state: MOVE-STATE: move 57 (#90001) new, no umbrella yet
state: MOVE-STATE: move 58 (#90002) new, no umbrella yet
state: GO-TAKEN: #745 claimed on 745-try-a-watershed-group-once-more-when-a-s
