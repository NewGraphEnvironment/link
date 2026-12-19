## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` read for the first four mechanisms in full ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output") and the opening of "A guard's scope, escape hatches, and remedies"; table rows and evidence blocks skipped; the rest of the file not read (no tool, shape or pattern in this diff, which is planning prose and Markdown tables).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read; the diff holds no R, shell or spatial code (0 headings read in each, all others not read).

index, diff and changed files read from file

## Clean

No issues found.

What was checked against `origin/main`, the logs and GitHub:

- Parser: `list`, `lanes`, `next` and `unplaced` read the file with no WARN, REFUSE or UNKNOWN; `tick` of #644 and #645 on a scratch copy ticked batches 60 and 61 and their section checkboxes; `free` then still holds move 17 (waiting). Lanes print `CLASH 17 45: CLAUDE.md · ordered 17 waits on 45` and `CLASH 44 45: data-raw/pretest_inputs.csv, RUNBOOK.md · UNORDERED`, as `progress.md` records.
- Placement: of the 33 open issues, `unplaced` names only #640 (the pass's own) and #641 (left for the next pass, as stated). #644 and #645 are the move 45 and 46 umbrellas by title; #626 and #637 closed 2026-12-18T18:38Z with PR #642 (v0.112.3).
- Verified block: CI run 50331514001 at 3c1f97f5 reports `SKIP 618`; the reasons tally to 223 database (219 + 3 + 1), 7 CI, 7 tippecanoe, 1 locale, 380 source tree. `.frs_connected_waterbody()` is byte-identical at fresh v0.58.0, v0.60.1 and v0.61.2 (latest release); link pins v0.60.1. BABL under `default` at fresh 0.60.1: 5.7, 5.8, 5.9 min; 6.9 at 0.58.0; under `bcfishpass` 70.2 to 73.2 min (`known_habitat_573`). SHUL's `frs_qual_spawn_sk` statement started 16:29:23 and was still sampled at 17:10:31 (41.1 min) of a 43.7 min build; 45.6 after. KOTL 4.8 and 24.7 min (`kokanee_return_516/build.log`). `default`'s `dimensions.csv` leaves `spawn_connected_lake_adjacent` blank for KO and `no` for SK; `rules.yaml` writes `lake_adjacent: false` for SK only; fresh reads an absent key as TRUE. #636's body names 13 groups, KOTL and BABL among them, under a 60 min bound. The cross-repo search claims (fresh connectivity move, flows' two issues) match.
- Touches: every path in batches 60 and 61 exists at the repo root; batch 60's text names no file outside its Touches line; batch 61 names only the workflow, with any further file left to the plan as stated.
- Public-repo text: no host, port, address, local env file or private repository in the added lines; the repositories named (fresh, knowledge, flows, link) are public.

Not verified: the kokanee and sockeye rearing-segment counts in `zz608_main` (a scratch schema not reachable from here).
