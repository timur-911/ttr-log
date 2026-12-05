# Google Sheets supplemental data — import 01

Source: https://docs.google.com/spreadsheets/d/1piThnXxOYQbfd_Zm-Fev4A_vbNj0-4DgURQrNcbGGKc/edit

Read-only supplementary snapshot. No rows inserted into ttr_reviews; no fabricated match, player, or official links. Source cells are the natural observation keys inside each snapshot. Raw bounded ranges retained in JSON. captured_at records database import time, not source edit time. Original sheet is unchanged.

## Counts
- daily_count: 160
- aspect_total: 20
- result_count: 100
- official_angle: 82
- p2p_angle: 5
- other_review: 27
- comment: 4
- player_roster: 155
- player_angle: 66
- assignment: 319

## Reconciliation
- Table 1 + Table 2: 119 reviews, 88 angle challenges. Report: 82 U/AU angles + 5 P2P angles = 87 measurements. One angle measurement missing relative to aggregates.
- Player angles are a separate view, not additional challenges. Equal angle values alone cannot prove case identity. 65 unique-value candidate matches; 1 unmatched player measurements; 0 ambiguous player measurements. No automatic links created.
- Report other reviews preserve source labels including No call; visibility is stored as fraction, height in cm. Do not infer trajectory vs strike or calling role without evidence.
- Assignment data preserves all tables and Call Area, including original TBDs. Does not overwrite operational schedule.
- Daily counts and result counts are separate margins; no fabricated joint day/outcome distribution.
- Later analysis should select one source at a time until verified case-level linking exists.

## Install
Execute import-google-sheets-01.sql in Supabase SQL Editor. Verify kind counts. RLS restricts read to TTR members and denies client writes. Existing TTR records remain unchanged. This release is database preparation only, no dashboard integration.
