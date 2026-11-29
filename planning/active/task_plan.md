# Task: Backlog move 24: The research files (#536)

**If we do it:** every research file reads as a current verdict with a Verified date, so a later
session does not re-derive it. **If we never do:** 22 files stay flagged: logs grown inside them, no
date, or past their age.

Batch 33: #508 (consolidate the files that have grown into logs) and #509 (re-verify and date the files
with no `**Verified:**` line), plus the files past their age that the 2026-11-29 backlog check adds.

## Decided at the gate

No plan gate ran in this pane: parked for the coordinator's plan gate. These are mechanism decisions
made by the planning session (2026-11-29), for the gate and the builder to read.

- **All 22 flagged files are in the plan** (measured at 67e164ae; table in `findings.md`).
  `species_presence.md` is named by neither member but is a living file over the word limit, so it is
  consolidated with #508's six.
- **A topic file too big for one topic is split into new topic files.** No file is renamed or deleted.
  `habitat_thresholds.md` (15,515 words, limit 3,000) splits into seven (map in Phase 2; the review showed
  a three-way split cannot fit).
- **The build is written for one PR and one expected flag**; both are open decisions 1 and 2 below.
- **No re-modelling and no re-scoring.** A claim is checked by reading code, configs, committed logs
  and, read-only, the local database. A measured number keeps its own date and producer; the
  `**Verified:**` line says what was checked and what was not re-run.
- **`data-raw/rule_flexibility_demo.R` is never run here.** It persists a variant model of BABL into
  the default bundle's persist schema on the local database, replacing that group's rows.
- **No edit under `R/`, `inst/`, `tests/`, `man/` or to `NEWS.md` history.** `R/` and `inst/extdata/` void the
  pre-run gate record, and an edit to a bundle's `config.yaml` moves `config_hash`. So a section or
  statement those files cite stays findable under its path (rule 4 below).
- **Historical records are not rewritten.** The one permitted edit to a file marked historical, besides
  its header, is restating a private-repo or ssh-alias line (rule 5).
- **A historical file the move names gets a `**Verified:**` line that says only what it checked** (its
  historical status and the successor pointer), added above its `Date opened` line. #509 asks for the
  line, and the backlog check asks for the two aged records. The check ages them again in 60 days.

## Open decisions

Raised by the Plan review as the owner's. Each has the option the plan is written for.

