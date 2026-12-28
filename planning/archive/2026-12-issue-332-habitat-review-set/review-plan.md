# Plan review: #332, before the baseline (2026-12-27)

Blockers raised: 2
Owner forks: 0

A Plan agent read the draft against the issue, the code it names, crate 0.26.0 and the real inputs. Each finding was probed before it was folded in or declined.

| finding | probe | verdict |
|---|---|---|
| Blocker: `load_all()` refuses the shared library's fresh 0.61.2, and the plan left it to the end | reproduced; the package loads with fresh 0.62.0 in a library of its own | folded: first box of Phase 1 |
| Blocker: the receipt's inputs "by md5" are refused by crate | reproduced: `md5` and an md5 under `sha256` both abort, `version_id` passes; a vector in `summary` and an unnamed absolute config path abort too | folded: shapes written out in Phase 2 |
| Gap: the grades' `receipt.json` is not in their manifest | read in the manifest | folded: named exception, parts compared |
| Gap: two entry shapes in the manifest; no md5 for `.lnk_part_fetch()` | read in the manifest | folded |
| Gap: group order differs, and cutthroat's `groups` is NA | confirmed | folded: sets, and NA or empty |
| Gap: repeated keys, wrong path labels, both or neither of grade and reason, two positions for one key, NULLs | today's files have none: 902,391 rows, as many keys, 0 with both or neither | folded as refusals |
| Gap: the columns were never listed | true | folded: "The columns, in order" |
| Gap: `default`'s settings would cover 241 runs | confirmed; the four groups share one `run_uid` per config | folded |
| Gap: raise crate's `Imports:` floor to 0.26.0 | RUNBOOK §6d keeps it low so an older host can model | declined; checked when the function runs, as the export does |
| Gap: one pool of puts would send the receipt after a failure | read in `.lnk_publish_run()` | folded: two runs |
| Gap: the privacy note reached only link's RUNBOOK | true | folded: an owed item |
| Ordering: a Phase 1 refusal needed Phase 2's rows | true | folded: the catalog's `wsgs` first, the rows after |
| Ordering: untracked planning files read as a dirty tree | confirmed: `dirty` is TRUE now | folded |
| Acceptance: "looked at" cannot fail; exact lengths would fail; the receipt's bytes move; the GDAL test can skip; an unsigned request can fail for other reasons; an independent km reference was unused | each read in the plan; the km table is in the evidence README | folded into `proof.R` and PUBLISH |
| Assumption: 61 MB came from a draft of the columns | true | folded: a ratio, not an expected size |
| Scope: CM, KO, PK and RB narrow the issue's words | true; they have no key, so no status to carry | folded: said in #332's body and to the knowledge repository |
| Scope: the RUNBOOK's owner-dated sentence should keep its words | read | folded: a separate sentence |

## Files the plan names

R/lnk_review_build.R
R/lnk_segment_lines.R
R/lnk_catalog.R
R/lnk_db_load.R
R/lnk_scenario_export.R
R/lnk_scenario_rollup.R
R/lnk_tiles_diff.R
R/lnk_publish.R
R/lnk_stamp.R
data-raw/habitat_publish.R
data-raw/habitat_review_publish.R
data-raw/pretest_inputs.csv
data-raw/logs/tuned_parent_540/README.md
inst/extdata/review_segment_v1.yaml
inst/extdata/epsg_3005.projjson
inst/extdata/rollup_habitat_v1.yaml
tests/testthat/test-pretest.R
tests/testthat/test-lnk_segment_lines.R
DESCRIPTION
NAMESPACE
NEWS.md
RUNBOOK.md
CLAUDE.md
