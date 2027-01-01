# The driver's token check, a test on a busy machine, two research files and six small steps (#736, backlog move 56)

## Outcome

The pre-flight of a cloud run now tests the token OpenTofu will use, whichever variable file holds it, and refuses by file name where it cannot tell (#731). The parity test waits for what it is about and not for the clock (#732). `research/observation_breaks.md` and `research/known_suspected_km.md` are read against the code again (#723). #725's six steps are done: the vocabulary's release hook, the refusal of an overlay on the four files read by path, the scoring script's default floor, two passages of `RUNBOOK.md`, and, by the owner's decision, the records behind each lifted barrier as a third per-group table of the habitat export. One join of #203's kind is fixed in `data-raw/build_species_views.R`; #203 stays open.

What was learned:

- **A busy machine was probably not what broke the parity test.** A test run started with `&` from a script passes its ignored INT and QUIT signals to everything it starts, and a shell cannot trap a signal that was ignored when it began. With those two ignored, `main`'s file fails in exactly four tests every time; at a load of 46 to 113 on ten cores it passes.
- **An absence has more than one cause.** Most of the review's findings were one shape: no rows, no column, no later measurement or no match, each taken for the first cause that came to mind.
- **The line references in the dictionaries move with the code.** Only the full suite found the four that this branch moved.

The last two boxes of Phase 5 are about the pull request's own text, which comes after this commit, so they stay open in `task_plan.md`.

## Measurement

- **Parity test:** 14 tests and 437 expectations, in 289 to 292 s each for three runs at once under load; 318 s in the full suite. With a job's start 11 s late, `main`'s file fails 4 expectations and this one none; with a signal 3 s late, 40 and none.
- **Token check against OpenTofu 1.11.7,** offline, made-up values: 3,770 generated pairs of files. It gives the token OpenTofu uses in 1,040 and one from files OpenTofu refuses in 873, and never another; "assigns it more than once" is true all 192 times.
- **The views:** 13 rows for 7 segments before, 7 after.
- **Full suite** with a database: 1,997 tests and 11,393 expectations in 117 of 118 files; four failures, fixed; the last file passes on its own.
- **Review:** five rounds, six reviewers, 22 findings, all confirmed and fixed. Three rounds found defects inside the round before's fixes; it ended by enumeration (`review-verdict.md`).

## Evidence

`data-raw/logs/build_species_views_725/`; `findings.md` here for the rest.

## Owed

- The place the cloud token is kept may change only once move 17's (#502) last cloud run has launched, or its branch carries this fix: until then that branch's driver reads `terraform.tfvars` alone. `terraform.tfvars` itself has to stay, since the script that makes the cloud machines stops without it

Closed by: the pull request for branch 736-backlog-move-56-the-driver-s-token-check
