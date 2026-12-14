# Phase 3's edits to the bodies of #502, #537 and #608, as replacements applied to the live body.
# Usage: python3 issue_body_edits.py <N> <umbrella number> < body > new body. Each old text must occur once.
import sys
n, u = sys.argv[1], sys.argv[2]
EDITS = {
  "502": [(
    "Move 38 (#608, `default`'s range rule) lands before this move where it can, and is not a wait (owner, 2026-12-12).",
    "The 2026-12-13 pass (#612) adds move 40 (#U, the misc crossings in the union or out of the bundles: either "
    "changes what the runs build; the owner's answer in #612), and through it moves 37 and 38, which move 40 waits "
    "on, so move 38 (#608, `default`'s range rule) now lands before this move.")],
  "537": [(
    "drafted in #479's archived plan, and filing it. Start it with",
    "drafted in #479's archived plan, and filing it. It also waits on move 40 (#U), which edits "
    "`R/lnk_barriers_unify.R` too (#612's pass). Start it with")],
  "608": [
    ("before the provincial runs where it can.",
     "before the provincial runs, which wait on it through move 40 (#U, #612's pass)."),
    ("and lands before move 17's provincial runs where it can.",
     "and lands before move 17's provincial runs, which wait on it\nthrough move 40 (owner, #612, 2026-12-13).")],
}
b = sys.stdin.read()
for old, new in EDITS[n]:
    if b.count(old) != 1:
        sys.exit(f"REFUSE #{n}: {b.count(old)} matches for: {old[:60]}")
    b = b.replace(old, new.replace("#U", "#" + u))
sys.stdout.write(b)
