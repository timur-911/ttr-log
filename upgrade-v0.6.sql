BEGIN;
ALTER TABLE public.ttr_reviews ADD COLUMN IF NOT EXISTS visibility_aspect text;
ALTER TABLE public.ttr_reviews ADD COLUMN IF NOT EXISTS ball_strike_visibility numeric(5,2);
UPDATE public.ttr_reviews SET visibility_aspect='minimum' WHERE challenge_type_id=5 AND visibility_aspect IS NULL AND minimum_ball_visibility IS NOT NULL;
ALTER TABLE public.ttr_reviews DROP CONSTRAINT IF EXISTS ttr_visibility_aspect_check;
ALTER TABLE public.ttr_reviews ADD CONSTRAINT ttr_visibility_aspect_check CHECK (
 (visibility_aspect IS NULL OR (challenge_type_id=5 AND visibility_aspect IN ('minimum','strike')))
 AND (ball_strike_visibility IS NULL OR (challenge_type_id=5 AND visibility_aspect IS NOT DISTINCT FROM 'strike' AND ball_strike_visibility BETWEEN 0 AND 100))
 AND (minimum_ball_visibility IS NULL OR (ball_strike_visibility IS NULL AND visibility_aspect IS DISTINCT FROM 'strike'))
);
COMMIT;
NOTIFY pgrst, 'reload schema';
