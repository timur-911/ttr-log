# TTR Log — Chengdu 2026

1. Upload `index.html` and `app.js` to the root of your GitHub repository.
2. Settings → Pages → Deploy from a branch → main → / (root) → Save.
3. Open the Pages URL and sign in using the Supabase Auth accounts already created.
4. Select day, table and scheduled match. For future days, an administrator must confirm teams and officials in the observation context before observers enter reviews. Refresh data after updating assignments.
5. Test with both accounts in separate browsers: save a clearly marked test record, verify it appears in the shared journal, export, and delete the test record as admin.

The deployed SQL schema is required. No secret key is included. Access is governed by existing RLS policies. The app uses CDN-hosted Supabase and SheetJS libraries and requires network access. Failed saves retain the current form in memory; do not close or reload the page before retrying. No persistent offline queue is implemented. Duplicate detection is advisory, not a database uniqueness guarantee. Existing spreadsheet observations are not imported. XLSX reports reproduce the five result categories, not the exact original workbook formatting.

## v0.3 — PDF schedule import

Upload all four application files to GitHub Pages (README optional). No database migration is required. Sign in as admin, open New TTR → Administrator: confirm / update match teams and officials → Import daily umpire schedule (PDF). Choose a daily PDF with a selectable text layer in the Chengdu daily schedule layout. Review the detected rows and click Apply schedule, then confirm. Both observers should finish any unsaved review and click Refresh data before entering another review.

Only T1 and T2 are processed. Existing slots are matched by competition, date, time and table. The importer changes teams, group/stage, U/AU and time qualifier, but preserves session numbers from the general schedule, IDs and existing review records. Unknown names, unknown slots, incomplete layouts and changes of team identity on slots already containing reviews are rejected. Updates run one slot at a time; an interrupted import may be partially applied. Select the same PDF again to retry (unchanged rows are skipped). Do not import while either observer is saving a review. No PDF is uploaded to Supabase. PDF.js is loaded from CDN, so internet access is needed. Scanned PDFs and different layouts (including potentially final-stage layouts) are not supported by this version. Parser validated against text coordinates extracted from the Day 1 and Day 2 PDFs; actual PDF.js browser extraction and database writes have not been end-to-end tested.

## v0.4 upgrade
1. Run `upgrade-v0.4.sql` once in Supabase SQL Editor BEFORE publishing the new frontend. Existing rows remain unchanged.
2. Upload index.html, app.js and schedule-import.js to GitHub Pages. Do not upload SQL or private credentials to the public site.
3. Team match total counts all saved reviews regardless of individual match or observer. The displayed next number is an estimate; export numbers are derived from server creation time and ID, not immutable identifiers. Deleting a record changes totals and derived numbers.
4. Individual match number 1–5 is required for new entries. Odd matches use schedule U/AU, even matches reverse the crew. Schedule rows are stored in match 1 order. The observer must select the correct individual match (including when no TTR occurred in previous matches). Old records are not automatically corrected. When editing old records without a match number, explicitly select the actual number and verify roles.
5. Minimum Ball Visibility is optional for Service Hidden only, interpreted as a percentage (0–100, up to two decimals), exported in all formats. Blank means unknown.

## v0.5 — P2P
P2P unchecked: Subject player follows Challenger and is disabled. P2P checked: select an opponent from the other team; Calling official displays None and is stored as SQL NULL. Existing challenge_target values and report categories remain unchanged. No database migration is needed. P2P is restored when editing an existing review. For non-P2P historical records with differing subject/challenger, saving an edit uses the new same-player rule; untouched records remain unchanged.

## v0.5.1
When P2P is unchecked, the disabled Subject player selector displays None. For compatibility with the existing NOT NULL database field and validation trigger, the stored subject_player_id still equals challenger_id for new non-P2P records. Journal/export retain the stored values; no database migration is required.

## v0.5.2
P2P is disabled until Challenger is selected. Clearing Challenger resets P2P and disables Subject player (None). Editing a saved P2P record restores the challenger before enabling P2P. No database migration is required.

## v0.6 — Service Hidden visibility
Run upgrade-v0.6.sql in Supabase before publishing. Two radio options precede Challenge outcome; default Minimum, optional measurement 0–100% with two decimal places on blur/save. Switching aspect clears the previous input. Existing minimum measurements are preserved. The selected aspect and separate numeric columns are included in journal and all exports. Old frontend remains compatible during migration.

