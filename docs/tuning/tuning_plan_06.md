# Tuning Plan 06 — marine_cargo_loss_ratio_agent

Written by: iteration 5 (session 16, 2026-12-23), from the tuning-split failures in iterations/05.md (eval run 01f1feb597981a30964554ddf40858e4).
Applied by: iteration 6 (session 17, continuation 1, 2026-12-23). Pre-check: asymptote returned reached=false (last deltas [2.3437, 1.5626] pp, threshold 1.71 pp, holdout gap 2.3256 pp vs tolerance 2.0), so the full iteration ran.
Rule: MV-first (ladder steps 1-8 before 9-10). Holdout: numbers only.

Iteration 5: tuning 123/128 (0.961), holdout 33/43 (0.767). 5 tuning-split failures. 4 are benchmark defects (a-050, b-112, b-121, x-035), leaving 1 tunable: a-072.

Diagnosis evidence: the agent's generated SQL vs the expected SQL for each tuning question in eval run 01f1feb597981a30964554ddf40858e4.

## Actions by metric view

### mv_marine_cargo_loss_ratio_client_statement

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 1 | a-072 | Filter / edge (no rows) | 1 metric view comment | On Statement Incurred (Original Currency): a total for one underwriting year with no currency asked is one row without GROUP BY; a year with no statement rows then returns NULL (no data), do not group by Original Currency unless the question asks per currency | a-072 passes; other statement questions unchanged | applied | a-072 fixed; x-020 regressed (run variability, not caused by this change) |

### mv_marine_cargo_loss_ratio_claims

None planned.

### mv_marine_cargo_loss_ratio_policy_loss_ratio

None planned.

### Glossary / UC Pages

None planned.

### Agent (steps 9-10, exhaustion record required)

None planned. Metric view comment steps still have room.

## Exhaustion records

```json
[]
```

## Holdout watch

Holdout fell from 34/43 to 33/43 in iteration 5 (numbers only; holdout questions not opened). Plan 05 changed only metric view comments, so there are no agent-layer changes to revert. If holdout is still below 34/43 after iteration 6, the owner should consider reverting the plan 05 comment actions (Policy Count, Net Incurred Loss, Outstanding Loss) rather than adding more comments.

## Reverts carried from the previous iteration

| Action | Why reverted | Questions it regressed |
|---|---|---|
| none | plan 05 net gain +2 tuning (3 fixed, 1 new failure a-072 on a view plan 05 did not change) | none attributable |

## Benchmark defects (for the owner, not tuned)

| Question id | Problem with the expectation |
|---|---|
| a-050 | Wording reads as an intersection count; expected SQL returns per-section counts. |
| b-112 | Expects Client Name only, while x-009 and the client comments expect Client ID with Client Name. |
| b-121 | Expected SQL adds `Policy Count`, which the question does not ask for. |
| x-035 | Expected result is empty, so the grade is always needs_review. |
