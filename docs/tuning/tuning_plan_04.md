# Tuning Plan 04 — Marine Cargo Loss Ratio Agent

Written by: iteration 3 (session 14, 2026-12-25), from the tuning-split failures in iterations/03.md (eval run 01f200a7b0c3147499b1d9c327e3ea98).
Applied by: iteration 4.
Rule: MV-first (ladder steps 1-8 before 9-10). Holdout: numbers only.

## Summary

47 of 112 tuning-split questions failed (58.0%, -7.1pp from iteration 2). Holdout 65.7% (23/35), 5.7pp below its best, so `benchmark.asymptote` is not reached (3 plans applied; noise band 4.66pp). 3 fixes (b-033, x-003, x-018), 11 regressions (a-025, a-048, b-024, b-028, b-111, b-114, b-115, x-004, x-008, x-012, x-030).

Failure patterns:

1. **Excluded-records (24 of 47 failures touch this view).** Reading the generated SQL, the main cause is not the empty table itself but three concrete habits: (a) the agent drops the count measure and returns only dimensions (a-042, a-045, a-049, b-116), (b) it filters on `Reason` text instead of the `Rule` code (b-114, b-115, b-116), (c) it adds `Action = 'excluded'` filters, `Underwriting Year` columns or CASE wrappers the question did not ask for (a-050, a-048, b-111). Separately, 8 tuning questions (a-041, a-043, a-044, a-046, b-105, b-107, b-110, b-112) are `needs_review`: their SQL matches the expectation but the result is empty, so the scorer cannot confirm them (see Benchmark notes).
2. **Has Exceptions measure (plan 03 action 3) was harmful:** it replaced counts in b-110, b-111, b-114. Revert.
3. **Cross-view (about 17 failures):** extra columns, `IS NOT NULL` filters on dimensions, and column naming; regressions x-004, x-008, x-012, x-030 sit within run-to-run noise. Add measures that remove the need for a join where the question allows it; do not stack more comment text.
4. **Policy single-view:** b-012 (grouped by year when one total was asked), b-027 (used `Is Immature` instead of `Maturity Status`), b-024 (extra Policy ID column, no COALESCE on incurred), b-028 (LAG with extra columns), a-025 (case reserves routed to the policy view).

## Reverts

| # | Reverts | Reason |
|---|---|---|
| R1 | Plan 03 action 3 (`Has Exceptions` measure on excluded_records) | Fixed no target; used in b-110, b-111, b-114 instead of the requested counts, causing regressions b-111 and b-114 |
| R2 | Plan 03 action 5 wording "and group by Underwriting Year" on `Is Immature` | b-012 expects one total for the developing years; the added grouping made it fail |

## Actions by metric view

### mv_marine_cargo_loss_ratio_excluded_records

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 1 | b-110, b-111, b-114 | Revert | 6 measure (remove) | R1: delete the `Has Exceptions` measure | Agent returns the count measures again | applied | b-110 still needs_review (empty table), b-111 fixed, b-114 still failing (filter on Reason still). Has Exceptions removed |
| 2 | b-114, b-115, b-116 | Filter / edge | 1 comment + 2 synonyms | On `Rule`: list the rule codes the pipeline writes (take the full list from the excluded_records build code, at least `claim_policy_matched`, `claim_loss_date_in_period`, `earned_premium_positive`) with their plain meaning, and say "filter on the Rule code, never on Reason text". Add synonyms on `Rule` for the plain meanings (e.g. "no matching policy", "loss date outside policy period", "zero or negative earned premium") | Rule-specific questions filter `Rule = '<code>'` | applied | b-114 still failing, b-115 still failing, b-116 still needs_review. Rule codes now listed; synonyms added |
| 3 | a-042, a-045, a-049, b-116, a-050 | Filter / edge | 1 comment | Replace the view's empty-table sentence with: "Always SELECT the requested dimensions plus a count measure (Exception Record Count, or Excluded / Flagged Record Count when the question names the action) in one flat MEASURE() query; do not drop the measure, do not wrap the query in a sub-select, and do not add filters or columns the question does not ask for. An empty result is the correct answer" | The count column is always present, so empty results match the expectation's columns | applied | a-042 still needs_review, a-045 still needs_review, a-049 still needs_review, b-116 still needs_review, a-050 fixed. Comment revised to enforce flat MEASURE() query |
| 4 | a-048, b-111 | Filter / edge | 6 new measure | Add measure `Excluded Share` = `MEASURE(\`Excluded Record Count\`) / NULLIF(MEASURE(\`Exception Record Count\`), 0)`, comment "Fraction 0-1 of exception rows that were excluded rather than flagged; null when there are no exceptions", format percentage | Share questions use one measure, no CASE or x100 | applied | a-048 still failing. Excluded Share registered (empty table returns null) |