## v0.6.1
The selected Service Hidden visibility measurement is required in the form, including when the review outcome is Inconclusive. Zero remains valid. Other challenge types do not require visibility. Existing records are unchanged; editing an older Service Hidden record requires entering a measurement. No database migration is needed for this frontend validation.

## v0.6.2
Service Hidden rules: fault + minimum = 00.00 (read-only); fault + strike = 0–99.99; legal + minimum = 0.01–100; legal + strike = 100.00 (read-only). Inconclusive retains required manual 0–100 input. Changing decision or aspect clears stale manual input; the edit form restores the saved value unless the current rule fixes it automatically. Validation is in the frontend; no migration required. Existing database rows are not rewritten.

## v0.6.3
For all ten challenge types an inconclusive TTR decision automatically sets and locks Challenge outcome to Inconclusive. For conclusive Service Hidden, the outcome is automatically Successful when minimum visibility is nonzero or strike visibility is 100; otherwise Unsuccessful. The outcome remains blank until a valid measurement is available. This applies equally to official and P2P challenges as requested. Other conclusive challenge types retain manual Successful/Unsuccessful selection. Existing rows are unchanged until edited and saved. No SQL migration; frontend enforcement only.

## v0.6.4
Service Toss Height and Angle now automatically derive outcome for conclusive decisions: height below 16 cm or angle above 30° is Unsuccessful; otherwise Successful. Fault restricts height to 0–15.99 cm and angle to 30.01–180°. No additional Legal decision restrictions are imposed. Measurement required for conclusive decisions; optional for Inconclusive, whose outcome takes priority. Input is validated to hundredths and formatted on blur/save. Both P2P and official challenges follow the same requested calculation. No schema migration; historical data unchanged.

## v0.6.5
Measured height and angle are required whenever their respective challenge type is selected, including Inconclusive. Inconclusive still automatically determines outcome. Inactive measurement inputs remain disabled and not required. The review decision grid aligns labels and equal-height controls at the top, with measurement hints below. Existing records are unchanged; no schema migration.

## v0.6.6
Legal Service Toss Height requires 16.00 cm or more; Legal Service Toss Angle requires 0.00–30.00°. Fault ranges and mandatory measurement for Inconclusive remain unchanged. No schema migration; existing rows are not rewritten.

## v0.6.7
Journal displays Added (UTC+8) as the first column, based on the original server created_at timestamp, formatted in Chengdu local time (Asia/Shanghai) with date and seconds. Editing does not change the original creation time. Existing newest-first sorting and raw export timestamps are unchanged. No migration.

## v0.6.8
Journal Added (UTC+8) displays only HH:mm:ss; the separate match Date column remains unchanged. Sorting and raw export timestamps are unchanged. No migration.

## v0.6.9
Shared journal adds a Date filter populated from competition match dates (All dates by default). It combines with Table and Search and preserves the selected date during refresh/realtime updates. It filters by match_date, not the timestamp of entry. Statistics and exports continue to use the full review dataset. No database migration.

## v0.6.11
Journal Added (UTC+8) again displays the actual creation date and time, in YYYY-MM-DD HH:mm:ss format and Chengdu timezone, from created_at. The separate match Date column and filtering by match date remain unchanged. No database migration.

## v0.7.0
Statistics includes a D3.js true-angle ray plot for Service Toss Angle, based on live measured_angle records from Supabase. Vertical 0°, dashed 30° limit, clockwise angle magnitudes (direction not collected), legal/above-limit colors, calling-official, target and angle filters, keyboard/pointer selection, linked observations list. Unknown callers stay unknown; P2P records are separate by default; inconclusive and missing measurements excluded. Existing table filter applies. No DB migration; D3 pinned to 7.9.0 CDN.

## v0.7.1
Angle visualization supports independent live TTR Log, bundled Google Sheets Report snapshot, and local CSV import sources. Report imports use B/C/D (official angle/name/decision), F (P2P angle) and numeric A observation numbers; no table or match date attribution is inferred. Snapshot/upload ignore Statistics table filter. Sources are never merged to avoid duplicate counts. Upload is read-only, browser-session only; export Report tab as CSV and select file. The snapshot contains 34 official and 2 P2P measurements from the supplied Report, not the separately listed player measurements (potential overlaps). No database migration.

## v0.7.2
Statistics angle visualization has a manual Refresh Google Sheets data button. It fetches the original link-shared Report tab via Google's CSV export endpoint, bypasses browser cache, validates the Report layout, replaces the in-memory Google Sheets dataset on success, and reports count and Chengdu time of the last successful refresh. On failure it retains the previous dataset and CSV import remains available. No sharing settings or database records are modified. Direct browser access depends on Google export availability and CORS; no API key or secret is embedded.

