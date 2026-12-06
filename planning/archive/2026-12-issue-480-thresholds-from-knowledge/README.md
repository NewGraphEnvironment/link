## Outcome

Backlog move 12 (#480) landed batches 17, 18 and 19. `default_tuned` now reads knowledge's published
thresholds table at `v0.7.0` (md5-pinned; `data-raw/thresholds_knowledge_fill.R`), puts every group on
`mad` over wet's discharge with the fill, and carries its own dimensions; link's own per-threshold ladders
retire (the harness refuses a ladder row). Each run logs how much of a group's flow is missing
(`discharge_lines`, `discharge_lines_no_flow`), and the new `default_mad` bundle is `default` with every
group on `mad`. The PARS vignette builds each config's map from its own segments and shows bull trout
under `default` and `default_tuned`. Two things came out of the builds: `data-raw/barriers_seed.R`, which
loads a closure run's line-rule groups from another bundle's build so they are modelled once (the owner
asked that it be findable: RUNBOOK §8c and a pointer in the decisions block), and a fix to
`.lnk_discharge_join()`, whose fill as one `UPDATE` was planned per row and stalled 9 of 19 groups.
What was learned: the switch to `mad` moves BT, GR and RB by little and the salmon by a lot, because
`default`'s salmon MAD minima were never converted from width; and link's use rate disagrees with three
of knowledge's picks (BT spawning's near-river pair, ST's rearing floor, GR's rearing gradient), which go to
knowledge, not into link. Write-ups: `research/habitat_thresholds.md`,
`research/habitat_discharge_models.md` (last section), RUNBOOK §7 and §8c.

## Measurement

- Variants build on one segmentation (36 groups, m4): `default_tuned` against `default` and `default_mad`.
  BT rearing PARS 2,663 → 1,530 km, spawning 1,683 → 2,031; on #331's held-out BT groups the dropped rearing
  is used at 0.34 of the size-matched rate. Stages the table leaves to `default` hold the same km in
  `default_mad` and `default_tuned`.
- Five-group builds (19 groups each): `mad` against `default` CH spawning −22.1 %, PK −42.6 %, CM +8.4 %,
  BT and RB within 2.1 %. Accessible km identical in all three bundles.
- Seeding the 50 line-rule groups took 7.2 and 3.9 min against about 174 group-minutes of modelling per
  bundle; the discharge join went from past the 30 min bound to 6.4 s (LNIC), the same values.
- Wrong turns kept: the first seed run hit a remote host through `~/.Renviron` and a vector-indexing error;
  build 2 lost 9 groups to the join plan, found from the stall samples (alone, CPU-bound, no waits).

## Evidence

`data-raw/logs/default_tuned_480/*`, `data-raw/logs/default_mad_389/*`; the code-check rounds
`review-round*.md`, `review-enumeration.md`, `review-verdict.md` in this directory.

## Owed

- File the knowledge issue drafted in `findings.md` on the owner's word, then mark #343 and #322 done by
- The pre-run gate before the next provincial run (`R/`, `inst/extdata/` changed)
- The province-wide `default_mad` run beside the other bundles (#389's last item), on the operator's word
- Drop the scratch schemas and worktrees Phases 2 and 3 leave, named in `progress.md`
- (also) File the seed issue drafted in `findings.md` on the owner's word; this repo's CLAUDE.md status block is written at the merge.

Closed by: the pull request for branch 480-backlog-move-12-thresholds-from-knowledg
