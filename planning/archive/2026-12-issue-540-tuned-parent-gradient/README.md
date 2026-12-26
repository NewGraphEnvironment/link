## Outcome

`default_tuned_parent` draws knowledge's tuned thresholds (`default_tuned`) on link's full network while reading each segment's gradient from its minimal-network parent, the gradient they were tuned on. It is a new child bundle, so no existing bundle and no vocabulary row changed. It was built for MORR, BULK, PINE and SETN, proved against `default_tuned`, and published as a second config beside `default` in the private habitat export. Segments and access are identical to `default_tuned`'s, and every habitat difference sits on a segment whose gradient changed or in a cluster holding one. The parents had to come from `default_minimal_mad`, not `default_minimal`, because both networks must share the discharge token.

The durable findings are in `research/minimal_network.md`; the mechanics are in `RUNBOOK.md` §6b and §8c.

## Measurement

- Over the four groups together, rearing rises by up to 2.7 % (coho), and by more in one group (sockeye in BULK, 40 to 47 km). The parent's gradient differs on 11,646 of 64,510 km. This turned the assumption that only gradient-decided habitat would move into a measured result (585 of 3,744 differing rows come through connectivity, none unexplained).
- The near-river distances stay each segment's own. Read on the parent's, the four pairs would let in up to 175 km more steelhead rearing and 106 km more chinook rearing. An earlier measurement on one pair gave 0 km, so that result does not carry over. Reported, not changed.
- Wrong turns, kept: the seed step's export query stalled for 31 minutes. The first fix, turning nested loops off, was called safe from a plan check and then hit its 10 minute bound on another group. The cause was planner statistics taken before the last group was written, and even fresh ones left 31 of 193 queries on the slow plan. `ANALYZE` with a dearer index lookup brought the query to about 2 s in all 27 groups.
- The export check first refused a good export, on three mistakes of its own. It was corrected before the publish, then widened after it to 21 of 28 segment columns and every barrier-part column, and it still fails on four altered manifests.
- Five review rounds. The last checked 124 statements against their sources and corrected four.

## Evidence

- `data-raw/logs/tuned_parent_540/` (its README is the index)
- `data-raw/logs/study_area_run/20261225_192738_*`, `20261225_200427_*`, `20261226_011920_*`

## Owed

- [ ] Tell the knowledge repository's regrade issue the config, schema, run id and published address
- [ ] Drop the build worktree, scratch library and export root, on the owner's word

With the second: the scratch schema `zz540_minimal` and the three persist schemas, once knowledge has graded.

Closed by: the pull request for branch 540-draw-knowledge-s-tuned-thresholds-on-the
