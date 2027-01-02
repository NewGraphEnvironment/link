# Where a fish observation breaks a stream

**Verified:** 2027-01-01, every section read against the code; nothing was built or measured again, so each measurement keeps its own date and build ("Which builds the numbers come from") · **Issues:** #396, #399, #401, #470, #723 (from #326's break history; #283 the validator, #294 observation positions as threshold evidence) · **Produced by:** `data-raw/logs/observation_breaks_396/` (its README indexes it): `build_obs.R`, `cuts.sql`, `province.sql`, `code2_class.sql`, `redundancy.sql`, `run.sh`, `pre_post_diff.R`, `bias.R`, `data-raw/breaks_diff.R`; `data-raw/logs/record_at_start_399/` for "Since #399"; `data-raw/logs/obs_province_401/` for "Since #401" · **Status:** `default` breaks at each species' top observation per line, measured on five groups; #396 left `bcfishpass` unchanged; the smaller near-exact set below is dropped (2026-10-28); since #399 each species turns from 2 to 1 at its own top; since #470 (link 0.84.0) which records count, and as which species, is one rule, later than every measurement here

## The rule

A stream breaks at a fish observation so that `access_<sp>` can say "accessible, and the
species is observed upstream" (code 2) against "accessible, not observed upstream" (1).
Nothing else needs the break: barrier lifts count observations point against point, and
the mapping code and habitat gate read barrier flags and `access = 0` against `> 0`.

`default` breaks at each species' farthest-upstream record on each stream line
(`pipeline: observation_breaks: top_per_species`). The `bcfishpass` bundle breaks at every
record, as bcfishpass does (`all`, the value when the key is absent). Mechanics: RUNBOOK §2c.

Since #399 the access walk's same-line measure test counts a record as upstream of a segment only when it
lies at least 1 m above the segment's start, as bcfishpass's walk does
(`FWA_Upstream(…, False, 1)`). Breaks are rounded to the metre, so the segment starting at a
species' top record on a line normally reads 1 and the one ending there reads 2, under either
value of `observation_breaks`. RUNBOOK §2c has what keeps 2 above a top: records the walk
counts by watershed code (tributaries, and fwapg's side-channel clause, which ignores
measure), and a top within 1 m of an FWA line end, which does not cut.

Before #399, which every measurement above "Since #399" was made under, the walk counted a record
above the segment's start or within 1 m of it. A species' own top break then never changed
its own code: the segment starting at the top still read 2, and the species turned at the
first cut more than 1 m above its top, whatever made that cut. Under `all` that was often
another species' lower record; under `top_per_species` the next FWA line end, other break
source or other species' top. #396 chose the tops on the premise that a species' top is
where its own code changes; under that walk it was not (code-check round 2, verified against
fwapg's `fwa_upstream`), and #399 made it so.

**Which records count, and as which species,** is the record rule since #470 (link 0.84.0;
RUNBOOK §7, "The record rule"), for the breaks and for code 2 alike. Two things follow for a
species' top under `default`:

- **It can be filed under another code.** A species' records include its alias codes and what the
  bundle pools into it: `CCT` as CT, `SST` as ST, DV as BT in the groups where the two names mean one
  species, and since link 0.91.0 a steelhead record as RB where RB is present. So RB's top on a line is the
  higher of the RB and steelhead tops.
- **A record's date can keep it out.** A salmon, steelhead, grayling or kokanee record dated before
  1990-01-01, or with no date, neither breaks the stream nor makes code 2 for that species, however far up
  the line it is. A species with no lift floor (bull trout, rainbow, the cutthroats) counts every record, so
  where RB is present such a steelhead record still breaks the stream, as RB, and makes RB's code 2.

Under `bcfishpass` a record counts under its own code only, whatever its date, as bcfishpass reads it, so
the cutthroat aliases no longer break.

## Which builds the numbers come from

Versions alone do not tell a before from an after, so each has its commit:

