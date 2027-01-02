suppressMessages({library(DBI); library(duckdb)})
S <- '<scratch>'; con <- dbConnect(duckdb())
dbExecute(con, sprintf("create view o as select * from read_parquet('%s/live_default/*/*.parquet', hive_partitioning=true)", S))
dbExecute(con, "create view n as select * from read_parquet('/Users/airvine/Projects/repo/link-502-export/segment/config=default/*/*.parquet', hive_partitioning=true)")
d <- dbGetQuery(con, "describe n"); print(d[,1:2]); print(identical(d$column_name, dbGetQuery(con,'describe o')$column_name))
options(width=200)
k <- "species, blue_line_key, downstream_route_measure, upstream_route_measure"
print(dbGetQuery(con, sprintf("with j as (select o.species sp, (o.upstream_route_measure-o.downstream_route_measure)/1000 km, o.accessible oa, n.accessible na, o.spawning os, n.spawning ns, o.rearing orr, n.rearing nr, o.access oc, n.access nc from o full join n using(%s))
 select sp, count(*) n, count(*) filter (where oa is null or na is null) unmatched, count(*) filter (where oa is distinct from na or oc is distinct from nc) access_differs, round(sum(km) filter (where os)) spawn_live, round(sum(km) filter (where ns)) spawn_new, round(sum(km) filter (where orr)) rear_live, round(sum(km) filter (where nr)) rear_new, count(*) filter (where os<>ns) n_spawn, count(*) filter (where orr<>nr) n_rear from j group by 1 order by 1", k)))
