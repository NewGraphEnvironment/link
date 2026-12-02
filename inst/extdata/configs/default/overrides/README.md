# default overrides

The CSVs in this directory are sourced from
[smnorris/bcfishpass](https://github.com/smnorris/bcfishpass) and
redistributed under the terms of `LICENSE-bcfishpass` at the root of
the `link` repository, except four that are link's own:
`wsg_species_presence_overlay.csv` (link's cells on the presence copy),
`observation_exclusions_link.csv` (records link excludes that
bcfishpass does not list), `observations_link.csv` (fish records the
provincial database does not hold, from our surveys, colleagues' data
and the literature, each with its source; columns in
`../../dictionary_observations_link.csv`) and
`crossing_assessments_link.csv` (our crews' field assessments of
crossings, which `../parameters_barrier_rules.csv` reads; columns in
`../../dictionary_crossing_assessments_link.csv`).

Provenance (upstream commit SHA, sync date, byte + shape checksums)
for each file is recorded in `../config.yaml` under the `provenance:`
block.

See [`NOTICE.md`](https://github.com/NewGraphEnvironment/link/blob/main/NOTICE.md)
at the root of `link`'s repository for the full attribution table.
