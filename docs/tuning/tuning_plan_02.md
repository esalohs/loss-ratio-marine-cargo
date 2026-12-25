# Tuning Plan 02 — Marine Cargo Loss Ratio Agent

Written by: iteration 1 (2026-12-25), from the tuning-split failures in iterations/01.md.
Applied by: iteration 2. All 10 actions applied.
Rule: MV-first (ladder steps 1-8 before 9-10). Holdout: numbers only.

## Summary

38 of 112 tuning-split questions failed (66.1% accuracy, +3.6pp from baseline). 4 regressions (a-023, b-032, x-010, x-011) offset 8 fixes (a-025, a-035, b-010, b-012, b-033, x-009, x-022, x-043). Three failure patterns remain:

1. **Cross-view join pattern (22 failures):** The agent now uses the CTE-per-view pattern on most cross-view questions but still gets assessed BAD, often because of extra WHERE IS NOT NULL filters, wrong column aliases in the join, or extra diagnostic columns. Strengthening the cross-view comment may help.
2. **Excluded-records empty-table handling (12 failures):** The table still has 0 rows. The agent either adds diagnostic CASE WHEN wrappers, omits the GROUP BY Action that the expected SQL needs, or uses needs_review-triggering patterns. The view comment was added in plan 01 but the agent still improvises.
3. **Regressions (4):** a-023 routed to the policy view instead of claim_financials for per-claim averages; b-032 multiplied the share by 100; x-010 merged excluded/flagged into one count; x-011 used ILIKE instead of exact match on Maturity Status.

All planned changes remain at the metric view layer (steps 1-6). No agent-layer changes in this plan.

## Reverts carried from iteration 1

The comment on policy Claim Count (action 9 of plan 01) saying "preferred" may have caused the a-023 regression by routing per-claim averages away from the claim_financials view. Action 1 below revises it.

## Actions by metric view

### mv_marine_cargo_loss_ratio_claim_financials

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 1 | a-023 | Routing (regression) | 1 comment | Revise comment on `Claim Count` measure: "Number of distinct claims, including claims with zero incurred. For per-claim averages (average incurred per claim, average severity) by underwriting year, use this view: it counts distinct claim_id, while the policy view's Claim Count is a SUM across policies" | Agent routes per-claim averages to claim_financials | applied | a-023 fixed (was regression from it1) |
| 2 | x-003, x-014, x-025 and other cross-view | 1 comment | Strengthen cross-view comment on the view: append "Do not add WHERE ... IS NOT NULL filters on the join key; underwriting years without claims simply get NULL from this CTE. Alias every output column distinctly across CTEs" | Agent omits spurious IS NOT NULL filters | applied | x-025, x-035 fixed; x-003, x-014 still failing; a-035 regressed (top-N query now broken) |

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 3 | a-043, a-041, b-105, b-107, b-112, a-044 | Filter / edge (empty table) | 1 comment | Revise the empty-table comment on the view: "This view may have zero rows. Always run the MEASURE() query grouped by the requested dimension and return the SQL result — even when it comes back empty. Never wrap in CASE WHEN, never add HAVING, and never substitute a text explanation. An empty result IS the correct answer" | Agent produces clean GROUP BY query and returns empty result | applied | a-043, a-041, b-105, b-107, b-112, a-044 still failing (needs_review); a-050 regressed |
| 4 | a-049 | Synonym gap | 2 synonyms | Add synonyms on `Rule` dimension: add "check name" | Agent maps "checks" to Rule | applied | a-049 still failing (needs_review) |
| 5 | a-045, a-046, a-042, b-116, b-110 | Filter / edge | 1 comment | Add comment on `Excluded Record Count`: "To answer 'which records were excluded' or 'which source tables had excluded records', always group by the requested dimensions (Record ID, Source Table, Rule, etc.) and filter on Action = 'excluded'; do not omit the GROUP BY" | Agent always groups by the asked-for dimension | applied | a-045, a-046, a-042, b-116, b-110 still failing (needs_review) |

### mv_marine_cargo_loss_ratio_policy

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 6 | a-023 (revert part) | Routing (regression) | 1 comment | Revise policy Claim Count comment: replace "The preferred claim count by underwriting year (year of account) and by policy" with "Policy-level claim count (SUM of per-policy counts). For per-claim averages or severity measures, use the claim_financials view which counts distinct claim_id" | Agent does not route per-claim averages to the policy view | applied | a-023 fixed; b-033 regressed (claims per YoA now misrouted to claim_financials) |
| 7 | b-032 | Unit / format (regression) | 1 comment | Add comment on `Policies With Claims`: "Dividing this by Policy Count gives the fraction 0-1 of policies with at least one claim; do not multiply by 100 unless the question explicitly asks for a percentage value" | Agent returns fraction, not percentage | applied | b-032 fixed |
| 8 | b-034, b-022 | Filter / edge | 1 comment | Revise comment on `Gross Incurred Loss Ratio`: append "To find years where the ratio cannot be calculated, return Underwriting Year, Earned Premium and this ratio, and filter with HAVING Earned Premium <= 0 OR Earned Premium IS NULL. For a year that just started (e.g. 2026), include Is Immature and Earned Premium in the output" | Agent returns EP and Is Immature for edge-case questions | applied | b-034 fixed; b-022 still failing; b-012 regressed, b-027 regressed |
| 9 | x-002, x-006, x-033 and other cross-view | 1 comment | Strengthen the policy view cross-view comment: append "Do not add WHERE ... IS NOT NULL filters on the join key. Alias every output column distinctly across CTEs. For a CROSS JOIN (no shared key), each CTE must produce exactly one row" | Agent omits spurious IS NOT NULL | applied | x-002, x-006, x-033 still failing; x-013 regressed |

### Cross-view pattern (strengthening on all three views)

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 10 | x-010, x-011, x-027, x-028, x-029 and all remaining cross-view | Join issue | 1 comment | Append to the cross-view comment on all three views: "When the two CTEs share no key (e.g. one overall total from each), use CROSS JOIN, not FULL JOIN. Use exact match on dimension values (= 'Mature'), not ILIKE patterns" | Agent uses CROSS JOIN for keyless cross-view and exact filters | applied | x-010, x-011 fixed; x-027, x-028, x-029 still failing; x-009, x-022, x-043 regressed |

### Glossary / UC Pages

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|

### Agent (steps 9-10, exhaustion record required)

| # | Question ids | Category | Ladder step | Change | Exhaustion record | Status | Outcome |
|---|---|---|---|---|---|---|---|

## Exhaustion records

None required for this plan (all changes are at metric view layer, steps 1-2).

## Benchmark defects (for the owner, not tuned)

| Question id | Problem with the expectation |
|---|---|
| (none identified) | |
