-- Correct existing P2P Service angle legal outcomes only.
-- Run once (safe to repeat) in Supabase SQL Editor as postgres.
-- No schema change. Generated report_category follows outcome.
begin;
update public.ttr_reviews
set outcome = 'unsuccessful'
where competition_id = 'chengdu-2026'
  and challenge_target = 'opponent'
  and challenge_type_id = 4
  and decision_id = 41
  and outcome = 'successful'
returning id, match_id, measured_angle, outcome, report_category;
commit;
select count(*) as remaining_incorrect
from public.ttr_reviews
where competition_id = 'chengdu-2026'
  and challenge_target = 'opponent'
  and challenge_type_id = 4
  and decision_id = 41
  and outcome <> 'unsuccessful';
