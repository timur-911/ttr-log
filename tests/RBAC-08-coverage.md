# RBAC-08 Automated Authorization Testing

Release CI: .github/workflows/rbac-postgresql.yml runs frontend permission, lifecycle, UI and cache tests plus disposable PostgreSQL 17.12 rehearsal. Staging has a separate CI because its synthetic database is intentionally absent from production source. No deployment or production credentials.

## Coverage of RBAC-01 acceptance criteria
| IDs | Requirement | Automated evidence | Remaining validation |
|---|---|---|---|
| T01–03 | anon, missing profile, unknown role | SQL T40–45, frontend invalid contexts, mock | real Auth/REST |
| T04–12 | admin and match official CRUD | SQL T01–16, T25–34, mock, matrix | actual API/browser |
| T13–17 | observer read-only | SQL T17–24, mock | actual API/browser |
| T18–20 | schedule import permission | permission matrix, SQL schedule write checks, mock | complete import UI and actual schedule API |
| T21–23 | immutable identity | SQL T09–11,T29–31, mock | actual API |
| T24–25 | profile escalation denied | SQL original and expanded tests, mock | real Auth/API |
| T26–29 | owner only audit | SQL T35–40, mock, UI | actual RPC/browser |
| T30–32 | export allowed | permission matrix, UI navigation | real CSV/JSON/XLSX output |
| T33–34 | live role change | expanded SQL, lifecycle, mock | actual session and browser |
| T35 | sign-out and account switch isolation | cache and lifecycle, mock | browser storage and navigation |
| T36–37 | direct entry / foreign edit URL | permission engine and UI decision units only | actual direct URL browser regression |
| T38 | API bypass | SQL under authenticated role; independent mock API | actual PostgREST |

Synthetic SQL tests expanded from 45 to 65; added unchanged-state assertions, mixed-ownership bulk update, profile escalation, reference/schedule denial, role downgrade and promotion. The baseline 45/45 run is recorded separately. Expanded suite status pending actual CI. No claim of full acceptance coverage or real Supabase integration. Checkout v4 deprecation remains a nonblocking CI maintenance item.
