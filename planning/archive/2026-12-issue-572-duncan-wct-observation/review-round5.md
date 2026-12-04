## Checklist read
Read the checklist index at /private/tmp/claude-501/s/283985068957/scratchpad/ck/index in outline (mechanisms: proxy vs property, one fact derived twice, guard scope). Read `git show HEAD`, place.txt, place.sql, the evidence README, and grepped CLAUDE.md, RUNBOOK.md, NEWS.md, research/species_presence.md, the CSV row notes, the tracker rows and the READMEs for 910, 920, 955 and "gradient barrier".

## Findings
- **[severity: fragile]** CLAUDE.md:29 — "gradient barriers from 910 m (955 m blocks every species)" states positions with no source qualifier; only the trailing `place.txt` citation, and it does not say the barriers are `fresh_default`'s persisted copy from the 2026-11-03 build (the qualifier added in the same commit to line 22, NEWS, RUNBOOK and research).
  - **Rule:** a figure carries the artifact it was taken from; the commit's own aim was every place stating a position.

Checked and fine: the four edits are grammatical and their parentheses balance (RUNBOOK's outer paren opens at "(`default`" and closes after "build)"); the qualifier matches place.txt ("copy from the 2026-11-03 default build") and the evidence README; the CSV row note already says "910 m, from the 2026-11-03 build"; the tracker story and READMEs state no barrier position; 920 and 955 appear only in the README (qualified) and CLAUDE.md:29. Other grep hits for 910/955 (KO rows, UCHR) are unrelated.
