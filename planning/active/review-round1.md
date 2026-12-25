# Code check, round 1: `default_tuned_parent` and the two guard scripts (#540)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of every H3 under `## Mechanisms` (14), table rows skipped, plus "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it". 18 of 39 headings read, 21 not (index lines only).
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed package", "`$` on a list partial-matches…", "`modifyList()` can ignore an unnamed or empty list", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "`match()` treats NA as a matchable VALUE…", "`expect_false(identical(x, y))` cannot fail…", "Under `R CMD check`, tests run from a temp dir…", "`\<` and `\>` are word boundaries…", "`sort()` and `order()` collate by `LC_COLLATE`…" (11 read, two of them cut short by my own output limit; 127 not read).
- `code-check-shell.md` (77 headings), `code-check-spatial.md` (103): no section read. The diff's only shell is a usage block in a README, and it adds no spatial code; no index line named a pattern it uses.
- index, diff and changed files read from file

## What each check is computed from, against what the guarded code reads

### `data-raw/barriers_seed.R`: may rows be copied from build A to bundle B

| Input a barrier or override row reads | Covered by | Result |
|---|---|---|
| Break sources, gradient classes, record rule | `token_cut` | covered |
| Access gradients, lifts, presence, class map | `token_acc` | covered |
| Species, paused species | direct comparison | covered |
| Barrier rules, field assessments, correction, control, definite, habitat and record files | every loaded override file but thresholds and method | covered |
| `cabd_additions_barriers`, `break_order`, `gradient_classes` and the other pipeline keys | every key but the exempt four | covered; `gradient` is exempted by exact name, so `gradient_classes` is still compared |
| `pipeline: gradient` | exempt | sound, traced below |
| `rules`, `dimensions`, thresholds, method table, discharge keys | not compared | read by classify and connect only |
| The source build's `link_sha`, `fresh_sha` and primitive loads against the next run's | not compared here (`lnk_downstream_load()` reports input differences) | not covered; unchanged by this diff |

**Trace of `pipeline$gradient`.** Readers: `.lnk_config_pipeline_check()` (shape), `.lnk_gradient_source()` (from `lnk_pipeline_run()` and the grad spec) and `.lnk_gradient_parent()` (the judgement and the grad spec). No prepare, crossings, break, unify or override code reads it. No `cfg$pipeline$gradient` read with `$` exists that `gradient_classes` could answer by partial match.

**Trace of a segment's `gradient`.** `.lnk_gradient_parent_apply()` writes working `streams.gradient` after load, prepare, crossings and break.

