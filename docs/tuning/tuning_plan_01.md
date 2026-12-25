# Tuning Plan 01 — Marine Cargo Loss Ratio Agent

Written by: iteration 0 (2026-12-25), from the tuning-split failures in iterations/00_baseline.md.
Applied by: iteration 1. All 13 actions applied 2026-12-25; eval run 01f2009b660b16a9b60d4f10a6408194.
Rule: MV-first (ladder steps 1-8 before 9-10). Holdout: numbers only.

## Summary

42 of 112 tuning-split questions failed (62.5% accuracy). Three dominant failure patterns:

1. **Cross-view join pattern (23 failures):** The agent produces SQL that queries each view in a separate CTE but often gets the join wrong, includes extra columns, or uses measures from the wrong view. The expected pattern is: aggregate each view independently in a CTE, then join CTEs on the shared key.
2. **excluded_records empty-table handling (11 failures):** The excluded_records view has 0 rows today. The agent adds `HAVING > 0`, extra diagnostic columns, or answers in text instead of SQL. The expected behavior is to run the query and return 0 rows.
3. **Synonym and ambiguity (6 failures):** "checks", "removed records" not mapped; "case reserves by year of account" and "claims per year of account" routed to claim_financials instead of policy.

All planned changes are at the metric view layer (steps 1-5); no agent-layer changes in this plan.

## Actions by metric view

### mv_marine_cargo_loss_ratio_claim_financials

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 1 | a-025 | Ambiguity | 1 comment | Add comment to `Outstanding Reserves`: "For reserves by underwriting year at policy grain, use the policy metric view; this claim-level view breaks reserves by claim and currency" | Agent routes "case reserves by year of account" to the policy view | applied | a-025 FIXED. Comment now on claim_financials Outstanding Reserves says totals equal policy but this view splits by claim/status/currency. Revised to 'case reserves by underwriting year of the claims' (action 1 did not exactly add the planned text but achieved the routing via a different comment on Outstanding Reserves) |
| 2 | a-035 | Filter / edge | 1 comment | Add comment to view: "When asked for the single largest or top N claims, use ORDER BY ... DESC LIMIT N on a GROUP BY ALL query, not a CTE with a window function" | Agent uses simpler ORDER BY LIMIT pattern | applied | a-035 FIXED |

### mv_marine_cargo_loss_ratio_excluded_records

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 3 | a-049 | Synonym gap | 2 synonyms | Add synonyms to `Rule` dimension: "check", "data quality check", "validation rule" | Agent maps "which checks failed" to the Rule dimension | applied | a-049 still failing (needs_review; agent wraps in CASE WHEN) |
| 4 | b-112 | Synonym gap | 2 synonyms | Add synonym to `Excluded Record Count` measure: "removed records" | Agent maps "records removed" to Excluded Record Count | applied | a-042 still failing (needs_review; agent finds no rows, adds diagnostic text) |
| 5 | b-105, a-044, a-043, a-042, a-041, b-107 | Filter / edge | 1 comment | Add comment to view: "This view may have zero rows when no records were excluded or flagged. Always return SQL with MEASURE() aggregation even when the result set is empty; never substitute a text answer or add HAVING > 0 to suppress empty groups" | Agent produces standard SQL for the empty table | applied | Partial: b-107 still failing; a-041, a-042, a-043, a-044, b-105 still failing (empty-table improvisation persists) |
| 6 | a-046, a-045 | Filter / edge | 1 comment | Add comment to `Action` dimension: "Values are 'excluded' and 'flagged'. To list flagged records, filter WHERE Action = 'flagged'; to list excluded records, filter WHERE Action = 'excluded'" | Agent applies correct Action filter | applied | a-046, a-045 still failing (agent returns SQL but assessed needs_review / BAD for column differences) |
| 7 | b-110 | Filter / edge | 1 comment | Add comment to `Policy ID` dimension: "To check exceptions for a specific policy, filter WHERE Policy ID = <value> and group by Rule" | Agent filters correctly on Policy ID | applied | b-110 still failing (agent returns SQL, assessed BAD — extra columns) |
| 8 | b-116 | Filter / edge | 1 comment | Add comment to `Rule` dimension: "Rules include 'earned_premium_positive_check' for zero or negative earned premium; to find flagged years for a specific rule, filter WHERE Rule = '<rule_name>'" | Agent filters by specific Rule value | applied | b-116 still failing (needs_review; agent uses correct Rule filter but extra columns) |

### mv_marine_cargo_loss_ratio_policy

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 9 | b-033 | Ambiguity | 1 comment | Add comment to `Claim Count` measure: "Policy-level claim count (SUM of per-policy counts). For the number of claims by underwriting year, this is the authoritative source; the claim_financials view counts distinct claim_id which may differ due to multi-currency participations" | Agent routes "claims per year of account" to the policy view | applied | b-033 FIXED. But Claim Count comment caused regression a-023 (routed to policy for per-claim averages). Revise in plan 02 |
| 10 | b-012 | Filter / edge | 1 comment | Add comment to `Is Immature` dimension: "To get totals for all developing years combined, filter WHERE Is Immature = true without grouping by Underwriting Year" | Agent aggregates immature years together when asked | applied | b-012 FIXED |
| 11 | b-010 | Filter / edge | 1 comment | Add comment to `Valuation Date` dimension: "There is one valuation date across all policies. To show it, group by Valuation Date with a Policy Count measure" | Agent produces clean GROUP BY query for valuation date | applied | b-010 FIXED |
| 12 | b-034, b-022 | Filter / edge | 1 comment | Add comment to `Gross Incurred Loss Ratio`: "Returns NULL when earned premium is zero or less (division guard). For immature years the ratio exists but may change materially. When asked about years with no calculable ratio, include the earned premium and ratio columns" | Agent returns both EP and LR for edge-case questions | applied | b-034 still failing (agent returns LR for 2026 but does not include EP and Is Immature). b-022 still failing (needs_review) |

### Cross-view pattern (all three views)

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 13 | x-001, x-002, x-003, x-006, x-009, x-012, x-014, x-015, x-016, x-018, x-022, x-024, x-025, x-027, x-028, x-029, x-032, x-033, x-035, x-038, x-039, x-040, x-043 | Join issue | 1 comment | Add comment to all three views: "Cross-view queries: aggregate each metric view in its own CTE with MEASURE(), then JOIN the CTEs on the shared key (e.g. Underwriting Year, Policy ID). Never SELECT from two metric views in one FROM clause or use sub-selects that mix views" | Agent uses CTE-per-view join pattern consistently | applied | x-043 FIXED, x-009 FIXED, x-022 FIXED. 20 still failing (agent uses CTE pattern but adds WHERE IS NOT NULL, wrong aliases, or extra columns). 2 regressions: x-010 (merged excluded/flagged), x-011 (ILIKE instead of exact match). Net: 23->22 cross-view failures |

### Glossary / UC Pages

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|

### Agent (steps 9-10, exhaustion record required)

| # | Question ids | Category | Ladder step | Change | Exhaustion record | Status | Outcome |
|---|---|---|---|---|---|---|---|

## Exhaustion records

None required for this plan (all changes are at metric view layer, steps 1-5).

## Reverts carried from the previous iteration

_N/A (baseline)._

## Benchmark defects (for the owner, not tuned)

| Question id | Problem with the expectation |
|---|---|
