## Checklist read

- code-check.md, 5 of 39 headings read (34 not): the prose of "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property" (long paragraphs cut at 900 characters), the opening of "Verification that reads its own output", and "Documentation Staleness" in full. The other ten under "Mechanisms" were read as index lines only.
- code-check-python.md, code-check-r.md, code-check-shell.md, code-check-spatial.md: not read this round. The fix is one table and three sentences about link's own bundles.

index, diff and changed files read from file. Of the index, only the lines for the headings cited below were looked up; of the branch diff, only round 5's fix (`fixes.diff`) and the passages around it.

## Findings

- **[severity: fragile]** RUNBOOK.md:2500-2501 (B3) — "to change one inheriting bundle alone, give it a table of its own first" is false for `default_minimal`, one of the seven inheriting bundles. `default_minimal_mad` extends `default_minimal`, so a table added there moves both.
  - Tried on a scratch copy of the bundles with `extends:` pointed at the copies: after `default_minimal` declared its own `parameters_habitat_thresholds.csv`, `lnk_config("default_minimal_mad")` resolved to `default_minimal`'s file, no longer `default`'s.
  - The other six hold: `default_mad`, `default_minimal_mad`, `default_parent`, `default_xing` and `default_tuned_xing` have no child, and `default_tuned_parent`'s only child, `default_tuned_review`, has its own table.
  - Why it matters: someone tuning `default_minimal` by this sentence also changes `default_minimal_mad`'s thresholds and `config_hash`, having been told it moves alone. The table does not show it: it lists who reads each file, not who extends whom.
  - Smallest correct wording: "to change one inheriting bundle, give it a table of its own first; a bundle that extends it then reads that one (`default_minimal_mad` extends `default_minimal`)."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** RUNBOOK.md:2521 — "A bundle that declares none falls back to fresh's copy, with a message" now contradicts the new sentence above it (B2: such a bundle "inherits its parent's").
  - Seven of the 13 bundles declare none in their own `config.yaml`. None falls back: `.lnk_habitat_thresholds_csv()` gave no message for any of the 13. The fallback needs the whole `extends:` chain to declare none.
  - The line was there before the branch, and agreed with the old opening ("Each bundle carries its own"). Correcting the opening is what leaves the two in conflict.
  - Why it matters: someone writing a thin bundle reads two answers to where its thresholds come from, one of them wrong.
  - Smallest correct wording: "A bundle that declares none, and whose parents declare none, falls back to fresh's copy".
  - The next section has the same shape and is also older than the branch. RUNBOOK.md:2549, "Each bundle also declares `parameters_habitat_method.csv`", is true of 7 of 13; the other six inherit it. If line 2521 is touched, "Each bundle also declares, or inherits," fixes it.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked and found right

- **All five table rows match what `lnk_config()` resolves for all 13 bundles.** Every bundle is in the table once, and no other bundle exists.

  | bundle | thresholds file resolved |
  |---|---|
  | `bcfishpass` | its own |
  | `default` | its own |
  | `default_mad`, `default_minimal`, `default_minimal_mad`, `default_parent`, `default_xing` | `default`'s |
  | `default_tuned` | its own |
  | `default_tuned_parent`, `default_tuned_xing` | `default_tuned`'s |
  | `default_tuned_review` | its own |
  | `default_extrabreaks` | its own |
  | `default_rearbreaks` | its own |

- `CLAUDE.md` below the marker equals `origin/main`'s byte for byte.
- The lines round 5's fix added to `RUNBOOK.md` and `planning/active/findings.md` were searched for IPv4 addresses, home paths, and the words for a password or a token: none. Other kinds were not searched.
- Not a finding, worth a clause if the paragraph is edited: the script writes `default_tuned`'s and `default_tuned_review`'s files on top of `default`'s, so an edit to `default`'s is followed by a refill of both. The table does not say so. It fails loudly: `test-lnk_config.R` compares the two files cell by cell and its comment says to refill. `research/habitat_thresholds.md` and `default_tuned`'s README do say it.
- Not run: any model, recompute, test suite or database query.

## Verdicts

B1 ok no `parameters_*` entry in the four bundles that hold copies has the source the sync selects (`source: https://github.com/smnorris/bcfishpass`, `data-raw/sync_bcfishpass_csvs.R:6`): thresholds are fresh's or link's, the rest link's. The section named now answers both halves. The dropped "frozen derived copies" is still said of the method table at RUNBOOK.md:2562 on, and `parameters_fresh.csv` is covered by "Who owns which `parameters_fresh` column"
B2 ok six declare one with a provenance entry, seven inherit. For `default_minimal_mad` it is the grandparent's, through a parent that inherits it too. It leaves line 2521 in conflict (finding 2)
B3 FALSE the first half is right: on the scratch copy an edit to `default`'s file moved the `config_hash` of exactly the six bundles in its row, and one to `default_tuned`'s exactly the three in its row. "Alone" is false for `default_minimal` (finding 1)
B4 ok the three headings fit the five rows; "read by" is what `lnk_config()` resolves
B5 ok only `bcfishpass` resolves to it. Its bytes equal the installed fresh 0.68.0's copy, as line 2514 says; its two commits are the first vendoring and following fresh's new columns
B6 ok those six and no others resolve to `default`'s. Its history is edits to cells (b5553ee70, 1ae0c34f7, 0af63868e), and no script writes it
B7 ok the file exists and `default_tuned` declares it
B8 ok those three and no others resolve to it. The script, run to a scratch path, wrote the committed bytes
B9 ok the file exists and `default_tuned_review` declares it
B10 ok only `default_tuned_review` resolves to it, though it extends `default_tuned_parent`. The script with `--underpowered=WCT_rear`, the flag line 2519 names, wrote the committed bytes
B11 ok each resolves to its own. The two files are identical, equal `bcfishpass`'s first vendored copy, lack the ten near-river columns, and have one commit each. RUNBOOK.md:2438-2439 and 2927 agree

Paragraphs read whole: line 2435 makes sense in its place and still leads into the `default_extrabreaks` sentence after it. The new opening, the table and "Before #282 every bundle ran fresh's installed copy" read in order; the bullets below agree with the table except line 2521. Other copies of "which bundle reads which file" (the bundles' READMEs, `CLAUDE.md:44` and `:240`, RUNBOOK.md:2209 and 2404-2405, `research/habitat_thresholds.md`) agree with it.
