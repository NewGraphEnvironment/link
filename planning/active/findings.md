# Findings — default_tuned leaves the Bulkley and Morice main stems out of chinook, coho and steelhead rearing: flow ceilings no fish record set (#690)

## Issue context

**If we do it:** the tuned habitat stops leaving large rivers out of chinook, coho and steelhead rearing on the strength of an upper flow limit that no fish record was used to set, or we keep the limit and say why. **If we never do:** `default_tuned` and `default_tuned_parent` draw no rearing for these species on the Bulkley River main stem, and none for coho and steelhead on the lower Morice River, and the review map shows that to readers as a result of the tuning.

## Problem

`default_tuned` sizes every watershed group by mean annual discharge (MAD), so `rear_mad_max` acts there. `default` sizes the Bulkley (BULK) and Morice (MORR) by channel width, so the same limits are in its table and do nothing. The limits come from `default`'s table: `data-raw/thresholds_knowledge_fill.R` fills the tuned floors, gradients and near-river pairs, and the published rules carry no ceiling, since the tuning scored none.

Measured 2026-12-27 on #593's two builds (`zz593_default`, `zz593_default_tuned`; BULK and MORR), segments of stream order 6 and up with rearing in `default` and none in `default_tuned`:

| species | `rear_mad_max` (m³/s) | main stem dropped | MAD there (m³/s) |
|---|---:|---|---|
| chinook | 100 | Bulkley River, 165 km | 112 to 188 |
| coho | 40 | Bulkley River, 165 km; Morice River, 92 km | 67 to 188 |
| steelhead | 60 | Bulkley River, 165 km; Morice River, 92 km | 67 to 188 |

Every one of those segments with a discharge value is above its species' limit; 1.6 km of the Morice has no value of its own. The largest gradient among them is 5.8 %. Lengths are along the stream network, side channels under the same river name included.

