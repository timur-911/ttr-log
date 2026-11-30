begin;
alter table public.ttr_reviews add column if not exists minimum_ball_visibility numeric(5,2);
alter table public.ttr_reviews drop constraint if exists ttr_visibility_check;
alter table public.ttr_reviews add constraint ttr_visibility_check check (minimum_ball_visibility is null or (challenge_type_id=5 and minimum_ball_visibility between 0 and 100));
commit;
notify pgrst, 'reload schema';
