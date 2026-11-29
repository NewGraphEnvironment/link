# Task: Backlog move 22: How vocabulary rows name a version, and kokanee and six presence cells in default (#534)

**If we do it:** token releases follow the rule that the merge cuts the version, then `default` models kokanee again and the presence review's last cells are decided, under one `acc` row. **If we never do:** every token release keeps bumping in its PR and two parallel ones collide on the version; kokanee stays paused with 138 review rows pending, and six cells stay as written.

Members: #523 (batch 30), #516 and #515 (batch 31). It lands before move 17 (#502), so its `acc` row does not make the provincial builds stale.

## Decided at the gate

No plan gate ran in this pane (2026-11-29): this park was dispatched by a running coordinator, so its gate is the coordinator's plan gate at the resume, and the owner's answers to the open decisions below reach the build through the issue body. A Plan review ran before the baseline (`review-plan.md`); what it changed is marked "(review)". Decided in the plan (mechanism):

- **One PR for the move, batch 30 first.** Moves land as one PR each (`planning/backlog.md`); the review's proposal to land batch 30 alone was declined (review S1): batch 30 is one PR's work only together with its first use, and under decision 1 (a) this PR's own release is the first fill, which exercises it. Batch 30 decides how `acc-v9`'s `introduced` cell and `acc-v8`'s `retired` cell are written, so Phase 1 lands before Phase 4 writes them.
- **How option (a) works, if chosen (review B2, G1, G2):** the fill is an internal function in `R/lnk_vocabulary.R` (`.lnk_vocabulary_fill(path, version)`), touching only `introduced` and `retired`, so its tests run under `R CMD check` (`data-raw/` is build-ignored); `data-raw/vocabulary_version_fill.R` is a thin wrapper. At the merge it runs in the release tree after `/gh-pr-merge` step 7 has the new version, `inst/extdata/vocabulary.csv` is staged with the release commit (step 8 stages only `NEWS.md DESCRIPTION` today), and only when a version is cut: a development-NEWS merge leaves `next` for the next release. The reader accepts only a version or `next` in both columns (a typo in `retired` would otherwise retire a token silently, `R/lnk_vocabulary.R:304`). The append-only check lets `next` become a version and refuses the reverse, saying "merge main". The soul issue asks for this hook and links the open soul issue that tracks the merge-cuts-the-version rule.
- **Only the `acc` axis moves under decision 2 (a)** (review A2): the cut spec's record-rule digest sets every presence column to `t` before hashing (`R/lnk_observation_records.R:264-273`), the cut spec carries no species list, and gradient classes are not per species. One `acc-v9` serves `default`, `default_tuned`, `default_parent` and `default_minimal` (all `extends: default`); `cut-full-top-5`, `cut-min-2`, `grad-seg`, `grad-parent-2`, the flow tokens and `bcfishpass`'s `acc-bcfp-6` stay. Under 2 (b) a pooling row moves the cut digest: `cut-full-top-6` for `default`, `default_tuned`, `default_parent`.
- **Kokanee comes back the way rainbow trout did in #501:** a record rule, the review rows decided, then `species_modelled.csv`, measured on three states (paused, unpaused on today's presence, shipped) on scratch schemas on this host's local fwapg. The middle state's `acc` spec has no row, so that worktree alone appends a temporary row, as `data-raw/logs/rb_return_501/build.sh` did, with `LNK_GUARD_DOWNSTREAM=warn` (review G6).
- **Every changed cell is an overlay row**, never an edit to the bcfishpass copy (it has no `ko` column; the overlay adds it). A decision that agrees with the cell as written has no overlay row; removing CARP's KO deletes its existing overlay row (review O3).
- **Set KO to `t` before the presence re-run** (review O1), so `cells.csv` and the stories describe the state that ships. The KO row in `species_modelled.csv` clears `reason` and `date`, `issue` naming #516 (review O2).
- **The presence check is re-run** into `data-raw/logs/presence_check_534/` with `--evidence=data-raw/logs/presence_check_402/evidence --seed-tracker` (review G5). It reads `fresh_default.barriers` on this host, so it sees #479's barrier changes only if that schema was rebuilt at 0.93.0 or later: check `fresh_default.log`'s `link_version` and `token_cut` first and say which (review A1). The re-run is still owed for the record vintage and the tracker refresh.
- **Option (a) fixes version collisions, not `acc-vN` name collisions** (review A3): move 23 also mints an `acc` row, and the backlog's 22 then 23 order is what keeps two `acc-v9` rows apart.
- **"Provincial Fish Ranges - Watersheds" is not independent of the records** (its codes 1, 2 and 8 are overwritten from them, `research/species_presence.md:98`): say so wherever it is cited. Zotero is read through `/zotero-api`'s web route.
- **Each batch phase opens with the member re-check.**

