## Outcome
The habitat review set and its map tiles gained a fifth watershed group, the Elk River (ELKR), so westslope cutthroat's tuned rearing rule can be seen beside `default`. The rule rests on six groups, too few to trust, so it lives in a bundle of its own, `default_tuned_review`, which only the review map reads. The Elk River was built under `default_tuned`, `default_minimal_mad` and `default_tuned_parent`, then all five groups under the new bundle; the export, the knowledge repository's grades, the review set and the tiles were published in that order. What was learned is in `RUNBOOK.md` §6b and §6d and `research/minimal_network.md`: how to add a group from nothing, that the lake and wetland rules and known habitat rear a line whatever the tuned limits say, and that a chain of runs can be refused halfway when an input is published again at its source.

## Measurement
- In ELKR the rule draws 2,514.9 km of cutthroat rearing and `default` 2,049.3; both draw 1,935.6, the rule alone 579.3, `default` alone 113.7. Over `default_tuned_parent` it adds 630.2 km and takes none away, and nothing else moves but the mapping code that follows it.
- The review set is 1,941,640 rows on 237,591 segments, and the tiles 78.1 MB. The four earlier groups' 1,711,228 rows are unchanged.
- The proof's gain check was wrong twice before it was right. It named the lake rule alone, and six correct gains in small wetlands failed it. Rebuilt to ask which rules take no limits, it passed three gains on a line type no rule reads without having tested that. It now tests every rearing rule as fresh compiles it, and the known-habitat table.

## Evidence
`data-raw/logs/elk_review_700/` (its README first) and the driver's logs, `data-raw/logs/study_area_run/20261229_051003_*`, `_062341_*`, `_063930_*`, `_065028_*`. Seven rounds of `/code-check` are beside this file, with their verdict.

## Owed
- Tell the knowledge repository's review-map umbrella the new config, run, groups and WCT's row, and that steps 1 to 4 are done
- Tell the review map's own repository: `keys.json` names another tuned config, WCT has columns now, and three limits are new
- The pre-run gate before the next provincial run (`inst/extdata/` changed)
- Drop `zz700_kept`, the build worktree and the export copy, on the owner's word

Closed by: the pull request for branch 700-add-the-elk-river-to-the-habitat-review
