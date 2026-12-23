# Tuning Plan 01 — marine_cargo_loss_ratio_agent

Written by: iteration 0 (baseline, 2026-12-23), from the tuning-split failures in iterations/00_baseline.md (eval run 01f1fe910f1a1ae195523e756e1a8856).
Applied by: iteration 1.
Rule: MV-first (ladder steps 1-8 before 9-10). Holdout: numbers only.

Baseline: tuning 94/128 (0.734), holdout reported as a number only (see accuracy_history.json). 34 tuning-split failures; each appears once below with one category and one ladder step.

Diagnosis evidence: Genie's grade (BAD / NEEDS_REVIEW) plus a read-only re-run of the expected SQL and the agent SQL on the resolved target, comparing result columns. The "Observed" notes come from that comparison and from reading the agent SQL. Where the comparison shows a column mismatch but the cause is not yet confirmed, the row says "confirm cause first".

## Actions by metric view

### mv_marine_cargo_loss_ratio_claims

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 1 | a-017, a-037 | View routing | 1 metric view comment | Claims and policy-loss-ratio view comments: claim-level incurred, paid and GA-excluded amounts by underwriting year come from the claims view; the policy view is for premium-based ratios. Observed: the agent used mv_marine_cargo_loss_ratio_policy_loss_ratio and returned 6 years against 5 expected | both answered from the claims view | planned | |
| 2 | a-035 | Percent scaling | 1 metric view comment | Measure comments on ratio-style results: return shares as 0-1 fractions, not multiplied by 100. Observed: the value matched x100 | share returned as a fraction | planned | |
| 3 | a-018 | Dimension relabel | 1 metric view comment | `Is Broker Office` comment (both views): return the boolean as is; do not recode it into labels. Observed: the measure column matched; the CASE label column did not | grouping column matches | planned | |

### mv_marine_cargo_loss_ratio_client_statement

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 4 | b-013, b-014 | Percent scaling | 1 metric view comment | Statement measure comments: shares of statement incurred are 0-1 fractions. Observed: the currency and year columns matched; the share matched x100 | shares returned as fractions | planned | |
| 5 | a-060 | Result shape (year-over-year change) | 1 metric view comment | `Underwriting Year` comment: for a change between two named years, return one row with the difference. Also states that currency codes are exact ISO values (agent used ILIKE '%EUR%'). Observed: 2 rows with LAG against 1 expected value | single difference value | planned | |
| 6 | a-073 | Unrequested breakdown | 1 metric view comment | `Statement Paid (Original Currency)` comment: a client total is not split by year unless asked; `Client Name` is an exact value. Observed: 5 rows by year against 1 total | one total row | planned | |

### mv_marine_cargo_loss_ratio_policy_loss_ratio

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 7 | b-112 | Top-N ranking | 1 metric view comment | `Gross Written Premium (USD)` comment: "top N clients by premium" means ORDER BY premium DESC LIMIT N. Observed: 43 rows against 10 | 10 rows | planned | |
| 8 | b-114 | Dimension relabel | 1 metric view comment | Same `Is Broker Office` comment as action 3. Observed: 3 of 4 columns matched; the recoded label did not | grouping column matches | planned | |

### Cross-view (two or more metric views)

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 9 | x-005, x-033 | Metric view to metric view join | 1 metric view comment | All three view comments: never JOIN two metric views and call MEASURE across them; aggregate each view by the shared key in its own CTE, then join the results. Observed: the agent SQL joined the views directly; 5 rows against 6, no column matched | per-view CTEs, rows match | planned | |
| 10 | x-019, x-020, x-048 | View routing (Claim Count) | 1 metric view comment | Policy view `Claim Count` comment: says what it counts and that claim counts for claim questions come from the claims view `Claim Count`. Observed: the agent took Claim Count from the policy view; the claim column did not match | claim counts match | planned | |
| 11 | x-009 | Top-N ranking | 1 metric view comment | Same comment as action 7. Observed: 43 rows against 5; the agent also took claim counts from the policy view | 5 rows | planned | |
| 12 | x-024, x-043, x-047 | Percent scaling | 1 metric view comment | Same fraction rule as actions 2 and 4, on the policy view premium and loss ratio measures. Observed: x-024 and x-047 matched x100; x-043 also returned 5 rows against 6 (confirm cause first) | ratios returned as fractions | planned | |
| 13 | x-004, x-037, x-040 | Key column choice | 1 metric view comment | `Client ID` comment (all views): client-level answers return Client ID with Client Name, and cross-view client joins use Client ID. Observed: the Client ID column did not match; other columns matched | key column matches | planned | |
| 14 | x-002, x-022, x-027, x-028, x-030, x-031, x-039, x-042 | Cross-view assembly | 1 metric view comment | Confirm cause first for each question, then comment the source measure. Observed: x-002 one column did not match (agent took incurred from the policy view); x-022 the policy-count column; x-027 the agent unioned the two dates (2 rows against 1); x-028 the agent left out premium currency; x-030, x-031, x-039 and x-042 one column did not match each | each cross-view answer matches | planned | |
| 15 | x-035 | needs_review | 1 metric view comment | Statement view comment: statement incurred reconciles to claims `Gross Incurred Loss (Original Currency)`. Observed: the agent compared against Net incurred; both queries return 0 rows, so Genie could not grade it | gradable, matching answer | planned | |

### Glossary / UC Pages

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|

### Agent (steps 9-10, exhaustion record required)

| # | Question ids | Category | Ladder step | Change | Exhaustion record | Status | Outcome |
|---|---|---|---|---|---|---|---|

None planned. Metric view steps have not been tried yet.

## Exhaustion records

```json
[]
```

## Reverts carried from the previous iteration

| Action | Why reverted | Questions it regressed |
|---|---|---|

## Benchmark defects (for the owner, not tuned)

| Question id | Problem with the expectation |
|---|---|
| a-023 | The question asks which FX rate date is used; the expected SQL also returns `Claim Count`, which the question does not ask for. The agent's date column matched. |
| a-050 | The wording ("claims that have a cargo, an expenses and a general average section") reads as an intersection count; the expected SQL returns per-section claim counts (3 rows). The agent answered the intersection (1 value). |
| b-121 | The question asks for the valuation date; the expected SQL also returns `Policy Count`. The agent's date column matched. |

These 3 are listed with no ladder step because the benchmark is frozen; the owner decides whether to correct them.
