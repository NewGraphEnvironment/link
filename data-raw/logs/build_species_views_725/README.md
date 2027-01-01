# The `--bcfp` views on a schema of more than one group (#725)

`data-raw/build_species_views.R --bcfp` joined `streams_mapping_code` to `streams` on `id_segment` alone, and `id_segment` repeats across groups (#203).

- **Run:** 2027-01-01, `bash data-raw/logs/build_species_views_725/view_proof.sh` from the repository root, on a local fwapg, at `eef6167d` against the script on `main` (`2788cad4`).
- **Input:** a scratch schema of its own, dropped after: two groups of 3 and 4 made-up segments that share the numbers 1 to 3, each with a mapping code naming its group.
- **Result** (`view_proof.log`): the script from `main` gives 13 rows for 7 segments; the new one gives 7, each with its own group's code.
