## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under "Mechanisms" (table rows and evidence blocks skipped), plus "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it" and "A pluralisation marker takes the quantity of whatever was substituted last"; the other 22 of 39 not read.
- code-check-r.md: "Regenerated binaries churn git even when nothing changed"; the other 141 not read.
- code-check-shell.md: none of 79 read (the diff adds no shell but the resume block's, which is a skill's output).
- code-check-spatial.md: none of 103 read (the diff uses no spatial tool).
- index, diff and changed files read from file.

## Findings

- **[severity: bug]** planning/backlog.md:1749 (batch 72, point (1), written in round 1; the same text in `planning/active/backlog_edits.py` and #712) — "the plan says that the `default_tuned` km then move for the flow alone" is not supported, and a later session is told to publish it. The cached `default_tuned` km come from a build at link 0.105.0 on fresh 0.58.0, token `acc-v9` (`builds` in `inst/vignette-data/pars_tuned.rds`; the PARS row of that build's `log`). A rebuild now runs at 0.126.0 with fresh 0.62.0 and `acc-v11`. In between, kokanee went from paused to modelled in `default`, which `default_tuned` extends (`species_modelled.csv` then and now), and PARS is one of the groups that marks kokanee present (`wsg_species_presence_overlay.csv`), so its barriers can add cuts to the lines bull trout are read on. The classify, connect, gate, load and discharge code changed too, and the primitives may have been loaded again. The thresholds row for bull trout in `default_tuned` did not change. How far the km move for any of this in PARS is not measured. The `default` km rebuilt beside them move for the same reasons, not for the gradient alone. This branch of point (1) is a likely one: `data-raw/habitat_variants_build.R` reuses a base only when its log row is at the current commit, so its base step models PARS again. The sentence should say the km move for the flow and for what changed in link, fresh and the inputs since 0.105.0, or ask for a build at the old value and one at 0.15 from one commit to separate the gradient.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/backlog.md:1759 (batch 72, the gate's question, written in round 1; the same text in `planning/active/backlog_edits.py` and #712) — "two papers call them rare or absent above 10 % in Idaho, and one fitted model nears zero there" places the model in Idaho. #697 puts it in one Northwest Territories watershed (Mochnacz 2021), for juvenile occupancy, and adds that its author says the models did poorly at 10 %. The owner decides on this sentence, and as written the two pieces of evidence against 15 % read as one place confirming itself, with the model's own caveat gone. "nears zero at 10 % in a Northwest Territories watershed, where its author says it did poorly" would match the issue.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Claims table

| claim | source | verdict |
|---|---|---|
| `planning/backlog.md` is still the edit script's output, with #712 and #713 put in | the script run on a copy of origin/main's file, compared byte for byte | held |
| #712 carries batch 72's current text | the live body, matched as one string | held |
| (1) `default_tuned` reads wet; #687 has the table reloaded before any new build that reads it | `default_tuned`'s config; #687's first box; batch 25 | held |
| (1) the gradient change moves nothing in `default_tuned` | its own thresholds file holds 0.1049 | held |
| (1) the build behind the cache may still be there | both scratch schemas and the PARS working schema exist on the database checked, and its flow table is still the 2026-10-24 load | held there |
| (1) a rebuilt `default_tuned` moves for the flow alone | the cached build's log row against main | false (finding 1) |
| (2) the script names its two source schemas in `tuned_schemas`; left alone it caches the old km with no error | `data-raw/wsg_vignette_data.R`:148 to 166, whose checks the old schemas pass | held |
| (3) the script rewrites the other four files in `inst/vignette-data/` | its three other `saveRDS()` calls and the write of `pars.gpkg`; the directory holds six files | held |
| (3) committing only the two `pars_tuned` files is enough for the figure and the comparison | `data-raw/readme_figure.R` reads `pars_tuned.gpkg` alone; the vignette's comparison section reads the two | held |
| `README.md` prints the row with 0.1049 and PARS km at the old value | README.md:40 and 54 to 59 | held |
| `RUNBOOK.md`'s comparison of the two size models in PARS was measured at the old value | RUNBOOK.md:2605, from the #580 build | held |
| the vignette's other 0.1049 (its parameters table) needs no change | that row is the `bcfishpass` config's | held |
| gate: 15 % because under 1 % of records were steeper; found to about 16 %; two papers rare or absent above 10 % in Idaho | #697 | held |
| gate: one fitted model nears zero there | #697 | misplaced (finding 2) |
| gate: about 13.5 %, 8 found where 25 expected, bull trout and Dolly Varden together; not settled for bull trout alone past 10.5 % | `research/habitat_scoring.md`, step 5; #697 | held |
| the `## Order` row of batch 72 agrees with the gate | the row | held |
| Touches covers what batch 72's prose edits | the list against the prose; the four restored files are named as not committed | held |
| a value other than 0.15 goes to the register first | #697 (the register's test compares the two) | held |
| #502, #537 and #713 as edited; the last lines of #697, #695 and #689 | the live bodies | held |
| batch 73 and 74 against #689 and #695 | the live bodies | held |

Private text: the added lines were searched for addresses, home-directory paths and credentials. None found.
