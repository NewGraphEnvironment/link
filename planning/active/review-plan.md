# Plan review of #647's sweep, 2026-12-19

Blockers raised: 1
Owner forks: 0

One Plan review (read-only), run before the baseline; each finding probed against `origin/main` (2ad13844) before folding.

1. **Blocker, folded.** `inst/extdata/configs/default_tuned/README.md:31` states the same wrong claim ("knowledge tuned on the minimal network's segments and fwapg's discharge"). Probed: confirmed. Added to batch 62's Touches, its why-here and Done when, and the umbrella. The README is not hashed.
2. **Scope, decided.** `default_minimal_mad/README.md:14`, `research/minimal_network.md:96` and `RUNBOOK.md:2408-2410` describe the scored link build, which did read fwapg's discharge. Probed: each says "tuned on a `default_minimal` build" that reads fwapg, true of the build. Left as they are, named in the batch; keeps move 47 clear of moves 44 and 45 on `RUNBOOK.md`.
3. **Gap, folded.** The re-dated `**Verified:**` line adds words to a file at 2,999 of 3,000: the batch now says the rewording cuts as many as it adds, naming the first cut.
4. **Ordering, folded.** Move 44's parked plan (its branch, `task_plan.md` line 78) adds a bundle with `extends: default_tuned`, and the export writes a bundle copy only while the hash matches the build's. Probed: the line exists. Move 44's `waits on` becomes 47; the batch's "no bundle extends" is qualified.
5. **Assumption, folded.** The analogy to #572's edit (a hashed CSV row, not prose) dropped.
6. **Assumption, folded.** The tune is not on the bundle's exact flows (own parent fallback, not link's edge 1250 fill; 0 m³/s read as a value; wet's load as it stood then): the rewording keeps those differences.
7. **Gap, folded.** The umbrella repeated the "one config file and one research sentence" claim and lacked Done when: both fixed.
8. Premise, closures, the draft's shape and privacy: confirmed, no change.

## Files the plan names

planning/backlog.md
inst/extdata/configs/default_tuned/config.yaml
inst/extdata/configs/default_tuned/README.md
research/habitat_thresholds.md
