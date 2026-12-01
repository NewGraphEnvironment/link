# Task: Backlog move 23: Which crossing and lift rules default adopts (#535)

**If we do it:** `default` decides, with a source for each, which measured crossing rules it starts from, and whether bull trout also pass a barrier two salmon or steelhead records sit above. **If we never do:** the rule table and the several-lift mechanism built in 0.93.0 stay unused in `default`, which keeps the province's crossing status and one lift rule per species.

Move 23 of `planning/backlog.md`, batch 32: #341 (which measured crossing rules `default` starts from and their sources, unassessed crossings, POTENTIAL, field assessments as a source) and #520 (adopt or reject a second BT lift rule: two salmon or steelhead records since 1990). It lands before move 17, the provincial builds.

Planned 2026-11-30 from `origin/main` at `ddcbd599` (link 0.98.0, fresh pinned v0.57.0). No plan gate ran in the planning pane: the plan is parked for the coordinator's plan gate, and the forks that are the owner's are under "Open decisions". A Plan review ran before the baseline (`planning/active/review-plan.md`); each phase says what it changed.

**Before Phase 1, the build reads the owner's answers** in the issue body's last `### Answered at the plan gate` subsection, records each under "Decided at the gate" and moves it out of "Open decisions". What that heading still lists is asked before the phase that needs it.

## Decided at the gate

Mechanism, decided while planning (2026-11-30, the planning session); none of these is the owner's fork:

- **One PR carries both members,** and closes #520 and #341. The measurement, the write-up in `research/barrier_rules.md` and whatever rows the decisions produce are one reviewable piece. Field assessments as a rule source is the one part of #341 that is more than this PR (open decision 5).
- **A crossing rule mints no token.** The `acc` spec digests only barrier rules whose outcome can move access (`R/lnk_vocabulary.R`, the `brules$outcome != "barrier"` filter), and the reader accepts only `barrier`. A changed `parameters_barrier_rules.csv` is named by `config_hash` and `log_parameters_barrier_rules`, as 0.93.0 decided. So the umbrella's "one `acc` row" is written only if the BT rule is adopted.
- **An adopted BT rule is a new `acc` token,** `introduced` `next`, and the token `default` resolves to on `origin/main` at that moment (`acc-v8` today) is `retired` `next` (Working Conventions, "A vocabulary row names its release `next`"). Its name is the next free `acc-vN` after `origin/main` is merged in (`acc-v9` today; another branch may take it first). The PR changes no version and its body states `Bump: minor`. `default_tuned`, `default_parent` and `default_minimal` extend `default` and inherit the file (`files:` merges by key), so all four resolve to the new token.
- **The province-wide count needs its own prepare runs.** #520 says the count needs no build because it reads kept working schemas. Province-wide that does not hold: working schemas at 0.93.0 or later exist only for the eleven proof groups, on another host; this host's 115 `working_<wsg>` schemas and its `fresh_default` are the 0.78.2 build (`acc-v5`, before the record rule, one holder per position, and nine added BT cells). So Phase 1 runs prepare's steps up to the lifts at HEAD, per group, into scratch schemas.
- **Measurement writes scratch schemas only:** `w535_<wsg>` (the count; dropped as each group finishes), `zz535` (the collected tables), and for builds `fresh_535_before` / `fresh_535_after` with working prefixes `w535b_` / `w535a_`. `fresh_default` and this host's kept `working_<wsg>` schemas are never written or dropped. (`lnk_pipeline_setup()` also runs `CREATE SCHEMA IF NOT EXISTS fresh`, which changes nothing here.)
- **Under "keep the province's result" the rule file is not touched,** not even its `source` or `notes` cells: the file is in `config_hash`, and a changed hash makes every earlier build read as another bundle to `recompute_readers_check.R` and the export. The sources go in the write-up. If the BT rule is adopted the hash moves anyway, and the `status` row is still left as it is: its `source` names the issue that made the row.
- **Stream width ratio is offered in no option of decision 2.** It is one of the province's five scores, so option (a) already reads it; nothing has measured it as a rule of its own.
- **#341's "Target shape" text** (a rule that blocks a species; conditions on segment attributes and time) moves into `research/barrier_rules.md` as what is not built, naming #201 and #83, when the PR closes #341.
- **Notes name no number from another repository;** a gate or rule decided elsewhere is named in words.

