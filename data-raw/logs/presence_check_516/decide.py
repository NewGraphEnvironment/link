"""decide.py: write default's kokanee decisions (link#516, backlog move 29, #553).

    python3 data-raw/logs/presence_check_516/decide.py   (repo root; standard library only)

Reads kokanee_calls.csv (kokanee_rule.R) and this move's measures.csv, and writes:
  - overrides/wsg_species_presence_overlay.csv: a `ko,t` row for each group the rule calls
    present; KOTL, NATR and PARS (the 2026 test values with records) kept with a rewritten
    reason; CARP's row removed (owner, 2026-12-12: a test value with no kokanee record).
  - wsg_species_presence_review.csv: each of the 138 pending KO rows decided (`add` for
    present, `keep` for undecided, `remove` for CARP), its story opening with the reason.

The owner's answers at #553's plan gate (2026-12-12): the rule adopted, KO records only,
introduced kokanee counted, the undecided groups kept absent, CARP removed. Refuses to run
unless every pending KO row is one the calls cover, so it never decides a row twice.
"""
import csv
import os
import sys

DATE = "2026-12-12"
ISSUE = "#516"
REVIEWER = "almac2022"
RULE = "the knowledge repository's kokanee rule, research/kokanee_sockeye.md"
KEPT = ("KOTL", "NATR", "PARS")
REMOVED = "CARP"

here = os.path.join("data-raw", "logs", "presence_check_516")
cfg = os.path.join("inst", "extdata", "configs", "default")
f_overlay = os.path.join(cfg, "overrides", "wsg_species_presence_overlay.csv")
f_review = os.path.join(cfg, "wsg_species_presence_review.csv")


def read(path):
    with open(path, newline="", encoding="utf-8") as fh:
        rows = list(csv.DictReader(fh))
        return rows


calls = {r["watershed_group_code"]: r for r in read(os.path.join(here, "kokanee_calls.csv"))}
meas = {r["watershed_group_code"]: r for r in read(os.path.join(here, "measures.csv"))
        if r["species_code"] == "KO"}
if sorted(set(r["call"] for r in calls.values())) != ["present", "undecided"]:
    sys.exit("kokanee_calls.csv holds a call other than present and undecided")


def why_present(m):
    """The measures that met the rule, in words."""
    n = int(m["n_counting"])
    lake_other = int(m["n_lake_records"]) - int(m["n_known_sockeye_lake"])
    above_lake = int(m["n_above_barrier"]) - int(m["n_ko_no_lake"])
    parts = []
    if lake_other > 0:
        parts.append(f"{lake_other} of {n} counting records in a lake not on DFO's list of "
                     "known sockeye lakes")
    if above_lake > 0:
        parts.append(f"{above_lake} above a barrier that blocks O. nerka with a lake above it")
    if not parts:
        sys.exit(f"{m['watershed_group_code']} does not meet the rule")
    return "; ".join(parts)


def why_undecided(m):
    if int(m["n_lake_records"]) > 0:
        return ("every lake record is in a known sockeye lake, where a juvenile kokanee cannot "
                "be told from a juvenile sockeye, and none is above a barrier with a lake above it")
    return ("no record is in a lake or above a barrier with a lake above it: kokanee are lake "
            "fish, and stream records alone are not a population")


# -- the review tracker --------------------------------------------------------
review = read(f_review)
fields = list(review[0].keys())
pending = [r for r in review if r["species_code"] == "KO" and r["decision"] == "pending"]
pending_groups = sorted(r["watershed_group_code"] for r in pending)
if pending_groups != sorted(list(calls) + [REMOVED]):
    sys.exit("the pending KO rows are not the calls plus CARP: decided already, or the "
             "check moved")
for r in pending:
    g = r["watershed_group_code"]
    if g == REMOVED:
        if r["flag"] != "present_unsupported":
            sys.exit("CARP's row is not present_unsupported")
        lead = (f"Decided ({DATE}, {ISSUE}): removed; a 2026 test value with no record of "
                "kokanee in the group.")
        decision = "remove"
    elif calls[g]["call"] == "present":
        lead = f"Decided ({DATE}, {ISSUE}, {RULE}): present on {why_present(meas[g])}."
        decision = "add"
    else:
        lead = f"Decided ({DATE}, {ISSUE}, {RULE}): kept absent; {why_undecided(meas[g])}."
        decision = "keep"
    r["story"] = lead + " " + r["story"]
    r.update(decision=decision, reviewer=REVIEWER, review_date=DATE, issue=ISSUE)

with open(f_review, "w", newline="", encoding="utf-8") as fh:
    w = csv.DictWriter(fh, fieldnames=fields, quoting=csv.QUOTE_ALL, lineterminator="\n")
    w.writeheader()
    w.writerows(review)

# -- the presence overlay ------------------------------------------------------
overlay = read(f_overlay)
ofields = list(overlay[0].keys())
ko_rows = {r["watershed_group_code"]: r for r in overlay if r["column"] == "ko"}
if sorted(ko_rows) != sorted(KEPT + (REMOVED,)):
    sys.exit("the overlay's ko rows are not the four 2026 test values")
overlay = [r for r in overlay if r["column"] != "ko"]
for g in KEPT:
    overlay.append({"watershed_group_code": g, "column": "ko", "value": "t", "issue": ISSUE,
                    "reason": f"kept present in the {ISSUE} review ({DATE}; {RULE}): "
                              f"{why_present(meas[g])}."})
for g, c in calls.items():
    if c["call"] == "present":
        overlay.append({"watershed_group_code": g, "column": "ko", "value": "t",
                        "issue": ISSUE,
                        "reason": f"added in the {ISSUE} review ({DATE}; {RULE}): "
                                  f"{why_present(meas[g])}."})
overlay.sort(key=lambda r: (r["watershed_group_code"], r["column"]))
with open(f_overlay, "w", newline="", encoding="utf-8") as fh:
    w = csv.DictWriter(fh, fieldnames=ofields, quoting=csv.QUOTE_MINIMAL, lineterminator="\n")
    w.writeheader()
    w.writerows(overlay)

n_add = sum(c["call"] == "present" for c in calls.values())
print(f"tracker: {n_add} add, {len(calls) - n_add} keep, 1 remove; "
      f"overlay: {n_add} ko rows added, {len(KEPT)} kept, CARP removed")