## Open decisions

1. **#523: how a vocabulary row names its version.** Recommended (a).
   - (a) A row carries `next` in `introduced` or `retired` until its release, and the release writes the cut version into every `next` (mechanics above). `/gh-pr-merge` has no repo hook today: a soul issue asks for one, and until it lands the merging session runs the fill by hand, as link's `CLAUDE.md` will say. The PR changes no version and states `Bump: minor`.
   - (b) Keep link's exception (the PR bumps `DESCRIPTION` and the rows name that version), and record link in the shared release convention as a repo where the branch bumps. Two parallel token releases still collide.
   - (c) Drop the versions from the rows and read them from git history. `retired` cannot go (`lnk_vocabulary_resolve()` reads it to tell live from retired), so it becomes a state, and the installed package no longer says when a token was introduced.
2. **#516: which records count as kokanee.** Recommended (a).
   - (a) Records coded `KO` only, under #402's counting rule (at least one record dated 1950 or later; releases and excluded records out). No `species_pooling.csv` row, so only the `acc` token moves.
   - (b) Also lake-resident sockeye records (`SK`) above a barrier no sockeye passes. `species_pooling.csv` scopes a row by region, sub-region or group, not by position, so this is a new mechanism, filed as its own issue; under (b) the cut token moves too.
   - And (review): **are `KO` records in known sockeye lakes with anadromous access kokanee, or mislabelled juvenile sockeye?** 37 of the 137 groups hold such records, and 10 of those have no record above a barrier. Recommended: count them (kokanee and sockeye share those lakes), and decide the 10 one by one under decision 3.
3. **#516: how the 138 rows are decided.** On `presence_check_501`'s measures (recomputed on the re-run), the rule first proposed here (add KO where a counting record is in a lake or on two or more sites; keep absent where every record sits on a stream with no lake above) adds 132 of the 137 `absent_recorded` rows, and its keep-absent arm settles none: all 15 groups with a record above a barrier with no lake above it also have lake records and two or more sites. That leaves DRIR, MCGR, OSPK, PARA and STUR (one record, one site, no lake) and CARP (`present_unsupported`: a test value, no KO record). So in effect it is "KO present everywhere a KO record counts, but five", taking KO from 4 groups to about 135. Choose:
   - (a) That rule, with the five and CARP decided one by one. Recommended, if the owner accepts KO in about 135 groups.
   - (b) Present only where a lake record sits above a barrier a sockeye cannot pass (resident by place).
   - (c) Exclude groups whose only lake records are in known sockeye lakes.
   - (d) A minimum rearing-lake area (`research/species_presence.md:88` leaves it to the operator).
   - Not addressed by any of these: native against introduced kokanee (Williston, stocked interior lakes), while #515 decides its cells by native range. Say whether introduced populations count.
4. **#515: the six cells.** The build reads McPhail (2007) and "Provincial Fish Ranges - Watersheds" and proposes a decision per cell with its source; the owner confirms each before it lands. Today: CRYL RB, UFRT RB, TUTR RB and TURN ST read absent; CLRH CT and DUNC CT read present. Whether the owner's DUNC snorkel sighting can be recorded as an observation is the owner's call.