The evidence on file does not support a hard cut for chinook: juveniles were caught on 27.5 % of the 149 unregulated visits at 100 m³/s or more (knowledge's `research/chinook_stream_size.md`, "What it means for link's CH bounds"). Those visits are electrofishing at river margins, so they show use of margins, not of the whole channel. Coho and steelhead have not been looked at here.

`default_tuned_parent`, the build the review map reads, carries the same limits (NewGraphEnvironment/knowledge#301, "What link draws of the tuned rules"). It was not measured for this issue.

## Options

1. **Clear `rear_mad_max` in `default_tuned` for the three species**, so it draws the published rule, then rebuild, export and regrade the four review groups. The rearing then drawn on a large river is the whole channel line, though the records are from its margins.
2. **Keep the limits**, and label those reaches on the review map as left out by a limit, not by the tuning.
3. **Score a ceiling at the next retune** (NewGraphEnvironment/knowledge#491) and take what it finds; until then 1 or 2.

`rear_mad_max` for westslope cutthroat (40) and the spawning ceilings are outside this issue.

## Decisions

2026-12-28: **option 1.** Clear `rear_mad_max` for chinook, coho and steelhead in the tuned configs, then rebuild, export and regrade the four review groups, and make the review set and its tiles again from them. The first review map shows that build.

- `default_tuned_parent`, the build the review map reads, takes the same change; measure it before and after.
- The map says that rearing drawn on a large river is the whole channel line, while the chinook records there are from river margins, and that coho and steelhead have not been looked at there.
- The rebuilt review set is published after #694 merges, since #694 is built and checked against the set published now, and its command then makes the new tiles.

Relates to #593
Relates to NewGraphEnvironment/knowledge#301



## What the limits leave out (estimate, 2026-12-28)

Read from `fresh_default_tuned_parent` (run `20261226_011920-2e8703f0`) and wet's annual pick: accessible segments of stream order 5 and up, above the species' limit, inside its gradient maximum, not rearing. No main-stem fill applied, so a segment with no value of its own is missed. Before connectivity.

| species (limit, m³/s) | group | river | km | m³/s |
|---|---|---|---:|---|
| chinook (100) | BULK | Bulkley | 164.8 | 112–188 |
| | SETN | Fraser | 65.4 | 1,530–1,697 |
| | SETN | Bridge | 25.1 | 100–103 |
| coho (40) | BULK | Bulkley | 164.8 | 112–188 |
| | MORR | Morice | 90.1 | 67–98 |
| | SETN | Fraser | 65.4 | 1,530–1,697 |
| | SETN | Bridge | 42.5 | 42–103 |
| steelhead (60) | BULK | Bulkley | 164.8 | 112–188 |
| | MORR | Morice | 90.1 | 67–98 |
| | SETN | Fraser | 65.4 | 1,530–1,697 |
| | SETN | Bridge | 40.1 | 85–103 |

- **The issue measured the Bulkley and Morice only.** In Seton the change also draws the Fraser main stem and the Bridge River. wet's flow is natural flow, and the Bridge is dammed, so its real flow is lower.
- PINE models BT, RB and GR, none of the three.
- Lake lines above the limits rear already (52 km of coho in SETN), through the lake rule, which reads no size.
- Rearing now, km in the same build (accessible rows): CH 1,233 / 1,328 / 904, CO 1,857 / 1,559 / 954, ST 1,351 / 1,247 / 1,048 in BULK / MORR / SETN.

## Which bundles read the limits

`default_tuned`'s own table holds CH 100, CO 40, ST 60, WCT 40. `default_tuned_parent` and `default_tuned_xing` inherit that file. `default`, `default_mad`, `default_minimal`, `default_minimal_mad`, `default_parent`, `default_extrabreaks`, `default_rearbreaks` and `bcfishpass` read tables this work does not touch.

## Why three runs of four groups are enough, and none fewer

- `.lnk_gradient_parent_judge()` needs the newest `fresh_default_minimal_mad` build, and that schema was dropped on 2026-12-26, so the minimal network is built again.
- `streams_parent_pair_why()` refuses a pair whose link commits differ on the modelling path, and `default_tuned`'s thresholds and `config.yaml` are on it. So `default_tuned` is built again at the same commit as the minimal one.
- `fresh_default_tuned` holds all 49 groups (run `20261225_200427-72714fce`) and `fresh_default_tuned_parent` the barrier rows of 31, so both exact-list runs find their downstream groups' rows. No `rear_mad_max` reaches a barrier or an access code.
- After the `default_tuned` run its schema holds two config hashes: four groups at the new one, 45 at the old. Nothing published reads that schema. The driver will name outside groups that read the four and not recompute them, which does not fail the run.
- Minutes per group in the last builds: BULK 8, MORR 5, PINE 6, SETN 12, plus the recompute.

## State of the inputs (2026-12-28)

- `data-raw/host_vintage.R 7` passes: oldest load 2.8 days (PSCIS), the two versioned sources unchanged. The 7-day window ends about 2027-01-01.
- wet's table: built 2026-10-24, wet `b4bbc50`. A reload is planned elsewhere; it must not land before this build and its grades.
- `fresh_default_tuned` is 7.1 GB, `fresh_default_tuned_parent` 2.1 GB.

## The regrade

- The knowledge repository's `scripts/0326-review-grade.R` refuses a build that is not one run at one clean commit for exactly the four groups, and another flow load than the published grades'. It works out what link draws from the thresholds the build logged, so the three keys turn to `published` by themselves. Its last run took 1.7 min.
- That code has not changed since the last run (`1e015b3e`), and the checkout that run was made in still holds the curves and grade tables.
- A planning branch there proposes counting catches on large rivers (first count, unregulated visits above each limit: coho on 97 of 226, chinook on 63 of 174, steelhead on none of 179, mostly the Lower Iskut and Kitlope). Not built when this was written; Phase 5 reads whether it has been.

## #694

Its plan puts the limits the map shows in `inst/extdata/review_tiles_v1.yaml`, copied into `keys.json`, and its PUBLISH refuses tiles whose review set is not the published one. So publishing a new review set before #694 has published would stop it.

## #697, filed after this plan was drafted

It proposes 0.15 for `default`'s bull trout rearing gradient. `default_tuned` keeps the published rule's 0.1049 there, so these builds do not change. If it merges first: the expected-differences list in `test-lnk_config.R` gains a bull trout row, `default_tuned`'s table is filled again from the new base, and a newer export of `default` would move `habitat_default` for bull trout, which Phase 5 would then have to expect.

## For the evidence README (2026-12-28)

- `proof.R` takes about 60 to 75 s a bundle (62 s alone; it was 111 s with four at once before each side of a comparison was read once); `run.sh before` 40 s; `review_set_proof.R` 16 s.
- The plan says a lost segment is printed with its cluster. `proof.R` writes each lost segment to `losses.csv` with its nearest gained segment and the distance to it instead.
- An `ANALYZE` with no table named walks the whole database, over 6 minutes here: a scratch script names its tables.
- The grading script and its check are unchanged between the knowledge checkout used last time and its main, and both read a schema of views.