## v0.7.3
Angle ray tooltip and interactive observation detail show the measured angle without delta; the observation list retains delta. U/AU calls are the default target for all sources; P2P and all challenges remain selectable. Refreshing the current Google Sheets source preserves the selected target.

## v0.7.4
Manual Google Sheets refresh and Report CSV import now reset the angle filters to All challenges, All officials and All angles, making both Report B (U/AU) and F (P2P) measurements visible immediately. Refresh status reports the separate U/AU and P2P counts. Initial page default and explicit source changes still select U/AU; users can filter either target independently.

## v0.7.5
Updated bundled Report snapshot (2026-12-03, 47 U/AU + 3 P2P). All challenges is the default for Google Sheets; opening Statistics and selecting Report triggers a fresh request. Automatic refresh preserves filters and source; manual refresh resets filters. The saved copy is explicitly marked if no successful live request has occurred. Previous data survives network errors.

## v0.7.6
The geometric angle chart has a right-side calling-official highlight list: selecting a name emphasizes all matching rays and dims others without removing them. Click again or All officials / reset to clear. P2P is a separate highlight group. Total, green (≤30°), and red (>30°) counters describe the current filtered dataset; each name button and the selected group summary show green/red counts. Hovering individual rays retains the group highlight. No database changes.

## v0.7.7
Angle chart counters use Total challenges / Legal / Fault; selected-official summaries and accessible button labels use the same terminology. Counting logic and colors unchanged.

## v0.7.8
Removed the separate official highlight buttons. Existing individual observation buttons retain hover/focus inspection of a single ray; clicking any observation toggles highlighting all observations of that official (or the P2P group). Other rays stay dimmed. The selected group summary and overall Total challenges / Legal / Fault counters are retained. Clicking another observation of the same official clears the group; selecting a different official switches the group. Direct ray click remains individual inspection.

## Schedule importer v0.5
Derive match-table column widths from PDF Table 1 and Table 2 header positions. The Day 6 three-table layout has a 154.6 pt pitch versus 122.2 pt in the four-table layout. Keep the first table's known template origin, reject missing or implausible headers, and retain preview and existing-record safeguards. Re-import the official PDF as admin to apply the changes to Supabase.

## v0.7.9
Service Toss Angle: selecting a named calling official (observation click or Calling official filter) displays the arithmetic mean of that official's measured Fault angles (>30°), with a blue dashed reference ray and sample size. Mean requires at least 2 Fault observations; otherwise show a dash and focusable information tooltip. The mean uses all Fault observations within the current source/official/target scope, independent of the geometric angle-range filter. Horizontal bar view offers descending Total challenges (stacked Legal/Fault), Fault challenges, or Mean Fault angle; insufficient means are shown last with a dash and tooltip. P2P and unidentified officials are excluded from official comparisons. Bar view ignores/disables the geometric angle range filter. Existing ray interaction retained.

## v0.7.10
Added Adjusted Mean Fault angle as the fourth horizontal bar metric. Fixed exploratory shrinkage k=5: (n × raw mean + k × overall Fault mean)/(n+k). Baseline is observation-weighted across named U/AU faults in the current source (and table scope for live data), including single observations, independent of the selected official. P2P and unknown officials excluded. Minimum two faults for displayed estimates; insufficient samples last. Hover shows both means, n, baseline and k. Blue bars and overall-mean marker distinguish the adjusted metric. This is a descriptive smoothed estimate, not a measure of umpire competence.

## v0.7.11
Added Mean fault service angle to the KPI row, using the arithmetic mean of measured angles >30° from exactly the same filtered observations as Total challenges / Legal / Fault (including P2P in geometric view when selected, and named U/AU only in bar view). Display — for zero faults. The aggregate descriptive KPI does not impose the two-observation threshold used for individual official comparisons. Four columns on desktop, two on narrow screens.

## v0.7.12
Mean Fault angle and Adjusted Mean Fault angle now use horizontal observed min–max ranges with a vertical mean marker, starting at the 30° legal limit. The adjusted marker may lie outside the actual observed range; it is not clipped or confused with a confidence interval. One Fault is shown as a dot, with no mean and the existing insufficient-sample information; no Fault has no range. Hover/focus shows min, max, raw mean, n and adjusted parameters when applicable. Count modes retain horizontal count bars. Sort order and filters unchanged.