## Phase 1: Batch 30, how vocabulary rows name a version (#523)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 534 534-backlog-move-22-how-vocabulary-rows-name --batch 30` (`T` from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [ ] Read the owner's answers in the issue body's last `### Answered at the plan gate` subsection; record them under "Decided at the gate" and take them out of `## Open decisions` (the last one out takes the heading).
- [ ] Under (a):
  - [ ] Tests first (`tests/testthat/test-lnk_vocabulary.R`): `introduced` and `retired` accept a version or `next` and refuse anything else (the invariant regex `:17` and the `package_version()` ordering `:21-22` skip `next`); the append-only check (`:54-63`) lets `next` become a version in either column and refuses a version becoming `next`, saying "merge main"; `retired = "next"` reads as retired in the resolver; `.lnk_vocabulary_fill()` fills only those two columns, is byte-identical with no `next`, keeps the quoting, and refuses a malformed version.
  - [ ] `.lnk_vocabulary_read_path()` checks both columns; `.lnk_vocabulary_fill()`; `data-raw/vocabulary_version_fill.R` as its wrapper; roxygen of `lnk_vocabulary_read()` (`R/lnk_vocabulary.R:34-35`), `man/lnk_vocabulary_read.Rd` regenerated.
  - [ ] The rule in a current `CLAUDE.md` section (fill at the release in the release tree, stage `vocabulary.csv`, no `next` in the release commit or tag); the old bullets at `CLAUDE.md:414` and `:393` sit in dated status blocks, so each gets a line saying it is superseded. RUNBOOK §6b, "Output vocabulary" (`:1118` names the release that ships it), and the PR body text in `data-raw/sync_bcfishpass_csvs.R:368-369` ("with a version bump") say the same.
  - [ ] File the soul issue for the release hook (`/gh-pr-merge` step 7 runs a repo's fill once the version is cut, step 8 stages its files), linking the open soul issue on that rule; our repo, so filed, its draft shown in the report.
- [ ] Under (b): the `CLAUDE.md` bullet kept and moved to a current section as the exception; the shared convention's line drafted as a soul issue beside the open one on that rule.
- [ ] Under (c): `introduced` dropped and `retired` a state; reader, resolver tests, roxygen, RUNBOOK and `research/output_vocabulary.md` follow; a helper reads introduction and retirement from `git log` for the docs.
- [ ] Restore the old reader and the old append-only check against each new test and see it fail (the old reader already accepts `next` in `introduced`; what goes red is the format check and the append-only rule).
- [ ] `/code-check`, commit with the boxes ticked.

## Phase 2: Batch 31, which records count as kokanee and the 138 rows (#516)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 534 534-backlog-move-22-how-vocabulary-rows-name --batch 31`. On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [ ] Read the owner's answers to decisions 2 and 3.
- [ ] `species_modelled.csv`: KO `t`, `reason` and `date` cleared, `issue` #516 (before the re-run).
- [ ] Check `fresh_default.log` on this host (`link_version`, `token_cut`) and say whether the re-run sees #479's barriers.
- [ ] Re-run `data-raw/wsg_species_presence_check.R --evidence=data-raw/logs/presence_check_402/evidence --seed-tracker` into `data-raw/logs/presence_check_534/`; compare KO's flags and measures with `presence_check_501/`, and recompute decision 3's counts on the new measures.
- [ ] Write the record rule: `species_pooling.csv` rows only under decision 2 (b).
- [ ] Decide the 138 KO rows in `wsg_species_presence_review.csv` (decision, reviewer, date, the story opening on the reason) by the agreed rule; each changed cell a row of `overrides/wsg_species_presence_overlay.csv` with its reason and #516; CARP's existing row deleted if it is removed.
- [ ] Provenance checksums in `inst/extdata/configs/default/config.yaml` for `species_modelled.csv` and the overlay (and `species_pooling.csv` under 2 (b)), written directly, as #501 did, since `regen_provenance.R` re-dates `rules.yaml`.
- [ ] Tests: `test-dictionaries.R`; the pinned presence digest in `test-lnk_csv_sync.R:66-78`; a KO cell read through `lnk_load_overrides()`.
- [ ] `/code-check`, commit.

## Phase 3: Batch 31, six cells from the literature (#515)

- [ ] Read McPhail (2007) through `/zotero-api` and `/lit-search` (rainbow trout on the Liard side and in the Yukon headwaters, steelhead in the Turnagain, cutthroat in the Duncan and CLRH), and "Provincial Fish Ranges - Watersheds" (BC Data Catalogue, noting it is not independent of the records); record what each says, with page, in `research/species_presence.md`.
- [ ] Propose a decision per cell with its source; take the owner's answer (decision 4) before writing it.
- [ ] Write the six rows in the review tracker, and an overlay row for each cell the decision leaves unlike bcfishpass's copy; checksums again.
- [ ] `/code-check`, commit.

## Phase 4: kokanee modelled, and the `acc` row

- [ ] `vocabulary.csv`: `acc-v9` (as `acc-v8`, with KO modelled and the presence decisions of #516 and #515), written as Phase 1 decided; `acc-v8` retired. Confirm with `lnk_vocabulary_resolve()` that only `acc` moved on the four `default`-family configs and nothing on `bcfishpass`.
- [ ] Tests that name the pause or the token (review B1): `test-lnk_vocabulary.R:373-379` (makes its own pause, `cfg$species <- setdiff(cfg$species, "KO")`), `:94-107` (each config's tokens); `test-lnk_config.R:620-640` (KO paused, the `paused: +KO` print); `test-lnk_pipeline_species.R:121-133` (KOTL's KO left out); `test-lnk_log.R:745` (`acc-v8`).
- [ ] Docs that say KO is paused (review G4): the example at `R/lnk_pipeline_species.R:58-62` and its man page; RUNBOOK §7, "Pausing a species" (`:1759`, `:1769`); `research/species_paused.md`; `research/output_vocabulary.md`'s token table.
- [ ] Three-state builds on scratch schemas (paused, unpaused on today's presence, shipped) on KOTL, NATR, ADMS, a group the decisions add KO to with salmon present, and one with no salmon cell in the copy (UARL, UPCE, REVL, ELKR, DUNC or FINL: there KO's 15 % class stands alone and the cuts move most). Segments, access and habitat move only for KO and where KO's classes stand alone; KO's lifts counted; the groups whose cuts move province-wide counted from the tables, as #501 did. Evidence and README in `data-raw/logs/ko_return_534/`.
- [ ] Presence check re-run after: no pending row left in the tracker, #515's six included; the flags before and after.
- [ ] `/code-check`, commit.

## Phase 5: records and release

- [ ] `research/species_presence.md`, "The third review"; the `CLAUDE.md` status block; NEWS bullet (under (a) beneath a development heading `# link (development version)`, since NEWS opens at `# link 0.95.1`); `Bump: minor` in the PR body (under (b), the bump in the PR).
- [ ] Full suite, `R CMD check`, lintr per file against `origin/main`.

## Owed at the end (reported, done after merge)

- [ ] Under decision 1 (a): at this release, fill `next` in the release tree, stage `vocabulary.csv` with the release commit, and check the tag holds no `next`, unless the soul hook has landed.
- [ ] Run the pre-run gate again before the next provincial run (`inst/extdata/` and `R/` changed).
- [ ] Every `default` group re-models at move 17's provincial run to `acc-v9`; rebuild `streams_parent` after.
- [ ] Drop the scratch schemas the three-state builds made.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Batch 30 is proved by its new tests going red against the old reader's missing format check and the old append-only rule. Batch 31 is proved by: all four `default`-family configs resolving to `acc-v9` with cut, grad and flow unchanged; `bcfishpass` unchanged; `lnk_config("default")$species_paused` empty; no pending row in the tracker; the three-state builds (only KO and KO-only cuts move); and, after the merge, a release commit and tag holding no `next`.