| numbers | before | after | built |
|---|---|---|---|
| questions 1 to 3 and 6 | `43e34096` (link 0.69.1) | `71ccc2ce` (link 0.69.1) | 2026-10-28 |
| "Since #399" | `804276e6` (0.71.1) | `9a84317d` (0.71.1) | 2026-10-30 |
| "Since #401" | `47bb3dfa` (0.72.0) | `ff6e7ea2` (0.72.0) | 2026-10-30 and 31 |

The counts taken from the records and not from a build (`cuts.csv`, `province.csv`, `exact_set.csv`,
`redundancy.csv`) are of the same days as #396's builds. The record rule of 0.84.0 came after all of them, and
was measured on other groups (`data-raw/logs/record_rule_470/`): eight under `default`, none of them
among the five here. So today's tops in these five groups are not the counted ones.

## A smaller set that keeps code 2 nearly as `all` does

**Dropped (operator, 2026-10-28).** It only reproduced where `all` put each turn, and `all` did not put it at the highest fish either: the walk then counted a record at a segment's start as upstream of it. Since #399 `all` turns each species at its own top too, and this set, which cuts at no top, reproduces neither. Putting each species' boundary at its highest record is #399, reading such a record as not upstream, and the tops are exactly the breaks that needs. Recorded here for the counts.

Keeping, per species, the lowest record of any species more than 1 m above its raw top puts
nearly every turn to 1 where `all` puts it, and it is smaller than the tops (`exact_set.sql`,
`exact_set.csv`). It is near-exact, not exact: a removed record that kept a later break from
cutting within 1 m of it releases that break (below), and an FWA end or other cut between a
top and the kept record already turns the species, so the counts are the rule's own size, not
a bound on what an exact rule needs:

| group | positions under `all` | `top_per_species` | exact set |
|---|---|---|---|
| PARS | 593 | 244 | 49 |
| LKEL | 188 | 111 | 58 |
| BULK | 1,185 | 585 | 157 |
| ELKR | 1,923 | 431 | 126 |
| UPCE | 780 | 132 | 25 |

A line holding one species needs no observation break at all under this rule. It is not
built here: `top_per_species` was decided at the gate, and the choice goes back to the
operator.

## How many cuts go (question 1)

Measured on one host's local fwapg, `default` built at main (every observation breaks) and at the
branch (`top_per_species`) into two scratch schemas (`run.sh`, `status.tsv`):

| group | observation positions, `all` → tops | segments before → after | change |
|---|---|---|---|
| PARS | 593 → 244 | 46,341 → 46,004 | −337 (−0.7 %) |
| LKEL | 188 → 111 | 3,378 → 3,312 | −66 (−2.0 %) |
| BULK | 1,185 → 585 | 43,107 → 42,555 | −552 (−1.3 %) |
| UPCE | 780 → 132 | 24,422 → 23,792 | −630 (−2.6 %) |
| ELKR | 1,923 → 431 | 40,027 → 38,601 | −1,426 (−3.6 %) |

Province-wide, `default`'s set keeps 28,876 of 63,282 positions (45.6 %), each group's tops
taken as its build takes them (`province.csv`). Nearly every removed position did cut its
own segment (86 to 97 % of them in the four groups `cuts.csv` covers), but observation
positions are few beside a group's segments, so segments fall by only 0.7 to 3.6 %; network km
are identical (`segments.csv`). The pre-build count of removed positions that save a segment
(`cuts.csv`) matched the builds exactly in those four groups (UPCE was added later).

## How much faster (question 2)

Not measurably, at this cut. Model and recompute minutes per group, BEFORE and AFTER run back
to back on one host (`minutes.csv`, from `status.tsv`):

| group | model, before → after (min) | recompute, before → after (min) |
|---|---|---|
| LKEL | 4.57 → 4.85 | 0.13 → 0.18 |
| BULK | 5.07 → 4.90 | 0.52 → 0.43 |
| UPCE | 2.92 → 2.92 | 0.15 → 0.13 |
| PARS | 4.23 → 4.07 | 0.38 → 0.38 |
| ELKR | 6.67 → 4.08 | 0.33 → 0.30 |

