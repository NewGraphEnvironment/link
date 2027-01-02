# link RUNBOOK — how the system actually works

Durable mental model of link’s barrier → access → mapping_code
machinery. Written because the data flow spans ~8 R files and gets
re-derived from scratch every session (especially after context
compaction). Read this first.

For *what’s shipped*, see `NEWS.md`; for *conventions*, `CLAUDE.md`.
This doc is the *mechanics*: what feeds what, where each rule lives, and
the gotchas that have bitten us. When the mechanics change, update this
file in the same commit.

------------------------------------------------------------------------

## 0. Getting going (operate on a fresh machine)

The modelling runs against a local Postgres (docker `fresh-db`) holding
the bcfp inputs. DB state is **machine-local** — rebuild it from public
sources, no DB dump needed. One-time prereqs (GDAL+Parquet driver, uv,
bcdata, psql) install as `data-raw/README.md`, “Install paths by host”,
says.

``` bash
# 1. Docker daemon + local fwapg
open -a Docker                                    # if daemon down; wait ~30s
docker start fresh-db                             # the container exists and has stopped
# First start only, from fresh's docker/ directory. On a container that exists, `up` can
# recreate it on another image or with other settings:
#   docker compose up -d db

# 2. Install link
cd ~/Projects/repo/link && Rscript -e 'pak::local_install(upgrade = FALSE, ask = FALSE)'

# 3. Snapshot bcfp inputs into local fwapg (tunnel-free, public sources, ~5-8 min)
SNAPSHOT_BCFP_CONN=caller \
PGUSER=postgres PGPASSWORD=postgres PGHOST=localhost PGPORT=5432 PGDATABASE=fwapg \
  bash data-raw/snapshot_bcfp.sh --with-bcfp-views --force
#   loads whse_fish.pscis_*, cabd.dams, fresh.modelled_stream_crossings,
#   bcfishobs.observations (+ bcfp crossings_vw and streams_vw). streams_vw is
#   1.6 GB; a WARNING in the log says where it came short (see §6).

# 4. bcfp comparison tunnel (parity diffs ONLY — the build itself is tunnel-free)
#    Forward the reference DB to :63333 however your environment reaches it.
#    Host aliases and credentials are infrastructure, and are not kept here.
psql "host=localhost port=63333 dbname=bcfishpass user=newgraph" \
  -c "SELECT model_run_id, model_version FROM bcfishpass.log ORDER BY 1 DESC LIMIT 1;"
```

