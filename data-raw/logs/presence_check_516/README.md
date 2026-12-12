# Kokanee back in `default`: its presence column decided by a rule (link#516, #553)

**Question.** Which groups' kokanee (`KO`) cells should read present, now that
the knowledge repository's literature review gives a rule for telling a kokanee
population from sockeye records, and how far does modelling KO again reach?

**Run.** m4's local fwapg, 2026-12-12, link 0.108.1 at `f178ae3f` (the branch
before its own changes), `default`:

- `wsg_species_presence_check.R --seed-tracker --out=data-raw/logs/presence_check_516
  --evidence=data-raw/logs/presence_check_402/evidence`. The measures read
  `fresh_default.barriers` from run `20261103_163715-269b585a` (241 groups,
  0.78.2) and `bcfishobs.observations` loaded 2026-12-01 (loader version id
  `1796104172116`). `measures.csv` is byte-identical to
  `presence_check_542/measures.csv` (2026-12-04; md5 `554af23a…`). The seed added
  no row and refreshed the stories of the 138 pending KO rows (two changed text).
- `kokanee_rule.R` (no database) first reproduces every count the knowledge
  repository published (`research/kokanee_sockeye.md` at `eea8bb0a`) from the
  measures it read (`presence_check_501/measures.csv`, md5-checked) and stops on
  any miss, then applies the rule to this run's measures: `kokanee_calls.csv`,
  `kokanee_rule.txt`.
- `decide.py` writes the overlay rows and the tracker decisions from
  `kokanee_calls.csv` and refuses to run twice.
- `scale.R` (read-only) counts the reach from the decided presence table:
  `scale.csv`, `scale.txt`.
- `after/` is the check again on the decided tables, with no seed.

## The rule and the owner's answers

Over the 137 groups whose `KO` cell read absent with records: present where a
counting `KO` record is in a lake not on DFO's list of known sockeye lakes, or
above a barrier that blocks O. nerka with a lake above it. No count of records
or sites. At #553's plan gate (2026-12-12) the owner adopted it, counting `KO`
records only (not sockeye records above a barrier), counting introduced kokanee
(no historical-zone filter), keeping the undecided groups absent, and removing
CARP, a 2026 test value with no kokanee record.

## Numbers

| | groups |
|---|---|
| pending `absent_recorded`, called present | 126 |
| called undecided, kept absent | 11: ADMS, KISP, MORR, SUST, UTRE (every lake record in a known sockeye lake); DRIR, LHAF, LPCE, MCGR, STUR, TABR (no record in a lake or above a barrier with a lake above it) |
| 2026 test values kept present (each meets the rule) | 3: KOTL, NATR, PARS |
| 2026 test value removed | 1: CARP |
| KO present after this move | 129 |

No call moved between the 0.89.0 measures knowledge read and this run's.

**Reach** (`scale.txt`): KO's access gradient is 0.15. In 21 of the 129 groups no
other present modelled species has 0.15 (CH, CM, CO, PK, SK, GR, after the
salmon group expands), so KO's gradient barriers are new cuts there: BRID, BULL,
CANO, CLRH, COLR, DUNC, GRNL, KETL, KHOR, KOTL, LARL, LEUT, LNRS, MURT, REVL,
SIML, SLOC, SMAR, UARL, UEUT, UNRS. Elsewhere the positions are another
species', and move only where KO's lifts differ from it. KO's own top record per
line cuts too: 1,310 lines in all 129 groups hold a KO record, and on 660 of
them, in 108 groups, KO's top lies more than 1 m from every other present
modelled species' top (counted on records before exclusions, releases and date
floors). Every KO group is in `default`'s 241-group run.
