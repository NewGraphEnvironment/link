## Outcome

`default`'s `overrides/observations_link.csv` now holds its first reviewed row, `lnk_000001`: the owner's night snorkel sighting of a westslope cutthroat in Little Glacier Creek (DUNC), February 2009 (an estimate, entered as 2009-02-01), at 780 m on line 356561251 in the lower reach. The owner chose `WCT` and the lower reach at the plan gate (2026-12-04), so the row counts for WCT, not CT, and DUNC's CT presence cell still rests on the copy and the literature (the tracker story says so). The checksum was rewritten by hand in `config.yaml`, not through `regen_provenance.R`. A pinning test, the tracker story, `research/species_presence.md`, RUNBOOK §7, NEWS and a CLAUDE.md status block carry it. The code-check loop ran five rounds and found one mechanism every time: figures, directions and caveats in prose with no committed producer; it ended on an enumeration. The last one-line edit (the barrier source in CLAUDE.md) followed the final reviewer and was not itself reviewed.

## Measurement

DUNC under `default`, main against this branch (`data-raw/logs/observations_link_572/`): the row cuts one segment at 780 m and changes `access_wct` on the two segments below it (0.780 km); no lift, barrier or other table digest moves on the matched segments, and a second main build equals the first in 19 of 19 digests. The presence check reads it: DUNC's WCT cell goes from 9 to 10 counting records. A first reading of 15 BT habitat flips was an artifact of an overlap join (segments overlap by a millimetre); matching on line and start measure shows none, and `id_segment` is renumbered by the extra cut, so it is no key.

## Evidence

`data-raw/logs/observations_link_572/` (its README), `data-raw/logs/presence_check_542/`.

## Owed

- The pre-run gate before the next provincial run (`inst/extdata/` changed); `config_hash` moves for the `default` family, so earlier builds read as another bundle until re-modelled
- Tick move 32 in `planning/backlog.md` (`/gh-pr-merge` does it); move 29 and move 17 read the lifted wait

Closed by: the pull request for branch 572-backlog-move-32-the-first-link-owned-obs
