## Checklist read

- code-check.md, 15 of 39 headings read (24 not): the prose of all 14 under "Mechanisms" (table rows skipped), and "Documentation Staleness".
- code-check-python.md, code-check-r.md, code-check-shell.md, code-check-spatial.md: not read this round. The fixes are prose about link's own code and data.

index, diff and changed files read from file. Of the index, only the lines for the headings cited below were looked up; of the branch diff, only round 4's fixes (`fixes.diff`) and the passages around them.

## Findings

- **[severity: fragile]** RUNBOOK.md:2404-2405 and CLAUDE.md:240 (B4, A3) — both now send a reader to "Where habitat thresholds live" (RUNBOOK.md:2496) for where a bundle's thresholds are changed and which are frozen. That section does not give the answer for most bundles, and its first sentence is wrong for 7 of the 13.
  - It opens "Each bundle carries its own `parameters_habitat_thresholds.csv`, declared under `files:`" (line 2498). Resolved with `lnk_config()`: six hold one (`bcfishpass`, `default`, `default_extrabreaks`, `default_rearbreaks`, `default_tuned`, `default_tuned_review`). `default_mad`, `default_minimal`, `default_minimal_mad`, `default_parent` and `default_xing` read `default`'s file; `default_tuned_parent` and `default_tuned_xing` read `default_tuned`'s.
  - It never says that editing `default`'s file moves those five as well, or that an inheriting bundle needs a table of its own first. Round 4's first finding asked for that; the fix replaced the wrong instruction with a pointer, and the target does not hold it.
  - On "which are frozen", the section names only `bcfishpass`'s. Line 2435, thirty lines below the new bullet in its own section, says "The parameters files are frozen derived copies" with no exception. `default`'s thresholds are edited in place (its `config.yaml` provenance lists the changed cells; commits b5553ee70, 0af63868e).
  - Why it matters: someone changing a threshold for `default_minimal`, say, finds no file where the text says one is, and may edit `default`'s without knowing what else moves. Someone who reads line 2435 first takes `default`'s as frozen.
  - The two old sentences (2435, 2498) were there before the branch; round 4's fix is what makes them the answer.
  - Smallest correct wording. Line 2498: "A bundle carries its own `parameters_habitat_thresholds.csv`, declared under `files:` with provenance, or inherits its parent's: an edit to `default`'s moves every bundle that inherits it, and to change one of those alone, give it a table of its own first." Line 2435: "The parameters files are derived copies (`derived_from`), not synced; `bcfishpass`'s thresholds are frozen, and `default`'s are edited in place."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Documentation Staleness"

## Checked and found right

- Round 4's other three findings are closed: the log claim now holds for the thresholds only, the files that refuse an overlay are named, and the 1995 count is joined to its own set.
- `CLAUDE.md` below the marker equals `origin/main`'s byte for byte.
- The lines round 4's fixes added to `CLAUDE.md`, `RUNBOOK.md` and `research/` were searched for IPv4 addresses, home paths, and the words for a password or a token: none. Other kinds were not searched.
- Not a finding: `species_modelled.csv` is a third table read by path (`R/lnk_config.R:145`), so an overlay on it would also load and change nothing. It is link's own table, not a copy, and no changed sentence says the two named are the only ones.
- Not run: any model, recompute, test suite, or the reference database. The local database was read only for its log tables' column names.

## Verdicts

A1 ok every `files:` entry of `bcfishpass`, `default`, `default_extrabreaks` and `default_tuned` was tried through `.lnk_load_entry()` with an overlay keyed on each column in turn. Of the bcfishpass copies, three are refused (`user_habitat_classification`, the two `user_barriers_definite` files) and the other nine that a bundle loads are accepted. The dropped "a presence cell included" is still in RUNBOOK.md:2376-2385
A2 ok temporary bundle with an overlay on both: loaded BT rear gradient 0.15 and BULK `mad`; the files classify reads gave 0.1049 and `cw`. No reader in `R/` takes either loaded table but the log (`R/lnk_log.R:1057`)
A3 MISLEADING the first half is right (RUNBOOK.md:2394-2395 and 2406-2407 give both refusals that reach a copy); "where a threshold is changed" is not answered by the section named (finding 1)
B1 ok `R/lnk_pipeline_classify.R:90-98` reads both paths; `R/lnk_pipeline_connect.R:94` only the thresholds; the overlay is applied in `.lnk_load_local()`, in memory
B2 ok `R/lnk_log.R:1055-1057` takes the loaded thresholds first; `.lnk_log_specs()` lists eight tables, none for the method, and no column of `log`, `log_input` or `log_recompute` names it. A method change shows only as another `config_hash`
B3 ok the temporary bundle raised no warning and no message at `lnk_config()` or `lnk_load_overrides()`. The log writer warns only on a column its dictionary lacks, which an overlay that adds a column would meet; a changed value does not
B4 MISLEADING the section says every bundle has its own table, which 7 of 13 do not, and names one frozen file where line 2435 says all are (finding 1)
B5 ok both files have no column without repeats, and every key was refused, in all four bundles tried (`R/lnk_overlay.R:36-41`; an overlay with no rows is refused too, since the check comes first). No other bcfishpass copy is refused for this. link's own `species_pooling.csv` also is, but this section is about copies
B6 ok `presence_check_402/disagreements.csv`: 327 `absent_recorded` cells, `year_newest` 1995 in 34, next 1994 with 18. The Taku and the Unuk are no longer named: a loss of detail, not of truth, and the file still holds them. No other copy of the count in RUNBOOK.md, CLAUDE.md, research/ or data-raw/README.md; the ledger's row quotes words still there

Paragraphs read whole: CLAUDE.md:240, the two RUNBOOK bullets and the table cell each make sense in their place. What the new RUNBOOK bullet no longer says for the method table ("edit the bundle's own file") is held by RUNBOOK.md:2535-2558, "Moving a group is a reviewed row edit".
