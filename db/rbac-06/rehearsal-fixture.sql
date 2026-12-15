\set ON_ERROR_STOP on
-- Synthetic-only. Run in a fresh disposable PostgreSQL 17 cluster.
BEGIN;
DO $$
BEGIN
 IF current_database()<>'ttr_rbac_rehearsal' OR current_user<>'postgres'
 OR EXISTS (select 1 from pg_class where relnamespace='public'::regnamespace and relkind in ('r','v','p','m'))
 OR EXISTS (select 1 from pg_namespace where nspname='auth')
 THEN RAISE EXCEPTION 'Fixture requires a fresh isolated ttr_rbac_rehearsal database'; END IF;
 IF EXISTS (select 1 from pg_roles where rolname in ('anon','authenticated')) THEN RAISE EXCEPTION 'Use a fresh disposable cluster, not Supabase'; END IF;
END $$;
CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE SCHEMA auth;
CREATE TABLE auth.users(id uuid PRIMARY KEY,email text NOT NULL);
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS $$ SELECT nullif(current_setting('request.jwt.claim.sub',true),'')::uuid $$;
GRANT USAGE ON SCHEMA auth,public TO anon,authenticated;
GRANT EXECUTE ON FUNCTION auth.uid() TO anon,authenticated;
CREATE TABLE public.profiles(user_id uuid PRIMARY KEY REFERENCES auth.users(id),role text NOT NULL CONSTRAINT profiles_role_check CHECK (role IN ('admin','observer')));
CREATE TABLE public.ttr_reviews(id uuid PRIMARY KEY,competition_id text NOT NULL DEFAULT 'chengdu-2026',created_by uuid NOT NULL REFERENCES auth.users(id),created_at timestamptz NOT NULL DEFAULT now(),updated_by uuid REFERENCES auth.users(id),updated_at timestamptz NOT NULL DEFAULT now(),notes text);
CREATE TABLE public.login_log(id integer PRIMARY KEY,role text NOT NULL,email text NOT NULL);
CREATE TABLE public.challenge_types(id integer PRIMARY KEY, note text); INSERT INTO public.challenge_types VALUES (1,'synthetic');
CREATE TABLE public.competition_entries(id integer PRIMARY KEY, note text); INSERT INTO public.competition_entries VALUES (1,'synthetic');
CREATE TABLE public.competitions(id integer PRIMARY KEY, note text); INSERT INTO public.competitions VALUES (1,'synthetic');
CREATE TABLE public.officials(id integer PRIMARY KEY, note text); INSERT INTO public.officials VALUES (1,'synthetic');
CREATE TABLE public.players(id integer PRIMARY KEY, note text); INSERT INTO public.players VALUES (1,'synthetic');
CREATE TABLE public.review_decisions(id integer PRIMARY KEY, note text); INSERT INTO public.review_decisions VALUES (1,'synthetic');
CREATE TABLE public.team_matches(id integer PRIMARY KEY, note text); INSERT INTO public.team_matches VALUES (1,'synthetic');
CREATE TABLE public.teams(id integer PRIMARY KEY, note text); INSERT INTO public.teams VALUES (1,'synthetic');
CREATE TABLE public.ttr_sheet_observations(id integer PRIMARY KEY, note text); INSERT INTO public.ttr_sheet_observations VALUES (1,'synthetic');
CREATE TABLE public.ttr_sheet_snapshots(id integer PRIMARY KEY, note text); INSERT INTO public.ttr_sheet_snapshots VALUES (1,'synthetic');
CREATE TABLE public.ttr_supplemental_reviews(id integer PRIMARY KEY, note text); INSERT INTO public.ttr_supplemental_reviews VALUES (1,'synthetic');
CREATE VIEW public.ttr_analytics_observations WITH (security_invoker=true) AS SELECT id::text AS observation_key,competition_id,notes FROM public.ttr_reviews;
CREATE VIEW public.ttr_analytics_angle_observations WITH (security_invoker=true) AS SELECT * FROM public.ttr_analytics_observations;
CREATE VIEW public.ttr_supplemental_angles_available WITH (security_invoker=true) AS SELECT * FROM public.ttr_analytics_angle_observations;
INSERT INTO auth.users VALUES ('00000000-0000-4000-8000-000000000001','fixture-1@example.test'),('00000000-0000-4000-8000-000000000002','fixture-2@example.test'),('00000000-0000-4000-8000-000000000003','fixture-3@example.test'),('00000000-0000-4000-8000-000000000004','fixture-4@example.test'),('00000000-0000-4000-8000-000000000005','fixture-5@example.test');
INSERT INTO public.profiles VALUES ('00000000-0000-4000-8000-000000000001','admin'),('00000000-0000-4000-8000-000000000002','observer'),('00000000-0000-4000-8000-000000000003','observer'),('00000000-0000-4000-8000-000000000004','observer');
INSERT INTO public.ttr_reviews(id,created_by,notes) VALUES ('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000001','seed-1'),('10000000-0000-4000-8000-000000000002','00000000-0000-4000-8000-000000000002','seed-2'),('10000000-0000-4000-8000-000000000003','00000000-0000-4000-8000-000000000003','seed-3'),('10000000-0000-4000-8000-000000000004','00000000-0000-4000-8000-000000000004','seed-4');
INSERT INTO public.login_log VALUES (1,'observer','fixture-4@example.test');
CREATE FUNCTION public.ttr_is_member()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO ''
AS $function$ select exists(select 1 from public.profiles where user_id=auth.uid()) $function$;
CREATE FUNCTION public.ttr_is_admin()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO ''
AS $function$ select exists(select 1 from public.profiles where user_id=auth.uid() and role='admin') $function$;
CREATE FUNCTION public.ttr_can_view_login_log()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO ''
AS $function$
 SELECT EXISTS (
  SELECT 1 FROM auth.users WHERE id=auth.uid() AND email='fixture-1@example.test'
 );
