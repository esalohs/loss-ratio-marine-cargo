# Tuning Plan 02 — marine_cargo_loss_ratio_agent

Written by: iteration 1 (session 12, 2026-12-23), from the tuning-split failures in iterations/01.md (eval run 01f1fe98d74f1a73ae07da506f1fa06f).
Applied by: iteration 2 (session 13, 2026-12-23). Status: applied. Re-evaluated by eval run 01f1fea0798111d8b9a93ff6858998aa (started 2026-12-23T07:14:20Z) after register_metric_views run 49920840002236 SUCCESS: tuning 110/128 (0.859, -1.56 pp), holdout 34/43 (0.791, unchanged).
Rule: MV-first (ladder steps 1-8 before 9-10). Holdout: numbers only.

Iteration 1: tuning 112/128 (0.875), holdout 34/43 (0.791). 16 tuning-split failures; 3 are benchmark defects (a-023, a-050, b-121, carried from plan 01). 13 tunable failures below.

Diagnosis evidence: Genie's grade (BAD / NEEDS_REVIEW) plus the actual vs expected result sets from eval run 01f1fe98d74f1a73ae07da506f1fa06f. Column-name and row-count differences are noted.

## Actions by metric view

### mv_marine_cargo_loss_ratio_claims

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 1 | a-046 | Regression revert (COALESCE on empty year) | 1 metric view comment | Refine claims view comment and Outstanding Loss (USD) comment: COALESCE to 0 applies only after a cross-view LEFT JOIN (to fill missing counts for a year or client present in one view but not the other); a single-view query on a year with no data should return the empty result or NULL, not 0. Observed: agent wrote COALESCE(avg, 0) returning 0E-13; expected NULL. | NULL returned for no-data year | applied | Fixed: a-046 passes. View comment now scopes COALESCE to counts and measures whose comment says so, after a LEFT JOIN; Average Gross Incurred per Claim says never COALESCE. |
| 2 | x-015 | Regression revert (COALESCE on NULL) | 1 metric view comment | Same refinement as action 1 on the view comment: COALESCE to 0 is for the cross-view join when combining two views side by side; when a year has no claims data, the claims column should stay NULL. Observed: agent added COALESCE(claims_incurred, 0) for year 2026 which has no claims; expected NULL. | NULL for years with no claims | applied | Fixed: x-015 passes. Side effect: the view-level "leave other amounts NULL" wording also stopped COALESCE where the benchmark expects it (x-013 recoveries, x-014 outstanding, x-024, x-032): regressions, see plan 03 action 1. |

### mv_marine_cargo_loss_ratio_client_statement

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 3 | a-072 | Regression revert (unrequested currency breakdown) | 1 metric view comment | Refine client_statement view `Underwriting Year` comment: when the question asks for one total by year (not broken down by currency), do not add Original Currency to GROUP BY; return one aggregated row per year. The existing "group by Original Currency before reading amounts" guidance applies only when the question asks for per-currency detail or when a single currency is filtered. Observed: agent added Original Currency to GROUP BY for year 2020 (no data), returning 0 rows; expected 1 row with NULL. | one aggregated row per year | applied | Fixed: a-072 passes. |

### mv_marine_cargo_loss_ratio_policy_loss_ratio

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 4 | b-112, x-009 | Top-N ranking (RANK vs LIMIT) | 1 metric view comment | Strengthen `Gross Written Premium (USD)` comment: "top N" means ORDER BY this measure DESC LIMIT N at the outer query; do not use RANK(), ROW_NUMBER() or a subquery to filter. Observed: b-112 returned 43 rows via RANK() OVER; x-009 returned all clients via RANK subquery. | exactly N rows | applied | Partial: both now use ORDER BY ... LIMIT N (no RANK). Still fail on columns: b-112 adds Client ID (expected Client Name only), x-009 omits Client ID. Carried to plan 03. |

