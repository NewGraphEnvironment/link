# Plan review of #625 (backlog sweep 2026-12-15), 2026-12-15

Blockers raised: 1
Owner forks: 0

A Plan agent reviewed `task_plan.md`, `findings.md` and the drafted edits against `planning/backlog.md`,
#623's body and the code batch 56 reads. Each finding was probed before it was folded in.

1. **Blocker: "no open move touches `research/`" was false.** Batch 25 (move 17) touches
   `research/study_area_run.md` and batch 54 (move 40) `research/bcfp_table_map.md`. Confirmed by grep;
   the conclusion holds (no open move names either of batch 56's files, and `lanes` reads move 42 `FREE`).
   **Folded:** reworded in the gate decisions, the batch section and the umbrella body.
2. **Gap: the re-read list left out code where stale claims live.** `data-raw/snapshot_bcfp_lib.sh`
   (`cabd_load()`), `data-raw/artifact_record.R`, `data-raw/fwapg_load_capture.sh` and
   `R/lnk_preflight_vintage.R` all exist. **Folded:** named as read-only in the batch, the Order row and the
   umbrella body; the Touches line is unchanged, since the build edits none of them.
3. **Acceptance: "the research check reads `OK`" passes on a re-date alone.** **Folded:** the seven stale
   statements, (a) to (g), are listed in the batch's text and its Done-when requires each corrected. Each
   probed: `R/lnk_stamp.R:140`, `R/lnk_log.R:363`, `R/lnk_artifact.R:36-38`, the wrapper and the vintage gate
   present, `obstacles_sp` absent from `R/lnk_pipeline_break.R`, the fork compares.
4. **Assumption: the `bcfp_pin_source` wording implied the file lacked it.** It names it; only
   `bcfp_date_completed` is new. **Folded:** reworded in the `**Verified:**` paragraph and the report.
5. **Assumption: the bcfishobs 404 was explained backwards.** The fork's default branch is `master`, its
   upstream's `main`; the compare reads identical. **Folded:** `findings.md` corrected, and the batch gives
   the build the compare form.
6. **Ordering: move 42's row sat below move 40, which waits on move 38; the ranking said "the file's
   order" yet ranked 40 above 41.** **Folded:** the row goes below move 41's, and the ranking's lead-in
   says it ranks by what each move unblocks.

Checked and correct by the review: the Moves and Order rows' seven cells, the batch section's carry line,
the `**Verified:**` paragraph's place, the Touches line's paths (no false clash), the placed count (30), no
missed closure, and no other repo's issue number or private name in the new text.

## Files the plan names

planning/backlog.md
research/upstream_input_provenance.md
research/README.md
R/lnk_stamp.R
R/lnk_log.R
R/lnk_artifact.R
R/lnk_preflight_vintage.R
data-raw/snapshot_bcfp.sh
data-raw/snapshot_bcfp_lib.sh
data-raw/artifact_record.R
data-raw/fwapg_load_capture.sh