## v0.7.13
Adjusted Mean Fault angle requires at least 3 Fault observations. For smaller samples, the observed range and adjusted marker are hidden, with a dash and information tooltip; rows remain visible at the bottom. Raw mean still requires 2. Overall reference continues to include every named U/AU Fault observation. k=5 unchanged; three observations do not mathematically guarantee an adjusted estimate inside the observed range.

## v0.7.14
Geometric angle plot: Include P2P checkbox in the top-right corner, unchecked by default for all sources. Checked includes P2P alongside U/AU within other active filters; unchecked shows U/AU only. Synchronizes with the existing Challenge target selector (including P2P-only). Ray list and KPI counts/mean share the same selection. Source changes, manual Report refresh and CSV import reset to U/AU only. Checkbox hidden in bar view, where named official comparisons exclude P2P as before. No records modified.

## v0.7.15
Added Fault angle range select above the horizontal comparison (Fault challenges, Mean Fault angle, Adjusted Mean Fault angle), default All Fault angles; bands (30,32], (32,35], (35,40], (40,180]. Filter applies to actual observations, KPIs, min/max, sample-size thresholds and mean estimates; Total challenges and geometric plot unaffected. Raw mean view replaces the 30° vertical reference with the observation-weighted pooled mean of the corresponding filtered named U/AU Fault observations. Adjusted mean retains 30° reference and uses a band-specific pooled baseline independent of individual official selection.

## v0.7.16
Mean Fault angle range plot now uses a continuous gold dashed pooled-mean line across the chart, with a numeric label above the axis. It replaces the per-row blue reference markers and does not draw a 30° threshold line. Baseline remains the observation-weighted mean of all matching named U/AU Fault measurements, including single observations, respecting active filters. Adjusted plot unchanged.

## v0.7.17
Fault angle range selector is always visible, including default geometric and Total challenges views. Selecting a specific band filters all views and KPI counts to its Fault observations, and temporarily disables the geometric Legal/Fault range selector to avoid conflicting filters. All Fault angles restores the original view scope (including Legal observations where applicable). Existing mean reference and P2P logic retained.

## Day 7 schedule importer
Supports two time columns (T1 and T2/T3), placement stage labels and TBD teams. Existing T1/T2 slots are matched in chronological order only when daily slot counts match; changed times are previewed and protected against existing TTR records. TBD preserves any already known teams. Preview and confirm before database update. Only T1/T2 imported as before.

## Day 7 missing slot fix (schedule importer v0.5.2)
The initial general schedule contains 9 T1/T2 matches on 5 December, while the actual PDF contains 10. The missing 14:00 T1 FRA/TPE slot is now previewed as Create new slot; session 13 verified against existing T2 14:00. All other rows match exact date/table/time; no positional reassignment, deletion or arbitrary slot insertion. Admin confirmation required. Repeat import matches the newly created slot instead of inserting again. Existing RLS and unique slot constraint apply.

## v0.7.18
Removed the orange 30° reference line from Adjusted Mean Fault angle; retained the blue pooled-mean reference and all calculations. Other views unchanged.

## v0.7.19
Challenger options are restricted to players from the current team match and selected discipline: MS/MD male, WS/WD female, XD/Not recorded unrestricted by sex. Changing discipline preserves an eligible challenger, otherwise clears it and disables P2P until a new challenger is selected. P2P subject is likewise discipline-filtered and must belong to the opposing team. Editing restores the saved discipline before populating player options. Save validates eligibility; historical records are not automatically rewritten. Frontend only, no SQL migration.

## v0.7.20
Shared journal displays Calling official immediately after the AU column: U or AU from the recorded call, dash for P2P, Unknown for missing or unrecognized official call roles. No inferred roles or historical data changes.

## v0.7.21
Shared journal Calling official column displays P2P instead of a dash for player-to-player challenges.

## v0.7.22
Service Toss Angle displays the last successful data refresh for the selected source above the KPIs, in Chengdu time (UTC+8), with seconds. Google Sheets uses successful CSV retrieval/parse time; live TTR Log uses successful database review retrieval time passed from loadReviews, not chart render time; CSV uses successful import time. Bundled snapshot shows its known date without fabricating a time. Failed refreshes and filter changes do not advance timestamps. These are retrieval/import times, not external source edit times.

