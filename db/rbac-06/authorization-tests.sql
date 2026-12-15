\set ON_ERROR_STOP on
-- Synthetic PostgreSQL fixture only; all changes in this test transaction roll back.
BEGIN;
DO $$ BEGIN IF current_database()<>'ttr_rbac_rehearsal' OR current_user<>'postgres' OR (select count(*) from public.profiles)<>4 THEN RAISE EXCEPTION 'Not the synthetic fixture'; END IF; END $$;
UPDATE public.profiles SET role='observer' WHERE user_id='00000000-0000-4000-8000-000000000004';
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000002',true);
DO $test$ DECLARE n bigint; BEGIN
IF (public.ttr_is_member() AND public.ttr_can_write_reviews() AND NOT public.ttr_is_admin()) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: match official member and writer'; END IF;
END $test$;
\echo PASS 01 match official member and writer
DO $test$ DECLARE n bigint; BEGIN
IF ((select count(*) from public.ttr_reviews)=4) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: match official read all'; END IF;
END $test$;
\echo PASS 02 match official read all
DO $test$ DECLARE n bigint; BEGIN
INSERT INTO public.ttr_reviews(id,created_by,notes) VALUES ('10000000-0000-4000-8000-000000000010','00000000-0000-4000-8000-000000000003','inserted'); GET DIAGNOSTICS n=ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'FAIL: match official insert, affected %',n; END IF;
END $test$;
\echo PASS 03 match official insert
DO $test$ DECLARE n bigint; BEGIN
IF ((select created_by='00000000-0000-4000-8000-000000000002'::uuid AND updated_by='00000000-0000-4000-8000-000000000002'::uuid from public.ttr_reviews where id='10000000-0000-4000-8000-000000000010')) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: insert author assigned by server'; END IF;
END $test$;
\echo PASS 04 insert author assigned by server
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.ttr_reviews SET notes='own edit' WHERE id='10000000-0000-4000-8000-000000000002'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'FAIL: match official own edit, affected %',n; END IF;
END $test$;
\echo PASS 05 match official own edit
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.ttr_reviews SET notes='forbidden' WHERE id='10000000-0000-4000-8000-000000000003'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'FAIL: match official foreign update denied, affected %',n; END IF;
END $test$;
\echo PASS 06 match official foreign update denied
DO $test$ DECLARE n bigint; BEGIN
DELETE FROM public.ttr_reviews WHERE id='10000000-0000-4000-8000-000000000002'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'FAIL: match official own delete denied, affected %',n; END IF;
END $test$;
\echo PASS 07 match official own delete denied
DO $test$ DECLARE n bigint; BEGIN
DELETE FROM public.ttr_reviews WHERE id='10000000-0000-4000-8000-000000000003'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'FAIL: match official foreign delete denied, affected %',n; END IF;
END $test$;
\echo PASS 08 match official foreign delete denied
DO $test$ DECLARE n bigint; BEGIN
BEGIN UPDATE public.ttr_reviews SET created_by='00000000-0000-4000-8000-000000000003' WHERE id='10000000-0000-4000-8000-000000000002'; RAISE EXCEPTION 'FAIL: match official author mutation denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN IF SQLERRM<>'Review identity fields are immutable' THEN RAISE; END IF; END;
END $test$;
\echo PASS 09 match official author mutation denied
DO $test$ DECLARE n bigint; BEGIN
BEGIN UPDATE public.ttr_reviews SET id='10000000-0000-4000-8000-000000000020' WHERE id='10000000-0000-4000-8000-000000000002'; RAISE EXCEPTION 'FAIL: match official id mutation denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN IF SQLERRM<>'Review identity fields are immutable' THEN RAISE; END IF; END;
END $test$;
\echo PASS 10 match official id mutation denied
DO $test$ DECLARE n bigint; BEGIN
BEGIN UPDATE public.ttr_reviews SET created_at=created_at-interval '1 day' WHERE id='10000000-0000-4000-8000-000000000002'; RAISE EXCEPTION 'FAIL: match official created at mutation denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN IF SQLERRM<>'Review identity fields are immutable' THEN RAISE; END IF; END;
END $test$;
\echo PASS 11 match official created at mutation denied
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.ttr_reviews SET updated_by='00000000-0000-4000-8000-000000000003',updated_at='2000-01-01' WHERE id='10000000-0000-4000-8000-000000000002'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'FAIL: match official audit metadata overwritten, affected %',n; END IF;
END $test$;
\echo PASS 12 match official audit metadata overwritten
DO $test$ DECLARE n bigint; BEGIN
IF ((select updated_by='00000000-0000-4000-8000-000000000002'::uuid AND updated_at=now() from public.ttr_reviews where id='10000000-0000-4000-8000-000000000002')) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: updated metadata assigned by server'; END IF;
END $test$;
\echo PASS 13 updated metadata assigned by server
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.team_matches SET note='no' WHERE id=1; GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'FAIL: match official schedule update denied, affected %',n; END IF;
END $test$;
\echo PASS 14 match official schedule update denied
DO $test$ DECLARE n bigint; BEGIN
BEGIN UPDATE public.profiles SET role='admin' WHERE user_id='00000000-0000-4000-8000-000000000002'; RAISE EXCEPTION 'FAIL: match official role escalation denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
\echo PASS 15 match official role escalation denied
DO $test$ DECLARE n bigint; BEGIN
IF (NOT public.ttr_can_view_login_log() AND (select count(*) from public.login_log)=0) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: match official nonowner login log denied'; END IF;
END $test$;
\echo PASS 16 match official nonowner login log denied
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000004',true);
DO $test$ DECLARE n bigint; BEGIN
IF (public.ttr_is_member() AND NOT public.ttr_can_write_reviews() AND NOT public.ttr_is_admin()) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: observer member but not writer'; END IF;
END $test$;
\echo PASS 17 observer member but not writer
DO $test$ DECLARE n bigint; BEGIN
IF ((select count(*) from public.ttr_analytics_observations)=5) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: observer can read analytics'; END IF;
END $test$;
\echo PASS 18 observer can read analytics
DO $test$ DECLARE n bigint; BEGIN
BEGIN INSERT INTO public.ttr_reviews(id,created_by,notes) VALUES ('10000000-0000-4000-8000-000000000011','00000000-0000-4000-8000-000000000004','no'); RAISE EXCEPTION 'FAIL: observer insert denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
\echo PASS 19 observer insert denied
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.ttr_reviews SET notes='no' WHERE id='10000000-0000-4000-8000-000000000004'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'FAIL: observer historical own edit denied, affected %',n; END IF;
END $test$;
\echo PASS 20 observer historical own edit denied
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.ttr_reviews SET notes='no' WHERE id='10000000-0000-4000-8000-000000000002'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'FAIL: observer foreign edit denied, affected %',n; END IF;
END $test$;
\echo PASS 21 observer foreign edit denied
DO $test$ DECLARE n bigint; BEGIN
DELETE FROM public.ttr_reviews WHERE id='10000000-0000-4000-8000-000000000004'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'FAIL: observer delete denied, affected %',n; END IF;
END $test$;
\echo PASS 22 observer delete denied
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.team_matches SET note='no' WHERE id=1; GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'FAIL: observer schedule update denied, affected %',n; END IF;
END $test$;
\echo PASS 23 observer schedule update denied
DO $test$ DECLARE n bigint; BEGIN
IF (NOT public.ttr_can_view_login_log() AND (select count(*) from public.login_log)=0) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: observer nonowner audit denied'; END IF;
END $test$;
\echo PASS 24 observer nonowner audit denied
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000001',true);
DO $test$ DECLARE n bigint; BEGIN
IF (public.ttr_is_admin() AND public.ttr_can_write_reviews() AND public.ttr_is_member()) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: administrator has all review permissions'; END IF;
END $test$;
\echo PASS 25 administrator has all review permissions
DO $test$ DECLARE n bigint; BEGIN
INSERT INTO public.ttr_reviews(id,created_by,notes) VALUES ('10000000-0000-4000-8000-000000000012','00000000-0000-4000-8000-000000000001','admin'); GET DIAGNOSTICS n=ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'FAIL: administrator insert, affected %',n; END IF;
END $test$;
\echo PASS 26 administrator insert
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.ttr_reviews SET notes='admin own' WHERE id='10000000-0000-4000-8000-000000000001'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'FAIL: administrator own update, affected %',n; END IF;
END $test$;
\echo PASS 27 administrator own update
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.ttr_reviews SET notes='admin foreign' WHERE id='10000000-0000-4000-8000-000000000002'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'FAIL: administrator foreign update, affected %',n; END IF;
END $test$;
\echo PASS 28 administrator foreign update
DO $test$ DECLARE n bigint; BEGIN
BEGIN UPDATE public.ttr_reviews SET created_by='00000000-0000-4000-8000-000000000003' WHERE id='10000000-0000-4000-8000-000000000002'; RAISE EXCEPTION 'FAIL: administrator immutable author unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN IF SQLERRM<>'Review identity fields are immutable' THEN RAISE; END IF; END;
END $test$;
\echo PASS 29 administrator immutable author
DO $test$ DECLARE n bigint; BEGIN
BEGIN UPDATE public.ttr_reviews SET id='10000000-0000-4000-8000-000000000021' WHERE id='10000000-0000-4000-8000-000000000002'; RAISE EXCEPTION 'FAIL: administrator immutable id unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN IF SQLERRM<>'Review identity fields are immutable' THEN RAISE; END IF; END;
END $test$;
\echo PASS 30 administrator immutable id
DO $test$ DECLARE n bigint; BEGIN
BEGIN UPDATE public.ttr_reviews SET created_at=created_at-interval '1 day' WHERE id='10000000-0000-4000-8000-000000000002'; RAISE EXCEPTION 'FAIL: administrator immutable timestamp unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN IF SQLERRM<>'Review identity fields are immutable' THEN RAISE; END IF; END;
END $test$;
\echo PASS 31 administrator immutable timestamp
DO $test$ DECLARE n bigint; BEGIN
DELETE FROM public.ttr_reviews WHERE id='10000000-0000-4000-8000-000000000010'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'FAIL: administrator foreign delete, affected %',n; END IF;
END $test$;
\echo PASS 32 administrator foreign delete
DO $test$ DECLARE n bigint; BEGIN
DELETE FROM public.ttr_reviews WHERE id='10000000-0000-4000-8000-000000000012'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'FAIL: administrator own delete, affected %',n; END IF;
END $test$;
\echo PASS 33 administrator own delete
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.team_matches SET note='admin' WHERE id=1; GET DIAGNOSTICS n=ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'FAIL: administrator schedule update, affected %',n; END IF;
END $test$;
\echo PASS 34 administrator schedule update
DO $test$ DECLARE n bigint; BEGIN
IF (public.ttr_can_view_login_log() AND (select count(*) from public.login_log)=1) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: owner login log read'; END IF;
END $test$;
\echo PASS 35 owner login log read
DO $test$ DECLARE n bigint; BEGIN
BEGIN UPDATE public.login_log SET role='admin' WHERE id=1; RAISE EXCEPTION 'FAIL: owner direct login log write denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
\echo PASS 36 owner direct login log write denied
RESET ROLE;
UPDATE public.profiles SET role='admin' WHERE user_id='00000000-0000-4000-8000-000000000003';
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000003',true);
DO $test$ DECLARE n bigint; BEGIN
IF (public.ttr_is_admin() AND NOT public.ttr_can_view_login_log() AND (select count(*) from public.login_log)=0) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: nonowner administrator audit denied'; END IF;
END $test$;
\echo PASS 37 nonowner administrator audit denied
RESET ROLE;
UPDATE public.profiles SET role='match_official' WHERE user_id='00000000-0000-4000-8000-000000000001';
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000001',true);
DO $test$ DECLARE n bigint; BEGIN
IF (public.ttr_can_view_login_log() AND (select count(*) from public.login_log)=1) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: owner entitlement independent of match_official'; END IF;
END $test$;
\echo PASS 38 owner entitlement independent of match_official
RESET ROLE;
UPDATE public.profiles SET role='observer' WHERE user_id='00000000-0000-4000-8000-000000000001';
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000001',true);
DO $test$ DECLARE n bigint; BEGIN
IF (public.ttr_can_view_login_log() AND (select count(*) from public.login_log)=1) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: owner entitlement independent of observer'; END IF;
END $test$;
\echo PASS 39 owner entitlement independent of observer
RESET ROLE;
DELETE FROM public.profiles WHERE user_id='00000000-0000-4000-8000-000000000001';
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000001',true);
DO $test$ DECLARE n bigint; BEGIN
IF (NOT public.ttr_is_member() AND NOT public.ttr_can_view_login_log() AND (select count(*) from public.login_log)=0) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: owner without profile denied'; END IF;
END $test$;
\echo PASS 40 owner without profile denied
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000005',true);
DO $test$ DECLARE n bigint; BEGIN
IF (NOT public.ttr_is_member() AND NOT public.ttr_can_write_reviews() AND (select count(*) from public.ttr_reviews)=0) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: authenticated without profile denied'; END IF;
END $test$;
\echo PASS 41 authenticated without profile denied
DO $test$ DECLARE n bigint; BEGIN
BEGIN INSERT INTO public.ttr_reviews(id,created_by,notes) VALUES ('10000000-0000-4000-8000-000000000013','00000000-0000-4000-8000-000000000005','no'); RAISE EXCEPTION 'FAIL: missing profile insert denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
\echo PASS 42 missing profile insert denied
RESET ROLE;
SET LOCAL ROLE anon;
SELECT set_config('request.jwt.claim.sub','',true);
DO $test$ DECLARE n bigint; BEGIN
BEGIN PERFORM count(*) FROM public.ttr_reviews; RAISE EXCEPTION 'FAIL: anonymous table read denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
\echo PASS 43 anonymous table read denied
DO $test$ DECLARE n bigint; BEGIN
BEGIN PERFORM public.ttr_can_write_reviews(); RAISE EXCEPTION 'FAIL: anonymous helper execute denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
\echo PASS 44 anonymous helper execute denied
RESET ROLE;
DO $test$ DECLARE n bigint; BEGIN
BEGIN UPDATE public.profiles SET role='operator' WHERE user_id='00000000-0000-4000-8000-000000000002'; RAISE EXCEPTION 'FAIL: legacy role accepted'; EXCEPTION WHEN check_violation THEN NULL; END;
END $test$;
\echo PASS 45 legacy operator role rejected
RESET ROLE;
INSERT INTO public.profiles(user_id,role) VALUES ('00000000-0000-4000-8000-000000000001','admin');
UPDATE public.profiles SET role='match_official' WHERE user_id='00000000-0000-4000-8000-000000000003';
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000002',true);
DO $test$ DECLARE n bigint; BEGIN
BEGIN UPDATE public.profiles SET role='admin' WHERE user_id='00000000-0000-4000-8000-000000000003'; RAISE EXCEPTION 'FAIL: match official foreign profile escalation denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
\echo PASS 46 match official foreign profile escalation denied
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.teams SET note='forbidden' WHERE id=1; GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'FAIL: match official reference update denied, affected %',n; END IF;
END $test$;
\echo PASS 47 match official reference update denied
DO $test$ DECLARE n bigint; BEGIN
BEGIN INSERT INTO public.team_matches(id,note) VALUES (99,'forbidden'); RAISE EXCEPTION 'FAIL: match official schedule insert denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
\echo PASS 48 match official schedule insert denied
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.ttr_reviews SET notes='mixed-own' WHERE id IN ('10000000-0000-4000-8000-000000000002','10000000-0000-4000-8000-000000000003'); GET DIAGNOSTICS n=ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'FAIL: match official mixed ownership update only own, affected %',n; END IF;
END $test$;
\echo PASS 49 match official mixed ownership update only own
DO $test$ DECLARE n bigint; BEGIN
IF ((select notes='seed-3' from public.ttr_reviews where id='10000000-0000-4000-8000-000000000003')) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: foreign record unchanged after denied and mixed edits'; END IF;
END $test$;
\echo PASS 50 foreign record unchanged after denied and mixed edits
DO $test$ DECLARE n bigint; BEGIN
IF ((select notes='mixed-own' from public.ttr_reviews where id='10000000-0000-4000-8000-000000000002')) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: own record changed after mixed edit'; END IF;
END $test$;
\echo PASS 51 own record changed after mixed edit
RESET ROLE;
UPDATE public.profiles SET role='observer' WHERE user_id='00000000-0000-4000-8000-000000000002';
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000002',true);
DO $test$ DECLARE n bigint; BEGIN
IF (NOT public.ttr_can_write_reviews()) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: downgrade writer permission revoked'; END IF;
END $test$;
\echo PASS 52 downgrade writer permission revoked
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.ttr_reviews SET notes='forbidden' WHERE id='10000000-0000-4000-8000-000000000002'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'FAIL: downgrade own edit denied, affected %',n; END IF;
END $test$;
\echo PASS 53 downgrade own edit denied
DO $test$ DECLARE n bigint; BEGIN
BEGIN INSERT INTO public.ttr_reviews(id,created_by,notes) VALUES ('10000000-0000-4000-8000-000000000050','00000000-0000-4000-8000-000000000002','forbidden'); RAISE EXCEPTION 'FAIL: downgrade insert denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
\echo PASS 54 downgrade insert denied
DO $test$ DECLARE n bigint; BEGIN
IF ((select notes='mixed-own' from public.ttr_reviews where id='10000000-0000-4000-8000-000000000002')) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: downgrade data unchanged'; END IF;
END $test$;
\echo PASS 55 downgrade data unchanged
RESET ROLE;
UPDATE public.profiles SET role='match_official' WHERE user_id='00000000-0000-4000-8000-000000000002';
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000002',true);
DO $test$ DECLARE n bigint; BEGIN
IF (public.ttr_can_write_reviews()) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: promotion writer permission restored'; END IF;
END $test$;
\echo PASS 56 promotion writer permission restored
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.ttr_reviews SET notes='restored' WHERE id='10000000-0000-4000-8000-000000000002'; GET DIAGNOSTICS n=ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'FAIL: promotion own update restored, affected %',n; END IF;
END $test$;
\echo PASS 57 promotion own update restored
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000004',true);
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.teams SET note='forbidden' WHERE id=1; GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'FAIL: observer reference update denied, affected %',n; END IF;
END $test$;
\echo PASS 58 observer reference update denied
DO $test$ DECLARE n bigint; BEGIN
BEGIN UPDATE public.profiles SET role='admin' WHERE user_id='00000000-0000-4000-8000-000000000002'; RAISE EXCEPTION 'FAIL: observer foreign profile escalation denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
\echo PASS 59 observer foreign profile escalation denied
DO $test$ DECLARE n bigint; BEGIN
IF ((select notes='seed-4' from public.ttr_reviews where id='10000000-0000-4000-8000-000000000004')) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: observer historical record unchanged'; END IF;
END $test$;
\echo PASS 60 observer historical record unchanged
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000001',true);
DO $test$ DECLARE n bigint; BEGIN
UPDATE public.teams SET note='admin' WHERE id=1; GET DIAGNOSTICS n=ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'FAIL: administrator reference update allowed, affected %',n; END IF;
END $test$;
\echo PASS 61 administrator reference update allowed
DO $test$ DECLARE n bigint; BEGIN
BEGIN UPDATE public.profiles SET role='admin' WHERE user_id='00000000-0000-4000-8000-000000000004'; RAISE EXCEPTION 'FAIL: administrator direct profile role escalation denied unexpectedly succeeded'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
\echo PASS 62 administrator direct profile role escalation denied
RESET ROLE;
DO $test$ DECLARE n bigint; BEGIN
IF ((select role='observer' from public.profiles where user_id='00000000-0000-4000-8000-000000000004')) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: denied profile escalation preserved observer'; END IF;
END $test$;
\echo PASS 63 denied profile escalation preserved observer
DO $test$ DECLARE n bigint; BEGIN
IF (NOT EXISTS (select 1 from public.team_matches where id=99)) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: denied schedule insert left no row'; END IF;
END $test$;
\echo PASS 64 denied schedule insert left no row
DO $test$ DECLARE n bigint; BEGIN
IF (NOT EXISTS (select 1 from public.ttr_reviews where id IN ('10000000-0000-4000-8000-000000000011','10000000-0000-4000-8000-000000000013','10000000-0000-4000-8000-000000000050'))) IS DISTINCT FROM true THEN RAISE EXCEPTION 'FAIL: denied review inserts left no rows'; END IF;
END $test$;
\echo PASS 65 denied review inserts left no rows
ROLLBACK;
\echo 65 synthetic authorization scenarios passed; test mutations rolled back.
