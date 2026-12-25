# Read link's output vocabulary

The table of tokens that name what an output is: how its streams were
cut (`cut`), which access rules decided where gradient barriers cut them
(`acc`), how its gradient was measured (`grad`) and where its discharge
came from (`flow`).
[`lnk_vocabulary_resolve()`](https://newgraphenvironment.github.io/link/reference/lnk_vocabulary_resolve.md)
matches a config against it, and every
[`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md)
records the four tokens in its `<schema>.log` row.

## Usage

``` r
lnk_vocabulary_read()
```

## Value

A data frame, one row per token, with columns `token`, `axis` (`cut`,
`acc`, `grad` or `flow`), `definition` (prose), `spec` (the canonical
string or digest
[`lnk_vocabulary_resolve()`](https://newgraphenvironment.github.io/link/reference/lnk_vocabulary_resolve.md)
matches), `introduced` (the link version that added it, or
[`next`](https://rdrr.io/r/base/Control.html) before its release) and
`retired` (the link version that retired it,
[`next`](https://rdrr.io/r/base/Control.html) before that release, `NA`
while live).

## Details

Tokens are lowercase, never renamed and never reused. A changed
definition is a new token, and a retired token stays in the table so old
names still decode. Consumers read this table (or
`inst/extdata/vocabulary.csv` at a release tag) rather than copying it.

A row added or retired on a branch names the release it ships in as
[`next`](https://rdrr.io/r/base/Control.html): the merge cuts the
version, and the release writes it into every
[`next`](https://rdrr.io/r/base/Control.html) before tagging
(`data-raw/vocabulary_version_fill.R`), so a release tag holds versions
only.

## See also

Other vocabulary:
[`lnk_vocabulary_resolve()`](https://newgraphenvironment.github.io/link/reference/lnk_vocabulary_resolve.md)

## Examples

``` r
v <- lnk_vocabulary_read()
v[, c("token", "axis", "introduced")]
#>                 token axis introduced
#> 1        cut-full-top  cut     0.70.0
#> 2    cut-full-ssf-all  cut     0.70.0
#> 3            acc-bcfp  acc     0.70.0
#> 4              acc-v1  acc     0.70.0
#> 5            grad-seg grad     0.70.0
#> 6             q-fwapg flow     0.70.0
#> 7          q-wet-fill flow     0.70.0
#> 8              acc-v2  acc     0.72.0
#> 9          acc-bcfp-2  acc     0.72.0
#> 10             acc-v3  acc     0.73.0
#> 11         acc-bcfp-3  acc     0.73.0
#> 12         acc-bcfp-4  acc     0.74.0
#> 13             acc-v4  acc     0.75.0
#> 14             acc-v5  acc     0.76.0
#> 15            cut-min  cut     0.77.0
#> 16        grad-parent grad     0.79.0
#> 17           grad-fwa grad     0.81.0
#> 18     cut-full-top-2  cut     0.84.0
#> 19 cut-full-ssf-all-2  cut     0.84.0
#> 20             acc-v6  acc     0.84.0
#> 21         acc-bcfp-5  acc     0.84.0
#> 22     cut-full-top-3  cut     0.91.0
#> 23             acc-v7  acc     0.91.0
#> 24     cut-full-top-4  cut     0.92.0
#> 25 cut-full-ssf-all-3  cut     0.92.0
#> 26     cut-full-top-5  cut     0.93.0
#> 27 cut-full-ssf-all-4  cut     0.93.0
#> 28          cut-min-2  cut     0.93.0
#> 29             acc-v8  acc     0.93.0
#> 30         acc-bcfp-6  acc     0.93.0
#> 31      grad-parent-2 grad     0.93.0
#> 32             acc-v9  acc    0.100.0
#> 33            acc-v10  acc    0.109.0
#> 34            acc-v11  acc    0.116.0
```