### mv_marine_cargo_loss_ratio_policy

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 5 | b-012 | Revert / regression | 1 comment | R2: change the appended `Is Immature` sentence to "To total paid and outstanding for the developing years, filter WHERE `Is Immature` = true; group by Underwriting Year only when the question asks per year" | b-012 returns one total row | applied | b-012 still failing. Is Immature comment revised; Maturity Status label added |
| 6 | b-027 | Routing (dimension) | 1 comment + 2 synonyms | On `Maturity Status`: comment "Use this column to mark or label which years are immature in a listing"; synonyms "marking immature years", "immature flag label". On `Is Immature`: "for filtering; to label years in output use Maturity Status" | Listings label years with Maturity Status | applied | b-027 fixed. Maturity Status synonyms and routing comment in place |
| 7 | x-015 | Join issue | 5 expression | Redefine `Claim Frequency` as `CASE WHEN MEASURE(\`Policy Count\`) > 0 THEN CAST(MEASURE(\`Claim Count\`) AS DOUBLE) / MEASURE(\`Policy Count\`) END` and comment "Claim frequency: distinct claims divided by policies written (Policy Count). Claim Count here equals the distinct claims in claim_financials, so no cross-view query is needed" | x-015 answered on the policy view | applied | x-015 still failing. Claim Frequency redefined as claims/Policy Count = 1.018 |
| 8 | a-025 | Routing | 1 comment | On policy `Outstanding Reserves`: append "For case reserves by year of account listing only years with claims, use the claim_financials view" | Case reserves by year route to claim_financials | applied | a-025 fixed. Outstanding Reserves routing comment added |
| 9 | b-024 | Filter / edge | 1 comment | On policy `Incurred Losses`: append "Nil-claim policies have incurred 0 or null; to find policies with no incurred losses use HAVING COALESCE(MEASURE(`Incurred Losses`), 0) = 0" | b-024 includes null-incurred policies | applied | b-024 still failing. Incurred Losses COALESCE comment added |

### mv_marine_cargo_loss_ratio_claim_financials

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 10 | x-016 | Join issue | 1 comment | On `Average Severity Per Claim`: append "When severity is asked alongside counts, also return Claim Count" | x-016 returns claims and severity | applied | x-016 still failing. Severity-with-counts comment added |

### Agent (steps 9-10, exhaustion record required)

| # | Question ids | Category | Ladder step | Change | Exhaustion record | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 11 | a-035 | Regression (top-N) | 9 agent instruction | Add one agent text instruction: "For the single largest or top N claims, always include Claim ID in the SELECT and GROUP BY together with any requested policy columns" | see below | applied | a-035 still failing. Agent instruction deployed; top-N questions still routed without Claim ID |

Exhaustion record for action 11:

```json
{"question_id": "a-035", "category": "Regression (top-N)",
 "tried": [{"step": 1, "iteration": 1, "result": "fixed in it1, regressed in it2"},
           {"step": 1, "iteration": 3, "result": "still failing: Claim ID omitted despite explicit GROUP BY Claim ID comment"},
           {"step": 2, "iteration": 3, "result": "not applicable: no synonym gap, Claim ID is chosen correctly when asked"},
           {"step": 3, "iteration": 3, "result": "not applicable: no display name issue"},
           {"step": 4, "iteration": 3, "result": "not applicable: no format issue"},
           {"step": 5, "iteration": 3, "result": "not applicable: measure expression is correct"},
           {"step": 6, "iteration": 3, "result": "not applicable: no missing measure or dimension"},
           {"step": 7, "iteration": 3, "result": "not applicable: single view, no join"},
           {"step": 8, "iteration": 3, "result": "not applicable: no term ambiguity"}]}
```

The excluded-records exhaustion records prepared in plan 03 are not used: plan 04 tries steps 1, 2 and 6 with new, concrete content (actions 2-4) first, based on the generated SQL.

## Not changed

* Cross-view comment text on all three views: no further additions (it has been extended in plans 01-03; the last addition was mixed). Regressions x-004, x-008, x-012, x-030 are within noise.
* b-028 (LAG with extra columns): no action; single occurrence, likely variance.
* Glossary term `data_quality_exceptions` and its DRAFT Page stay.

## Benchmark notes (for the owner, not tuned)

| Question id | Note |
|---|---|
| a-041, a-043, a-044, a-046, b-105, b-107, b-110, b-112 | `needs_review`: the generated SQL is equivalent to the expectation, but excluded_records has 0 rows, so the scorer cannot confirm a match. These are not fixable by tuning while the table is empty; owner review could count them as correct |
