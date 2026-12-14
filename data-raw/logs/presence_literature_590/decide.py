"""decide.py: write the eleven batch 49 calls (link#590, backlog move 29, #553).

    python3 data-raw/logs/presence_literature_590/decide.py   (repo root; standard library only)

Reads calls.csv and rewrites each of the eleven rows of default's
wsg_species_presence_review.csv: the story's opening reason (the 2026-11-01 session's
"left unmarked until the literature review" or "strays at most") becomes the call and its
source, the evidence after it is kept, and the decision, reviewer, date and issue are set.
A call of `add` also writes an overlay row (overrides/wsg_species_presence_overlay.csv).
Refuses to run unless every row still carries the 2026-11-01 opening, so it runs once.
"""
import csv
import os
import re
import sys

DATE = "2026-12-13"
ISSUE = "#590"
REVIEWER = "almac2022"
SOURCES = ("McPhail and Carveth 1993, Field Key to the Freshwater Fishes of British Columbia; "
           "Provincial Fish Ranges - Generalized")

here = os.path.join("data-raw", "logs", "presence_literature_590")
cfg = os.path.join("inst", "extdata", "configs", "default")
f_review = os.path.join(cfg, "wsg_species_presence_review.csv")
f_overlay = os.path.join(cfg, "overrides", "wsg_species_presence_overlay.csv")
OPENING = re.compile(r"^Provisional \(2026-11-01 decision session\): .*?\. (?=Not marked present;)")


def read(path):
    with open(path, newline="", encoding="utf-8") as fh:
        return list(csv.DictReader(fh))


calls = {(r["watershed_group_code"], r["species_code"]): r
         for r in read(os.path.join(here, "calls.csv"))}
if len(calls) != 11 or not {c["decision"] for c in calls.values()} <= {"add", "keep"}:
    sys.exit("calls.csv must hold eleven add or keep calls")

review = read(f_review)
fields = list(review[0].keys())
seen = set()
for r in review:
    k = (r["watershed_group_code"], r["species_code"])
    if k not in calls:
        continue
    m = OPENING.match(r["story"])
    if m is None:
        sys.exit(f"{k} no longer opens with the 2026-11-01 reason: decided already?")
    c = calls[k]
    lead = f"Provisional ({DATE}, {ISSUE}, literature review): {c['reason']}. Sources: {SOURCES}. "
    r["story"] = lead + r["story"][m.end():]
    r.update(decision=c["decision"], reviewer=REVIEWER, review_date=DATE, issue=ISSUE)
    seen.add(k)
if seen != set(calls):
    sys.exit(f"tracker rows missing: {sorted(set(calls) - seen)}")

with open(f_review, "w", newline="", encoding="utf-8") as fh:
    w = csv.DictWriter(fh, fieldnames=fields, quoting=csv.QUOTE_ALL, lineterminator="\n")
    w.writeheader()
    w.writerows(review)

overlay = read(f_overlay)
ofields = list(overlay[0].keys())
for (g, sp), c in calls.items():
    if c["decision"] != "add":
        continue
    if any(o["watershed_group_code"] == g and o["column"] == sp.lower() for o in overlay):
        sys.exit(f"the overlay already holds {g} {sp}")
    overlay.append({"watershed_group_code": g, "column": sp.lower(), "value": "t",
                    "issue": ISSUE,
                    "reason": f"added in the {ISSUE} literature review ({DATE}, provisional): "
                              f"{c['source_quote']}."})
overlay.sort(key=lambda r: (r["watershed_group_code"], r["column"]))
with open(f_overlay, "w", newline="", encoding="utf-8") as fh:
    w = csv.DictWriter(fh, fieldnames=ofields, quoting=csv.QUOTE_MINIMAL, lineterminator="\n")
    w.writeheader()
    w.writerows(overlay)

adds = sorted(f"{g} {sp}" for (g, sp), c in calls.items() if c["decision"] == "add")
print(f"tracker: 11 rows decided; overlay rows added: {', '.join(adds) or 'none'}")
