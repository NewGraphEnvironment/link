-- PARS: each rearing difference between default_mad and default_tuned against
-- the one filled cell it should come from (link#480). GR: rear_gradient_max
-- 0.0349 -> 0.0549. BT: rear_mad_min 0.021 -> 0.35, read from the working
-- network's mad_m3s (wet, filled), which both variants classified on.
select 'GR' sp, case when s.gradient > 0.0349 and s.gradient <= 0.0549 then 'gradient in (0.0349, 0.0549]' else 'other' end cls,
 m.rearing::text mad, t.rearing::text tuned, count(*) n, round((sum(s.length_metre)/1000)::numeric,1) km
from score480_default_mad.streams_habitat_gr m join score480_default_tuned.streams_habitat_gr t using (id_segment, watershed_group_code)
join score480_default_tuned.streams s using (id_segment, watershed_group_code)
where m.watershed_group_code='PARS' and m.rearing is distinct from t.rearing group by 1,2,3,4
union all
select 'BT', case when w.mad_m3s is null then 'no flow' when w.mad_m3s >= 0.021 and w.mad_m3s < 0.35 then 'mad in [0.021, 0.35)' else 'other' end,
 m.rearing::text, t.rearing::text, count(*), round((sum(s.length_metre)/1000)::numeric,1)
from score480_default_mad.streams_habitat_bt m join score480_default_tuned.streams_habitat_bt t using (id_segment, watershed_group_code)
join score480_default_tuned.streams s using (id_segment, watershed_group_code)
join working_score480_pars.streams w on w.id_segment = s.id_segment
where m.watershed_group_code='PARS' and m.rearing is distinct from t.rearing group by 1,2,3,4
order by 1,2,3,4;
