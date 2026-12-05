-- Run after import-google-sheets-01.sql. Read-only reconciliation report.
-- No automatic inserts into ttr_reviews, no fabricated match IDs.
WITH snapshot AS (
 SELECT max(id) AS id FROM public.ttr_sheet_snapshots
 WHERE competition_id='chengdu-2026'
 AND spreadsheet_id='1piThnXxOYQbfd_Zm-Fev4A_vbNj0-4DgURQrNcbGGKc'
),
src AS (
 SELECT o.* FROM public.ttr_sheet_observations o JOIN snapshot s ON s.id=o.snapshot_id
 WHERE kind IN ('official_angle','p2p_angle','player_angle','other_review')
),
db AS (
 SELECT r.*, CASE r.calling_official WHEN 'U' THEN u.name WHEN 'AU' THEN a.name END AS caller,
 p.name AS challenger_name, sp.name AS subject_name,
 CASE WHEN r.outcome='inconclusive' THEN 'Inconclusive'
 WHEN r.challenge_target='official' AND r.outcome='unsuccessful' THEN 'Correct call'
 WHEN r.challenge_target='official' AND r.outcome='successful' THEN 'Wrong call' END AS call_result
 FROM public.ttr_reviews r
 LEFT JOIN public.officials u ON u.id=r.umpire_id
 LEFT JOIN public.officials a ON a.id=r.assistant_umpire_id
 LEFT JOIN public.players p ON p.id=r.challenger_id
 LEFT JOIN public.players sp ON sp.id=r.subject_player_id
 WHERE r.competition_id='chengdu-2026'
),
angles AS (
 SELECT s.*, (payload->>'angle')::numeric AS angle,
 CASE kind WHEN 'official_angle' THEN 'official' ELSE 'opponent' END AS target,
 row_number() OVER(PARTITION BY kind,(payload->>'angle')::numeric,
 lower(trim(coalesce(payload->>'official',''))),payload->>'decision' ORDER BY source_cell) AS occurrence
 FROM src s WHERE kind IN ('official_angle','p2p_angle')
),
angle_candidates AS (
 SELECT s.*,
 (SELECT count(*) FROM db d WHERE d.challenge_type_id=4 AND d.measured_angle=s.angle) AS any_angle_count,
 (SELECT count(*) FROM db d WHERE d.challenge_type_id=4 AND d.measured_angle=s.angle AND d.challenge_target=s.target) AS same_target_count,
 (SELECT count(*) FROM db d WHERE d.challenge_type_id=4 AND d.measured_angle=s.angle AND d.challenge_target=s.target
 AND (s.target='opponent' OR (lower(trim(d.caller))=lower(trim(s.payload->>'official')) AND d.call_result=s.payload->>'decision'))) AS exact_count,
 (SELECT jsonb_agg(jsonb_build_object('id',d.id,'match_id',d.match_id,'target',d.challenge_target,'caller',d.caller,'challenger',d.challenger_name,'subject',d.subject_name,'outcome',d.outcome)) FROM db d WHERE d.challenge_type_id=4 AND d.measured_angle=s.angle) AS candidates
 FROM angles s
),
player_candidates AS (
 SELECT s.*,
 (SELECT count(*) FROM angles a WHERE a.angle=(s.payload->>'angle')::numeric) AS report_count,
 (SELECT count(*) FROM src p WHERE p.kind='player_angle' AND (p.payload->>'angle')::numeric=(s.payload->>'angle')::numeric) AS player_count,
 (SELECT count(*) FROM db d WHERE d.challenge_type_id=4 AND d.measured_angle=(s.payload->>'angle')::numeric) AS any_angle_count,
 (SELECT count(*) FROM db d WHERE d.challenge_type_id=4 AND d.measured_angle=(s.payload->>'angle')::numeric
 AND lower(trim(CASE WHEN d.challenge_target='opponent' THEN d.subject_name ELSE d.challenger_name END))=lower(trim(s.payload->>'player'))) AS name_count,
 (SELECT jsonb_agg(jsonb_build_object('id',d.id,'match_id',d.match_id,'target',d.challenge_target,'caller',d.caller,'challenger',d.challenger_name,'subject',d.subject_name)) FROM db d WHERE d.challenge_type_id=4 AND d.measured_angle=(s.payload->>'angle')::numeric) AS candidates
 FROM src s WHERE kind='player_angle'
),
other AS (
 SELECT s.*,CASE lower(payload->>'aspect')
 WHEN 'hidden' THEN 5 WHEN 'centerline' THEN 10 WHEN 'edge ball' THEN 1 WHEN 'edge ball in' THEN 1 WHEN 'edge ball out' THEN 1
 WHEN 'inside the end line' THEN 7 WHEN 'service height' THEN 3 WHEN 'touching the net' THEN 2 END AS aspect_id,
 CASE WHEN payload->>'measurement_unit'='fraction' THEN (payload->>'measurement')::numeric*100
 ELSE (payload->>'measurement')::numeric END AS measurement
 FROM src s WHERE kind='other_review'
),
other_candidates AS (
 SELECT s.*,
 (SELECT count(*) FROM db d WHERE d.challenge_type_id=s.aspect_id
 AND (lower(trim(d.caller))=lower(trim(s.payload->>'official')) OR (s.payload->>'decision'='No call' AND (d.umpire_id IN (SELECT id FROM public.officials WHERE lower(trim(name))=lower(trim(s.payload->>'official'))) OR d.assistant_umpire_id IN (SELECT id FROM public.officials WHERE lower(trim(name))=lower(trim(s.payload->>'official'))))))
 AND (s.payload->>'decision'='No call' OR d.call_result=s.payload->>'decision')
 AND (s.measurement IS NULL OR (s.aspect_id=3 AND d.measured_height=s.measurement) OR (s.aspect_id=5 AND (d.minimum_ball_visibility=s.measurement OR d.ball_strike_visibility=s.measurement)))) AS possible_count,
 (SELECT jsonb_agg(jsonb_build_object('id',d.id,'match_id',d.match_id,'caller',d.caller,'outcome',d.outcome,'target',d.challenge_target,'height',d.measured_height,'min_visibility',d.minimum_ball_visibility,'strike_visibility',d.ball_strike_visibility)) FROM db d WHERE d.challenge_type_id=s.aspect_id) AS candidates
 FROM other s
),
result AS (
 SELECT sheet,source_cell,kind,payload,
 CASE WHEN exact_count>=occurrence THEN 'CANDIDATE_MATCH'
 WHEN any_angle_count=0 THEN 'ANGLE_ABSENT'
 WHEN exact_count>0 THEN 'MULTIPLICITY_REVIEW'
 ELSE 'CONFLICT_REVIEW' END AS reconciliation_status,
 exact_count AS match_count,candidates
 FROM angle_candidates
 UNION ALL
 SELECT sheet,source_cell,kind,payload,
 CASE WHEN report_count=0 AND any_angle_count=0 THEN 'PLAYER_ONLY_ANGLE_ABSENT'
 WHEN report_count>1 OR player_count>1 OR any_angle_count>1 THEN 'AMBIGUOUS_REVIEW'
 WHEN name_count=1 THEN 'CANDIDATE_PLAYER_MATCH'
 WHEN any_angle_count=0 THEN 'OVERLAPS_REPORT_ANGLE_ABSENT'
 ELSE 'PLAYER_LINK_REVIEW' END,
 name_count,candidates FROM player_candidates
 UNION ALL
 SELECT sheet,source_cell,kind,payload,
 CASE WHEN aspect_id IS NULL THEN 'UNKNOWN_ASPECT'
 WHEN payload->>'decision'='No call' THEN 'NO_CALL_REVIEW'
 WHEN possible_count=0 THEN 'OTHER_POSSIBLY_ABSENT'
 WHEN possible_count=1 THEN 'OTHER_CANDIDATE_MATCH'
 ELSE 'OTHER_AMBIGUOUS_REVIEW' END,possible_count,candidates
 FROM other_candidates
)
SELECT * FROM result
ORDER BY CASE reconciliation_status WHEN 'ANGLE_ABSENT' THEN 0 WHEN 'PLAYER_ONLY_ANGLE_ABSENT' THEN 1 WHEN 'OTHER_POSSIBLY_ABSENT' THEN 2 ELSE 3 END,
sheet,substring(source_cell from '[0-9]+')::int,source_cell;
