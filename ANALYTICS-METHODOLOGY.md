# TTR Analytics Observatory — Metric catalogue v0.1

## Scope
Authenticated Supabase ttr_reviews, joined to team_matches, officials, players, challenge_types. One row per review, no Google Sheets merge. Match date is schedule date; retrieval time is not source edit time. All dashboard metrics inherit date/table/target filters. Unknown context is flagged, never fabricated.

## Metrics
| Metric | Numerator | Denominator |
|---|---|---|
| Total challenges | All selected review rows | — |
| Service-related share | Rows with service_related challenge type | All selected rows |
| U/AU confirmed rate | Official-target unsuccessful challenges | Official-target conclusive challenges |
| P2P successful rate | Opponent-target successful challenges | Opponent-target conclusive challenges |
| Inconclusive | Rows with outcome inconclusive | — |
| Angle fault measurements | Conclusive measured angle >30° | Valid conclusive angle measurements |
| Height fault measurements | Conclusive measured height <16 cm | Valid conclusive height measurements |

Rates with zero denominator are unavailable. The decision rates reflect recorded challenge outcomes, not independently adjudicated ground truth or overall officiating accuracy. The existing P2P outcome convention is retained; semantic validation against decision labels is a later task. Do not infer full match exposure or zero challenges from unsampled matches. Measurement summaries exclude inconclusive. Data quality flags may overlap. No rankings of competence.

## Next iterations
Reconcile Supabase versus Report snapshots by stable case identifiers before merging. Extend teams, assignments and exposure, service visibility, confidence intervals, threshold analysis, and cross-filtering. Separate source adapters and metric tests before Observable Framework migration. Research Observatory follows operational validation.

## Outcome correction v0.7.24
P2P Service angle legal (decision 41) is Unsuccessful. Historical Supabase rows require upgrade-v0.7.24.sql; generated report categories and outcome-based dashboard metrics follow the corrected rows. P2P angle fault and other aspects are unchanged pending separate rule decisions. Google Sheets records are not modified by this migration.

## Outcome correction v0.7.25
P2P legal decisions 31 (height), 41 (angle), 51 (hidden) are Unsuccessful; SQL upgrade-v0.7.25.sql corrects existing rows, including earlier angle correction. Both hidden measurement aspects covered. Other outcome rules and Sheets unchanged.

## v0.2 — Analytics slice catalogue
AS-01 total aspect counts; AS-02 aspect/date; AS-03 aspect/table; AS-04 aspect/external outcome; AS-05 aspect/internal outcome; AS-06 aspect/target; AS-07 aspect/challenger/outcome; AS-08 aspect/calling official/internal outcome. For the latter two choose an aspect then rows challenger/official and columns external/internal outcome. Internal outcome and official cross-tabs include P2U only. Counts are observations, not exposure-adjusted rates.

AS-09 angle degrees legal <=30; AS-10 height cm legal >=16; AS-11 trajectory minimum visibility % legal >0 (recording convention); AS-12 strike visibility % legal =100 (recording convention). Do not combine visibility aspects. Explicit visibility_aspect required; missing/ambiguous historical rows excluded. Valid conclusive values only. Legal classification comes from measurement, not stored outcome. Signed margins: 30-angle, height-16, trajectory-0, strike-100; equality at trajectory threshold is fault, equality elsewhere legal. Sample SD n−1; quartiles linearly interpolated at (n−1)p. Distribution intervals open left, closed right except singleton boundaries at zero and threshold; no overlap. Visibility endpoints may be auto-filled by application rules and should not be interpreted as independent precision measurements. Group by day/table/challenger/subject/calling official/discipline/target/external outcome. P2P has no calling official; not applicable bucket retained for measurement comparisons. Recorded outcomes reflect existing rules and may not agree with measurement-derived legality; no historical corrections in this release.

## v0.3 — Slice Charts
Chart cells group by two distinct dimensions, optionally filter one categorical aspect or select one measured parameter. Counts include all selected reviews; measured statistics use valid conclusive observations. Internal outcome / calling official restrict chart to P2U. Percent-stacked counts divide by observations in each group; fault share divides by valid measurements in each cell. Means, medians, rates and signed margins are grouped only; no summing non-additive metrics. Signed margins use a shared zero baseline. Empty mean/rate cells are unavailable, not zero. Full chart data shows sample sizes. High-cardinality (>12) series are not plotted; full table remains available. Quartile detail collapsed by default, IQR = Q3−Q1.

## v0.4 — Thematic dashboard
Umpire = recorded calling U/AU, official-target only. Aspect = challenge type. Team = competition_entries.team_code for challenger_id; each review counted once, missing team flagged as Unknown team. Player = challenger; subject player remains a distinct chart dimension. Entity filter applies across thematic page in addition to shared date/table/target. Umpire with P2P global filter intentionally has no observations. Success rate for team/player/aspect = successful / (successful + unsuccessful); Umpire correct rate = unsuccessful official challenge / conclusive official challenges. No exposure denominator or competence ranking. Team roster membership is competition-specific. Default tab Aspect.

## Inline table bars v0.4.1
Count bars use a single maximum across comparable count cells within each rendered table; the explicit cross-tab grand total is excluded. Rate bars always use 0–100%. Zero has an empty track, missing rates have no bar. Colors encode the column's recorded outcome or count category; not independent estimates of competence. Bars do not alter numeric values.
