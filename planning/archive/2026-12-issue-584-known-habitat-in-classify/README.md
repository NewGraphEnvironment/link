## Outcome

Backlog move 34 (#584) landed batch 44: #573 and #132. link pins fresh v0.60.1. `pipeline: habitat_range_mode` (`contain`, `contain_round`, `overlap`) reaches fresh's overlay, link's habitat gate (its own copy of fresh's range predicate, held equal by a test) and the connectivity join. `pipeline: known_spawning_connect` hands the bundle's known spawning to `fresh::frs_habitat_connect()`, which `lnk_pipeline_connect()` now calls in every bundle in place of the internal `.frs_run_connectivity`. The `bcfishpass` bundle sets `contain_round` and the trigger, as bcfishpass reads known habitat; `default` sets neither (owner, plan gate). The build session stopped mid-move on an API error; a second session took it over, pushed its commits as they stood, ran the remaining builds and finished the move. Two `default` builds run at once sat for hours in fresh's near-river walk, so the rest ran one at a time. The five-round code-check found no code defect. Every finding was a sentence written from what a driver printed or a plan said rather than from the file it cites. It ended on an enumeration of the 92 factual claims the branch's prose makes.

## Measurement

- With neither key set, fresh v0.60.1 moves nothing: MORR and BABL at main on 0.58.0 and at the branch on 0.60.1 identical row for row under both bundles. No build at 0.60.1 holds a duplicate on fresh 0.60.0's keys.
- `bcfishpass` bundle, rearing km only: BABL CH +15.48, CO +2.58, ST +18.03; MORR ST +5.87; ELKR WCT +1.44; BULK CO +0.15; ADMS nothing. Every change is the trigger; `contain_round` adds nothing in these groups.
- MORR steelhead rearing against bcfishpass (`v0.7.15-59-g7bafb952`): −6.6 km before, −0.8 km after. The April figure of about 50 km had already closed.
- `default` arms, spawning only: BABL sockeye known spawning credited 96.64 km (exact containment) → 97.73 (`contain_round`) → 97.76 (`overlap`) of 97.76 km on BABL's segments. The trigger changes nothing under `default`, whose overlay writes known spawning before connect.

## Evidence

`data-raw/logs/known_habitat_573/` (its README indexes it).

## Owed

- The pre-run gate before the next provincial run (`R/`, `inst/extdata/`, `DESCRIPTION` and the fresh pin changed); move 17 waits on this move.
- fresh at the new tag into each host's shared library, and a re-prep (`load_all()` refuses anything below the floor).
- Tell fresh's maintainers, on the issue that tracks fresh's contract test of link's internals, that link no longer calls `.frs_run_connectivity`, and that a link test now reads `.frs_range_pred()` (fresh runs link's tests in its own CI).
- An issue for `data-raw/pretest_inputs.csv` mapping fresh's `inst/extdata/crossings.csv` to `none` while `.lnk_pipeline_load_crossings()` reads it.
- With open decision option (a): the follow-up issue for `default`'s range rule and trigger, carrying 1e's numbers.
- Drop the `zz584_*` schemas, the `working_*` schemas the builds kept, the scratch libraries and worktrees, on the host that ran them.

The follow-up issue for `default`'s range rule is drafted in this archive's `findings.md` ("Follow-up issue draft"), to be filed on the owner's word.

Closed by: the pull request for branch 584-backlog-move-34-known-habitat-in-classif
