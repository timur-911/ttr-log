# RBAC-09 — Browser Authorization Regression

Status: COMPLETED for isolated Staging Chromium browser acceptance, 2026-12-15 (GitHub UTC log date).

## Evidence
- Staging commit 339f194e8d554b8f852b8a67f3e13d1b97720994.
- Browser [run #3](https://github.com/timur-911/ttr-log-staging/actions/runs/49624883027): completed/success, 29 PASS / 0 FAIL, Chromium 141.0.7390.37, Ubuntu 24.04.
- Staging unit [run #3](https://github.com/timur-911/ttr-log-staging/actions/runs/49624883010): 406/406 PASS.
- Browser run #1: incompatible Ubuntu 26.04 runner; no browser execution. Run #2: 22 PASS / 7 FAIL; test setup issues. Run #3: all passed after selecting the required match and expanding Notes. No application changes required.
- BR-CI-01, BR-02, BR-03, BR-04 closed.

## Acceptance
B01 anonymous six routes; B02 five accounts navigation/journal and analytics; B03 observer direct URL; B04 own/foreign edit routing; B05 four writers create; B06 own edit; B07 administrator foreign edit/delete; B08 owner log; B09 four nonowner denials; B10 three roles CSV/JSON/XLSX downloads; B11 manual schedule update; B12 synthetic PDF preview/apply; B13 downgrade/promotion; B14 missing profile; B15 owner membership; B16 account switching/cache; B17 direct mock API denial with unchanged state. All 29 cases PASS.

## Boundaries and next gates
Actual Chromium against local HTTP checkout of staging, isolated synthetic storage. Browser routes serve pinned CDN libraries locally; unexpected external requests and uncaught page errors fail tests. No real PostgREST, Supabase Auth, database concurrency, deployed Pages network performance, or cross-browser acceptance is established by this suite. 471 distinct automated assertions/scenarios from RBAC-08 plus 29 browser scenarios (different test granularities, not independent acceptance criteria). Full real Supabase integration, performance regression, backup/restore, and explicit release approval remain required. No production deployment or database changes.