- Written before it: `gradient_barriers_raw` (fresh's `frs_break_find()` computes grades from `whse_basemapping.fwa_stream_networks_sp` vertices, given blue line keys only), `natural_barriers`, `barrier_overrides` and its evidence, `barriers_definite`, `falls`, `barriers_subsurfaceflow`, `crossings`.
- Run after it: `lnk_barriers_unify()` reads `crossings`, `gradient_barriers_raw`, `falls`, `barriers_definite`, `barriers_subsurfaceflow` and the FWA table, never working `streams`. `lnk_persist_write()` filters overrides by the working `barriers` table.
- Readers of the changed column: classify (with the overlay and `frs_order_child()`), connect, and the persisted `streams`.

**No `barriers` or `barrier_overrides` row can depend on it.** The exemption is correct. Run without a database, the script's own comparison finds no differing file and no differing key between `default_tuned` and `default_tuned_parent`, and the pair shares `cut-full-top-5 acc-v11`; `default_tuned_xing` still differs on `parameters_barrier_rules`.

### `data-raw/streams_parent.R`: may a minimal and a full schema be joined

| What the join needs | Checked by | Result |
|---|---|---|
| One network per schema | one `token_cut` per side (new), one `token_acc` | covered |
| The minimal side is a minimal network | `^cut-min(-[0-9]+)?$` | covers `cut-min` and every numbered successor; refuses NA, `cut-minimal`, `cut-min-`, `cut-min-x` |
| Both networks cut by one generation of code | not in the token pattern (it would take `cut-min` beside `cut-full-top-5`) | covered by equal `token_acc` and `fresh_sha`, and by the modelling-path comparison of the two `link_sha`s |
| Same access rules, flow, gradient source, species | equality across sides | covered |
| The exact parent cut a build's token names | `.lnk_gradient_parent_judge()`, exact equality at model time | covered |

### Tests run

In a detached worktree with the live-database helper replaced by a skip: `test-lnk_config.R` 386 passes, `test-lnk_gradient_parent.R` 25 (6 database skips), `test-lnk_vocabulary.R` 151, `test-streams_parent_build.R` 38; no failure or error. Putting back the exact `cut-min` match fails 4 expectations in the two new pair tests; removing `token_cut` from the per-side list fails 2 in the first of them.

## Findings

- **[severity: fragile]** `RUNBOOK.md:1344-1346` (§6b, "For a few groups, seed the barriers below them") — "so a closure run is refused at the first downstream group" is not what the driver does. The parent judgement is inside `lnk_pipeline_run()`, per group, and nothing in the driver's pre-flight or `study_area_lines_check.R` asks it. Both legs run each group as `Rscript data-raw/wsg_run_one.R … || echo "[WARN] … failed (continuing)"` (`data-raw/study_area_run.sh:2291`, `remote_leg_cmd()` in `data-raw/study_area_remote.sh`). So a closure run fails every downstream group that has no parent rows, one after another, still models the target groups, and ends INCOMPLETE with a non-zero exit. A reader who trusts the sentence expects an early stop, and may take the finished target groups for a run that was never refused. The bullet also never names the flag that avoids it, `--buckets-exact`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `inst/extdata/configs/default_tuned_parent/README.md`, "Running it" — the fourth command, `study_area_run.sh --config=default_tuned_parent … ...`, with the paragraph telling the reader to seed downstream groups "instead of modelling them again", does not work as written. Without `--buckets-exact` the driver expands each `--focal=` list to its full drainage closure whether or not those groups' rows are held (only the line-rule additions are skipped for held groups: `study_area_run.sh`, "resolve drainage-closed DS-first buckets"). The seeded downstream groups are therefore attempted again, each fails for want of parent rows, and the run ends INCOMPLETE. The command for the seeded route needs `--buckets-exact`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `RUNBOOK.md:1286-1287` and `:1315-1316` (§6b) — the diff adds "What follows holds for both bundles" and corrects the token table to `grad-parent-2` / `cut-min-2`, but the text it now extends to `default_tuned_parent` still gives the retired values: the section opens with `grad-parent` (`gradient=parent;parent_cut=cut-min`) as the token a bundle gets, and the judgement is described as needing "the minimal one with `cut-min`". `.lnk_gradient_parent_judge()` compares the minimal build's `token_cut` for exact equality with the cut the grad token names, which is `cut-min-2` for both bundles, so a `cut-min` build is refused. `data-raw/README.md:98` is a third stale copy: it still says the pair guard takes "`cut-min` against `cut-full-*`", which this diff changed in the script, its header, the builder's header and the RUNBOOK.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked and found true

- `config.yaml`: the inherited keys, the refusals it lists, `config_hash` covering this file and those of `default_tuned` and `default` (read from `.lnk_config_files()`), and the persisted `gradient` being the parent's.
- `default_minimal` cannot supply the parents: the grad spec refuses on the flow spec.
- `default` carries one near-river pair (CH rearing); `default_tuned` carries four (BT spawning; CH, CO and ST rearing), with CH's on every rear rule.
- `grad-parent` retired at 0.93.0, and `grad-parent-2` introduced there.
- The builder's options in the README (`--schema=`, `--schema-minimal=`, `--wsgs=`, `--out=`) exist, and `--out` must be a new directory.
- Private text: searched the diff for host names, addresses, ports, credentials, home paths and private repository names; none found.