Every pair ran BEFORE first. ELKR's took 39 % less AFTER, far more than its 3.6 % fewer
segments explain. Run again in reverse order (`run_elkr_repeat.sh`), the pair took 3.80 min
AFTER and 3.92 min BEFORE, so the first BEFORE's 6.67 min did not reproduce; what slowed it
is not known. Elsewhere the model minutes change by −4 to +6 %, and the recomputes, which take
8 to 31 s, by at most 5 s. With segments down 0.7 to 3.6 %, the reduced breaks buy accuracy,
not speed. The BULK BEFORE build's first attempt stalled for 45 min in fresh's near-river walk and
was cancelled; its retry took 5.1 min (the shape [`study_area_run.md`](study_area_run.md) records for OKAN), and the retry's
minutes are used.

## How much sampling bias is left (question 3)

Segment length at the sites, and how often a site starts its own segment (`bias.csv`;
FISS sites from the private knowledge repo, aggregates only; only UPCE of the built groups has
a FISS snapshot):

| sites | n | on a segment start, before → after | median segment (m), before → after |
|---|---|---|---|
| UPCE FISS, fish caught | 1,772 | 59 % → 13 % | 98 → 411 |
| UPCE FISS, no fish | 195 | 24 % → 2 % | 195 → 385 |
| bcfishobs locations, five groups | 188 to 1,923 per group | 100 % → 19 to 62 % | 61–153 → 101–483 |
| every metre of network, five groups | | | 514–671 → 516–676 |

Before, a site with fish sat on a segment half as long as a site without (98 m against
195 m), because the record cut the stream there. After, the two are alike (411 m against
385 m), and both are near the network's typical segment. What is left is the tops: 13 % of fish
sites still start a segment, against 2 % of empty ones. The gradient difference from the FWA
line's own is small either way (median 0.000 to 0.006), so the bias is in segment length, the
reach a rule's gradient is taken over, rather than in a large gradient shift.

## Who reads code 2 (question 4)