### Owner's answers (#535's body, "Answered at the plan gate, 2026-12-01")

- **1 (a): the second BT rule is decided after the count.** The owner adds: we need to know whether the counting records are salmon or steelhead, and whether the steelhead are adults; and whether steelhead can be told from rainbow trout in these records needs exploring, as it seems unreliable. Phase 2 gains steps for each. The adopt-or-reject answer itself is asked once Phase 2 has its numbers.
- **2 (a):** keep the province's result as the one crossing rule; no file under `inst/extdata/` changes for crossings; the PR closes #341 on the write-up.
- **3 (a):** unassessed crossings keep their modelled type.
- **4 (a):** POTENTIAL stays a status.
- **5 (a):** field assessments split into their own issue, from the draft at the end of this file, filed once the owner has read the draft (listed as owed if not by the PR).
- **6 (a):** upgrade crate to 0.22.0 on this host before the build's test run.

### Owner's answers after the count (2026-12-01, asked in session)

- **The second BT rule: adopt it counting salmon only** (CH;CM;CO;PK;SK, threshold 2, floor 1990-01-01, buffer 20 m, control applied; rule name `salmon`). Steelhead are left out because a juvenile steelhead is not told from a rainbow trout in hand. Measured as the subset of the candidate's lifts resting on two or more salmon records: 102 lifts opening 1,402 km. Phase 4a writes this row, not the candidate's.
- **Decision 5: the field-assessments issue is filed** from the draft below: link#557.

The options as they were put:



**1. The second BT lift rule (#520): when is it decided?**
- (a) **After the count (recommended; it is what the umbrella says).** Phases 1 and 2 measure it province-wide and read the records under each added lift. The build then writes the numbers and its recommendation into #520's body and under this heading, and carries on with Phase 3. If the answer is not in #535's body by the end of Phase 3, it parks (Phase 3's last step). The owner may instead give a condition now ("adopt unless …"), which the build applies without stopping.
- (b) Adopt now, on the principle that a barrier salmon or steelhead pass is one bull trout pass. Phases 1 and 2 still run, as the evidence; Phase 4a follows without a stop.
- (c) Reject now. Phases 1 and 2 still run, so the rejection is recorded with its numbers; Phase 4b follows.

What is known today:
- The candidate's values are steelhead's own rule cell for cell (CH;CM;CO;PK;SK;ST, two records, 1990-01-01, 20 m, control applied), read over the same barriers and records. So the positions it lifts for BT are exactly the positions steelhead's own observation rule lifts, and without it a reach can be open to steelhead and closed to bull trout, whose access gradient is higher (25 % against 20 %).
- A lift row is written at every natural barrier, of any gradient class, in every group, whether or not BT is marked present there. Only a lift at a position that blocks BT (gradient 25 % or more, or a falls) with BT-present water above can move BT's access. The eleven-group measurement (2 added lifts, both in ADMS) counted every class, so even those 2 may move nothing. Phase 1 reports the three counts apart.
- On the 0.78.2 build, 3,687 km in 38 groups are open to a salmon species or steelhead and closed to BT. That build's rules differ (five salmon records, not two) and salmon habitat lifts also produce such reaches, so it is an order of magnitude, not the rule's count.
- Against: the first presence review does not count a salmon record whose nearest blocking barrier below is a falls with at most one other record above it, which is exactly a two-record lift over a falls.

**2. Which crossing rules `default` runs (#341).**
- (a) **Keep the province's result as the one rule (recommended).** A probe of all 19,905 PSCIS assessments in the local load found the province's result is its own five-score protocol: every `BARRIER` is a closed-bottom structure with final score 20 or more (10,330, and 81 since remediated), every `POTENTIAL` 15 to 19 (1,667, and 5), every scored `PASSABLE` 14 or less (865); of the 12,949 scored assessments one falls outside (result `UNKNOWN`, score 34). So it is already measured rules with a source. Outlet drop above 0.6 m or slope times length above 120 are two of the five measurements at the values of a thresholds file retired in 0.93.0, with no other source; in place of the province's result they take 9,429 of the 11,997 assessed barriers and potential barriers out (7,772 of them the province's `BARRIER`) and add 41. No output moves, and the PR closes #341 on the write-up.
- (b) The province's result, but an assessed crossing counts only at final score 20 or more: 1,667 assessed `POTENTIAL` crossings leave.
- (c) The two measured rules in place of the province's result for assessed crossings, which keep the province's result where neither measurement exists: 9,429 leave, 41 join.
- (d) The two measured rules added to the province's result: 41 join.

Counts are from the assessment view, province-wide; built crossings (matched to streams, after the correction files) will differ a little. Under (b) to (d) Phase 3 writes the rows with sources and proves them on ADMS and BULK; mapping codes and the `barriers` table move at the next provincial run, with no token.

**3. Unassessed crossings.** (a) **Keep their modelled type (recommended):** a modelled closed-bottom crossing stays `POTENTIAL` and in the barrier set, an open-bottom one `PASSABLE`. There is nothing else to read on them: `fresh_default.barriers` holds modelled crossings at 489,660 positions, against 10,121 PSCIS. (b) Only assessed crossings and dams count: the mapping code's second token then says nothing about roads nobody has assessed.

**4. POTENTIAL.** (a) **It stays a status (recommended).** For an assessed crossing it is already a condition, the province's: final score 15 to 19. For a modelled crossing or a dam it is the source's own type. (b) It becomes rule rows on the assessment's scores. A score rule reads the original assessment while the status reads the current result, so the 87 crossings scored 15 or more whose current result is `PASSABLE` would return to the barrier set unless each row also tests the status.

Decision 2 (a) implies 3 (a) and 4 (a).

**5. Field assessments of our own as a rule source (#341's last open ask).** (a) **Split it out (recommended):** its own issue naming move 23, drafted at the end of this file, filed once the owner has read the draft, placed nowhere in the backlog file. It needs a table link does not have and a new entry in the rule source registry. (b) Drop it. (c) Build it here, which makes this more than one PR.

**6. crate on this host is 0.21.0; 0.22.0 is released.** (a) **Upgrade before the build's test run (recommended):** link's CI installs crate's main, so local tests then read the contract CI reads. (b) Leave it: no phase here exports, and link's floor is 0.0.2.

## Phase 1: The second BT lift rule, counted province-wide (#520)

Purpose: the count #520 asks for, at HEAD's rules, with the records under every added lift kept. *The review changed:* presence is a column, not an assertion; three counts, not one; a held-barrier table is written per group (the working tables carry no owner); the estimator is defined once with a fixed tolerance; the run is from a frozen worktree; the ADMS build is Phase 4a's "before".

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 535 535-backlog-move-23-which-crossing-and-lift --batch 32` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under "Open decisions" and stop.
- [x] Merge `origin/main`, then `git worktree add --detach <path> <the merge-base with origin/main>`: the frozen tree every Phase 1 run and the "before" build `load_all()` from, so a later commit on the branch cannot change what later groups run. `count.R` is copied into it to run.
- [x] `data-raw/logs/lift_rules_520/count.R <code dir> <config> <out dir> <WSG,...|all> [--jobs=N]`, from `lift_rules_236/measure.R`. Per group, in scratch schema `w535_<wsg>`:
  - `lnk_pipeline_setup()`, then `.lnk_pipeline_prep_load_aux()`, `_prep_observations()`, `_prep_gradient()` (with `classes = .lnk_resolve_classes(NULL, cfg)`) and `_prep_natural()`. They need no `lnk_pipeline_load()` and no `crossings`.
  - `lnk_barrier_overrides()` twice, with the `observations`, `habitat` and `control` arguments exactly as `.lnk_pipeline_prep_overrides()` passes them: once with `.lnk_lift_rules(cfg, loaded)`, once with the candidate row added (#520's: BT, `salmon`, CH;CM;CO;PK;SK;ST, threshold 2, floor 1990-01-01, buffer 20 m, control applied), each with its `evidence` table.
  - A held-barrier table: `gradient_barriers_raw` through `.lnk_sql_gradient_held(…, aoi, lnk_wsg_resolve(cfg, loaded))` with its `gradient_class`, plus every row of `<schema>.falls` (a falls file row is its own group's). A lift is held where one of those rows is on its line within 1 m, which is what `.lnk_sql_override_held()` applies at persist; where a gradient row and a falls both are, both kinds are listed.
  - Copy into `zz535`, with the group code: the held-barrier table, both lift tables, both evidence tables. Mark the group done; drop `w535_<wsg>`.
  - Once, not per group: `zz535.user_definite` from the bundle's `user_barriers_definite` (never lifted, and not in `natural_barriers`), and `zz535.presence`, each group's present species as `lnk_presence(loaded$wsg_species_presence, wsg, groups = .lnk_presence_groups(loaded))` gives them.
  - It skips a group already done, refuses a dirty tree, and writes link's sha, fresh's version, the observations' loaded version and each group's seconds.
- [x] Prove the driver on ADMS and BULK against `lift_rules_236/candidate_default.csv`: ADMS 34 own and 2 added, BULK 200 and 0. Those are working counts over every gradient class, measured at 0.93.0 on another host. Equal, or each difference traced to a named input (the observations load, a presence cell) and written in the README. Then mutate the candidate: threshold 99 adds 0 lifts in ADMS, and threshold 1 adds more than 2.
- [x] Project the province-wide wall time from those two timings before launching. Over 8 h at `--jobs=4`: write the choice under "Open decisions" (a second host, or a stated sample of groups), skip to Phase 3, then park as Phase 3's last step says.
- [x] Run every group `lnk_wsg_resolve()` gives `default` (241 expected; the count is checked, not assumed), detached, with a deadline, logs under `data-raw/logs/lift_rules_520/`. A group that fails is re-run once under a 20 min statement bound, then named. Phase 3's read-only steps can proceed while it runs.
- [x] Count, into `candidate_province.csv` (one row per group) and `added_lifts.csv` (one row per added lift, with the holding group, the barrier's kind and gradient class, and whether BT is present in the holder). Three counts, province-wide and per group:
  1. every lift the candidate adds for BT (what would persist), each position once, at its holder;
  2. of those, the lifts at a position that blocks BT: gradient class 2500 or 3000, or a falls;
  3. of those, the lifts with BT-present water above that nothing else blocks (the km step below gives it).
  Checked in the script: the per-group held counts sum to the distinct positions province-wide; the group count equals `lnk_wsg_resolve()`'s; every added lift's evidence rows are two or more distinct records.
- [x] Stream km the rule opens for BT, one number province-wide and one per group. S_before is every held BT-blocking natural row less BT's own lifts, plus every user-definite barrier; S_after is S_before less the candidate's lifts. Take the distinct FWA segments upstream of any count-2 lift (`fwa_upstream`), kept as `.lnk_pipeline_prep_network()` keeps a segment (`localcode_ltree` not null, `edge_type != 6010`, not under `999`), in groups where BT is present. Added km is the length of those with no S_after barrier downstream; a segment holding the lift counts from the lift's measure up. Report it as network km at FWA-line resolution, an estimate, not habitat.
- [x] Validate the estimator: build ADMS from the frozen worktree with `barrier_copies_386/build.R` (persist schema `fresh_535_before`, working prefix `w535b_`; the run decisions are Phase 4a's block). ADMS's total kept stream km less the km above S_before, with S_before restricted to rows ADMS holds, is within 1 % of BT's `accessible_km` from `lnk_rollup_wsg()` on that build. Outside 1 %: find why before reporting any km.
- [x] `data-raw/logs/lift_rules_520/README.md`: what was measured, where, by which script, and the table of results.

## Phase 2: What the added lifts rest on, written up (#520)

Purpose: #520's second ask, and the decision put to the owner with numbers. *The review changed:* the bcfishpass source is read here, before the question is put; the record table reads the recorded code and the raw records; two identities are replaced by questions that can come out either way.

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 535 535-backlog-move-23-which-crossing-and-lift --batch 32` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under "Open decisions" and stop.
- [x] Read bcfishpass's BT access SQL at the pinned commit (`smnorris/bcfishpass@3bd2824`, `model/01_access/sql/model_access_bt.sql`) and write what it counts toward BT. If it does not count salmon and steelhead records, say so under decision 1: the rule's source is then the owner's to name.
- [x] `added_lifts_records.csv`, for the count-2 lifts: the holding group, the stream's name, the barrier's kind and class, and each counting record's model species, the code it was filed under (`species_code_recorded`), year and source (a join to `bcfishobs.observations` on `observation_key`). Then, per lift: whether any bull trout or char record of any kind sits upstream in the raw `bcfishobs.observations` (BT, DV, `BT/DV`, excluded records, records in groups not marking BT); which of steelhead and the salmon species are marked present where the water opens; and whether a salmon species' own rule, whose list has no ST, also lifts the position.
- [x] Split the count-2 lifts by barrier kind (gradient class, falls) and by record count (exactly two, three or more), because a two-record lift over a falls is the case the first presence review does not count.
- [x] Owner's ask (decision 1): salmon or steelhead. Split the count-2 lifts by what their counting records are: two or more salmon records (the lift holds without steelhead), or resting on steelhead (fewer than two salmon records). Per lift, the counts of each.
- [x] Owner's ask: are the steelhead adults. For every steelhead record counting toward a count-2 lift, its `life_stage` and `activity` and the code it was filed under (`ST`, `SST`, `WST`); how many carry no life stage. Then the lifts that rest on steelhead split by whether two or more of their steelhead records are adults (or spawning), with "unknown" its own class.
- [x] Owner's ask: can steelhead be told from rainbow trout in these records. Explore, not settle: per lift resting on steelhead, RB records at the same site or waterbody and upstream; the steelhead records' sources and survey methods (a juvenile caught by electrofishing is not distinguishable in hand from a rainbow); the known misidentifications in `observation_exclusions.csv` (`data_error` steelhead rows that the bundle excludes as likely rainbow). Province-wide context: the life stage mix of steelhead records against rainbow trout records. Written up in `research/barrier_rules.md` as what the records can and cannot say, beside the recommendation.
- [x] `research/barrier_rules.md`, "Several lift rules per species", revised in place: the three province-wide counts and the km replace the eleven-group one; the header's `Verified`, `Issues` and `Produced by` updated.
- [x] Unless decision 1 was answered (b) or (c): edit #520's body to carry the counts, the read and the build's recommendation, and write the same under "Open decisions". Go on to Phase 3 without waiting.

## Phase 3: Which crossing rules `default` runs (#341)

Purpose: #341's open asks answered with sources, on the owner's answers to decisions 2 to 5. *The review changed:* a branch for a protocol that cannot be read or does not match; (b) to (d) get their own compare script and builds; the province-wide table of built crossings is owed, not built; the park rule.

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 535 535-backlog-move-23-which-crossing-and-lift --batch 32` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under "Open decisions" and stop.
- [x] `data-raw/logs/barrier_rules_535/province.sql` and its README: the planning probe made reproducible on `whse_fish.pscis_assessment_svw`, with the PSCIS load's identity from `provenance.source_artifact`. It reports the result against the final score by structure type; how many assessments carry each measurement; and, per rule set of decision 2, how many assessed crossings leave and join the barrier set. It reproduces the planning numbers in `findings.md`, or names the load that moved.
- [x] Read the province's fish passage assessment protocol itself, not memory: its score table for embedment, outlet drop, stream width ratio, slope and length, and the 0 to 14, 15 to 19, 20 and over classes. Look in the Zotero library first (the Zotero skills); if it is absent, cite the published document and list adding it to the library as owed. Recompute each component score and the final score from the measurements by that table and count the assessments that disagree with the view's. If the document cannot be read, or more than 1 % of scored assessments disagree, stop this phase and return decision 2 to "Open decisions" with what was found.
- [x] Under decision 2 (a): change no file under `inst/extdata/`. Under (b), (c) or (d): the rows in `inst/extdata/configs/default/parameters_barrier_rules.csv` with `date` and `source`; a test that the file loads and selects what the decision says on a fixture; ADMS and BULK built from the frozen worktree with `build.R` (`fresh_535_before`, `w535b_`, working schemas kept); `data-raw/logs/barrier_rules_535/compare.R`, a copy of `barrier_rules_341/compare.R` with the decided rule set against today's, on those two builds; RUNBOOK §2's rules paragraph. No vocabulary row. The province-wide table of built crossings by class is owed at the next provincial run.
- [x] `research/barrier_rules.md`, "Which crossings are human-made barriers", revised in place: what `default` runs and why, the protocol as the source, what the two retired thresholds do province-wide, unassessed crossings, POTENTIAL, where field assessments stand, and #341's target shape as what is not built.
- [x] Edit #341's body to what was decided.
- [x] Decision 5 (a): file the issue from the draft below once the owner has read it, and name it in the PR body. Filed as link#557 (owner, 2026-12-01).
- [x] Re-read #535's `### Answered at the plan gate` and #520. If decision 1 is still unanswered: commit, push, run `/planning-update` (it writes the resume block), keep `zz535` and `fresh_535_before`, report, and stop before Phases 4 and 5.

## Phase 4: Land the BT decision

Purpose: the rule in `default` with its token, or the rejection on the record. One of 4a and 4b runs. *The review changed:* each build has its own working prefix; the proof's diff is a new script; the expected changes include re-cut segments; the provenance, dictionary-test and run-log steps; the token is named when written.

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 535 535-backlog-move-23-which-crossing-and-lift --batch 32` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under "Open decisions" and stop.

### 4a. Adopt

- [x] `inst/extdata/configs/default/parameters_barrier_lifts.csv`: one row, the salmon-only rule (owner, 2026-12-01: CH;CM;CO;PK;SK, not the candidate's ST), with `date`, `source` (what Phase 2 read) and `notes`. Declared under `files:` in `default`'s `config.yaml` as `lift_rules_236/prove.R`'s scratch bundle declared it, with a `provenance:` entry carrying `checksum` and `shape_checksum`, computed as `data-raw/regen_provenance.R`'s `byte_csum()` and `shape_csum()` compute them and written directly (running that script re-dates `rules.yaml`). `lnk_config_verify(lnk_config("default"), strict = TRUE)` passes.
- [x] `inst/extdata/vocabulary.csv`, after merging `origin/main`: the new `acc` row, `introduced` `next`, its `spec` `.lnk_vocabulary_specs(cfg, loaded)[["acc"]]` once the file is declared, its definition saying what moved; the token `default` resolved to before, `retired` `next`. `lnk_vocabulary_resolve()` gives the new token for `default`, `default_tuned`, `default_parent` and `default_minimal`, `acc-bcfp-6` for `bcfishpass`, and still refuses `default_extrabreaks` and `default_rearbreaks`.
- [x] Tests: `test-lnk_vocabulary.R` (two lines) and `test-lnk_log.R` (one) name the new token; `test-dictionaries.R`'s comment that no shipped bundle declares the lifts table is corrected and `parameters_barrier_lifts` joins its declaring-bundle loop; a test that `default` declares the rule and `.lnk_lift_rules()` returns BT's `salmon` beside `own`. Full `devtools::test()`.
- [x] RUNBOOK §5 ("Several lift rules per species") and §7's rules table, which both say no shipped bundle declares one; `research/barrier_rules.md` says the rule is adopted, from which release, on what counts.
- [x] Proof build. Run decisions, stated in the README before launch: config `default`; persist schemas `fresh_535_before` (the frozen worktree; ADMS is already there) and `fresh_535_after` (a worktree at the branch head); working prefixes `w535b_` and `w535a_`; groups ADMS and up to five more holding the most added km, with any group a chosen lift opens water in across a boundary, and no downstream closure; `mapping_code = TRUE`, `habitat_gate = FALSE`, `cleanup_working = FALSE`, dams as `build.R` passes them. Built with `barrier_copies_386/build.R`, one build after the other because of database load, not because they share anything.
- [x] `data-raw/logs/lift_rules_520/proof/diff.R`, written for this move (`barrier_copies_386/diff.R`'s categories are that move's). Expected, per persisted table and group: BT's lifts and evidence gain rows, each added evidence row carrying `lift_rule` `salmon`; no lift is lost; BT's access, habitat and mapping codes move above the count-2 lifts; segments are re-cut where an added lift removes a BT cut or exposes the BT barriers above it; on a segment identical in both builds (line, start, length) no other species' value moves; re-cut segments are listed with per-species km before and after. BT `accessible_km` after less before, from `lnk_rollup_wsg()`, is within 1 % of Phase 1's estimate restricted to the proof groups' barriers. `fresh_535_after.log_parameters_barrier_lifts` holds one row per `config_hash`.

### 4b. Reject

- [ ] (Not run: the rule was adopted, 4a.) `research/barrier_rules.md` records the rejection with the province-wide counts, the read of the records and the owner's reason. No lift file and no token is written.
- [ ] (Not run: 4a.) Edit #520's body to the decision.

## Phase 5: Close out

- [x] If `R/` or `inst/` changed: a `NEWS.md` bullet under a `# link (development version)` heading (HEAD has none), and `Bump: minor` (a token) or `Bump: patch` in the PR body. Otherwise no `Bump:` line.
- [x] Edit #535's body to what landed.
- [x] `/code-check branch` (six rounds, ended on round 5's enumeration; `review-verdict.md`), `/planning-archive`, `/gh-pr-push`; the PR body carries `Closes #520` and `Closes #341`.

## Owed at the end (reported, done after merge)

- [ ] After the merge: drop `zz535`, `fresh_535_before`, `fresh_535_after`, every `w535*` schema and the two worktrees; a catalog query shows none remain. Never a `working_<wsg>` schema.
- [ ] Every `default`-family group re-models at the next provincial run (to the new token if the rule is adopted), after the pre-run gate runs again (`inst/extdata/` changed under 4a, or under decision 2 (b) to (d)); then `streams_parent` is rebuilt (`streams_parent_build.R --verify`).
- [ ] Under 4a: the merging session runs `data-raw/vocabulary_version_fill.R <version>` at the release and stages `vocabulary.csv` with the release commit.
- [ ] Under 4a: BT accessible km the rule opens province-wide, read from that provincial run against the estimate here.
- [ ] (Not owed: decision 2 was (a).) Under decision 2 (b) to (d): the province-wide table of built crossings by class, from that run.
- [x] The protocol document added to the Zotero library, if Phase 3 found it absent. (Not owed: it is there, `moe2011Fieldassessment`.)
- [x] (Filed as #557, owner 2026-12-01.) Decision 5 (a), if the owner has not read the draft by the merge: the field-assessments issue is filed from the archived draft.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **The count:** the driver reproduces the eleven-group measurement on ADMS and BULK or explains each difference; a threshold-99 candidate adds nothing and a threshold-1 candidate adds more; the per-group held counts sum to the distinct positions; the group count equals `lnk_wsg_resolve()`'s.
- **The km estimate:** within 1 % of `lnk_rollup_wsg()`'s BT `accessible_km` on the ADMS build; under 4a, within 1 % of the proof build's measured difference.
- **The crossing numbers:** `province.sql` reproduces the planning probe; the protocol's table, read from the document, recomputes the view's scores on at least 99 % of scored assessments.
- **An adopted rule:** `lnk_config_verify(strict = TRUE)` passes; `lnk_vocabulary_resolve()` gives the new token for the four `default`-family bundles and `acc-bcfp-6` for `bcfishpass`; the proof's diff holds as Phase 4a lists it; `devtools::test()` passes and `lintr::lint_package()` adds no lint against `origin/main`.
- **Nothing adopted:** `git diff origin/main -- inst/extdata R` is empty.

## Draft issue: field assessments as a barrier-rule source (decision 5 (a))

**Title:** A barrier rule can read our own field assessments of a crossing

**If we do it:** a bundle's `parameters_barrier_rules.csv` can count a crossing as a human-made barrier, or not, on what our own crews measured there, beside the province's assessment. **If we never do:** a rule reads only the crossing row and the province's PSCIS assessment, so a crossing we have assessed and the province has not yet published is ruled on its modelled type.

Split from move 23 (#535), which settled what `default` runs on the sources that exist (#341). Placed in no move.

- **A table to read.** link holds no field-assessment table. Decide what it is (a link-owned table loaded from our submissions, or the observations table #542 asks for, widened), its key to a crossing (`stream_crossing_id` where one exists, else a modelled crossing id or a position), and how a row is told from the province's once it is published.
- **A source in the registry.** `.lnk_barrier_rule_sources` (`R/lnk_barrier_rules.R`) takes one more entry: table, alias, join, derived columns. A row reading it must be scoped so a crossing with no field assessment reads NULL and matches only `is_null`, as the PSCIS source is.
- **Which wins.** Where both the province and we have assessed a crossing, say in the rules, not in code, which is read.
- **Proof.** A fixture crossing ruled differently by a field row, in the four barrier sets; a bundle declaring no such rule reproduces today.
