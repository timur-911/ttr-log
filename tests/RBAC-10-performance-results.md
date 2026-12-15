# RBAC-10 — Performance Regression Results

Status: COMPLETED for Staging performance acceptance, 2026-12-16 (Asia/Almaty). Real Supabase performance remains an integration gate.

## Controlled A/B
Staging commit 4e2d076238799026b65887ca39305720da86f061; [CI run #1](https://github.com/timur-911/ttr-log-staging/actions/runs/49626406066), success. Chromium 141.0.7390.37, Ubuntu 24.04, 30 owner visits/version plus 9 Match Official and 8 Observer. RC10/RC11 medians ms: navigation 22.9/25.0; workspace 30.85/32.0; paint 47.8/53.2. Warm hits 96/96 both; one initial profile per page. RC11 max 34.8/50.0/68.7. No unexpected network or uncaught page errors. No blocking regression. Export paint +9.8 ms, Entry +8.1 ms, monitor only.

## Published Staging manual capture
Source: user-uploaded ttr-performance(3).json, schema 3, 0.9.0-rc11-staging. 12 snapshots, initial empty snapshot excluded; one extra Export excluded from route-matched analysis (not because of timing). 10 route-matched visits, zero dropped events. All 11 complete visits retained for sensitivity analysis.

| Metric | RC10 clean | RC11 matched | RC11 all 11 | Median gate |
|---|---:|---:|---:|---:|
| Navigation ready ms | 232.75 | 179.55 | 119.3 | <=400 PASS |
| Workspace ready ms | 292.9 | 230.05 | 187.2 | <=500 PASS |
| Paint ms | 406.35 | 397.45 | 348.5 | <=650 PASS |
| Warm data cache | 32/32 | 32/32 | N/A | 100% PASS |

Route-matched data (page, navigation, workspace, paint, responseEnd, startup.appStart, profile duration):
entry,239.8,272.9,348.5,99.7,233.5,0.3
journal,805.4,811.7,1017.8,675.1,799.2,0.4
dashboard,737.2,852.7,1016.1,596.5,732.9,0.4
statistics,54.2,103.3,195.5,8,53.2,0.3
export,84.6,86.2,119.2,36.1,83.8,0.2
loginLog,68.2,68.6,165,12,67,0.3
journal,279.4,285.9,479.6,97.2,272.1,0.4
dashboard,119.3,187.2,446.4,11.1,117.5,0.5
statistics,67.5,117,133.2,8.1,66.6,0.3
dashboard,455.6,690.2,1028.5,169.1,447.5,0.3

One auth.profile event each of 11 visits (0.2–0.5 ms). Three visits exceed all three individual latency thresholds; maxima 805.4/852.7/1028.5 vs RC10 316.6/327.2/487.4. First slow Journal and Dashboard already incur 675.1/596.5 ms HTML responseEnd; last Dashboard startup 447.5 ms, module load 222.6 ms, paint after readiness 338.3 ms. These timings locate delays, not establish causal attribution to network or browser extensions. Data fetch 0.4/3.6/5.4 ms respectively. No evidence of RBAC-induced material regression in controlled A/B. Manual median gates pass, variability is a nonblocking monitoring item under existing median criteria. Additional Export 77/79.5/112.5. Manual file does not prove extension settings or uncaught-error absence; controlled CI verifies latter. Instrumentation omits separate permissions.js/role-ui.js resource timing and auth.revalidate from allowlist; no claim of direct measurement of those costs. No application optimization needed now. PERF-01–10 accepted within stated scope. No production code or database changes. RBAC-11 remains mandatory.
