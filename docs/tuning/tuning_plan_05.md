# Tuning Plan 05 — marine_cargo_loss_ratio_agent

Written by: iteration 4 (session 15, 2026-12-23), from the tuning-split failures in iterations/04.md (eval run 01f1feaea458112ca55db31a1de15ec9).
Applied by: iteration 5 (conditional: run `benchmark.asymptote` first; after iteration 4 it returned reached=false, last deltas [6.25, 2.3437] pp, threshold 2.01 pp).
Rule: MV-first (ladder steps 1-8 before 9-10). Holdout: numbers only.

Iteration 4: tuning 121/128 (0.945), holdout 34/43 (0.791). 7 tuning-split failures. 4 are benchmark defects (a-050, b-112, b-121, x-035), leaving 3 tunable: x-020, x-030, b-127.

Diagnosis evidence: the agent's generated SQL vs the expected SQL for each tuning question in eval run 01f1feaea458112ca55db31a1de15ec9.

## Actions by metric view

### mv_marine_cargo_loss_ratio_claims

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 1 | x-030 | Missing measure column (step 1 on the policy view had no effect in iteration 4) | 1 metric view comment | On Outstanding Loss (USD) (the measure the agent starts from): per interest section of open claims with the premium of the affected policies, return outstanding, the affected-policy premium (policy view CTE per Policy Number) and COUNT(DISTINCT Policy Number) of the affected policies; Claim Status values are exactly 'Open' and 'Closed' (use = 'Open') | policies column | applied | x-030 passes in iteration 5 (eval 01f1feb597981a30964554ddf40858e4) |

### mv_marine_cargo_loss_ratio_policy_loss_ratio

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 2 | x-020 | Missing measure column (regression in iteration 4) | 1 metric view comment | Shorten the Policy Count comment back to one rule up front: 'premium written for a year (so far), with or without claims, always also returns Policy Count'; keep the affected-policies sentence after it | x-020 passes again; x-030 unchanged | applied | x-020 passes again in iteration 5 |
| 3 | b-127 | Ambiguity (view choice) | 1 metric view comment | On Net Incurred Loss (USD) (policy view): gross vs net incurred (recoveries) 'in each underwriting year' answers from this view, which lists every policy year including years without claims (0); add `recoveries` as a synonym of the gross minus net difference only if step 1 fails | b-127 passes | applied | b-127 passes in iteration 5 with step 1 only; the `recoveries` synonym was not needed and not added |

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
| none | plan 04 net gain +3 (5 fixed, 2 new failures); x-020 handled by action 2 instead of a revert | x-020 |

## Benchmark defects (for the owner, not tuned)

| Question id | Problem with the expectation |
|---|---|
| a-050 | Wording reads as an intersection count; expected SQL returns per-section counts. |
| b-112 | Expects Client Name only, while x-009 and the client comments expect Client ID with Client Name. |
| b-121 | Expected SQL adds `Policy Count`, which the question does not ask for. |
| x-035 | Expected result is empty, so the grade is always needs_review. |
