-- Day 7 actual placement matches, based on supplied results screenshots.
-- Preserve slot IDs and existing U/AU assignments; refuse if recorded reviews
-- would be associated with different teams.
begin;
do $$
declare rec record; slot record;
begin
 for rec in select * from (values
 ('18:30'::time,2,'15/16','POL','USA'),
 ('20:30'::time,1,'13/14','IND','SWE'),
 ('20:30'::time,2,'11/12','GBR','ROU')
 ) as v(t,tab,stage,a,b)
 loop
 select * into strict slot from public.team_matches
 where competition_id='chengdu-2026' and match_date='2026-12-05'
 and scheduled_time=rec.t and table_number=rec.tab for update;
 if exists(select 1 from public.ttr_reviews where match_id=slot.id)
 and (slot.team_a is distinct from rec.a or slot.team_b is distinct from rec.b)
 then raise exception 'Existing reviews prevent changing teams: % T%',rec.t,rec.tab; end if;
 update public.team_matches set team_a=rec.a,team_b=rec.b,stage=rec.stage
 where id=slot.id;
 end loop;
end $$;
commit;
select id, scheduled_time,table_number,stage,team_a,team_b,umpire_id,assistant_umpire_id
from public.team_matches where competition_id='chengdu-2026'
and match_date='2026-12-05' and (scheduled_time,table_number) in
(('18:30'::time,2),('20:30'::time,1),('20:30'::time,2))
order by scheduled_time,table_number;