1. **One pull request, or split?** The move covers about 20 files and 75,000 words on a model sized for
   documentation. (a, recommended) one PR, one commit per file, as planned; (b) this PR carries
   everything but the habitat evidence (Phase 2's `habitat_thresholds.md` split), which is filed as its
   own issue naming move 24, as the move's body allows.
2. **Which flags may remain?** (a, recommended) `provincial_parity_2026_05_11.md` stays flagged
   `sections` (a historical record, not rewritten), and a file outside this plan that ages past 60 days
   before the merge is listed in the PR, not re-dated; (b) also strip the issue numbers from that
   record's headings, and re-verify whatever has aged.
3. **Facts about field scope, model scope and funders come from sources outside this repo.**
   (a, recommended) leave the published facts as dated, mark them not re-checked, add nothing new, and
   name no private repo; (b) re-check them against those sources and publish the revised facts here.
4. **File the draft issue** in `findings.md` (the research check ages historical records) in the skills
   repository? (a, recommended) yes, after the owner reads it; (b) no. It changes nothing in this build.

## Rules every phase follows

0. Run every R check from the worktree root against the tree (`pkgload::load_all()`, `LNK_LOAD=loadall`):
   the installed link on the planning machine was 0.78.1 against the tree's 0.95.1. Wherever a step names
   `$T`, it is the published skills tree: resolve it with `soul_published_tree`, as the planning skills do
   (their "Base directory" line gives the checkout), and set it in the same call, since shell state does not persist.
1. **Header** under the H1 (two files open with a status section above their H1, `bcfp_table_map.md` and
   `bcfp_compare_mapping_code.md`: the H1 moves to line 1), one line (wrapped is fine), new date first, because the check reads the first
   ISO date after `**Verified:**`: `**Verified:** <date> · **Issues:** … · **Produced by:** …`.
2. **Verify before dating.** For each file, a claim ledger in `findings.md`: claim → what it was checked
   against (`file:line`, query, log path) → held / corrected / deleted / not checkable. A file gets no
   date until its ledger is complete, with at least one row per heading of the old file and a list of what
   was deleted and why. The `**Verified:**` line names what was not checked or re-run; a file whose claims
   mostly could not be checked gets no date (report it in the PR). A `**Verified:**` line over unread claims is the failure this move
   exists to end.
3. **Consolidate:** state what is known now; delete what is superseded (git keeps it); "until #N, X" only
   where a reader needs it; no section headed by an issue number (the check allows at most two); under
   3,000 prose words. Keep every number's unit, date and producer.
4. **Citations survive.** Before editing a file, run the citation scan (`findings.md`). A heading someone
   cites keeps its text, less any `(#N)`. Where a cited section moves to another file, the old file keeps a
   short "Moved topics" table (old heading → file), and the citation is updated where the citing file is
   `CLAUDE.md`, `RUNBOOK.md`, `research/` or a `data-raw/` README. Citations in `R/`, `inst/`, `tests/`,
   `data-raw/` scripts and `NEWS.md` are left as written; what they cite must still be findable from the
   file they name.
5. **Public repo.** Research files, `planning/` (the ledger included), NEWS and the PR body: text revised or
   added names no private file path, carries no private repo name, link or `name#N`, no ssh host
   alias and no address. Where a file already points at one, restate it in words.
   Run `bash "$T/skills/_shared/private_refs.sh" . origin/main HEAD` before the PR.
6. A file whose subject no longer exists gets `**Status:** HISTORICAL`, naming the file that now carries
   its finding (#509's third criterion: the subject no longer exists). A file whose subject still exists
   stays living, with its old numbers dated. Marked historical only on evidence in its ledger, not to avoid
   reading it.

## Phase 1: Baseline

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 536 536-backlog-move-24-the-research-files --batch 33` (any line but `FREE`: stop, write it under `## Open decisions`)
- [ ] `git merge origin/main`; re-run `research_check.sh` and update the baseline table in `findings.md`
      (moves 19 to 23 were open beside this one and may have edited `research/` or `RUNBOOK.md`)
- [ ] Save the citation scan's output (every file → cited heading) to `findings.md`
- [ ] List citations of a *statement* or a numbered section, not only headings: grep `RUNBOOK.md`,
      `CLAUDE.md`, `R`, `inst`, `tests`, `data-raw` (every `README.md` under it) for each research file name,
      with and without `research/`, and `grep -rnE "§ ?[0-9]|section [0-9]"` (start from findings.md,
      "Content that is cited")
- [ ] Add to the citation scan's `targets` every new file of Phase 2 and `rule_flexibility`,
      `dimensions_audit`, `bcfp_view_column_coding`, `provincial_run_runbook`,
      `study_area_scope_and_funders`; the saved pre-edit output is what Phase 5 compares against

## Phase 2: Habitat evidence (#508, and the aged files)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 536 536-backlog-move-24-the-research-files --batch 33`
- [ ] Split `habitat_thresholds.md` by this map (source words by the check's count; limit 3,000 each,
      aim 2,800; if one cannot fit without dropping current knowledge, split it once more by topic):

      | file | takes these sections | source words |
      |---|---|---:|
      | `habitat_thresholds.md` | CH/BT verdict, Chinook, Bull trout, FISS site evidence, Biases, "Moved topics" | ~2,100 |
      | `habitat_scoring.md` | Method; "Scoring design" (step 5's pre-registration and #302's, each dated, with its operator calls); step 5 results | ~2,350 plus #302's floor rule |
      | `habitat_discharge.md` | MAD values in force: #302 verdict, `default`'s converted minima, "MAD on wet's discharge" with its plain-language summary | ~2,600 |
      | `habitat_discharge_scoring.md` | #302 candidates, method, literature, FISS sites, results (the design text moves to `habitat_scoring.md`) | ~1,950 |
      | `habitat_discharge_models.md` | "`cw` against `mad`" (design condensed, results), the main-stem fill and its re-score, wet's Build B | ~3,650, condense |
      | `habitat_rearing_rules.md` | wetland floor, through-wetland lines and the near-river test, order-1 exception | ~1,400 |
      | `habitat_rearing_km.md` | lake and wetland rearing connected to spawning, lake connection lines, "One meaning of `rearing_km`" | ~1,700 |

- [ ] State one verdict table per file for the values in force, checked against
      `inst/extdata/configs/{default,default_tuned}/` (`parameters_habitat_thresholds.csv`,
      `parameters_fresh.csv`, `dimensions.csv`, `rules.yaml`)
- [ ] Keep what is cited, reachable from `habitat_thresholds.md` through its "Moved topics" table: the
      "Scoring design" `data-raw/habitat_variants_score.R` applies (it implements both floors,
      `--floor=found|expected`, so neither pre-registration is merged into the other or rewritten, and the
      #302 underpowered-first-step rule stays), the evidence for every value changed *or kept*
      (`default_tuned`'s README and `config.yaml`, `test-lnk_config.R`), the "three later changes" to the
      method (`query_habitat_thresholds_obs.R`), "MAD on wet's discharge", "`cw` against `mad`"
      (`data-raw/habitat_score/README.md`), "Follow-up: spawn gradient minimum design" (a citation of
      `default_vs_bcfishpass.md` inside this file)
- [ ] `habitat_validation.md`: re-verify against `R/lnk_habitat_validate*.R` and its driver; the baseline
      numbers keep their 2026-09 date; fold its two issue-headed sections into current statements
- [ ] `species_pooling.md`: re-verify against `species_pooling.csv`, `R/lnk_species_pooling.R`,
      `.lnk_observation_species_map()` (the record rule since 0.84.0 and 0.91.0 postdates the file:
      check every statement about which pipeline reads pooling); keep the Skeena DV figures (86 % and
      85 %) that `species_pooling.csv` cites
- [ ] `species_presence.md`: under 3,000 words, "The first review" and "Measures before a record counts"
      headings kept; re-verify counts against the committed tracker, overlay and logs

## Phase 3: Parity and method (#508 and #509)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 536 536-backlog-move-24-the-research-files --batch 33`
- [ ] `bcfishpass_parity.md`: fold the three "What moved at vX" sections into current statements and the
      History table; keep "Crossings, and habitat upstream of each crossing" and "Re-scoring"; check the
      re-scoring commands against `study_area_run.sh` and `parity_crosssection.R`
- [ ] `bcfp_segmentation_parity.md`: under 3,000 words; keep the heading "Measured since #326"
      (`bcfp_divergence_taxonomy.yml` and `CLAUDE.md` cite it) and no other issue heading beyond one more;
      check the break sources against `R/lnk_pipeline_prepare.R` and `R/lnk_pipeline_break.R`
- [ ] `bcfishpass_comparison.md`: becomes how the comparison is made today (`lnk_compare_rollup()`,
      `lnk_compare_run()`, predicates, tiers and codes); delete retracted results, `tar_make()` history and
      per-WSG tables that `bcfishpass_parity.md` replaced, with a pointer saying per-group results are there now; keep
      "falls in break_order" findable, and what the bundle READMEs cite it for: DEAD as the end-to-end test
      of the `barriers_definite_control` filter, the pipeline DAG (checked against `data-raw/_targets.R`, or
      said to be retired) and the variant results' whereabouts
- [ ] `bcfp_compare_mapping_code.md`: becomes how `streams_mapping_code` is compared and diagnosed today
      (`lnk_compare_mapping_code()`, the mapping-code rules CSV of 0.95.0, the diagnostic steps, the
      match convention); delete the learnings log and retired scripts
- [ ] `bcfishpass_methodology.md`, `bcfp_table_map.md`, `bcfp_view_column_coding.md`: verify each claim
      against code, bundle CSVs and (read-only) the local `bcfishpass` view; keep the `ON CONFLICT DO
      NOTHING` dedup description (`R/lnk_crossings_union.R` cites it)
- [ ] `default_vs_bcfishpass.md`: verify each departure against the `default` and `bcfishpass` bundles;
      per-WSG result tables either keep their date and bundle version or go; keep section numbers and
      subjects (§4 is cited by `default/config.yaml`, three bundle READMEs and
      `dictionary_parameters_fresh.csv`; §6 by `bcfp_segmentation_parity.md`), the "Follow-up: spawn
      gradient minimum design" heading, and fix its own dangling "§9"
- [ ] `accessible_km_divergence.md` and `dimensions_audit.md`: ledger first; where the defect or audit is
      closed (`gradient_barriers_minimal`, `rear_stream_in_waterbody`), mark historical, name the file that
      carries the finding, and keep the ruled-out list and the figure link

## Phase 4: Runs and scope (#508, #509, and the aged records)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 536 536-backlog-move-24-the-research-files --batch 33`
- [ ] `study_area_run.md`: under 3,000 words as the current runner (command, phases, recompute, gates,
      packing, gotchas that still hold, checked against `data-raw/study_area_*.sh` and `.R`); the per-run
      sections become one runs table (date, run_uid, config, hosts, minutes, verdict, evidence prefix) plus
      the few facts that still guide a run; keep the heading "How hosts are packed"; give "Hosts against
      wall clock" and "Equal packing was right" (bold bullets today) and each cited per-run heading (2026-11-03,
      `default_minimal`, 2026-10-23, 2026-10-17) a "Moved topics" row; keep the relayed-then-direct network
      path fact `RUNBOOK.md` cites; do not duplicate `RUNBOOK.md` §8d, point to it
- [ ] `provincial_run_runbook.md`: it describes a retired dispatch path (0.89.0); expect HISTORICAL with
      the pointer to `RUNBOOK.md` §8d and `study_area_run.md` (if a manual step it describes is still in
      use, it stays living), keeping "Known measurement asymmetries" if a citer uses it, and restating the
      private-repo and ssh-alias lines (rule 5)
- [ ] `study_area_scope_and_funders.md`: check closure and modelable counts read-only on the local fwapg;
      field scope, model scope and funders follow open decision 3; restate the private paths in words
- [ ] `study_areas.md`, in `data-raw/study_area_buckets.R`'s `--write` block: check each `wr()` sentence
      against the script and correct it ("equal by default" speeds and the component-atom prose predate the
      learned speed state and `--atom=group`); add the header line so it dates the numbers without claiming
      the prose was re-read on a later run (`**Verified:** <run date> (numbers regenerated; prose checked
      <literal date of this build>) · **Issues:** … · **Produced by:** this script, link and fresh
      versions`); drop the "edited by hand" note
- [ ] Regenerate from the worktree root:
      `focal=$(Rscript -e 'cat(fresh::frs_wsg_outlets()$watershed_group_code, sep=",")')` (246 codes), then
      `LNK_LOAD=loadall Rscript data-raw/study_area_buckets.R --config=default --hosts=4 --focal="$focal" --speeds-state= --host-names=m4,cloud,cloud,cloud --write`.
      Its queries on the local fwapg are reads. Expect the diff to change more than the header: a `Weights:`
      line the committed file lacks, prose paragraphs, host labels and possibly the assignment. Explain each
      in the ledger. This run is the test of the generator (no `testthat` file sources it)
- [ ] `rule_flexibility.md`: no re-run (Decided); replace its "How to reproduce" block, which tells a reader
      to run the demo, with a warning that the demo writes into the local `fresh` persist schema. Check the
      mechanism claims by building each variant's rules with `lnk_rules_build()` under `load_all()` to a
      tempfile (no database). Its two placeholders are consumed, so `rule_flexibility_render.R` stops and
      the file is edited by hand. The mechanism still exists, so keep it living with dated BABL numbers
      unless the ledger shows another file now carries it
- [ ] `post_compact_provincial_handoff.md` and `run_record_2026_08_31_cypher_pilots.md`: check each
      successor pointer holds, add the `**Verified:**` line (Decided); no other edit

## Phase 5: Index, citations, final checks

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 536 536-backlog-move-24-the-research-files --batch 33`
- [ ] `git merge origin/main`; resolve any `research/` or `RUNBOOK.md` change from a sibling move into the
      current statements
- [ ] `research/README.md`: rows for the new files, historical files moved under run records, the header
      paragraph matching the header rules now in force
- [ ] Update citations in `CLAUDE.md` (above the soul conventions marker only), `RUNBOOK.md`, `research/`,
      `data-raw/habitat_score/README.md` to files and headings that moved
- [ ] `research_check.sh`: every planned and new file `OK` except `provincial_parity_2026_05_11.md`
      (`sections`; open decision 2). A file outside the plan that has aged (`upstream_input_provenance.md`
      after 2026-12-12, then `access_columns.md`, `recompute_cost.md`, …) is listed in the PR, not re-dated
- [ ] Every living file this move touched has `**Verified:**`, `**Issues:**` and `**Produced by:**` under its
      H1, `grep -r 'Verification:\*\* none yet' research/` is empty, and each has its ledger and
      deleted-content list in `findings.md`
- [ ] Every relative link in `research/` resolves, anchors included (the split breaks
      `habitat_thresholds.md`'s `#...` header links: check each anchor against the target's headings); every
      backticked repo path in a non-historical research file exists or is said to be retired
- [ ] Citation scan: every citation in the **Phase 1 saved list** (not a fresh scan alone) still resolves in
      the named file or its "Moved topics" table, `NEWS.md`'s excepted; the numbered sections too
- [ ] `private_refs.sh` (rule 5) adds none
- [ ] `git diff --name-only origin/main...HEAD` shows nothing under `R/`, `inst/`, `tests/`, `man/`, and no
      `data-raw/` script but `study_area_buckets.R`
- [ ] NEWS bullet under the development heading (no version change); PR body carries `Bump: patch`,
      `Closes #536`, `Closes #508`, `Closes #509`, and the one expected flag

## Validation

- [ ] Tests pass (`test-lnk_config.R`, `test-dictionaries.R`, `test-lnk_parity_annotate.R`, which reads the
      taxonomy file in `research/`, and `test-study_area_packing.R`)
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

**Verification of the prose.** The check script only counts words, headings and dates. The proof that a
file is current is its ledger in `findings.md`; the branch review gets the ledger and is asked to probe a
sample of "held" claims per file against the cited source, and to look for current knowledge deleted in
consolidation (`git diff` of each consolidated file read against the old file).
