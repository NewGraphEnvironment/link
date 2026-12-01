# List the working and scratch schemas link leaves in a database

A model run builds each group in a working schema (`working_<wsg>`), and
proofs and tests build scratch schemas beside the persist schemas.
`data-raw/wsg_run_one.R` drops its working schema once the group's log
row is closed, but a kept, failed or killed run, a scoring build or a
proof leaves them, and they can fill a disk (link#525). This lists them,
largest first, with what is known of who made each, so an operator can
decide what to drop; it drops nothing.

## Usage

``` r
lnk_working_schemas(
  conn,
  pattern =
    "^(working(_.*)?|zz.*|lnk_test.*|test[0-9].*|score[0-9]+_.*|fresh_[0-9]+_.*)$"
)
```

## Arguments

- conn:

  A
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  object.

- pattern:

  A POSIX regular expression for the schema names to list. The default
  matches `working` and `working_*` (model runs and the threshold
  variants' `--working-prefix`), `zz*`, `lnk_test*` and `test<n>*`
  (proofs and tests), `score<n>_*` (threshold scoring) and `fresh_<n>_*`
  (scratch persist schemas named for an issue).

## Value

A data frame, one row per schema, largest first: `schema`, `size_bytes`,
`size` (formatted), `link_version`, `created` (POSIXct, UTC), `run`, and
`source` (`"comment"`, `"log"` or `NA`).

## Details

A schema
[`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md)
built carries a comment naming the link version, the UTC time and the
run (`run_uid`, else the run label). A scratch persist schema carries
its own `log` table, whose newest row gives the run and its start. A
schema with neither reads `NA`.

Never listed: a persist schema any shipped config names, whatever
`pattern` says.

## See also

Other pipeline:
[`lnk_habitat_gate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_gate.md),
[`lnk_pipeline_access()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_access.md),
[`lnk_pipeline_break()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_break.md),
[`lnk_pipeline_classify()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_classify.md),
[`lnk_pipeline_connect()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_connect.md),
[`lnk_pipeline_crossings()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_crossings.md),
[`lnk_pipeline_load()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_load.md),
[`lnk_pipeline_mapping_code()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_mapping_code.md),
[`lnk_pipeline_prepare()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_prepare.md),
[`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md),
[`lnk_pipeline_setup()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_setup.md),
[`lnk_pipeline_species()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_species.md),
[`lnk_presence()`](https://newgraphenvironment.github.io/link/reference/lnk_presence.md)

## Examples

``` r
if (FALSE) { # \dontrun{
conn <- lnk_db_conn()
ws <- lnk_working_schemas(conn)
head(ws[, c("schema", "size", "created", "run")])
DBI::dbDisconnect(conn)
} # }
```
