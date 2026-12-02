# Code-check round 6 (link#546 / #551): closing check on round 5's corrections

## Checklist read

- `code-check.md`, H3 "A guard's scope, escape hatches, and remedies", prose in full (table rows skipped).
- The round 5 fix diff (`round5_fix.diff`), and the branch diff `7e254fd8...HEAD` grepped for every remaining copy of the four facts.
- Ground truth: `R/lnk_wsg_downstream_check.R` (`lnk_wsg_downstream_check()` body 535-617, `.lnk_wsg_run_unread()`, `.lnk_wsg_line_added()`, `.lnk_wsg_check_added()` 890-921); `data-raw/wsg_recompute_one.R` 139, 216-305; `data-raw/study_area_run.sh` 25-38, 200-211, 705-712, 829-845, 1017-1029; `data-raw/study_area_finish.sh` 921-937, 1121-1129; `data-raw/study_area_hosts.sh` 665-684; `data-raw/study_area_lines.sh` 1-30, 64-76; `data-raw/study_area_lines_check.R` 10-25; `RUNBOOK.md` 2442-2466, 3560-3572; `research/study_area_run.md` 20, 34; `NEWS.md` 5; `tests/testthat/test-study_area_hosts.R` 515-546.
- Measured (read-only, against the local fwapg): which modelled groups drain through a group the config does not model, under `default` and `bcfishpass`.
- Mutation: the banner block removed from `study_area_hosts.sh` in a detached worktree (removed after).
- index, diff and changed files read from file

## Rows

Facts: (1) when an added group is recorded unchecked; (2) why/how an added group is recomputed with `--recompute-only`; (3) what NEWS says about added groups' checks; (4) when one level is enough / an empty-schema closure run passes.

