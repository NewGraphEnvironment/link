# Findings — Backlog move 29: Kokanee back in `default`, and eleven salmon and steelhead presence cells (#553)

## Issue context

**If we do it:** `default` models kokanee again, on a presence column sourced from its records, and the presence review's last 138 rows are decided. **If we never do:** kokanee stays paused in `default`, with no access, habitat or mapping code anywhere.

Backlog move 29 in `planning/backlog.md`, open: the knowledge repository's literature review telling kokanee from sockeye records, which it waited on (owner, 2026-11-29, at move 22's gate), merged on 2026-12-06 (merge commit 16d874fb; its `research/kokanee_sockeye.md` offers a kokanee presence rule in link's own fields). It still waits on moves 33, 34 and 35, which edit its files. Run `/planning-init <this issue>` once they are done. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 29.

## Batch 38: Kokanee back in `default`

**Why here:** one record rule, one overlay, one `acc` row, as rainbow trout's return was (move 16).
**Touches:** `inst/extdata/configs/default/species_modelled.csv`, `inst/extdata/configs/default/species_pooling.csv`, `inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv`, `inst/extdata/configs/default/wsg_species_presence_review.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/dictionary_species_pooling.csv`, `R/lnk_observation_records.R`, `R/lnk_pipeline_species.R`, `R/lnk_presence_measures.R`, `tests/testthat/test-lnk_config.R`, `tests/testthat/test-lnk_vocabulary.R`, `inst/extdata/vocabulary.csv`, `RUNBOOK.md`, `research/species_presence.md`
**Decided at the gate:** the four questions in #516's body, informed by the review's rule (126 of the 137 pending `absent_recorded` rows present, 11 undecided, counted at link 0.95.1; the 138th pending row, CARP, `present_unsupported`, is outside its count); the review leaves two choices to link (sockeye records above a barrier, question 1b; introduced kokanee, question 4), and those, the 11 undecided groups and CARP are the owner's. Waits on moves 12, 23, 26, 27, 28, 31, 32, 33, 34 and 35, which edit its files (31 and 32 added by the 2026-12-03 pass, #570; 33, 34 and 35 by the 2026-12-04 pass, #579); all but 33, 34 and 35 are done.

| issue | title |
|---|---|
| #516 | Bring kokanee back to default: source its presence column, decide its 138 review rows |



## Batch 49: Eleven salmon and steelhead presence cells from the literature

Joined by the 2026-12-11 backlog pass (#597): filed by move 35 at the owner's answer to its plan gate, it edits the same presence overlay, review tracker and `acc` row as batch 38, so one new `acc` row pays for both.

**Why here:** the same presence overlay, review tracker and `acc` row as batch 38.
**Touches:** `inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv`, `inst/extdata/configs/default/wsg_species_presence_review.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/vocabulary.csv`, `research/species_presence.md`, a new `data-raw/logs/presence_literature_590/`
**Decided at the gate:** each cell's call from a source (native, stray or introduced, and whether the records show a population); whether McPhail (2007), not in the library, is got first.

| issue | title |
|---|---|
| #590 | Settle eleven salmon and steelhead presence cells from the literature (Okanagan, Similkameen, Yukon, Mackenzie) |



## Exploration (2026-12-11)

- Members #516 and #590 both read `FREE` at the start; #553 was claimed by `/backlog-dispatch` for this session.
- `species_modelled.csv` pauses only KO in `default` (reason, 2026-11-01, #432); `default_tuned`, `default_minimal`, `default_parent` and `default_mad` inherit it through `extends: default`.
- KO's `parameters_fresh` row: access gradient 0.15, observation species `KO` only; `dimensions.csv` residence `resident`; KO is in no presence group (`presence_groups.csv`).
- The overlay holds four test-value `ko,t` rows (CARP, KOTL, NATR, PARS; reason "#106"). The tracker holds 138 pending KO rows: 137 `absent_recorded`, CARP `present_unsupported`.
- The eleven #590 cells are tracker rows decided `keep` on 2026-11-01, stories saying "left unmarked until the literature review" or "strays at most (not checked against a source)".
- Knowledge's rule (`research/kokanee_sockeye.md`, 16d874fb) reads `n_lake_records`, `n_known_sockeye_lake`, `n_above_barrier`, `n_ko_no_lake`, `n_counting` from link's `presence_check_501/measures.csv` (link 0.95.1). `R/lnk_presence_measures.R:443` computes `n_ko_no_lake`. A later check exists: `data-raw/logs/presence_check_542/` (2026-12-04).
- Token pins on `acc-v9`: `tests/testthat/test-lnk_vocabulary.R:270,274`, `tests/testthat/test-lnk_log.R:745`.
- Text saying `default` pauses KO: `RUNBOOK.md:1948`, `R/lnk_pipeline_species.R:58` (example), `tests/testthat/test-lnk_config.R:714-734`.
- `research/species_presence.md` is 3,594 words.
- m4's disk had 16 GB free on 2026-12-11 (`df -h ~`).

## Errors Encountered

| Error | Resolution |
|-------|------------|
| m4's `fresh-db` wedged (2026-12-11/12): Docker could not exec into it ("OCI runtime exec failed … setns"), Postgres took a TCP connection and never answered, `docker restart` could not kill it | Owner chose a Docker restart (2026-12-12). The VM process was stopped, every Docker process ended and Docker Desktop reopened; `fresh-db` and `fresh-db-rebuild` (no restart policy) started by hand; recovery replayed nothing; both healthy at 15:45 UTC |
