# Tuning Summary: Marine Cargo Loss Ratio Agent

Written by session 17 (wave 13, run 704719560704888, 2026-12-26). Agent: `marine_cargo_loss_ratio_agent` (Genie space 01f20090667317c8ba2ac16cadf5937e, dev). Benchmark: 147 questions (112 tuning, 35 holdout), frozen after the baseline. SDK 0.1.16.

## Outcome

**Not converged: `benchmark.asymptote` reports `exhausted`.** Six tuning plans were applied (MAX_FIX_ITERATIONS = 6) and the stop rule was not reached:

```json
{"reached": false, "exhausted": true, "fix_iterations": 6,
 "last_deltas_pp": [6.25, -4.4643], "threshold_pp": 4.66, "noise_pp": 4.66,
 "holdout_gap_pp": 5.7143, "holdout_tolerance_pp": 2.86,
 "reason": "tuning accuracy still improving: last 2 deltas [6.25, -4.4643] pp (each must be < 4.66, max(1.0 pp, 1 SE = 4.66 pp)); 6 tuning plans applied without reaching the asymptote"}
```

The curve oscillates between 56% and 66% on the tuning split with no trend; most remaining failures are scoring or data artefacts rather than semantic errors (see below). **The owner decides** whether to append iterations or accept the curve with `wtw-agentic-de accept-tuning --reason "..."` (writes and commits `docs/tuning/owner_acceptance.md`). This session did not write that file.

Accuracy target (reported, not gated): `ACCURACY_GATE` = 70%. Latest overall 59.9% (88/147): not met.

## Accuracy curve

| Iteration | Eval run | Tuning | Holdout | Tuning delta (pp) |
|---|---|---|---|---|
| 0 baseline | 01f20094dd2b148cb75ccb566fe557ec | 62.5% (70/112) | 65.7% (23/35) | |
| 1 | 01f2009b660b16a9b60d4f10a6408194 | 66.1% (74/112) | 60.0% (21/35) | +3.57 |
| 2 | 01f200a184e2156387b43a7bac06b5ae | 65.2% (73/112) | 71.4% (25/35) | -0.89 |
| 3 | 01f200a7b0c3147499b1d9c327e3ea98 | 58.0% (65/112) | 65.7% (23/35) | -7.14 |
| 4 | 01f200ae3238131e92a28a1b9a406883 | 56.2% (63/112) | 62.9% (22/35) | -1.79 |
| 5 | 01f200b502c3168f8d8996a2209b2b2c | 62.5% (70/112) | 68.6% (24/35) | +6.25 |
| 6 | 01f200c33b0917699227d2c46be7b904 | 58.0% (65/112) | 65.7% (23/35) | -4.46 |

Iteration 6 tuning split by view: claim_financials 19/20, policy 24/27, excluded_records 10/26, cross-view 12/39.

## Changes by ladder step

All changes are on the metric views unless stated. Details and outcomes: `tuning_plan_01.md` to `tuning_plan_06.md`.

| Ladder step | Iteration(s) | Changes |
|---|---|---|
| 1 comment | 1-6 | ~30 comment changes: claim_financials (Outstanding Reserves totals, top-N Claim ID grouping, cross-view CTE pattern), excluded_records (empty-table behaviour, Rule codes, Reason grouping, Action redundancy), policy (Claim Count routing, Is Immature, Paid Loss Ratio and Policies With Claims as fractions, Outstanding Reserves routing, Incurred Losses COALESCE, Claim Frequency), cross-view pattern on all three views |
| 2 synonyms | 1, 2, 4, 6 | excluded_records failed-check synonyms and Rule synonyms; policy Maturity Status synonyms; Claim Frequency "claims per policy" |
| 3 display_name | none | not needed |
| 4 format | none | unit problems were handled by comments (fraction 0-1) |
| 5 expression / FILTER | 3, 4 | excluded_records expression change (it3, harmful, superseded in it4); policy Claim Frequency redefined as claims / Policy Count (it4) |
| 6 new or removed measure | 3, 4 | claim_financials severity-with-counts measure (it3); policy cross-view frequency measure (it3, unused); excluded_records measure removed and Excluded Share added (it4) |
| 7 join fix | none | not applicable: cross-view joins follow verified cardinality; failures are SQL-shape differences, not fan-out |
| 8 glossary / UC Page | 3 | DRAFT UC Page f6e4899f-f511-4d1f-95ce-24c5b2e893fb for excluded-records terms |
| 9 agent instruction | 4 | 1 instruction (top-N claims must include Claim ID), for a-035, with exhaustion record in tuning_plan_04.md |
| 10 example SQL | 5 (reverted) | 0: the a-035 example SQL was not applied (single-view, single-measure is forbidden) |

