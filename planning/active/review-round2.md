# Code-check round 2, #647's backlog pass

## Checklist read

- code-check-python.md: in full (nothing in it applies: the diff holds no Python).
- code-check.md: the prose of every H3 under `## Mechanisms` (the `|` table rows skipped), read closest: "A guard's scope, escape hatches, and remedies" (compression and claim enumeration), "A proxy is not the property", "Written data outlives the fix" (enumerate every artifact quoting a changed fact), "One fact derived twice"; none of the `## Rules that stand alone`, Security or Spreadsheets headings (the diff names none of their tools or shapes).
- code-check-r.md: no heading read (all of its headings unread; the diff is markdown and an issue body, no R).
- code-check-shell.md: no heading read (all unread; the only shell is the resume block copied from the skill's template).
- code-check-spatial.md: no heading read (all unread; none applies).
- Index, diff and changed files read from file.

What was checked (read-only; parser verbs on scratch copies only):

- `git fetch`; PR #648 is open on `638-backlog-move-44-a-crossing-rule-scenario`, adds `inst/extdata/configs/default_tuned_xing/` and touches none of batch 62's three files; neither xing's `config.yaml`/`README.md` nor the branch's tests repeat the "tuned on fwapg" claim or pin a config hash.
- #650's body as edited, #641, #647, #638 open with matching titles.
- Parser (`BACKLOG_ROOT` set to the checkout): `list` reads move 44 `waits on` `—`, move 47 `44`; `next` prints `#638`; `lanes` prints `FREE 44 47`, `FREE 45 47`, `FREE 46 47`, 47 FREE against 15, 17, 25, and the one existing unordered clash 44/45; `tick #638 <PR 648 url>` on a copy ticks batches 58, 59, after which `free` lists `#650`; `unplaced` over all 32 open issues names only #647.
- `R/lnk_scenario_export.R` on `origin/main`: a build whose `config_hash` differs from today's bundle is exported without the bundle's `config/` files (`reason = "bundle has changed since the build"`, line 634) and with `model` NA (`.lnk_export_model()`, line 1421); nothing there refuses it.
- Privacy: the added backlog lines and #650 name no host, port, tunnel, env file, private repository or client.

## Findings

- **[severity: fragile]** #650 body, "Why here" line ("since its export refuses a bundle whose hash moved since the build"); the same word in `planning/active/task_plan.md:37` and `:56` (the umbrella copy) — Round-1-changed text. The export does not refuse such a build: `.lnk_scenario_export()` writes its habitat and drops only the bundle's `config/` files ("bundle has changed since the build", `R/lnk_scenario_export.R:634`) and reads its model as NA (`:1421`). `planning/backlog.md:1379` says it correctly ("writes a bundle copy only while the hash matches"). The umbrella is what move 47's `/planning-init` reads first, so its session plans around a refusal that does not exist, the stated reason for the wait.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/backlog.md:1374-1380` (batch 62's consequence sentence and "so move 44 merges first and this move's hash change follows it"), and #650's "Why here" — Round-1-changed text. `.lnk_config_hash()` hashes every `config.yaml` on the extends chain, so move 47's edit to `default_tuned/config.yaml` moves `default_tuned_xing`'s `config_hash` too, whichever order the two merge in. After move 47, move 44's BULK and MORR builds under `default_tuned_xing` (and under `default_tuned`) and the published trial read as another bundle: a re-export or re-publish ships them without `config/` files. The wait only keeps the hash still while #648 is open; it does not spare those builds. Batch 62 lists only "earlier `default_tuned` builds read as another bundle", so move 47's session will record `config_hash` moving for `default_tuned` alone (NEWS, CLAUDE.md status) and not name the child bundle or the trial builds #648 records, which the "so" in the batch implies the ordering protects.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/active/task_plan.md:28-30` (the report's move table: move 44 `waits on` "47 (was —)"), `:35` ("move 44 now waits on it"), `:37` ("move 44's `waits on` becomes 47"), `:56` (umbrella copy: "move 44 waits on this move"), `:72` (the ticked step "move 44's `waits on` set to 47"), and `planning/active/progress.md:84` ("`next` prints move 45 (#644), since move 44 now waits on 47") — Only the decision bullet (`task_plan.md:14`) was corrected in round 1; the rest of the report and the progress entry still state the reversed wait, and `next` now prints `#638`, not `#644`. `/planning-archive` writes the archive README, and `/gh-pr-push` the PR body, from these files, so the PR and archive would publish the wrong dependency direction unless corrected (a one-line "corrected at round 1" note beside each, or a correction of the progress entry, would do).
  - **Rule:** code-check.md "Written data outlives the fix"

planning/active/review-round2.md
