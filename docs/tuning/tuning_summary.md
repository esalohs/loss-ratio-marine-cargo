# Tuning Summary — marine_cargo_loss_ratio_agent

## Result

Stop rule: exhausted after MAX_FIX_ITERATIONS (6). Reason from `benchmark.asymptote`: holdout accuracy is 2.33 pp below its best (tolerance 2.0); 6 tuning plans applied without reaching the asymptote. The last two tuning-split deltas were [1.5626, 0.0] pp, both below the threshold of 1.71 pp, so tuning accuracy has plateaued — the asymptote is blocked solely by the holdout gap. Owner decision: the owner accepted the curve on 2026-12-23 in `docs/tuning/owner_acceptance.md` (commit b30d99c, accepting exactly the `benchmark.asymptote` output above over the 7 history entries); no further iterations are appended. Re-checked in build run 773534597223331: the `asymptote` output is unchanged.

## Accuracy curve

| Iteration | Label | Tuning accuracy | Delta (pp) | Holdout accuracy | Holdout gap to best (pp) |
|---|---|---|---|---|---|
| 0 | baseline | 73.4% (94/128) | — | 79.1% (34/43) | 0.0 |
| 1 | tuning_plan_01 | 87.5% (112/128) | 14.06 | 79.1% (34/43) | 0.0 |
| 2 | tuning_plan_02 | 85.9% (110/128) | -1.56 | 79.1% (34/43) | 0.0 |
| 3 | tuning_plan_03 | 92.2% (118/128) | 6.25 | 79.1% (34/43) | 0.0 |
| 4 | tuning_plan_04 | 94.5% (121/128) | 2.34 | 79.1% (34/43) | 0.0 |
| 5 | tuning_plan_05 | 96.1% (123/128) | 1.56 | 76.7% (33/43) | 2.33 |
| 6 | tuning_plan_06 | 96.1% (123/128) | 0.0 | 76.7% (33/43) | 2.33 |

Best tuning accuracy: 96.1% (iterations 5-6). Best holdout accuracy: 79.1% (iterations 0-4). Holdout fell to 76.7% at iteration 5 and stayed there at iteration 6.

## Changes by ladder step

| Step | Layer | Iterations | Actions applied | Actions reverted |
|---|---|---|---|---|
| 1 | metric view comment | 1, 2, 3, 4, 5, 6 | 40 total (15 in plan 01, 8 in plan 02, 7 in plan 03, 6 in plan 04, 3 in plan 05, 1 in plan 06) | 0 |
| 2 | metric view synonym | — | 0 | 0 |
| 3 | metric view display_name | — | 0 | 0 |
| 4 | metric view format | — | 0 | 0 |
| 5 | metric view expression/FILTER | — | 0 | 0 |
| 6 | metric view new measure/dimension | — | 0 | 0 |
| 7 | metric view join fix | — | 0 | 0 |
| 8 | glossary / UC Page | — | 0 | 0 |
| 9 | agent instruction | — | 0 | 0 |
| 10 | agent example SQL | — | 0 | 0 |

All tuning was done through metric view comment improvements (step 1). No agent-layer changes were needed. Zero instructions and zero example SQL were added.

## Agent-layer changes

None. Every tuning-split failure was addressed by metric view comments (step 1). No exhaustion records were created because no agent-layer change was needed.

## Remaining tuning-split failures

| Question id | Category | Steps tried | Recommended next fix |
|---|---|---|---|
| a-050 | benchmark_defect | — | Owner: fix expectation (intersection count vs per-section counts) |
| b-112 | benchmark_defect | — | Owner: fix expectation (Client Name only vs Client ID + Client Name) |
| b-121 | benchmark_defect | — | Owner: fix expectation (adds Policy Count not asked) |
| x-035 | benchmark_defect | — | Owner: fix expectation (empty expected result, always needs_review) |
| x-020 | Run variability | 1 (comment on Outstanding Loss in plan 05 fixed it; regressed at iteration 6 without a related change) | Intermittent: UW year 2026 has sparse data; re-run may pass |

4 of the 5 remaining tuning-split failures are benchmark defects (expectation problems, not agent problems). The 5th (x-020) is intermittent run variability.

## Benchmark defects reported

| Question id | Problem | First reported |
|---|---|---|
| a-050 | Wording reads as an intersection count; expected SQL returns per-section counts | iteration 2 |
| b-112 | Expects Client Name only, while x-009 and the client comments expect Client ID with Client Name | iteration 2 |
| b-121 | Expected SQL adds `Policy Count`, which the question does not ask for | iteration 1 |
| x-035 | Expected result is empty, so the grade is always needs_review | iteration 1 |
