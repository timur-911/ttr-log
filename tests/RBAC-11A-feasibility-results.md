# RBAC-11A — Supabase stack feasibility

Status: COMPLETED, 2026-12-17. Separate cloud project blocked by Free plan two-project limit. Use disposable hosted GitHub Actions Supabase CLI 2.79.0, Ubuntu 24.04, Docker, PostgreSQL 17, supabase-js 2.89.0. No local Mac install or paid project. INT-ADR-01–10 retained, with environment implementation changed to ephemeral CI.

Run #1 failed workflow validation before runner; #2 started full stack, F01 PostgreSQL, F02 actual Auth JWT, F03 PostgREST/RLS PASS, F04 delivery timeout; teardown PASS. [Run #3](https://github.com/timur-911/ttr-log-staging/actions/runs/50072336041), staging commit 112c103010c743a635b1829d3de609f31b7c18e4: SUCCESS 4/4; cleanup PASS. First Realtime probe missed, second received, independent control event delivered; explicit JWT + bounded readiness probes, exact root cause not proven. 79 GiB disk and 12 GiB RAM available after start. Synthetic table and accounts, not full TTR schema.

No production database or site changes. Full schema, migration, real TTR API/browser/realtime, and production readiness remain pending.

## RBAC-11B catalog extraction
Read-only extraction completed: 14 tables, 109 columns, 78 constraints, 25 indexes, 5 identity sequences, 3 views, 6 functions, 25 policies, 1 table trigger, 1 event trigger, 1 published table, 269 relation ACL and 12 function ACL entries. Owner predicate sanitized at source to admin@example.test. No production data retrieved. Application catalog reconstruction is not a full pg_dump of managed Supabase schemas. Baseline generation and restoration verification are pending.
