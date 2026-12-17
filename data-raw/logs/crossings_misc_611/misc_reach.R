# misc_reach.R: what lies above and below each of bcfishpass's misc crossings,
# which link leaves out (link#611). Read-only.
# Usage, from this directory: Rscript misc_reach.R > misc_reach.txt
# Reads the file from main before the branch removed it (51c8cac4), and a local
# fwapg holding the provincial `default` build in fresh_default.
options(width = 220)
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg", host = "localhost", port = 5432,
                       user = "postgres", password = "postgres", connect_timeout = 10, bigint = "numeric")
invisible(DBI::dbExecute(conn, "set default_transaction_read_only = on"))
invisible(DBI::dbExecute(conn, "set statement_timeout = '9min'"))
g <- function(q) DBI::dbGetQuery(conn, q)
f <- tempfile(fileext = ".csv")
stopifnot(system2("git", c("show", "51c8cac4:inst/extdata/configs/default/overrides/user_crossings_misc.csv"),
                  stdout = f) == 0L)
m <- read.csv(f)
stopifnot(nrow(m) == 42L)
print(table(m$crossing_subtype, m$barrier_status))
print(g("select distinct link_version, token_cut, token_acc from fresh_default.log where date_end is not null"))
m$kind <- ifelse(m$crossing_subtype %in% c("BEAVER_DAM", "LOG_JAM", "SEDIMENT_PLUG"), "natural",
                 tolower(m$crossing_subtype))
v <- paste(sprintf("(%d,%d,%s::float8,'%s')", m$user_crossing_misc_id, m$blue_line_key,
                   m$downstream_route_measure, m$kind), collapse = ",")
p <- sprintf("m(id,blk,drm,kind) as (values %s),
p as (select m.*, f.wscode_ltree w, f.localcode_ltree l, f.watershed_group_code::text wsg
  from m join lateral (select * from whse_basemapping.fwa_stream_networks_sp t
    where t.blue_line_key=m.blk and m.drm>=t.downstream_route_measure and m.drm<t.upstream_route_measure
    order by downstream_route_measure desc, linear_feature_id limit 1) f on true)", v)
up <- "whse_basemapping.fwa_upstream(p.blk,p.drm,p.w,p.l,s.blue_line_key,s.downstream_route_measure,s.wscode_ltree,s.localcode_ltree)"
# fwa_upstream() takes the segments that start above a crossing; `holds` is the
# segment the crossing sits on, counted from the crossing up, with that
# segment's own marks and access
holds <- "(s.blue_line_key = p.blk and s.downstream_route_measure <= p.drm and s.upstream_route_measure > p.drm)"
km <- function(cond, nm) sprintf("round((sum(length_metre) filter (where %s)/1000)::numeric,1) %s", cond, nm)

cat("\n== union of stream above, by kind; marks and access of fresh_default\n")
sp <- c("bt", "ch", "cm", "co", "pk", "sk", "st", "wct", "gr", "ko", "rb")
print(t(g(sprintf("with %s, u as (
  select distinct on (p.kind, s.id_segment, s.watershed_group_code) p.kind, w.length_metre, a.*
  from p join fresh_default.streams s on %s or %s
  cross join lateral (select case when %s then s.upstream_route_measure - p.drm
                                  else s.length_metre end length_metre) w
  join fresh_default.streams_access a using (id_segment, watershed_group_code)
  order by p.kind, s.id_segment, s.watershed_group_code, w.length_metre desc)
 select kind, %s, %s from u group by 1 order by 1", p, up, holds, holds,
  paste(km("true", "km"), km("has_barriers_anthropogenic_dnstr is not true", "no_barrier_below"),
        km("dam_dnstr_ind", "next_is_dam"), km("remediated_dnstr_ind", "next_is_remediated"), sep = ", "),
  paste(km(sprintf("access_%s in (1,2)", sp), sp), km(sprintf("access_%s = 2", sp), paste0(sp, "_obs")),
        sep = ", ", collapse = ", ")))))

cat("\n== groups with stream above each row, other than its own\n")
print(g(sprintf("with %s select p.id, p.kind, p.wsg, string_agg(distinct s.watershed_group_code::text, ',') grps
  from p join whse_basemapping.fwa_stream_networks_sp s on %s
  where s.watershed_group_code::text <> p.wsg group by 1,2,3 order by 1", p, up)))

cat("\n== human-made barriers already below each row: the next one's source, and how many\n")
print(g(sprintf("with %s select p.id, p.kind, p.wsg, count(b.*) n_below,
  (array_agg(b.barrier_source order by b.wscode_ltree desc, b.localcode_ltree desc, b.downstream_route_measure desc))[1] next_below
  from p left join fresh_default.barriers b on b.barrier_source in ('PSCIS','CABD','MODELLED_CROSSINGS')
   and whse_basemapping.fwa_downstream(p.blk,p.drm,p.w,p.l,b.blue_line_key,b.downstream_route_measure,b.wscode_ltree,b.localcode_ltree)
  group by 1,2,3 order by 1", p)), row.names = FALSE)
DBI::dbDisconnect(conn)
