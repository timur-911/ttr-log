# RBAC-06 test status

- Production read-only inventory and manifest query: completed (PostgreSQL 17.12; 1 admin / 3 old observer; 60/130/97).
- Source review: completed; explicit SQL transactions, role constraints, policy and function grants, identity guard, deterministic manifests and rollback assertions implemented.
- Synthetic PostgreSQL rehearsal: 45 scenarios authored; NOT RUN. Local PostgreSQL/psql/Supabase CLI unavailable; package registry DNS unavailable; no separate Supabase branch returned. Do not report test assertions as passed.
- Full-schema Supabase RLS/API, Auth, Realtime, compatibility, advisors and performance: pending. Synthetic fixture intentionally uses simplified business validation and auth.uid; it is not a Supabase instance and is not a substitute for real integration tests.
- No production DDL/DML or migration history changes.
