# Findings — Say what fish records show for westslope cutthroat and bull trout on the review map's large rivers, and decide cutthroat's 40 m³/s (#717)

## Issue context

The issue's body as read 2026-12-30; references to the knowledge repository's issues are put in words here.

**If we do it:** the review map says what fish records show for westslope cutthroat and bull trout on the large rivers it draws, and `link` decides whether cutthroat's upper flow limit stays. **If we never do:** the map goes on saying that cutthroat on the Elk River "was not checked" and nothing of bull trout, and `default` and `default_tuned` keep a limit the records contradict on one river.

## What the records show

From the knowledge repository's issue on the two species, written up in [`research/large_rivers.md`](https://github.com/NewGraphEnvironment/knowledge/blob/main/research/large_rivers.md) once its pull request merges.

- **Westslope cutthroat.** Caught on 9 of the 28 electrofishing visits counted on the Elk River where it carries 45 to 55 m³/s: 5 of 21 in the pond above Elko Dam, and 4 of 7 at three places on the open river. 19 of the 20 fish measured were 109 mm or shorter. None were caught on the other 71 visits to unregulated rivers above 40 m³/s; 62 of those are in groups where no counted visit below a natural barrier caught cutthroat, or hardly any did, and 9 on the Kootenay could have shown them.
- **Bull trout.** Fish in their first year were caught on two visits to the Elk where it carries 45 and 32 m³/s, and a few of 70 to 132 mm on the Pine. Reports put most of the young in smaller streams. There is one visit each to the Morice and the Fraser in the Seton group, and none to the lower Bulkley.

## Problem

1. `inst/extdata/review_tiles_v1.yaml` ends its limit on large rivers with "Westslope cutthroat on the Elk River was not checked.", and `inst/extdata/review_segment_v1.yaml` says cutthroat was not part of that count. Neither names bull trout.
2. `rear_mad_max` for `WCT` is 40 in `default` and `default_tuned`, and open in `default_tuned_review` (link 0.121.0). It came from bcfishpass's example parameter file; knowledge's evidence table has no source for it.

## Proposed solution

- [ ] Replace both statements about cutthroat with: "Young westslope cutthroat are caught along the margins of the Elk River where it carries 45 to 55 m³/s, at four places, one of them the pond above Elko Dam; the records hardly test other rivers that size. Bull trout in their first year have been caught on the Elk River, but reports put most of their young in smaller streams." The map shows it at the next tiles
- [ ] Decide whether cutthroat's 40 m³/s stays in `default` and `default_tuned`. The records contradict it on the Elk River and hardly test it elsewhere: one river is under the bar #690's three limits were read against (10 visits, 5 rivers and 3 groups with a catch)

Relates to #690


## Exploration, 2026-12-30

- **The write-up has merged** (the knowledge repository's `research/large_rivers.md`, 2026-12-30). Its recommendation leaves the limit to link. The issue's sentences match its tables: four places at 45 to 55 m³/s, 19 of 20 fish at 109 mm or shorter, bull trout of the first year on two Elk visits.
- **`default` never reads the 40.** Its method table puts all 188 groups on channel width. `default_mad` and `default_minimal_mad` read it through `default`'s table; `default_tuned`, `default_tuned_parent` and `default_tuned_xing` read it through `default_tuned`'s.
- **What the limit leaves out: about 1,000 km** (read-only queries; flow load built 2026-10-24, lines with a flow of their own above 40 m³/s). In the 14 groups `fresh_default_tuned` holds, 1,844.8 km are accessible to cutthroat, 948.6 of them already rear (nearly all lake and reservoir lines, whose rule takes no flow limit) and 896.2 do not: KHOR 128, SMAR 111, KOTR 95, LARL 80, KETL 78, ELKR 74, DUNC 72, KOTL 71, SLOC 57, UARL 53, COLR 43, CLRH 16, REVL 13, BULL 5; by river Kootenay 282, Columbia 225, Kettle 78, Elk 74, Slocan 57, Lardeau 38, Duncan 33, Illecillewaet 33. SHUL and USHU are in `fresh_default` only (31 and 114 km outside lakes, an upper bound). Slope and connectivity still apply to what an open limit would draw. `default` rears 2,092.5 of its 2,096.6 accessible km above 40.
- **A wrong turn:** the first count gave 2,097 km, every accessible line in `default`; about half are lake lines the tuned builds draw already. The Plan review caught it.
- **On the Elk River itself** `default_tuned_parent` rears 138.3 km and `default_tuned_review` 212.6 (74.3 more, as `data-raw/logs/elk_review_700/README.md` says).
- **Regulated rivers** above 40 m³/s hold 693 cutthroat visits, none with a catch (the write-up's Limits section). They are left out of its answer because the modelled flow is not the one the fish meet.
- **The precedent goes both ways.** #690 opened steelhead's limit with no catch above it, because no fish record set the limit; chinook and coho met the bar of 10 visits, 5 rivers and 3 groups. Cutthroat has 9 visits on 1 river in 1 group. #690 left cutthroat outside itself, and #700 opened it only in the review bundle.
- **Opening it is one cell.** Tried in a throwaway worktree: with `WCT:rear_mad_max` in `open_cells` the script changes one line of `default_tuned`'s file and none of `default_tuned_review`'s.
- **The tiles need no new review set.** `lnk_review_tiles_build()` reads the published set's receipt and columns, not the segment contract's bytes, so a comment changed there does not stop a tiles rebuild. The published `keys.json` holds seven limits, the fourth with the old sentence (read 2026-12-30).
- **Published configs** in the habitat export: `default`, `default_tuned_parent`, `default_tuned_review`.
- **Other moves in flight:** #712 (bull trout's rearing gradient in `default`) and #713 (`CLAUDE.md` cut to working rules). No open pull request.
