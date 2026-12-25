# Tuning Plan 03 — Marine Cargo Loss Ratio Agent

Written by: iteration 2 (2026-12-25), from the tuning-split failures in iterations/02.md.
Applied by: iteration 3 (session 14, 2026-12-25). Eval run 01f200a7b0c3147499b1d9c327e3ea98: tuning 58.0% (65/112, -7.1pp), holdout 65.7% (23/35). Register run 492971137486068 SUCCESS. See iterations/03.md.
Rule: MV-first (ladder steps 1-8 before 9-10). Holdout: numbers only.

## Summary

39 of 112 tuning-split questions failed (65.2% accuracy, -0.9pp from iteration 1; +2.7pp from baseline). 8 fixes (a-023, b-032, b-034, x-010, x-011, x-012, x-025, x-035) but 9 regressions (a-035, a-050, b-012, b-027, b-033, x-009, x-013, x-022, x-043). Holdout recovered strongly: 71.4% (was 60.0% in it1, 65.7% baseline). Three failure patterns remain:

1. **Excluded-records empty-table (14 failures, most needs_review):** a-041, a-042, a-043, a-044, a-045, a-046, a-049, a-050, b-105, b-107, b-110, b-112, b-116, x-029 (some are cross-view). Two iterations of view comments have not solved this. Escalate: add a glossary term for data quality exceptions (step 8), and prepare exhaustion records for agent instruction if step 8 also fails.
2. **Cross-view join pattern (20 failures):** x-001, x-002, x-003, x-006, x-009, x-013, x-014, x-015, x-016, x-018, x-022, x-024, x-027, x-028, x-032, x-033, x-038, x-039, x-040, x-043. Comments have been strengthened three times. Many failures are not about IS NOT NULL or CROSS JOIN but about incorrect column references, wrong aggregation scope, or the agent combining too many views. Try step 6 (new measures) for the most common sub-pattern.
3. **Policy single-view regressions (4):** a-035, b-012, b-027, b-033 — questions fixed in iteration 1 that regressed. The revised Claim Count comment on the policy view (action 6 of plan 02) may have over-steered routing. Revise to be less directive.

All planned changes remain at the metric view layer (steps 1, 5, 6, 8). No agent-layer changes in this plan. Exhaustion records are prepared for excluded-records failures, in case plan 04 needs step 9.

## Reverts considered

The policy Claim Count comment revision (plan 02 action 6) changed "preferred claim count by underwriting year" to "Policy-level claim count (SUM). For per-claim averages, use claim_financials". This may have caused b-033 ("claims per year of account" now routes to claim_financials instead of staying on policy). Action 1 below softens the routing advice to avoid this.

## Actions by metric view

### mv_marine_cargo_loss_ratio_claim_financials

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 1 | a-035 | Regression (top-N) | 1 comment | Revise the top-N comment on the view: change "For the single largest or top N claims, use ORDER BY the measure DESC LIMIT N on a GROUP BY ALL query, not a window function" to "For the single largest or top N claims, GROUP BY Claim ID (and any other requested dimensions such as Policy ID, Policy Number), then ORDER BY the measure DESC LIMIT N; do not use a window function" | Agent groups by Claim ID for top-N questions | applied | a-035 still failing: agent grouped by Policy ID, Policy Number only and omitted Claim ID (second comment attempt, step 1 exhausted) |
| 2 | x-016 | Join issue (cross-view) | 6 new measure | Add a measure `Average Severity Per Claim` with expr `CASE WHEN MEASURE(\`Claim Count\`) > 0 THEN MEASURE(\`Incurred Losses\`) / MEASURE(\`Claim Count\`) END` and comment "Average incurred loss per distinct claim. Use this for severity comparisons instead of computing the ratio in a cross-view query" and format currency USD compact | Cross-view severity questions use this measure directly | applied | Measure used in 5 questions (a-023, b-035, x-037 pass, as in it2); x-016 still failing: agent returned only the measure, expected separate claims column; x-014 still failing. Keep |

### mv_marine_cargo_loss_ratio_excluded_records

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 3 | a-041, a-042, a-043, a-044, a-045, a-046, a-049, a-050, b-105, b-107, b-110, b-112, b-116 | Filter / edge (empty table) | 5 expression | Add a measure `Has Exceptions` with expr `CASE WHEN COUNT(1) > 0 THEN 'Yes' ELSE 'No' END` and comment "Whether any excluded or flagged records exist. Use this to answer yes/no questions about whether exceptions exist for a given scope; it always returns a row even when the table is empty" | Agent uses Has Exceptions for yes/no questions and still runs MEASURE() for counts | applied | Harmful: none of the 13 targets fixed; used in b-110, b-111, b-114, where it replaced the expected counts (b-111, b-114 new regressions). Revert in plan 04 |