| # | location | fact | verdict | source of truth |
|---|---|---|---|---|
| 1 | NEWS.md:5 (changed) | 1, 3 | holds (no operator note set; with `LNK_GUARD_DOWNSTREAM_NOTE` every group takes the full check with override, which the RUNBOOK and recompute comment say) | `wsg_recompute_one.R:247-258`; R:895-919 |
| 2 | R:803-807 roxygen `.lnk_wsg_line_added` (changed) | 4 | **wrong under `bcfishpass`** (Finding 1) | R:557, 596 (`unloaded` over the drainage path, any group) |
| 3 | R:740-743 roxygen `.lnk_wsg_run_unread` | 1 | holds | R:757, 890-919 |
| 4 | R:870-885 roxygen `.lnk_wsg_check_added` | 1 | holds | R:895-919 |
| 5 | R:910-912 override reason string | 1 | holds (written only after `inside` is empty) | R:897-906 |
| 6 | RUNBOOK.md:2444-2447 (changed) | 4 | **wrong under `bcfishpass`** (Finding 1) | as row 2 |
| 7 | RUNBOOK.md:2453-2459 | 1 | holds | R:895-919; `wsg_recompute_one.R:247-258, 293-296` |
| 8 | RUNBOOK.md:3568-3570 (changed) | 2 | holds (bare run: `LNK_LINE_ADDED` unset, full check) | `wsg_recompute_one.R:247-258`; `study_area_run.sh:837, 1021-1029` |
| 9 | study_area_finish.sh:1124-1125 comment (changed) | 2 | holds | as row 8 |
| 10 | study_area_finish.sh:1126-1129 hint | 2 | holds | `study_area_run.sh:1017-1029` |
| 11 | study_area_finish.sh:921-927 comment | 1 | holds | `wsg_recompute_one.R:263` (prints `downstream check override`) |
| 12 | study_area_hosts.sh:678-683 comment and banner (changed) | 2 | holds | as row 8 |
| 13 | study_area_lines.sh:16-18 (changed context) | 1 | holds | R:895-919 |
| 14 | study_area_lines.sh:18-19 (changed) | 4 | **wrong under `bcfishpass`** (Finding 1) | R:780 (`run_unread` keeps every `wsgs_unloaded`) |
| 15 | study_area_lines.sh:64-66 `line_added_write` comment | 1 | **wrong** (Finding 2) | R:895 (a passing check returns `pass`) |
| 16 | study_area_lines_check.R:16-18, 71 | 1 | holds | R:890-919 |
| 17 | study_area_run.sh:34-38 header | 1 | holds | R:895-919 |
| 18 | study_area_run.sh:207-211 usage | 2 | holds | `study_area_run.sh:1017-1029` |
| 19 | study_area_run.sh:1018-1020 comment | 2 | **wrong** (Finding 3) | R:895; `wsg_recompute_one.R:254-258` |
| 20 | study_area_run.sh:1780, 1958 | 1, 2 | holds | R:890-919 |
| 21 | study_area_verify.sql:788-792 (changed) | 1 | holds | R:897-919 |
| 22 | wsg_recompute_one.R:238-244 comment | 1 | holds | 247-258 |
| 23 | research/study_area_run.md:20 (changed) | 1 | holds | R:895-919 |
| 24 | research/study_area_run.md:34 (changed) | 1 | holds | R:895-919 |
| 25 | research/study_area_run.md:34 (changed) | 4 | **wrong under `bcfishpass`** (Finding 1) | as row 2 |
| 26 | CLAUDE.md status (#551), lines 8, 13 | 1 | holds | R:895-919 |
| 27 | test-study_area_hosts.R:533-545 (changed) | banner test | holds: with the banner block removed both `expect_match` calls fail (2 failures); unmutated file 50 pass, 0 fail; "narrow check (link#546)" appears in no other line the test sources | `study_area_hosts.sh:680-683` |

## Findings

- **[severity: fragile]** R/lnk_wsg_downstream_check.R:803, RUNBOOK.md:2445, data-raw/study_area_lines.sh:19, research/study_area_run.md:34 — the condition round 5 added ("on a database holding every modelled group's FWA") is not sufficient. `lnk_wsg_downstream_check()` refuses on `wsgs_unloaded`, computed over every group on the drainage path (R:548-557), modelled or not, and `.lnk_wsg_run_unread()` keeps every such group (R:780), as does `.lnk_wsg_check_added()` for a closure group's recompute. Measured read-only on the local fwapg: under `default` no modelled group drains through an unmodelled one (5 unmodelled, 0 hits), so the sentence holds there; under `bcfishpass` 29 groups are unmodelled and 14 modelled groups drain through them (FROG, GATA, TURN and UKEC through LKEC; FONT, LMUS, MMUS, UMUS, LPRO, MPRO, UPRO and USIK through LFRT and MFRT, some also UFRT and LSIK; UEUT and UNRS through LNRS and LEUT). A `bcfishpass` closure run of one of those on a database holding every modelled group's FWA but not the unmodelled downstream group's fails `lines_check` and every closure group's post-condition. Fix: state the condition as the code reads it, e.g. "a database holding the FWA of every modelled group and of every group the run's groups drain through" (or "every group's FWA").
  - **Rule:** `code-check.md`, "A guard's scope, escape hatches, and remedies" (a compression that dropped a condition; execute the claim against each source, here each config); `code-check.md`, "A proxy is not the property" (modelled groups stand in for the drainage path's groups).
- **[severity: fragile]** data-raw/study_area_lines.sh:65-66 — `line_added_write`'s comment says the file is written "so --recompute-only knows which groups it recomputes unchecked". That is fact (1) in the form round 5 removed elsewhere: an added group whose check passes is checked (`.lnk_wsg_check_added()` returns `pass` unchanged, R:895; `run_unchecked_report`'s own comment, finish.sh:921-924, says so). Fix: "knows which groups take the narrow check". Round 5's row 54 checked the function's mechanics, not this clause.
  - **Rule:** `code-check.md`, "A guard's scope, escape hatches, and remedies" (enumerate every restatement; a copy one place over survives the fix).
- **[severity: fragile]** data-raw/study_area_run.sh:1019-1020 — "without it an added group's recompute would run the full check and fail". "and fail" is the unsupported quantifier round 4 removed as "by construction": an added group whose line rule reads only run groups (KITL in a TSAY run, by the branch's own `pick.csv`) passes the full check. Fix: "would run the full check, which can refuse it". Round 5's row 61 checked the refusal mechanics, not this clause.
  - **Rule:** `code-check.md`, "A guard's scope, escape hatches, and remedies" (a sentence that gained a quantifier is unsupported until checked; enumerate every restatement).