## v0.7.23 — TTR Analytics Observatory v0.1
New Dashboard tab: read-only Operational Dashboard backed by existing authenticated Supabase review data. Separate analytics-core.js normalizes observations and defines metrics, filters and data-quality checks; dashboard.js renders KPI cards, daily stats, challenge summary, U/AU and P2P decisions, measured angle/height, players and recent reviews. Independent date/table/target filters. Rates exclude inconclusive; U/AU confirmed is unsuccessful recorded challenge, P2P correct is successful recorded challenge (existing outcome semantics). No Sheets merge or double counting. Existing Statistics and entry workflows retained. No migration. Initial integration uses existing SPA; Observable Framework and broader research modules are later steps.

## v0.7.24
P2P Service angle legal (decision 41) now automatically sets Challenge outcome to Unsuccessful after a valid measurement, including editing existing records. Official-target, fault and inconclusive rules remain unchanged. Run upgrade-v0.7.24.sql in Supabase SQL Editor to correct historical P2P legal records; the generated report category updates automatically. No schema migration required. Refresh both observers after deploying and applying SQL. The complementary P2P angle fault rule is not changed in this narrowly scoped release.

## v0.7.25
P2P legal Service toss height (31), angle (41) and Service hidden (51) set Unsuccessful after valid measurement. Hidden applies to both Minimum and Strike visibility aspects. Official-target, fault and inconclusive logic unchanged. Run upgrade-v0.7.25.sql to correct historical records across all three aspects (supersedes v0.7.24 data correction; safe to repeat). No schema change. Generated report categories follow corrected outcomes.

## v0.7.26 — Analytics Observatory v0.2
AS-01–08 Challenge Aspect Explorer: selectable row/column cross-tabs and aspect filter (date, table, external/internal outcome, P2U/P2P, challenger, subject, calling official, discipline). Internal outcome and calling official exclude P2P. AS-09–12 Service Lab: four separate measurement definitions, descriptive statistics, min/max quartile plot, threshold-aware range counts, grouped comparisons and observation-level table. Supabase only; visibility uses explicitly recorded minimum/strike aspect, excludes missing/invalid and nonconclusive values, notes auto-set endpoints. Existing Statistics unchanged. No SQL migration.

## v0.7.27 — Analytics Observatory v0.3
Service Lab detailed quartiles collapsed by default: Q1/Q3/IQR/sample SD, observed-range box plot, and grouped quartile table. Main summary and distribution remain visible. Independent Slice Charts module supports categorical counts and four measured aspects, selectable group and comparison series, grouped/stacked/100% stacked bars as appropriate, count/legal/fault/fault share/mean/median/signed margin. Non-additive values cannot be stacked. Null measurements remain unavailable. Full values with sample sizes available; >12 series requires a lower-cardinality dimension rather than hiding data. Global filters inherited; no database writes or schema changes.

## v0.7.28 — Analytics Observatory v0.4
Four top-level Operational Dashboard tabs: Umpire, Aspect (default), Team, Player. Shared date/table/target filters retained; each tab has a remembered entity filter, thematic summary, aspect matrix (except Aspect), and themed defaults for Slice Charts, cross-tabs and Service Lab. Umpire is P2U only, attributed to calling official; Team derives challenger team from competition_entries, not match team A/B or player name. Player groups by challenger. Related sections shown per theme; common daily, recent, quality and methodology retained. No database writes or migration.

## v0.7.29 — Analytics Observatory v0.4.1
Inline horizontal data bars alongside count and percentage values in comparative Dashboard tables, including selected slice summary, aspect cross-tabs, daily stats, umpire/player summaries and Service Lab count columns. Counts share one maximum per table (excluding explicit grand totals); percentages use 0–100%. Correct/successful/legal green, wrong/unsuccessful/fault red, inconclusive gray, P2P gold, other counts blue. Missing values, raw measurement statistics and observation journals are not decorated. No data or schema changes.

## Schedule importer v0.5.3
Supports the Day 8 portrait single-table schedule (06 Dec 2026), whose banner/date is raster-only. Validates all five exact final-day times, stages, team pairs and qualifiers before preview, reads U/AU only from Table 1 and excludes Reserve/Call Area. Uses existing slots; no inserts or schema changes for Day 8.

## v0.7.30
Removed the Origin text label from the Service Toss Angle geometric diagram. Geometry and measurements are unchanged.