### mv_marine_cargo_loss_ratio_policy

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 4 | b-033 | Routing (regression) | 1 comment | Soften the policy Claim Count comment: change "Policy-level claim count (SUM of per-policy counts). For per-claim averages or severity measures, use the claim_financials view which counts distinct claim_id" to "Total number of distinct claims across the policies in the group (each claim belongs to exactly one policy). Use this for claims per year of account, claims per policy or any per-policy question. For per-claim averages such as average severity, the claim_financials view counts distinct claim_id" | Agent keeps claims-per-YoA on the policy view | applied | b-033 fixed. Keep |
| 5 | b-012, b-027 | Regression (developing years) | 1 comment | Add comment on `Is Immature` dimension: append to existing "To show paid and outstanding for developing years, filter WHERE `Is Immature` = true and group by Underwriting Year" | Agent filters and groups correctly for immature-year questions | applied | b-012, b-027 still failing: b-012 now grouped by year (expectation is a single total); b-027 used Is Immature instead of Maturity Status. Revise in plan 04 |
| 6 | x-015 | Join issue (cross-view) | 6 new measure | Add a measure `Claim Frequency` with expr `CASE WHEN MEASURE(\`Policies With Claims\`) > 0 THEN CAST(MEASURE(\`Claim Count\`) AS DOUBLE) / MEASURE(\`Policies With Claims\`) END` and comment "Average number of claims per policy with claims (claim count / policies with claims). Use this instead of a cross-view computation" | Claim frequency questions stay on the policy view | applied | Not used; x-015 still failing. The question defines frequency as claims / policies written, not / policies with claims, so the measure definition does not match. Redefine in plan 04 |

### Cross-view pattern (comment refinement on all three views)

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 7 | x-001, x-002, x-003, x-006, x-009, x-013, x-014, x-018, x-022, x-024, x-027, x-028, x-032, x-033, x-038, x-039, x-040, x-043 | Join issue (cross-view) | 1 comment | Append to the cross-view comment on all three views: "Return only the columns the question asks for — no extra diagnostic or intermediate columns. If a CTE needs only one measure (e.g. a total), SELECT that single MEASURE() column plus the join key, nothing else" | Agent does not add unrequested columns to CTEs | applied | Mixed: x-003, x-018 fixed; x-004, x-008, x-012, x-030 regressed (extra Policy Number / IS NOT NULL / naming), within the 4.66pp noise band. Keep |

### Glossary / UC Pages

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 8 | a-041, a-042, a-043, a-044, a-045, a-046, a-049, a-050, b-105, b-107, b-110, b-112, b-116 | Filter / edge (empty table) | 8 glossary | Create a glossary term file `docs/semantics/data_quality_exceptions.md` with title "Data Quality Exceptions (Excluded and Flagged Records)" explaining that the excluded_records metric view may have zero rows and that an empty SQL result is the correct answer; upsert as a DRAFT UC Page | Agent learns from the glossary that empty results are valid | applied | Page f6e4899f-f511-4d1f-95ce-24c5b2e893fb created DRAFT (whether the space reads a DRAFT page is not verified). No target fixed. Keep the term |

### Agent (steps 9-10, exhaustion record required)

| # | Question ids | Category | Ladder step | Change | Exhaustion record | Status | Outcome |
|---|---|---|---|---|---|---|---|

No agent-layer changes in this plan.

## Exhaustion records (for plan 04 if needed)

Prepared for the excluded-records empty-table failures, covering steps tried across plans 01-03:

```json
{"question_id": "a-043", "category": "Filter / edge (empty table)",
 "tried": [{"step": 1, "iteration": 1, "result": "still failing (needs_review)"},
           {"step": 1, "iteration": 2, "result": "still failing (needs_review, revised comment)"},
           {"step": 2, "iteration": 1, "result": "not applicable: no synonym gap on this question"},
           {"step": 5, "iteration": 3, "result": "Has Exceptions measure added (pending)"},
           {"step": 8, "iteration": 3, "result": "glossary term added (pending)"}]}
```

Similar records apply to a-041, a-042, a-044, a-045, a-046, a-049, a-050, b-105, b-107, b-110, b-112, b-116. If steps 5 and 8 (this plan) do not fix them, plan 04 may add an agent instruction (step 9) with these exhaustion records completed.

## Benchmark defects (for the owner, not tuned)

| Question id | Problem with the expectation |
|---|---|
| (none identified) | |
