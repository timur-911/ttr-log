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
