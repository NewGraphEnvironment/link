## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), "Documentation Staleness", "Secrets in Committed Files"; 23 headings not read.
- `code-check-shell.md`: "`wait` with no argument waits for every background job in the shell", "A verification command can be shadowed by a shell function or alias", "Over Tailscale SSH to a Mac, `ssh` exits 0 whatever the remote command returned", "An `ssh` inside a remote command whose script arrives on stdin reads that script"; 73 not read.
- `code-check-r.md`: "Tests that silently do not run"; 137 not read.
- `code-check-spatial.md`: none (no heading names a tool this diff uses); 103 not read.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:397 (tracks line, the #332 clause; also :314, :367 and :949-950, and the live #537) — the review map's grades exist, and the file says they are still to come. The tracks line says #332 is "GeoParquet since 2026-11-29 where its title says GeoPackage" and "waits on the private grade set of knowledge#302, free to run since #540 merged". Since 2026-12-26 19:45 UTC all three parts are out of date: #332 was renamed ("Habitat GeoParquet for the review map's groups: ..."), its body has a section "The grades it reads (ready since 2026-12-26)" with the path, columns and row count, and knowledge#302 has an "Outcome (2026-12-26)" saying the set was graded, uploaded and read back. knowledge#301's member table marks #332 "Next". A session choosing work from the tracks line would leave #332 waiting for something that has arrived, and #332 is what the review map, and so move 25, waits for. The same fact is stated as open in the Verified paragraph (:314, "leaves the review map's grades and its habitat layer (#332) next"), move 25's state cell (:367, "its grades and layers are to come"), batch 34 (:949-950, "its grades and layers are still to come") and the live #537 ("its grades and layers are to come").
  - Verified: `gh api` on #332 (title, body, rename event at 19:45:25Z) and on knowledge#301 and #302; the last commit here is 19:46:16Z. knowledge#302 is still open, because its pull request closes it, and knowledge#301 lists #332's wait as "#302 merged"; so the wait is on that merge at most, not on the grades. Phase 1's re-read in `progress.md` recorded only that #302 was open, which does not say whether its work is done.
  - Fix: in the tracks line, drop the title clause and say the grades are uploaded and described in #332's body, with at most knowledge#302's merge left; in the other four places, say the grades landed on 2026-12-26 and the habitat layer and the map are to come. Move 25 stays waiting: the map is not out. `findings.md`'s "#332" edit is the record of what was sent; the live body no longer carries it and needs nothing. None of these sentences was changed in an earlier round, though the tracks line and batch 34 each had another sentence changed.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "Documentation Staleness"

- **[severity: fragile]** planning/backlog.md:1613-1614 (batch 69; also "Why here" of batch 69 in the live #683) — the build batch 69's proof needs has no protection left but the owner's word, and the text says there is time. It reads "`fresh_default_tuned` ... is due to be dropped once the review map's grades are done (#540's owed list), so it runs before that". The grades are done (above), so "before that" has passed: the condition #540's archive README sets for dropping the persist schemas ("once knowledge has graded") is met today, and a session working through that list has nothing in `planning/backlog.md` or #683 telling it to wait. If the schema goes first, batch 69's "done when" (CHWK's rows identical before and after, every species under 60 s) needs the 49-group build made again, 255 minutes by `data-raw/logs/tuned_parent_540/README.md`. The request to hold the drop is only in `task_plan.md`'s report, which is archived with this pass.
  - Verified: the archive README's "Owed" section, `CLAUDE.md`'s "Owed" for #540 (which adds the owner's word), the run table's `tuned` row, and the live #683. Whether the schema is still in the database was not queried.
  - Fix: in batch 69 and in #683, say the drop is allowed now that the grades are done, and that `fresh_default_tuned` is kept until batch 69's proof has run. Not one of the passages changed in an earlier round.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "Documentation Staleness"

## The mechanism, and where it reaches

Both findings are one shape, next to round 3's: a sentence states how far another issue's work has got, and it was checked by that issue being open rather than by reading what its body says is done. Round 3's table read #332 and knowledge#302 as true ("both knowledge issues open"); the bodies changed about a minute before the last commit. The added text's claims about work outside this repository, or about an issue's progress, each read again by body:

| claim | source read | verdict |
|---|---|---|
| the review map's grades are to come (:314, :367, :397, :949-950, #537) | knowledge#302's Outcome, #332's body | out of date, the first finding |
| #332's title says GeoPackage; it waits on the grade set (:397) | #332's title and body | out of date, the first finding |
| `fresh_default_tuned` goes once the grades are done, so batch 69 runs before that (:1613, #683) | #540's archive README, knowledge#302 | condition met, the second finding |
| the review map is not out (move 25's wait) | knowledge#301's members | true |
| crate's snapshot contract is open (move 15) | crate#66's body | true, nothing built |
| fwapg's default downstream walk is undecided (#366) | fwapg#36's body | true |
| #577 waits on its "Before it" list and the operator's word; its first item is met | live #577 | true |
| #678 replaced #201 and #83 on 2026-12-25 | the three issues | true |
| #540 closed by PR #680 on 2026-12-26; move 51 merged on 2026-12-25 | both pull requests | true |
| fresh's latest release is v0.66.0 and link pins v0.62.0 | the release, `DESCRIPTION` | true |

Round 3's table otherwise covers the restated sets in the added text; the tracks line's "closed by" clauses for #540, #566 and #593 are the only ones it does not list, and they are true.

## Checked, with no finding

- The passages already changed once: both #577 clauses agree with its live body; `lnk_tiles_build()` (`R/lnk_tiles_build.R:480`) and `lnk_tiles_diff_build()` (`R/lnk_tiles_diff.R:342`) do make the schema `zz_lnk_tiles` when given no `table`; batch 34's Touches line and the live #537's are the same list; #502's opening agrees with its later sentence on move 52 and with `findings.md`.
- Batch 70's counts: ten files in #676's table and six more with a fixed schema name, and `test-lnk_load.R`; all seventeen are on the Touches line. The other live files name by process id or use temp tables.
- Batches 69 and 71 against `data-raw/pretest_inputs.csv`, `data-raw/state_clean.sh` and `data-raw/snapshot_bcfp.sh`.
- Paths: every path on the Touches lines of batches 34, 69, 70 and 71 exists, and the three marked "a new" do not.
- Umbrella #683's batches 69 to 71 agree with the file; the sentence in the second finding is out of date in both.
- Parser: move 52 reads as open, `next` names #683, `members` gives #678 for batch 34 and #681, #676 and #677 for the new batches, `unplaced` over the 23 frozen numbers prints only #682, `lanes` prints the three known pairs.
- Private text: the added lines were searched for home paths, addresses, host names and sizes, with nothing beyond the resume prompt the brief accepts. The five linked repositories are public.
