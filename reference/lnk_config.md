# Load a Pipeline Config Bundle (Manifest)

Reads a config bundle manifest (`config.yaml`) and returns a single list
object describing what a pipeline variant does — paths, file
declarations, pipeline knobs, provenance — but **no parsed data**.

## Usage

``` r
lnk_config(name_or_path)
```

## Arguments

- name_or_path:

  Character. Either a bundled config name (`"bcfishpass"`, `"default"`)
  or an absolute path to a config directory. Bundled names resolve to
  `system.file("extdata", "configs", name, package = "link")`.

## Value

An `lnk_config` S3 list with these slots:

- `name` — config name from the manifest

- `dir` — absolute path to the config directory

- `description` — manifest's free-text description (or `NULL`)

- `rules` — absolute path to the rules YAML (consumed by
  [`fresh::frs_habitat_classify()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_classify.html))

- `dimensions` — absolute path to the dimensions CSV (input to
  [`lnk_rules_build()`](https://newgraphenvironment.github.io/link/reference/lnk_rules_build.md))

- `species` — character vector of species the rules YAML classifies
  (parsed from `rules.yaml` top-level keys)

- `files` — named list of file declarations. Each entry is a list with
  `path` (resolved absolute path) and optionally `source` (free-text
  provenance label) and `canonical_schema` (`"<source>/<file_name>"` —
  keys into crate's registry to dispatch ingest via
  [`crate::crt_ingest()`](https://newgraphenvironment.github.io/crate/reference/crt_ingest.html)).
  An entry may also carry `overlay`, a file of cell changes that
  [`lnk_load_overrides()`](https://newgraphenvironment.github.io/link/reference/lnk_load_overrides.md)
  applies to the loaded table. One on a file the model reads by its path
  (`parameters_habitat_thresholds`, `parameters_habitat_method`,
  `parameters_mapping_code_rules`, `species_modelled`) is an error at
  load, since the model would never see it

- `pipeline` — named list of pipeline knobs (`apply_habitat_overlay`,
  `break_order`, `observation_breaks`, `observation_upstream`,
  `observation_record_date`, `cluster`, `spawn_connected`,
  `discharge_fill`, `discharge_source`, `gradient`,
  `habitat_range_mode`, `known_spawning_connect`). A `discharge_source`
  other than `fwapg` or `wet`, an `observation_breaks` other than `all`
  or `top_per_species`, an `observation_upstream` other than `province`
  or `group_gated`, an `observation_record_date` other than `any` or
  `lift_floor`, or a `gradient` map whose `source` is not `segment` or
  `parent` (or with an unknown key, or for `parent` without
  `minimal_config` and `schema_full`), is an error at load. So is a
  `habitat_range_mode` other than `contain`, `contain_round` or
  `overlap` (how a segment is matched to a range of the known-habitat
  table, in the overlay, the habitat gate and the connectivity step;
  absent means `contain`), and a `known_spawning_connect` that is not a
  map of `species:` (the species whose rearing cluster takes known
  spawning as a trigger) and an optional `upstream:` (those of them
  whose upstream check takes it; absent means all of them), each a list
  of distinct upper-case species codes with `upstream:` within
  `species:`, or that a bundle declaring no
  `user_habitat_classification` file sets.

- `provenance` — named list of per-file provenance metadata, keyed by
  file path relative to `dir`. Drift detection against these checksums
  lives in
  [`lnk_config_verify()`](https://newgraphenvironment.github.io/link/reference/lnk_config_verify.md).

- `extends` — character or `NULL`, the parent config name/path this
  manifest declared (post-resolution; not used by callers beyond audit)

- `chain` — character vector of bundle directories along the `extends:`
  chain, leaf first (just `dir` when nothing is extended). Inherited
  `provenance` entries carry the directory they are relative to in
  `.dir`.

## Details

Tabular data (override CSVs, habitat classifications, parameters) is
loaded by
[`lnk_load_overrides()`](https://newgraphenvironment.github.io/link/reference/lnk_load_overrides.md),
which dispatches each declared file through
[`crate::crt_ingest()`](https://newgraphenvironment.github.io/crate/reference/crt_ingest.html)
for source-registered entries and falls through to local reads
otherwise. This split keeps `lnk_config()` cheap to call (no CSV
parsing) and lets provenance-only consumers like
[`lnk_config_verify()`](https://newgraphenvironment.github.io/link/reference/lnk_config_verify.md)
and
[`lnk_stamp()`](https://newgraphenvironment.github.io/link/reference/lnk_stamp.md)
work without touching data.

A config bundle is a directory under `inst/extdata/configs/<name>/` (for
bundled variants) or an arbitrary directory path (for custom variants)
containing `config.yaml` plus the files the manifest references. All
file paths in the manifest are resolved relative to the bundle
directory.

Configs may declare `extends: <parent>` to inherit from another config.
The parent is resolved (recursively, if it also extends) and merged
shallowly: child entries override parent entries with the same key in
`files:`, `pipeline:`, and `provenance:`; top-level scalars
(`description`, `rules`, `dimensions`) override directly.

## Examples

``` r
cfg <- lnk_config("bcfishpass")
cfg$name
#> [1] "bcfishpass"
cfg$rules
#> [1] "/home/runner/work/_temp/Library/link/extdata/configs/bcfishpass/rules.yaml"
names(cfg$files)
#>  [1] "parameters_fresh"                    
#>  [2] "parameters_barrier_rules"            
#>  [3] "parameters_mapping_code_rules"       
#>  [4] "parameters_habitat_thresholds"       
#>  [5] "parameters_habitat_method"           
#>  [6] "presence_groups"                     
#>  [7] "user_habitat_classification"         
#>  [8] "observation_exclusions"              
#>  [9] "wsg_species_presence"                
#> [10] "user_modelled_crossing_fixes"        
#> [11] "user_pscis_barrier_status"           
#> [12] "pscis_modelledcrossings_streams_xref"
#> [13] "user_barriers_definite"              
#> [14] "user_barriers_definite_control"      
#> [15] "cabd_exclusions"                     
#> [16] "cabd_blkey_xref"                     
#> [17] "cabd_passability_status_updates"     
#> [18] "cabd_additions"                      
cfg$files$user_habitat_classification
#> $source
#> [1] "bcfp"
#> 
#> $path
#> [1] "/home/runner/work/_temp/Library/link/extdata/configs/bcfishpass/overrides/user_habitat_classification.csv"
#> 
#> $canonical_schema
#> [1] "bcfp/user_habitat_classification"
#> 
cfg$pipeline$break_order
#> [1] "observations"      "gradient_minimal"  "falls"            
#> [4] "barriers_definite" "subsurfaceflow"    "habitat_endpoints"
#> [7] "crossings"        

if (FALSE) { # \dontrun{
# Custom config: point at any directory containing config.yaml
my_cfg <- lnk_config("/path/to/my/variant")

# Materialize the data tables declared in the manifest
loaded <- lnk_load_overrides(my_cfg)
loaded$user_habitat_classification
} # }
```
