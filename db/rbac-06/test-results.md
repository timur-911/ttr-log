# RBAC-06 test status

- MIG-ADR-10 — Owner Membership Validation: APPROVED 2026-12-15. Existing owner email predicate retained; valid TTR membership additionally required, independent of primary role. No production deployment authorization implied.
- RBAC-06A — COMPLETED. GitHub Actions [run #1](https://github.com/timur-911/ttr-log/actions/runs/49617309310), commit 83a8bed6b58ad3946ed3ccdec38fc94f2d1753eb, 2026-12-15, PostgreSQL 17.12. Job rehearsal succeeded.
- CI-01 through CI-10: PASS in synthetic environment. Forward migration, 45/45 authorization scenarios (16 Match Official, 8 Observer, 12 Administrator, 4 owner entitlement, 2 missing profile, 2 anonymous, 1 legacy role), test transaction rollback, reverse migration and exact profile/schema/data fingerprint restoration passed.
- Warnings: checkout@v4 Node.js 20 deprecation; PostgreSQL local socket trust authentication in disposable container. No blocking failures. Do not use disposable credentials in production.
- Production read-only baseline: PostgreSQL 17.12; 1 admin / 3 old observers; 60 native / 130 combined / 97 angles. Eight read-only precondition checks and 15 static package checks passed in prior audit.
- Full-schema Supabase Auth/PostgREST/RLS, real validation trigger, Realtime, compatibility, advisors, backup/restore and performance remain mandatory release gates. Synthetic rehearsal does not prove real schema migration or production security.
- No production DDL/DML or migration history changes.

## RBAC-08 expanded regression
- Release [run #3](https://github.com/timur-911/ttr-log/actions/runs/49622204874), commit a6527dc7fac7aa585bd362e0afa415e84800eef6: frontend 307/307, PostgreSQL 65/65, exact rollback PASS.
- Staging [run #1](https://github.com/timur-911/ttr-log-staging/actions/runs/49622340592), commit b85173039cda1fa423f6882a98116a4bf5489800: authorization job 406/406, including 99 mock assertions. Full real Supabase and browser regression remain pending.