Local fwapg conn:
`host=localhost port=5432 dbname=fwapg user=postgres password=postgres`.
([`lnk_db_conn()`](https://newgraphenvironment.github.io/link/reference/lnk_db_conn.md)
with no arguments reads `PG*`, else `PG_*_SHARE`, as
[`fresh::frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.html)
does (#288), and on some hosts one of those names the bcfishpass tunnel
`:63333`: pass all five fields for the local build.) Then build:
`lnk_pipeline_run(conn, "PARS", cfg, loaded, schema, mapping_code = TRUE)`.

## 1. The big picture

link reproduces bcfishpass’s per-segment, per-species habitat +
connectivity classification, tunnel-free, for any watershed group (WSG)
or AOI.

    per-WSG pipeline (lnk_pipeline_run, working schema working_<aoi>)
      setup → load → prepare → crossings → break → classify → connect
            → species → persist_init → barriers_unify → persist
            → barriers_views → pipeline_access → persist (adds streams_access)
            → habitat_gate (settles persisted habitat on access, link#349)
            → mapping_code (with mapping_code = TRUE; read from persist)
                                                      │
                                                      ▼
       persist (province-wide <persist_schema>, e.g. fresh_default)
         streams, streams_habitat_<sp>, barriers,
         streams_access, streams_mapping_code, streams_habitat_long_vw (view)

The **working schema** is per-WSG scratch. The **persist schema** is
province-wide and cross-WSG — this is what QGIS, comparisons, and the
mapping_code views read. Persisting is idempotent per WSG
(DELETE-WHERE-WSG + INSERT).

------------------------------------------------------------------------

## 2. Barriers: the heart of it

### 2a. `blocks_species` — the per-segment blocking predicate

[`lnk_barriers_unify()`](https://newgraphenvironment.github.io/link/reference/lnk_barriers_unify.md)
consolidates four barrier families into `<schema>.barriers`, each row
carrying a **`blocks_species text[]`** column. `lnk_pipeline_access`
later asks `WHERE 'BT' = ANY(blocks_species)`.

**The blocking rule depends on the barrier family — this is the single
most important table in the system:**

| Family | Source table | `blocks_species` | Species-specific? |
|----|----|----|----|
| **Gradient** | `gradient_barriers_raw` | species where `access_gradient_max ≤ gradient_class/100` | **YES** — from `parameters_fresh.csv` |
| **Anthropogenic** (PSCIS, **CABD dams**, modelled crossings) | `crossings` the bundle’s barrier rules select (`barrier_rule_id` not NULL, link#341) | **ALL species** (universal) | **NO** |
| **Falls** | `falls` | ALL species | NO |
| **Subsurface flow** | `barriers_subsurfaceflow` (opt-in) | ALL species | NO |

Gradient classes (`gradient_barriers_raw.gradient_class`, basis points)
map to fractional thresholds via `.lnk_classes_bcfp`
(`lnk_pipeline_prepare.R`):
`1500→0.15, 2000→0.20, 2500→0.25, 3000→0.30`. A class blocks species `s`
when `class_value ≥ s$access_gradient_max`. BT’s `access_gradient_max`
is 0.25, so a 2500-class gradient blocks BT; CH/CO/SK at 0.15 are
blocked from 1500 up.

**A PSCIS crossing on a side channel never becomes a barrier.**
[`lnk_barriers_unify()`](https://newgraphenvironment.github.io/link/reference/lnk_barriers_unify.md)
takes only crossings with `blue_line_key = watershed_key`, so a count
from a working schema’s `crossings` can exceed the persisted one (BULK
1,053 against 1,051).

**Key consequence: dams block *all* species in `blocks_species`.** There
is no per-species dam rule in any config file. A dam (CABD, via the
anthropogenic family) gets `blocks_species = {all species}`. This was
the \#196 dam-token bug. bcfp does NOT put dams in the per-species
*access* set at all (§5) — they’re a downstream *descriptor*, not an
accessibility barrier. **Fixed in \#200/v0.40.4:** accessibility no
longer reads `blocks_species` over all barriers. It reads the
per-species `barriers_<sp>_access` view (§5), which filters to NATURAL
sources only
(`barrier_source IN ('GRADIENT','FALLS','SUBSURFACE_FLOW','USER_DEFINITE')`)
— so dams are excluded from access and (correctly) annotate token2 only.
`blocks_species` is still computed for all families (it’s how the
`_access` view gets the per-species gradient threshold for free); the
access view just ignores the anthropogenic rows.

**The dams outside BC (link#367).** `cabd_additions.csv` places Grand
Coulee / Chief Joseph (Columbia at the border, Kettle, Big and Little
Sheep creeks) and Ross (Skagit) on the BC lines they block. bcfishpass
at `620dbe4` loads them with a NULL passability code and does not make
them crossings (its `load_crossings.sql` inner-joins `cabd.dams`), so
the `bcfishpass` bundle does the same. That is an upstream regression:
from July 2023 they had their own `BARRIER` crossings insert, which
stopped matching in v0.7.7 when they moved to `cabd_additions.csv`
(NewGraphEnvironment/bcfishpass#15). Flip the bundle once upstream
restores them; a restored insert must not reuse the `1200000000` offset,
which bcfishpass gives the `user_crossings_misc` rows. `default` sets
`pipeline: cabd_additions_barriers`, which gives each placeholder whose
`barrier_ind` is true code 1, so it becomes an anthropogenic barrier.
They are numbered `1200000001`-`5` in CSV order (`.lnk_dams_usa_sql()`,
shared with the guard, §8c). Like every dam they never block access;
they move the `DAM` token above them (LARL, KETL, SKGT: 19,065 segments,
all `NONE` to `DAM`; `data-raw/logs/provincial_prep_367/`) and, by the
same rule, in the groups upstream whose next anthropogenic barrier they
are.

**bcfishpass’s misc crossings are left out (link#611).** Its
`user_crossings_misc.csv` adds 42 crossings (31 culverts, 10 natural
obstructions such as beaver dams, 1 weir, in 14 groups) to `crossings`.
link’s bundles do not carry the file, on the owner’s decision
(2026-12-17), so a mapping code or crossing mark above one can differ
from bcfishpass’s (USKE and MSKE hold 22 of them). Which rows, and how
much stream lies above them: `data-raw/logs/crossings_misc_611/`.

**Which crossings are human-made barriers is a rules table (link#341).**
A bundle’s `parameters_barrier_rules.csv` is evaluated once, in
[`lnk_pipeline_crossings()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_crossings.md)
after the per-row corrections and before
[`lnk_barriers_emit()`](https://newgraphenvironment.github.io/link/reference/lnk_barriers_emit.md),
into `crossings.barrier_rule_id`: every rule a crossing matches, sorted
in `C` order and joined with `;`, NULL when none
(`.lnk_barrier_rules_apply()`, `R/lnk_barrier_rules.R`). Rows sharing a
`rule_id` are ANDed, different `rule_id`s ORed; `applies_to` scopes a
row to crossing sources; a row reads its `column_name` from the crossing
itself, from its PSCIS assessment (`whse_fish.pscis_assessment_svw`,
joined on `stream_crossing_id`, `applies_to` PSCIS only), from a
reviewer’s correction of its status (`status_correction`, below), or
from our own field assessment (`field_assessment`, below), each
assessment with a derived `slope_length` =
`culvert_slope * length_or_width`; a NULL value matches only `is_null`.
Each source’s table is a function in `.lnk_barrier_rule_sources` of the
working schema and the caller’s arguments, so no site special-cases one
source.

**Our own field assessments are a rule source (link#557).** A bundle’s
`overrides/crossing_assessments_link.csv` holds one row per crossing:
our crews’ current result (`barrier_result_code`, required, the
province’s codes) and measurements under the province’s column names, so
a rule written for `pscis_assessment` reads ours by changing its
`source_table`. `.lnk_crossing_assessments_link()` checks it from
`.lnk_barrier_rules()`, so a bad row stops before a run opens;
[`lnk_pipeline_load()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_load.md)
stages it typed in the working schema whenever the bundle declares the
file, rows or none. At the rules,
`.lnk_crossing_assessments_link_join()` resolves each row to the one
crossing it rules: a row with a `stream_crossing_id` rules that PSCIS
crossing alone; a row with only a `modelled_crossing_id` rules that
modelled crossing, or, once the PSCIS build matches a published PSCIS
crossing to it (`<schema>.pscis`), that PSCIS crossing, which stands in
the modelled one’s place in `crossings`. Where the build leaves the two
unmatched, both crossings exist and our row rules only the modelled one.
Two rows joining one crossing are refused, and so is one row joining
two: the build can match two PSCIS crossings to one modelled crossing
(an xref row beside a snap), and such a row needs the
`stream_crossing_id` it assesses. A `field_assessment` row must be
scoped to PSCIS and/or modelled crossings: a dam never joins, so an
`is_null` row scoped wider would catch every dam. A crossing with no row
of ours reads NULL there. Which assessment wins is written in rules.
`default` (and its family) ships three rule ids since link#557:
`dam_status` (a dam’s own status), `status_unassessed` (the source’s
status AND no field row, on PSCIS and modelled crossings) and
`field_assessment` (our result in BARRIER, POTENTIAL). With the table
empty they select exactly the crossings `status` did, so no barrier
moved and no persisted table outside the logs changed;
`barrier_rule_id`’s names, the logged rule set and `config_hash` did.
`data-raw/crossing_assessments_link_check.R` lists rows the province has
since assessed, rows naming a crossing the database does not hold (they
rule nothing), and rows on modelled crossings no PSCIS crossing is
matched to. A crossing id of ten digits or more is refused before a run
opens: it is no crossing’s own id (link’s id for a modelled crossing
adds 1,000,000,000). Evidence: `data-raw/logs/field_assessments_557/`.
**A reviewer’s correction is a rule source, and an outlet drop can
decide (link#630).** `crossings.barrier_status` already holds the
corrected value where `overrides/user_pscis_barrier_status.csv` has a
row, so a rule on the status follows the correction by itself; a rule on
a measurement does not, and reads `status_correction` (the rows
[`lnk_pipeline_load()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_load.md)
stages as `<schema>.pscis_fixes`) to yield to it. `applies_to` is PSCIS
only, the bundle must declare the file, two rows correcting one crossing
are refused, and a group with no corrections gets an empty table. The
scenario bundle `default_tuned_xing` (`extends: default_tuned`) uses it:
for an assessed PSCIS crossing an outlet drop of 0.5 m or more is a
barrier and a smaller one (0 included) is not, whatever the province’s
result says; our field assessment decides first, then a reviewer’s
correction, then the drop; a crossing with no measured drop keeps its
status, and a remediated one stays passable whatever drop was measured
before the fix. It resolves to `default_tuned`’s four tokens.
`default_xing` (#711) is `default` under the same rules, a byte copy of
the file, and resolves to `default`’s. Row order means nothing, so each
precedence is an `is_null` row on every rule it stands over. The four
barrier sets (`barriers_anthropogenic`, `_pscis`, `_dams` and unify’s
anthropogenic source) read one predicate, `.lnk_sql_barrier_selected()`;
a caller’s own `crossings` without the column falls back to
`barrier_status IN ('BARRIER','POTENTIAL')`, the built-in rule `status`,
which `bcfishpass` also ships as its one row. `barrier_status` stays the
source’s own status (the persisted `passability`), and the remediation
set and fresh’s break labels still read it. `species` accepts only `*`
and `outcome` only `barrier`: a rule cannot block a species yet, so a
rule change moves the barrier-below marks, the mapping code’s second
token and the per-crossing totals, never access. The run log snapshots
the rules applied (`log_parameters_barrier_rules`).

Remediations (PASSABLE) are **not** in `blocks_species`. They flow
separately via `<schema>.barriers_remediations` for the sequence-aware
`remediated_dnstr_ind`.

### 2b. The three barrier table shapes — do not confuse them

| Shape | Example | Columns | Built for | Has feature id? |
|----|----|----|----|----|
| **break-spec** | `barriers_<sp>_min` | `blue_line_key, downstream_route_measure, wscode_ltree, localcode_ltree` | `frs_break_apply` (segmenting streams) | **NO** |
| **feature view** | `barriers_<sp>_unified` | `id_barrier AS barriers_<sp>_unified_id, barrier_source, blocks_species, geom, …` | `frs_network_features` (downstream walks) | **YES** |
| **persist table** | `<persist>.barriers` | `cols_barriers` shape | cross-WSG source of truth | YES (`id_barrier`) |

`barriers_<sp>_unified` is a **view over the persist `barriers` table**,
filtered `WHERE '<SP>' = ANY(blocks_species)`. Because it reads persist
(province-wide), it sees **cross-WSG** barriers — this is the link#152
fix (PARS drains through dams in PCEA/UPCE; those dams are only visible
via persist, never in PARS-local tables).

**Barrier ids are positional and stated.** Each source in
[`lnk_barriers_unify()`](https://newgraphenvironment.github.io/link/reference/lnk_barriers_unify.md)
numbers its rows by `(blue_line_key, downstream_route_measure)`
(gradient also by label; falls and user-definite also by the joined
`linear_feature_id`, because a point in the ~1 mm overlap of two FWA
segments joins both, as one USIK falls does), never
`row_number() OVER ()`, so two builds from the same inputs give every
barrier the same id (link#367; verified on ADMS and ELKR).

**No staged gradient or subsurface row is lost to its point.**
`FWA_LocateAlong()` is set-returning and returns no row for a measure in
the few-millimetre gap where an FWA segment’s upstream measure misses
the next segment’s start, so called in a SELECT list it silently dropped
the barrier (4 to 9 rows with a wscode per group in the \#326
cross-section, plus rows past a line’s last segment). The per-species
reduction still kept such a position, so the barriers above it went
unbroken while the access view, which lacked it, blocked them. Each
source now takes its point from `.lnk_sql_locate()`, which falls back to
interpolating on the line’s nearest segment and takes only
alias-qualified columns (a bare `blue_line_key` binds to the fallback’s
own FWA table). Falls and user-definite rows still need an FWA segment
containing their measure, to take its wscode, and the reduction joins
them the same way, so a gap point is left out of both alike (none in the
12 groups checked, \#326).

**The PSCIS pick (`.lnk_pipeline_pscis_build()`).** A PSCIS x stream
candidate joins every modelled crossing within 100 m on its blue line.
bcfishpass then keeps only the nearest instream one per PSCIS per blue
line, before the pick; link had skipped that step, and the pick fell to
encounter order between two modelled crossings on one feature (link#277:
two builds at main, minutes apart, picked a different modelled crossing
for 464 PSCIS). Step 3b ports it, with `modelled_crossing_id` breaking
its tie, and the pick’s order (`.lnk_pscis_pick_order`) ends on
`snap_at_segment_end, segment_downstream_route_measure DESC, linear_feature_id, modelled_xing_dist, modelled_crossing_id`.

**Where each PSCIS is placed is persisted (#529).** `<working>.pscis`
carries `match_source`: `snap` for a row the pick placed, `xref` for a
row Step 5 placed from the bundle’s
`pscis_modelledcrossings_streams_xref.csv` (the snap’s row for that
assessment is deleted first; the xref row leaves `name_score` and
`width_order_score` NULL).
[`lnk_persist_write()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_write.md)
copies the group’s rows into `<schema>.pscis` (`cols_pscis`; key
`stream_crossing_id, watershed_group_code`): the line, blue line and
measure, snap distance, modelled crossing, both scores and
`match_source`, for every placed assessment, barrier or not. A PSCIS
barrier (`barriers.id_barrier` is the raw `stream_crossing_id`) is built
from that row, so the two agree on line and measure, which
`study_area_verify.sql` checks from `-v pscis_from=` (0.96.0). A reader
joining PSCIS fields to segments reads this table, not its own copy of
the match. Its group is the placement’s, not the CSV row’s: an xref row
places an assessment by its modelled crossing’s or line’s group (BELA
203322 is placed in ATNA, measured in
`data-raw/logs/pscis_persist_529/`), and a join on the CSV’s group code
misses such rows. A CSV row places an assessment only when its modelled
crossing or line is in the group being built and exists on the host, and
the assessment is in the PSCIS source; the line-and-measure dedup after
the insert can still drop it. So an assessment the CSV names can lose
its snap row and get no xref row: the table holds where link placed each
assessment it placed, not one row per CSV entry. No `run_uid` is stored:
the group’s newest `<schema>.log` row names its build, as for every
persisted table.

**Snapping and ties (#478).**
[`lnk_points_snap()`](https://newgraphenvironment.github.io/link/reference/lnk_points_snap.md)
is
[`fresh::frs_point_snap()`](https://newgraphenvironment.github.io/fresh/reference/frs_point_snap.html)
with the input’s columns kept, so placeholder (`999.*`) streams are
never candidates (#313; the old guard was `!= '999'`, and 11 provincial
PSCIS picks sat on one). A point nearest to a vertex two segments share
is at exactly the same distance from both. Measures resolve
`[downstream, upstream)`, so in the PSCIS pick and the dam snap the tie
goes to the segment that **starts** at the vertex: first a candidate
whose snapped point is not its segment’s upstream end, then the higher
raw segment start, then the lower `linear_feature_id`. On one stream
that is fwapg’s rule (`fwa_indexpoint`) and fresh’s snap order. Across
two streams fwapg’s “higher measure” means nothing: it put one lower
Fraser barrier dam (Crescent Slough) at the top end of an unnamed line,
blocking 7,892 km instead of 7.7, and the start test keeps it at the
slough’s mouth. The whole-metre measure is never the tie key: two
segments meeting at a whole metre round equal on it. bcfishpass’s
`04_pscis.sql` ends on `linear_feature_id` alone, so this is a
departure. The snap’s own `candidate_rank` (fresh’s order) is not read
by the pick. Measured province-wide in `data-raw/logs/snap_tie_478/`.

`barriers_<sp>_min` is a **break-spec**: a present, modelled species’
post-lift natural barriers (gradient at its classes, falls, opt-in
subsurface flow, minus its overrides, plus user-definite) reduced to the
downstream-most position per flow path, as bcfishpass breaks (#326); a
species the bundle pauses adds none (#432). It was reduced before the
lifts until \#223, then held every position until \#326; the raw
post-lift table `barriers_<sp>` stays in the working schema for
diagnostics, and how this compares with bcfishpass is
`research/bcfp_segmentation_parity.md`. It has NO id column, so it
**cannot** feed `frs_network_features` / `barriers_per_sp`. (Tried in
\#196; failed with `barriers_bt_min_id does not exist`.)
`barriers_per_sp` mechanically requires the *feature view* shape.

### 2c. Observation breaks: where a fish record cuts a stream (link#396)

`observations` is the first break source
([`lnk_pipeline_break()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_break.md)),
built by `.lnk_pipeline_break_obs()` from the AOI’s filtered
`<schema>.observations` into `<schema>.observations_breaks`. Which
positions it holds is the bundle’s `pipeline: observation_breaks:`,
checked when the manifest loads:

| value | positions | bundles |
|----|----|----|
| `all` (also when absent) | every observation, rounded to the metre, as bcfishpass cuts | `bcfishpass`, `default_extrabreaks`, `default_rearbreaks` |
| `top_per_species` | on each `blue_line_key`, each species’ farthest-upstream observation | `default`, and `default_tuned` by inheritance |

`default_minimal` leaves `observations` out of `break_order`, so no
record cuts its streams and the key it inherits has no effect (#415).

**Which records, as which species, is the record rule** (§7, “The record
rule”, link#470). `<schema>.observations` and
`<schema>.observations_province` hold one row per record and species it
counts as: `species_code` the model species, `species_code_recorded` the
code it is filed under. So the cuts (`top_per_species` groups on the
model species: a `CCT` record and a `CT` record on one line share CT’s
top), code 2 and the lifts read one rule. Under `default` a 1985 chinook
record no longer cuts or makes code 2
(`observation_record_date: lift_floor`), and a DV record in the lower
Skeena no longer cuts as BT, though it still cuts as DV. Under
`bcfishpass` the cutthroat aliases (`CCT`, `ACT`, `CT/RB`) no longer
cut, as bcfishpass drops them. `default_extrabreaks` and
`default_rearbreaks` declare no tracker and lose CT alias admission the
same way; they resolve no tokens and are not run.

**What reads an observation break.** Only `access_<sp>` code 2
(“accessible, and the species is observed upstream”) against code 1. The
access walk
([`lnk_pipeline_access()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_access.md),
`frs_network_features(direction = "upstream", include_equivalents = FALSE, result = "distinct")`)
reads every group’s records itself (`<schema>.observations_province`,
since \#401), not the breaks table, and its same-line measure test
counts a record as upstream of a segment only when the record is at
least 1 m above the segment’s start (fwapg `fwa_upstream`, fresh’s 1 m
tolerance; clause 1 below). That is bcfishpass’s reading: its walk calls
`FWA_Upstream(…, False, 1)` (`load_streams_upstr_observations.sql`).
Breaks are rounded to the metre, so a break at a species’ top starts its
segment within 0.5 m of the record: that segment reads 1 (barring the
cases below) and the one ending there reads 2. So code 2 is a property
of a segment’s start. **What reads 2** is `fwa_upstream()`’s clauses
(fwapg; each first asks that the record’s watershed code descend from or
equal the segment’s):

1.  A record on the segment’s own line at least 1 m above its start.
    This is the only clause \#399 changed; `TRUE` read `start − 1`.
2.  A record on another line, by watershed codes alone. Where the
    segment’s watershed and local codes are equal, any other line whose
    watershed code descends from or equals the segment’s counts, except
    a distributary carrying the same two codes. Where they differ, a
    line counts when its watershed code is greater than the segment’s
    local code and does not descend from it (a tributary entering
    above), or when it has the same watershed code and a larger local
    code (fwapg’s “capture side channels”). None of this reads measure,
    so a tributary’s records count for every segment of the receiving
    line below its mouth.
3.  Where the segment’s two codes differ, the side-channel test also
    matches the segment’s own line, again ignoring measure, wherever
    local codes there do not rise with measure: on PARS line 359567332
    the segments starting at 182477 and 183194 m read BT 2 from the
    line’s top BT record at 182461 m.

**Which records count** is the bundle’s
`pipeline: observation_upstream:` (#401), checked when the manifest
loads and hashed into the `acc` token:

| value | a segment reads 2 when | bundles |
|----|----|----|
| `province` | a record of the species in any group is upstream | `default`, and `default_tuned` by inheritance |
| `group_gated` (also when absent) | as `province`, and a record of the segment’s own group, of any species, is also upstream | `bcfishpass` |

`group_gated` is what bcfishpass computes: its `spp` CTE collects the
species upstream from every group’s records, but the insert is
`spp INNER JOIN ids`, and `ids` is same-group only, so a segment with no
own-group record upstream gets no row and reads 1
(`load_streams_upstr_observations.sql`, `smnorris/bcfishpass@620dbe4`;
our fork’s draft for upstream is NewGraphEnvironment/bcfishpass#16).
Under it a main stem reads 1 below a group boundary until the group
holds a record above it. Before \#401 both bundles read the group’s own
records only (`<schema>.observations`), so such a main stem read 1 up to
its boundary whatever was recorded just upstream. Breaks still read the
group’s own records: a record in another group cannot cut this group’s
segments.

The walk asks fresh for each segment’s distinct species
(`result = "distinct"`, fresh#284), as bcfishpass’s
`SELECT DISTINCT segment, species_code`, and under `group_gated` one
existence walk over `<schema>.observations` for the gate. The array walk
it replaced returned every segment-record pair, and over every group’s
records a Fraser main-stem segment in LFRA has about 79,000 above it
(126,371 raw bcfishobs records under wscode `100`, 79,300 once each is
kept by its group’s presence). The distinct walk over every group’s
records costs less than the array walk over the group’s own did (LFRA 65
to 37 s, BULK 21 to 8 s, SETN 47 to 45 s;
`data-raw/logs/obs_province_401/walk_fresh_distinct.csv`).
[`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md)
drops `<schema>.observations_province` in an
[`on.exit()`](https://rdrr.io/r/base/on.exit.html). A kept working
schema holds it after a killed run (no
[`on.exit()`](https://rdrr.io/r/base/on.exit.html) runs) or a failed
DROP (a lost connection, inside
[`try()`](https://rdrr.io/r/base/try.html)), until the group’s next run
replaces it. A direct caller of
[`lnk_pipeline_prepare()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_prepare.md)
owns the drop. Built before and after on six `default` and three
`bcfishpass` groups, only code 1 to 2 moved, each piece under a record
of the species from another group: 25.98 km under `default` (LNTH BT
12.25 km, 3.6 % of its observed km, the most) and 0.05 km under
`bcfishpass`, whose gate holds most of it back
(`data-raw/logs/obs_province_401/`).

Each species’ top is a break in both bundles (under `all` every record
is), so normally the segment starting at the top reads 1, and the
boundary sits on the highest record (#399). Clauses 2 and 3 can keep 2
above it. So can a top within 1 m of an FWA line end, which does not
cut. Observations are the first break source and all go to one
`frs_break_apply()` call, which tests a break only against the ends that
existed before it, so another record’s break never blocks one. The
boundary is then that end if it lies above the record or less than 1 m
below it, else the next end above (ELKR: a BT record 1 m above its
line’s start reads 2 to the line’s first end, 112 m up). Until \#399 the
walk passed `TRUE`, which counts a record at start − 1 or above, so the
segment starting at a species’ top still read 2 and the species turned
at the first cut more than 1 m above its top, whatever made that cut
(#396’s measurements below were made under that reading). Built before
and after \#399 on five `default` groups and two `bcfishpass` groups,
only that code moved: 346.6 and 93.6 km of 2 to 1, at most 5.4 % of a
species’ observed km, every piece at a record, with segments, barrier
flags, mapping codes and habitat unchanged
(`data-raw/logs/record_at_start_399/`), and the `bcfishpass` builds’
observed km now equal bcfishpass’s (steelhead excepted, whose reference
codes it from sockeye records). Lifts count observations point against
point
([`lnk_barrier_overrides()`](https://newgraphenvironment.github.io/link/reference/lnk_barrier_overrides.md)),
and the mapping code and habitat gate read `has_barriers_<sp>_dnstr` and
`access = 0` against `> 0`; none needs a break. Until \#403 nothing in
link told 2 from 1 (every reader tested `IN (1, 2)`, `> 0` or `= 0`;
`data-raw/logs/observation_breaks_396/readers_code2.md`). Now
[`lnk_rollup_wsg()`](https://newgraphenvironment.github.io/link/reference/lnk_rollup_wsg.md)’s
default `accessible_observed_km` / `accessible_unobserved_km` do, as
bcfishpass’s `aw_linear_summary()` does on its own tables
(`length_naturallyaccessible_obsrvd_<sp>` / `_model_<sp>`), and the
habitat export, the map tiles and the review set carry the code itself.

**The access changes follow from one fact: a segment’s codes depend only
on where it starts.** Both tests in the walk are monotone in the start:
the same-line measure test counts a record when its measure is at least
start + 1 (start − 1 before \#399), a barrier as downstream when at most
start + 1, the code clauses read only codes, which are constant within
an FWA feature, and a segment never spans a confluence (FWA ends cut in
every build), so the tributary tests are constant within one: a
tributary’s records count for every segment of the feature below its
mouth, whatever its start, and for no segment above. So when a break
goes and a segment now starts lower, its upper part can only open or
gain “observed upstream”; when a segment now starts higher, the reverse.
Fewer observation breaks mostly move starts down (measured by \#396,
under the reading before \#399):

- **1 to 2 at a species’ top**, the main change. Where a removed
  record’s rounded position lay more than 1 m above X’s raw top and
  below the next kept cut, the segment starting at X’s top swallows it
  and reads X = 2 above it.
- **Blocked to open,** where a merged segment’s lower start puts a
  barrier more than 1 m above it.

**Some starts move up, because the 1 m rules stack near a removed
break.** Breaks are rounded to the metre while the walk compares raw
measures, and a later source cuts only more than 1 m from the current
segment ends
([`fresh::frs_break_apply()`](https://newgraphenvironment.github.io/fresh/reference/frs_break_apply.html)),
observations being the first source. So while an observation cut stands,
a barrier, crossing or other break within 1 m of it does not cut; once
the observation goes, that break cuts at its own position, up to about 2
m higher. A start that rises can turn a 1 m sliver or a whole segment
from open to blocked (a barrier 1 to 1.5 m above the observation cut:
the metre-rounding defect of link#349, fresh#258) or from 2 to 1 (a
released break about 2 m above X’s top).

The recompute
([`lnk_access()`](https://newgraphenvironment.github.io/link/reference/lnk_access.md))
passes no observations and keeps a prior 2, so a recompute after a
re-model keeps these.
`data-raw/logs/observation_breaks_396/pre_post_diff.R` checks the
direction rule on every piece: any change against the direction its
start moved, or with the start unmoved, is a defect. Under the reading
before \#399, the set that would have kept nearly every turn to 1 where
`all` put it was smaller than the tops: per species, the lowest record
of any species more than 1 m above its raw top (`exact_set.sql`). It was
near-exact, not exact, and dropped: the tops stay, because putting each
species’ boundary at its highest record (#399) needs exactly them; since
\#399 that set no longer reproduces `all`, which now normally turns each
species at its own top. `research/observation_breaks.md` has the counts.

**Omitting `observations` from `break_order`** removes its segmentation
only: code 2 is still computed, at the resolution of the segments left.

**The validator** attaches an observation to the segment starting within
1 m of it, else the one holding it, so it scores the same records
whatever breaks a bundle takes. Capture shares still move with
segmentation (merged segments take a new gradient).

------------------------------------------------------------------------

## 3. Access: `lnk_pipeline_access()`

Computes `<schema>.streams_access` — per-segment, per-species
accessibility plus downstream barrier-source flags. Two distinct inputs,
two distinct roles:

- **`barriers_per_sp`** — named list `sp → barriers_<sp>_access` (#200;
  was `_unified` pre-v0.40.4). Drives `has_barriers_<sp>_dnstr` (is a
  blocking *natural* barrier downstream for this species,
  override-applied). This is **accessibility** — feeds `accessible` in
  mapping_code. NATURAL-only + override-filtered + user_definite (§5) —
  dams are NOT here. Each table’s feature id is derived as `<table>_id`
  and passed to `frs_network_features`.
- **`barrier_sources`** — named list of source-typed feature tables
  (`anthropogenic`, `pscis`, `dams`, `remediations`). Drives the
  `has_barriers_<source>_dnstr` / `dam_dnstr_ind` /
  `remediated_dnstr_ind` flags. This is **classification** (what *kind*
  of barrier is downstream), NOT accessibility. Feeds token2
  (DAM/MODELLED/ASSESSED/…).

The output flag columns
(`has_barriers_{anthropogenic,pscis,dams,remediations}_dnstr`,
`dam_dnstr_ind`, `remediated_dnstr_ind`) MUST be persisted — see §6
gotcha.

### How the walks run (link#394)

Each table is walked once by
[`fresh::frs_network_features()`](https://newgraphenvironment.github.io/fresh/reference/frs_network_features.html),
and the walk asks only for what the step reads (fresh ≥ 0.47.0):

- **Arrays (`result = "ids"`)** for `anthropogenic` and `dams` when both
  are given (`dam_dnstr_ind` reads the first anthropogenic id and looks
  it up in the dams array), and for `remediations` when
  `crossings_table` is set (`remediated_dnstr_ind`). A table given in
  one of those roles is walked as arrays even where it also serves as a
  species table.
- **Existence (`result = "exists"`)** for everything else: the
  per-species views and `pscis`, which are read only as
  `id %in% result$id`. Same join and answer, reduced to distinct
  segments instead of arrays. The join still enumerates every pair, so
  an output-bound group gains little (SETN 1.2×).
- **Distinct species (`result = "distinct"`)** for the upstream
  observation walk (§2c), at model time only: a recompute passes no
  observations.
- **One walk per distinct barrier set.** The species views over one
  barriers table often hold the same rows (CHWK’s CH, CM, CO, PK and SK
  views). Before walking, `.lnk_walk_keys()` digests each existence
  table’s rows that `fwa_downstream()` could admit from this group: on
  one of its blue lines, or with a wscode equal to an ancestor of a
  group segment’s, every column the walk reads, as record text in `C`
  order. Tables with equal keys share one walk. The key assumes nothing
  the walks read changes during the group’s access step, which is
  \#374’s readiness rule: those rows belong to groups that have landed.

Measured on SALR, CHWK, LFRA and SETN
(`data-raw/logs/recompute_access_394/`): with fresh 0.44.0’s walks the
access step took 27, 535, 1,146 and 764 s. With the prefilter (fresh
0.47.0) it took 3.9, 21.5, 89.5 and 347 s. With existence walks it took
4.0, 19.6, 74.5 and 292 s. With one walk per distinct set it took 4.0,
9.3, 35.3 and 136.5 s. Every output digest was identical.

### `accessible` is settled from `streams_access` (link#349)

Two columns answer “is this segment accessible to ”, and they used to
disagree: `streams_habitat_<sp>.accessible` is fresh’s, computed in
`frs_habitat_classify()` and gating `spawning` / `rearing` /
`lake_rearing` / `wetland_rearing` there; `streams_access.access_<sp>`
(and `has_barriers_<sp>_dnstr`) is link’s, built by this section’s
[`lnk_pipeline_access()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_access.md).
**`access_<sp>` is authoritative.** On `fresh_default` as built
2026-10-17 (241 groups, before the gate) fresh said accessible where
link said blocked on 1.6–3.5 % of most species’ accessible segments, 17
% of RB’s and 90 % of KO’s, for four reasons
(`data-raw/access_disagree_349.R`, `research/access_columns.md`):

|  | mechanism | fixed by |
|----|----|----|
| A | fresh’s breaks are rounded to the metre (`.lnk_pipeline_classify_build_breaks()`); a gradient barrier mm below a segment start lands above it, and fresh’s `b.drm <= s.drm` misses it | the gate |
| A′ | a barrier 0–5 mm *above* the start: link’s `fwa_downstream(…, 1)` blocks by the barrier’s ltree, fresh’s exact `<=` never | the gate |
| B | fresh’s breaks are filtered to the group; a blocking barrier downstream in another group is invisible to it | the gate |
| C | lifts counted only the group’s own observations (§5), so barriers on lines several groups share stayed un-lifted (the Peace dam faces for RB, KO, and BT above UKEC) | province-wide counting (§5), plus an RB rule in `default` |

**The gate,
[`lnk_habitat_gate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_gate.md)**:
where `access_<sp>` = 0, the five flags go FALSE on the **persist**
per-species tables; rows `user_habitat_classification` marks keep
`spawning` / `rearing` (known habitat, as `frs_habitat_overlay()` forces
it), `accessible` still goes FALSE. A segment is matched to a known row
as the overlay matched it: same blue line, and the bundle’s
`pipeline: habitat_range_mode` (#573; `contain` when absent: the
segment’s measures inside the row’s; `contain_round`: the same on
measures rounded to the metre, bcfishpass’s join; `overlap`: any overlap
past 1 cm). `default` and its family set `contain_round` (owner, \#603,
\#608); a child writing `habitat_range_mode: ~` drops the key and goes
back to `contain`, where `break_order: ~` is refused. The gate holds its
own copy of fresh’s predicate (`.lnk_range_pred()`, held equal to
fresh’s `.frs_range_pred()` by a test) and reads the mode from the
overlay table `.lnk_habitat_gate_overlay()` hands every caller
(`attr(, "range_mode")`), so no caller passes it. It runs in
[`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md)
after the second persist (so mapping codes are built from persist after
it), in `wsg_recompute_one.R` after `lnk_access(merge = TRUE)`, and in
`habitat_variants_build.R`’s recompute and variant persists. Counts land
on `log` / `log_recompute` (`habitat_gate_{n,km,lifted,species}`), and
`study_area_verify.sql` raises if any run group holds
`accessible AND access_<sp> = 0`.

- **Never on the working tables.** `habitat_variants_build.R` digests
  `working_<wsg>.streams_habitat` after a run and asserts classify +
  connect reproduce it.
- **One-way.** `lnk_access(merge = TRUE)` can lift a segment (0 → 1),
  and the gate cannot give its habitat back: only a re-model of the
  group does. The recompute snapshots access first and counts such
  segments as `habitat_gate_lifted`; `wsg_recompute_one.R` prints “need
  a re-model” when it is non-zero.
- **On a dispatch the model leg does not gate.** `study_area_run.sh`
  exports `LNK_HABITAT_GATE=0` on both legs
  (`lnk_pipeline_run(habitat_gate = FALSE)`): a group modelled on one
  host reads other hosts’ barriers and overrides as that host holds
  them, possibly a previous run’s, and a one-way gate there would blank
  habitat the recompute then lifts. The recompute settles every group on
  final access, and so does the re-model command §8d prints for a run’s
  missing groups. A single-group `wsg_run_one.R` gates at model time.
  (The legacy `wsgs_dispatch.sh` path, which settled on the access it
  shipped, was retired in 0.89.0.)
- **Schemas built before it are unsettled.** A recompute settles one
  (`bash data-raw/study_area_run.sh --recompute-only --run-uid=<uid> --config=<config> --schema=<schema>`,
  §8d), but re-model first, then gate: a re-gate settles on today’s
  access, and a later re-model of a barrier-holding group (the
  province-wide lifts, the RB rule) lifts segments upstream whose
  habitat the re-gate already blanked; only re-modelling each of those
  groups restores it. `study_area_verify.sql` fails on such a group (the
  newest recompute’s `habitat_gate_lifted`).
- **The gate is what settles A and A′.** Fixing them at classify time
  would take a tolerance on fresh’s predicate and its override match,
  plus dropping link’s rounding in prepare and classify together; fresh
  closed the tolerance as not planned (NewGraphEnvironment/fresh#258,
  2026-12-03). The gate is needed for B anyway, which cannot be seen at
  classify time on a multi-host run.

------------------------------------------------------------------------

## 4. mapping_code tokens: `lnk_pipeline_mapping_code()`

Token format:
`{ACCESS|SPAWN|REAR|""};{NONE|DAM|MODELLED|ASSESSED|REMEDIATED}[;INTERMITTENT]`

For each species, per segment (`R/lnk_pipeline_mapping_code.R`; token 2
from `R/lnk_mapping_code_rules.R`):

    accessible = !has_barriers_<sp>_dnstr  &  has_data        # from barriers_per_sp

    token1 (non-spawn-only):
      ACCESS  if accessible AND spawning==0 AND rearing==0     # accessible, no habitat
      SPAWN   elif spawning > 0                                # ← fires regardless of access
      REAR    elif spawning==0 AND rearing > 0                 # ← fires regardless of access
      else NA

    token2 = ifelse(accessible, mc_barrier, NA)                # ← GATED on accessible
    token3 = ifelse(accessible & intermittent, "INTERMITTENT", NA)

    mc_barrier: the bundle's parameters_mapping_code_rules.csv (link#197), per
    residence, rows in precedence order, first matching `when` wins:
      REMEDIATED if any_remed
      DAM        elif any_dam_resident (next barrier down is a dam) / any_dam_anadr (any dam)
      ASSESSED   elif any_anth & any_pscis & !dam (resident) / elif any_pscis (anadr)
      MODELLED   elif any_anth
      NONE       TRUE

**The barrier token is rules, not code (link#197).** `default` and
`bcfishpass` declare `parameters_mapping_code_rules.csv` (`residence`,
`precedence`, `token`, `when`); a bundle that declares none, or a call
with no `cfg`, reads the package copy,
`inst/extdata/parameters_mapping_code_rules.csv`. `when` uses five
aliases of the access columns (`.lnk_mc_alias_values()`: `any_anth`,
`any_pscis`, `any_dam_resident` = `dam_dnstr_ind` else
`has_barriers_dams_dnstr`, `any_dam_anadr`, `any_remed` =
`remediated_dnstr_ind` else `has_remediated_dnstr`; a missing column or
NA cell is FALSE), `&`, `|`, `!`, parentheses and `TRUE`, and each
residence ends on `TRUE`, so every accessible segment gets a token.
Tokens are upper case and never ACCESS, SPAWN, REAR or INTERMITTENT.
Adding a token is a row; the persisted source-flag columns stay a code
list (`.lnk_cols_streams_access_source_flags()`). The shipped rules
reproduce the 0.94.0 chains on every alias and raw-column combination
(`test-lnk_mapping_code_rules.R`) and the persisted codes of eight
groups (`data-raw/logs/mapping_code_rules_477/`).

**Which species read which chain** comes from `species_resident`,
`species_anadromous`, `species_spawn_only`; each left `NULL` is taken
from `cfg`’s `dimensions.csv` over `cfg$species` (`.lnk_mc_species()`,
link#512), or with no `cfg` from bcfishpass’s sets. A species in both
sets is refused. A species with no `spawning_<sp>` / `rearing_<sp>`
column reads 0 (link#153); `presence` may be an `lnk_presence` object or
a named logical vector (link#351).

Note the asymmetry: **SPAWN/REAR fire on habitat presence regardless of
accessibility**, but **token2 (the barrier descriptor) is suppressed
when the segment is inaccessible**.

`no_data` (NA `has_barriers_<sp>_dnstr`) → emit `""`. Species absent
from the WSG (via `presence`) → emit `""` for all rows.

------------------------------------------------------------------------

## 5. The per-species access set — how bcfp does it (and where link diverges)

This is THE thing to understand. Source of truth, read 2026-05-23 from
`smnorris/bcfishpass@v0.7.15` (read-only via `gh api`):

- `model/01_access/sql/model_access_bt.sql` — builds
  `bcfishpass.barriers_bt`
- `model/01_access/sql/load_streams_access.sql` — rolls per-species
  barriers downstream into `streams_access`
- `model/02_habitat_linear/sql/load_streams_mapping_code.sql` — token
  assembly

### bcfp’s `barriers_<sp>` = natural-only, species-specific, override-filtered

`barriers_bt` (the per-species set that drives accessibility) is built
as:

    ( barriers_gradient WHERE barrier_type IN ('GRADIENT_25','GRADIENT_30')   -- ≥ BT's 25% threshold
      ∪ barriers_falls
      ∪ barriers_subsurfaceflow )
      MINUS barriers with any upstream BT/salmon/steelhead OBSERVATION   -- "fish above ⟹ passable"
      MINUS barriers with any upstream confirmed HABITAT (user_habitat_classification)
      ∪ ALL barriers_user_definite                                      -- user hard barriers, never overridden

Salmon use the lower gradient classes; that’s the per-species axis.
**Dams, PSCIS, and modelled crossings are NOT in `barriers_<sp>` at
all.** They never make a segment inaccessible.

Anthropogenic barriers live in a SEPARATE axis: `streams_access` carries
both `barriers_<sp>_dnstr` (per-species access, natural+definite) AND
`barriers_anthropogenic_dnstr` / `barriers_dams_dnstr` /
`barriers_pscis_dnstr` (descriptors).
`dam_dnstr_ind = array[barriers_anthropogenic_dnstr[1]] && barriers_dams_dnstr`
— “is the next downstream anthropogenic barrier a dam?”.

### How bcfp emits `SPAWN;DAM`

mapping_code (`load_streams_mapping_code.sql`) gates the barrier token
on `barriers_bt_dnstr = array[]::text[]` (accessible) — **identical to
link’s `ifelse(accessible, mc_barrier, NA)`**. So `SPAWN;DAM` happens
when: `barriers_bt_dnstr = []` (no NATURAL barrier downstream →
accessible) AND `spawning_bt > 0` (token1 SPAWN) AND
`dam_dnstr_ind = true` (a dam is downstream → token2 DAM). The dam
doesn’t block access; it annotates it.

### Where link diverged, and how \#200/v0.40.4 fixed it

The \#196 bug was: `barriers_per_sp = barriers_<sp>_unified` = **all**
barriers (incl dams, PSCIS, modelled) WHERE species ∈ `blocks_species`
(§2a). Two wrongs, both now fixed:

1.  **Wrong content** (FIXED). It included dams/anthropogenic; bcfp’s
    `barriers_<sp>` is natural-only. Every PARS segment below a dam read
    `has_barriers_bt_dnstr = TRUE` → `accessible = FALSE` → token2
    `;DAM` suppressed → bare `SPAWN`.
2.  **No override applied** (FIXED). bcfp removes barriers with upstream
    observations / confirmed habitat. link’s `lnk_barrier_overrides`
    (`lnk_pipeline_prepare.R:519`) output `<schema>.barrier_overrides`
    fed only `lnk_pipeline_classify` (habitat), NOT the access path.

**The fix (#200/v0.40.4) — all three access inputs persisted
province-wide:**

- `barriers_per_sp` now points at `<schema>.barriers_<sp>_access`
  (`lnk_barriers_views`): feature-shaped (has-id, §2b), NATURAL only
  (`barrier_source IN ('GRADIENT','FALLS','SUBSURFACE_FLOW','USER_DEFINITE')`
  — gradient-at-species-threshold is already encoded in
  `blocks_species`), MINUS the override (anti-join `barrier_overrides`),
  with `USER_DEFINITE` override-exempt. Dams stay in `barrier_sources` →
  token2 only.
- `user_barriers_definite` is now a `USER_DEFINITE` family in
  `lnk_barriers_unify` (persist `barriers`), ltree-resolved via the same
  FWA join the FALLS branch uses (mirrors bcfp
  `barriers_user_definite.sql`).
- `barrier_overrides` is now persisted province-wide
  (`<persist>.barrier_overrides`, `lnk_persist_init` +
  `lnk_persist_write`). Because the access view reads persist
  (cross-WSG) barriers, the override must also be province-wide so a
  natural barrier in *any* WSG a downstream walk crosses is lifted
  correctly. Persist PK is
  `(blue_line_key, downstream_route_measure, species_code, watershed_group_code)`
  — boundary-stream override positions are computed by two adjacent WSG
  runs, so WSG must be in the key.

**Provincial-accumulation property** (do not forget): a single-WSG run
only sees WSGs already in persist. PARS only emits `;DAM` once PCEA+UPCE
(which hold the Bennett/Peace Canyon dams PARS drains through) are
persisted. This is identical to bcfp’s accumulated `barriers_<sp>` and
to link’s natural-barrier persistence (link#152) — handled by the
provincial orchestrator.

**Validated (v0.40.4):** PARS BT 98.95%, LFRA BT 97.77% / CO 97.90%
per-segment vs `fresh.streams_vw_bcfp`. Residual ~1-2% is token1
habitat-presence (`ACCESS`↔︎`SPAWN`/`REAR`, dimensions/rules), not the
dam-access fix.

What does **NOT** work (rejected during \#196): `barriers_<sp>_min`
(break-spec, no id, §2b) — its *content* (gradient+falls) is close, but
it cannot feed `frs_network_features`.

### Does dam blocking “depend on species”? (recurring question)

Two senses, keep them apart:

- **Access (does a dam make a segment inaccessible):** NO — confirmed
  across both bcfp models (`model_access_bt.sql` uses `GRADIENT_25/30`;
  `model_access_ch_cm_co_pk_sk.sql` uses `GRADIENT_15/20/25/30`). **No
  species’ access set contains dams.** Accessibility *is*
  species-specific, but via two levers that **already live in
  `parameters_fresh.csv`** — you do NOT add dam rules to match bcfp:
  - `access_gradient_max` → gradient class per species (salmon 0.15, BT
    0.25).
  - `observation_threshold` / `observation_date_min` /
    `observation_species` → the override. These match bcfp exactly: BT
    row = threshold 1, date 1900, species `BT;CH;CO;SK;PK;CM;ST` (bcfp:
    ≥1 obs, BT+salmon+steelhead, “passable by salmon ⟹ passable by BT”);
    CH row = threshold 5, records after 1990-01-01 (written 1990-01-02,
    \#426), species `CH;CM;CO;PK;SK` (bcfp: \>5 obs since 1990). Both
    reach access since \#200: `barriers_<sp>_access` leaves out what
    `barrier_overrides` lifts (above).
- **Descriptor (token2):** YES, species-class-specific and already in
  link — resident (`mcbi_r`: next-downstream-dam, sequence-aware via
  `dam_dnstr_ind`) vs anadromous (`mcbi_a`: any dam downstream via
  `barriers_dams_dnstr`).

**Extend-vs-reproduce fork — “dam override”:** many CABD dams exist on
paper but are passable (decommissioned, partial, fishway-equipped, or
fish demonstrably above). The *general* version of this — let a dam be
overridden out of the relevant set by evidence — should **reuse the
existing override machinery** (`lnk_barrier_overrides`: observations /
confirmed habitat / control), NOT a bespoke fishway-passability model.
The CABD `passability_status` mapping already drops `Passable` dams
(`barrier_status='PASSABLE'`); “dam override” extends the same
evidence-based rules to the rest. Call it **dam-override** (the
situation varies — fishway is just one case; the name shouldn’t bake in
the mechanism). This is a **departure from bcfp** (bcfp keeps all dams
as descriptors and never overrides them per-species) and an opt-in axis
— it breaks the exact-reproduction bar (CLAUDE.md), so decide
deliberately: match bcfp first (wiring fix above), then layer
dam-override on the same rules engine.

### Validation WSGs (dam-influenced)

bcfp dams by WSG (from `fresh.crossings_vw_bcfp`): the canonical dam +
anadromous-above test is **LFRA** (Lower Fraser) — Coquitlam, Alouette,
Stave Falls, Ruskin dams, all classic sockeye-reintroduction-above-dam
cases where the observation override drives above-dam access. **PARS**
(resident/BT, drains through Bennett=PCEA / Peace Canyon=UPCE) covers
the resident flavor. Validate the access fix on **PARS + LFRA together**
— resident + anadromous, two dam systems, exercises both
`mcbi_r`/`mcbi_a` paths.

### Design implication: `blocks_species` is probably the wrong abstraction

bcfp has no binary “blocks_species” predicate. It keeps two orthogonal
axes: **natural access** (per-species, gradient-typed,
observation/habitat-overridden) and **anthropogenic descriptor**
(dam/pscis/modelled, passability-typed). link’s `blocks_species text[]`
collapses both into one set computed once at unify time — which (a)
bakes dams into access wrongly, and (b) loses the override (computed
later). A redesign that carries barrier *ingredients* (type, gradient
class, passability, fishway) and classifies access *late and
per-context* — the way fresh’s `label` / `label_block` gradation already
allows — is the abstract-system direction. Not yet scoped; candidate
issue.

------------------------------------------------------------------------

### Observation lifts count province-wide (link#349)

bcfishpass counts a barrier’s upstream observations over **every**
group’s records (`bcfishpass.observations`, each kept by its own group’s
presence; `smnorris/bcfishpass@620dbe4` `load_observations.sql` +
`model_access_bt.sql`). link counted only the AOI’s
(`<schema>.observations`), so a barrier on a line several groups share,
then persisted under each (the Peace rows sat under FINA, LPCE, PCEA and
UPCE; since link#479 one group holds each gradient position, “One holder
per position” below), was lifted only if one holding group had enough
records *inside itself*. Since \#349 `.lnk_pipeline_prep_observations()`
also builds `<schema>.observations_province` (every group’s records by
its own presence, minus exclusions, GiST on the ltrees) and
[`lnk_barrier_overrides()`](https://newgraphenvironment.github.io/link/reference/lnk_barrier_overrides.md)
counts over it. Since \#401 the access walk reads it too, for code 2
(§2c, “Which records count”); `<schema>.observations` stays AOI-scoped
for the observation break source and `group_gated`’s gate. Cost: ~4 s
per group to build both tables, no change to the override step (DUNC,
CARP). `default`’s RB row gained a rule shaped like BT’s (one RB record;
since link#501 steelhead records count as RB where RB is marked
present); before it RB had no rule and nothing lifted for it.

**An undated record never counts toward a lift.** A row whose
`observation_date_min` is empty reads as `1900-01-01`
(`R/lnk_barrier_overrides.R`), and `observation_date >= '1900-01-01'` is
not true for a NULL date. A floor is inclusive (`>=`); the `bcfishpass`
bundle writes its salmon and steelhead floors as `1990-01-02`, so it
keeps a record dated after 1990-01-01, as bcfishpass’s
`model_access_*.sql` do (`smnorris/bcfishpass@3bd2824`, link#426;
`observation_date` is a `date`, so the two read the same records).
`default` keeps `1990-01-01`: a date of 1 January usually stands for
“sometime in 1990”, inside a 1990 floor.

**Which records a lift reads is the record rule** (§7, “The record
rule”, link#470): a lift counts the rows of every species its
`observation_species` names, each already held to that species’ code
mapping and, under `observation_record_date: lift_floor`, its date
floor.

**What each lift rests on** (link#434). Given `evidence =`,
[`lnk_barrier_overrides()`](https://newgraphenvironment.github.io/link/reference/lnk_barrier_overrides.md)
also writes one row per lifted barrier, species and evidence record: an
observation lift lists each record that met the rule (`evidence_key` its
`observation_key`, the code it is filed under, its date and its own
group, which can be a group upstream) with the rule as applied
(threshold, floor, species list, buffer); a habitat lift lists each
confirming habitat row. The pipeline persists it as
`<persist>.barrier_override_evidence`, per group like
`barrier_overrides`, so a study that scores records against access can
recount a lift without the record being scored, rather than
re-implementing the override. Each species’ (barrier, record) pairs are
built once, in a temp table the lift and its evidence both read, so the
`fwa_upstream()` join runs once. `study_area_verify.sql` holds each
group’s evidence equal to its `barrier_overrides` (groups built at
0.84.0 on) and every observation lift at or above its threshold of
distinct records.

**Several lift rules per species (link#236).**
`.lnk_lift_rules(cfg, loaded)` is the one reader of every rule: each
species’ `parameters_fresh.csv` row is rule `own` (its
`observation_date_min` is also the species’ record floor, so it stays
there), and a bundle’s `parameters_barrier_lifts.csv` adds further
rules.
[`lnk_barrier_overrides()`](https://newgraphenvironment.github.io/link/reference/lnk_barrier_overrides.md)
loops rules: a barrier is lifted for a species where any of its rules is
met, and the records of two rules never add together. Habitat lifts run
once per species, on rule `own`. Each evidence row names its rule in
`lift_rule` (`own`, a further rule’s name, or `habitat`), now part of
the evidence table’s key, so one record counted under two rules has two
rows;
[`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md)
migrates an existing table (add, fill, not null, new key, in one
transaction) and `schema_consolidate.R` refuses a destination that has
not been migrated. The reader refuses a duplicate rule, a rule named
`own`, an unknown species, `barrier_kinds` other than `natural` and,
under `observation_record_date: lift_floor`, a rule whose listed
species’ floors differ from its own; it is reached from the record rule,
so the vocabulary refuses before a run opens. The run log snapshots
further rules (`log_parameters_barrier_lifts`); the `acc` spec digests
them. `default` declares one (link#535, `acc-v9`): BT rule `salmon`, two
or more salmon records (CH, CM, CO, PK, SK; steelhead left out) since
1990, control applied, inherited by every bundle that extends `default`,
directly or through a parent; `bcfishpass` declares none.

**One holder per position, and controls by position (link#386).** A
gradient barrier is found by every group scanning its line
(`streams_blk`: every line with a non-6010 segment in the group), and
until 0.93.0 every scanner persisted it, so 1,224 positions on the 259
lines that touch more than one group were held by up to 13 groups each
(`data-raw/logs/barrier_copies_386/`), and a control row, filed under
one group, pruned or locked only that group’s copy (LSAL’s Salmon River
row was defeated by SALR’s and TABR’s copies and their lifts). Now every
control row is staged whatever group it is filed under, as bcfishpass
joins its control table (`barriers_gradient.sql` at
`smnorris/bcfishpass@3bd2824`), and the working tables stay whole-line,
so a group’s working lift at any position equals the owner’s. The
**owner** is taken once, in `.lnk_pipeline_prep_locate()`: the group of
the segment the position sits on (lowest downstream measure, then
`linear_feature_id`, for the ~1 mm overlap; the nearest segment for a
measure in the gap).
[`lnk_barriers_unify()`](https://newgraphenvironment.github.io/link/reference/lnk_barriers_unify.md)
keeps a gradient row only in its owner, or, where the owner would never
hold it (no modelled species there, or it does not scan the line), in
the lowest-coded modelled scanner (`.lnk_sql_gradient_held()`).
[`lnk_persist_write()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_write.md)
writes an override or evidence row only beside a natural barrier the
group holds within 1 m (`.lnk_sql_override_held()`), never by the owner
of the override’s rounded position, which can fall on the neighbour’s
side of a boundary. A reader does the same: join `barrier_overrides` to
`barriers` by line and a 1 m window, since few overrides sit exactly on
their barrier (1,681 of 44,069 on 2026-11-12). Falls and user-definite
rows were already filed by their files’ groups, which own every one in
`default`.

The count is of distinct records (`count(DISTINCT o.observation_key)`,
link#367): `natural_barriers` can hold one position twice (a point where
two FWA segments overlap, or a falls and a gradient barrier that round
to one metre), and each copy joins the same records.

### The presence table is checked against the records (link#402)

Every observation table above starts from `wsg_species_presence.csv`: a
record survives only where its own group marks its species `t` (as
written).
[`lnk_presence()`](https://newgraphenvironment.github.io/link/reference/lnk_presence.md)‘s
promotion reaches only `.lnk_pipeline_prep_minimal()`, where a promoted
species the bundle models breaks the streams at its barriers;
classification, access and mapping code follow the cell as written
([`lnk_pipeline_species()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_species.md)).
So an unmarked cell silently discards that species’ records for breaks,
code 2 and every group’s lifts. `data-raw/wsg_species_presence_check.R`
judges `default`’s table cell by cell, on bcfishobs’s records and the
bundle’s own (`observations_link.csv`, read through the one relation
`.lnk_observation_source()` builds, which `.lnk_presence_measures()`
takes as its `observations`; link#542), so a link record supports a cell
and is named among its sources (`.lnk_presence_check()`: at least one
record since 1950, releases tagged as bcfishpass tags them and
`observation_exclusions.csv` out, the tracker’s alias codes read as
their species, `species_pooling.csv` applied) and merges each
disagreement into `configs/default/wsg_species_presence_review.csv` as
`pending`. The operator decides each row; an `add`, a `remove`, or a
`keep` that leaves a cell where bcfishpass’s copy differs, is a row in
`overrides/wsg_species_presence_overlay.csv` (the table is bcfishpass’s
copy since link#431; see “Copies and overlays”, §7), whose `reason`
opens with the decision and the story’s first sentence. A changed cell
moves the `acc` token (§6b). The tracker is **not** declared under
`files:`: a declared file enters `config_hash`, so after a review edit
link reads every earlier build as another bundle:
`recompute_readers_check.R` refuses to recompute the groups outside a
partial run that read it (`config_changed_since_run`; the run’s own
groups still recompute), and an export of an earlier build ships its
habitat without the bundle files (“bundle has changed since the build”).
Since link#470 the alias codes `default`’s tracker lists count as their
species in the pipeline and the check alike (summer and winter steelhead
`SST`, `WST`; anadromous char `ADV`, `ABT`; the cutthroat aliases;
`BT/DV` and `DV/BT` where DV pools into BT); `RB/CT` counts as nothing,
and `alias_sensitivity.csv`, which reported what counting them would
change, is no longer written. Findings: `research/species_presence.md`.

Before a record counts, it is measured, not judged (operator,
2026-10-31): `.lnk_presence_measures()` (`R/lnk_presence_measures.R`)
gives each record its own 50k code’s groups, elevation, major drainage,
the nearest natural barrier below that blocks it (anadromous species and
KO) with the counting records of its lift pool above it, presence
ignored, a rearing lake above that barrier for KO, lake and main-stem
placement, and a historical distribution zone
(`data-raw/presence_evidence_load.R`). `.lnk_presence_cell_measures()`
rolls them up per cell with distinct sites, waterbodies and years, and
the story of each cell with records of its own species carries them.
Lifts are not read: `barrier_overrides` counts only records of species a
group marks present, so it cannot judge an absent cell. FWA lake
polygons carry no local code, so a lake is placed upstream of a barrier
by the stream segments through it. `fwa_downstream(a, b)` is true when b
is downstream of a: the record goes first. The rules that would fail a
record are the operator’s, set from `measures.csv` and `recall.csv`
(what each measure sees of the 67 known `data_error` records).

## 6. Gotchas that have cost real time

- **A wide table built for another species set heals forward only.**
  [`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md)
  adds a missing species’ `streams_access` / `streams_mapping_code`
  columns (`.lnk_wide_species_align()`, link#204: catalog first,
  `ADD COLUMN IF NOT EXISTS` under a 30 s `lock_timeout`) and names
  extra species columns once per session, keeping them. Run it once at a
  quiet time before a run that adds a species: the add takes an ACCESS
  EXCLUSIVE lock.
- **Persist column changes are a matched pair.** Adding a column to
  `streams_access` / `streams_mapping_code` means editing **two
  independently constructed sites**: the CREATE TABLE DDL in
  `lnk_persist_init.R` *and* the INSERT projection in
  `lnk_persist_write.R`. The DDL having the column does NOT make the
  INSERT populate it — they don’t share a projection. Missing the
  source-flag generator in the INSERT was the v0.40.3 `NONE`-token bug.
  Verify DDL + INSERT together against live data.
- **Tunnel-free build, tunnel-only diff.** The *build* (pipeline_run +
  mapping_code) needs **no tunnel** — gradient/falls are local,
  cross-WSG dams come from persist. The bcfp tunnel (`localhost:63333`)
  is needed ONLY for the parity *diff*, and it’s flaky. Prefer the local
  snapshot (`fresh.streams_vw_bcfp`) over the live tunnel for comparison
  — it’s tunnel-free and reproducible. The tunnel will be retired.
- **Redo the snapshot weekly.** bcfp rebuilds Tuesdays (`bcfishpass.log`
  → `model_run_id`, `model_version`).
  `bash data-raw/snapshot_bcfp.sh --with-bcfp-views --force` (PG\* env →
  local docker fwapg) refreshes both link’s inputs AND `fresh.*_vw_bcfp`
  for comparison. Tunnel-free (public sources: BCDC, CABD, bchamp
  objectstore, s3://newgraph).
- **`snapshot_bcfp.sh --with-bcfp-views` can end with a short streams
  view, and says so.** The `bcfishpass.streams_vw.fgb.zip` on s3 is ~1.6
  GB, read through `ogr2ogr /vsizip//vsicurl`; in 2026-05 that read died
  mid-file (`decompression failed z_err=-1`) and **ogr2ogr exited 0**.
  So each view’s rows are held to the feature count in its own file’s
  header, a short one is a `WARNING: ... is not whole` in the log, and
  the next run with `--with-bcfp-views` loads it again. A view with no
  rows fails the snapshot. Where it stays short, download the zip with
  `curl`, `unzip` it, `ogr2ogr` from the local `.fgb`, and mark it
  whole, or the next run loads it again:
  `COMMENT ON TABLE fresh.streams_vw_bcfp IS 'snapshot_bcfp.sh: loaded whole'`.
- **Don’t persist from a half-built working schema.**
  `lnk_persist_write` DELETE-WHERE-WSGs the persist tables before INSERT
  — running it against an incomplete working schema wipes good
  province-wide data for that WSG.
- **Double-persist wall time.** `mapping_code = TRUE` currently
  pre-persists barriers (for cross-WSG views) *and* persists at the end
  → PARS ~16 min vs ~3.5 min normal. Pre-persisting only barriers (not
  streams+habitat) is the open optimization (#196 Phase 5).
- **`pkill <R client>` does NOT cancel its Postgres query — the backend
  orphans.** Caught 2026-05-25 (link#205): a killed recompute left a
  `frs_network_features` SELECT running 1h45m server-side, holding a
  lock on `barriers_bt_access`; every later `lnk_barriers_views`
  `DROP VIEW` blocked behind it indefinitely (silent hangs). The R
  client died; the libpq backend did not. **Always terminate the
  server-side backend**
  (`SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE state='active' …`),
  not just the client. And **set `statement_timeout` + `lock_timeout` on
  any long-running DB op**
  (`SET statement_timeout = '600000'; SET lock_timeout = '60000'`) — a
  runaway cancels server-side instead of orphaning, and a blocked DROP
  VIEW fails fast instead of wedging. `data-raw/wsg_recompute_one.R`
  sets these on its conn for exactly this reason. The modelling legs of
  `study_area_run.sh` are bounded too, through `PGOPTIONS` (§8d, “A
  runaway statement fails its group”).
- **AOI-scoping streams to a VIEW (not a real table) makes the planner
  pick the wrong join driver.** Caught 2026-05-25 (link#205): scoping
  `fresh.streams` to one WSG via `CREATE VIEW … WHERE wsg = 'FINA'` left
  Postgres with no small-table stats; it picked the ~800k-row
  `barriers_bt_access` as the outer driver of `frs_network_features`’s
  nested loop, blowing the cost up by ~1000× (estimated 71M result rows,
  \>10 min wall). Solution: materialize as a real `CREATE TABLE` with an
  `id_segment` btree + ltree GiST + blue_line_key + `ANALYZE`. Then the
  planner picks the 26k-row AOI streams as outer and the walk takes
  ~10s. Mirrors the full pipeline’s working schema (also a real, indexed
  table).
- **Since fresh v0.45.0 a downstream walk scopes itself** (fresh#272,
  adopted in \#409). Given `aoi`, `frs_network_features()` copies the
  group’s segments into an indexed, analyzed session temp table and
  admits only features on one of the group’s blue lines or on an
  ancestor-or-equal wscode, so the plan no longer depends on the table
  link hands it, and the walk no longer drives from every feature in the
  province. Two consequences: the session must be able to create temp
  tables (a read-only transaction or a hot standby stops the call; so
  can a transaction pooler), and every PSCIS and dam walk got slower, by
  about 1 s in SALR, LKEL and CHWK and up to about 4 s in SETN, 5 to 11
  walk calls per group (`data-raw/logs/prefilter_409/`; what costs it is
  not measured). Every downstream walk link makes passes `aoi`
  (`test-lnk_pipeline_access.R`); one without it gets the old
  province-wide walk with the same answers.
- **A query that hangs on one group whose rows were just written is
  usually stale planner statistics, not the SQL.** The planner expects
  one row for the group and loops (#319, \#328, \#364). `ANALYZE` the
  schema’s `streams`, `streams_access` and the species’
  `streams_habitat_<sp>` by name, then run it again: counts that ran
  past 10 minutes took under a second.
- **A scratch copy of `barriers` needs the persisted table’s indexes**
  (GiST on `wscode_ltree` and `localcode_ltree`, btree on line and
  measure) before
  [`lnk_access()`](https://newgraphenvironment.github.io/link/reference/lnk_access.md)
  reads it. `CREATE TABLE AS` brings none, and the downstream walk then
  scans the copy: one statement for BULK ran 16 minutes.
- **`id_segment IN (…)` is cartesian against the persist schema**
  (link#203). `id_segment` is unique per WSG, not globally; a query like
  `SELECT * FROM <persist_access> WHERE id_segment IN (SELECT id_segment FROM <streams> WHERE wsg = aoi)`
  matches access rows from every WSG that happens to share those
  id_segment values → ~N(WSGs)× duplicates. Filter by
  `watershed_group_code` directly when the table has that column.
  `lnk_mapping_code` learned this the hard way.
- **Compare two builds by `blue_line_key` and start measure**, never by
  `id_segment` (one extra cut renumbers every later segment) and never
  by “overlaps at all”: neighbouring atlas segments overlap by about a
  millimetre, which pairs a segment with its neighbour and reads as
  habitat that changed.

------------------------------------------------------------------------

## 6b. Run provenance — which config built this network? (link#127)

Every
[`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md)
writes five sidecar tables into the **persist** schema, so a network in
the DB is self-describing:

| table | grain | holds |
|----|----|----|
| `<persist>.log` | one row per group per build (`run_id`); every dispatch’s rows stay | `date_start` / `date_end`, `run_uid` / `run_label`, `config_hash`, `config_drift`, link/fresh version + SHA + dirty flag, `fwapg_sha`, `bcfishobs_sha` (retired, NULL from 0.82.0), run args, `discharge_fill`, `discharge_source`, `near_river` (the pairs, \#364), output tokens (`token_cut`, `token_acc`, `token_grad`, `token_flow`, \#414), `species[]`, `wsg_upstream[]`, the bcfp pin (`bcfp_model_version`, `bcfp_date_completed`, `bcfp_pin_source`) |
| `<persist>.log_parameters_fresh` | `(config_hash, species_code)` | **full** `parameters_fresh.csv` rows |
| `<persist>.log_parameters_habitat_thresholds` | `(config_hash, species_code)` | **full** thresholds rows the run used — the bundle’s, or fresh’s copy when it has none (#282) |
| `<persist>.log_dimensions` | `(config_hash, species)` | **full** `dimensions.csv` rows |
| `<persist>.log_input` | `(run_id, table_name)` | per-primitive row count, size, last-analyze, source, and the loaded artifact’s identity (`artifact_*`, below) |

Read it with `lnk_log_read(conn, cfg, aoi = "PINE")`. Mirrors
`bcfishpass.log` + its `log_parameters_*` children.

**Why full rows, not a pointer.** A lift rule such as
`observation_species = BT` at threshold 1 is recorded *in the database*,
so two scenario runs stay distinguishable after the config file moves
on. Which records count as BT (DV where the pooling tracker says so) is
the tracker, which `config_hash` covers.

**The three-state completion signal:**

| `date_end` | `notes` | meaning                                   |
|------------|---------|-------------------------------------------|
| set        | —       | success                                   |
| NULL       | set     | R error or interrupt (`on.exit` ran)      |
| NULL       | NULL    | SIGKILL / OOM / host reboot (nothing ran) |

**No backfill, ever.** A WSG in `<persist>.streams` with no `log` row
was modelled before provenance existed. That state is not recoverable
and a synthetic row would be fabricated provenance. Audit which:

``` sql
SELECT DISTINCT watershed_group_code FROM <persist>.streams
EXCEPT SELECT watershed_group_code FROM <persist>.log;
```

**Gotchas.**

- `config_hash` hashes the **observed bytes of the resolved file set**,
  not the declared `provenance:` block — `config.yaml` is absent from
  its own block, so a declared-set hash would be blind to
  `pipeline$schema`, `break_order` and `gradient_classes`.
  `config_drift` is the separate “did it match what it claimed” axis.
- `log_input` never runs `count(*)`. Row counts are `pg_class.reltuples`
  estimates (`row_count_estimated = TRUE`); exact counts on a 4.9M-row /
  9.8 GB table across a provincial pass would add hours.
- **`bcdata.log` covers only `bc2pg` downloads — not FWA.** The stream
  network is loaded by fwapg’s own `load.sh` from bchamp objectstore
  parquet, and `pg_stat_user_tables` for it is empty (bulk-restored,
  never analyzed).
- **`fwapg_sha` is not FWA provenance.** It is the HEAD of the fwapg
  checkout **when the model runs** (on cloud hosts, the dispatcher’s,
  exported as `FWAPG_GIT_SHA`), not the commit that ran `load.sh`, and
  it moves on any fwapg commit. To tell whether two runs read the same
  FWA data, compare `log_input`’s row counts and sizes, and
  `artifact_version_id` / `artifact_etag` beside them (below; for FWA
  these are probe rows, which are evidence and not proof).
- **`bcfishobs_sha` is retired (link#451), NULL from 0.82.0.** It was
  the HEAD of a local bcfishobs checkout, which no run reads: runs read
  `bcfishobs.observations` as `snapshot_bcfp.sh` loaded it from the
  bchamp parquet. The observations a group read are named by
  `log_input`’s `artifact_version_id` for that table, and
  `study_area_verify.sql` fails a run where a finished group has none,
  or where hosts read different versions of the object-store primitives
  or different content of the API ones (section 2c). The driver no
  longer resolves, refuses on or exports a bcfishobs checkout. Rows
  before 0.82.0 keep their checkout SHAs.
- **Source-artifact identity (link#265).** `provenance.source_artifact`
  holds, per host and primitive artifact, the object store’s version id,
  ETag and `Last-Modified`, and `recorded_by` says how strong the record
  is:
  - `loader`: written by `snapshot_bcfp.sh`, which HEADs each object and
    then reads **that version** (`?versionId=`), so the recorded version
    is the loaded one by construction. A snapshot that cannot record
    fails.
  - `probe`: a HEAD after the fact
    ([`lnk_artifact_probe()`](https://newgraphenvironment.github.io/link/reference/lnk_artifact_probe.md),
    run soft at the end of every snapshot), used for the FWA tables
    because `load.sh` records nothing (loader rows for those are
    link#270). It says “current at the first probe”, never “what was
    loaded”. It never overwrites a loader row, except an FWA one whose
    table’s row count has changed since it was recorded: then the table
    was reloaded without the capture wrapper, and the loader row no
    longer describes it. It keeps the earliest probe while the row count
    is unchanged, and it is **not a baseline** for change detection
    (link#273 must read loader rows only). **So an equal FWA
    `artifact_version_id` on two runs is evidence, not proof, that they
    read the same data.** A reload that keeps the row count is invisible
    to it. Check `row_count` / `size_bytes` beside it until \#270 writes
    loader rows.
  - **FWA `loader` rows come from
    `data-raw/fwapg_load_capture.sh <fwapg checkout>` (link#270).**
    fwapg’s `load.sh` runs under `set -x`, so its stderr names every
    object it fetched with the variables expanded. The wrapper runs
    `load.sh`, tees that trace to
    `data-raw/logs/fwapg_load/<UTC>_load_trace.log`, maps each URL to
    its primitive (`.lnk_fwa_trace_match()`; URLs no primitive names
    stay in the trace only), HEADs each object and records it as a
    `loader` row with `loaded_at` the load’s end
    (`artifact_record.R --fwa-trace`). The checkout’s commit goes in the
    notes (`fwapg_commit=<sha>`, `-dirty` when its tree is not clean). A
    HEAD after the load names what is current then, so an object whose
    `Last-Modified` is later than the load’s start is noted “changed
    during the load”. A failed `load.sh` records nothing.
    `--trace=<log>` records from a trace captured earlier. A reload that
    skips the wrapper is seen only through the row count (above). **Not
    yet run against a real load**: until the next FWA reload, FWA rows
    stay probes.
  - `kind` is `object` (versioned; a NULL identity is a gap), `api`
    (PSCIS, CABD: no version handle, NULL is permanent) or `derived`
    (`order_parent`).
  - **`content_md5`** (#465): for an `api` primitive, the loader records
    an md5 of the loaded rows’ text forms in byte order
    (`.lnk_table_content_md5()`), so two loads of CABD or PSCIS can be
    told apart where no version can. It is what
    `log_input.artifact_content_md5` carries home, and what the habitat
    export keys its CABD and PSCIS snapshots by. A ledger written before
    it records NULL until the next `snapshot_bcfp.sh`; a reload whose
    columns come back in another order reads as changed (the safe
    direction).

  The bucket is versioned but cannot be listed (`?versions` is
  AccessDenied), so an id not recorded at load time is gone for good. At
  run open `.lnk_log_inputs()` copies this host’s rows into
  `log_input.artifact_*` (the stream network row names the run’s own
  `<WSG>.parquet`), which is what carries the identity home from a cloud
  host before it is burned.
  [`lnk_artifact_read()`](https://newgraphenvironment.github.io/link/reference/lnk_artifact_read.md)
  lists every expected artifact, `missing` where nothing is recorded and
  `table_absent` where the record outlived its table (a `fresh` dropped
  by `state_clean.sh`). The next `snapshot_bcfp.sh` loads it again,
  without `--force`: it skips only where the newest ledger row is
  current and every table it would load is there (the primitives by
  their `loader` record, the three PSCIS tables that have none by their
  rows, the comparison views by the mark a whole load leaves).
  `log_input` never copies identity for a table the run cannot see.
  - **Restoring a schema alone (e.g. `schema_consolidate.R`’s
    `pg_dump --schema=fresh` backup) restores the table but not its
    record.** The record then names the later load. Re-run
    `snapshot_bcfp.sh --force` after any such restore.
  - **Its own schema, `provenance`, because it describes the database,
    not a run.** Run logs live beside their results (`<schema>.log*`,
    one set per persist schema). This table is what is loaded here, read
    by runs into every schema, and `state_clean.sh` drops `fresh` but
    not `provenance`, so loader rows that cannot be re-created
    (link#270’s FWA rows) survive it.
  - **Join it to `log_input`’s artifact columns on the table and the
    object’s URL.** `fwa_stream_networks_sp` is loaded from one object
    per group, so a join on the table name alone reads every group’s
    stream network as changed.
- `log`, `log_input` and `log_recompute` carry `watershed_group_code` so
  `schema_consolidate.R` auto-discovers them. They are history, not
  per-group state: consolidate replaces their rows on the dispatcher by
  primary key (one key is one build) and never deletes them there by
  group (the source’s copy is still cleared once copied), so a group
  copied home from a cloud host keeps its earlier builds’ rows
  (link#354; before it, every cloud-built group kept only its newest
  row). The set is `.lnk_log_specs()`, read by the DDL and by
  consolidate.
- **A build is the rows of one `run_uid`, never the whole table
  (link#458).** Nothing clears `log` or `log_recompute`: a schema
  modelled by several dispatches holds every dispatch’s rows (`fresh`
  holds four runs in both). Read one build with
  `lnk_log_read(conn, cfg, run_uid = <uid>)`, or, for “the build” a
  schema now holds, the rows of the `run_uid`s its newest
  `log_recompute` rows name. A reader that takes every `log` row sees
  several link versions and half-empty token columns. `fresh_default`
  after \#454 shows the trap at its sharpest: its `log` holds the 242
  rows of `20261023_074321-24d85e8c` beside the new run’s 241, because
  they were seeded in as the pre-run gate’s history, while
  `log_recompute` holds only the new run’s (it was not seeded); \#450
  removes the need to seed.
- `log_parameters_fresh` / `log_parameters_habitat_thresholds` /
  `log_dimensions` deliberately do not (they key on `config_hash`), so
  **they do not yet travel between hosts** — follow-up PR.

**Guard notes (link#227).** `notes` may carry a downstream-guard record:
`link#227 guard(override): 3 unmodelled downstream dam(s) — PCEA(1), UPCE(2) — <justification>`
or `guard(warn): … at open`. Cross-check against the same row’s
`wsg_upstream`, which independently records what was persisted when the
run opened. See §8c.

**Env vars:** `LNK_RUN_UID` / `LNK_RUN_LABEL` (identify a dispatch — see
§6c), `LINK_GIT_DIRTY` / `FRESH_GIT_DIRTY` (dirty-tree flag for
installed packages), `FWAPG_GIT_SHA` / `FWAPG_DIR`,
`LNK_BCFP_MODEL_VERSION` (bcfp reference pin), `LNK_BCFP_BASELINE`
(ledger path override), `LNK_HOST_ALIAS` (host name in provenance rows),
`LNK_LOG=0` (skip recompute logging — benchmarks only).

------------------------------------------------------------------------

### Output vocabulary: naming what a build is (link#414)

A config name says how a bundle was made, and its contents move under
that name. The output’s name is four tokens from
`inst/extdata/vocabulary.csv`, one per axis.
`lnk_vocabulary_resolve(cfg)` derives them, and every
[`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md)
writes them to its `log` row (`token_cut`, `token_acc`, `token_grad`,
`token_flow`).

| Axis | Prefix | What it names | Spec matched |
|----|----|----|----|
| cut | `cut-` | break sources in order, `observation_breaks` (when observations cut), gradient classes, and which of the definite-barrier, control and habitat-classification files the bundle declares | canonical string |
| acc | `acc-` | the modelled species, each species’ `access_gradient_max` and `observation_*` lifts, the presence table, `pipeline: observation_upstream` (resolved; \#401), the gradient class each access label maps to (`.lnk_classes_bcfp`, held in code), and the presence groups (the bundle’s `presence_groups.csv` since \#292, else [`lnk_presence()`](https://newgraphenvironment.github.io/link/reference/lnk_presence.md)’s default) | sha256 of the parsed values |
| grad | `grad-` | how segment gradient is measured | `gradient=segment` (`grad-seg`, every bundle but three); `gradient=parent;parent_cut=cut-min-2` (`grad-parent-2`, `default_parent`, `default_tuned_parent` and `default_tuned_review`, below; `grad-parent` until 0.93.0); `gradient=fwa_segment` (`grad-fwa`, which no build writes: a consumer’s name for reading the Freshwater Atlas segment’s gradient) |
| flow | `q-` | `discharge_source` and `discharge_fill` | canonical string |

**How a cut token is keyed.** `cut-<source set>[-<qualifier>...]`: the
source set says which kinds of break a network has, and each qualifier
says how a source in it is read.

**What the minimal network does to a build (#415,
`research/minimal_network.md`).** On four groups it holds every minimal
cut within 1 m of a full one, the same accessible km and the same
length-weighted gradient. It moves code 2 (a segment reads 2 for a
record above its start, and segments are longer), rearing (the
connectivity pass drops less), the user habitat overlay (no cut at a
range’s end) and the crossing fields (no cut at a crossing). Observation
lifts still move its cuts: on the four groups 0 to 1.2 % of km.
`default_minimal_mad` (#598) is the same network on `mad` and wet’s
filled discharge, so it shares the cut, acc and grad tokens and reads
`q-wet-fill`.

| Source set | Cuts at | Status |
|----|----|----|
| `full` | observations, access-gradient positions, falls, user-definite barriers, habitat end points, crossings | built: `cut-full-top-5`, `cut-full-ssf-all-4` |
| `min` | gradient barriers where a modelled species’ access changes, falls, user-definite barriers | built: `cut-min-2` (`default_minimal`, \#415; `default_minimal_mad`, \#598) |
| a barriers-only set | falls and user-definite barriers, no access-gradient cuts | room in the pattern; named when built |
| a no-cut set | FWA’s own segments | room in the pattern; named when built |

| Qualifier | Says | Reads |
|----|----|----|
| `top` | each species’ highest record per line cuts | `pipeline: observation_breaks` |
| `all` | every record cuts | `pipeline: observation_breaks` |
| `ssf` | subsurface-flow lines cut | `subsurfaceflow` in `pipeline: break_order` |

A set with no observation source takes no `top` or `all`, because the
spec leaves `observation_breaks` out when `observations` is not in
`break_order`. The same `cut` token under another `acc` token is another
network (the next paragraph), so a second minimal network under other
access classes is `cut-min-2` with a new `acc`.

**A network is `cut` and `acc` together.** Since \#326, gradient
positions cut a stream only where a modelled species’ access changes, so
the access rules move segments as much as the break sources do. Two
outputs with the same `cut` token and different `acc` tokens are cut
differently.

**What gets no token.** Habitat thresholds and rules, and width against
flow: they change flags, not segments, and a tuning chooses them. Data
vintage: observation records, the bcfishpass correction CSVs,
`observation_exclusions.csv` and a bundle’s own
`observation_exclusions_link.csv` (#436), its own fish records
(`observations_link.csv`, \#542) and field assessments
(`crossing_assessments_link.csv`, \#557), FWA and the discharge loads.
`config_hash` and `log_input` carry those. Barrier rules whose outcome
is `barrier` (link#341): they move barrier-below marks and per-crossing
totals, not segments or access, so a scenario bundle that changes only
them models under its parent’s tokens, named by `config_hash` and
`log_parameters_barrier_rules`; a rule that can move access (a future
`blocks`) is in the `acc` spec. Same tokens means made the same way, not
necessarily from the same data.

**A config with no live token is refused** before the run opens. That
covers a changed break source, a new access gradient, an edited presence
table, a bundle loaded by path that differs from every named one, or
`default_extrabreaks` and `default_rearbreaks`, which have no rows. The
error prints the spec. `study_area_run.sh`’s local pre-flight asks the
same question once, before any spend.

**Adding a token.** Add a row with `token`, `axis`, `definition` (prose
that still makes sense in years), `spec` (paste the one the error
printed), `introduced` ([`next`](https://rdrr.io/r/base/Control.html):
the merge cuts the version, and the release writes it into every
[`next`](https://rdrr.io/r/base/Control.html) by running
`data-raw/vocabulary_version_fill.R <version>`, which needs git and R
only, link#523: the merge procedure does it through
`.claude/release_hook`; a release cut without it runs that by hand and
stages the file with the release commit) and an empty `retired`. A token
retired on a branch takes [`next`](https://rdrr.io/r/base/Control.html)
in `retired` the same way. The PR bumps no version. Then add a test of
the config resolving to it in `test-lnk_vocabulary.R`.

The rules: - Tokens are lowercase, `^[a-z0-9]+(-[a-z0-9]+)*$`. - A token
is never renamed, never removed and never given a new spec: a changed
definition is a new token, and the old row gets `retired`. - Our own
access rule sets are numbered (`acc-v1`, `acc-v2`, …), and the
definition says what changed from the last one. A transcription of
bcfishpass’s rules is `acc-bcfp`, then `acc-bcfp-2` (#399), `acc-bcfp-3`
(#401) and so on. - `test-lnk_vocabulary.R` holds the rules against
`origin/main`’s copy, in a checkout only. `R CMD check` skips that test;
the `source-tests` job runs it (#645), so read that job before merging
an edit to the table.

**Code changes can need a token too.** The specs see the bundle, not the
code. A change to how fresh finds gradient barriers or to
`frs_barriers_minimal()` moves cuts with no spec change (which records
cut is in the spec since \#470: the cut spec carries a digest of the
record rule, §7), and a change to how the access walk reads a record
moves codes with none (#399 retired `acc-v1` and `acc-bcfp` for `acc-v2`
and `acc-bcfp-2`; \#401 retired those for `acc-v3` and `acc-bcfp-3`,
whose specs also hash `pipeline: observation_upstream`). Retire and
re-add the affected tokens in the same PR: the retired row and its
successor then share a spec, and `.lnk_vocabulary_match()` returns the
live one. Changing `.lnk_vocabulary_canonical()` or the digest inputs
re-specs every `acc` token the same way.

**The recompute is not checked.** `wsg_recompute_one.R` rewrites
`streams_access` from the config at the commit it runs, and
`log_recompute` carries `config_hash` but no tokens. A
`--recompute-only` at a later commit whose presence table or lifts
changed ships access decided under rules other than the build’s
`token_acc`. Within one run the repo is frozen, so this only bites a
recompute run later: compare its `config_hash` with the build’s.

**Rows from before.** Builds logged before link 0.70.0 have NULL tokens.
The consolidate copies the columns both sides share after bringing the
destination’s log tables up to the dispatcher’s link
(`schema_consolidate.R`), so the dispatcher must run this link or newer;
under `load_all` it does.

### Parent attributes: `streams_parent` (link#444)

A habitat rule tuned on the minimal network (`cut-min`) reads each
minimal segment’s gradient. To apply it unchanged on the full network,
each full segment reads the gradient of the minimal segment it lies in.
`<full schema>.streams_parent` holds that: one row per full segment,
keyed `(id_segment, watershed_group_code)`, with `id_segment_minimal`,
`gradient_minimal`, `length_minimal`, `overlap_m` and `straddle_m`, and
the two builds it was joined from (`schema_minimal`, `run_id_minimal`,
`run_uid_minimal`, `config_hash_minimal`, `link_sha_minimal`,
`run_id_full`, `built_at`).

**How it is built.**
[`lnk_streams_parent()`](https://newgraphenvironment.github.io/link/reference/lnk_streams_parent.md)
joins one group by measure overlap per `blue_line_key` (never by
`id_segment`), drops pieces under 1 cm, and gives each full segment the
minimal segment it overlaps most. It refuses a group unless every
minimal cut above 0.5 m on its line has a full cut within 1.01 m (#415’s
superset), the pieces cover both networks’ km, and every full segment
gets a row. The group’s rows are replaced in one transaction, so a
refusal leaves the old ones. `data-raw/streams_parent_build.R` runs it
over every group both schemas hold, after judging the pair once: both
builds closed and clean, one `link_sha`, `fresh_sha`, `config_name`,
`config_hash` and `acc`, `flow` and `grad` token per schema and the same
across them, one cut token per schema, `cut-min` or a numbered successor
(`cut-min-2`) against a `cut-full-*` token, the same species per group,
and no modelling-path change between the two `link_sha`s, judged as the
pre-run gate judges a record (`pretest_inputs.csv`, the fresh pin, and a
`none` file not reached from `wsg_run_one.R` at HEAD). Raw sha equality
is not needed: the 2026-11 pair is `193cb8aa` against `4dfbfa49`, which
differ only in `DESCRIPTION`.

**Nothing on the modelling path writes it.**
[`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md)
does not create it, consolidate does not copy it, `host_drop_partials`
and the verifier do not read it, and the export does not ship it. So a
re-model of either network leaves its rows behind. **After any `default`
or `default_minimal` re-model, rebuild it:**
`streams_parent_build.R --verify` names groups whose newest builds are
not the ones the rows record, groups with no rows, segments without a
row, and rows whose `overlap_m + straddle_m` is not the segment’s
`length_metre`. A reader can apply that last test itself: it is the
guard against a stale row that `run_id_full` cannot give without the
log.

**Its token, and the build that reads it (link#463).** `grad-parent-2`
(`gradient=parent;parent_cut=cut-min-2`; `grad-parent` on `cut-min`
until 0.93.0) names reading the parent’s gradient on a full network,
apart from `grad-seg` on the same network. A bundle gets it with:

``` yaml
pipeline:
  schema: fresh_default_parent
  gradient:
    source: parent
    minimal_config: default_minimal   # the bundle whose cut-min builds are the parents
    schema_full: fresh_default        # where streams_parent and the full builds live
```

`default_parent` is that bundle (`extends: default`). It cuts the
network as `default` does, then, between break and classify, sets each
working segment’s `gradient` to its parent’s `gradient_minimal`, so a
rule tuned on the minimal network reads the gradient it was tuned on.
`.lnk_config_pipeline_check()` validates the keys at load
(`source: segment` is the default and takes no other key).

`default_tuned_parent` (`extends: default_tuned`, link#540) does the
same for knowledge’s tuned thresholds:
`schema_full: fresh_default_tuned` and
`minimal_config: default_minimal_mad`. Its parents cannot come from
`default_minimal`, because the grad spec refuses a minimal config whose
flow differs, and `default_tuned` reads wet’s discharge with the fill.
It resolves to `default_tuned`’s tokens but `grad-parent-2`. What
follows holds for both bundles, each with its own full and minimal
schemas. `default_tuned_review` inherits the second’s.

Two judgements guard it. **Before the log row opens**
(`.lnk_gradient_parent_judge()`), it refuses unless the persist schema
is neither `schema_full` nor the minimal schema, the group’s newest
builds in both are closed, clean, on one fresh sha, with the same
species, the parent bundle’s `cut`, `acc` and `flow` tokens and
`grad-seg` (the minimal one with the cut its grad token names,
`cut-min-2`), and `streams_parent` holds a row for every segment, joined
from exactly those two runs on that minimal schema, each row’s
`overlap_m + straddle_m` the segment’s length. **Before setting
gradient** (`.lnk_gradient_parent_apply()`), it reads the newest builds
again and refuses if either was re-modelled since the judgement. It then
maps each working segment to `schema_full`‘s by `blue_line_key` and both
measures within 1 mm (never by `id_segment`), and refuses unless the
mapping is one to one over the whole group. That proves the build cut
the network the table was joined on. A refusal names the rebuild
(`data-raw/streams_parent_build.R`). The git half of the pair’s guard
(no modelling-path change between the two builds’ `link_sha`) stays with
that builder, which judges it.

What follows from it:

- **The persisted `gradient` in a grad-parent schema is the parent’s,**
  the value classify read, so the validator and any re-test agree with
  the habitat. The segment’s own gradient sits at the same position in
  `schema_full`.
- **It runs only where `schema_full`, the minimal schema and
  `streams_parent` exist** (the dispatcher). A cloud host or worker
  holds none of them, so a provincial `default_parent` run is
  dispatcher-only until that changes.
- **A re-model of either network voids its input:** rebuild
  `streams_parent` first (below, §8d), then re-model `default_parent`.
- **`config_hash` covers `default_parent`’s file and `default`’s, not
  `default_minimal`’s.** The log row’s `notes` name the full and minimal
  run ids it read.
- **The near-river distance stays the segment’s own.** CH’s near-river
  pair (1050/1150 lines under `default`) reads `streams_near_river` on
  the working network, not the parent’s. On the four proof groups that
  costs nothing: over all 1050/1150 segments the two distances differ on
  94, none across 1,000 m (link#462, `data-raw/logs/grad_parent_463/`).
  That was `default`’s one pair. `default_tuned_parent` carries four, on
  more lines, and there the parent’s distance would let in up to 175 km
  of ST rearing, 106 of CH rearing, 91 of BT spawning and 36 of CO
  rearing on MORR, BULK, PINE and SETN (link#540,
  `data-raw/logs/tuned_parent_540/`). To measure that for another
  bundle, run the minimal build with `--keep-working`: a build persists
  only its own bundle’s pairs and drops `mad_m3s` with its working
  schema.
- **For a few groups, seed the barriers below them** (`barriers_seed.R`,
  §8c) from the full build the parents were joined on, and run the few
  with `--buckets-exact`. A group with no parent rows cannot be modelled
  under a parent bundle, so in a closure run each downstream group fails
  in turn, the few still build, and the run ends INCOMPLETE.
- **A changed habitat threshold rebuilds only the few, not the groups
  below them** (link#690). No cell of
  `parameters_habitat_thresholds.csv` reaches a barrier or an access
  code, so the barrier rows the others hold in both schemas still stand.
  Their habitat in `fresh_default_tuned` stays at the old thresholds
  until they are rebuilt too: read none of it as current. For
  `default_tuned_parent`, in order, at one commit and all
  `--buckets-exact`: `default_minimal_mad` (again, because the pair is
  refused when its two commits differ on the modelling path, which a
  bundle’s files are on), `default_tuned` into the schema that holds the
  groups below, `streams_parent`, then `default_tuned_parent` into its
  seeded schema. `data-raw/logs/rearing_limits_690/run.sh` is that
  chain, and `proof.R` beside it shows that nothing but the threshold’s
  own habitat moved. A later copy of that proof has to read the two
  addresses of the published files as one
  (`fresh-bc.s3.us-west-2.amazonaws.com` and, since link#720,
  `fresh-bc.data.a11s.one`): it compares `log_input.artifact_url`, which
  for wet’s flow table is the manifest’s address, so builds from either
  side of that change differ there though both read the same load.
- **`default_tuned_review` is for the habitat review map alone**
  (link#700): `default_tuned_parent` (`extends:`) with WCT’s published
  rearing rule drawn, gradient 0.25 (no upper flow either, but the other
  two have none since \#717). The rule rests on six groups, so no other
  bundle takes it. It shares every token, segment, access code and
  barrier with `default_tuned_parent`, so only `config_hash` tells the
  two apart, and it reads the same `fresh_default_tuned`,
  `streams_parent` and seeded barrier rows. Build it last, for all five
  groups at once: the grades and the review set need one run.
  `data-raw/logs/elk_review_700/run.sh` adds a group from nothing (the
  group and what its walk reads under `default_tuned`, its minimal
  build, its parents, the seeding, both parent bundles). Before the long
  builds its `cuts.R` holds the group’s segments and access to the
  published `default`’s, because the review set refuses two configs cut
  unlike.
- **A rearing gain outside a rule’s limits is not yet a fault:** the
  lake and wetland rules take no slope or flow limit
  (`fresh:::.frs_rule_inherits()`), so a short low-flow line in a
  wetland rears once a stretch the new limits admit connects it, and so
  does known habitat on any line type.

On BULK, SETN, MORK and COTR a `default_parent` build holds `default`’s
segments and access exactly, and every habitat difference sits on a
segment whose gradient changed or in a connected cluster holding one.
Rearing rises (CH +3.9 %, ST +3.3 % over the four groups), the way it
does on the minimal network itself; spawning moves within 0.33 %
(`data-raw/logs/grad_parent_463/README.md`). A `default_tuned_parent`
build passes the same checks against `default_tuned` on MORR, BULK, PINE
and SETN: over the four groups rearing rises by up to 2.7 % (CO)
(`data-raw/logs/tuned_parent_540/README.md`; 2.5 % since both were
rebuilt with the CH, CO and ST rearing maxima open, \#690).

Only gradient is carried. Discharge needs no column: neither network
crosses an FWA segment boundary, and discharge is per FWA segment, so a
full segment and its parent read the same value. The crossing-based
fields are not carried, because on the minimal network they read below a
segment’s start, not below a point.

## 6c. Run identity and the recompute log (link#262)

### Three identifiers, and they answer different questions

| column | scope | who mints it |
|----|----|----|
| `run_id` | **one per WSG** — the log’s PK. A 217-WSG dispatch mints 217. | `.lnk_run_id()`, per [`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md) call |
| `run_uid` | **one per dispatch** — every host, every WSG of one run share it | `study_area_run.sh`, once, before anything forks |
| `run_label` | operator free text (`--run-label=`) | the operator; **never assume it is unique** |

Before this, “everything from the 2026-08-31 run” was answerable only by
a time window plus a host list — fragile at 34 WSGs on three hosts,
ambiguous the moment two runs overlap. Now:

``` r

lnk_log_read(conn, cfg, run_uid = "20260901T184455-3f9ac1")                    # modelling
lnk_log_read(conn, cfg, run_uid = "20260901T184455-3f9ac1", phase = "recompute")
```

`run_uid` **overrides `latest`**: the question is “every row of this
run”, and `DISTINCT ON` would hide a WSG re-run inside the same
dispatch.

`RUN_UID` is deliberately **not** host-prefixed (unlike `run_id`) — all
hosts sharing one value is the entire point. Do not “fix” it by adding a
host prefix. The random suffix is not decoration either: two dispatches
started in the same second, which a re-run after a failure makes
routine, would otherwise merge.

**Both legs or nothing.** The driver exports `LNK_RUN_UID`,
`LNK_RUN_LABEL` and `LNK_BCFP_MODEL_VERSION` to the local `Rscript` loop
*and* inside the cloud host ssh command string. An export in the
dispatcher’s environment does not cross ssh, so setting only the local
one lands the id on the dispatcher’s WSGs and NULL on every cloud host’s
— a half-labelled run that looks fine until someone queries it. This is
the same trap `LNK_GUARD_DOWNSTREAM` hit in §8c.

### `<schema>.log_recompute`

`data-raw/wsg_recompute_one.R` rewrites `streams_access` and
`streams_mapping_code` and settles `streams_habitat_<sp>` (link#349) —
**the values that ship** — and until \#262 recorded nothing, so `log`
said when a WSG was *modelled* and nothing about when its persisted
access last *changed*.

Its own table, not a `phase` column on `log`, because a recompute row in
`log` would win
[`lnk_log_read()`](https://newgraphenvironment.github.io/link/reference/lnk_log_read.md)’s
`DISTINCT ON` and be returned as “what produced this network”, which it
did not. It carries `watershed_group_code`, so `schema_consolidate.R`
auto-discovers it with no list to maintain.

**Deliberately absent:** `log_input` rows (the recompute reads persisted
tables, not DB primitives) and the `bcfp_*` columns (it does not touch
the reference). Issue \#262 asked for “the same provenance columns”;
this is a considered deviation, not an oversight.

**It never runs DDL.** The table is created by
[`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md),
by every modelling run, and once by `study_area_run.sh` immediately
before the pool — that last one covers the case where every dispatcher
WSG species-skips and no modelling run ever happens, which would
otherwise hard-stop all N recomputes at the end of a paid run.
`.lnk_log_recompute_start()` asserts presence instead.

**`LNK_LOG=0`** suppresses the row. `recompute_sweep.sh` and
`recompute_parity.sh` set it: they re-run the same WSG set to measure
the pool, and their rows would be indistinguishable from a real
post-consolidate recompute — so the verify script’s model-vs-recompute
check would pass on benchmark noise.

**A second or resumed consolidate keeps these rows.** `log_recompute` is
populated *after* consolidate, and consolidate replaces the log tables’
rows by primary key, never by group (link#354). Before \#354 a
re-consolidate over the same bucket wiped them.

**The recompute also settles habitat (link#349).** Between
`lnk_access(merge = TRUE)` and the mapping-code rebuild,
`wsg_recompute_one.R` runs
[`lnk_habitat_gate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_gate.md)
on the group’s persisted habitat (§3), after copying the group’s
`access_<sp>` to `<persist>.zz_lnk_access_prior_<wsg>` so it can count
segments the recompute lifted while their habitat stays FALSE. Mapping
codes are then built by `.lnk_mapping_code_persist()`, the same helper
[`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md)
uses.

### The bcfp reference pin, tunnel-free

`bcfp_model_run_id` / `bcfp_model_version` were NULL on all 37 rows of
the first provenanced run. Not because nothing wrote them —
`.lnk_bcfp_log_current()` has been called at run open since \#127 — but
because it queries `bcfishpass.log`, and the local docker fwapg holds
**zero** `bcfishpass` tables. The run is tunnel-free by design.

The reference is not the tunnel either: it is `fresh.streams_vw_bcfp`, a
local snapshot, and `snapshot_bcfp.sh` already records the build it
loaded in `data-raw/logs/bcfp_baselines.csv`. Querying a live
`bcfishpass.log` at compare time would name the build the tunnel is at
*now* — it rebuilds weekly — not the one the numbers were computed
against. **A wrong pin, not a missing one.**

Three tiers, and `bcfp_pin_source` records which answered. Each names
the newest bcfishpass **linear** build whose reference views were
loaded, and carries that build’s completion time into
`log.bcfp_date_completed` beside `bcfp_model_version` (link#266,
link#446):

| tier | source | rule |
|----|----|----|
| `env` | `LNK_BCFP_MODEL_VERSION`, `LNK_BCFP_DATE_COMPLETED` | every host of a driver run |
| `db` | `bcfishpass.log` | `model_type = 'LINEAR'`, newest `date_completed` (read in the server’s zone), then `model_run_id`; a real bcfp connection (the tunnel) |
| `ledger` | `bcfp_baselines.csv`, this host’s newest row that loaded the views | `run_label` starts `snapshot-` and `notes` holds `--with-bcfp-views` |

**`model_version` is a code identity, not a build.** It is
`<tag>-<commits>-g<sha>`, and bcfishpass rebuilds weekly from whatever
commit is current, so two builds two weeks apart can share it
(`v0.7.15-47-ga702229`, 2026-08-18 and 2026-09-01).
`bcfp_date_completed` is what tells them apart. NULL on rows before
0.82.0.

The ledger’s rows come from `log.json`
(\[[`lnk_bucket_log()`](https://newgraphenvironment.github.io/link/reference/lnk_bucket_log.md)\]),
which carries `model_version`, `date_completed` and `head_sha` but no
`model_type`, so the ledger tier cannot filter to linear builds itself.
It takes what bcfishpass’s weekly job published, which today is its
linear model.

**Why the ledger reads only rows that loaded the views.** The ledger
also holds `csv-sync-` rows (`sync_bcfishpass_csvs.R`, which loads
nothing) and snapshot rows without `--with-bcfp-views` (every cloud
host’s prep). Taking the newest row of any kind pinned \#440’s parity
run at `-51-g3bd2824` while the running host’s views were `-50-g620dbe4`
(link#446).

Tier 0 exists because the ledger is **per host**, and only the
dispatcher’s views are the compare reference: a cloud host writes its
own row at prep, from a snapshot without the views. The driver resolves
the dispatcher’s pin once and exports both values to every leg, as it
does `FWAPG_GIT_SHA`.

flooded no longer reads `bcfishpass.log` (flooded#87 records link’s own
log fields), so this is the one rule; there is no second reader to keep
in step.

**`bcfp_model_run_id` stays NULL on the tunnel-free path and that is
correct.** `log.json` carries no such key. Honest absence beats a
fabricated id — do not “fix” it, and do not assert it in a verify
script.

### Verifying a run

``` bash
psql -h localhost -p 5432 -U postgres -d fwapg -v ON_ERROR_STOP=1 \
     -v run_uid=<uid> -v expected_n=<N> -f data-raw/study_area_verify.sql
bash data-raw/study_area_verify_negative.sh <uid>   # proves it can fail
```

`expected_n` is supplied from **outside** on purpose. Deriving the
expected set entirely from `fresh.log` is circular: a WSG that never
produced a log row vanishes from “expected”, and that is precisely the
failure the check exists to catch. The old hardcoded 34-WSG `VALUES`
list was the wrong externality, not proof that none was needed.

Parameters reach the assertion block via `set_config`, not `:'run_uid'`
— psql does not interpolate its variables inside a dollar-quoted string.

------------------------------------------------------------------------

## 6d. Publishing habitat: export, catalog, load (link#308)

[`lnk_scenario_export()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_export.md)
→ `manifest.json` →
[`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md)
→
[`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md),
on the pattern wet set for discharge (NewGraphEnvironment/wet#7).
Driver: `data-raw/habitat_publish.R` (BUILD, then `LNK_PUBLISH=1` with
`--target=` to upload; there is no default target).

    s3://fresh-bc/habitat/fwa/v1/            (private until opened; read with credentials)
      manifest.json
      segment/config=<config>/species=<sp>/part-<code>.parquet
      provenance/run_uid=<uid>/run_id=<id>/   log, log_input      one finished build
      provenance/run_id=<id>/                  log, log_input      a build outside a dispatch
      provenance/config_hash=<hex>/            log_parameters_habitat_thresholds, log_parameters_fresh
      provenance/recompute_id=<id>/log_recompute.parquet
      provenance/source_artifact/<md5>.parquet       this database's record at export, by content
      config/sha256-<hex>/<the files config_hash was computed over>
      barriers/config=<config>/part-<WSG>.parquet           one group's persisted barriers (#465)
      barrier_overrides/config=<config>/part-<WSG>.parquet  one group's persisted overrides
      barrier_override_evidence/config=<config>/part-<WSG>.parquet  the records behind each override (#725)
      dependencies/rule=line.parquet                        which groups each group's walk reads
      tiles/v2/config=<config>.pmtiles                      one config's map tiles (#335, #630)
      rollup/v1/habitat_km.csv                              every config's habitat km (#631)

**The key is FWA position,
`(blue_line_key, downstream_route_measure, upstream_route_measure)`.**
Break points differ by config, so `linear_feature_id` repeats and
`id_segment` is per group (#203).
`(blue_line_key, downstream_route_measure)` is unique within a persist
schema across groups (measured 2026-10-14: 0 duplicates in 1.83 M
`fresh_default` and 3.80 M `fresh` segments), so the loaded table’s PK
is `(config, species, blue_line_key, downstream_route_measure)` and a
duplicate fails the load. Neighbouring measures do not abut exactly
(sub-cm float slop); never join on equality of one segment’s upstream to
the next one’s downstream.

**What a group must have to be exported.** Its latest `<schema>.log` row
(by `date_start`) is a finished build (`date_end` set) of the config,
for this schema. Anything else — no row, another config’s newer build,
an open row — leaves the group out (`wsgs = NULL`, listed in the
manifest’s `skipped`) or stops (named `wsgs`; a group is taken from
whichever of the config’s schemas holds its build). Provenance is keyed
per finished build, never per dispatch: a dispatch’s set of rows grows
as its other groups close and depends on which schemas an export reads,
while one build’s log row does not change. A NULL `run_uid` (a direct
`wsg_run_one.R` run, which carries a label instead) is kept under
`provenance/run_id=<run_id>/`. Each config entry carries `exported`,
which the regressions judgement below reads.

**What each column means, and where it does not mean what it looks
like:**

- **Species rows** exist only for the species the group’s build logged.
  A modelled species with no habitat reads FALSE; an unmodelled one has
  no rows.
- **`accessible` is fresh’s classification flag; `has_barriers_dnstr` is
  link’s `streams_access`** (what mapping_code and
  [`lnk_rollup_wsg()`](https://newgraphenvironment.github.io/link/reference/lnk_rollup_wsg.md)’s
  `accessible_km` read). Since \#349 the build settles the habitat flags
  on link’s access (§3), so in a settled build every `accessible` row
  has `has_barriers_dnstr` FALSE; the reverse still occurs (fresh
  blocked a segment link calls accessible: at most ~1,000 segments per
  species province-wide). A build from before \#349, or one whose
  recompute has not re-run since, holds the old disagreement
  (`research/access_columns.md`).
- **`access` is the species’ access code** from
  `streams_access.access_<sp>` (#423): 0 blocked below, 1 accessible, 2
  accessible with a fish record of the species upstream, -9 not present
  (a part carries only modelled species, so -9 is not expected). Which
  records make 2 is the build’s `acc` token, summarised per config in
  the manifest (`configs[].tokens`: each axis’s tokens, and how many
  builds predate tokens). A cross-group recompute that lifts a blocked
  segment writes 1, not 2 (`R/lnk_access.R`), until the group is
  re-modelled. The column was added to v1 after its first publish:
  `required: false` in the contract, NA in a part exported before it,
  and
  [`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md)
  reads each tree’s columns from its manifest, loads an older tree’s
  parts with `access` NULL and adds the column to a table loaded before
  it. An export refuses to carry a config’s parts forward across that
  change (re-export every config in the root).
- **The near-river pair is not exported** (#364): a consumer sees the
  flags it produced, not the walked distances in `streams_near_river`.
  Carrying them would change the export’s contract.
- **`mad_m3s`** is read at export from the table the run classified on,
  with the run’s logged `discharge_fill`. It agrees with the flags while
  that table is unchanged. A build that fills has each group’s discharge
  read once, into an indexed, analyzed temp table that every species
  joins (`.lnk_export_discharge_stage()`, \#681), and its query runs
  with nested loops off: inline, the fill’s lookups could run once per
  segment (over 31 min for one group and species), and with statistics
  that lack the group the other joins loop too. A build that does not
  fill joins the table as it is.
- **Ratios** are against the thresholds the run *logged* at its
  `config_hash`. Builds before \#282 logged none, so their
  spawning/rearing ratios are NA and `thresholds_logged` says so
  (2026-10-14: only DUNC in `fresh_default`; `fresh` has no thresholds
  log table at all). They compare with the CSV thresholds, not the rule
  that fired (river polygons spawn on any width), and no upper bound is
  in any ratio.

**Write-once vs replaced.** `segment/` and `manifest.json` are replaced
per config, and only once every config of the export has succeeded
(parts are staged under `.staging/`); an export carries forward the
configs it does not name from the root’s manifest (after checking their
md5s), so build into the root that was published. `provenance/` and
`config/` are never overwritten or deleted. A provenance file that
exists must hold the same *record*, not the same bytes: Parquet’s footer
names the duckdb version, and a log column added since (all NA) is not a
change; a different record stops the export (a changed record is a
changed build). PUBLISH makes every check before its first write (the
root must not lose anything live, per the judgement below; each
write-once key absent or already these bytes), then puts new write-once
keys with `--if-none-match` and deletes only under `segment/`,
`barriers/`, `barrier_overrides/`, `barrier_override_evidence/`,
`tiles/` and `rollup/`. A root rebuilt on another host re-serialises
provenance to other bytes, so seed it from the bucket (`aws s3 sync`)
before building; PUBLISH refuses rather than overwrite.

**An export replaces each config it names, wholesale**, so it stops when
that would drop a config’s group:species pair the root holds, put an
older build of a group (earlier `date_start`, other `run_id`) in place
of a newer one, drop a recompute of the same build, or put an older
export of the config (by `exported`) whose parts differ in place of a
newer one (the same builds read at an earlier state of `streams_access`,
the discharge table, or the export code); `replace = TRUE` (`--replace`)
allows it. PUBLISH runs the same judgement,
`.lnk_manifest_regressions()`, against the live manifest
(`LNK_PUBLISH_REPLACE=1`). Each config entry records the link that
exported it (`exported_by`: version, sha, dirty, contract md5, crate
version), because carried-forward configs keep the link that computed
them. Named `wsgs` and `wsgs = NULL` both take each group from whichever
of the config’s schemas holds a finished build of it, and stop only when
a named group, or the config as a whole, has none.

`provenance.source_artifact` is upserted as primitives reload, so the
export stores it as a content-addressed snapshot of this database’s
record at export time; what a run actually read is its
`log_input.artifact_*` (#265).

**Bundle files are published only when today’s bundle hashes as the
build did.** Otherwise the manifest’s `bundles[]` entry says the bundle
has changed, and the run’s own `log_parameters_*` snapshots under
`provenance/` are the record.

**What a one-group run reads from the export (#465).** A group’s access
is walked downstream through every group’s persisted `barriers` and
`barrier_overrides` (§3, §8c), so a machine that holds only some groups
needs the rows the other groups wrote. The export carries them:

- **One part per group per config of each table** (`group_parts` in the
  manifest, beside `parts`, so
  [`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md)
  and
  [`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md)
  read only segments), from the same build as the group’s segment parts,
  written even with no rows (none is not missing). Columns are the
  persist definition (`cols_barriers`, `cols_barrier_overrides`);
  `ltree`, `text[]` and `bigint` go as their Postgres text forms and
  geometry as hex WKB (EPSG:3005), each cast back by the loader.
  `bigint` is text because before duckdb 1.5.6
  [`duckdb::duckdb_register()`](https://r.duckdb.org/reference/duckdb_register.html)
  read an `integer64` column’s bits as a double on a default connection:
  `linear_feature_id` 703016261 came back as 3.5e-315, silently. duckdb
  1.5.6 fixed it (`duckdb/duckdb-r#2819`); text stays, because it is
  right on every version. Replaced per config and carried forward like
  `parts`; the regressions judgement refuses an export that drops one. A
  paused-only group (#432) has barrier parts and no segment parts.
- **Beside them, what each override rests on**
  (`barrier_override_evidence`, §5, “What each lift rests on”; the
  owner, 2027-01-01, \#725), as a third part per group: each record’s
  key, recorded code, date and group, or the habitat row, with the rule
  as applied. It is for a reader of the published barriers, and is
  public when they are, link’s own `lnk_` records among them. No walk
  reads it (`walk = FALSE` in `.lnk_export_group_tables()`), so
  [`lnk_downstream_files()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_files.md)
  does not list it and nothing loads it, and an export with or without
  it is read alike. A group built before 0.84.0 recorded none and has no
  such part (a message names it); a later build whose records and
  overrides disagree, or whose records are gone, stops the export. **A
  link from before this table refuses a one-group run against an export
  that holds it,** so update every machine first. A tree published
  before it gains it when its configs are exported again.
- **The dependency map** (`dependencies` in the manifest): for every
  group, every group touching a blue line that carries one of its codes
  or their ancestors (the line rule, `.lnk_wsg_deps_line()`,
  `R/lnk_wsg_deps.R`, the same query the recompute scheduler uses, §8d).
  Province-wide whatever groups an export names, because a one-group
  machine has no province FWA to compute it from; replaced on every
  export (it follows FWA, so it is not a write-once file). The outlet
  closure is narrower and misses readers (#374). Checked on
  `fresh_default` 2026-11-12: every one of 7,749,648 barrier and 44,069
  override rows sits on a line its own group touches in FWA, so the rule
  covers every row a walk can read
  (`data-raw/logs/downstream_export_465/superset_*.log`). The export
  refuses to compute it unless the database’s FWA holds every BC group
  (`inst/extdata/wsg_regions.csv`, 246), every group it holds and every
  group holding barriers, because the map is read for any target,
  configs carried forward included. It records those groups (`groups`),
  and
  [`lnk_downstream_files()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_files.md)
  refuses a target outside them rather than read a missing row as “no
  dependencies” (38 groups truly have none).
- **`scope`** on each config entry: `held` when the export took every
  group the schemas held, `named` when it took a list;
  **`barrier_holders`**, the groups with rows in the config’s `barriers`
  or `barrier_overrides`. A dependency outside the export is `not_held`
  only under `held` and only when it holds no such rows, since those
  rows, not `streams`, are what a walk reads: a build that died between
  unifying and persisting its barriers leaves rows and no streams.
  Otherwise it is `not_exported` (a gap).

On the one-group machine: `lnk_downstream_files(manifest, wsg, config)`
lists the target’s dependencies, each `exported` (the two parts a walk
reads, with the build’s `run_id`, `config_hash` and link), `skipped`
(the export had no finished build of it), `not_held` or `not_exported`,
with the FWA object each needs loaded.
`lnk_downstream_load(conn, files, cfg)` fetches and checks every part
before writing, refuses a gap unless `allow_missing`, refuses to replace
rows the schema built itself or holds from no recorded load unless
`replace`, loads every group in one transaction, and records each load
in `<schema>.log_downstream_load`, so loaded rows are never mistaken for
built ones. It reports a dependency built under another `config_hash`
than the target’s bundle, and refuses nothing for it; its input report
names each input it could not compare (no identity recorded at build, or
no input record), so silence means agreement, never “not compared”.

- **Input snapshots** (each run entry’s `inputs`): CABD and PSCIS, the
  two inputs with no version handle, province-wide at
  `inputs/<cabd_dams|pscis_assessment>/<content md5>.parquet` (every
  column as text, geometry as hex EWKB; kind `input` in `files`, written
  once), only for a build whose logged `artifact_content_md5` is what
  the exporting database holds now, because the builds ran on several
  hosts with loads of their own. Otherwise the entry says why:
  `not read` (CABD under `dams = FALSE`), `no content identity at build`
  (every build before \#465), or `changed since build`. A key already in
  the root is referenced without asking again. Observations and modelled
  crossings are versioned objects: the entry cites each build’s loader
  version id and ETag. The loader compares these with this database
  (content md5 now, the loader’s version id) and reports, never refuses,
  a difference.

What it does not cover: the target’s own inputs still decide its own
barriers and lifts, and `observations_province` (every group’s records,
upstream ones too) is a machine primitive, not an export part, so a
newer local record can lift a barrier the provincial run did not. The
machine also needs the dependencies’ FWA streams: the target’s gradient
search runs along whole lines, the dam and crossing snaps cross group
boundaries, and the downstream check (§8c) matches dams to streams. The
round trip is proved on one host
(`data-raw/logs/downstream_export_465/`); a database holding only some
groups is not yet tested.

**The column contract lives in crate (#333)** as
`nge/habitat/fwa/v1/segment`
(`inst/extdata/schemas/nge/habitat/fwa/v1/segment.yaml`, with
`mapping_code_barrier` from crate 0.26.0 on). link reads it from the
installed crate (asking for 0.26.0 when the export or a reader runs, not
through its `Imports:` floor, so modelling on a host with an older crate
is not stopped) and keeps its own type check (`.lnk_export_conform()`);
the manifest’s `datasets[].schema` cites crate’s file at its release tag
(`url`), and the export refuses a crate installed from an unreleased
commit, which has no tag. `exported_by.contract_md5` is an md5 over the
columns’ names and types in order (before 0.85.0, of link’s YAML file),
beside `crate_version`. A change to the columns is a crate release
before link raises its floor. The per-group parts’ contracts stay in
link.

**A published build must be one a consumer can name and rebuild
(#334).** PUBLISH (`.lnk_publish_refusals()`, `R/lnk_publish.R`) refuses
a tree with a build that has no `run_uid`, a dirty link or fresh tree
(or one whose state was not recorded), or no thresholds logged at its
`config_hash`; a recompute behind it with no `run_uid` or a dirty tree;
or a config exported from a dirty link tree.
`LNK_PUBLISH_ALLOW="<reason>"` publishes past them, and the manifest
records the reason and every refusal (`publish_allowed`). A test-looking
`run_label` is not a gate: nothing defines one, and `run_uid` with a
clean tree covers what it was for.

**Each run logs a digest of its persisted streams** (`log.streams_md5`,
`.lnk_streams_md5()`, written when the run finishes): `v1:` and the md5
of each row’s md5 in `id_segment` order, over `cols_streams` in order,
doubles as IEEE 754 bytes and geometry as hex EWKB, so neither
`extra_float_digits` nor the row order moves it and a consolidate’s text
`COPY` keeps it. Nothing rewrites `streams` after the run finishes (the
habitat gate and the recompute write access, habitat and mapping code).
An export recomputes it for every group and stops on a difference (the
rows are not that build’s); a build from before it reads `no digest`,
counted per config (`configs[].streams_digest`) and on each run.

**How PUBLISH talks to S3 (#488).** Each `aws` process costs a fixed
start-up and round trip whatever it moves (about 2.4 s each on the cloud
host that measured 53.5 min for a province, about 0.55 s on a local
machine), so PUBLISH spends as few processes as it can and runs the rest
concurrently. The checks read one `list-objects-v2` of the prefix (the
current ETag of every key), not a `head-object` per key. Every put
(parts, changed per-group parts, the dependency map, new write-once
keys) goes on one PSOCK pool of `LNK_PUBLISH_JOBS` processes (default 8,
1 to 64; `.lnk_publish_run()`), each with `--content-md5` and answering
with its `VersionId`. The pool is PSOCK, not forks, because the refusal
gate has opened duckdb by then. It returns only when every put has, and
every result is checked (exit status, R error, missing result) before
anything else runs, so a failed put, a 412 on a write-once key or a put
answered without a `VersionId` stops PUBLISH before the manifest. The
stale deletes after the manifest go on the same pool. Each step prints
its seconds. A test runs the driver against a stub `aws` and holds the
order: the manifest put starts after every other put has ended.

**What PUBLISH compares with stays what it judged.** The live manifest
is read once, and its ETag kept. That ETag is read again just before the
first put, and a manifest that changed, went or appeared stops PUBLISH
with nothing written. The new manifest then goes up with `--if-match`
that ETag (`--if-none-match` where there was none), so a publish that
finished in between is not written over: PUBLISH stops before the
deletes. This root’s parts are up by then; to repair it, publish the
other tree again or restore the parts’ older versions (below). A publish
whose parts are still going up has no manifest to see yet, so run one at
a time. An `aws` that does not know `put-object --if-match` is refused
before anything is written. With no manifest at the target there is
nothing to compare with, which the log says; `--first` says it is
expected, allows it and does not ask for it. `LNK_PUBLISH_REPLACE=1`
prints each loss it goes past, and the manifest lists them
(`publish_replaced`, beside `publish_allowed`). A publish that replaced
nothing carries no such field; the same root published again, with no
build in between, keeps the one it wrote.

**Versions (#334).** fresh-bc’s versioning is Enabled (bucket-wide;
PUBLISH asserts it). Each part’s, changed per-group part’s and the
dependency map’s `VersionId` comes from its put’s reply; an unchanged
per-group part’s comes from one `list-object-versions` of its prefix
(`IsLatest`; delete markers are listed apart). That listing stays
bounded, because noncurrent versions under `habitat/` expire (below).
PUBLISH writes them into the local manifest atomically and then uploads
it, so the copy read back is the one written.
[`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md)
returns `version_id`, and
[`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md)
and
[`lnk_downstream_load()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_load.md)
(through
[`lnk_downstream_files()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_files.md)’s
`version_id`) fetch that version (`s3api get-object --version-id`,
`?versionId=` over https), so a reader pinned to a manifest reads
exactly the parts it lists, for as long as the bucket keeps them. Naming
a version needs `s3:GetObjectVersion`, which a reader granted only
`s3:GetObject` (a scoped user) lacks; such a reader falls back to the
current object, and the md5 check then refuses it once a republish has
changed it. The manifest cannot name its own version: pin it with
`aws s3api list-object-versions --bucket fresh-bc --prefix habitat/fwa/v1/manifest.json`
and read the one you want with `get-object --version-id`.

**How long a version is kept.** fresh-bc’s lifecycle rule
`noncurrent-30d-habitat` expires a version under `habitat/` 30 days
after a publish supersedes it, the manifest’s own old versions included
(read live on 2026-11-29 UTC; the rule lives in the infrastructure
repository). Expiry runs asynchronously, so a superseded version is
readable for at least 30 days after the republish that replaced it, and
not reliably after. Every PUBLISH puts every config’s segment parts
again, changed or not, so it supersedes the versions of configs it did
not rebuild too. An export drops `version_id` from the entries it
carries forward, so compare two manifests by `md5`. Past the 30 days the
versioned read fails and the reader falls back to the current object:
the md5 check refuses it unless that part’s content is unchanged, and a
part deleted as stale at the republish fails outright. A consumer that
pins a build for longer (a published floodplain item) keeps its own copy
of the parts it relies on (owner, 2026-11-29, \#334). It is a time rule,
not a count: a version superseded more than 30 days ago is no longer
reliably readable, however few publishes followed it. Separately, the
bucket-wide `transition-to-standard-ia` rule moves current objects of
128 KB and up to Standard-IA after 30 days, every segment part among
them, and a Standard-IA object bills a retrieval fee per read.

**The crossings and dams below: `mapping_code_barrier` (#630).** Which
crossings count as barriers does not change `access`, so a crossing rule
(§2a) changes nothing in it. The export carries the second token of
`mapping_code_<sp>` beside it (`nullif(split_part(code, ';', 2), '')`
from `streams_mapping_code`): `NONE`, `MODELLED`, `ASSESSED`, `DAM` or
`REMEDIATED` under the shipped token rules (§4: which applies differs by
residence, any but `NONE` can leave another barrier unnamed, and
`REMEDIATED` is a fixed, passable crossing). It is NULL, never `""`,
where the species is blocked (the code carries no barrier token, though
known habitat there still reads `SPAWN` or `REAR`), where the build
wrote no mapping codes (a re-model clears the group’s old ones), and in
a part exported before the column; `access = 0` tells the first from the
others. It was added to v1 as `access` was (#423), so an older part
loads with it NULL, and a root holds one set of columns: every config in
it is exported again before the next province PUBLISH.

**The tiles (#335).**
[`lnk_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_build.md)
writes one PMTiles file per config at
`tiles/v2/config=<config>.pmtiles`, for a map to read by HTTP range
requests (the whole-Wedzin Kwa webmap in the infrastructure repository
draws them; link ships no viewer). One layer, `habitat`, one feature per
segment: its line, and per species the config models `<sp>_access`,
`_mapping_code_barrier`, `_spawning`, `_rearing`, `_lake_rearing`,
`_wetland_rearing` (flags 0 or 1; access 0, 1 or 2; the barrier token
text) beside `blue_line_key`, both measures, `watershed_group_code`,
`stream_order` and `edge_type`, so a click finds the segment’s rows in
the parquet. A species not modelled in a group has no value there
(absent, read as null), never 0; the token has none where access is 0.
The contract is link’s, `inst/extdata/tiles_habitat_v2.yaml` (columns,
the zoom each stream order first appears at, 5 to 14); a change to it is
a new version and a new key, `tiles/v3/`, never new contents at `v2`’s.
link builds one version at a time, so v1 (`tiles_habitat_v1.yaml`, v2
without the token) is no longer built (owner, 2026-12-19). A v1 file
lasts only in a root nobody publishes again: the next PUBLISH there
lists v2 keys, refuses to drop the v1 one without
`LNK_PUBLISH_REPLACE=1`, and deletes it with that set, so a map moves to
the v2 key before it. The builder refuses parts with no access code, or
with no token on an accessible segment (`.lnk_tiles_barrier_check()`),
because the loader fills a column an older tree lacks with NULL and the
tiles would silently lack it. What a key holds is defined by the YAML
and the code together, so its identity is a fingerprint
(`.lnk_tiles_fingerprint()`): the md5 of the YAML, the feature SQL the
builder generates and tippecanoe’s arguments. Each released version’s
value is held in `.lnk_tiles_fingerprints`; the builder refuses a
checkout that computes another, carry-forward and PUBLISH compare
entries against it, and the tiles test fails until an edit moves to a
new version.

- **Built from the published parts, not a database’s copy.** The builder
  loads the config’s parts with
  [`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md)
  (md5-checked) into a scratch table it creates and drops, so the
  entry’s `sources` are those parts’ md5s; any other table could vouch
  for nothing. Each line is the segment’s FWA feature joined by
  `linear_feature_id` and cut with
  `ST_LocateBetween(geom, downstream_route_measure, upstream_route_measure)`,
  forced 2D, one part (`.lnk_segment_lines_sql()`, shared with \#332);
  never a join on measure equality. A segment whose feature this
  database lacks, a cut that is not one line, or segment columns that
  differ between species refuse the build rather than leave segments
  out. tippecanoe itself still drops a line too short to draw, and
  nothing reads the file back: the first province build lacked 957 of
  5,457,601 segments at zoom 12 and 60 at zoom 14 (version 1 tiles;
  version 2 was not counted). So look a segment up in the parquet, not
  the tiles. Both files are made in R’s temporary folder first, about 8
  GB together for a province config on version 1 (6.6 and 1.5): point
  `TMPDIR` at a disk with more than that. tippecanoe’s own working files
  go to `/tmp` whatever `TMPDIR` says. Features go to tippecanoe as
  newline-delimited GeoJSON built in SQL; tippecanoe (2.17 or later)
  must be on the PATH of the host that builds (owner, 2026-12-01: every
  building host, the cloud image included).
- **Sources are compared by key and md5**, so the same bytes under
  another part key (another species) are other parts.
- **Same input, same bytes.** tippecanoe writes the same file twice from
  the same input, which `build$features_md5` names (the md5 of every
  feature handed to it: the parts’ values and this database’s FWA
  lines). Nothing compares FWA between builds; two builds with one
  `features_md5` read the same lines. It also writes its command line
  into the file’s metadata, so the builder runs it with relative names:
  an absolute path would put the building machine in a published file.
  PUBLISH skips a tiles file whose ETag is already its md5, as it does
  per-group parts.
- **Regenerated per build, carried forward otherwise.** BUILD’s
  `--tiles` builds each exported config’s tiles after the export and
  lists them in the manifest (`tiles[]`: config, key, bytes, md5,
  features, species, sources, and `build`: link version, sha, dirty,
  tippecanoe version and arguments, contract version and fingerprint,
  `features_md5`; `version_id` after PUBLISH). The fingerprint and
  link’s sha are read when the build starts, and a build whose checkout
  or contract moved by its end is refused. BUILD reads link’s sha and
  dirty flag before its export writes the root (a root inside the
  checkout would read dirty after) and hands them to the builder, so the
  tiles record what the parts’ `exported_by` records. An export drops
  the tiles of each config it names, file too (they came from the parts
  it replaced), and carries the others forward while the file holds its
  md5, its sources are still the config’s parts, and tiles at this
  version’s key were built under this link’s contract fingerprint.
  PUBLISH refuses a root that would drop a live tiles key
  (`.lnk_manifest_tiles_lost()`, by key, so a `tiles/v2/` file does not
  stand in for the `tiles/v1/` a map reads: the first PUBLISH of v2 over
  a root with v1 tiles needs `LNK_PUBLISH_REPLACE=1`) or fill a
  published key under another fingerprint
  (`.lnk_manifest_tiles_redefined()`), both past
  `LNK_PUBLISH_REPLACE=1`, which also lifts the other regression checks
  and lets the stale delete remove the old key; and, past
  `LNK_PUBLISH_ALLOW`, tiles built from a dirty tree, from other parts
  than the manifest lists, or under another fingerprint for their
  version.
  [`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md)
  returns the entries as its `tiles` attribute.
- **Who can read them.** The prefix is private until public read opens,
  so until then a map reads with credentials. The bucket’s
  `transition-to-standard-ia` rule will move a tiles file to Standard-IA
  after 30 days, and a map reads one by many range requests, each billed
  a retrieval fee there; a lifecycle exclusion for `tiles/` is asked of
  the infrastructure repository before public read opens it to browsers
  (owner, 2026-12-01).
- **A trial of a few groups goes to a prefix of its own (#566).** A
  tiles entry names every part of its config as its sources, so tiles of
  a few groups can never sit in the published root. Export them into an
  empty root (BUILD
  `--configs=default:<schema> --wsgs=<groups> --tiles`) and PUBLISH that
  root with `--target=` set outside `habitat/`, such as
  `s3://fresh-bc/habitat-trial/fwa/v1`: an empty target has no live
  manifest, so nothing is compared or replaced. A host whose builds are
  older than the published root’s cannot BUILD `--tiles` into a copy of
  that root, because the export would put its older builds in place of
  the newer ones.
  [`lnk_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_build.md)
  called directly can: it tiles whatever parts a catalog lists, the
  published root’s included, on any host with the atlas’s stream
  network, and the internal `.lnk_manifest_tiles_set()` then writes the
  entry. Such a prefix is outside the noncurrent-expiry rule for
  `habitat/`, so deleting it means deleting every object version. BULK
  and MORR: 2.8 min to build, 20.1 MB, 0.2 min to publish
  (`data-raw/logs/tiles_trial_566/`). Each trial takes its own prefix:
  the crossing-rule scenario beside `default` and `default_tuned`, with
  version 2 tiles, is at
  `s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1`
  (`data-raw/logs/crossing_rule_630/`). The scenario under both models
  (#711: `default`, `default_xing`, `default_tuned`,
  `default_tuned_xing`, with the roll-up table), built since \#690
  opened the tuned bundles’ upper flow limits for chinook, coho and
  steelhead rearing, is at
  `s3://fresh-bc/habitat-trial/crossing-rule-2/fwa/v1`, and the first is
  kept.
- **The crossing layer (#711).** One GeoJSON point per PSCIS crossing
  two builds of the same groups placed: its outlet drop, the province’s
  result, a reviewer’s correction, what decides it under the drop rule,
  and whether each build holds it as a barrier. BUILD and PUBLISH:
  `data-raw/habitat_crossings_publish.R`; contract
  `inst/extdata/crossing_layer_v1.yaml`. It sits beside an export and is
  not in its manifest (`habitat-trial/crossing-rule-2/crossings/v1/`,
  private); its own `receipt.json` names the two builds. The builder
  (`R/lnk_crossing_layer.R`) works out what each build should hold from
  the crossing’s own values and refuses where the persisted barriers say
  otherwise, where the two builds place a crossing differently, where
  the PSCIS table is not the load both read, and where our own field
  assessments (`crossing_assessments_link.csv`) have rows, which its
  columns cannot show. An assessment link places on no stream is not in
  it: no build counts it.
- **Change tiles: one config against another (#593).**
  `lnk_tiles_diff_build(from, to)` writes one PMTiles file per pair at
  `tiles/diff/v1/<to>~<from>.pmtiles`, layer `habitat_change`, so a map
  shows what a second config changes with one style rule rather than a
  join of two tile sources, which a browser map cannot make. Every
  segment is a feature, so the two configs must hold the same segments:
  per species modelled in its group under both, `<sp>_spawning` and
  `<sp>_rearing` are 1 (gained under `to`), -1 (lost) or 0, and
  `n_gained` / `n_lost` count its cells, so `n_gained + n_lost > 0`
  draws what changed. Both configs’ parts load into one scratch table
  (md5-checked, as for the tiles) and are joined on the segment key, so
  the two must cut the same network: the builder refuses a segment under
  one config only, segment columns that differ, a species modelled in a
  group under one config only, access that differs, or no access to
  compare (a tree exported before \#423): a change in a flag would then
  be a change in the network, not in the habitat rules. Two builds pass
  when they share the `cut` and `acc` tokens and were made at one commit
  from the same inputs for the same groups (the tokens do not name data
  vintage). The causes are part of the fingerprint, so dropping one is a
  new contract version. Its own contract
  (`inst/extdata/tiles_habitat_diff_v1.yaml`) and fingerprint
  (`.lnk_tiles_diff_fingerprints`), the same rules as the tiles’. The
  manifest lists them in `tiles_diff[]` (the tiles’ fields with `from`,
  `to`, and `segments_changed`; sources are both configs’ parts); BUILD
  makes them with `--tiles-diff=<to>~<from>` after `--tiles`; an export
  naming either config drops them, file too, and carries them forward
  otherwise; PUBLISH puts, versions, reads back and refuses to drop or
  redefine them as it does tiles (`.lnk_manifest_tiles_diff_lost()`; a
  later contract version’s key even past `LNK_PUBLISH_REPLACE=1`), and a
  dirty build or stale sources are refusals.
  [`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md)
  returns them as `tiles_diff`.

**The roll-up table: what the root adds up to (#631).**
[`lnk_scenario_rollup()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_rollup.md)
writes one CSV over every config in the root,
`rollup/v1/habitat_km.csv`: km of spawning and rearing per config, group
and species, by access code, barrier token and waterbody (`stream`,
`lake`, `wetland`, `lake_connection`). A page beside the tiles reads its
numbers there instead of summing tiles, which cannot be summed.
Contract: `inst/extdata/rollup_habitat_v1.yaml`, with a fingerprint over
it, both queries and how a scenario is written
(`.lnk_rollup_fingerprints`), under the tiles’ rule: a change to what
the key holds is a new version, `rollup/v2/`.

- **How it sums to
  [`lnk_rollup_wsg()`](https://newgraphenvironment.github.io/link/reference/lnk_rollup_wsg.md).**
  Per config, group and species, the `spawning` rows are `spawning_km`;
  the `rearing` rows but `lake_connection` are `rearing_km`; those are
  `rearing_lake_connection_km`. Six decimals a row, so a sum over n rows
  is within n half millimetres. `accessible_km` is not there: the table
  holds habitat only.
- **Zero rows.** A species modelled in a group with none of a habitat
  has one row of 0 km, the last three cells blank; a species not
  modelled there has no row. Known habitat above a barrier has `access`
  0 and no token, in rows of its own, so summing over `access` 1 and 2
  leaves it out.
- **`barrier_scenario`** is the rule ids of the
  `parameters_barrier_rules.csv` each build ran under, sorted and joined
  by `;`, read from the root’s own bundle copy: `files[]` keys under
  `config/sha256-<hash>/`, by the group’s run’s `config_hash`. Never
  from `bundles[].files`, which lists files only for a hash equal to the
  bundle’s at the last export. A copy with no rules file ran the
  built-in `status`; a hash with no copy, or two rules files, is a
  refusal. The ids name rules and not their thresholds:
  `barrier_rules[]` in the manifest gives each file’s key and md5.
- **The database supplies only the waterbody.** The parts carry
  `linear_feature_id` and no `waterbody_key`, so each line’s water is
  read from the Freshwater Atlas through the package’s own rules
  (`.lnk_sql_waterbody_class()`, `.lnk_sql_lake_connection()`). A line
  it lacks or gives another edge type is a refusal, and so is one whose
  `waterbody_key` is in no lake, reservoir, wetland or river polygon:
  the rules read a line with no polygon as `stream`, so a part-loaded
  atlas would turn lake km into stream km. The atlas itself has no
  polygon for 12 keys (19 lines, in CHWK, OKAN, REVL and SHUL,
  2026-12-24); those are listed in `.lnk_rollup_keys_no_polygon` and
  count as `stream`, as in
  [`lnk_rollup_wsg()`](https://newgraphenvironment.github.io/link/reference/lnk_rollup_wsg.md).
  Everything else is summed in duckdb from the md5-checked parts, on one
  thread, so one root and one atlas give the same bytes. The entry does
  not name the atlas it read.
- **BUILD `--rollup`** writes it last, after an export and its tiles, or
  alone: `habitat_publish.R --root=<dir> --rollup` works on a root
  already built, exports nothing, and stops on any argument but
  `--report`. Alone, the root must match its manifest first, the old
  table left out, so a lost or half-written one does not block its own
  replacement.
- **Any export into the root drops it,** entry and file, whichever
  config it names, because the table covers them all: run `--rollup`
  again before a PUBLISH. The republish commands `study_area_finish.sh`
  prints do not pass it, so over a published root that has one, that
  PUBLISH is refused and names the remedy. PUBLISH otherwise treats it
  as it does change tiles: a dirty build, other sources than every part
  listed, or another contract is refused, and a later contract version’s
  key is not dropped even with `LNK_PUBLISH_REPLACE=1`.
  [`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md)
  returns it as `rollup`.
- **A root exported before `mapping_code_barrier` has none** until every
  config in it is exported again.

**The review set: what two configs draw, with the grades (#332).**
[`lnk_review_build()`](https://newgraphenvironment.github.io/link/reference/lnk_review_build.md)
joins the habitat of `default_tuned_review` and `default` to the grades
the knowledge repository made from the same build
(`habitat/review_grade/`), and cuts each segment’s line, for the five
groups those grades cover (BULK, ELKR, MORR, PINE, SETN; ELKR since
link#700). It is published on its own at
`s3://fresh-bc/habitat/review_segment/`, not in the export’s root, and
each build replaces it: `segments.parquet` (GeoParquet 1.1, EPSG:3005),
`keys.parquet` (the grades’ key table, byte for byte) and `receipt.json`
(crate’s receipt, which is its only index). Contract:
`inst/extdata/review_segment_v1.yaml`.

- **The grades’ keys make the rows:** one for every segment of the
  groups a key names, drawn or not, so a segment in PINE has four rows,
  one in ELKR six and one in the other three groups ten. A species the
  build models with no key (CM, KO, PK, RB) has no rows. A key with no
  groups would have none either, so take a key’s status from
  `keys.parquet`. Westslope cutthroat is in ELKR alone: its rearing is
  `underpowered`, drawn whole, and its grades withheld.
- **Rebuild it** after either input is published again, from a commit
  with nothing uncommitted and into a directory outside the checkout:
  `Rscript data-raw/habitat_review_publish.R --dir=<dir>`, then the same
  with `LNK_PUBLISH=1`. About 10 s once the inputs are cached. The
  receipt goes up last, all three are read back by sha256, and an
  unsigned request for each must answer 403.
- **After a new build of `default_tuned_review`**, in order (link#690):
  export it, have the knowledge repository grade it, build this set,
  then its tiles. The grading script refuses a schema whose logs hold
  two runs, which a rebuilt schema’s do; give it the schema of views
  `data-raw/logs/rearing_limits_690/grade_views.sql` makes of the new
  run instead of deleting log rows. Between the export and the grades
  this set cannot be built.
- **It refuses, naming each cause, and a count where rows are at
  fault,** grades made from another `run_uid`, `config_hash` or groups
  than the export’s config; a key whose groups are not the ones the
  export models its species in; a grade row with no segment, or the
  reverse; a segment under one config only, or at another position or
  access; and a line this database’s atlas does not cut to the segment’s
  length within 1 mm. `length_metre` is held to 1 mm and never compared
  exactly: it differs by up to 5e-12 m between the grades and the parts.
- **So exporting `default` again at other cuts stops it,** and so does a
  new `default_tuned_review` build until the grades are made from it.
- **The rows are in segment order, then species and stage,** because
  each line repeats once per key and zstd then stores it about once: 61
  MB for the first four groups, against 442 ordered by species and
  stage.
- **The atlas has lines with no segment.** link models no line without a
  local watershed code (1,276 of 78,273 km in the five groups, mostly
  side channels), so a gap on the map is not “no habitat”.
- **`accessible` can be false where `access` is 1** (66 rows of
  1,941,640): `access` is right (§3), and those rows draw no habitat and
  hold no grade.
- **No desktop GeoPackage.** A GDAL or QGIS with the Parquet driver
  reads the file, and `ogr2ogr -f GPKG review.gpkg segments.parquet`
  makes one.
- Proof and evidence: `data-raw/logs/review_segment_332/`; with ELKR in
  it, `data-raw/logs/elk_review_700/`.

**The review tiles: the review set as one file a map draws from
(#694).**
[`lnk_review_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_review_tiles_build.md)
makes them from a review set alone, with no database, and
`data-raw/habitat_review_tiles_publish.R` builds and publishes them at
`s3://fresh-bc/habitat/review_tiles/`, private and replaced by each
build: `review.pmtiles`, `keys.json` and `receipt.json`. Contract:
`inst/extdata/review_tiles_v1.yaml`.

- **One layer, `habitat_review`, with one feature per segment** and a
  column per species and stage (`bt_rear_habitat_tuned`,
  `bt_rear_grade_class`), access once per species (`bt_access`). A layer
  per species and stage would make the file 2.4 times the size, and a
  map would fetch every layer of a tile anyway.
- **What is blank in the set is absent in the tiles, never 0.** `grade`
  is rounded to 4 decimals, so a 0 is a grade under 0.00005; colour by
  `grade_class`.
- **`keys.json` holds what a map says beside the lines,** for every key,
  any with no lines included: status, what is drawn, the difference, and
  the seven limits that go beside the grades. tippecanoe carries no
  metadata of ours.
- **Make them again whenever the review set is replaced:**
  `Rscript data-raw/habitat_review_tiles_publish.R --dir=<dir>`, then
  the same with `LNK_PUBLISH=1`, from a commit with nothing uncommitted
  and into a directory outside the checkout. About half a minute.
  PUBLISH refuses tiles whose receipt names another recipe or other
  bytes than the review set published then; nothing makes published
  tiles follow a set replaced later.
- **The build reads its own file back** before it writes the receipt,
  because tippecanoe can stop part way and leave a file that opens: the
  top zoom must be 14 and hold as many segments as were written.
- **Compare decoded measures with duckdb or a JSON parser, not
  [`as.numeric()`](https://rdrr.io/r/base/numeric.html):** on some
  machines R’s own parser is off in the last bit, which reads as tiles
  that lost digits.
- Proof, a page that opens the file, and evidence:
  `data-raw/logs/review_tiles_694/`.

**Private under `habitat/` (2026-12-28).** The review sets,
`habitat/review_grade/` and `habitat/review_segment/`, and the tiles
made from them, `habitat/review_tiles/`, are working sets that stay
private, so a public read grant on `habitat/` must leave them out.

**Not yet:** public read (an infrastructure change after the account’s
budget and anomaly alerts; it will grant `s3:GetObjectVersion` beside
`s3:GetObject`, so an anonymous reader can name the versions a manifest
lists, owner 2026-11-29). The grant goes on `habitat/fwa/v1/`, not
`habitat/`, which would take in the review sets above (link#718). That
prefix also holds two tuned configs, `default_tuned_parent` and
`default_tuned_review`, which need a decision before the grant.

## 7. Where every rule lives

| Rule | File | Drives |
|----|----|----|
| Per-species gradient access threshold | `configs/<name>/parameters_fresh.csv` → `access_gradient_max` | gradient `blocks_species` (§2a) |
| Per-species observation override | `parameters_fresh.csv` → `observation_*` | barrier-skip via observations; feeds habitat (`lnk_pipeline_classify`) AND access (anti-join in `barriers_<sp>_access`, persisted as `barrier_overrides`, \#200) |
| Habitat dimensions (which edge / waterbody types spawn or rear, lake/wetland rules, bypasses) | `configs/<name>/dimensions.csv` → [`lnk_rules_build()`](https://newgraphenvironment.github.io/link/reference/lnk_rules_build.md) → `rules.yaml` | `frs_habitat_classify()` (token1 habitat) |
| Habitat thresholds (per-species spawn/rear gradient max, channel-width min/max, lake-area floor) | `configs/<name>/parameters_habitat_thresholds.csv` (#282) → `.lnk_habitat_thresholds_csv()` → [`fresh::frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.html) | numbers the `rules.yaml` rules inherit when they set none of their own |
| Through-wetland rearing (FWA 1050/1150) and the near-river scope | `dimensions.csv` → `rear_wetland_flow`, `rear_near_river` → [`lnk_rules_build()`](https://newgraphenvironment.github.io/link/reference/lnk_rules_build.md) | the 1050/1150 rule’s shape; `near_river: false` stamps (always on river-polygon rules) |
| The near-river pair (a river of at least a size within a distance downstream) | `parameters_habitat_thresholds.csv` → `<stage>_river_*` (#364, fresh#263) → [`fresh::frs_params()`](https://newgraphenvironment.github.io/fresh/reference/frs_params.html) | inherited by every rule with a size test that is not stamped out; walked into `streams_near_river` |
| Species residence (resident/anadromous/spawn-only) | `configs/<name>/dimensions.csv` → `residence`, and `rear_no_fw = yes` for spawn-only (#189) → `.lnk_species_residence()` → `.lnk_mapping_code_persist(cfg =)`. The exported [`lnk_mapping_code()`](https://newgraphenvironment.github.io/link/reference/lnk_mapping_code.md) / [`lnk_pipeline_mapping_code()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_mapping_code.md) read it through `cfg` (#512); a bundle with no `residence` column, or a call with no `cfg`, keeps the sets coded before (CH, CM, CO, PK, SK, ST anadromous) | which mc_barrier flavor + spawn-only token1 of every persisted mapping code (model and recompute) |
| The mapping code’s barrier token | `configs/<name>/parameters_mapping_code_rules.csv` (#197), else `inst/extdata/parameters_mapping_code_rules.csv` → `.lnk_mc_rules()` → [`lnk_pipeline_mapping_code()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_mapping_code.md) | token 2 of every mapping code (§4) |
| Which crossings are human-made barriers | `configs/<name>/parameters_barrier_rules.csv` (#341) → `.lnk_barrier_rules_apply()` → `crossings.barrier_rule_id` | the anthropogenic, PSCIS and dam barrier sets and unify’s anthropogenic rows (§2a); never access |
| Further observation-lift rules per species | `configs/<name>/parameters_barrier_lifts.csv` (#236; `default` declares BT’s `salmon` rule, \#535) → `.lnk_lift_rules()` | lifts beside each species’ own `parameters_fresh` rule (§5, “Several lift rules per species”) |
| Dam / anthropogenic blocking of a species | **nowhere** — a barrier rule’s `outcome` accepts only `barrier` | `blocks_species` (§2a). The split piece of \#479 adds `blocks` rows. |
| Which fish records count, as which species, from which date (the record rule) | `configs/<name>/species_pooling.csv` (aliases and pooling) + `pipeline: observation_record_date:` + `parameters_fresh.csv` → `observation_date_min` (#470) → `.lnk_observation_species_map()` | the observation cuts, code 2 and the lifts’ records (§7, “The record rule”); the presence check and measures read its aliases |
| Which rules species run | `configs/<name>/species_modelled.csv` (#432) → [`lnk_config()`](https://newgraphenvironment.github.io/link/reference/lnk_config.md) → `cfg$species` / `cfg$species_paused` | everything species-keyed: gradient breaks, classify, access, mapping code (§7, “Pausing a species”) |
| What each config column means | `configs/dictionary_*.csv` (one per bundle file), rendered as `configs/README.md` by `data-raw/dictionary_readme_build.R` (#75; `test-dictionaries.R` fails on a stale README) | data dictionaries — per-column type, group, default, description, and (for most) `owner` + `consumed_by` <file:line>; [`lnk_rules_build()`](https://newgraphenvironment.github.io/link/reference/lnk_rules_build.md) warns on a `dimensions.csv` column the dictionary does not list (`strict = TRUE` stops) |
| The sample rules (`inst/extdata/parameters_habitat_rules.yaml`, fresh’s fallback without a config) | `data-raw/build_rules.R`: `default`’s `dimensions.csv` (copied to `inst/extdata/parameters_habitat_dimensions.csv`) with `default`’s thresholds (#129) | nothing a run reads; fresh’s weekly `sync-link-rules` workflow opens one `rules-sync` PR when link main’s differs from fresh’s copy |

**Build the rules under a UTF-8 locale.** Under `LC_CTYPE=C`,
[`yaml::as.yaml()`](https://yaml.r-lib.org/reference/as.yaml.html)
writes a non-ASCII value as `<U+00E9>`, so the file and its checksum
change with nothing refusing it.

### The record rule: which fish records count (link#470)

One rule decides which bcfishobs records a build reads, as which
species, wherever records are read: the observation cuts (§2c), code 2
of the access walk, and the lifts (§5).
`.lnk_observation_species_map(cfg, loaded, wsgs)`
(`R/lnk_observation_records.R`) resolves it per group:

- **Codes.** Each species the group’s presence row marks present (every
  presence column, not only `cfg$species`: CT, DV, KO and RB records
  still cut) counts its own code. Where the bundle declares
  `species_pooling.csv`, \[lnk_species_pooling()\] adds what it pools:
  another species’ records (DV as BT where the two names mean one
  species; in `default`, ST as RB, link#501) and alias codes that are no
  species column, at the `province` scope (`SST`, `WST` as ST and as RB;
  `ADV` as DV; `ABT` as BT; `CCT`, `ACT`, `CT/RB` as CT) or regionally
  (`BT/DV`, `DV/BT` as BT only where DV pools into BT). A row counts one
  code as one target: aliases do not chain (`ADV` never reaches BT
  through DV), so a code counting as two species has a row for each
  (`RB ← SST` beside `ST ← SST`). Readers key on the record and the
  species it reads as: the presence check and `.lnk_presence_measures()`
  give such a record a row per species, and the zones fold an alias into
  every species it counts as in every group. `RB/CT` counts as nothing.

- **Rainbow trout and steelhead** (`default`, link#501). A steelhead
  record (`ST`, `SST`, `WST`) counts as rainbow trout where RB is marked
  present; a rainbow trout record never counts as steelhead, so a
  resident rainbow above a falls cannot open steelhead access. The two
  are one species (*O. mykiss*) whose juveniles cannot be told apart in
  the field: 58 % of RB records sit in water steelhead can reach (no
  unlifted natural barrier to steelhead below; dams, and whether
  steelhead live there, are not counted), and 348 ST records sit above a
  barrier no steelhead lift opens (`data-raw/logs/rb_st_497/`). Counted
  as RB, a steelhead record takes RB’s date floor (none), so undated and
  pre-1990 ones cut and set RB’s code 2; a lift still needs a dated
  record (§5). RB’s top record per line is then the higher of the RB and
  steelhead tops, which moved in 77 groups when measured. A bundle with
  no tracker counts each species’ own code only, as bcfishpass’s
  `load_observations.sql` does: it tests the recorded code against the
  presence table’s codes, so its `species_code_remap` of the cutthroat
  aliases renames only records already coded `CT`
  (`smnorris/bcfishpass@3bd2824`; on its output 0 of 2,004 alias records
  in SQAM, LFRA and VICT reach its upstream arrays,
  `data-raw/logs/record_rule_470/`).

- **Kokanee and sockeye** (`default`, link#516). A `KO` record counts as
  KO only, and a sockeye record never counts as KO. Which groups mark KO
  is the knowledge repository’s kokanee rule (its
  `research/kokanee_sockeye.md`), applied to link’s presence measures:
  present where a counting `KO` record lies in a lake not on DFO’s list
  of known sockeye lakes, or above a barrier that blocks O. nerka with a
  lake above it; introduced kokanee count. 129 groups at \#516; eleven
  with records stay absent (every lake record in a known sockeye lake,
  or no lake record and none above such a barrier;
  `data-raw/logs/presence_check_516/`).

- **Whose group.** A record counts as what its own group’s presence and
  pooling say, as presence already worked: a DV record in a pooled
  upper-Skeena group counts as BT for every barrier and segment
  downstream of it, in the lower Skeena too.

- **Dates.** `pipeline: observation_record_date:` `any` (when absent;
  `bcfishpass`) counts every record. `lift_floor` (`default`) holds each
  species’ records to its lift floor (`observation_date_min`): salmon,
  steelhead, GR and KO from 1990-01-01; a species with no floor counts
  every record, undated included (`default`’s WCT floor is empty since
  \#470 for that reason; its lift still drops undated records, §5). A
  lift list that mixes floors is refused under `lift_floor`, since the
  stricter would silently win.

- **Year limits.** A tracker row’s `obs_year_max` holds that code to
  records dated in or before the year.

- **Link’s own records count in the presence check, with blank
  measures.** The 50k code, zone and lake measures read the provincial
  table’s waterbody columns, which are not filled for them.

- **Link’s own records (link#542).** A bundle’s
  `overrides/observations_link.csv` (`default` declares it, holding one
  reviewed row since link#572: `lnk_000001`, the owner’s night snorkel
  sighting of a westslope cutthroat in Little Glacier Creek, DUNC,
  February 2009 (an estimate, entered as 2009-02-01), at 780 m on
  `blue_line_key` 356561251, below the line’s first gradient barrier, at
  910 m in `fresh_default`‘s persisted barriers, a 2026-11-03 build)
  adds records the provincial database does not hold: our surveys,
  colleagues’ data, the literature, each with `source` (`link survey:`,
  `colleague:` or `literature:`) and `source_ref`. They count under this
  same rule, presence cell and exclusions: `.lnk_observation_source()`
  places each counting row on the Freshwater Atlas from its line and
  measure (the segment whose `[downstream, upstream)` holds it, the
  lower one in a millimetre overlap, its top carried to the next
  segment’s start across FWA’s millimetre gap; its `linear_feature_id`,
  codes and point with Z), stages them `LIKE` the provincial table in
  `<schema>.observations_link`, and gives
  `.lnk_pipeline_prep_observations()` one relation,
  `(SELECT * FROM bcfishobs.observations UNION ALL SELECT * FROM <schema>.observations_link)`,
  so the cuts, code 2, the lifts and their evidence read link rows by
  their `lnk_` keys. With no counting row the relation is the plain
  table name and the SQL is what it was. A row whose
  `observation_key_province` names a record the provincial table holds
  stops counting (a record counts once); one naming a key the table
  lacks, a row on no segment or in another group are refused. The checks
  needing no database (`.lnk_observations_link()`) run from this rule,
  so they stop the vocabulary before a run opens;
  `data-raw/observations_link_check.R` runs the database ones before a
  provincial run and lists rows the provincial records may now hold. The
  presence check and its measures read the same relation;
  [`lnk_habitat_validate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_validate.md)
  and the one-off producers under `data-raw/` still read the provincial
  table. No modelling run reads the knowledge repository’s records: a
  record judged there enters by a reviewed row here. A row moves no
  token (records are data, §6b). The Duncan row, built against main
  (DUNC under `default`), cuts one segment at its measure and changes
  WCT access (`access_wct`) on the two segments below it (0.780 km) and
  nothing else: no lift, barrier, other species’ access, and on every
  matched segment habitat flag or mapping code
  (`data-raw/logs/observations_link_572/`); it counts for WCT and not
  CT, so DUNC’s CT presence cell rests on the copy and the literature.
  Evidence: `data-raw/logs/observations_link_542/`,
  `data-raw/logs/observations_link_572/`.

The cut spec carries a digest of the rule resolved as if every species
were present, and the acc spec the rule resolved per group (§6b), so a
tracker row, a species group, a region or a date floor that moves which
records count is a new token. Records filed under codes the tracker does
not list, or with stray spaces (`DVxBT` 6, `" RB"` 1 on 2026-11-16),
count as nothing. The validator
([`lnk_habitat_validate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_validate.md))
takes the tracker’s resolution from its driver, so it counts alias codes
too; it applies no date floor, since it scores habitat, not access.

### Pausing a species (link#432)

A bundle can stop modelling a species without losing its rules,
thresholds or the reason. `configs/<name>/species_modelled.csv`
(declared under `files:`) has one row per species in `rules.yaml`,
`modelled` `t` or `f`, and a paused row carries its `reason`, `date` and
`issue`.
[`lnk_config()`](https://newgraphenvironment.github.io/link/reference/lnk_config.md)
leaves the `f` species out of `cfg$species` and lists them in
`cfg$species_paused`; a bundle without the file models every rules
species. It refuses a code with no rules entry, a rules species with no
row, a value other than `t`/`f`, a duplicate, a paused row without its
reason or date, and pausing every species. `extends:` inherits the file,
so `default_tuned` pauses what `default` pauses. `default` pauses
nothing since \#516 (`acc-v10`). It paused KO from `acc-v5`, while its
presence column was four test values, until the knowledge repository’s
kokanee rule sourced it (§7, “The record rule”), and RB with it until
\#501 (`acc-v7`), which settled how its records are told from
steelhead’s.

What a paused species does, and does not do:

- **It adds no gradient breaks (#433, “off means off”).**
  `.lnk_pipeline_prep_minimal()` builds a barrier set per species in
  `cfg$species`, so a paused species’ access gradient no longer cuts
  streams. Where it was the only species at its class (RB at 25 %
  without BT, KO at 15 % without CH, CM, CO, PK, SK or GR; 73 groups
  with the presence groups expanded) the segmentation changes.
- **Other break sources stay.** Observation tops follow presence (CT and
  DV tops already cut, though no rules model them), and the paused
  species’ rows in `user_habitat_classification.csv` still place habitat
  endpoints.
- **It is not classified, and gets no access or mapping code.** Its
  barrier rows and observation lifts are still built
  ([`lnk_barriers_unify()`](https://newgraphenvironment.github.io/link/reference/lnk_barriers_unify.md)
  and
  [`lnk_barrier_overrides()`](https://newgraphenvironment.github.io/link/reference/lnk_barrier_overrides.md)
  read every `parameters_fresh` row), so other groups that read them are
  unaffected.
- **The persist schema keeps its shape.**
  [`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md)
  adds `cfg$species_paused` itself: the `streams_habitat_<sp>` tables,
  the `access_<sp>` / `mapping_code_<sp>` columns and
  `streams_habitat_long_vw` stay, on every host. That is what lets a
  consolidate clear them: its per-group replace runs only over tables
  both sides hold.
- **A full build clears what it no longer classifies.** Right after its
  first persist,
  [`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md)
  deletes the group’s rows from every `streams_habitat_<sp>` table and
  every near-river pair it did not write this time (a paused species, or
  one no longer marked present), because their `id_segment` keys belong
  to the old segmentation. `study_area_verify.sql` fails a run that
  leaves such rows for one of its groups. The group’s
  `streams_mapping_code` rows go too (#630): a build with
  `mapping_code = FALSE` leaves none, until a recompute or a build with
  codes writes them.
- **A group where only paused species are present is still modelled**,
  for its segments, barriers, access annotations (dams, PSCIS) and one
  mapping-code row per segment, with no habitat: other groups’ recompute
  reads its barrier rows (LEUT and LNRS are each read by 19 groups).
  `lnk_pipeline_species(paused = TRUE)` answers whether a group is
  modelled;
  [`lnk_wsg_resolve()`](https://newgraphenvironment.github.io/link/reference/lnk_wsg_resolve.md),
  `wsg_run_one.R` and `wsg_recompute_one.R` use it. Under `default`
  there are none since RB is modelled again (#501); while RB was paused
  they were BRID, GRNL, LEUT, LNRS, MURT, PITR and UISR. CHUK’s only
  cell is DV, so the filter has always dropped it. Compare skips such
  groups with a NOTE.
- **A modelled species can still break streams in a group whose cell
  does not mark it.** `.lnk_pipeline_prep_minimal()` promotes presence
  through `presence_groups.csv`, so with RB modelled, a group with CT or
  DV marked and no RB cell breaks its streams at RB’s barriers
  (`ct_dv_rb`), while the record rule reads the cell as written: no RB
  record there cuts, sets code 2 or lifts, and RB is not classified. 17
  groups at \#501: BEAV, BLUR, CHUK, COAL, DEAL, DEAR, FROG, JENR, KTSU,
  KUSR, LKEC, LPRO, LRAN, MBNK, NBNK, SWIR, TOAD.
- The validator (`--species`) refuses a paused species only where no
  scored group’s newest build classified it (`log.species`), so a schema
  built before the pause can still be scored; the variants harness
  refuses a variant of one among the variants a run builds.

### Copies and overlays: the bcfishpass files a bundle carries (link#429)

A bundle file whose provenance `source` is
`https://github.com/smnorris/bcfishpass` is a **copy**: bcfishpass’s
file byte for byte, as of the commit in `upstream_sha`. Link never edits
a copy. Where link departs from it, the change is an **overlay**: a
link-owned CSV declared on the copy’s `files:` entry.

``` yaml
wsg_species_presence:
  path: overrides/wsg_species_presence.csv            # the copy
  overlay: overrides/wsg_species_presence_overlay.csv # link's cells on it
```

    watershed_group_code,column,value,reason,issue
    NATR,ko,t,"kept present in the #516 review (2026-12-12; the knowledge repository's kokanee rule, research/kokanee_sockeye.md): 5 above a barrier that blocks O. nerka with a lake above it.",#516

- **One row per cell, each with a reason.** The first column is named
  for the copy’s key and holds its values. `.lnk_overlay_apply()`
  refuses a key the copy lacks, a repeated (key, column), a row with no
  reason, or a row that targets the key column. A `column` the copy
  lacks is added, empty elsewhere, before the first column that sorts
  after it, so the bcfishpass presence table’s `ko` sits where it always
  has: column order reaches readers (species order, and the observation
  `VALUES` list in `.lnk_pipeline_prep_obs_province()`).
- **The loader applies it**
  ([`lnk_load_overrides()`](https://newgraphenvironment.github.io/link/reference/lnk_load_overrides.md),
  local reads only; an overlay on a `canonical_schema` entry is
  refused). The copy is read as text, the overlay set, then each column
  typed as [`read.csv()`](https://rdrr.io/r/utils/read.table.html) types
  it, so every reader sees one table. The overlay enters `config_hash`
  and the export with the copy.
- **A copy that reads badly is fixed in the reader, not the file.** The
  local read muffles only R’s “incomplete final line” warning, which a
  short copy with no final newline raises (`cabd_blkey_xref.csv`; \#347
  had added a newline to it).
- **An overlay on a file the model reads by path is refused** when the
  bundle loads (#725), a parent’s included:
  `parameters_habitat_thresholds`, `parameters_habitat_method`,
  `species_modelled` and `parameters_mapping_code_rules`
  (`.lnk_files_by_path`, `R/lnk_config.R`). An overlay changes only the
  table in memory, so the model would never see it, and for the
  thresholds the run log would show a value the model never read. A new
  by-path read adds its key there. Where a bundle’s thresholds are
  changed, and which are frozen, is “Where habitat thresholds live”
  below.
- **A table whose key column repeats takes no overlay:** the loader
  refuses one on `user_barriers_definite.csv` and
  `user_barriers_definite_control.csv`, which have no unique column.
- **A dam correction whose `cabd_id` is not in `cabd.dams` does nothing,
  and nothing says so.** On the load of 2026-12-29 only 2 of the 14 rows
  of `cabd_passability_status_updates.csv` match a dam. The Keogh River
  row (passable) is one that does not: CABD files Keogh Dam under
  another id, and it is still a barrier in NIMP. Look the id up in
  `cabd.dams` before taking a row as applied.
- **Inheritance:** an overlay path resolves against the bundle that
  declares it, like `path:`. A child that re-declares the `files:` entry
  replaces it whole, so it drops the parent’s overlay unless it repeats
  it.
- **Overlay rows are the upstream candidates.** When bcfishpass adopts
  one, the sync reports the row as redundant; delete it. A row that
  stays is a departure with its reason already written.

**Which files are copies.** In `bcfishpass` and `default`: every CSV
under `overrides/` except link’s own (the presence overlays, and
`default`’s `observation_exclusions_link.csv`, `observations_link.csv`
(#542) and `crossing_assessments_link.csv` (#557), each provenanced
`source: link (hand-authored; ...)`, which the sync never selects).
`test-lnk_csv_sync.R` checks that every CSV there has a provenance
entry, that every `files:` entry with `source: bcfp` is a sync target,
and that the fourteen known copies, the presence table among them, are
targets in both bundles. `default`’s presence table became the copy at
link#431: its 122 departures (the \#402 review’s decisions, LARL GR) and
the `ko` column are overlay rows, made by
`data-raw/logs/presence_overlay_431/build_overlay.R`, and the loaded
table’s species cells did not move (`default` stayed `acc-v6`). Only
`notes` moved to the copy’s: link’s notes there had pointed at the
tracker, and each overlay row carries its own reason. A decision that
leaves a cell as the copy has it (74 `keep` rows, QUES ST’s `add`) has
no overlay row, so if upstream later flips such a cell the sync reports
only the `acc` review: read the tracker for link’s decision before
taking it. The parameters files are not synced; which thresholds are
frozen and which are edited is in “Where habitat thresholds live”.
`default_extrabreaks` and `default_rearbreaks` hold older copies of
their own and are not synced.

**The weekly sync** (`data-raw/sync_bcfishpass_csvs.R`,
`.github/workflows/sync-bcfishpass-csvs.yml`, Wednesdays) compares each
bundle’s copies with `s3://fresh-bc/bcfishpass/csvs/` and writes a
drifted copy only into the bundle that declares it. A fetch that fails
stops the run. Before writing, it writes the changes into a temporary
copy of the bundle, loaded by path, and compares the four output token
specs:

| Kind | When | Workflow |
|----|----|----|
| `byte` | bytes moved, shape and every token spec held, no copy lost more than 5 rows, and link’s test suite passes on the new files | PR, merged by the workflow |
| `review` | a token spec moved (a presence cell), the bundle no longer loads (an overlay row whose key upstream dropped), a copy has no rows or more than 5 fewer than main’s, or is not UTF-8 text, the test suite failed or did not finish, or the bucket changed between the workflow’s two jobs | `token-review` PR, not merged, red run; the body names the axis and the new spec for `vocabulary.csv`, the file and its row counts, or the tests |
| `shape` | a header moved, or a canonical schema refused the file | `schema-drift` PR, not merged, red run |

The worst kind wins. A `review` PR for a moved token needs the new
vocabulary row and the old one retired, both naming
[`next`](https://rdrr.io/r/base/Control.html), before it merges (§6b,
“Output vocabulary”). The dry run (`--dry-run`) does all of this but the
writes; the test suite is the workflow’s.

The workflow has two jobs. `compare` installs link, runs the sync, then
the suite (`data-raw/source_tests_run.R`), with a read-only token.
`commit` holds the write token and installs nothing:
`data-raw/sync_bcfishpass_csvs_verify.py` reads the handed files,
fetches the copies again, and refuses (red, no PR) a set that
contradicts itself, such as a copy its checksum line does not describe.
It commits only the copies, the two `config.yaml` files and
`data-raw/logs/bcfp_baselines.csv`. A run dispatched from another branch
opens its PR into that branch and does not merge it.

### Who owns which `parameters_fresh` column

**Do not re-derive this.** `parameters_fresh.csv` is co-owned, and the
split is settled:

- **fresh owns the 14 network-engine columns** — `species_code`,
  `access_gradient_max`, the two `*_gradient_min`, and the nine
  `cluster_*`. fresh ships them in its own
  `inst/extdata/parameters_fresh.csv`; link’s bundles are seeded from
  it.
- **link owns the 5 `observation_*` columns** — fish-passage
  interpretation (counts, thresholds, date windows, species pooling,
  control veto).

The boundary was decided in
[fresh#129](https://github.com/NewGraphEnvironment/fresh/issues/129)
(shipped fresh 0.12.7), which *removed* `observation_*` from fresh after
fresh#69 had added them: “fish passage interpretation belongs in link,
not the network engine.” Values may diverge freely per bundle — link
tunes them — but the **column set** is contractual.

Enforced in two places, both of which read
`dictionary_parameters_fresh.csv`’s `owner` column rather than
hardcoding the rule: `data-raw/audit_configs.R` §3b (pre-trifecta gate)
and `tests/testthat/test-dictionaries.R` (runs in CI, since `data-raw/`
is `.Rbuildignore`d). Direction of travel is opposite for the two shared
artifacts: `rules.yaml` flows **link → fresh** (link owns the generator,
[`lnk_rules_build()`](https://newgraphenvironment.github.io/link/reference/lnk_rules_build.md));
the `parameters_fresh` column schema flows **fresh → link**.

Two gaps worth knowing: **dam blocking is not rules-driven** at all
(universal), and `rear_gradient_min` is carried in the schema but **read
by no code in either package** — it is fresh-owned, so removing it is a
fresh-side call. If dam blocking should ever become species-specific,
it’s a new per-source-per-species column + `lnk_barriers_unify` change —
not a tweak.

### Where habitat thresholds live (#282)

A bundle carries its own `parameters_habitat_thresholds.csv`, declared
under `files:` with provenance, or inherits its parent’s. An edit moves
every bundle that reads the file; to change one inheriting bundle, give
it a table of its own first, which any bundle that extends it then reads
too (`default_minimal_mad` extends `default_minimal`).

| The file in | is read by | how it changes |
|----|----|----|
| `bcfishpass` | `bcfishpass` | frozen |
| `default` | `default`, `default_mad`, `default_minimal`, `default_minimal_mad`, `default_parent`, `default_xing` | edited in place |
| `default_tuned` | `default_tuned`, `default_tuned_parent`, `default_tuned_xing` | written by `data-raw/thresholds_knowledge_fill.R` on top of `default`’s, so it is written again after an edit there |
| `default_tuned_review` | `default_tuned_review` | written by the same script |
| `default_extrabreaks`, `default_rearbreaks` | each its own | older copies, left as they are |

Before \#282 every bundle ran fresh’s installed copy, so a threshold
change moved the parity reference too.

- **bcfishpass’s copy is frozen.** It is fresh’s file byte-for-byte
  (bcfishpass `parameters/example_newgraph` + fresh’s edge-type
  columns). csv-sync ignores it (`source` is fresh, not bcfishpass).
  Never tune here: `default_tuned`’s values come from knowledge’s
  published table through `data-raw/thresholds_knowledge_fill.R` since
  \#480, and its tests pin them. That script also opens the maxima the
  owner chose to open (`open_cells`: CH, CO and ST `rear_mad_max`,
  \#690), which no fish record set and the published table does not
  carry. WCT’s is open in `default`’s own file (#717), so the script
  takes it from there, and `--underpowered` leaves a maximum the base
  has open as it is. `default_tuned_review`’s copy is the script’s
  `--underpowered=WCT_rear` output (#700).
- **A bundle that declares none, and whose parents declare none, falls
  back to fresh’s copy**, with a message, and its `config_hash` then
  covers that file as `fresh:parameters_habitat_thresholds.csv`.
- **Not every column is live on link’s path.** Rules inherit gradient
  and channel width; `*_mad_*` replace channel width only for watershed
  groups the bundle’s method table puts on `mad` (next section);
  `spawn/rear_edge_types` are read only on fresh’s no-rules fallback.
  `rear_lake_ha_min` is **baked into `rules.yaml`** by
  `lnk_rules_build(thresholds =)`, so changing it needs a rules rebuild.
  The dictionary’s `consumed_by` column has the <file:line> for each.
- **Runs record the values** in
  `<persist>.log_parameters_habitat_thresholds` (keyed on
  `config_hash`), beside `log_parameters_fresh`.
- **`default_minimal` is a thin bundle too** (#415): `default` cut only
  at access-gradient positions, falls and user-definite barriers, into
  `fresh_default_minimal`. Its `break_order` replaces the parent’s list,
  because `pipeline:` merges one key at a time; `break_order: ~` is
  refused at manifest load.
- **`default_minimal_mad` is the first shipped bundle three deep**
  (#598: `extends: default_minimal`, which extends `default`): its own
  method table, the two discharge keys and its schema; `cfg$chain` lists
  all three directories, and its provenance entry points
  [`lnk_config_verify()`](https://newgraphenvironment.github.io/link/reference/lnk_config_verify.md)
  at its own copy of the method table.
- **`default_tuned` is a thin bundle** (`extends: default`). Inherited
  provenance entries carry `.dir`, `cfg$chain` lists the extends
  directories, and `.lnk_config_hash()` hashes every `config.yaml` on
  the chain and names inherited files `extends:<bundle>/<rel>`, sorted
  in byte order (not `LC_COLLATE`), so the hash is the same on every
  host. A relative `extends:` path resolves against the child bundle,
  not the working directory. Before \#282 no shipped bundle extended
  anything, and all three of those were broken.

### Channel width or discharge, per watershed group (#286)

Each bundle also declares, or inherits, `parameters_habitat_method.csv`
(`watershed_group_code`, `model` = `cw` \| `mad`), and
[`lnk_pipeline_classify()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_classify.md)
passes it to `fresh::frs_habitat_classify(params_method =)`. That needs
fresh \>= 0.35.0; the preflight asserts the argument
(`required_formals`), not the version, so **a cloud host image still on
an older fresh hard-fails at preflight — re-prep hosts before the next
dispatch.**

- **`default`, `bcfishpass` and the two `default_*breaks` bundles are
  all `cw`**: a frozen copy of bcfishpass `parameters/example_newgraph`
  (188 groups). `default_mad`, `default_minimal_mad` and `default_tuned`
  are `mad` in all 246 groups. Outputs did not change when the table
  moved into the bundles (ADMS and BULK `streams_habitat` digests
  identical against main on fresh 0.33.0 and 0.36.2,
  `data-raw/logs/params_method_286/`).
- **Frozen, not csv-synced.** Its provenance `source` is deliberately
  not the bcfishpass URL: `sync_bcfishpass_csvs.R` syncs any entry with
  that exact source and auto-merges it unless an output token moves, and
  the method table is in no token spec, so an upstream `cw` → `mad` flip
  would change `default` unreviewed (and miss the two `default_*breaks`
  bundles). `derived_from` carries the upstream path. Moving a group is
  a reviewed row edit, which moves `config_hash`.
- **Fallback and override** mirror the thresholds: no declaration means
  fresh’s copy, hashed as `fresh:parameters_habitat_method.csv`;
  `method_csv =` on the call wins over both. A group the table does not
  list is `cw`.
- **`mad_m3s` is joined onto the working streams**
  (`working_<wsg>.streams`, from
  `whse_basemapping.fwa_stream_networks_discharge` on
  `linear_feature_id`) for every group, survives breaking, and is
  **never persisted** (`cols_streams` does not carry it). A DB without
  the discharge table now fails prepare for every group. `log_input`
  fingerprints it. Every reader goes through one builder,
  `.lnk_discharge_sql()` (`R/lnk_discharge.R`): prepare, the validator
  and the variants harness. The \#302 calibration scripts read the raw
  table on purpose, because the ranges were set with NULLs excluded.
  prepare adds `mad_m3s` (`double precision`) and `mad_m3s_source`
  itself and resets both to NULL for the run’s groups before the join
  writes them, so a re-run on another fill state or source leaves no old
  value on a line the new one does not value. `frs_col_join()` updates
  matched rows only; until fresh 0.57.0 it also typed a subquery’s
  columns `text` (#305, \#511).
- **What `mad` changes** (fresh’s rules, after bcfishpass): stream rules
  that inherit thresholds test `mad_m3s` against `*_mad_min/max` instead
  of channel width, so species with no MAD thresholds (BT, GR, KO and RB
  in `bcfishpass`) lose all stream habitat; the rule-level
  `channel_width` river-polygon bypass is ignored; SK/KO lake rearing is
  polygon membership. **Lake, wetland and `thresholds: false` rules
  inherit nothing under either model**, so BT keeps its wetland and
  1050/1150-edge rearing in a `mad` group (ADMS, measured on `default`
  before \#307 gave BT a range: 63.5 km, all inside waterbodies). The
  separate `lake_rearing` / `wetland_rearing` bucket columns (fresh’s
  `build_wb_pred()`) are polygon membership plus the rule’s area floor
  under either model, from fresh 0.37.0 (fresh#240). Before that they
  were gated by the species’ rear size range, which sized the line
  through the polygon.
- **A wetland floor bounds `rearing` as well as the bucket (fresh ≥
  0.38.0, fresh#237; link#311).** fresh compiles a W rule’s
  `wetland_ha_min` into the main rear predicate, and
  [`lnk_rules_build()`](https://newgraphenvironment.github.io/link/reference/lnk_rules_build.md)
  puts a declared `rear_wetland_ha_min` on both wetland rear rules: the
  polygon mainline rule (1000/1100) and the 1050/1150 wetland-flow
  carve-out, which then becomes `waterbody_type: W`.
  - **Order is load-bearing.** fresh takes the **first** W rule in
    `rear:` as the `wetland_rearing` bucket rule and as the
    `requires_connected` anchor (`.frs_find_waterbody_rule()`), so the
    floored carve-out is emitted after the polygon rule.
  - A species with no floor keeps the unfloored carve-out in its old
    place, so the `bcfishpass` rules are byte-identical.
  - Nearly every 1050/1150 line sits in a `fwa_wetlands_poly` polygon.
    The W type drops the exceptions: 40 edge-1050 lines (about 6.6 km)
    province-wide with no `waterbody_key`, none of them in NATR, PARS,
    ADMS or BULK.
  - The floor bounds the two wetland rear rules, not every line in a
    small wetland. The stream rule (`[1000, 1100, 2000, 2300]`, no
    waterbody test) still admits mainlines in sub-floor wetlands (0–0.62
    km per floored species on those four).
  - fresh admits a `waterbody_key` when **any** of its polygons meets
    the floor.
- **Lake and wetland rearing connected to spawning; lake centrelines in
  `rearing` (link#310).**
  - `rear_lake_connected_distance_max` /
    `rear_wetland_connected_distance_max` (m) put
    `requires_connected: spawning` + `connected_distance_max` on the
    species’ **first** rear L / W rule. That is the only rule fresh
    reads for the bucket, and it refuses the keys on any other rule
    (`.frs_validate_rear_connected()`).
    - A polygon keeps `lake_rearing` / `wetland_rearing` when
      same-species spawning lies on it, or within the distance
      downstream, or upstream traced down mainstem lines.
    - `default` uses 10 km for every lake/wetland rearer except SK and
      KO.
  - **The distance filters only the bucket.** Lake centrelines reach
    `rearing` through the L rule, which now admits lake and reservoir
    lines (`1000/1100/1200/1250/1300/1350/1400/1450/1475`; lakes hold
    construction lines, not mainlines). They then go through the rearing
    cluster pass like any stream. So a lake’s hectares and its km follow
    different tests. RB has `cluster_rearing = FALSE`, so its lake km
    follow none.
  - **The spawning anchor is fresh’s first rear L or W rule**
    ([`fresh::frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.html)).
    In the additive branch W comes before L.
    [`lnk_rules_build()`](https://newgraphenvironment.github.io/link/reference/lnk_rules_build.md)
    refuses connected rearing, and an `area_only` anchor, on a species
    with `spawn_requires_connected = rearing`.
  - **Reservoirs:** fresh’s rule compiler reads `fwa_lakes_poly` +
    `fwa_manmade_waterbodies_poly`, and since fresh 0.57.0 so does its
    `lake_rearing` bucket, with the rule’s `lake_ha_min` on each
    (link#511). Until 0.57.0 reservoir lines reared but were never
    `lake_rearing`.
  - **Rollups split `rearing` km by the polygon each line sits in, not
    by edge type.** `rearing_stream` / `rearing_lake` /
    `rearing_wetland` partition `rearing`.
    - The polygon is matched by `waterbody_key` against those polygon
      tables, not `fwa_waterbodies`, which has no row for ~23,000 km of
      lake/wetland/reservoir lines.
  - **[`lnk_habitat_validate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_validate.md)
    reads a bucket cleared by the connection test as `post_predicate`.**
    Its lake / wetland predicates come before the connection test, so a
    polygon that is too far from spawning passes the predicate and then
    is not habitat.
    - `lake_rearing` / `wetland_rearing` are hectares of the same water;
      never add a km to a ha.
- **Lake connection lines: in `rearing`, out of the km (link#317,
  \#319).**
  - FWA connectors (1450, “Construction line, connection”) join each
    tributary mouth to the lake’s main-flow line (1200), so a lake’s
    line km grow with its tributary count. Adams Lake holds 148.8 km of
    1450 against 62.8 km of 1200.
  - **Construction flow lines are not connectors.** 1400 (“other flow /
    inferred connection”) is a construction flow line like 1200 / 1300
    and stays in the km.
  - **The flag keeps them.** The L rule still admits 1450, so
    `cluster_rearing` still joins inlet rearing to the lake. Nothing
    re-classifies.
  - **The compare rollups leave them out.**
    [`lnk_compare_rollup()`](https://newgraphenvironment.github.io/link/reference/lnk_compare_rollup.md)
    /
    [`lnk_compare_run()`](https://newgraphenvironment.github.io/link/reference/lnk_compare_run.md)
    report them as `rearing_lake_connection` (km), out of `rearing` and
    `rearing_lake` km, on the link side and the bcfishpass side alike.
    bcfishpass counts them too, in BT and SK rearing, so SK parity stays
    0.0 %. One predicate: `.lnk_sql_lake_connection()`
    (`R/lnk_rollup_wsg.R`), which is lake-polygon lines on 1450,
    NULL-safe.
  - **`rearing_km` means one thing in link’s WSG rollups (#319).**
    [`lnk_rollup_wsg()`](https://newgraphenvironment.github.io/link/reference/lnk_rollup_wsg.md)’s
    default `rearing_km` leaves them out and its default
    `rearing_lake_connection_km` carries them (0 where there are none),
    so the two sum to the flag total (to rounding; `rearing_km` is NA in
    a group whose only rearing is connection lines). That reaches the
    validator’s cost, and `data-raw/parity_crosssection.R` /
    `wsg_vignette_data.R` apply the same predicate to
    `fresh.streams_vw_bcfp`, which carries `edge_type` and
    `waterbody_key`.
  - **Capture still reads the flag.** About half of in-lake fish records
    (bcfishobs A / B) sit on a 1450 line, because a lake fish is matched
    to the nearest line, so they are evidence for the lake.
    [`lnk_habitat_validate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_validate.md)’s
    roxygen carries the table.
  - **`accessible_km` splits by access code too (#403).** The default
    `accessible_observed_km` (`access = 2`) and
    `accessible_unobserved_km` (`access = 1`) sum over the rows
    `accessible_km` sums, so the pair sums to it (to 0.01 km a column)
    and all three are NA together where access is not built. The
    validator’s `summary` carries all three. What code 2 means, and
    where it ends relative to a species’ top record, is §2c.
  - **[`lnk_aggregate()`](https://newgraphenvironment.github.io/link/reference/lnk_aggregate.md)
    splits them too (#478):** per crossing and species it writes
    `rearing_km` (connectors out), the stream / lake / wetland split and
    `rearing_lake_connection_km`, with the same predicates. The older
    one-off scripts with their own SQL
    (`data-raw/exp_gradient_extra_breaks.R`) still sum the flag.
  - SK / KO lake rearing is mostly 1450, so their compare `rearing` km
    drop sharply: SK 55–95 % on seven measured WSGs (ADMS 159.1 of 229.9
    km), KO 62 % on NATR. For SK the drop is the same on the bcfishpass
    side; KO has no bcfishpass reference.
- **`default` and `default_tuned` carry MAD ranges for BT, GR, KO and
  RB; `bcfishpass` does not.** `default`‘s are its own channel-width
  minima converted to discharge (#307: spawning 2 m → 0.041, rearing 1.5
  m → 0.021 m³/s, the median `mad_m3s` at that modelled width,
  `data-raw/query_width_mad_equivalent.R`), but GR spawning’s 0.20,
  converted from the 4 m width GR held before \#583 and kept as a
  placeholder at its 3 m; `default_tuned` carries the same since \#480,
  but for BT rearing, whose 0.35 comes from knowledge’s published
  thresholds table (link’s own \#302 calibration retired). Under fresh
  \< 0.37.0 a rear range also gated the `lake_rearing` /
  `wetland_rearing` buckets, so they shrank under `mad`. That was an
  artifact of sizing a polygon by the line through it, and fresh#240
  removed it (link pins fresh v0.39.0 from \#311). Since \#310
  `default`’s buckets keep only polygons connected to same-species
  spawning, except SK’s and KO’s (their spawning is anchored on their
  lake rearing). In `default` they are inert until a group is moved to
  `mad`; `default_tuned`, `default_mad` and `default_minimal_mad` put
  every group on `mad` (#480, \#598). At `default`’s values the two
  models agreed within about 5 % for these species on \#307’s build
  (NATR, ADMS, fwapg’s discharge without the fill), but not on wet’s
  with the fill: in PARS `mad` reads BT and RB rearing 12–14 % above
  `cw` (BT’s measured at a 10.49 % rearing gradient, before \#697 set
  13.49 %), and over PARS and TESR’s Yukon groups GR spawning 11.5 %
  below it since \#583 (`data-raw/logs/grayling_default_580/km.csv`);
  nor for the salmon, whose MAD minima were never converted
  (`data-raw/logs/default_mad_389/`). Read
  `research/habitat_discharge.md` before moving one. link also skips the
  stream-order rearing bypass (`frs_order_child`) for a `mad` group —
  bcfp applies it in its cw branch only. On a `cw` group, a bypass rule
  carrying `width_known_below_min: true` (written by
  [`lnk_rules_build()`](https://newgraphenvironment.github.io/link/reference/lnk_rules_build.md);
  the `bcfishpass` bundle sets `rear_stream_order_bypass = yes` for BT,
  CH, CO, ST and WCT since \#326) also passes `channel_width_max` and
  `gradient_max`, taken from that rule’s range or else the species’
  rearing thresholds (`.lnk_order_child_bounds()`, an error if either is
  missing). So only a known width at most the minimum within the rearing
  gradient qualifies, and a NULL width never does. bcfishpass tests
  below the minimum; a line at exactly the minimum already rears through
  the ordinary width test, so nothing moves (none in the 11
  cross-section groups;
  `data-raw/logs/segmentation_326/order1_width_at_min.log`). Two
  differences remain, listed in
  [`?fresh::frs_order_child`](https://newgraphenvironment.github.io/fresh/reference/frs_order_child.html):
  fresh keeps its direct-child test (`stream_order = stream_order_max`,
  fresh#158; PARS BT 8.1 km), and applies no CH / CO / ST / WCT
  waterbody or edge filter (at most 2.7 km per species per group,
  `data-raw/logs/segmentation_326/`). fresh does not implement bcfp’s
  `stream_order >= 8` spawning bypass.
- **Discharge coverage is uneven.** A segment with NULL `mad_m3s` fails
  every mad test, so a `mad` group without coverage loses all of its
  stream habitat with no error. BULK has none in the local fwapg; 123
  groups have any. Check `count(mad_m3s)` before moving a group.
- **River-polygon main stems are filled under `discharge_fill`** (#305;
  `default_tuned`, `default_mad` and `default_minimal_mad`, absent means
  off). Inside covered groups, 22 % of edge 1250 km has no value: rows
  missing from the table or rows with a NULL value, almost all order 4+.
  \#300 measured that gap as `mad`’s most-used loss. An edge 1250 line
  with no value takes, in order:
  1.  the nearest valued line upstream on its `blue_line_key` (a lower
      bound);
  2.  else the nearest valued line downstream on it;
  3.  else the largest value on any line upstream of it, which reaches a
      river with no value anywhere (the Beatton).

  Never the receiving river downstream. `mad_m3s_source` names the tier.
  - **Where it runs.** Only in groups the table covers (an uncovered
    group stays all NULL, so `count(mad_m3s)` still detects one). Only
    where something reads discharge: a `mad` group in `cfg`’s method
    table, or a rule-level `mad:` (`.lnk_discharge_fill_applied()`). A
    bundle whose groups are all on `cw` and whose rules read no flow
    fills nothing.
  - **What stays NULL.** Other edge types are never filled. What is left
    is mostly 1,862 km of NULL-valued rows in 12 northern groups whose
    tributaries are NULL too.
  - **Recorded state.** The applied state is logged per WSG
    (`<schema>.log.discharge_fill`). The validator refuses a WSG logged
    with another state than its `cfg` applies, and the variants harness
    carries the state in `built.csv`.

  `data-raw/logs/discharge_fill_305/`, research “`cw` against `mad`”.
- **Where discharge is read from is a bundle setting,
  `discharge_source`** (#331). `fwapg` (the default, and what every run
  before \#331 read) is
  `whse_basemapping.fwa_stream_networks_discharge`. `wet` is the annual
  pick of wet’s published `discharge.fwa_v1_segment_monthly`
  (`scenario = 'historical'`, `month = 0`, `pick`), which values about
  4.5 M lines against fwapg’s 2.0 M (rows 4.53 M and 2.72 M) (PCIC’s
  routed model where it has one, wet’s water balance elsewhere). Load it
  into a database once with `wet::wet_db_load(conn, wet::wet_catalog())`
  before a run reads it.
  - **One relation.** `.lnk_discharge_rel(source)` has fwapg’s shape
    (`linear_feature_id, watershed_group_code, mad_m3s`), and prepare,
    the fill, the validator, the export and the variants harness all
    read through it.
  - **Recorded state.** It is logged per WSG
    (`<schema>.log.discharge_source`; NULL on an older row, which read
    fwapg). The validator warns about a WSG whose logged source differs
    from its `cfg` where `cfg` reads discharge (a warning, because the
    MAD producer measures wet at observations on `cw` builds through the
    validator), and the export’s manifest names the source per WSG.
  - **How much of a group’s flow is missing (link#387, \#480).** At run
    open each group’s row records `discharge_lines` (distinct FWA lines
    of `.lnk_discharge_coverage_edges`, in a group that reads flow:
    method `mad`, a rule-level `mad:`, or a near-river pair measured by
    discharge) and `discharge_lines_no_flow` (of those, the lines with
    no value in the bundle’s source after the fill the run applies); a
    `cw` group that reads no flow logs 0 of 0, a row from before reads
    NULL. `lnk_preflight_discharge(conn, cfg, aoi =)` prints the same
    counts per group and never refuses. On BULK, 440 of 26,099 lines
    lack wet’s flow and every one lacks fwapg’s
    (`data-raw/logs/default_mad_389/`).
  - **`default_mad`** is `default` with every group on `mad`, on wet’s
    discharge with the fill (`fresh_default_mad`): its own
    `parameters_habitat_method.csv` and nothing else, so set beside
    `default` it measures the switch to `mad` alone, and beside
    `default_tuned` the filled thresholds together with
    `default_tuned`’s own dimensions (CH rearing’s near-river pair at
    `both`). A group missing from its method table falls back to `cw`.
  - **`default_minimal_mad`** (#598) is `default_minimal` with
    `default_mad`’s method table (a byte copy) and its two discharge
    keys (`fresh_default_minimal_mad`), so the knowledge repository’s
    flow thresholds, tuned on a `default_minimal` build (fwapg,
    unfilled, every group `cw`), can be retuned on wet’s filled
    discharge on the same network. Set beside `default_minimal` it
    measures the switch to `mad` on the minimal network; its segments
    and access equal `default_minimal`’s. A child of `default_minimal`
    setting only the two keys would fill nothing: the fill reaches a
    group only where classification reads discharge, and `default`’s
    table is all `cw`.
  - **`default_tuned_xing`** (#630) is `default_tuned` with its own
    `parameters_barrier_rules.csv` and nothing else
    (`fresh_default_tuned_xing`), so set beside `default_tuned` it
    measures the outlet-drop rule alone (§2a): the same segments, access
    and habitat, other barrier-below marks and second tokens. It needs
    wet’s table as `default_tuned` does. `barriers_seed.R` seeds it from
    a `default_xing` build, and refuses one of `default` or
    `default_tuned`, whose barrier rules differ.
  - **`default_xing`** (#711) is `default` with that same rules file and
    nothing else (`fresh_default_xing`), so set beside `default` it
    measures the rule on the untuned model. A test holds the two files
    equal: change both together.
  - **`default_tuned_parent`** (#540) is `default_tuned` with each
    segment reading its minimal parent’s gradient
    (`fresh_default_tuned_parent`), so set beside `default_tuned` it
    measures the parent gradient alone: the same segments and access
    (§6b, “Its token, and the build that reads it”).
  - **`default_tuned_review`** (#700) is `default_tuned_parent` with
    WCT’s rearing rule drawn (`fresh_default_tuned_review`), for the
    review map alone (§6b).
  - **Every host that runs a wet config needs wet’s table**, `cw` groups
    included, because prepare joins discharge for every group; prepare
    stops with the load command when it is missing.
    `lnk_preflight_discharge(conn, cfg)` checks a database.
    `data-raw/discharge_wet_load.R` loads the annual pick only
    (`months = 0, pick_only = TRUE`, about 4.5 M rows) and skips a host
    that already has it. `study_area_run.sh` gates the dispatcher on the
    config’s source and passes it to `cypher_prep.sh`
    (`CYPHER_PREP_DISCHARGE=wet`), which installs wet at its DESCRIPTION
    pin and loads it after the snapshot.
  - **Which load a build read.** wet’s loader writes its manifest URL,
    build time and commit into the table’s comment;
    `log_input.table_comment` copies it at run open, and a wet run adds
    wet’s table to its fingerprinted inputs. The export manifest’s
    `discharge.wet_load` sets the logged loads beside the exporting
    database’s and says whether they match (by build, ignoring wet’s
    `; subset` suffix). wet’s table is not a vintage-gate primitive: it
    is a published, versioned dataset, and a host running an fwapg
    config must not need it.
- **[`lnk_habitat_validate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_validate.md)
  scores each group on its own model** (#299), from the `cfg` it is
  handed, resolved by fresh’s `frs_habitat_models()` (one rule for
  classify and validator). A `mad` group’s predicates and size
  relaxation read `mad_m3s`, joined from the discharge table on
  `linear_feature_id` (filled when `cfg` fills, scoped to the scored
  lines); reason labels are shared with `cw` and the `model` / `mad_m3s`
  columns split them, plus `no_mad_threshold` for a species with no MAD
  range. To score a run made with a swapped method table, swap it on the
  same `cfg` object (`cfg$files$parameters_habitat_method$path`) before
  validating: `lnk_pipeline_classify(method_csv =)` is invisible to the
  validator.
- **Connectivity reads no size model.**
  [`fresh::frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.html)
  takes no `params_method`; its one width test
  (`.frs_connected_waterbody`, `spawn_connected_cw_min`) is 0 for SK/KO
  in every bundle, so it is inert.
- **The lake-adjacent spawning step (#644).** Where a species’ rules
  leave `lake_adjacent` TRUE (KO under `default`, which sets no key for
  it; SK under `bcfishpass`; `default`’s SK sets
  `lake_adjacent: false`), `.frs_connected_waterbody()` keeps spawning
  upstream of rearing only in clusters (segments chained through gaps of
  1 m or less) lying within 2 m of a lake or reservoir of 200 ha or
  more. It is one statement, and at fresh v0.60.1 PostgreSQL estimated
  its upstream set at one row and re-ran the inlined cluster aggregate
  and lake test once per row: 21 to 146 min in KOTL, SHUL and BABL,
  where its parts take seconds, and 13 groups lost at the 60 min bound
  on 2026-12-16. NewGraphEnvironment/fresh#382 (PR fresh#383, fresh
  v0.61.3) computes that CTE once (`AS MATERIALIZED`), with the same
  segments. The pre-run gate picks groups for a change to the step by
  `lake_vertices` (§8d). Evidence: `data-raw/logs/kokanee_connect_636/`.
- **Known spawning as a rearing trigger (#132).**
  [`lnk_pipeline_connect()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_connect.md)
  calls the exported
  [`fresh::frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.html)
  (fresh 0.59.0; it called the internal `.frs_run_connectivity` before,
  which is now a wrapper of it). A bundle that sets
  `pipeline: known_spawning_connect:` (`species:`, and optionally
  `upstream:`) also passes `<schema>.user_habitat_classification`: a
  segment it marks as known spawning counts as spawning when a rearing
  cluster is tested, for the `species:` listed (each needs
  `cluster_rearing`, or connect stops), in the upstream check only for
  those under `upstream:` (all of them when it is absent); it never sets
  `spawning`. Segments match the table’s ranges by `habitat_range_mode`.
  The `bcfishpass` bundle sets it as bcfishpass’s rearing models read
  `streams_habitat_known` (species BT, CH, CO, ST, WCT; upstream BT;
  `contain_round`). `default` sets no trigger: it applies the overlay,
  which has already written known spawning into `spawning` before
  connect (#584). It matches ranges by `contain_round` (owner, \#603,
  \#608; `data-raw/logs/known_habitat_603/`).

------------------------------------------------------------------------

### Through-wetland lines and the near-river pair (#364)

Two rule decisions moved into the data, and one number set moved into
the thresholds.

- **`rear_wetland_flow` (dimensions.csv) says how FWA 1050 / 1150 lines
  rear.**
  - `stream` emits a rule that inherits the species’ rear gradient, size
    and near-river pair exactly as the stream rule does: no
    `thresholds: false`, no W type, no wetland floor. `default` uses it
    for every `rear_wetland = yes` species.
  - `gradient` emits `thresholds: false` plus
    `gradient: [0, rear_gradient_max]` from the bundle’s thresholds row,
    which is bcfishpass’s coho rule. The `bcfishpass` bundle uses it for
    CO.
  - `free`, or blank, emits `thresholds: false` with no test, as before
    \#364.
  - The rule is emitted as `edge_types_explicit: [1050, 1150]` in both
    edge modes, because fresh’s `wetland` category is 1700 shorelines.
  - The wetland floor (`rear_wetland_ha_min`) stays on the W polygon
    rule only.
- **The near-river pair is a threshold** (fresh ≥ 0.42.0, fresh#263).
  Ten columns,
  `<stage>_river_{measure, discharge_min, channel_width_min, stream_order_min, distance_max}`,
  in `parameters_habitat_thresholds.csv`.
  - fresh inherits the stage’s pair on every rule that inherits
    thresholds and has a size test, and walks the network for it into
    `<working>.streams_habitat_near_river`.
  - `measure` is `model` when blank: channel width under `cw`, discharge
    under `mad`. Under `model` both `_channel_width_min` and
    `_discharge_min` must be set.
  - A rule opts out with `near_river: false`.
    [`lnk_rules_build()`](https://newgraphenvironment.github.io/link/reference/lnk_rules_build.md)
    writes no numbers, only those opt-outs.
- **`rear_near_river` (dimensions.csv) is the pair’s scope**: `both`
  (the stream or all-edges rule and the 1050/1150 rule), `stream`, or
  `wetland_flow`. `default` gives CH `wetland_flow`, with the pair model
  / 15 m / 3 m³/s within 1,000 m: the operator’s call on 2026-10-21,
  after `both` added 275.6 km of CH rearing on five held-out groups
  where CH are found at 5 % of the core rate
  (`data-raw/logs/wetland_door_364/`). Every other species’ pair is NA.
  - The builder stamps `near_river: false` on the inheriting rear rules
    outside the scope, and always on the river-polygon rule (spawn and
    rear), because a river polygon is the river.
  - The spawn stream rule always takes the spawn pair.
  - Never on an L / W rule (fresh refuses the key there) or a
    `thresholds: false` rule (where it is a no-op).
  - A combination that can emit nothing stops the build: `wetland_flow`
    without the stream door, or `stream` with no stream rule.
- **What reads discharge.** `.lnk_discharge_read_rules()` asks fresh’s
  resolver (`frs_near_river_specs()`, through `.lnk_near_river_pairs()`)
  whether any pair measures by discharge under `cw`, or any rule carries
  `mad:`. Under `model` a `cw` group measures rivers by channel width,
  which fwapg carries on every river-polygon row, so `default` needs no
  discharge fill for its pairs.
- **Persisted and logged.** `<schema>.streams_near_river` keeps the
  walked distances, keyed by segment and pair. `<schema>.log.near_river`
  records each WSG’s pairs as `measure:threshold:distance_max`,
  `;`-joined, `""` for none. The validator re-tests near-river
  predicates against the persisted table. It refuses a schema with no
  table when cfg reads a pair, and a log whose pairs differ. So a schema
  built before \#364 cannot be validated under a bundle with a pair
  until it is re-modelled.
- **Keyed on the parent line too (fresh 0.54.0, \#452).** fresh’s
  near-river table carries each segment’s `linear_feature_id` and its
  predicate matches on it beside `(id_segment, watershed_group_code)`
  (fresh#293), so a shared table holding another job’s rows at a
  colliding `id_segment` cannot pass a segment. The persisted table
  carries the column too, last, outside the primary key (the persist
  holds one build per group).
  [`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md)
  adds it to a table made before it and fills it from `<schema>.streams`
  on the segment key, in one transaction, once: a table that already has
  it is not touched and takes no lock. That first call takes an ACCESS
  EXCLUSIVE lock and rewrites every row, so on `fresh_default`, `fresh`
  and `fresh_default_minimal` it is run on its own at a quiet time, not
  left to a worker’s first group. The validator passes
  `near_river_lfid = TRUE` and, when cfg reads a pair, refuses a table
  without the column or with a NULL in a scored group (an unmigrated
  host’s rows, consolidated in).
- **A variants base from before the pin cannot be reused.** A working
  schema a fresh 0.52.0 build left has no `linear_feature_id` on its
  classify target `streams_habitat`; fresh 0.55.1’s classify
  (`.frs_habitat_target()`) adds the column and then refuses the NULL
  rows it finds there (`.frs_null_key_guard()`), and
  `habitat_variants_build.R` hashes the working rows as whole text
  (`working_habitat_digest`), so a base digest recorded before the pin
  cannot match. Rebuild the bases with `--step=base` after installing
  fresh 0.55.1.
- **A variants base from before 0.96.0 persists `match_source` NULL.**
  `habitat_variants_build.R` re-persists kept `working_<wsg>` schemas
  through
  [`lnk_persist_write()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_write.md),
  which reads the working `pscis` table’s columns from the catalog: a
  table built before \#529 has no `match_source`, so the persisted rows
  carry it NULL rather than the build failing; any other missing
  placement column is refused before the group’s rows are deleted.
- **The frozen bundles** (`default_extrabreaks`, `default_rearbreaks`)
  carry no near-river columns. `audit_configs.R` reads that as no pair,
  not a stale copy, and compares their rules with the inert
  `near_river: false` removed.

## 8b. Drainage closure: never hand-roll it from ltree

**Use `lnk_wsg_resolve(cfg, loaded, wsgs, conn = conn)`.** It delegates
to
[`fresh::frs_wsg_drainage()`](https://newgraphenvironment.github.io/fresh/reference/frs_wsg_drainage.html)
(fresh \>= 0.33.0), which tests per-group outlet **points**
(`blue_line_key` + `downstream_route_measure`) with the measure-aware
`whse_basemapping.fwa_downstream()`.

**Do not** compute closure from `wscode_ltree` ancestry
(`a.outlet @> b.outlet`). That was the pre-#227 method and it silently
over-includes, because **two watershed groups on the same stream share
an outlet code** — so `@>` is true in *both* directions and calls each
one downstream of the other. Closure is measure-aware, not code-aware.
This is why `c("PARS","BULK")` dropped from 15 WSGs to 9 when \#238
adopted fresh 0.33.0. The codes cannot come from
`whse_basemapping.fwa_watershed_groups_poly` either: its `wscode_ltree`
and `localcode_ltree` are NULL for all 246 groups. Read
`whse_basemapping.fwa_stream_networks_sp`.

**Worked example — the Kootenay, where it bites hardest.** FWA carries
the whole river under one continuous `wscode_ltree = 300.625474`,
including the stretch that leaves BC near Newgate, runs through Montana
and Idaho, and re-enters at Creston. Measures chain with no gap:

    LARL 0–130 → KOTL 130–431,808 → BULL 431,808–495,206 → SMAR 495,206–608,735 → KOTR 608,735–773,149

So KOTR/SMAR/BULL are **upstream** of Kootenay Lake, reached via the US
loop — but an ltree test sees them sharing KOTL’s outlet code and
reports them as downstream. The correct closure of
`c("LARL","KOTL","SLOC")` is **just those three**: LARL is the terminal
BC group (it holds the Kootenay’s mouth at Castlegar and the Columbia
down to the border — hence Waneta and Seven Mile sitting in it), and
below it is the United States.

**`public.wsg_outlet` is gone as a concept** (#227). If you find the
table in a database it is a leftover from before fresh 0.33.0 — it still
answers queries, and it answers them wrongly. Outlets now ship in fresh
at `inst/extdata/wsg_outlet.csv` and reach the DB as a `VALUES` list; no
table is needed anywhere.

## 8c. Downstream state: the guard, and why membership ≠ path

**What a one-group run needs (link#386).** Since 0.93.0 one group holds
each gradient position, its owner or, where the owner would never hold
it, another that scans the line (§5), so a group built alone into a
schema without its line-rule dependencies no longer holds the copies of
other groups’ positions it used to: in `fresh_default` at 0.78.2, 1,864
non-owner copies, of which 72 lay below segments of the group holding
them (the rest are on no downstream path of their holder;
`data-raw/logs/barrier_copies_386/before_fresh_default/onegroup_*.csv`).
Each owner touches the line, so the line rule lists it among the group’s
dependencies, and
[`lnk_downstream_load()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_load.md)
of their rows restores every one; load them from a build at 0.93.0 or
later, since an older export still carries the copies. A closure run has
the same gap: the outlet closure leaves out a tributary group that owns
a stretch of the focal group’s line (FINA’s copies were owned by INGR,
MESI, OSPK and UOMI). So
[`lnk_wsg_downstream_check()`](https://newgraphenvironment.github.io/link/reference/lnk_wsg_downstream_check.md)
also refuses where a modelled group touching a line on the group’s
downstream paths (the line rule, for that group alone,
`.lnk_wsg_line_deps()`) holds no `barriers` rows in the schema, and
names them in `wsgs_unheld` (note tag `link#386`), with every modelled
group the database holds no FWA streams for, whose lines the rule cannot
read; under the driver it warns at model time and the recompute’s
post-condition refuses. A deliberate partial build (a scratch set of
groups) passes the post-condition with a written reason,
`LNK_GUARD_DOWNSTREAM_NOTE="..."`, recorded as at model time. The check
returns `pass` before it reads that reason, so a run made under one
still shows which groups pass without it (`downstream check pass`
against `override`).

**`study_area_run.sh` asks this of the whole run before any spend
(link#531).** A run that leaves such a group out, into a schema that
does not hold it, would fail every affected recompute after modelling
(#527: 14 of 17 groups on an exact list). So after the buckets resolve,
in either mode and under `--preflight-only`,
`data-raw/study_area_lines_check.R` (`.lnk_wsg_run_unread()`) runs the
post-condition’s own check, in warn mode, on each run group against the
schema as it stands, and keeps what the run cannot supply: line-rule
groups outside the run holding no barrier rows, groups outside the run
holding a blocking dam not persisted as a barrier (a held group built
before a CABD change), and downstream groups with no FWA streams. The
driver refuses naming them, unless `LNK_GUARD_DOWNSTREAM_NOTE` gives the
reason the post-condition would accept. It costs about half a second a
group (7 s for \#527’s 14); a run holding every modelled group checks
only that every group has FWA streams.

**Closure mode adds one level of the line rule (link#546).** Applied
transitively the line rule reaches 192 to 196 of 241 groups from FINA,
from PARS + BULK and from \#527’s groups
(`data-raw/logs/study_area_531/closure_line_rule.csv`), so a closure
cannot hold everything its recomputes read. Closure mode models one
level of it instead: after the buckets resolve, and under
`--preflight-only`, `study_area_wsgs.R --line-added`
(`.lnk_wsg_line_added()`) names, for each closure group, the modelled
groups its line rule names that the run leaves out and the schema holds
no barrier rows for (FINA’s closure of 5 adds 17, PARS + BULK’s 9 adds
18, \#527’s 35 adds 44, into an empty schema). Each goes to one host’s
bucket, the one with the fewest groups among the hosts whose closures
name it, appears in the decisions block, and is listed in
`<TS>_line_added.tsv` before any spend. `lines_check` does not check the
added groups. Their own recomputes can read groups outside the run
(BELA’s reads ATNA; KITL, added to a TSAY run, reads only TSAY under the
line rule), so `wsg_recompute_one.R` checks an added group narrowly
(`.lnk_wsg_check_added()`, from `LNK_LINE_ADDED` and `LNK_RUN_WSGS`): a
refusal naming a group of the run itself fails it, and one naming only
outside groups is recorded as an override, its `guard(override)` note
written in the same `UPDATE` as `date_end`. The summary names the groups
recomputed unchecked (from `<TS>_recompute.log`),
`study_area_verify.sql` adds a NOTE for them, and the compare leaves the
added groups out. `--recompute-only` reads `<TS>_line_added.tsv` with or
without `--wsgs=`. Exact mode adds nothing: its lists are the
operator’s, and `lines_check` refuses one that leaves a group out.
Proved on NECL, whose closure run adds BELA (BELA reads ATNA): main
refuses it before spend, the branch runs it with no written reason,
NECL’s check passes and BELA’s is recorded
(`data-raw/logs/closure_line_546/`). Since 0.93.0, then, the closure
decides whether the recompute’s post-condition passes; before it, it was
only a speed knob.

**Several bundles on the same groups: build the line-rule groups once
and seed the rest (link#480).** The line-rule groups a closure adds
often cost more than the closure itself (link#480’s five focal groups: a
closure of 19, 80 group-minutes, beside 50 added groups at 174, at the
last provincial run; `data-raw/logs/default_mad_389/group_minutes.csv`).
When several bundles are built on the same groups, resolve to the same
`cut` and `acc` tokens
([`lnk_vocabulary_resolve()`](https://newgraphenvironment.github.io/link/reference/lnk_vocabulary_resolve.md))
and read the same inputs to those rows (the tokens do not cover the
barrier rules, field assessments, correction files or record files),
those groups’ barrier and override rows are the same in every build. So
build them once, under the first bundle, and load their rows into every
other bundle’s schema before its run:

``` bash
Rscript data-raw/barriers_seed.R --from=default:zz480_default \
  --to=default_tuned:zz480_default_tuned \
  --groups=<the wsg column of the first run's <TS>_line_added.tsv> \
  --targets=<the closure groups> --root=<a scratch directory>
```

It refuses, before writing anything, when the two bundles resolve to
another `cut` or `acc` token, model other species, read another override
file (bar the habitat thresholds and method table) or another pipeline
key (bar the schema, the discharge source and fill, and the gradient
source, which no barrier row reads: link#540); when a source group’s
newest finished build is not the source bundle as it is now (its tokens,
config and `config_hash`); and when `--root` holds another build of a
group. It exports the groups once into `--root`
([`lnk_scenario_export()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_export.md),
reused by a later call whose manifest names them and those builds) and
loads, per target, the dependencies
[`lnk_downstream_files()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_files.md)
lists through
[`lnk_downstream_load()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_load.md),
which records each load in `<schema>.log_downstream_load`: the path a
one-group machine uses (§6d, “What a one-group run reads from the
export”), so the root can as well be the published bucket or one a cloud
host reads. The next run’s decisions block then reads
`line rule: no groups added (... held in <schema>)`, and its downstream
post-condition passes on the seeded rows. It connects to the local
fwapg, as `wsg_run_one.R` does. On link#480 each seed took 4 to 7
minutes (the first includes the export) and gave the target schema
2,079,471 barrier rows over 50 groups, the source’s count for them
(`data-raw/logs/default_mad_389/seed.csv`).

[`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md)
computes accessibility from the **already-persisted** barriers of the
WSGs downstream. Model a WSG before them and the access query finds no
downstream dams, marks dammed-off segments accessible, and **exits 0** —
a wrong answer indistinguishable from a right one.
[`lnk_wsg_downstream_check()`](https://newgraphenvironment.github.io/link/reference/lnk_wsg_downstream_check.md)
(link#227) verifies that precondition instead of trusting it.

**The predicate is PATH, not membership.** The question is not “does a
downstream watershed group *contain* a blocking dam” but “is there a
blocking dam **on this WSG’s downstream flow path**”. Measured live:

| focal | membership | path | reality |
|----|----|----|----|
| **BULK** | fires — 18 blocking dams across LSKE/KISP/KLUM | **0** | none are below BULK’s outlet |
| **PARS** | fires | **3** | Peace Canyon, Site C, W.A.C. Bennett — correct |
| SLOC | fires | 1 | Brilliant Dam — correct |

A membership guard cries wolf on BULK, operators learn to reach for the
override, and the guard stops meaning anything. **Do not “simplify” it
back.** The path form is complete, not merely cheaper: access walks
downstream from every segment, and every focal segment exits through the
focal outlet, so the out-of-WSG barriers reachable from *any* focal
segment are exactly those below the outlet. ~0.2 s.

**What counts as blocking** — three filters that live downstream of
`.lnk_pipeline_prep_dams`, all mirrored by the guard:
`passability_status_code IN (1,2)`; a real `linear_feature_id` join; and
`blue_line_key = watershed_key` (mainstem only). The psc filter is why
the `cabd_additions` US placeholders never appear under the `bcfishpass`
bundle — they carry NULL. Under `default`
(`pipeline: cabd_additions_barriers`) they are barriers, and the guard
probes them through the same `.lnk_dams_usa_sql()` as
`.lnk_pipeline_prep_dams()` (link#367). **So under `default` a group
upstream of one (the BC Columbia above the border, the Kettle, the
Skagit) fails the guard until KETL, LARL and SKGT are persisted at link
0.68.0 or later**: a schema built before then holds no placeholder
barriers, and `wsg_recompute_one.R`’s error-mode check refuses those
groups until they are re-modelled.

**Persistence is checked per DAM, not per WSG** — `.lnk_wsg_persisted()`
cannot tell a group persisted with `dams = FALSE`, which would pass a
schema holding the streams but not the barriers.

**Modes.** `LNK_GUARD_DOWNSTREAM=error` (default) \| `warn` \| `ignore`.
`study_area_run.sh` exports **`warn` on both legs** (local subshell
*and* inside the ssh string) because on a multi-host run a downstream
group is legitimately mid-flight on another cloud host. That is a
deferral, not a hole: `wsg_recompute_one.R` re-runs the guard in `error`
mode after consolidate, when everything must be persisted. A hard
pre-flight there would be worse than the bug — per-WSG failures
soft-fail, so the WSG would be **skipped**, and
`lnk_access(merge = TRUE)` cannot repair a WSG that was never modelled.

**Override** requires a written justification
(`LNK_GUARD_DOWNSTREAM_NOTE`); a bare `TRUE` is rejected. The note lands
in `<persist>.log.notes` beside `wsg_upstream`, so
[`lnk_log_read()`](https://newgraphenvironment.github.io/link/reference/lnk_log_read.md)
reports that the network was built on a stated assumption.

**Known bound:** inherits `frs_wsg_drainage()`’s one-outlet-per-group
model. A WSG draining by two independent paths would be under-covered.

**A one-group run on a machine that holds only some groups** reads the
downstream groups’ persisted rows from the habitat export (§6d, “What a
one-group run reads from the export”):
[`lnk_downstream_files()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_files.md)
then
[`lnk_downstream_load()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_load.md)
before `wsg_run_one.R`. The guard checks per dam that a blocking dam is
persisted, so the loaded `CABD` rows satisfy it, but it finds the dams
by matching them to streams, so the dependencies’ FWA streams must be
loaded too. The groups to load are the line rule’s, not the outlet
closure’s: the walk reads every group’s rows by position.

**A downstream group with no FWA streams refuses (link#464).** The guard
takes the groups below the outlet from
`frs_wsg_drainage(conn, aoi, outlets)` (focal plus every group whose
outlet is downstream; outlets only, so it answers on a partial database)
and asks `fwa_stream_networks_sp` for a row of each. One with none is
named in `wsgs_unloaded`, and fails, warns or is overridden as an
unmodelled dam is; its note opens `link#464 guard(...)`. It is FWA that
is checked, not the persist schema: a downstream group need not be
modelled for the check to pass. The closure over-approximates where
groups split a main stem (NECR’s holds both TWAC and NARC), so the
refusal can ask for a group the path only touches at a bank. A closure
that errors refuses; before \#464 it read as an empty set and passed.

**What the guard costs (link#461).** On the full province (a local
machine, 2026-11-17) it takes 0.2 s a group, and the same on a six-group
database built by the cloud sessions’ loader. \#461’s 371 s, in a cloud
session’s six-group Postgres, did not reproduce on the local machine.
What reproduces it is the 65 m nearest-stream snap of all 2,593 CABD
dams with no usable GiST index on `fwa_stream_networks_sp.geom`: 273 s
for HARR on that six-group database with the index dropped. So the guard
snaps only the dams within 65 m of the downstream groups’
`fwa_watershed_groups_poly` rows: a dam it can report snapped to a
stream of one of them, and a group’s streams lie inside its polygon, so
the answer is unchanged (246 groups, both a populated and an empty
persist schema, identical before and after), and HARR’s 273 s becomes 8
s with no index. Where a downstream group’s polygon is absent it snaps
every dam, as before. Its result carries `steps_s` (outlets,
fwa_downstream, closure, loaded, near, probe, persisted), and
`wsg_run_one.R` and `wsg_recompute_one.R` print the check’s seconds, so
a slow run names its slow step.

------------------------------------------------------------------------

## 8d. Pre-flight gates on a multi-host run (link#246)

**Before any provincial run, run the pre-run gate**
(`data-raw/pretest_run.sh`, link#372, below). `preflight_local()`
refuses a run that no passing gate record clears.

A study-area run spends money and writes to a shared persist, so the
gates in `study_area_run.sh` sit in **two** blocks answering two
different questions.

**Why two, not one.** A cloud host’s software is *predictable* from the
dispatcher before the cloud host exists: its link comes from
`git reset --hard origin/$LINK_BRANCH`, its fresh from link’s
`DESCRIPTION`. So `preflight_local()` validates what the workers are
*going to get* — free, before the spin — and `preflight_hosts()`
confirms after prep that they got it. Predict before spend; verify
before write. Framing it as one gate forces a false choice between
checking early and checking truthfully.

`preflight_hosts()` genuinely cannot run earlier, and that is fine: it
runs before any `wsg_run_one.R` touches the persist, and a failure exits
1, which trips the EXIT trap and burns the cloud hosts. The loss is
bounded at spin + prep rather than a whole run of two mixed model
versions landing in one schema with no `log` table to tell them apart.

**No global bypass, on purpose.** An unconditional `--skip-preflight` is
the affordance that let this class of failure happen.
`--preflight-note="<why>"` downgrades *only* vintage and parity, and
only with a written justification — the same position
`lnk_wsg_downstream_check(override=)` takes. `--auto-install` is
remediation, not a skip: it re-runs the cloud hosts’ install stage
(which re-runs the fresh assertion) and re-checks exactly once.

**A fresh bump reaches every host only through that assertion.**
[`lnk_preflight_fresh()`](https://newgraphenvironment.github.io/link/reference/lnk_preflight_fresh.md)
asserts `frs_network_features(result)`, the existence walk
[`lnk_pipeline_access()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_access.md)
calls. A worker or cloud host still on 0.44.0 fails preflight rather
than reaching a walk with an argument it does not take. Nothing is done
by hand: a cloud host installs fresh at prep from the `Remotes:` pin,
and a persistent worker gets it when the run is launched with
`--auto-install` (`worker_prep.sh`’s `install-fresh` stage), which
re-checks its `RemoteSha` against the dispatcher’s.

**Compare two fresh versions from scratch libraries, never by
reinstalling the shared one.** Install the other fresh alone
(`R CMD INSTALL -l <library> <worktree of the tag>`; `pak` would put its
dependencies there too, so the arms would differ in more than fresh) and
run with `R_LIBS=<library>`, `FRESH_GIT_SHA=<sha>` and, from a clean
worktree, `FRESH_GIT_DIRTY=false`: such an install records no commit,
and a build stamped with an unknown one cannot be published.
`load_all()` refuses a fresh below `DESCRIPTION`’s floor, so the older
fresh runs under link’s older code, from a worktree.

**Write a run’s own logs outside the checkout, or under
`data-raw/logs/`.** Any other untracked or changed file stamps every row
`link_dirty`, and PUBLISH then refuses the build.

**Release fresh before the PR that pins it.** A PR whose `Remotes:`
names a tag that does not exist yet fails its pkgdown check on the
install, without naming the tag: re-run the check once the tag is there.

**link calls fresh’s exports alone (link#654).** fresh 0.62.0 exports
the three functions link used to take with
[`getFromNamespace()`](https://rdrr.io/r/utils/getFromNamespace.html):
`frs_habitat_models()` (the size model each group is on),
`frs_near_river_specs()` (the near_river pairs a bundle’s rules read)
and `frs_sql_num()` (a number as fresh writes it into SQL, which the
persist delete matches stored pairs with).
[`lnk_preflight_fresh()`](https://newgraphenvironment.github.io/link/reference/lnk_preflight_fresh.md)
asserts the three among the required exports, and the named arguments of
the first two. Its walk of link’s namespace (`.lnk_fresh_callsites()`)
reads every `fresh::` reference, a function passed as a value included,
and its test requires each to be a required export. The list of fresh
internals (`.lnk_fresh_required_internal_formals()`, link#504) is empty,
and its guards stay: the drift guard (`.lnk_fresh_internal_callsites()`)
finds every
[`getFromNamespace()`](https://rdrr.io/r/utils/getFromNamespace.html)
call on fresh in link’s namespace and requires the set to equal the
list, and a name added to the list is checked by ordered signature
(`mismatched_internal_formals`, “changed internal signatures”), since
fresh promises nothing about an internal’s arguments. The guard refuses
a call whose `x` or `ns` is not a literal, and does not see
`get(…, envir = asNamespace("fresh"))` or `asNamespace("fresh")$x`.

**The pin is fresh v0.68.1** since the link release that closed \#730,
with crate at v0.29.0. Link needs no call or change newer than v0.62.0:
the pin moved so that every host of a run is on one current fresh, and
the floor moved with it. No persisted output moves, over seven builds a
side in ADMS, BABL, BULK, KOTL and MORR under five bundles
(`data-raw/logs/fresh_pin_730/`). The changes on the modelling path that
bear on link’s calls:

- **0.64.0 matches a habitat row to its segment by `linear_feature_id`
  and both route measures** where both tables carry them, not by
  `id_segment`. The working tables fresh writes (`streams_habitat`,
  `streams_habitat_near_river`) gain the two measure columns, and
  [`lnk_persist_write()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_write.md)
  names the columns it copies, so no persisted table changes shape.
  fresh now refuses a streams table with a missing measure, or with two
  segments of one line at the same measures. The persisted
  `streams_near_river` holds no measures, so
  [`lnk_habitat_validate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_validate.md)
  goes on matching it by segment and line (`near_river_extent` stays at
  its default, off).
- **0.66.0 reads the connected spawning check’s rearing segments once**
  (sockeye and kokanee): a change of plan, not of rows. `frs_params()`
  refuses more rules files, none of the bundles’.
- **0.67.0 and 0.68.0 drop two internals** link stopped calling in
  0.115.1, so link 0.56.0 to 0.115.0 stops on this fresh.

It was v0.62.0 from the link release that closed \#657: from v0.61.3,
fresh’s `R/` gains those three exports and changes one roxygen comment,
so no build output moves, and link’s three call sites return identical
values from the exports for every bundle. The pin was fresh v0.61.3
since the link release that closed \#644: its
`.frs_connected_waterbody()` computes the lake-adjacent spawning test’s
valid clusters once (NewGraphEnvironment/fresh#382), and fresh’s `R/`
beyond that differs from v0.60.1 by one roxygen comment, with the
internals link then took unchanged in their formals. It was v0.60.1 from
the link release that closed \#584: fresh 0.59.0 added the overlay’s
`range_mode` and the exported `frs_habitat_connect(known =)`, which
`habitat_range_mode` and `known_spawning_connect` reach, and 0.60.0 gave
the tables fresh writes a unique key
(`linear_feature_id, id_segment, species_code` on `streams_habitat`;
`linear_feature_id, id_segment, measure, threshold, distance_max` on the
near-river table, which holds no `species_code`), refusing a table that
already holds a duplicate and a write over ground already held. link
writes each table once per build into a table emptied first (`overwrite`
TRUE, and the near-river table dropped before classify), its own persist
tables already carry a stricter key per group, and builds at main on
0.58.0 and at v0.60.1 with no bundle key set are identical row for row
(`data-raw/logs/known_habitat_573/`). It was v0.58.0 from the link
release that closed \#564: `frs_aggregate()` places each point on one
segment itself (fresh 0.57.2), so
[`lnk_aggregate()`](https://newgraphenvironment.github.io/link/reference/lnk_aggregate.md)
no longer restricts the walk to its own pick, no persisted output moves
and no per-crossing row moves (`data-raw/logs/fresh_pin_564/`). That
change is invisible to the formals check, so the `Imports:` floor of
0.58.0 is what guards it, and the pre-run gate owes a run on it once the
dispatcher’s shared library holds 0.58.0 at the tag. It was v0.57.0 from
the release that closed \#511 (`lake_rearing` gained reservoir lines and
nothing else persisted moved, `data-raw/logs/fresh_pin_511/`), and
v0.56.0 from link 0.90.0 (#507), when no persisted output moved
(`data-raw/logs/fresh_pin_507/`; expected from fresh’s changes, its
before-and-after build was never finished).

### The pre-run gate (link#372)

On 2026-10-23 the provincial run was the first contact between new code
and OKAN and KTSU, and the dispatcher lost about five hours to them
while three cloud hosts idled. A rule’s cost is driven by an input the
test groups did not carry, so the gate models the groups at the extreme
of each input that the changed code drives, on the dispatcher, before
anything is spent:

``` bash
bash data-raw/pretest_run.sh --config=default --schema=fresh_default
```

(bash 5.1 or later, as the driver). It prints its decisions, then:

- **What changed.** link’s files under `R/`, `inst/extdata/` (the run’s
  bundle and what it `extends`; other bundles are left out),
  `DESCRIPTION` and the run’s `data-raw/` entry points, between
  `--since` and HEAD. fresh’s `R/` and `inst/extdata/` (link reads its
  `falls.csv`, the downstream guard its `wsg_outlet.csv`) between the
  two `Remotes:` pins, read from the fresh checkout beside link
  (`--fresh-repo=`). `--since` defaults to the link SHA of the earliest
  of the groups’ newest finished builds under `--config` in
  `<schema>.log`: the last run, even where a group was re-modelled by
  hand after it. A range must hold every one of those builds (start at
  or before each, and each an ancestor of the range’s end, so its code
  is in the diff); one that does not is refused before anything is
  modelled (a warning under `--pick-only`, which records nothing). A
  history no range can cover, a build with no `link_sha` or from a dirty
  or unknown tree, is refused under `--pick-only` too.
- **Which input each file drives.** `data-raw/pretest_inputs.csv` (repo,
  path regex, input, why). [config](https://rstudio.github.io/config/)
  in a pattern stands for any bundle in the chain. Inputs are queries,
  `data-raw/pretest/<input>.sql`, each returning
  `(watershed_group_code, value)` for every group: `near_river_conn`
  (fresh’s walk prefilter, the longest connector run), `segments`,
  `gradient` (segments at 15 % or more), `observations`, `obs_upstream`
  (raw bcfishobs records upstream of the group’s outlet, every group’s:
  a ranking proxy for what the access walk reads since \#401, which
  keeps each by its group’s presence), `crossings` (PSCIS), `dams`
  (CABD), `lake_vertices` (vertices of the lake and reservoir polygons
  of 200 ha or more coded to the group, which fresh’s
  connected-waterbody spawning step tests clusters against; on
  `default`’s history it picks UNRS and CLRH, two of the groups a
  provincial `default` run lost to that step on 2026-12-16, \#644).
  Three special values: `any` (every pick runs it; alone, the fastest
  group is picked), `none` (off the modelling path), `unexercised` (on
  the run’s path but not the gate’s: the recompute, the consolidate, the
  habitat gate). **A changed file the map does not name refuses the gate
  (exit 2):** add a row naming what drives its cost. A new `data-raw/`
  script a run executes also goes into `PRETEST_LINK_PATHS`
  (`data-raw/pretest.R`): only those paths are compared, so a map row
  alone is never read. A renamed file is listed under its new path
  alone, so check by hand what the old name mapped to. `test-pretest.R`
  checks that every file in `R/`, `inst/extdata/` and the entry points
  has a row, and that no `none` row names a file the static call graph
  from `wsg_run_one.R` reaches (`pretest_reach()`, which also follows
  [`getFromNamespace()`](https://rdrr.io/r/utils/getFromNamespace.html)
  strings); the pick and the driver’s check walk the same graph at the
  code they see, so a changed `none` file the path reaches is treated as
  on it. For fresh the pick walks fresh’s graph at the tag the range
  ends on, from a temporary worktree of the fresh checkout, whenever the
  range changes a fresh file mapped `none`
  (`data-raw/pretest_reach_fresh.R <fresh dir>` prints it); a test
  checks it at the DESCRIPTION pin. A file relabelled inside the range
  is matched against the map at both ends, so a relabel to `none` cannot
  hide its own edit.
- **Which groups.** Each input’s top `--per-input` groups (default 2)
  among groups with a finished build in `<schema>.log`, ties by code;
  the union is modelled, largest history first.
- **The bound.** k (`--k`, 3) times the group’s newest finished minutes
  in `--minutes-schema` (default `--schema`), never under `--floor-min`
  (5). A group in `--minutes-exclude` (a known stall, as KTSU’s 65 min
  on 2026-10-23) or with no row is bounded on the median. Each statement
  is bounded at `min(--statement-timeout, ceil(bound))`, and a
  wall-clock watchdog kills the group at its bound and terminates its
  backends by application name (`pretest_<WSG>`), so a stall fails
  within the bound, not after it.
- **Where.** A scratch schema, `fresh_pretest_<config>`, dropped and
  rebuilt with the persist schema’s tables (columns, defaults, indexes
  and primary keys under their own names, no rows), so the run’s DDL
  meets existing tables, not fresh ones. Each pick runs through
  `wsg_run_one.R` as the dispatcher leg would (`LNK_LOAD=loadall`,
  `LNK_GUARD_DOWNSTREAM=warn`, `LNK_HABITAT_GATE=0`). The gate refuses a
  dirty checkout, refuses while any session is active on the persist
  schema or a `working_` schema (a live run shares `working_<wsg>`),
  and, since the bound is a time, refuses to start beside any other
  active client session unless `--allow-busy` (written to the record’s
  notes). While a group runs the watchdog samples the other sessions
  every 30 s, and the verdict prints the most it saw beside the group’s
  minutes: the first real gate (2026-10-28) had TAKL and SAJR killed at
  their bounds while another session ran six modelling workers on the
  same database, and SAJR had modelled in 0.8 min alone an hour before.
- **The verdict and the record.** Each group is `pass`, `failed`
  (non-zero exit), `bound` (past its bound, or killed) or `no_row`. The
  gate passes only when every group passes, on one clean link SHA equal
  to HEAD and one fresh SHA, both read from the scratch log rows the
  picks wrote. One row goes to `<schema>.log_pretest`; the report is
  `<out>/pretest.md` (default `data-raw/logs/pretest/<UTC>_<config>/`).
  Exit 0 pass, 1 fail, 2 refused. `--pick-only` stops after the pick and
  writes nothing to the database; `--only=<WSG>,...` models a subset of
  the picks and its record is never a pass.

**How the driver reads it.** `preflight_local()` runs
`data-raw/pretest_check.R` (`pretest_record_check()`), which first
refuses a checkout with uncommitted changes outside `data-raw/logs` (a
record speaks for commits, and the dispatcher leg models the working
tree). The newest `pass` or `fail` row for the config decides, so a
later fail voids an earlier pass. It clears the run when it passed on a
clean tree, its fresh SHA is the installed one (a gate that modelled
nothing records the installed fresh too), its range starts at or before
every link SHA the history was built at, DESCRIPTION pins the same fresh
at its SHA and at HEAD, the gate’s own scripts and map (`PRETEST_RULES`)
have not changed since, and every file changed between the SHA it
modelled and HEAD maps to `none`. A version bump or a CITATION commit
therefore keeps the record; an edit to `R/` voids it. So does a release
that fills [`next`](https://rdrr.io/r/base/Control.html) in
`inst/extdata/vocabulary.csv` (§6b, “Output vocabulary”; the table maps
to `any`), though the fill moves no token: after a token release, run
the gate at the release commit, not before it. `--pretest-note="<why>"`
runs without a record, prints an `OVERRIDE:` line, and writes an
`override` row with the note and the run_uid
(`data-raw/pretest_override.sql`; not on `--preflight-only`, which
writes nothing). `--preflight-note` writes one too, its note beginning
`--preflight-note:`. The check applies to every launch, dispatcher-only
included; `--recompute-only` runs no pre-flight.

**What it does not cover.** - Correctness and parity: the variants
harness and `habitat_validate.R`. - The recompute and the consolidate,
whose changed files it names as unexercised. The recompute’s cost was
its downstream walks (#261). Since fresh v0.45.0 they read only the
features on the group’s lines or downstream codes, and under v0.46.0
they are 41 to 83 % of five groups’ fastest runs (#409); the gate’s
scratch `barriers` hold only its picks, so it cannot exercise them. -
Access cost across groups: the scratch `barriers` hold only the picks,
where a run’s hold every group’s. - An input nobody mapped. The map is a
judgement per file, and inputs ignore the config (under `bcfishpass` no
rule asks for the near-river walk, so its picks are spent). On
2026-10-23’s groups: QUES is first on `near_river_conn` and OKAN first
on `dams` and third on `observations`, but KTSU ranks 119th or lower on
every input, so no input would have picked it. - A 2x slowdown: k = 3 is
for stalls (KTSU ran 50x). QUES went 4.9 to 9.3 min between 0.66 and
0.68 with the walk, inside its bound. - Primitives refreshed after the
gate (`--refresh-primitives` runs before `preflight_local()`, after the
gate was taken). - Dependencies other than fresh: crate, DBI, RPostgres
and yaml are on the path, and their installed versions are not
recorded. - A constant (not a function) defined in a `none` file and
used on the path: the call graph walks functions only (none today). -
The driver’s own environment for a group: `study_area_run.sh` is mapped
`unexercised`, so a change to it is named and voids a record, but the
gate models under its own copy of that environment. The remote legs’
environment (`study_area_remote.sh`) is outside the gate’s paths.

Evidence: `data-raw/logs/pretest_372/` (its README indexes it).

**Where the gate’s history comes from, with no flags (#442, \#450).**
The pick holds the gate to one of three histories, writes which to
`<out>/history.txt`, and the verdict records it in
`log_pretest.range_source`:

| `range_source` | when | groups, range, minutes |
|----|----|----|
| `own` | the bundle’s own builds in `--schema` cover every group it models, or it has no parent and some builds of its own | its own log, as before |
| `ancestor` | it extends a config, and its own builds do not cover it | the **nearest** config on its `extends` chain with finished builds on this database, in the schema holding the most of that config’s groups, then the newest (`pretest_ancestor_pick()`; scratch `fresh_pretest_*` and `zz_*` schemas are not candidates); or the one `--history-schema` / `--history-config` name |
| `every_input` | it has no build of its own here and no ancestor with builds here (a parentless bundle on a new database, or `default` today) | no diff: every query in `data-raw/pretest/` counts as changed, two picks each over the groups the config models; `since_sha = until_sha = HEAD` |

On one host (2026-11-12), `--config=default_minimal` against a schema
with no log found `default`’s 241 builds in `fresh_default` with no
flags, and `--config=default` against an empty schema picked on every
input: SETN, BULK, QUES, LFRA, TOAD, HARR, UPCE, OKAN, TAKL, HORS and
SAJR, the same 11 the \#454 gate picked from a hand-seeded log
(`data-raw/logs/gate_history_450/`).

- **Minutes are a group’s, not a schema’s.** Each eligible group (every
  group the config models,
  [`lnk_wsg_resolve()`](https://newgraphenvironment.github.io/link/reference/lnk_wsg_resolve.md))
  takes its newest minutes from the history schema’s log, or from the
  committed record `data-raw/logs/build_minutes.csv` where that holds a
  newer row (its own config first, then the nearest ancestor’s), scaled
  to the host the gate runs on by the learned host speeds
  (`host_speeds.tsv`: minutes measured at speed s become minutes × s /
  this host’s speed). A group in neither gets a fixed 60 min (bound 180
  at k = 3). `--minutes-exclude` still bounds a known stall on the
  median. After a provincial run, the summary prints the append command
  (`data-raw/build_minutes_append.R --schema= --run-uid=`); commit what
  it writes. The record is in the repo, not in a database, so a new host
  or a brand-new database has it.
- **A short ancestor history is still refused** (#442’s rule): an
  ancestor whose builds here miss groups the bundle models would pick
  around the missing groups’ extremes. Model them under the parent
  first, name a fuller history with the flags
  (`data-raw/pretest_history_load.sh` copies a host’s log into a schema
  of its own), or launch on `--pretest-note`. A bundle part-built under
  its own config with no ancestor history here is refused for the same
  reason: those builds must be in a range, and there is none to diff.
- **The launch check holds a record to the history it names.** An
  `ancestor` record’s `history_schema` / `history_config` are written
  whether a flag or the pick found them, and must still exist on the
  dispatcher. An `every_input` record clears a run only while the bundle
  has no build of its own in the schema; once it has, those builds are
  what a gate must cover, and the next gate diffs from them.
- **The scratch schema is built `LIKE` the resolved history’s schema**
  (or the record schema, empty when new); each pick’s
  [`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md)
  creates the rest, and the record schema is created if it does not
  exist.

### Every host holds the same primitives, judged before any write (link#276)

A multi-host run once modelled on two input states: on 2026-09-01 a
cloud host pulled PSCIS live at prep while the dispatcher modelled on a
load 33 hours old, and every row carried the same `fwapg_sha`. Three
pieces now stop that:

- **The skip guard reads the build, not the commit.**
  [`lnk_baseline_current()`](https://newgraphenvironment.github.io/link/reference/lnk_baseline_current.md)
  takes this host’s newest **snapshot** row (`csv-sync-` rows load
  nothing), one that loaded the views when the snapshot will load them,
  and is current only when that row’s `bcfp_model_version` **and**
  `bcfp_date_completed` equal `log.json`’s. `model_version` is a code
  identity: on 2026-11-12 upstream held `v0.7.15-51-g3bd2824` built
  2026-11-11, the host’s newest snapshot the same version built
  2026-10-28, and the old version-only guard would have skipped. It keys
  on `.lnk_host()`, the name rows are written under (it read the node
  name, so on a host with `LNK_HOST_ALIAS` it never matched).
  `snapshot_bcfp.sh` loads link from the checkout for the guard and the
  stamp, as `artifact_record.R` does.
- **Cloud hosts mean the dispatcher reloads too.** Cloud hosts snapshot
  at prep, so `preflight_local()` refuses a run with cloud hosts and no
  `--refresh-primitives`, before any spend: PSCIS and CABD (API loads,
  no version handle) change between a days-old dispatcher load and prep
  often enough that the run would otherwise stop after the spin.
- **After prep, before any write, every host’s loads are compared**
  (`compare_inputs`, `preflight_hosts()`): each host prints its newest
  loader row per snapshot primitive (`data-raw/host_inputs.R`, plain
  SQL), and `.lnk_inputs_agree()` requires one version id per
  object-store primitive (observations, modelled crossings) and one
  content md5 per API primitive (CABD, PSCIS), or one row count where a
  host recorded no md5 (loads before link#465). `--preflight-note` does
  not downgrade it. The rows land in `<TS>_inputs.tsv`. Persistent
  workers load only when the operator does, and are reachable before any
  spend, so `preflight_local()` already compares them with the
  dispatcher (`<TS>_inputs_pre.tsv`): a worker on an older load refuses
  the launch before the spin; reload it (`snapshot_bcfp.sh --force`).
  `host_inputs.R` is piped over ssh, so a worker’s clone need not be on
  the branch yet. Under `--preflight-only` the cloud-host refresh gate
  only warns. After the run, `study_area_verify.sql` section 2c checks
  the same from `log_input`.

The two checks are two implementations of one rule (one in R over
`provenance.source_artifact` before the run, one in SQL over `log_input`
after it), each tested against the same states: a host on another
version, an unrecorded version, same-size different content, no md5, a
missing row.

**An API primitive loads in one column layout on every host
(link#494).** The content md5 hashes each row’s text, so the column
order is part of it. The first ogr2ogr load into a database, the one
that creates GDAL’s `ogr_system_tables` schema, lays its table out
`geom` last; every later load puts it second, with or without
`OGR_TRUNCATE` (GDAL 3.13.0, measured 2026-11-22 on one saved CABD
response: `data-raw/logs/cabd_shape_494/`). On a newly built host CABD
is the first ogr2ogr load (PSCIS goes through bcdata), so its
`cabd.dams` came out `geom` last and its md5 (`cb194733…` on that
response) differed from every reloaded host’s (`6f7f44c0…`), and
`compare_inputs` refused the run. `cabd_load()` (`snapshot_bcfp_lib.sh`)
therefore sets the layout itself: the API goes into `cabd.dams_load`,
and `cabd.dams` is rebuilt from it as `ogc_fid, geom`, then CABD’s
fields in GDAL’s order (read from the catalog, so a new CABD field
passes through), with its primary key and geometry index, in one
transaction.

It also numbers `ogc_fid` itself, by `cabd_id` (link#661). GDAL numbers
rows as they arrive, and the API does not always send the dams in one
order: on 2026-12-22 three requests at one moment returned the same
2,593 dams in two orders, and a two-host run whose loads held 2,593 rows
each was refused by `compare_inputs`. An md5 recorded before this rule
is over GDAL’s numbers, so it does not match one recorded after it even
where no dam changed. Load every host of a run with the same version.
§6d says how an export reads a build whose md5 is not the database’s.

The table is dropped without `CASCADE`: ogr2ogr’s own drop under
`-overwrite` takes a view over the table with it silently, and a plain
`DROP` fails the snapshot instead (nothing in link creates such a view).
The PSCIS views need nothing: bcdata does not go through GDAL, and two
loads of a view, one into a new database, gave one md5.
`fresh.modelled_stream_crossings` and `bcfishobs.observations` are
compared by version id, not content. A host loaded before 0.88.0 holds
whichever layout its first load gave it until its next
`snapshot_bcfp.sh --force`.

### The vintage gate reads load stamps (link#265, absorbing \#247)

[`lnk_preflight_vintage()`](https://newgraphenvironment.github.io/link/reference/lnk_preflight_vintage.md)
(via `data-raw/host_vintage.R`) judges each snapshot primitive on its
**load stamp**: the newest `loader` row’s `loaded_at` in
`provenance.source_artifact` for this host (`.lnk_host()`, so
`LNK_HOST_ALIAS` if set). A table with no stamp **fails** as
`unstamped`, even when its statistics say it is fresh. Statistics are an
inference that can read too-new, and a host that never recorded a load
should say so on its first run. The statistics age is printed beside an
unstamped table as context. The message says which source judged each
table.

**Rollout.** Every host is unstamped until it snapshots with this code.
The cloud hosts snapshot during prep. The dispatcher only does under
`--refresh-primitives`, so the first dispatcher preflight after this
lands fails until `bash data-raw/snapshot_bcfp.sh --with-bcfp-views` has
run. It loads without `--force` where a primitive has no `loader`
record, whatever the ledger says.

**An object primitive is judged by whether its source changed
(link#273).** For a table whose load recorded an ETag (the observations
and the modelled crossings, both HEADed and fetched by version at load),
the gate HEADs the URL it was loaded from: a different ETag is **stale
whatever its age** (“the source changed since this host loaded it”), the
same ETag **current whatever its age**. A HEAD that fails is no answer,
never “unchanged”: the table falls back to its load-stamp age and the
message names it. CABD and PSCIS (API loads, no version handle) stay on
the age rule, and the message counts which predicate judged each table
(`judged by source ETag: n (...), load stamp age: n, ...`). Only the
loader row’s ETag counts, never a probe’s. The FWA tables are not in the
vintage set: they gain loader rows at the next FWA reload through
`data-raw/fwapg_load_capture.sh` (link#270), and can be judged the same
way once they have them. An ETag is a byte identity, so a re-upload of
identical content reads as changed: the gate fails toward an unneeded
reload, never toward a stale one.

**A chain of runs that must read the same inputs can be refused half
way.** The check runs at every launch, so when a source is published
again between two steps (two bundles to compare, a parent and its child)
the later step is refused. Do not reload then, though the refusal
suggests it: launch the remaining steps with `--preflight-note="<why>"`,
and after the chain check that every run’s `log_input` names one version
of each input. This holds for the dispatcher alone or with persistent
workers. A run with cloud hosts loads the primitives at prep and is
refused without `--refresh-primitives`, whatever the note, so it cannot
be held to an earlier load: build a chain that must share inputs without
cloud hosts, or build all of it again after the source moved.

### Three things that look like checks and are not

| looks like | actually |
|----|----|
| a provisioning tool’s `plan` proves its credential | against a zero-resource workspace it plans without contacting the provider at all. The orchestrator and the provisioner also use *separate* credentials, which expire independently. Probe each against the provider’s account endpoint. Details are infrastructure, and are not kept here |
| comparing `link_sha` across hosts | it is a real SHA on the `load_all` dispatcher and `NA` on every pak-installed cloud host, so it can only ever fail. Key on **`repo_sha`**, read on each host from the checkout it installed from. `fresh_sha` was excluded alongside it on the grounds that it was `NA` everywhere and could only ever pass — that half was measured false on 2026-09-01 and the field is a real key since link#264 |
| `max(last_analyze)` for vintage | NULL on all ten primitives, measured. Empty in bash reads as “nothing to see”. Use `GREATEST(last_analyze, last_autoanalyze)`, and since link#265 only as context beside the load stamp |

### The prep sentinel

`cypher_prep.sh` ends with a bare `=== READY`, and the umbrella greps it
**anchored** (`grep -qx`). Do not revert this to
`snapshot_bcfp.sh: complete`, which was wrong in both directions: the
snapshot emits it *before* `lnk_persist_init` runs, so a persist_init
FATAL passed the gate and WSGs ran against a half-prepped cloud host;
and the snapshot’s legitimate skip-if-current path never emits it at
all, so a skipped load read as FATAL. The `-x` anchor is what stops
`=== READY (install stage only; ...)` satisfying a full-prep check.

### Two post-conditions, and why they are not optional

`schema_consolidate` stages what a host sends, then puts it in place of
the destination’s whole bucket in one transaction (step 4.6). A host
that sent no rows at all is refused, and a copy that fails leaves the
old rows. But a host that sent some groups and not others does not
merely fail to add the others — it **removes** the rows already there
for them and returns `ok = TRUE`. (The log tables are replaced by key,
not by group, so a group’s log history survives it; link#354.) So:

- before consolidate, every host must account for its whole bucket, read
  from its **database**: `<schema>.log` rows for the run_uid with
  `date_end` set, plus `SKIP` markers from the log, which write no row
  (link#347);
- after consolidate, every run WSG must have rows in `<persist>.streams`
  from a build **this run finished**.

The second is detection rather than prevention, and it is the one that
would have caught link#246 on day one regardless of cause.

**A run under `default` or `default_minimal` also owes `streams_parent`
(link#444).** The driver neither rebuilds nor clears it, so after the
run, on the dispatcher, run
`Rscript data-raw/streams_parent_build.R --schema=fresh_default --schema-minimal=fresh_default_minimal --out=data-raw/logs/streams_parent_<run_uid>/verify --verify`,
and if it names a group, rebuild (the same command without `--verify`,
into `.../build`) and verify again (into `.../verify_after`). `--out`
has no default and refuses a directory that already holds the files its
mode writes, so no run overwrites another’s record. The build refuses a
pair whose modelling code differs, so a run of one network at new code
waits for the other’s (§6b, “Parent attributes”). A `default_parent`
build refuses until `streams_parent` names both networks’ newest builds,
so after such a run rebuild it before re-modelling `default_parent`.

### A missing group costs only itself (link#348)

The coverage check used to `exit 1` on the first run group with no rows,
before the recompute. One failed group then left every other group’s
access computed against an incomplete barrier set, with no recompute
rows at all. It also asked only whether rows existed, so a failed group
holding an earlier run’s rows passed and was recomputed as this run’s.

Now `run_coverage` (`data-raw/study_area_finish.sh`) splits the run’s
groups (every bucket, less SKIPs) into five classes, read on the
dispatcher after consolidate:

| class | rows in `streams` | finished this run | what happens |
|----|----|----|----|
| recompute | yes | yes | recomputed and compared |
| no rows | no | no | named at the end |
| earlier or partial | yes | no | named; its rows are left as they are |
| lost at consolidate | no | yes | named |
| not consolidated | any | any | named; its host’s consolidate failed (below) |

“Finished this run” means the group’s **newest** `<schema>.log` row (max
`date_start`, the rule `schema_consolidate.R` uses for which build a
group’s persist rows hold) is the run_uid’s and has `date_end` set.
Consolidate copies a group’s log rows home (link#354), and the driver
adds the dispatcher’s `done` markers and each cloud host’s consolidated
bucket. A failed build leaves its row open (`.lnk_log_run_fail` sets
only `notes`), and its pre-persist can leave `streams` rows, so rows
alone do not make a group “this run’s”. “Newest” matters for a
`--recompute-only` days later: a group a later run rebuilt, or a hand
re-run under the same uid that failed after its pre-persist, has a
closed row for the uid that no longer names its rows. The classes are
written to `<TS>_coverage.tsv`, beside the compare CSV, which covers the
first class only. The compare runs over the first class only, and the
recompute over it and the groups outside the run that read it and may be
recomputed now (“Groups outside a partial run”, below). If that class is
empty, neither runs and the report says why. Any other class makes the
run exit non-zero, and the report names the groups and the recovery:

``` bash
PGOPTIONS='-c statement_timeout=<the run bound, e.g. 30min>' \
LNK_RUN_UID=<uid> [LNK_RUN_LABEL=<label>] LNK_SCHEMA=<schema> \
  LNK_GUARD_DOWNSTREAM=warn LNK_HABITAT_GATE=0 LNK_LOAD=loadall \
  Rscript data-raw/wsg_run_one.R <WSG> <config>          # each missing group
bash data-raw/study_area_run.sh --recompute-only --run-uid=<uid> \
  --config=<config> --schema=<schema> [--run-label=<label>] [--wsgs=<the run's groups>]
```

`--recompute-only` runs the driver’s tail and nothing else: no droplet,
no pre-flight, no consolidate. It recomputes every group of the run, not
just the re-modelled ones, because a re-modelled group’s barriers change
access upstream of it, and, as a run does, the groups outside the run
that read it (link#274). Without `--wsgs=`, the expected set is the
groups the run recorded in `<TS>_run_wsgs.tsv` (`wsg`, `host`, `skip`,
`run_uid`; a run_uid’s prefix is its `TS`), together with any group
holding a log row for the run_uid on the dispatcher (link#358). The
driver writes that file as soon as the buckets resolve, before any
spend, and rewrites it after the per-host accounting with each host’s
SKIPs, so a group that failed on a cloud host, or before its first log
row, is still named. A run from before \#358 has no file and falls back
to the log alone, where such a group has no row and only `--wsgs=` gets
it named. A file that names another run_uid stops a bare
`--recompute-only`. A `--wsgs=` that leaves out the run’s groups warns.
It refuses a `--config` other than the one the run’s log rows name,
since a forgotten `--config` would recompute every group under
`bcfishpass` and stamp the rows with the run’s uid. It skips the
discharge resolution as well as the pre-flight, but still checks for
`fresh.streams_vw_bcfp`, which the compare reads.

It also cannot rescue a group whose build finished but whose `date_end`
UPDATE failed (`.lnk_log_run_finish` is soft). A full run counts that
group through its `done` marker, but `--recompute-only` has only the
log, so it reports the group as “earlier or partial” every time.
Re-model it. A missing group in a kept host’s bucket is listed apart in
the report, which defers to `kept_hosts.tsv`: settle it there first
(consolidate only `groups` where `groups_measured` is `yes`, never
`groups_partial`), and re-model only what is still missing.
`--recompute-only` warns when a `kept_hosts.tsv` names the run_uid.

**A consolidate that refuses one source does not stop the run**
(link#358). `schema_consolidate` loops past a source it refuses
(`dest_log_newer`, which one group can trigger, and the other checks
made before anything is copied) or fails on, in the copy or in the
replace, so the other sources’ groups are on the dispatcher. The driver
writes one outcome per source to `<TS>_consolidate.tsv`, and when every
source has one, carries on: the failed host keeps its finished groups (a
source is deleted from only after all of it copied), so `host_release`
keeps it, with `consolidate failed at stage <stage>` as the reason in
`kept_hosts.tsv`. Its bucket adds no finish signal and is classed **not
consolidated**, out of the recompute whatever the dispatcher’s log says:
a failed copy leaves the dispatcher’s rows, log rows included, as it
found them. The other hosts’ groups are recomputed and compared, and the
run exits non-zero. Only when the outcomes are missing for some source
(R died) does the driver exit right after consolidate, as before, with
the `--recompute-only` recovery printed.

Before the copy the driver writes `<TS>_consolidate_state.tsv` (`wsg`,
`workspace`, `state`, `run_uid`) with every source’s bucket `in_flight`,
and rewrites it once each source has an outcome (`ok`, or
`failed:<stage>`). A consolidate that dies mid-copy leaves the
`in_flight` rows, so the record never reads as “nothing failed”. A bare
`--recompute-only` names every group in a state other than `ok` and
keeps it out of the recompute, because nothing on the dispatcher says
whether its kept host was settled since; `--wsgs=` naming them is the
operator’s word that it was. No record means the run never reached
consolidate, so consolidate wrote nothing to the dispatcher.

Two things it does not do. It takes no lock, so do not run it while
another driver on the same schema can resume: a driver paused with
`kill -STOP`, as in \#347’s recovery, would run a second barrier-view
build and pool on the schema. And it does not close the log row a failed
attempt left open on the dispatcher. `study_area_verify.sql` prints a
NOTE for one that a later finished row of the same group and `run_uid`
supersedes, and fails only on one nothing supersedes (#361). Tests:
`tests/testthat/test-study_area_finish.R`, on a scratch schema.

### A runaway statement fails its group (link#371)

On 2026-10-23 OKAN sat 4 h in one statement (fresh’s near-river walk,
`CREATE TEMP TABLE pg_temp.frs_near_river_walk AS …`), and the cloud
hosts idled on it. The same statement on the same tables took 59 s
afterwards, so the stall was neither the SQL nor the data. Nothing
bounded a statement, and the operator found it in `pg_stat_activity`.
Now each modelling statement is bounded, and one that runs past the
bound fails its group like any other error, which the path above already
handles.

- **The bound:** `--statement-timeout=<minutes>`, default 30, 1 to 1440,
  with no unbounded mode. The driver sets it as
  `PGOPTIONS='-c statement_timeout=<N>min'` on **both** modelling legs:
  the local leg (after any `PGOPTIONS` the operator set) and the ssh
  command string (replacing the dispatcher’s, whose tuning is not the
  cloud hosts’). `LNK_STATEMENT_TIMEOUT_MIN=<N>` goes with it, and
  `wsg_run_one.R` refuses to model on a connection whose bound (from
  `pg_settings`, in ms; `SHOW` reads 60min as `1h`) is any other, so a
  leg that lost `PGOPTIONS` fails its first group rather than running
  unbound. This is the both-legs rule `LNK_GUARD_DOWNSTREAM` and
  `LNK_RUN_UID` follow. libpq reads `PGOPTIONS` at connect, so the bound
  reaches every connection of the run and nothing else. The 2026-10-23
  fix, `ALTER ROLE postgres SET statement_timeout`, reached every
  session on the host and had to be reset.
- **Why 30:** the longest group that finished on 2026-10-23 took 16.3
  min in total (SETN, then LNAR 13.8 and BULK 13.7;
  `fresh_default.log`), and no statement outlasts its group. Those are
  whole-group minutes from one run, and cloud hosts ran up to 2.9x the
  dispatcher’s time, so raise the bound when a top group is placed on a
  cloud host by hand. A bound too tight costs one re-model and a
  `--recompute-only`; no bound cost four hours on 2026-10-23.
- **The recompute is not given it.** `wsg_recompute_one.R` keeps its own
  `SET statement_timeout = 10 min` and `lock_timeout = 1 min` (§6). A
  session `SET` overrides `PGOPTIONS` either way, and the driver does
  not export it there.
- **What a host log shows:** each group prints
  `[wsg_run_one] <WSG> statement_timeout=30min`. A cancelled statement
  prints `[wsg_run_one] <WSG> TIMEOUT after 30min: <statement>`, the SQL
  taken from the stack in a calling handler (`.lnk_timeout_statement()`;
  fresh’s bare `dbExecute` leaves it out of the error), or from
  `.lnk_db_execute()`’s `Statement:` when a transaction re-threw it. The
  downstream guard’s queries run under the same handler. Then the usual
  `[WARN] … failed (continuing)`. The log row stays open with notes, as
  for any failed build.
- **What the summary shows:** the group is in the “no rows” (or “earlier
  or partial”) class, and under it `statement bound hit:` lists each
  such group with its statement (`run_timeouts`, read from the run_uid’s
  `<ts>_run_*.log`, matched mid-line and byte-wise). Recover as above:
  the printed re-model carries the bound the run’s groups reported (read
  from those logs, so a `--recompute-only` session prints it too), then
  `--recompute-only`. A group still timing out on a re-model is a real
  slow statement: re-model it with a larger `PGOPTIONS` bound by hand,
  and look at `pg_stat_activity` while it runs.
- **Exercising it:** `LNK_TEST_STALL_WSG=<WSG>` makes that group’s
  `wsg_run_one.R` run `SELECT pg_sleep(3600)` first. It crosses ssh only
  as a four-letter group code (`remote_leg_cmd`), and `wsg_run_one.R`
  refuses it when no bound is in effect. With `--statement-timeout=1`
  the group fails after a minute, and the run carries on. The banner
  prints a `TEST HOOK:` line whenever the variable is set. Evidence:
  `data-raw/logs/statement_timeout_371/`.

### Working schemas are dropped; `lnk_working_schemas()` lists what is left (link#525)

`wsg_run_one.R` models each group in `working_<wsg>` and passes
`cleanup_working = FALSE` (#206), so until \#531 every modelled group
left its working schema behind; with test and scoring schemas they
filled about 300 GB on 2026-11-26. Now `wsg_run_one.R` drops
`working_<wsg>` itself once
[`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md)
returns, which is after the run’s log row closes, so a failed drop (a
lock, a timeout) warns and cannot leave a persisted group’s row open for
coverage to read as failed. The drop prints
`dropped working_<wsg> in <s> s` after the `done in` line, outside the
clock the pre-run gate reads. `LNK_KEEP_WORKING=1`
(`study_area_run.sh --keep-working`, on both legs and named in the
decisions block) keeps it, for `breaks_diff.R` and `crossings_parity.R`,
which read a group’s working schema after a model.
`habitat_variants_build.R` keeps its focal schemas itself.

[`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md)
stamps each working schema with a comment,
`link <version>; created <UTC>; run <run_uid, else label>`, since
Postgres keeps no creation time for a schema.
`lnk_working_schemas(conn)` lists link-made schemas (`working*`, `zz*`,
`lnk_test*`, `test<n>*`, `score<n>_*`, `fresh_<n>_*` by default; never a
persist schema a shipped config names), largest first, with size and,
from the stamp or a scratch persist schema’s own `log`, the version,
time and run that made it. It drops nothing: the operator reads it and
decides.

**Build one group once at a time on one database.** Two builds of a
group share `working_<wsg>` whatever their configs or code, so the
second drops the first’s tables. Before reading or dropping a working
schema, read whose it is from its comment. The same holds for a
recompute:
[`lnk_access()`](https://newgraphenvironment.github.io/link/reference/lnk_access.md)
drops and rebuilds `zz_lnk_streams_<wsg>` in the persist schema, so a
measurement that calls it beside a live recompute of that group drops
the other’s table.

### A stalled statement leaves samples (link#487)

A bound tells a slow statement from a stuck one, and cancels it; a
cancelled backend can no longer be read. `frs_near_river_walk` stalled
on the dispatcher on four dates (2026-10-23, 10-25, 11-13, 11-14) and
each time the evidence went with the cancel. So each group is watched
while it runs.

- **What runs:** `wsg_run_one.R`, once its bound is checked, starts
  `data-raw/wsg_stall_sample.R` with `system2(wait = FALSE)`, passing
  its backend’s pid (`pg_backend_pid()`), its own R pid and the group.
  The sampler holds a second connection (`statement_timeout 10s`,
  `lock_timeout 5s`, `connect_timeout 10`, and no `application_name` of
  its own: it inherits `PGAPPNAME`, which the pre-run gate reads to
  leave a pick’s sessions out of its load count and to end them). Every
  60 s it checks the backend (`.lnk_stall_watch()`, `R/lnk_stall.R`), or
  more often: every half of N, and every half of the window from N to
  the bound (it is passed the bound), so a window longer than a few
  seconds gets at least one check, usually two (a check waits for the
  next 2 s parent poll).
- **What it records:** once the backend has been `active` on one
  statement for more than N minutes, each check writes one line per
  backend: the statement itself (`leader`), its parallel workers
  (`worker`, by `leader_pid`) and every session `pg_blocking_pids()`
  names for any of them (`blocker`, with `blocks_pid`). Columns:
  `sampled_utc`, `wsg`, `role`, `pid`, `leader_pid`, `blocks_pid`,
  `state`, `wait_event_type`, `wait_event`, `query_start`, `query`
  (first 200 characters, leader and blockers), the host’s
  `load1`/`load5`/`load15`, and `n_active` (active backends on the
  database, the sampler left out). A series shows whether the wait
  changed, e.g. a `Lock` wait that clears when consolidation ends.
  `pg_blocking_pids()` sees heavyweight locks only: an LWLock,
  buffer-pin or I/O wait shows in `wait_event` with no blocker row.
- **Where it goes:** to the group’s own stdout, as
  `[wsg_stall] <WSG>\t<fields>` lines (a header line first), so it lands
  in the host log on every host kind, including a cloud host that is
  burned after its leg. `run_stalls` (`study_area_finish.sh`) splits
  them into `$LOG_DIR/<ts>_stall_<WSG>.tsv` (`<ts>` the run_uid’s
  timestamp) in the summary, before the INCOMPLETE branch, and rewrites
  them on each call: a driver killed before `run_finish` splits nothing
  until a `--recompute-only`. The summary prints `stall samples: <file>`
  for every group that has one (a group can stall past N and still
  finish). A cancelled group prints
  `[wsg_run_one] <WSG> stall samples: the [wsg_stall] <WSG> lines above (<ts>_stall_<WSG>.tsv in a driver run)`
  on the line after its `TIMEOUT` line, only when the sampler wrote a
  row (it creates a marker file in the group’s R tempdir with its
  first); it cannot tell whether its output is a run log, so it names
  the lines first. The INCOMPLETE block prints `samples: <file>` under
  its statement. The sampler rewrites `[wsg_` and `__LNK_` inside a
  field, so a blocker’s query cannot read as a log marker.
- **Setting N:** unset, `wsg_run_one.R` takes 10 min, or half its
  connection’s bound when that is shorter, so every caller (the driver,
  the pre-run gate, a printed re-model) gets the same default.
  `study_area_run.sh --stall-sample-after=<min>` (1 to 1440) sets it,
  refused at or above `--statement-timeout` (it would never record) and
  under `--recompute-only`; it reaches both legs as
  `LNK_STALL_AFTER_MIN` (empty when not given; the both-legs rule,
  `REMOTE_LEG_VARS`). `wsg_run_one.R` turns the sampler off, with a
  line, when `LNK_STALL_AFTER_MIN` is not below the bound.
  `LNK_STALL_EVERY_S` (default 60, fractional minutes allowed in
  `LNK_STALL_AFTER_MIN`) is a test knob read on the local leg only.
- **It cannot fail the group.** It is another process; a bad setting, a
  missing script or a failed start prints
  `[wsg_run_one] <WSG> stall sampler off: <why>` and the group runs
  without it, and any error inside it prints one
  `[wsg_stall_error] <WSG>` line and ends it with exit 0.
- **It ends with its group.** It checks its parent’s pid every 2 s and
  the backend at each check, and returns when either is gone. That
  matters on a remote leg: the sampler holds the ssh channel’s stdout,
  and sshd keeps the session (so the leg’s accounting, consolidate and
  burn) open until it exits. Every blocking call inside it is bounded
  (connect 10 s, statements 10 s); `system2(wait = FALSE)` gives the
  parent no pid to kill, so a sampler hung outside those calls would
  hold the leg. `pgrep -fl wsg_stall_sample` finds one.
- **Cost:** one `load_all()` (or
  [`library(link)`](https://github.com/NewGraphEnvironment/link)) per
  group beside the group, and two catalogue queries a check.
- **Not recorded:** the statement’s plan. The walk reads its own
  session’s temp tables, so another session cannot `EXPLAIN` it;
  recording it needs code in fresh, left until the samples show whether
  a stall is a wait at all.
- **Reading one:** a `Lock` leader with a `blocker` row names the
  session and its statement; a leader with no wait (`wait_event` empty)
  and rising load is working; an `IO` or `LWLock` wait with no blocker
  is contention inside Postgres. Write the reading into \#487 and file
  the fix where it lives.
- **Exercising it:** `LNK_TEST_STALL_WSG=<WSG>` with
  `--statement-timeout=2 --stall-sample-after=1` (and
  `LNK_STALL_EVERY_S=15` in the driver’s environment for more rows)
  gives `PgSleep` rows. Evidence: `data-raw/logs/stall_sample_487/`.

### Where a run’s time went: `<TS>_phases.tsv` (link#375)

Every speed number before this was rebuilt by hand from log tables,
console logs and `date_end` columns. Now the driver writes one row per
phase per host as the phase ends (`data-raw/study_area_phases.sh`), so a
speed change is measured off a file, run after run (#377).

| column | holds |
|----|----|
| `run_uid` | the run’s uid; under `--recompute-only`, the uid of the run it finishes |
| `phase` | below |
| `host` | `dispatcher`, a cloud host workspace or a worker’s key (`worker1`, …); blank for a run-wide phase |
| `start_utc`, `end_utc` | ISO 8601, UTC |
| `minutes` | end − start, one decimal |
| `groups` | groups the phase covered; blank where it covers none |
| `status` | `ok`, `failed` (errored, or left groups out), `skipped` (blank times) |

- **The phases, in run order:**
  - `prep`, run-wide: driver start to dispatch. It holds `refresh`,
    every cloud host’s prep, both pre-flights and the bucket resolve.
  - `prep`, per cloud host: from the spin to the end of its own prep.
    `ok` needs exit 0 and the `=== READY` line the gate reads.
  - `refresh`: `snapshot_bcfp.sh` under `--refresh-primitives`;
    otherwise skipped.
  - `backup`, run-wide: the run’s one `pg_dump` of the persist schema,
    in the background through spin and prep (link#369). No row on a
    dispatcher-only run.
  - `model`, per host: the leg, written by the leg’s own subshell when
    its loop ends. The status is the session’s exit, which is 0 even
    when every group failed (each group soft-fails); `account` says
    whether the hosts finished.
  - `account`, per host: completeness from each database, a cloud host’s
    as soon as its leg ends, the dispatcher’s after every leg. `failed`
    when the host did not account for its bucket.
  - `consolidate`, per remote host: its copy and the release that reads
    it again, as soon as its leg ends (link#369); for a worker, also the
    drop of its partial groups (link#376). `failed` when it copied
    nothing or its consolidate failed; skipped with no remote hosts.
  - `burn`, per cloud host: the burn right after its release, not the
    EXIT trap’s. `failed` when the host was free to burn and is still
    up. A held host is the kept-hosts report’s to name. A worker’s row
    is always `skipped`.
  - `coverage`: `failed` when a run group has no rows from this run.
  - `views`: the log-table step and `barriers_views_build.R`.
  - `recompute`: the pool, ordering and judge included; skipped when
    `views` failed. Its group count includes the outside readers it
    recomputed (link#274).
  - `compare`.
  - The tail is skipped when no group has rows.
- **Rows overlap, so never sum them.** The run-wide `prep` holds
  `refresh`, `backup` and every cloud host’s prep, the model legs run
  side by side, and a cloud host’s consolidate overlaps the legs still
  modelling. The summary prints the **critical path**, which is the
  first start to the last end, the longest model leg, and the
  **consolidate tail**: how far the last consolidate ran past the last
  model leg’s end, 0 when every copy overlapped a leg still modelling.
- **A row per tracker cell.** “Longest leg” is the longest `model` row.
  “Consolidate on the critical path” is the summary’s consolidate tail
  (before link#369 it was the one `consolidate` row, which waited on
  every leg). “Recompute” is the `recompute` row. “Critical path” is the
  summary’s line. The phases.tsv sits beside the run’s other `<TS>_*`
  logs.
- **A run that dies** keeps the rows it finished. The EXIT trap closes
  the phase it died in as `failed` and prints the table once. A kill
  does not stop a running leg, so that leg later writes its own row too.
  For one phase, host and start, the later row is the leg’s real end.
  Each leg’s wrapper is a subshell of the driver and carries its command
  line, so `pkill -f study_area_run` kills the wrappers as well. Their
  legs (`wsg_run_one.R`, the ssh session) run on, but write no later
  row. A phase a leg had already closed is not closed again. The file
  has every phase only on a run that reached its summary: a coverage
  FATAL, for one, leaves no tail rows.
- **`--recompute-only` writes its own `<its TS>_phases.tsv`**, with a
  `prep` row for its preamble and then the tail. Its critical path
  covers that pass only. A path running from the original run through a
  hand re-model hours later would mean nothing.
- **`--preflight-only` writes no file.**
- **Times come from one `date -u` call each, which prints both ISO and
  epoch.** `date` is GNU on some hosts and BSD on others, so nothing
  parses a date with it, and the report parses ISO in perl. A `date`
  that fails costs only that row’s times.

### Each cloud host is consolidated when its own leg ends (link#369)

Until \#369 the driver waited for every leg, consolidated every cloud
host in one `schema_consolidate()` call and then burned them, so a cloud
host that finished early sat idle and billed, holding the only copy of
its groups: about 3 host-hours on 2026-10-17 and about 20 on 2026-10-23.
Now `legs_wait` (`data-raw/study_area_legs.sh`) takes the legs in the
order they end, and for each cloud host accounts it, consolidates that
one source, releases it and burns it while the other legs keep
modelling. `--keep-cyphers` consolidates each host the same way and
burns none.

- **One consolidate at a time, in the main shell**, in the order the
  legs end: the hold, burn and outcome maps live there. `CONSOLIDATING`
  names the host being copied, so a driver killed mid-copy reads that
  host as unsettled and the others as their own state says. `wait -n -p`
  (bash ≥ 5.1, the driver’s floor since \#369) returns an
  already-returned job again, so each pid leaves the pending list once
  returned.
- **A bucket that overlaps the dispatcher’s waits for the dispatcher
  leg.** Closure mode only warns on an overlap, and copying a group the
  dispatcher is still writing would race its delete and insert. Exact
  mode refuses overlaps.
- **A burn mid-run considers only hosts whose leg has ended**
  (`burn_cyphers ended`), so `<TS>_kept_hosts.tsv` and its banner never
  list a host still modelling. The EXIT trap considers every host.
- **A consolidate that ends with no outcome for its host** (R died, or
  failed after recording `ok`) keeps the host held, leaves its groups
  `in_flight` in `<TS>_consolidate_state.tsv` and out of the recompute,
  and the run carries on and exits non-zero. Before \#369 that exited
  the run, which would now leave the other legs running unwatched. The
  host is not passed to `host_release`: a consolidate that died after
  its source cleanup leaves nothing there, and release would then burn
  it.
- **Per-host records:** `<TS>_consolidate_<ws>.log` and `.tsv` (one
  outcome row); `<TS>_consolidate_state.tsv` gains `state_utc`, the time
  each host’s state was written, and a host not yet consolidated has no
  rows. A `--recompute-only` reads either header.
- **Beside a dispatcher that is writing.** Three things changed so a
  copy and the dispatcher’s modelling can share the persist tables:
  - `CREATE INDEX IF NOT EXISTS` and
    `ALTER TABLE … ADD COLUMN IF NOT EXISTS` lock their table before
    finding the work done (both block behind a `COPY`’s ROW EXCLUSIVE;
    the `ALTER` also behind `pg_dump`’s ACCESS SHARE), and
    [`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md)
    issued them for every group. Existing indexes and columns are now
    read from the catalog first and not re-issued.
  - `schema_consolidate()` judges a copy on the rows it staged, not on
    the tables, which move with the dispatcher’s own per-group replace.
  - It refuses a source before anything is copied when the destination
    lacks one of link’s core persist tables (`streams`, `barriers`, …; a
    missing habitat table is still only a note: `dest_missing_tables`):
    into an uninitialised schema it would copy only the log tables,
    report success and delete the host’s log rows. The driver
    initialises the dispatcher’s persist before dispatch so this does
    not arise.
  - `pscis` is a core table from 0.96.0 (#529;
    `consolidate_persist_core` and `_HOSTS_PERSIST_CORE`, held equal by
    a test). A source initialised before it has none: consolidate skips
    the table with its NOTE and copies the rest, so the destination’s
    placement rows for those groups stay from an earlier build beside a
    replaced `barriers`. A driver run cannot reach it (every host is
    prepared at one commit), and a destination initialised before it
    refuses a newer source; run
    [`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md)
    on a persist schema that takes a consolidate outside a driver run.
  - A dispatcher group reads a cloud host group either as it was or as
    it is now, never some tables of each within one statement: the
    replace is one transaction. Which of the two it reads depends on
    timing, and so do the downstream guard’s warnings and
    `log.wsg_upstream`; the recompute settles access, mapping code and
    the gated flags whatever it read.
  - That transaction holds its locks from its first table to its last,
    so a dispatcher statement that needs a stronger one waits for it.
    The log tables, which every group writes, are replaced last.
- **The backup is taken once, before any leg writes.** It used to be
  taken inside the one consolidate, after the dispatcher had rebuilt its
  groups, so \#354 could restore only log rows from it. Now the driver
  initialises the dispatcher’s persist, then dumps it
  (`schema_consolidate_backup()`, which stops when `pg_dump` fails) in
  the background through spin and prep, and dispatches no leg until it
  has succeeded; a failure exits before any host is held, so the trap
  burns them. A running `pg_dump` beside the dispatcher would stall each
  group’s log-table `ALTER` for the whole dump (7.6 min for
  `fresh_default`‘s 241 groups, 2026-10-24). Its use is the earlier
  builds’ log history (#354) and a rollback of the whole schema to
  before the run: the recompute rebuilds access and mapping code, not
  the persisted groups. Dispatcher-only runs take none, as before. The
  dump goes to a private folder,
  `${XDG_STATE_HOME:-~/.local/state}/link/backup/`, as
  `<schema>_pre_run_<run stamp>.dump`. A run that ends well renames its
  own to `<schema>_pre_run.dump`, over the last good run’s
  (`run_backup_keep`); one that does not keeps both, because its own is
  what undoes it, and a `--recompute-only` over all of its groups that
  then finishes it does the rename, where this checkout holds the run’s
  `run_wsgs.tsv` to tell that by.

### A group is recomputed once what it reads has landed (link#374)

Until \#374 the recompute ran after the last leg and the last
consolidate: 110 min of `-j8` on the critical path on 2026-10-23. Now
`recompute_scheduler` (`data-raw/study_area_recompute.sh`) runs in the
background beside the legs and starts each group’s `wsg_recompute_one.R`
as soon as the group, and every group it reads, has **landed** on the
dispatcher. `--recompute-at-end` keeps the old behaviour;
`--recompute-only` is unchanged. Both of those compute the same
dependency map too, for the groups outside the run (link#274), but wait
on it only at the end.

- **What a group reads.** Its own rows, and the `barriers` and
  `barrier_overrides` rows of every group holding one on its downstream
  path: the persist schema’s views read every group’s rows, by position,
  not by group. A watershed group is not one drainage, so the outlet
  closure (`frs_wsg_drainage()`) misses readers in 150 of 241 groups;
  and gradient barriers are found along the whole of every line a group
  touches, and one is held by the group owning its segment or, where
  that group would never hold it, by another that scans the line (§5,
  “One holder per position”), so a group that owns no segment of the
  path can still hold a row on it (builds before link#479 persisted
  every scanner’s copy). `data-raw/recompute_deps.R` writes the **line**
  rule, complete by construction: every group touching any line whose
  code is an ancestor of, or equal to, one of the group’s codes (FWA
  only, about 80 s, in the background through spin and prep; no leg is
  dispatched without it). FWA’s unassigned `999…` codes are left out on
  both sides.
- **Landed.** A dispatcher group: its newest `log` row is the run’s and
  closed (`date_end` is written last). A remote group: its host’s row in
  `<TS>_consolidate_state.tsv` is `ok`, written once the consolidate has
  ended. There is no row before it starts, and while it runs
  `in_flight`, which may be before or after the group’s rows were
  swapped in. A SKIP, or a group outside the run, has landed. A group on
  two hosts lands when both have landed it. **Readiness fails closed:**
  an early recompute that reads too little cannot be undone (the habitat
  gate only clears flags), so a failed poll, an unreadable file or a row
  of another run starts nothing.
- **Before the legs:** the persist init (every run now, not only with
  remote hosts), the log tables and the barrier views, before the backup
  (its `pg_dump` would make the view build wait). A view rebuild later
  would take an exclusive lock under running jobs, so the end of the run
  does not rebuild them. Each dispatcher group’s
  [`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md)
  replaces `streams_habitat_long_vw` only when its definition changed,
  for the same reason.
- **The end.** After coverage, `run_finish` writes the final set
  (`<TS>_recompute_final`): the groups found finished. The scheduler
  starts every one not yet started, ready or not (every leg and
  consolidate is over, and a group reading a failed group is recomputed
  as the pool always did), drains, and returns; it looks for the final
  set every second, not every poll. A scheduler that died leaves the
  groups it did not start to the old pool, after waiting for any job it
  left running (each launch records its pid).
  `<TS>_recompute_launched.tsv` records each start, `early` or `final`.
- **The audit** (`data-raw/recompute_audit.R`): no group started before
  a group it reads had landed, each comparison on one clock. A
  dispatcher dependency’s `log.date_end` is compared with the group’s
  earliest `log_recompute.date_start` (both the database’s). A remote
  dependency’s consolidate `state_utc` is compared with the group’s
  launch in `RC_DIR/launched.tsv` (both the driver’s; the database runs
  in a VM whose clock can drift). `EARLY` (exit 1) fails the run with
  its own remedy: re-model those groups, then recompute them, because
  the gate may have cleared habitat for good. A start or landing it
  cannot prove (exit 2) fails the run too, never passes: a missing value
  is safe only where nothing ran, or the fallback pool ran it after
  every landing. So `LNK_LOG=0` (which skips `log_recompute`) is refused
  in early mode.
- **Stopping.** The EXIT trap touches `<TS>_recompute_stop`: nothing new
  starts, running jobs finish, as a killed pool’s always did. A
  scheduler whose driver is gone (SIGKILL) stops the same way.
- **Width.** One width, `--recompute-jobs`, while the legs run and
  after. A full-width recompute roughly doubles the dispatcher’s
  modelling time, and full width is still best: replayed on 2026-10-23
  without its stalls, it ends the recompute 36.7 min sooner, against
  22.2 at width 4 and 11.1 at none. Evidence:
  `data-raw/logs/recompute_early_374/`.

### One holder per position, and the owner rule (link#386)

From 0.93.0 each gradient position is persisted once, by its owner or,
where the owner would never hold it, by another group that scans the
line (none on `fresh_default` needs that), with controls applied by
position, and overrides and evidence sit beside the barrier their group
holds (§5). So the owner rule of `data-raw/recompute_deps.R` is complete
for a schema built wholly at 0.93.0 or later; the scheduler stays on the
line rule until a provincial run has rebuilt every group.
`study_area_verify.sql` judges the run’s groups built at
`-v holder_from` (default `0.93.0`) or later, and prints how many it
judged: no gradient position held by two judged groups, and no override
or evidence row of a judged group without a natural barrier of its own
within 1 m. Negative cases 6m to 6o (`HOLDER_FROM=0.0.0` for a proof
build made before the release). The holder equals the owner is proved in
the unit tests and the diff script, which read FWA; the verify file does
not.

### Groups outside a partial run (link#274)

A run rebuilds its groups’ barrier rows. A group the schema holds
**outside** the run whose walk reads one of them (line rule, above)
keeps `streams_access`, `streams_mapping_code` and settled habitat
computed against the old rows. A full run has none: every group is in
it. After coverage, `run_finish` calls `recompute_readers`
(`data-raw/study_area_recompute.sh`), which runs
`data-raw/recompute_readers_check.R` (functions in
`data-raw/recompute_readers.R`) and writes `<TS>_outside_readers.tsv`
(`wsg class reason reads`):

| class | when | what happens |
|----|----|----|
| `recompute` | every test below passes | joins the recompute: the pool, the early scheduler’s final set and the judge all read the union; the compare does not (`CMP_WSGS`) |
| `waiting` | it reads a run group coverage did not find finished | named; the `--recompute-only` after that group’s re-model takes it up |
| `refused` | any test fails, each one named | named, with the re-model |
| `unchecked` | the check could not run, or its table is missing or malformed | the map’s candidates, named; never read as “no readers” |

- **The run** for “outside”: its rebuilt groups, every row of
  `run_wsgs.tsv` (SKIPs too) and every group with a `log` row of the
  run_uid, so a `--wsgs=` leftover is never a reader.
- **The tests**, on the reader’s newest `log` row: closed; the
  `config_hash`, `fresh_sha`, `fresh_version`, `crate_version` (crate
  shapes the overlay the gate keeps) and `fwapg_sha` that
  [`lnk_stamp()`](https://newgraphenvironment.github.io/link/reference/lnk_stamp.md)
  gives now under the recompute’s own environment; `link_dirty` and
  `fresh_dirty` FALSE; a `link_sha` git resolves, with no difference to
  the working tree in `R/`, `inst/extdata/`, `DESCRIPTION`, `NAMESPACE`,
  `wsg_recompute_one.R`, `barriers_views_build.R`, `study_area_run.sh`
  or `study_area_finish.sh` (`READERS_PATHS`); and the error-mode
  downstream check the recompute ends with would pass (asked first with
  `on_fail = "warn"`, because it fails after the group is rewritten).
  Every reader is refused when the run’s own rows carry another config
  hash, the dispatcher tree has uncommitted files on that path, the
  fresh it would run is dirty or unknown, or its sha is a
  `FRESH_GIT_SHA` pin the installed fresh’s `RemoteSha` does not confirm
  (`--recompute-only` runs no pre-flight, which tests the pin
  otherwise). Anything unknown refuses: a recompute that reads wrongly
  cannot be undone.
- **One hop.** A recompute writes its own group’s access, habitat and
  mapping codes, never barrier rows, so a reader’s readers read nothing
  that moved.
- **Not the exit status.** Named readers are a WARN in the summary; the
  run did what it was asked for its own groups. A reader whose recompute
  fails does fail the run, as any recompute failure does. A recomputed
  reader that lifted segments the gate had cleared is named
  (`log_recompute.habitat_gate_lifted`); `study_area_verify.sql` reports
  it as a WARNING where it raises for the run’s own groups.
- **The remedy** printed for refused, unchecked and lifted readers:
  leave them to the next full run, or re-model each under the run_uid
  (`LNK_HABITAT_GATE=0 LNK_GUARD_DOWNSTREAM=warn`), which makes it a run
  group, then `--recompute-only`; its own readers are named on that
  pass.
- **What it means today.** Every local schema was built before `R/` last
  changed (`fresh_default` at 0.78.2), so every reader there is refused.
  After the next provincial run, a partial run at that run’s commit
  recomputes its readers. Measured: a six-group North Thompson run has
  65 readers by the line rule (every Fraser group reads LFRA), the
  34-group field scope 78. Evidence:
  `data-raw/logs/partial_readers_274/`.

### Which host may be burned (link#347)

The count used to be `[wsg_run_one] … done` lines, anchored at line
start. R writes warnings into the same stream, and one flushed without a
newline put the marker mid-line
(`… :[wsg_run_one] FIRE done in 4.6 min`), so run
`20261017_004619-3f4c713b` hid 18 finished groups, consolidated only
what it counted, and would have burned the hosts holding the rest. The
rules now, all in `data-raw/study_area_hosts.sh`:

- **The database counts, the log only adds.** consolidate takes database
  ∪ log `done`. The log cannot be the count (mid-line markers), and the
  database alone can undercount: `.lnk_log_run_finish()` is a soft
  UPDATE after persist, and a lost `LNK_RUN_UID` leaves every row’s
  `run_uid` NULL. Both probes are framed by sentinels, because ssh can
  exit 0 whatever the remote command did; no sentinels means
  **unknown**, never “nothing”.
- **A cloud host is held from dispatch.** It is released only when its
  dispatch session exited 0 and, **after** consolidate, its database
  holds no **finished** group: one with `<persist>.streams` rows left
  that this run finished there by any signal (database, log `done`, or
  `streams_mapping_code` rows, which within a run only the final persist
  writes). `schema_consolidate` deletes what it copied from the source,
  so what is left was not consolidated: measured, not assumed. A group
  with `streams` rows and no other signal is **partial** (it failed
  after the pre-persist, `R/lnk_pipeline_run.R:240`); it does not hold
  the host and is never consolidated.
- **Provenance and settledness are checked, not assumed.** A cloud host
  spins from a warm image and `lnk_persist_init` keeps rows, so before
  dispatch the driver records which of each bucket already have
  `streams` or `streams_mapping_code` rows (`host_baseline`); their
  mapping-code rows are not this run’s, and such a group with no finish
  signal of this run is `groups_unknown`, never partial. With no
  baseline, mapping-code rows count as `groups_unknown` too. Unknown
  groups hold the host and are never recovered. After dispatch the
  driver writes to a cloud host in exactly two ways, the dispatch ssh
  session and `schema_consolidate` (which copies, then deletes from the
  source). A killed driver runs its EXIT trap while either keeps going,
  so a host is **unsettled** unless its session ended 0 (`legs_wait` and
  `host_wait` record the status only once `wait` returns) and
  consolidate is not in flight against it (`CONSOLIDATING` names the
  host being copied, link#369). An unsettled host’s groups are “not
  finished when probed”, never “partial”, and the record says to
  re-measure. A report from the trap reads the host’s log row and run
  log itself when accounting never ran.
- **A held host is kept on every exit path**, abort included, and so is
  a host whose burn did not complete. Each is a row in
  `<TS>_kept_hosts.tsv` (reason, run_uid, schema, groups, whether those
  groups were measured, the command that prints its address, the command
  that burns it), the banner prints from the EXIT trap, and the run
  exits non-zero. `--keep-cyphers` alone is not a failure; a host it
  keeps that is also held for cause is.
- **A host whose database did not answer is left out of consolidate**:
  the same route would fail there and take the other hosts’ consolidate
  with it.
- **Pre-flight fails on a cloud host already up in this run’s
  workspaces**: that is most likely a host an earlier run kept, and
  `cypher_up` would adopt it. Others warn, except the long-lived default
  `cypher`.

To recover a kept host: run its `ip_command` (a worker’s is the
`--workers=` target the operator gave), consolidate its `groups` with
`schema_consolidate(schema = <schema>, sources = list(list(host = "cypher@<ip>", via = "docker", bucket = c(...))))`
(a worker: `host = "<its target>"`), then run its `burn_command` (a
worker has none). **Only `groups`, never `groups_partial` or
`groups_unknown`, and only where `groups_measured` is `yes`**: `groups`
is then the finished work still on the host. `unsettled` means wait
until nothing runs there and re-measure. `schema_consolidate` replaces
its bucket’s rows on the dispatcher with what the host holds, so
consolidating a group the host holds only in part loses the dispatcher’s
copy of its persist rows (its log rows survive, link#354). Where both
sides have a `log` table, consolidate refuses a source outright
(`stage = "dest_log_newer"`, nothing deleted) when a group has a log row
on the dispatcher and the source’s newest is older or absent: the
persist tables carry no run id, so that newest row is what says which
build they hold. So a group the host no longer holds at all (already
consolidated, then deleted from the source, log rows included) is
refused rather than lost, and a group re-run on the dispatcher during
recovery is never overwritten by the kept host’s older build. A group
with persist rows but **no** log row on the dispatcher (built before the
log tables, link#127: 59 of `fresh`’s 98 groups, 0 in `fresh_default`,
2026-10-17) is not protected: it is deleted and, if the host no longer
holds it, not replaced. Where it says `no`, find out what is left first.
If the run’s recompute ran, it ran without the kept groups: recompute
each one and each run group that reads it (`wsg_recompute_one.R`): the
`wsg` of each row of `<TS>_recompute_deps.tsv` whose `dep` is a kept
group, which is wider than “upstream of it”, because a group reads every
line on its path whole (link#374); without that file, every group of the
run. A group the line rule added (`<TS>_line_added.tsv`) is recomputed
with `--recompute-only --wsgs=`, which gives it its narrow check, never
with a bare `wsg_recompute_one.R`, which gives it the full one
(link#546). If it did not run (no run group had rows from this run),
recompute every group of the run; the banner says which. A host whose
consolidate recorded no outcome keeps its groups `in_flight` and out of
the recompute (link#369): check what reached the dispatcher before
consolidating them again. A missing `<schema>.streams` or
`streams_mapping_code` on a host reads as unknown, not empty: every
dispatched cloud host has both. Tests:
`tests/testthat/test-study_area_hosts.R` runs the lib in bash with
stubbed ssh, psql, tofu and doctl, and
`tests/testthat/test-study_area_legs.R` runs `legs_wait` over real
background legs of different lengths with a stub consolidate.

### Persistent workers (link#376)

A third kind of host: a machine that already exists and stays up,
reached over ssh, which the driver neither spins nor burns.
`--workers=<ssh target>,...`, one `--focal=` list per worker after the
dispatcher’s and before the cloud hosts’
(`study_area_buckets.R --workers=N` prints them in that order). Each is
keyed `worker1..N` in the order given, and the key is all a log,
`phases.tsv` or `kept_hosts.tsv` records: the target is the operator’s
infrastructure, and `remote_redact_targets` replaces it with `<workerN>`
in the run’s logs.

- **What it must be.** A target of `A-Z a-z 0-9 . _ @ -`, not starting
  with `-` (an ssh option), not `local` (the hosts lib’s name for the
  dispatcher’s database), given once. Before any spend it must answer
  over ssh and hold its own database:
  `pg_control_system().system_identifier` differs from the dispatcher’s
  and every other worker’s. A worker on the dispatcher’s own database
  would model into the dispatcher’s persist, and consolidate refuses
  such a source. Once the buckets resolve, its schema must hold no
  `streams` or `streams_mapping_code` rows for a group of its bucket.
  The driver only reads them: they may be that machine’s own builds, so
  remove them deliberately or give the run another `--schema=`.
  `--preflight-only --workers=` runs the reach and identity checks.
- **Prep** is `data-raw/worker_prep.sh`, piped over ssh, so no older
  copy is left on a machine that stays up. It owns one clone,
  `~/Projects/repo/link_worker`, cloned on first use and reset to
  `origin/<run branch>` every prep, and never touches the worker’s own
  checkout. link runs from it by load_all, so the link installed there
  for every other session is never replaced. It installs nothing,
  reloads no primitives or discharge and recreates no table: fresh is
  asserted, the config’s discharge (and wet load, which must be the
  dispatcher’s) is checked, and
  [`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md)
  runs without `force_recreate`. Vintage and parity are the host
  pre-flight’s, as for a cloud host.
- **What the worker sets for R is refused.** R reads `~/.Renviron` after
  the environment, so a line there beats anything the driver exports
  (measured 2026-10-24), and an empty export does not clear it. Prep
  refuses every variable the leg exports (`REMOTE_LEG_VARS`, held to
  `remote_leg_cmd`’s exports by a test), every `LNK_*` (all link reads;
  `LNK_HOST_ALIAS`, which only names the host, excepted), and the pins
  `LINK_GIT_SHA`, `LINK_GIT_DIRTY`, `FWAPG_GIT_SHA` and `PGOPTIONS`. A
  `FRESH_GIT_SHA` must be the installed fresh’s `RemoteSha`, and
  `FRESH_GIT_DIRTY` may only be `false` beside it. Under load_all link’s
  sha comes from the clone’s git. `--auto-install` on a worker installs
  fresh at DESCRIPTION’s `Remotes:` pin and re-checks once; it refuses
  while a `FRESH_GIT_SHA` pin is set, which would outlive the install.
- **`scripts/update_hosts.sh` installs the fresh DESCRIPTION pins
  (link#269).** It reads `NewGraphEnvironment/fresh@<tag>` from
  `Remotes:`, resolves the tag to its commit once, and refuses when
  fresh is unpinned rather than fall back to fresh’s main, which could
  put one host on a fresh no other installs (the pre-flight then refuses
  the run). link, which nothing pins, goes on at main’s head. It
  installs with pak, which writes `RemoteSha`; it checks that
  `RemoteSha` is the resolved commit and then removes any
  `FRESH_GIT_SHA` / `FRESH_GIT_DIRTY` pin from `~/.Renviron`, which
  would outrank it. On `cypher` (pak’s libpath bug, r-lib/pak#658), and
  anywhere under `--tarball`, it keeps the tarball install and pins the
  commit in `~/.Renviron`. The host it runs on (`LNK_HOST_ALIAS`, else
  `hostname -s`) is installed locally, never over ssh to itself.
  `--dry-run` prints the refs and each host’s plan. A host whose GitHub
  token is refused (the worker, \#439) cannot pak-install: rotate the
  token, or use `--tarball`.
- **Primitives and fresh are the operator’s to bring current, once,**
  because both are shared with the machine’s other sessions. Measured on
  the first worker (2026-10-25): fresh by `--auto-install` (or
  `worker_prep.sh`’s `install-fresh` stage), and the snapshot by
  `bash -lc 'cd ~/Projects/repo/link_worker/data-raw && export PGUSER=postgres PGPASSWORD=postgres PGHOST=localhost PGPORT=5432 PGDATABASE=fwapg SNAPSHOT_BCFP_CONN=caller LNK_LOAD=loadall && bash snapshot_bcfp.sh --with-bcfp-views --force'`
  over ssh. A login shell, because a non-interactive ssh command on
  macOS gets PATH `/usr/local/bin:/usr/bin:/bin`, without `psql`,
  `ogr2ogr` or `bcdata`. The leg itself needs only `Rscript`, `git` and
  `docker`, which resolve there. Evidence: `data-raw/logs/worker_376/`.
- **The leg** is a cloud host’s (`remote_leg_cmd`, the same exports),
  run from the clone with `LNK_LOAD=loadall`. Before each group it
  checks the clone’s HEAD against the run’s commit, and runs no group
  once it has moved (a second run’s prep, a hand `git checkout`): each
  group loads the code afresh.
- **After its leg:** account, consolidate and release, as for a cloud
  host (`host_finish_leg`). Then no burn: consolidate already deleted
  what it copied, and a released worker’s partial groups (failed builds
  whose pre-persist left rows, `HOST_PARTIAL`) are dropped from its
  persist tables (`host_drop_partials`), so the next run’s prior-rows
  check finds it clean. Their log rows stay, because the open row is the
  only record of the failure. The drop runs only on a settled worker
  whose rows before dispatch were known and empty, never on
  unknown-provenance groups. A drop that does not finish leaves rows,
  and the next run refuses the worker: it fails closed.
- **A worker’s consolidate runs at the speed of its path from the
  dispatcher.** Workers are reached by their ssh target, which on the
  tailnet may go through a relay; cloud hosts are reached at their
  droplets’ public addresses. Mid-copy in \#441’s run the dispatcher
  reached the worker `via DERP(sea)` (one `tailscale ping`: direct
  connection not established), and the worker’s `barriers` and `streams`
  copied at about 550 and 870 kB/s, 47.6 min against about 13 for each
  cloud host’s 48; about two hours later the same probe went direct
  (`research/study_area_run.md`). The path can change between runs, so
  check `tailscale ping <worker>` just before launch, and pack less onto
  a relayed worker or put it first to finish.
- **Consolidate and the drop touch link’s tables only**
  (`consolidate_link_tables()`: the persist tables and the log tables).
  A persist schema can hold others: in `fresh` the snapshot primitives
  (`modelled_stream_crossings`) and the bcfp reference
  (`streams_vw_bcfp`, `crossings_vw_bcfp`) carry `watershed_group_code`
  too. Before link#376 consolidate copied them as well, putting a
  source’s primitive rows over the dispatcher’s for its bucket, and step
  5 deleted them from the source: harmless on a cloud host about to be
  burned, not on a worker.
- **Redaction** covers the target, the host part of `user@host`, the
  HostName ssh resolves an alias to (`ssh -G`), and the name the worker
  gives itself (`=== host` from prep, which its stamp row carries),
  including right after `<user>@` (ssh’s failure line). A held worker’s
  leg can write ssh’s closing lines after the trap redacted its log:
  redact it again before committing. Only the driver’s own `<TS>_*` logs
  are covered: a launcher’s saved stdout (`run.log`) still holds
  addresses, so redact it by hand before committing it.
- **Held, it is kept and reported** like a cloud host, with no droplet,
  address or burn command, also on a run with no cloud hosts
  (`WORKERS_UP`). `--keep-cyphers` keeps cloud hosts only.
- **Speed.** A worker’s speed is learned like any host’s once it has run
  under a name passed in `--host-names` (“Learned host speeds”, below);
  until then it takes the median of the learned state. To set one by
  hand, measure its minutes per group against the dispatcher’s on the
  same mid-size groups, by host (read `<schema>.log` by `host`;
  `--minutes-schema`’s newest row per group mixes hosts, and small
  groups are dominated by per-group overhead), and pass `--host-speeds`.

### A remote status is what the remote shell prints (link#376)

Some ssh servers exit 0 whatever the remote command returned; Tailscale
SSH to macOS does. So no exit status the driver acts on is read from
`ssh`. ssh’s own non-zero status (it could not connect, or the link
dropped) still wins, and the rule holds for cloud hosts too, which loses
nothing.

| call | verdict from |
|----|----|
| stamp, vintage, auto-install, reachability (`remote_run`, `data-raw/study_area_remote.sh`) | `__LNK_RC__=<n>` printed after the command, run in a subshell so an `exit` still reaches it; none printed is 255 |
| the modelling leg (`remote_leg_cmd`, `remote_leg_status`) | `__LNK_LEG_END__`, printed after the loop inside the braces its `cd` guards, matched anywhere on a line; absent, the leg failed and the host is not released |
| every consolidate call (`consolidate_remote()`, `schema_consolidate.R`) | the same trailer on stderr, captured per call, so it stays out of a COPY’s data on stdout |
| a persist table’s copy | psql’s `COPY n` must equal the lines sent, or the table is not copied and its source rows stay |
| database probes, prior rows, identity, partial drop (`.hosts_psql`) | `__LNK_BEGIN__` / `__LNK_END__` framing, as since link#347 |

Before link#376 a COPY that died part-way on such a host loaded its
partial file, and with the bucket’s rows still rising, consolidate
deleted the source. The bucket total cannot see one table landing short
while the others land, which is why the per-table count exists.

### Host buckets are derived, not chosen

`data-raw/study_area_buckets.R` partitions the focal set into
drainage-independent components by union-find over per-WSG
`frs_wsg_drainage()` closures, then LPT-packs the components onto hosts
and writes `research/study_areas.md`. Overlapping closures would make
consolidate last-writer-wins on the shared WSGs, so the script
**asserts** disjointness. Never partition by `wscode_ltree` root — see
§8b.

**The atom can be a single group (link#361).** The component rule was
written for access at model time. Since link#175 the post-consolidate
recompute settles access, mapping code and (link#349) the gated habitat
flags from every group’s persisted barriers, and the driver models both
legs with `LNK_GUARD_DOWNSTREAM=warn` and `LNK_HABITAT_GATE=0`. The
split test of 2026-10-23 modelled the Peace’s 26 groups on two hosts in
the worst order and found nothing the order can reach that differs from
the one-host build (`data-raw/logs/provincial_361/split_verdict.md`: the
55 of 442 differing digests are cross-host arithmetic of at most 3.7e-9
m and the test’s own 26-group scope). So
`study_area_buckets.R --atom=group` packs single modelable groups, which
lets modelling finish before the largest component would (the Fraser:
205 of 873 host-minutes on the 2026-10-17 minutes, 231 of 1,077 on
2026-10-23’s), and prints the makespan under both atoms. Its `--focal=`
strings are each host’s exact list in the global downstream-first order,
and the run takes them with `study_area_run.sh --buckets-exact`
(`study_area_wsgs.R --exact`: no closure expansion, the species filter
only, order kept). In exact mode an overlap between hosts’ lists is
fatal, the banner says `buckets: exact`, and `<TS>_run_wsgs.tsv` carries
`bucket_mode`. Closure mode also adds the groups one level of the line
rule names for the closure groups, each to one host (link#546, §8c);
exact mode adds none, so an exact list must hold them or run into a
schema that does. Keep component atoms when fewer guard warnings at open
matter more than minutes; at four hosts the two atoms tie on this run’s
minutes, and group atoms pay from five hosts on. Two cautions from the
test: a build is byte-identical on one host and differs by up to 3.7e-9
m across architectures, so “identical across hosts” is a digest after
rounding; and a recompute over a subset of groups differs from the full
one wherever a group holds lines coded to another basin or with barriers
below it in a group outside the subset (NATR’s two Fraser-coded
segments; TOOD’s two with barriers below them in FROG, LKEC, UKEC and
ULRD).

### After the run: republish the export (link#465)

A one-group run elsewhere reads the downstream groups’ barriers from the
habitat export (§6d), so the export follows each provincial run, not a
clock. The run summary prints the three commands after a complete
modelled run (seed the root from the bucket, BUILD for the run’s config
and schema, PUBLISH); nothing is published without the operator. After
an incomplete run it says not to republish: models run with
`LNK_HABITAT_GATE=0`, so habitat is settled only by the recompute, and
the export would publish unsettled flags. Before the next provincial
run, re-snapshot every host’s primitives (`snapshot_bcfp.sh --force`) so
its builds carry CABD’s and PSCIS’s content md5 and the export can
snapshot them.

### Learned host speeds (link#259, folding in \#163)

`study_area_buckets.R` predicts each host’s model leg as the sum of its
groups’ weights over its speed. Measured minutes (`--minutes-schema=`)
are the weight a provincial run packs on: scored out of sample on
2026-10-23, they set each leg’s share of the mean leg within 3.6 points,
segments 28.9, with KTSU’s and OKAN’s stalls left out (16.4 against 28.5
as logged) (`research/study_area_run.md`, “How hosts are packed”).

**Where a host’s speed comes from, in order:**

1.  `--host-speeds=` on the packer, typed for this run.
2.  The learned state, `data-raw/logs/host_speeds.tsv`
    (`--speeds-state=`; empty for none). A host it does not hold takes
    the median of the hosts it does, and the report labels it
    `median (no learned speed)`.
3.  Equal.

**Speeds are keyed by name, not by the driver’s role key.**
`--host-names=` gives each host’s alias in the driver’s order (default:
this machine’s short name, `worker1..N`, `cloud` for every cloud host).
The dispatcher has moved from one machine to another, so a factor keyed
`dispatcher` would carry the first’s speed onto the second. Every cloud
host is one class, `cloud`: one droplet size, so three legs of evidence
a run. A worker gets a learned speed only under a name passed in
`--host-names`. The names reach a committed file, so the packer and the
calibrator refuse anything with `@`, `:`, `/`, a dot or an address
shape. Give an alias, never an ssh target.

**After a run.** The summary prints the command, and the operator runs
it (not after a closure run that added groups by the line rule: the
packer never weighed them, so the summary says so and the calibrator
refuses the run, link#546):

    Rscript data-raw/host_speeds_calibrate.R --plan=<the packer's --plan-out> \
      --phases=<log dir>/<TS>_phases.tsv [--skip=<name>:<reason>] [--dry-run]

- **What it reads.** Each leg’s actual time is its `model` row, the
  whole leg, never a mean over its groups (#163’s feedback loop; a
  simulation in `test-study_area_packing.R` shows per-group means
  running away from the true ratio while whole legs converge). When a
  killed driver leaves two rows, the later end is the leg’s.
- **What it projects.** Each leg’s projection is the sum of its plan
  rows’ weight over the speed the plan packed at, less groups the host
  SKIPped and groups with no rows from this run (`<TS>_coverage.tsv`
  class other than `recompute`). A host whose `account` row is not `ok`
  is left out. So is a leg named by `--skip`, for a stall or another job
  on the machine: by name (every leg of it) or by the run’s host key
  (`job2`, one cloud host, as the legs table shows it). The legs and
  their reasons print before anything is learned, so a run in which
  every leg is left out still says why. The history records why.
- **The arithmetic.** Per name,
  `correction = (Σ actual / Σ projected) / run_ratio`, where `run_ratio`
  is the same ratio over every leg not left out. Each leg is first
  re-projected at the stored factor `old` (the state’s, its median for a
  name it lacks, 1 with no state), so `projected` above is taken at
  `old`, not at the speed the plan packed it at, from weights
  re-normalized at the calibrating state (the plan carries each group’s
  raw minutes and the class that measured them, so a plan packed on an
  older state or another `--speeds-state` is projected as if packed on
  this one). Then `observed = old / correction` and
  `new = 0.7 · old + 0.3 · observed`, clamped to `[0.5, 2] × old`; at
  this damping only the upper bound can bind. So the speed a run was
  packed at (`--host-speeds`, an older state) decides only which groups
  a host got, never what is learned. Dividing by `run_ratio` takes out
  drift every leg shares: the same groups on the same class took 13 to
  16 % longer, summed per class, on 2026-10-23 than on 2026-10-17, and
  without the division that drift would be booked as host slowness. The
  run-wide ratio goes in the history beside each row.
- **Role keys are never learned.** A leg whose name is `dispatcher`,
  `workerN` or `jobN` counts toward `run_ratio` and is recorded
  `not learned` in the history; `workerN` is the packer’s default name
  for an unnamed worker.
- **A group measured by a host the state does not know** (a worker never
  learned under its alias, say) was weighted at the state’s median,
  which says nothing of its work. So a leg holding one is left out,
  unless the leg is that host itself; otherwise its error would land in
  the hosts that are learned. Name each worker in `--host-names` by the
  alias its log rows carry (`LNK_HOST_ALIAS`), and the next calibration
  learns it.
- **A group whose newest minutes are a stall** would weigh the plan
  wrong and then teach the calibrator a leg as fast as the stall was
  long (KTSU: 65.4 min on 2026-10-23, 1.3 the week before). Pack with
  the stalled groups in `--minutes-exclude` until a run re-measures
  them, as `--minutes-exclude=KTSU,OKAN` did then (an example: both have
  been measured again since): an excluded group takes the median weight
  and carries no minutes into the plan.
- **Cloud hosts are matched to the run’s by their groups,** not their
  keys: the packer keys them `job1..N` by position, and the driver by
  the `--cy-workspaces` names, which a kept host can leave out of order.
  The dispatcher and each worker keep their key, so a run that gave one
  role another role’s list is refused rather than learned under the
  wrong name. `--plan-out` needs `--host-names`, since the packer need
  not run on the dispatcher.
- **What it refuses.** A plan weighted in segments: a run must pack on
  `--minutes-schema` to be calibrated. A plan whose groups for a host
  differ from `<TS>_run_wsgs.tsv`. A phases file with no model row,
  which is what a `--recompute-only` pass writes. A run the history
  already holds.
- **What it writes.** It rewrites `host_speeds.tsv` and appends to
  `host_speeds_history.tsv`
  (`run_uid, date_utc, name, packed, old, correction, observed, damped, clamped, new, run_ratio, action`).
  Commit both with the run’s evidence.

**Why it learns slowly, and why that is right.** A host packed on
minutes it measured itself predicts its own leg whatever its speed. Only
groups that move host between runs carry evidence. Measured minutes are
normalized by the current learned speed of the host that measured them,
so a group that moves is predicted at the estimated ratio, and the
estimate’s error drives the damped correction. On 2026-10-23 only 10 of
239 groups had moved class since 2026-10-17. That is why the state was
seeded equal (every host 1) and not from a fit.

------------------------------------------------------------------------

## 8. Fast verification recipes

``` bash
# What does bcfp emit for a WSG's mapping_code (local snapshot, no tunnel)?
docker exec fresh-db psql -U postgres -d fwapg -c \
  "SELECT mapping_code_bt, count(*) FROM fresh.streams_vw_bcfp
   WHERE watershed_group_code='PARS' GROUP BY 1 ORDER BY 2 DESC;"

# What does link emit (after a mapping_code=TRUE run)?
docker exec fresh-db psql -U postgres -d fwapg -c \
  "SELECT mapping_code_bt, count(*) FROM fresh_default.streams_mapping_code
   WHERE watershed_group_code='PARS' GROUP BY 1 ORDER BY 2 DESC;"

# Inspect a barrier view's shape / blocks_species
docker exec fresh-db psql -U postgres -d fwapg -c \
  "SELECT pg_get_viewdef('fresh_default.barriers_bt_unified', true);"

# Single-WSG tunnel-free build (the headline path)
LNK_SCHEMA=fresh_default LNK_RUN_LABEL=pars-check \
  Rscript data-raw/wsg_run_one.R PARS default
```

**One group into a scratch schema**, to try a change to the code or a
bundle. The recipe above writes `fresh_default`; this one leaves it
alone, and models the checkout and not the installed link:

``` bash
LNK_LOAD=loadall LNK_SCHEMA=<scratch> LNK_RUN_LABEL=<why> \
  LNK_GUARD_DOWNSTREAM_NOTE="<why one group alone is enough>" \
  Rscript data-raw/wsg_run_one.R ADMS default
```

The note is needed because an empty schema holds no barriers for the
groups downstream (§8c, “What a one-group run needs”).

A standalone `wsg_run_one.R` / `wsg_recompute_one.R` (no `LNK_RUN_UID`)
refuses an empty `LNK_RUN_LABEL` (`data-raw/run_label_check.R`; label
characters `A-Z a-z 0-9 . _ -`). Its `run_uid` stays NULL: that column
means one dispatch across hosts, and PUBLISH keeps refusing a build
without one unless `LNK_PUBLISH_ALLOW` gives a reason. The label is what
records why the run happened. Every driver also refuses to run without
an explicit config, and the three that write persist tables
(`wsg_run_one.R`, `wsg_recompute_one.R`, `barriers_views_build.R`)
refuse a bundle other than `bcfishpass` with no `LNK_SCHEMA`, because
`default` resolves to the schema `fresh` that `bcfishpass` writes.

Local docker fwapg:
`host=localhost port=5432 dbname=fwapg user=postgres password=postgres`
(compose at `~/Projects/repo/fresh/docker/`).