When this was measured nothing in link told 2 from 1: every reader tested `access IN (1, 2)`,
`> 0` or `= 0`. Since then `lnk_rollup_wsg()` splits accessible km by it (#403, link 0.71.1), and the code
itself is carried by the habitat export (its `access` column, #423, link 0.85.0), the map tiles
(`<species>_access`) and the review set's segments (`access`).
The QGIS styles and project files in the sibling repos read bcfishpass's text
`model_access_<sp>`, not link's integer. bcfishpass's own `aw_linear_summary()` sums
`access_<sp> = 2` km as `length_naturallyaccessible_obsrvd_<sp>`; it runs on bcfishpass's
tables, and link's `bcfishpass` bundle keeps every observation break. The file-by-file list
is `readers_code2.md`.

Cutthroat aliases (`CCT`, `ACT`, `CT/RB`) count as CT under `default` since #470: they share CT's
top on a line, and so its cut (`RUNBOOK.md` §7, "The record rule"). `default` does not model CT, so
no build writes a code 2 for it. The counts in this file
were made before that, when each alias kept its own top and none set code 2. Under `bcfishpass`
they cut nothing.

## Is the remaining redundancy worth removing (question 5)

The issue asked how often a species' top is redundant because the species is also recorded
up a tributary joining above it. Under the walk of the time that premise did not hold: a
species' own top never changed its own code. Since #399 it does, and a top is redundant
where something else keeps 2 above it: a tributary or side-channel record, a top that made
no cut, or a barrier (RUNBOOK §2c). The tributary count is kept for the record (`redundancy.csv`: 34, 19,
103 and 86 species-tops in PARS, LKEL, BULK and ELKR), but the real redundancy in the tops is
every top that is not the first cut more than 1 m above some other species' top. That was
what the exact set above removes: it keeps 3 to 31 % of the `all` positions, against 17 to
59 % for the tops.

## Do the outputs move only where expected (question 6)

BEFORE against AFTER on measure-overlap pieces per group and line, every species
(`pre_post_diff.csv`). A segment's codes depend only on where it starts, and both of the walk's
tests are monotone in the start, so a piece's access can only rise where its segment now
starts lower and only fall where it starts higher. That rule held on every piece in all five
groups (`n_violation` 0).

- **No change between blocked and open, no `has_barriers` change, no 2 to 1, no sliver.**
- **1 to 2: 6.1 km in 11 of the 25 group-species, every metre on a segment starting at that
  species' top.** BULK 2.72 km over seven species, ELKR 2.29 (BT), UPCE 0.87, LKEL 0.25 (CO), PARS 0.
- **Habitat moves where merged pieces take a new gradient:** at most 12.2 km of spawning or
  rearing either way per group and species (ELKR GR rearing −11.7 / +12.2 km against
  1,092 km), and the mapping codes with it (up to 35.5 km, ELKR GR).

## What a merged piece does to code 2

A segment's codes depend only on where it starts, and both of the walk's tests are monotone
in the start, so a segment that now starts lower can only open or gain "observed upstream",
and one that starts higher the reverse (RUNBOOK §2c). Fewer observation breaks mostly move
starts down: 1 to 2 above a species' top, where its segment swallows a removed break, and
blocked to open. A segment never spans a confluence, so a tributary's records count the same
for every segment of a feature in both builds. The pre-build estimate of the first
(`code2_class.csv`, not a bound) matched the builds' 1 to 2 at a top exactly, for every
species `default` computes access for, in the four groups it covers (not UPCE); it also counts
CT and DV, which have none.

Some starts move up, because three 1 m rules stack near a removed break: breaks are rounded
to the metre while the walk compares raw measures; a later break source cuts only more than
1 m from the current segment ends, observations being the first source; and the walk reads a
feature within 1 m of a segment start as upstream or downstream. So a barrier, crossing or
other break within 1 m of a removed observation cut, which did not cut, now cuts, and its
segment can turn from open to blocked (the metre-rounding defect of #349) or from 2 to 1.
Question 6 checks the direction rule on every piece.

## Since #399

#399 changed only the walk's same-line test, so with every break where it was, the segment
starting at each species' top record went from 2 to 1 wherever the walk's new test reads it
so, and nothing else moved. On the five groups
under `default` (and BULK and PARS under `bcfishpass`), built before and after on one
database: segment counts and starts identical, 346.6 km of code 2 became 1 over 25
group-species (0.02 to 73.5 km each, at most 5.4 % of a species' observed km), every piece on
a segment with a record of the species within 1 m of its start, and no barrier flag, mapping
code or habitat flag moved (`data-raw/logs/record_at_start_399/pre_post_diff.csv`). So the
tops now do what #396 chose them for: each species' boundary is at its highest record on each
line, except where RUNBOOK §2c's other records or an uncut top keep 2 above it. The measurements above this section were made under the earlier reading.

## Since #401

Since link 0.73.0 code 2 counts a record of the species in any group upstream (`default`), or in any group
with one of the segment's own group upstream as well (`bcfishpass`, bcfishpass's gate). Breaks
still read the group's own records, so the tops above, and every segment, do not move: built
before and after on #396's five groups plus LNTH, segment counts and starts are identical, and
only code 1 to 2 moved, 25.98 km under `default` and 0.05 km under `bcfishpass`
(`data-raw/logs/obs_province_401/`).

## What is built with it

- **The `default` build of 2026-11-03** (run `20261103_163715-269b585a`, link 0.78.2, all 241 groups) has
  #396's tops, #399's reading and #401's province-wide records. It is older than the record rule of 0.84.0,
  so its breaks and its code 2 still count pre-1990 salmon records, and its breaks give each cutthroat alias
  (`CCT`, `ACT`, `CT/RB`) a top of its own.
- **A `bcfishpass` build** breaks at every record before and after #396. The record rule takes its
  cutthroat alias breaks out: one segment of 42,989 in BULK, none in PARS, 66 of 33,203 in SQAM.
- **Nothing in this file is owed.** The known-against-suspected work it once listed is done: #398 and #400 by
  #470, #399, #401, #402 (presence checked against the records) and #403 (the rollup;
  [`known_suspected_km.md`](known_suspected_km.md)).
