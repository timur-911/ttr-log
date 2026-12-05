-- Correct historical P2P legal service height, angle and hidden outcomes.
-- Run in Supabase SQL Editor as postgres; safe to repeat.
begin;
update public.ttr_reviews
set outcome = 'unsuccessful'
where competition_id = 'chengdu-2026'
  and challenge_target = 'opponent'
  and (challenge_type_id, decision_id) in ((3,31),(4,41),(5,51))
  and outcome = 'successful'
returning id, match_id, challenge_type_id, decision_id, outcome, report_category;
commit;
select count(*) as remaining_incorrect
from public.ttr_reviews
where competition_id = 'chengdu-2026'
  and challenge_target = 'opponent'
  and (challenge_type_id, decision_id) in ((3,31),(4,41),(5,51))
  and outcome <> 'unsuccessful';
