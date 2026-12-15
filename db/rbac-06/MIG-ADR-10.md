# MIG-ADR-10 — Owner Membership Validation

Status: APPROVED by project owner, 2026-12-15.

Decision: Login Log access requires both the existing server-side owner identity predicate and valid TTR membership. Primary role may be admin, match_official or observer. A profile-less owner is denied. No owner identity change, email disclosure or historical log rewriting. Existing grants retained. Full-schema integration and separate release approval remain required.

Evidence: PostgreSQL 17.12 synthetic CI run 49617309310; T35–T40 passed, including independent owner entitlement and missing-profile denial.
