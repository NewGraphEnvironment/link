# No upper flow limit on chinook, coho and steelhead rearing in the tuned bundles (#690)

## Outcome

`default_tuned` stopped chinook, coho and steelhead rearing at 100, 40 and 60 m³/s, limits carried over from `default` that no fish record set and the published rules do not have. They are open now, in it and in the two bundles that inherit it. Morice, Bulkley, Pine and Seton were rebuilt under `default_tuned` and `default_tuned_parent`, and the habitat export, the knowledge repository's grades, the review set and its map tiles were published again from that build. Two things were learned that outlive the issue. A changed habitat threshold needs only its own groups modelled again, because no threshold reaches a barrier (RUNBOOK §6b). And a flow limit read as being about two rivers was also holding back two more, the Fraser and the Bridge, so the effect of a limit is found by listing every stretch above it, not by looking at the rivers someone reported.

## Measurement

- **Rearing rose by 981.4 km over the three species, and none was lost:** chinook 3,464.6 to 3,719.9 km, coho 4,370.3 to 4,734.7, steelhead 3,646.1 to 4,007.7. Every added stretch is above an old limit, and no segment, slope, access code, barrier, other species or stage moved.
- **The grades did not move:** all 902,391 rows equal the last set's.
- **Modelling four groups took 110 minutes** for three builds one after another, against about 5.5 hours with the groups below them. Publishing the export took 1.2 minutes.
- **The review found what the builds could not:** five rounds. One finding was a publish gate that would have accepted a build nobody had proved, because it matched on the run's dispatch id; it now matches each build's own id. The later rounds' findings were sentences wider than their source.

## Evidence

`data-raw/logs/rearing_limits_690/` (its README indexes it); the drivers' logs are `data-raw/logs/study_area_run/20261228_154223_*`, `20261228_161529_*` and `20261228_165453_*`. Settled facts: `research/habitat_thresholds.md`, "The three open maxima", and `research/minimal_network.md`. Rounds: `review-round*.md` here.

## Owed

- Tell the knowledge repository's review-map umbrella the new run, that its three rows on flow limits no longer hold, and that the set and tiles are remade
- The pre-run gate before the next provincial run (`inst/extdata/` changed)
- The crossing-rule trial maps of `default_tuned` and `default_tuned_xing`, and the change tiles for BULK and MORR, still show the old limits; rebuild them only on the owner's word
- Drop `zz690_before`, `zz690_kept`, `zz690_grade`, the build worktree and the export copy, on the owner's word

Closed by: the pull request for branch 690-default-tuned-leaves-the-bulkley-and-mor
