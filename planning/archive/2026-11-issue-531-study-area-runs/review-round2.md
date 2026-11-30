# Code-check round 2 (#531, HEAD 12345fe2)

## Checklist read

- code-check.md: every H3 under `## Mechanisms` (prose, tables skipped): "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice". Rules that stand alone and Security/Spreadsheets sections not read in full (about 20 headings).
- code-check-r.md: "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one", "A `function(...)` mock hides arguments the real callee no longer accepts", "`paste()` with a zero-length argument returns length ONE, not zero", "`on.exit()` at a script's top level never fires". About 170 headings not read in full.
- code-check-shell.md: "`a && b || c` runs `c` when any step before the `||` fails", "A second `trap … EXIT` replaces the first". About 110 headings not read in full.
- code-check-spatial.md: none read in full (the diff touches no spatial code path beyond SQL the branch did not change); about 120 headings not read.

## Findings

- **[severity: bug]** R/lnk_wsg_downstream_check.R:761 (`.lnk_wsg_run_unread()`, `unheld = collapse(setdiff(g$wsgs_unheld, wsgs))`) — the per-group path drops a run group that has no FWA streams in this database, which the post-condition still refuses on.
  - The check (lines 610-614) folds `fwa_absent` into `wsgs_unheld`. `fwa_absent` is every modelled group other than `aoi` and the path's `unloaded` groups that has no FWA streams in the database. The run cannot supply FWA streams. Running a group, here or on another host and consolidating it, gives the dispatcher's schema barrier rows for it, but the dispatcher's `fwa_stream_networks_sp` still lacks it. So after the run lands, each recompute post-condition (error mode, same dispatcher database) still names that group in `wsgs_unheld` and refuses.
  - `setdiff(..., wsgs)` treats every member of `wsgs_unheld` as "a line-rule group the run will hold", so a run group missing from FWA disappears from every row. The check passes, and every recompute then fails after the spend. That is #527's failure shape, reached through the FWA branch rather than the barriers branch.
  - The other two paths keep such a group. The shortcut (line 751) checks every outlet group for streams, run groups included. The pre-fix version returned `fwa_absent` unfiltered, whatever the run held.
  - A dependency taken from the line rule always has FWA streams, since the rule reads FWA. So every member of `intersect(g$wsgs_unheld, wsgs)` with no streams came from `fwa_absent`. It can be kept with one probe, `.lnk_wsg_fwa_unloaded(conn, intersect(g$wsgs_unheld, wsgs))`.
  - The tests' `fake_check` has no case where a run group comes back in `unheld` for having no FWA, so they cannot reach this case.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A proxy is not the property"

Everything else asked about holds:
- Warn mode computes every field error mode does: the two modes share one path up to the final branch.
- The check only reads. The shortcut's reasoning holds for `wsgs_unheld` deps, closure dams and path `unloaded`. Its outlet-wide FWA probe is a superset of what the post-condition reads, and every one of the 246 outlet groups is present in a full FWA load.
- The connection, schema, `cfg`, `loaded` and `outlets` match those `wsg_recompute_one.R` uses.
- An error inside the check exits non-3, and `lines_check` then refuses as FATAL.

index, diff and changed files read from file
