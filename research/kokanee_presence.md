# Kokanee presence: which groups `default` models kokanee in

**Verified:** 2026-12-12 · **Issues:** #516 (kokanee's return), #553 (backlog move 29), #432 (the pause), #402 (the presence review) · **Produced by:** `data-raw/logs/presence_check_516/` (`kokanee_rule.R`, `decide.py`, `scale.R`), on the measures of `data-raw/wsg_species_presence_check.R` run 2026-12-12 · **Status:** decided by the owner at #553's plan gate (2026-12-12)

## What was open

`default` paused kokanee (KO) on 2026-11-01 (#432) because its presence column had never been sourced: four test values (CARP, KOTL, NATR, PARS), while 137 groups held kokanee records and were unmarked. A kokanee record is hard to read. Kokanee and sockeye are one species, *Oncorhynchus nerka*, in two forms; their juveniles cannot be told apart in the field, and a record coded `KO` may be a juvenile sockeye, a sockeye spawner or a resident kokanee.

## The rule

The knowledge repository's review of the literature on telling the two forms apart (its `research/kokanee_sockeye.md` at `eea8bb0a`) offers a rule in the columns link's presence measures already write per group, and the owner adopted it. A group's `KO` cell is present where a counting `KO` record lies:

- in a lake not on DFO's list of known sockeye lakes (`n_lake_records - n_known_sockeye_lake > 0`), or
- above a natural barrier that blocks O. nerka, with a lake above that barrier (`n_above_barrier - n_ko_no_lake > 0`).

It takes no count of records or sites, since no source supports one. A counting record is one the presence check counts: dated 1950 or later, not a release, not excluded. Three choices the review left to link were the owner's:

- **`KO` records only.** Sockeye records above a barrier do not count toward kokanee (they would have added ADMS and DRIR).
- **Introduced kokanee count.** The measures cannot tell a native population from an introduced one; the one stand-in, a historical distribution zone, comes from the same database as the records, and an established introduced population is where kokanee live now.
- **The undecided groups stay absent.**

## What it decides

`kokanee_rule.R` first reproduces every count the knowledge repository published, from the measures it read (link's `presence_check_501/measures.csv`, held to its md5), then applies the rule to the 2026-12-12 measures, which are byte-identical to those of 2026-12-04:

| | groups |
|---|---|
| present (added) | 126 |
| present (test values kept, each meeting the rule) | KOTL, NATR, PARS |
| kept absent: every lake record in a known sockeye lake, where a juvenile kokanee cannot be told from a juvenile sockeye | ADMS, KISP, MORR, SUST, UTRE |
| kept absent: no record in a lake or above such a barrier (kokanee are lake fish, and stream records alone are not a population) | DRIR, LHAF, LPCE, MCGR, STUR, TABR |
| removed (a test value with no kokanee record) | CARP |

KO is present in 129 groups, all in `default`'s 241-group run. Each change is an overlay row naming the measures that met the rule, and each tracker row's story opens with its call.

## How far it reaches

KO's access gradient is 0.15. In 21 of the 129 groups no other present modelled species has 0.15, so KO's gradient barriers are new cuts there; elsewhere they sit where another species' do and differ only where KO's lifts differ (`scale.txt`). KO's top record per line also cuts: 1,310 lines in the 129 groups hold a KO record, and on 660 of them, in 108 groups, its top lies more than 1 m from every other modelled species' top (counted before exclusions, releases and date floors).

## What it is not

It identifies no fish: a record in a lake not on the sockeye list may still be a misidentified fish of another species, DFO's list may miss a lake sockeye use, and a lake record link could not match to a polygon reads as not on the list. The eleven groups kept absent need a survey that separates the forms (genetics or otolith chemistry) or a source on spawners in that lake.