Agent layer total: **1 text instruction, 0 example SQL.** The instruction is needed because a-035 failed after every applicable step 1-8 (exhaustion record in plan 04); it has not fixed a-035 either.

## Remaining tuning-split failures (iteration 6, 47)

| Question ids | Category | Steps tried (iteration) | Steps left / why stopped |
|---|---|---|---|
| a-041, a-042, a-043, a-044, a-045, a-046, a-049, b-022, b-105, b-107, b-110, b-112, b-116 (13; 12 needs_review in iteration 6, a-043 scored BAD; x-027 is also needs_review) | Benchmark defect (data): `excluded_records` source has 0 rows, so the scorer cannot confirm structurally correct SQL | 1 (1, 2, 4), 2 (1, 2), 5 (3), 6 (4), 8 (3) | Not fixable by tuning; owner review or non-empty test data |
| x-001, x-002, x-004, x-006, x-008, x-009, x-010, x-013, x-014, x-016, x-018, x-022, x-024, x-027, x-028, x-029, x-030, x-032, x-033, x-035, x-036, x-038, x-039, x-040, x-042, x-043 (26) | Join issue (SQL shape): valid cross-view CTE SQL scored BAD for aliasing, extra columns or `IS NOT NULL` filters; strongly run-to-run variable | 1 (1, 2, 3, 6), 6 (3, x-016), 7 not applicable | Steps 9-10 not tried: no exhaustion record per question, and agent rules for SQL shape risk regressions |
| x-015 | Synonym gap | 6 (3), 5 (4), 1 + 2 (6) | Routing now correct (single-view Claim Frequency); still BAD on grain and `IS NOT NULL` |
| a-035 | Ambiguity (top-N grain) | 1 (1, 3), 2-8 not applicable (3), 9 (4), 10 reverted (5) | Exhausted |
| b-114 | Filter / edge (redundant `Action` filter) | 1 (4, 5, 6), 2 (4) | Scoring strictness: SQL is equivalent |
| b-115, b-111 | Filter / edge | 1 + 2 (4, 5), 5 (3), 6 (4) | Passed in earlier iterations; run-to-run variance |
| b-032 | Unit / format (x100) | 1 (2, 5) | Passed in iteration 5; regressed in 6 |
| a-048, b-028 | Benchmark defect (scoring strictness): try_divide vs NULLIF, CTE with LAG | 6 (4) | Functionally equivalent SQL |

Iteration 6 vs 5: fixed x-003, x-012; regressed b-032, b-111, b-115, x-013, x-036, x-038, x-042. No regression is in a question that plan 06 targeted, and the plan 06 changes (one comment on excluded_records Action, one synonym and one comment on policy Claim Frequency) do not touch the regressed measures except b-111/b-115 (same view, different columns); the swing is within the 4.66 pp noise band.

## For the owner

* Decide: accept the curve (`wtw-agentic-de accept-tuning --reason "..."`) or append iterations. Without `docs/tuning/owner_acceptance.md` the wave 13 `asymptote` check fails.
* 13 needs_review questions depend on `excluded_records` having rows; with test data they would likely score.
* Cross-view and strictness failures (about 30) are scorer-shape differences; a manual review of iteration 6 answers could count several as correct.
* Holdout was read as numbers only.