### Cross-view (two or more metric views)

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 5 | x-020, x-030 | Missing Policy Count column | 1 metric view comment | Policy view `Policy Count` comment: when the question asks "how many policies" alongside other measures, include Policy Count in the result. For cross-view queries that join policies with claims, include Policy Count from the policy CTE. Observed: x-020 returned (year, gwp, claim_count) but expected (gwp, policies, claim_count); x-030 returned (section, outstanding, premium) but expected also policies count. | Policy Count included | applied | No effect: x-020 and x-030 still omit Policy Count. Comment scoped narrowly to avoid adding it to x-009. Carried to plan 03. |
| 6 | x-022 | Aggregation grain (per-client vs total) | 1 metric view comment | Cross-view comment refinement: when the question says "for policies matched to a client by X", return one row per client, not one total row. Include Client ID and Policy Count from the policy CTE. Observed: agent returned 1 total row (5M, 7 claims); expected 3 rows, one per client with client_id, policies, gwp, claim_count. | per-client rows | applied | Fixed: x-022 passes (Client Attribution Method comment). |
| 7 | x-028 | Incomplete cross-view join (missing currency breakdown) | 1 metric view comment | Claims view `Original Currency` and `FX Rate Type` comments: when the question asks what currency claims are in and what currency premium is in, show claims grouped by Original Currency alongside a summary from the policy view (Premium Currency, Policy Count). The answer has one row per claim currency. Observed: agent returned 1 summary row; expected 3 rows (one per claim currency) with claim counts and premium info. | per-currency rows with premium info | applied | No effect: x-028 still returns FX type/date x premium currency without claim currency rows. Carried to plan 03. |
| 8 | x-043 | Extra unrequested column | 1 metric view comment | Cross-view comment: do not add computed ratio columns the question did not ask for. "How does X compare with Y" means show X and Y side by side, not compute X/Y unless the question says "ratio" or "percentage". Observed: agent added sterling_incurred_as_pct_of_written_premium (a 4th column); expected only (year, gbp_incurred, gwp). Also column names differ. | three columns only | applied | Fixed: x-043 passes. Side effect: the "no computed difference unless asked" clause removed the expected difference column in reconciliation questions (x-006, x-039): revert in plan 03 action 2. |
| 9 | x-002, x-033 | Column alias mismatch (data correct) | 1 metric view comment | Confirm cause: both questions' actual data matches expected data value-for-value across all 6 rows; the failure is RESULT_MISSING_COLUMNS with column alias differences ("Underwriting Year" vs "uw_year", "written_premium_usd" vs "gwp_usd"). Likely an evaluator strictness on aliases. If the benchmark evaluator treats aliases as semantic, add a view comment asking the agent to use short snake_case aliases (uw_year, gwp_usd, etc.). Otherwise flag as potential benchmark defects. | column aliases match or defect flagged | applied | No YAML change (aliases are not semantics). x-002 and x-033 both pass in iteration 2 with no alias guidance, so the iteration 1 failure was not structural; removed from the defect list. |
| 10 | x-035 | needs_review (empty result) | 1 metric view comment | Both expected and actual return 0 rows (no discrepancies > 1 unit exist). Genie cannot grade empty results. Add a view comment stating that if no rows exceed the threshold, the query should return a single summary row stating "0 discrepancies" or similar, so the result is non-empty and gradable. Confirm cause first. | non-empty gradable result | applied | No YAML change: a forced summary row would no longer match the expected empty result. x-035 remains needs_review (expected and actual both empty); classified as a benchmark defect. |

### Glossary / UC Pages

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|

### Agent (steps 9-10, exhaustion record required)

| # | Question ids | Category | Ladder step | Change | Exhaustion record | Status | Outcome |
|---|---|---|---|---|---|---|---|

None planned. Metric view comment steps still have room.

## Exhaustion records

```json
[]
```

## Reverts carried from the previous iteration

| Action | Why reverted | Questions it regressed |
|---|---|---|
| plan 01 "COALESCE to 0 after joining" phrasing | Overapplied to single-view queries and NULL-correct cross-view rows | a-046, a-072, x-015 |

## Benchmark defects (for the owner, not tuned)

| Question id | Problem with the expectation |
|---|---|
| a-023 | The question asks which FX rate date is used; the expected SQL also returns `Claim Count`, which the question does not ask for. The agent's date column matched. |
| a-050 | The wording ("claims that have a cargo, an expenses and a general average section") reads as an intersection count; the expected SQL returns per-section claim counts (3 rows). The agent answered the intersection (1 value). |
| b-121 | The question asks for the valuation date; the expected SQL also returns `Policy Count`. The agent's date column matched. |
| x-035 | Expected result is empty (no discrepancy above one unit), so Genie grades it needs_review whatever the agent returns. |

x-002 and x-033 were confirmed not to be defects: both pass in iteration 2. These 4 are listed with no ladder step because the benchmark is frozen; the owner decides whether to correct them.
