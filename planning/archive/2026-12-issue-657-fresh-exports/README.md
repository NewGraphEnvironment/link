## Outcome

link now calls fresh through its exported functions alone. The three internals it took with `getFromNamespace()` are replaced by `frs_habitat_models()`, `frs_near_river_specs()` and `frs_sql_num()`, and the pin is fresh v0.62.0. The preflight's list of fresh internals is empty, and its guards stay. One thing the plan found that the issue did not: the preflight's walk of link's namespace read a `fresh::` function only where it was called by name, so `frs_sql_num`, which is passed to `vapply()`, could have been dropped from the required exports with the tests green. The walk now reads every `fresh::` reference. Three rounds of branch review found nothing.

## Measurement

- The three call sites return identical values before and after for all ten bundles (every group of each bundle's method table, each size model, and the persist SQL for each species set).
- Preflight: passes on fresh 0.62.0 with no internals listed; on 0.61.3 it fails and names the three missing exports and the arguments of two.
- Each new or changed guard was seen to fail with its defect restored (six of six).
- Suite at the new pin: 8301 passed, 0 failed, 11 skipped (six want a git-installed fresh, which a scratch library is not; CI has one).
- The pre-run gate's map covers every changed file in link and fresh, and its reach at v0.62.0 holds the three changed fresh files.

## Owed

- fresh at tag v0.62.0, as the pin, in each host's shared R library, and each host re-prepped
- The pre-run gate run again before the next provincial run, since the pin voids its record
- Once released, tell fresh that link has moved, so it can drop its contract test; its internals stay until every host runs a link that uses the exports

Closed by: the pull request for branch 657-backlog-move-49-fresh-s-exports-in-place
