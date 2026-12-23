# Gate 3 acceptance review, round 2 (confirm): loss_ratio_marine_cargo

Session 30 (wave r2), build run 860954589205547, 2026-12-23. This is a short confirm round following 7 rework requests from round 1 (6 done, 1 deferred).

**These scores are build checks on development data, not client results.**

## Changes applied (wave r1, session 29)

| Request | Kind | Outcome |
|---|---|---|
| benchmark_a_050 | benchmark | done: expected SQL rewritten (intersection count); question still fails (genuine failure). |
| benchmark_b_112 | benchmark | done: expected SQL returns Client ID + Client Name; question still fails. |
| benchmark_b_121 | benchmark | done: expected SQL returns valuation date only; question still fails. |
| benchmark_x_035 | benchmark | done: question reworded (count of keys off by >1 unit, expected 0); still needs_review. |
| report_r3_t05_broker_offices | metric_view | deferred: 3 broker-office clients have 0 policies and 0 claims; a new dim_client metric view needed, outside scope. Comments updated. |
| report_r3_t06_clients_no_claims | metric_view | done: new measure Clients Without Claims added to policy_loss_ratio; report turn now passes (1). |
| report_r4_t02_fx_rates | metric_view | done: new dimension FX Rate to USD added to claims; report turn now passes (EUR 1.09, GBP 1.27). |

## Scores before and after

| Metric | Round 1 | After rework | Delta |
|---|---|---|---|
| Benchmark tuning | 123/128 (96.1%) | 123/128 (96.1%) | 0.0 pp |
| Benchmark holdout | 33/43 (76.7%) | 34/43 (79.1%) | +2.3 pp |
| Report simulation | 29/32 (90.6%) | 31/32 (96.9%) | +6.3% |

## Regressions

1 benchmark regression: **a-023** ("Which rate date is used to convert claim amounts to US dollars?") passed at iteration 6 but fails after the rework. The new FX Rate to USD dimension caused the agent to return the rate date grouped by currency rather than a single value. This is a side effect of the r4_t02 fix (adding the FX rate dimension); the report-simulation question (r4_t02) passes because it asks for FX rates per currency, while the benchmark question (a-023) asks for a single rate date.

0 report regressions.

## Deferred

report_r3_t05_broker_offices: the 3 broker-office clients have no policies or claims; counting them needs a new metric view over dim_client (new YAML, manifest entry, agent data source). The owner can add it in a future build or accept that client counts outside the loss ratio book are out of scope.

## Evidence

* Benchmark eval run: `01f1fee9aad21e5cade10a37a154339a` (started 2026-12-23T15:58:17Z)
* Registration job run: 556241789739483 (SUCCESS, 2026-12-23 15:50-15:53 UTC)
* Agent probe: 2/2 SUCCEEDED (sample question + Clients Without Claims)
* Report conversations: `01f1feea36b31ae5a3f2eeb6c9debf1d` (R1), `01f1feea36c6197b84c32a2d573e1746` (R2), `01f1feea3769178cb42a26e65231ae1a` (R3), `01f1feea36d61ffdbcdf0cff0904017c` (R4)
* `docs/rework/round-1/results.md` has the full per-request comparison
* `docs/tuning/accuracy_history.json` has the rework_round_1 entry
