# Tuning Plan 03 — marine_cargo_loss_ratio_agent

Written by: iteration 2 (session 13, 2026-12-23), from the tuning-split failures in iterations/02.md (eval run 01f1fea0798111d8b9a93ff6858998aa).
Applied by: iteration 3 (session 14, 2026-12-23). Status: applied. Result: eval run 01f1fea7aa3b1e37a77dc7b18ad03395, tuning 118/128 (0.922, +6.25 pp), holdout 34/43 (unchanged).
Rule: MV-first (ladder steps 1-8 before 9-10). Holdout: numbers only.

Iteration 2: tuning 110/128 (0.859), holdout 34/43 (0.791). 18 tuning-split failures. 4 are benchmark defects (a-023, a-050, b-121, x-035), leaving 14 tunable.

Diagnosis evidence: the agent's generated SQL vs the expected SQL for each tuning question in eval run 01f1fea0798111d8b9a93ff6858998aa.

## Actions by metric view

### Cross-view (all three view comments)

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 1 | x-013, x-014, x-024, x-032 | Regression from plan 02 (COALESCE too narrow) | 1 metric view comment | Replace the view-level "leave other missing amounts, averages and ratios NULL" with: after a cross-view LEFT JOIN, COALESCE to 0 counts and the paid, outstanding and recoveries amounts from the joined CTE, and compute ratios on the coalesced value; leave incurred amounts and averages (severity) NULL. Add "COALESCE to 0 after the LEFT JOIN" to the Recoveries (USD) and Net Incurred Loss (USD) comments. Keep "never COALESCE in a single-view query" (it fixed a-046). | coalesced claims columns; a-046, x-015, x-002 keep passing | applied | x-013, x-014, x-032 fixed; a-046, x-015, x-002 still pass; x-024 still fails (agent stayed single-view, see plan 04) |
| 2 | x-006, x-039 | Regression from plan 02 (difference column dropped) | 1 metric view comment | Narrow the "no computed ratio or difference" clause: reconciliation questions ("agree", "compare X on the statement with X in the claims data", "off from") return both values plus `difference` = first minus COALESCE(second, 0). Only questions comparing two different measures (as in x-043, "compare sterling incurred with written premium") get no extra ratio column. | difference column in reconciliations; x-043 keeps passing | applied | x-006 and x-039 fixed; x-043 still passes |

### mv_marine_cargo_loss_ratio_policy_loss_ratio

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 3 | x-009, b-112 | Client identity columns | 1 metric view comment | The Client ID / Client Name dimension comments conflict with the benchmark: x-009 expects Client ID and Client Name, b-112 expects Client Name only. Keep "Client-level answers return Client ID together with Client Name" (it matches most client questions) and check whether b-112's grade is driven by the extra column. If so, list b-112 as a benchmark defect rather than tune against x-009. LIMIT is now applied correctly in both. | x-009 passes | applied (no YAML change) | Comment kept. b-112 differs from its expectation only by the extra Client ID column: reported as benchmark_defect. x-009 still fails (cause not the identity columns; see plan 04) |
| 4 | x-020, x-030 | Missing Policy Count | 1 metric view comment | The plan 02 Policy Count comment had no effect. Move the guidance to the view-level comment: "premium written ... and how many claims" for a year, or premium of the policies "affected" by claims, also returns Policy Count (COUNT DISTINCT Policy Number when summing over claim rows, as in x-030). For a single named year, aggregate without GROUP BY and CROSS JOIN the CTEs. | Policy Count included | applied | x-020 fixed; x-030 still fails (no policy count column, see plan 04) |
| 5 | x-048 | Claims per attribution method | 1 metric view comment | On the policy view Claim Count comment: claims "the attributed clients have" come from the claims view joined on Client ID per client, then summed per attribution method; the loss ratio is SUM(incurred)/SUM(premium) over the per-client CTE. | claims-view client claims | applied | x-048 still fails: the agent now takes incurred from the claims CTE, but the expectation takes incurred and premium from the policy CTE and only Claim Count from the claims view. Wording corrected in plan 04 |
| 6 | x-047 | Share scaled by 100, extra filter | 1 metric view comment | On the GWP comment: "share of total written premium from clients with an open claim" is SUM(premium where the client's Open Claim Count > 0) / SUM(premium), a 0-1 fraction, over all valuation rows (no latest-valuation filter: there is one valuation date). | 0-1 share | applied | x-047 fixed |

### mv_marine_cargo_loss_ratio_claims

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|
| 7 | x-028 | Per-currency FX answer | 1 metric view comment | The plan 02 comments had no effect. Move the guidance into the FX Rate Date dimension comment, which the agent read: one row per FX Rate Type and claim Original Currency with MAX(FX Rate Date) and Claim Count, LEFT JOIN the policy view on FX Rate Type for Premium Currency and Policy Count of policies with claims. | per-currency rows | applied | x-028 fixed |
| 8 | x-046 | Largest-claim lookup | 1 metric view comment | On the Claim ID comment: "the single largest claim" means ORDER BY Gross Incurred Loss (USD) DESC LIMIT 1 in the claims CTE (no ROW_NUMBER), then return Claim ID, Policy Number, the incurred amount and the policy measure asked for. | identifying columns returned | applied | x-046 fixed |

### Glossary / UC Pages

| # | Question ids | Category | Ladder step | Change | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|---|

None planned.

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
| plan 02 "leave other missing amounts NULL" view wording | Stopped COALESCE on outstanding, recoveries and claim counts used in ratios, where the benchmark expects 0 | x-013, x-014, x-024, x-032 |
| plan 02 "no computed difference unless asked" clause | Dropped the expected difference column in reconciliation questions | x-006, x-039 |

## Benchmark defects (for the owner, not tuned)

| Question id | Problem with the expectation |
|---|---|
| a-023 | Expected SQL adds `Claim Count`, which the question does not ask for. |
| a-050 | Wording reads as an intersection count; expected SQL returns per-section counts. |
| b-121 | Expected SQL adds `Policy Count`, which the question does not ask for. |
| x-035 | Expected result is empty, so the grade is always needs_review. |

The benchmark is inconsistent on NULL vs 0 for missing claims amounts after a cross-view join: x-013, x-014 and x-016 COALESCE paid, outstanding and recoveries, while x-002 and x-015 leave incurred NULL. Action 1 follows that split, measure by measure.