$function$;
CREATE FUNCTION public.ttr_validate_review() RETURNS trigger LANGUAGE plpgsql SET search_path TO '' AS $$
BEGIN
 IF TG_OP='INSERT' THEN NEW.created_by:=auth.uid();NEW.created_at:=now(); ELSE NEW.created_by:=OLD.created_by;NEW.created_at:=OLD.created_at; END IF;
 NEW.updated_by:=auth.uid();NEW.updated_at:=now();RETURN NEW;
END $$;
CREATE TRIGGER ttr_validate BEFORE INSERT OR UPDATE ON public.ttr_reviews FOR EACH ROW EXECUTE FUNCTION public.ttr_validate_review();
REVOKE ALL ON FUNCTION public.ttr_is_member(),public.ttr_is_admin(),public.ttr_can_view_login_log() FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION public.ttr_is_member(),public.ttr_is_admin(),public.ttr_can_view_login_log() TO authenticated;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON public.profiles TO authenticated;
CREATE POLICY profiles_read ON public.profiles FOR SELECT TO authenticated USING (user_id=auth.uid() OR public.ttr_is_admin());
ALTER TABLE public.login_log ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON public.login_log TO authenticated;
CREATE POLICY login_log_owner_read ON public.login_log FOR SELECT TO authenticated USING (public.ttr_can_view_login_log());
ALTER TABLE public.ttr_reviews ENABLE ROW LEVEL SECURITY;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.ttr_reviews TO authenticated;
CREATE POLICY ttr_reviews_read ON public.ttr_reviews FOR SELECT TO authenticated USING (public.ttr_is_member());
CREATE POLICY reviews_insert ON public.ttr_reviews FOR INSERT TO authenticated WITH CHECK (public.ttr_is_member() AND created_by=auth.uid());
CREATE POLICY reviews_update ON public.ttr_reviews FOR UPDATE TO authenticated USING (public.ttr_is_member() AND (created_by=auth.uid() OR public.ttr_is_admin())) WITH CHECK (public.ttr_is_member() AND (created_by=auth.uid() OR public.ttr_is_admin()));
CREATE POLICY reviews_delete ON public.ttr_reviews FOR DELETE TO authenticated USING (public.ttr_is_admin());
ALTER TABLE public.challenge_types ENABLE ROW LEVEL SECURITY;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.challenge_types TO authenticated;
CREATE POLICY challenge_types_read ON public.challenge_types FOR SELECT TO authenticated USING (public.ttr_is_member());
CREATE POLICY challenge_types_admin ON public.challenge_types FOR ALL TO authenticated USING (public.ttr_is_admin()) WITH CHECK (public.ttr_is_admin());
ALTER TABLE public.competition_entries ENABLE ROW LEVEL SECURITY;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.competition_entries TO authenticated;
CREATE POLICY competition_entries_read ON public.competition_entries FOR SELECT TO authenticated USING (public.ttr_is_member());
CREATE POLICY competition_entries_admin ON public.competition_entries FOR ALL TO authenticated USING (public.ttr_is_admin()) WITH CHECK (public.ttr_is_admin());
ALTER TABLE public.competitions ENABLE ROW LEVEL SECURITY;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.competitions TO authenticated;
CREATE POLICY competitions_read ON public.competitions FOR SELECT TO authenticated USING (public.ttr_is_member());
CREATE POLICY competitions_admin ON public.competitions FOR ALL TO authenticated USING (public.ttr_is_admin()) WITH CHECK (public.ttr_is_admin());
ALTER TABLE public.officials ENABLE ROW LEVEL SECURITY;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.officials TO authenticated;
CREATE POLICY officials_read ON public.officials FOR SELECT TO authenticated USING (public.ttr_is_member());
CREATE POLICY officials_admin ON public.officials FOR ALL TO authenticated USING (public.ttr_is_admin()) WITH CHECK (public.ttr_is_admin());
ALTER TABLE public.players ENABLE ROW LEVEL SECURITY;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.players TO authenticated;
CREATE POLICY players_read ON public.players FOR SELECT TO authenticated USING (public.ttr_is_member());
CREATE POLICY players_admin ON public.players FOR ALL TO authenticated USING (public.ttr_is_admin()) WITH CHECK (public.ttr_is_admin());
ALTER TABLE public.review_decisions ENABLE ROW LEVEL SECURITY;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.review_decisions TO authenticated;
CREATE POLICY review_decisions_read ON public.review_decisions FOR SELECT TO authenticated USING (public.ttr_is_member());
CREATE POLICY review_decisions_admin ON public.review_decisions FOR ALL TO authenticated USING (public.ttr_is_admin()) WITH CHECK (public.ttr_is_admin());
ALTER TABLE public.team_matches ENABLE ROW LEVEL SECURITY;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.team_matches TO authenticated;
CREATE POLICY team_matches_read ON public.team_matches FOR SELECT TO authenticated USING (public.ttr_is_member());
CREATE POLICY team_matches_admin ON public.team_matches FOR ALL TO authenticated USING (public.ttr_is_admin()) WITH CHECK (public.ttr_is_admin());
ALTER TABLE public.teams ENABLE ROW LEVEL SECURITY;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.teams TO authenticated;
CREATE POLICY teams_read ON public.teams FOR SELECT TO authenticated USING (public.ttr_is_member());
CREATE POLICY teams_admin ON public.teams FOR ALL TO authenticated USING (public.ttr_is_admin()) WITH CHECK (public.ttr_is_admin());
ALTER TABLE public.ttr_sheet_observations ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON public.ttr_sheet_observations TO authenticated;
CREATE POLICY ttr_sheet_observations_read ON public.ttr_sheet_observations FOR SELECT TO authenticated USING (public.ttr_is_member());
ALTER TABLE public.ttr_sheet_snapshots ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON public.ttr_sheet_snapshots TO authenticated;
CREATE POLICY ttr_sheet_snapshots_read ON public.ttr_sheet_snapshots FOR SELECT TO authenticated USING (public.ttr_is_member());
ALTER TABLE public.ttr_supplemental_reviews ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON public.ttr_supplemental_reviews TO authenticated;
CREATE POLICY ttr_supplemental_reviews_read ON public.ttr_supplemental_reviews FOR SELECT TO authenticated USING (public.ttr_is_member());
GRANT SELECT ON public.ttr_analytics_observations,public.ttr_analytics_angle_observations,public.ttr_supplemental_angles_available TO authenticated;
COMMIT;
