# Code-check round 3b, the enumeration's second set, branch 734-backlog-sweep-2027-01-01 (at 4cb66a6b, base origin/main 9557e8be)

Set: 94 sentences, batch 80 and the bodies of #725, #203's added section and the head of #736. Read 2027-01-01, about 05:31 to 05:37 UTC. `R/`, `data-raw/`, `RUNBOOK.md` and `CLAUDE.md` are the same at this commit as at the base.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under "Mechanisms" (table rows skipped), "Documentation Staleness" and "A link to a repo-hosted artifact must be *tracked*, not merely present". 23 of its 39 H3 headings not read.
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed package", in part. 143 of 144 not read: the diff changes no R.
- `code-check-shell.md`: none of 81 read in full. The diff changes no shell.
- `code-check-spatial.md`: none of 103 read in full. The diff changes no spatial code.
- index, diff and changed files read from file (the diff's batch 80 text and the edit script's sections; the other reviewer's set was not read)

## Findings

- **[severity: fragile]** #725's body, second paragraph, first sentence (B56; written by this pass, and not changed by an earlier round) — "The first three were in a status section of `CLAUDE.md` (cut in #695) and in no open issue" is true of two boxes, not three. The export decision (old file, line 530) and the release hook (line 364) were "Owed" lines there. The third box, the overlay refusal, was not: no line above the conventions marker of the old file (d77b2957) puts an overlay beside the thresholds or the method table, the box itself says "Found in #695's review", and the archive of #713 records it as a step added from that review. The sentence was "Each was" over four boxes; the overlay box was added later, and the pass counted it in. Batch 80's own sentence (B5, "stood in the old `CLAUDE.md` or came out of its reviews") is right, so the two copies disagree. Low cost: it is where a step came from, and no edit depends on it. Wording that holds: "The first two were".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Not raised as a finding, but false as written: B30 says that on a schema with more than one group "each segment repeats". link numbers a group's segments 1 to n (`R/lnk_pipeline_break.R:291` to 296), so a segment repeats only where another group reaches its number; the highest numbers of the largest group do not. The closing condition compares the view with `streams`, so it is not affected. A test that expects exactly twice the rows on two groups would be wrong.

## Enumeration

| id | claim | source opened | verdict |
|---|---|---|---|
| B1 | heading | — | no claim |
| B2 | six small steps | #725 live: six open boxes | held |
| B3 | carried by move 56, #736 | Moves row 56; #736 open | held |
| B4 | the files the batch touches | 18 paths; 17 exist, `.claude/release_hook` is the new one. Every edit in (1) to (6) and both gate answers has its file; `data-raw/barriers_seed.R:192`, 212 goes through the reader and needs none | held |
| B5 | small steps from the old file or its reviews, in no other issue | old `CLAUDE.md` 364, 530; archive of #713; the sixth came from the review of #722's merge, which edited `CLAUDE.md` | held, loosely for the sixth |
| B6 | two waiting for a book are #735 | #725's edit history; #735 | held |
| B7 | the six it holds are this batch | boxes against (1), (2), (4), (5) twice, and the gate | held |
| B8 | lead-in | — | no claim |
| B9 | the merge runs a tracked `.claude/release_hook` once the version is written | the release-hook runner (reads it at the tree's HEAD) and the merge step that calls it | held |
| B10 | a `run:` line with `{version}`, a `writes:` line | the runner's parser: both required, `{version}` filled in | held |
| B11 | one argument; refuses a tagged version | `vocabulary_version_fill.R:26`, 53 to 56; a fill of 0 rows exits 0, which the runner accepts | held |
| B12 | a global ignore rule can hide `.claude/` | `git check-ignore -v .claude/release_hook` names a global rule; the two files there are tracked | held |
| B13 | `.Rbuildignore` leaves it out | `.Rbuildignore`, `^\.claude$` | held |
| B14 | the hand step goes | `CLAUDE.md:222`, 226; on Touches | held |
| B15 | the tag check can stay | `CLAUDE.md:228` to 232, which reads the tag and not how it was filled | held |
| B16 | the model reads four files by path | every `$path` read in `R/`: `lnk_config.R:145`, 385, 403, `lnk_mapping_code_rules.R:39`. No fifth; `lnk_log.R:90` hashes them | held |
| B17 | the four; the rules file declared in `bcfishpass` and `default`, no overlay | `bcfishpass/config.yaml:26`, `default/config.yaml:31`; the only overlays are the presence tables' (45, 76). "Which" is the rules file: `species_modelled.csv` is in `default` alone | held |
| B18 | the refusal where a bundle is loaded, a parent's overlay included | `.lnk_config_merge()` and `.lnk_config_absolutize_files()` carry a parent's `overlay`; no test or bundle has one on the four | held, can be built |
| B19 | `RUNBOOK.md` §7's line and one sentence of `CLAUDE.md` | `RUNBOOK.md:2409`, under §7; `CLAUDE.md:240`; no third copy | held |
| B20 | both files on the modelling path; each voids the record | `pretest_inputs.csv:6` (`any`), 231 (`unexercised`); `pretest.R:109` to 111; `RUNBOOK.md:3415` | held |
| B21 | move 17's runs are not touched | its plan, line 52: no merge of `main` until the last run's checks pass; its branch changes no such file | held |
| B22 | default `found`; the research file says it hardly rejects | `habitat_variants_score.R:107`; `habitat_scoring.md:18` | held |
| B23 | ladder rows refused; the flag sets only the stamp's label | 122 to 129 stop on any `column`; so 1030 to 1035 always quits. `floor_of_record` is read at 631 (reached) and 1303 to 1306 (not) | held |
| B24 | model and bundle variants decided on the expected count | 681 to 690 pairs both kinds; 928 to 933, `decide()` on `expected`; no use of the flag | held |
| B25 | the default becomes `expected`, so the label names what decides | 630 to 631 against 933 | held |
| B26 | no verdict moves | as B23 | held |
| B27 | the research file states the default and what the flag picks | `habitat_scoring.md:5`, 18; on Touches | held |
| B28 | two `RUNBOOK.md` passages; both groups measured again; the export has read wet since #331 | `RUNBOOK.md:4547` (in §8d), 2207 to 2208 (last sentence, in §6d); `build_minutes.csv:91`, 159, 332, 400; `lnk_scenario_export.R:1127`, 1520 (ca3cc53e, #331) | held |
| B29 | one line #203's audit turns up | the audit run again over `R/` and `data-raw/`, every hit read with its next lines | held |
| B30 | the `--bcfp` views join on the number alone; each segment repeats | `build_species_views.R:134` to 135; `lnk_pipeline_break.R:291` to 296 | join held; "each" **false**, harmless (above) |
| B31 | the join takes the group; then as many rows as `streams` | `streams_mapping_code` and `streams` are keyed on the pair, and it is a LEFT JOIN from `streams`; the script takes the schema as its argument | held by reading |
| B32 | an old map helper has the same join on a table no longer written | `_lnk_map_compare.R:126` to 127, 143 to 144, on `fresh.streams_habitat`; `lnk_persist_init.R` makes `streams_habitat_<sp>` only | held |
| B33 | #203 stays open, a single | `planning/backlog.md:2034`; #203 open | held |
| B34 | the pull request names it without closing | instruction; agrees with #203 | no claim |
| B35 | the gate question | #725's first box | held |
| B36 | recommended | — | no claim |
| B37 | no | — | no claim |
| B38 | records stay in the building database; one reader found, in the knowledge repository; §6d silent | `lnk_persist_write.R:208`; `schema_consolidate.R:329` brings a cloud host's rows to the dispatcher; organization code search finds that one repository, which reads over a connection; no mention in `RUNBOOK.md` 1572 to 2209 | held |
| B39 | nothing published changes | `lnk_export_groups.R:17` to 26 stays | held |
| B40 | a third table per group from the next export | `.lnk_export_group_parts()` loops over that list | held, can be built |
| B41 | a reader sees which records lifted a barrier | `cols_barrier_override_evidence`, `evidence_key` | held |
| B42 | keys and dates become public; link's own sightings among them | `evidence_key`, `observation_date`; `lnk_observation_records.R:291` (own records count as the province's do); `RUNBOOK.md:1580`, private until opened | held |
| B43 | an older link refuses a one-group run | `lnk_downstream.R:119` to 126, `setequal()` of the tables listed | held |
| B44 | `default` as move 17 publishes it lacks it; move 25 may change the columns | move 17's plan, lines 15 and 108; batch 34's Touches has `R/lnk_persist_init.R`, `R/lnk_lift_rules.R` | held |
| B45 | lead-in | — | no claim |
| B46 | every table fetched, others refused; the new reader takes both kinds and does not load this one | `lnk_downstream.R:103`, 121, 370, 376 | held |
| B47 | two `date` columns, no mapping | `lnk_persist_init.R:201`, 204; `.lnk_export_group_col()` stops on `date`; every other type is mapped | held |
| B48 | the last ten files are for this answer alone | counted: entries 9 to 18, `R/lnk_export_groups.R` to `man/lnk_downstream_load.Rd`; (1) to (6) and answer (a) need none of them | held |
| B49 | a larger change becomes an issue | instruction | no claim |
| B50 | the closing condition | six boxes; (6) can be met (B31) | held |
| B51 | label | — | no claim |
| B52 | #725 | Order row 80, #736 | held |
| B53 | six small gaps close | six boxes | held |
| B54 | the hand step, the overlay, the export | boxes 2, 3, 1 | held |
| B55 | a script to remember, an overlay ignored with no warning, no way to see the records | `CLAUDE.md:226`; `lnk_load_overrides.R:84` to 107 warns of nothing; `lnk_export_groups.R:17` | held |
| B56 | the first three were in a status section and in no open issue | old `CLAUDE.md` 364, 530; #725's edit history; archive of #713 | **false**: two (finding) |
| B57 | two more that were are #735 | old `CLAUDE.md` 200, 751; #735 | held |
| B58 | decide on the evidence table | as B35 | no claim |
| B59 | two tables ship; #473 closed without it | `lnk_export_groups.R:17`; old `CLAUDE.md` 530; #473 closed 2026-11-17 | held |
| B60 | declare the script as a hook, so a merge fills `next` | as B9 to B11 | held |
| B61 | `CLAUDE.md` drops its hand step | as B14 | held |
| B62 | refuse such an overlay | as B18 | no claim |
| B63 | applied in memory; classify reads both by path, connect the thresholds | `lnk_load_overrides.R:104`; `lnk_pipeline_classify.R:90`, 94; `lnk_pipeline_connect.R:94`, and no method table there | held |
| B64 | the run log records the table in memory | `lnk_log.R:1055` to 1057 | held |
| B65 | no shipped bundle does this | every `overlay:` key in the bundles | held |
| B66 | found in #695's review | archive of #713, `review-round3.md` | held |
| B67 | two more files read by path; the refusal covers four | as B16 | held |
| B68 | two more seen while #695 was reviewed | added to #725 on 2026-12-31 at 04:00 UTC, before #695 closed | held |
| B69 | the default changes | as B25 | no claim |
| B70 | the flag sets only the label; the expected count decides | as B23, B24 | held |
| B71 | no verdict moves | as B23 | held |
| B72 | the research file changes with it | as B27 | held |
| B73 | the example's words; two runs have measured them again | `RUNBOOK.md:4547` to 4548; `build_minutes.csv`, the runs of 2026-11-02 and 2026-11-03 | held |
| B74 | say so, or drop it | batch 80 (5) takes the first | no claim |
| B75 | from the review of #722's merge | #725's edit of 2026-12-31 at 18:01 UTC, after #722 closed | held |
| B76 | the paragraph ends "Nor yet:" | `RUNBOOK.md:2207` | held |
| B77 | the rest of the quote | `RUNBOOK.md:2207` to 2208, word for word | held |
| B78 | #331 closed; the export reads wet's table for such a build; the tuned configs use it | #331 closed 2026-10-16; `lnk_scenario_export.R:1127`, 1520; `lnk_discharge.R:233`; `default_tuned/config.yaml:65` | held |
| B79 | drop it | agrees with batch 80 (5) | no claim |
| B80 | related issues | all four exist | held |
| B81 | date | — | no claim |
| B82 | the pin is v0.68.1 since 2026-12-31, past v0.64.0; fresh keeps the number per group | `DESCRIPTION:45`; #730 closed that day; the earlier single's wording; fresh's 0.64.0 entry and `frs_break.R` at v0.68.1, which number within the table they are given | held |
| B83 | one live join between persisted tables | as B29. The others add the group, join a working or scratch schema of one group, or are the dead map helper | held |
| B84 | batch 80 mends it; this stays open | batch 80 (6), the single | held |
| B85 | what is left is the choice | the single | held |
| B86 | a province-wide build of every schema; read again after move 17's | the single says the same; the number is in every persisted key | held |
| B87 | what the move does | #731, #732, #725 | held |
| B88 | a good run stopped or a bad token passed; random failures | #731's table; #732's body | held |
| B89 | move 56, the link | the link resolves from an issue page; the row reaches `main` with this branch | held |
| B90 | how to start | — | no claim |
| B91 | a phase per batch, one PR | — | no claim |
| B92 | the merge ticks the move | the Moves row's form; round 1 ticked a copy | held |
| B93 | where a larger piece goes | the same rule stands in #537 | no claim |
| B94 | waits on no move | Moves row 56, `waits on` is empty | held |

Copies compared: #736's batch 80 section holds every line of `planning/backlog.md`'s, by script. #725, #203, #735 and the backlog's single for #203 agree with batch 80, apart from B56 against B5. No sentence an earlier round changed was found false.

Private text: the 94 sentences were read for host names, addresses, ports, local paths, credentials and links to private repositories. None found.

94 of 94 sentences read, 2 false
