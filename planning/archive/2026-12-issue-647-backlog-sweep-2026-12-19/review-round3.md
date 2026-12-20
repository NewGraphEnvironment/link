# Code-check round 3, #647's backlog pass

## Checklist read

- code-check-python.md: in full (nothing in it applies: the diff holds no Python).
- code-check.md: the prose of every H3 under `## Mechanisms` (the `|` table rows skipped), read closest: "A proxy is not the property", "A guard's scope, escape hatches, and remedies" (compression and claim enumeration), "Written data outlives the fix" (enumerate every artifact quoting a changed fact), "One fact derived twice"; none of the 16 `## Rules that stand alone` headings, nor the Security or Spreadsheets headings (the diff names none of their tools or shapes).
- code-check-r.md: no heading read (all unread; the diff is markdown and an issue body, no R).
- code-check-shell.md: no heading read (all unread; the only shell is the resume block copied from the skill's template).
- code-check-spatial.md: no heading read (all unread; none applies).
- Index, diff and changed files read from file.

What was checked (read-only; parser verbs on a scratch copy of `planning/backlog.md` only, no `tick` or `unwait`):

- `git fetch`; PR #648 is open, head `55dd7a17` on `638-backlog-move-44-a-crossing-rule-scenario`, merge base `2ad13844` (main's tip). Its body says Closes #638 and #630, and that #631 (batch 59) stays open as its own PR, so its merge ticks move 44 (batch 59 deferred) and frees move 47. It adds `inst/extdata/configs/default_tuned_xing/` (`extends: default_tuned`, line 15) and touches no hashed file of `default` or `default_tuned`; its `lnk_scenario_export.R` change adds `mapping_code_barrier` and leaves `.lnk_export_bundle()` and `.lnk_export_model()` alone.
- Move 44's evidence `data-raw/logs/crossing_rule_630/measure/log.csv` on that branch: every `default_tuned` and `default_tuned_xing` build at `link_sha` `62271aba`, `link_dirty` FALSE; no commit after `62271aba` touches `inst/extdata/configs/`; its archive README and PR body record the trial published (`default`, `default_tuned`, the scenario, BULK and MORR).
- `origin/main` `R/lnk_log.R`: `.lnk_config_hash()` digests every file `.lnk_config_files()` lists, which includes `file.path(chain, "config.yaml")` for the whole extends chain; the bundle README is not in it.
- `origin/main` `R/lnk_scenario_export.R`: a moved hash gives `reason = "bundle has changed since the build (now …)"` with no files (line 634) and `model` NA (`.lnk_export_model()`, line 1421); nothing there stops. Other readers of a moved hash (`data-raw/recompute_readers_check.R:141`, `data-raw/barriers_seed.R:154`, `R/lnk_downstream.R:455`) are not described by the diff, and the diff's "read as another bundle" covers them.
- Extends: on `origin/main` no `config.yaml` says `extends: default_tuned`; on move 44's branch only `default_tuned_xing` does.
- Parser on the scratch copy: `list` reads move 44 `waits on` `—`, move 47 `44`; `next` prints `/planning-init #638`; `free` lists #638, #644, #645; `lanes` (with `BACKLOG_ROOT` at the checkout) prints `FREE` for 47 against 15, 17, 25, 44, 45, 46, the ordered 17/45 clash and the unordered 44/45 clash; `unplaced` over every open issue names only #647.
- Issue and PR numbers: #638 (move 44), #648 (its PR), #641, #647, #650 (move 47), #631, #630 all as the text uses them. No comment on #638, #641, #647 or #650 restates the wait.
- Privacy: the added lines and #650's body name no host, port, tunnel, env file, bucket, private repository or client.

## Clean

No issues found.

The mechanism behind rounds 1 and 2: claims about another move and another function were written from a stand-in instead of the artifact at write time (move 44's state from the plan review's earlier probe of `origin/main`; the export's behaviour from a paraphrase, "refuses"; the hash's reach from the one bundle in view, `default_tuned`), and each correction then landed in some copies of the fact and not others (backlog.md, task_plan.md, progress.md, #650). The enumeration below re-reads every copy against the branch and the code.

## Enumeration

Every sentence in the diff's added backlog lines, the planning files (review records excluded) and #650's body stating (a) move 44's state, (b) the 44/47 wait, (c) what a `default_tuned/config.yaml` edit does to a `config_hash`, (d) what the export or another reader does with a moved hash, (e) which bundles extend `default_tuned`.

| # | where | claim (summarised) | kind | verdict | evidence |
|---|---|---|---|---|---|
| 1 | backlog.md:236-237 | `.lnk_config_hash()` hashes every `config.yaml` on the extends chain byte for byte, so an edit moves the hash of `default_tuned` and every bundle extending it, and no output token | c | true | `.lnk_config_files()` lists `file.path(chain, "config.yaml")`, digested by file; tokens come from vocabulary specs, which a description or comment edit does not reach |
| 2 | backlog.md:238 | no bundle extends `default_tuned` on `origin/main`; move 44 adds `default_tuned_xing`, built on BULK and MORR, published as a trial, PR #648 open | a, e | true | `git grep extends:` on both refs; #648 open; archive README and PR body |
| 3 | backlog.md:238 | no test pins its hash | c | true | round 1 and 2 checks; #648 test plan says other bundles' `config_hash` unchanged |
| 4 | backlog.md:245 | one umbrella filed, for move 47, which waits on move 44 | b | true | Moves row 47 `waits on` 44 |
| 5 | backlog.md Moves row 44 | move 44 `waits on` `—` | b | true | parser `list` |
| 6 | backlog.md Moves row 47 | move 47 `waits on` 44 | b | true | parser `list`; `next` prints #638 |
| 7 | backlog.md Order row 62 | one `config_hash` move fixes all three, after move 44's builds of a child of the bundle merge | b, c | true | only `config.yaml` is hashed of the three; wait is 47 on 44 |
| 8 | backlog.md:1374 (batch 62) | the edit moves the hash of `default_tuned` and every bundle extending it, `default_tuned_xing` once move 44 merges; README not hashed | c, e | true | as 1; `default_tuned_xing` only on #648's branch |
| 9 | backlog.md:1374 | earlier builds of both, move 44's trial included, read as another bundle until re-modelled | d | true | builds logged at `b8a70079…` and `55b69d4b…`, which an edit to `default_tuned/config.yaml` moves |
| 10 | backlog.md:1374 | the export still ships their habitat, without `config/` files, model NA | d | true | `R/lnk_scenario_export.R:631-636`, `:1416-1428` on main; #648 leaves both |
| 11 | backlog.md:1375 | move 47 waits on move 44 (PR #648, open), which adds `default_tuned_xing`, has built BULK and MORR under both and published a trial | a, b, e | true | as 2; `log.csv` rows for both configs |
| 12 | backlog.md:1375 | so that PR merges as built, its builds recorded at the hash its own tree carries; this move's hash change follows it | b, c | true | builds at `62271aba`, no later config commit on the branch |
| 13 | task_plan.md:14 | corrected: move 47 waits on 44, 44 on nothing; 44 had built, published, opened #648 before this pass committed; its builds hold `default_tuned`'s current hash; the "As planned" text is labelled historical | a, b | true | #648 opened before 9b958fc2 (round 1); no hashed file of `default`/`default_tuned` changed on the branch |
| 14 | task_plan.md:14 ("As planned") | the export writes a bundle copy only while the hash matches the build's | d | true (historical, and accurate) | `.lnk_export_bundle()` |
| 15 | task_plan.md:29-30 (report table) | 47 waits on 44; 44 `—`, the reverse noted as corrected | b | true | parser `list` |
| 16 | task_plan.md:33 | Why here "after move 44's builds of a child of the bundle merge" | b | true | as 7 |
| 17 | task_plan.md:33 | hash of `default_tuned` and every extending bundle, `default_tuned_xing` once 44 merges; README not hashed | c, e | true | as 8 |
| 18 | task_plan.md:33 | earlier builds read as another bundle; export ships habitat without `config/`, model NA | d | true | as 9, 10 |
| 19 | task_plan.md:33 | no bundle extends `default_tuned` on `origin/main` (move 44 adds one, hence the wait); no test pins its hash | e, b | true | as 2, 3 |
| 20 | task_plan.md:35 | move 47 ranked first, "once move 44 merges" | b | true | as 6 |
| 21 | task_plan.md:37 | move 47 waits on 44 (PR #648, open), which adds `default_tuned_xing`, built and published BULK and MORR, merges as built at its tree's hash | a, b, e | true | as 11, 12 |
| 22 | task_plan.md:56 (#650 copy, Why here) | same as 21 | a, b, e | true | as 11, 12 |
| 23 | task_plan.md:60 (#650 copy, Decided) | same hash, extends and export statements as 8 to 10 | c, d, e | true | as 8 to 10 |
| 24 | task_plan.md:72 | `waits on` set to 44, first written the other way, corrected at round 1 | b | true | as 6 |
| 25 | findings.md:54 | the plan probed move 44 as parked; it had built, published, opened #648 | a | true | as 2 |
| 26 | progress.md:84 | `next` printed #644 while 44 waited on 47; after round 1 it prints #638 | b | true | parser `next` on the scratch copy prints `/planning-init #638` |
| 27 | #650 body, Why here | move 47 waits on move 44 (PR #648, open), which adds `default_tuned_xing`, built and published BULK and MORR, merges as built at its tree's hash | a, b, e | true | as 11, 12 |
| 28 | #650 body, Decided at the gate | hash of `default_tuned` and every extending bundle, `default_tuned_xing` once 44 merges; README not hashed | c, e | true | as 8 |
| 29 | #650 body, Decided at the gate | earlier builds of both, the trial included, read as another bundle; export ships habitat without `config/`, model NA; no output token moves | d, c | true | as 9, 10, 1 |
