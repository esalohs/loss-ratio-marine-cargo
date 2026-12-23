# Tuning Plan 04 — marine_cargo_loss_ratio_agent

Written by: iteration 3 (session 14, 2026-12-23), from the tuning-split failures in iterations/03.md (eval run 01f1fea7aa3b1e37a77dc7b18ad03395).
Applied by: iteration 4 (conditional: run `benchmark.asymptote` first; it returned reached=false after iteration 3, last deltas [-1.5625, 6.25] pp, threshold 2.37 pp).
Rule: MV-first (ladder steps 1-8 before 9-10). Holdout: numbers only.

Iteration 3: tuning 118/128 (0.922), holdout 34/43 (0.791). 10 tuning-split failures. 4 are benchmark defects (a-050, b-112, b-121, x-035), leaving 6 tunable: a-002, a-045, x-009, x-024, x-030, x-048.

Diagnosis evidence: the agent's generated SQL vs the expected SQL for each tuning question in eval run 01f1fea7aa3b1e37a77dc7b18ad03395.

## Actions by metric view

### mv_marine_cargo_loss_ratio_claims

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 1 | a-002 | Ambiguity (new in iteration 3) | 1 metric view comment | The agent read 'cargo claims' as the cargo section and used Gross Incurred Loss excl General Average (USD). On Gross Incurred Loss (USD): 'cargo claims' or 'marine cargo claims' means all claims of this view, every interest section. On Gross Incurred Loss excl General Average (USD): use it only when the question leaves out general average or names the cargo and expenses sections. | all-section total | planned | |
| 2 | a-045 | Filter / edge (new in iteration 3) | 1 metric view comment | The agent added WHERE `Is General Average` = true, so only one section is returned. On General Average Claim Count: the measure already filters on the general average section; do not add an Is General Average filter; per Interest Section, list every section (sections without general average show 0). | one row per section | planned | |
| 3 | x-024 | Join issue | 1 metric view comment | The agent answered from the policy view alone and returned only the ratio. On Net Incurred Loss (USD) (claims view): a net incurred to premium-at-share ratio by year returns premium at share (policy view CTE), net incurred from this view (COALESCE 0 after the LEFT JOIN) and the ratio on the coalesced value. | three columns per year from two CTEs | planned | |

### mv_marine_cargo_loss_ratio_policy_loss_ratio

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 4 | x-048 | Join issue (plan 03 action 5 wording wrong) | 1 metric view comment | Correct the Claim Count comment: per Client Attribution Method, take Gross Incurred Loss (USD) and Gross Written Premium (USD) from this view per Client ID and method, and only Claim Count from the claims view per Client ID (COALESCE 0); loss ratio = SUM(incurred) / SUM(premium) per method. | policy-view incurred | planned | |
| 5 | x-030 | Missing measure column | 1 metric view comment | The agent did not return the number of affected policies. On Policy Count: premium of the policies affected by claims per section or other claims grouping also returns COUNT(DISTINCT Policy Number) of those policies. Also on the claims Interest Section comment: values are exactly 'cargo', 'expenses', 'general average'; do not filter on them unless the question names a subset. | policies column | planned | |
| 6 | x-009 | Filter / edge | 1 metric view comment | Generated SQL matches the expectation except for the tie-break and the NOT NULL filters. On GWP 'Top N clients': break ties with Client ID ascending (ORDER BY premium DESC, Client ID) and do not add IS NOT NULL filters. Check the row values first: if the only difference is the 5th-row tie, keep the action; otherwise reclassify. | x-009 passes; b-112 unchanged | planned | |

### Glossary / UC Pages

None planned.

### Agent (steps 9-10, exhaustion record required)

None planned. Metric view comment steps still have room.

## Exhaustion records

```json
[]
```

## Reverts carried from the previous iteration

| Action | Why reverted | Questions it regressed |
|---|---|---|
| plan 03 action 5 wording "aggregate Claim Count and Gross Incurred Loss (USD) per Client ID in the claims CTE" | Moves incurred to the claims view; the expectation takes incurred from the policy view | x-048 (still failing, no new regression) |

## Benchmark defects (for the owner, not tuned)

| Question id | Problem with the expectation |
|---|---|
| a-050 | Wording reads as an intersection count; expected SQL returns per-section counts. |
| b-112 | Expects Client Name only, while x-009 and the client comments expect Client ID with Client Name; the generated SQL differs only by that column. |
| b-121 | Expected SQL adds `Policy Count`, which the question does not ask for. |
| x-035 | Expected result is empty, so the grade is always needs_review. |