## v0.7.31 — Login Log
Requires the previously installed Supabase login_log table, ttr_log_login() and ttr_can_view_login_log() RPCs and owner-only SELECT RLS. On authorized TTR startup (including restored sessions), call the server-side session-deduplicated audit function. Server permission controls the hidden Login Log tab; check again before reading latest 500 records. No tokens, passwords or IPs saved by this feature. Audit failure is surfaced separately and does not block TTR entry. Existing sessions first seen after deployment have registration time, not original login time. Failed auth attempts remain in Supabase Auth Audit Logs. No client-side role or email grants access. Backend SQL already executed by administrator; actual browser/DB integration must be verified after deployment.

## v0.7.32 — Combined angle analytics
Statistics defaults to reconciled Supabase view `ttr_analytics_angle_observations`, all targets including unidentified target; original TTR Log, Google Report and uploaded CSV remain selectable. Original ray geometry and calling-official estimators unchanged. Dashboard angle measurement source affects Service Lab, measurement Slice Charts and angle service summary only. Operational challenge counts remain original. Combined angle geometry accepts measured values even with unknown challenge outcome, excludes explicit inconclusive. Subject player/team links from unique angle matches remain candidates. Specific date/table/target filters exclude observations without matching context; unknown context retained in all-scope. Refresh failures retain last successful combined data and display warning; no silent source substitution. No raw review writes.

### Schedule importer v0.5.4
Treat SIN and SGP as equivalent association codes for official matching in all supported schedule layouts. Full name and unique match remain required; database association codes remain unchanged. Tested both aliases, unrelated code rejection and ambiguity rejection.

## v0.7.33 — Unified Dashboard source
Dashboard defaults to `public.ttr_analytics_observations` (security-invoker view), combining all original reviews and reconciled supplemental observations. Pending records remain excluded. The original-data switch applies to the whole Dashboard. In Combined mode player/team tabs use subject attribution (provisional unique-angle links labelled), while original mode preserves challenger attribution. Unknown target, outcome, date and table are not imputed; decision rates use known conclusive outcomes only. Recent records exclude unknown timestamps. The separate Statistics angle visualization and journal/export remain unchanged. No silent fallback on failed refresh.

## v0.7.34 — Decision Efficiency Index
Umpire Selected slice summary adds Calls (n) and DEI, a statistically grounded index accounting for observed accuracy and conclusive sample size. Ranked by unrounded DEI descending; ties by conclusive calls descending and name. Unknown official and n=0 return no index. P2P, inconclusive and unknown outcomes excluded. Info link opens `dei.html`, a standalone English methodology page with calculator using the same shared DEI calculation. No database changes. DEI describes reviewed calls, not total officiating performance.

## v0.7.36 — Call retention convention
Umpire Selected slice summary: Calls, Correct, Wrong, Correct / known outcome and DEI. Correct is an original P2U call retained (unsuccessful or inconclusive); Wrong is a successful P2U challenge. Unknown outcomes count in Calls but not DEI or retention denominator. Raw inconclusive outcomes remain unchanged and visible in recorded-outcome analytics; measurements still exclude inconclusive. Challenger outcome groups unsuccessful and inconclusive as unfavorable. DEI methodology page updated without revealing exact method. No database changes.

## v0.7.37 — Separate inconclusive display
Umpire summary and calling-official table display Correct, Wrong and Inconclusive separately. DEI and Retained / known outcome continue to count inconclusive P2U calls as retained. No change to calculation or database. Unknown outcomes remain in Calls but are excluded from rates and DEI.

## v0.7.38 — Shared bar origins and DEI sample guidance
All Dashboard inline table bars precede numeric labels, ensuring identical left origins and fixed track widths within each column at each breakpoint. DEI remains calculated from one known outcome, with scores muted below five; hover text and methodology describe preliminary comparison from ten and more informative estimates around 30–50. No hard cutoff, no calculation or database changes.

## v0.9.0-ui — UI refresh (21.12.2026)
Frontend only; no database, RLS or Supabase changes; RC12 (0.9.0-rc12) runtime logic retained. New login screen; header with selected tournament, TTR regulations link and user line (name · role · last update). New Tournament page (event selector, Chengdu roster, TTR MOs per date, PDF daily umpire schedule import moved from New TTR). New TTR: regulation challenge types 1–10 with Normal order / Frequent first, Review details layout with Points score and Game No., two unsuccessful reviews limit per player/pair. Statistics renamed Quick Stats; Service Toss Angle moved to a Dashboard tab. Released as d8ab621 from Staging 532569c; record, checks and rollback: ttr-log-staging docs/releases/2026-12-21-ui-refresh.md.
