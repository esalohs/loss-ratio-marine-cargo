# Gate 3 round 1: change requests

Source: `reviews/gate3-acceptance/round-1/questions.yaml`, signed off by ethan.lee@databricks.com on 2026-12-23 (`approve: true`, comment "Approving with fixes"). Recorded in `reviews/decisions.yaml` with `status: requested` by session G3 (wave a2, run 860954589205547). Waves `r1` (apply) and `r2` (confirm round) act on them.

7 change requests: 4 benchmark, 3 metric_view, 0 pipeline. `publish_pages` was answered `yes` (kind `none`: no build change; the owner runs `wtw-agentic-de publish-pages` after sign-off). `other_changes` was left empty.

| id | kind | description | targets | additive |
|---|---|---|---|---|
| benchmark_a_050 | benchmark | Rewrite the a-050 expected SQL to count distinct claims that have all three sections (or reword the question to ask for a count per section), then regrade. | `docs/tuning/benchmark/group_a.yml`, `a-050` | n/a |
| benchmark_b_112 | benchmark | Change the b-112 expected SQL to return Client ID with Client Name, as x-009 does, then regrade. | `docs/tuning/benchmark/group_b.yml`, `b-112` | n/a |
| benchmark_b_121 | benchmark | Remove Policy Count from the b-121 expected SQL so it returns the valuation date only, then regrade. | `docs/tuning/benchmark/group_b.yml`, `b-121` | n/a |
| benchmark_x_035 | benchmark | Rewrite x-035 so its expected result is not empty (for example ask for the number of keys off by more than one unit, expected 0), then regrade. | `docs/tuning/benchmark/cross_view.yml`, `x-035` | n/a |
| report_r3_t05_broker_offices | metric_view | Expose every client with the broker-office flag in a metric view (a client count measure over all clients, not only clients with policies) and say in the comment that the loss ratio views only hold clients with policies. | `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy_loss_ratio.yml`, `Is Broker Office` | n/a |
| report_r3_t06_clients_no_claims | metric_view | Say in the Has Claims comment that the flag is per policy, and add a client-level measure counting clients with no claims on any policy. | `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy_loss_ratio.yml`, `Has Claims` | n/a |
| report_r4_t02_fx_rates | metric_view | Add the FX rate to USD used for the USD amounts as a dimension of the claims metric view, with a comment naming the rate type and rate date. | `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claims.yml`, `FX Rate to USD` | n/a |

`additive` is only set for `pipeline` changes; none were requested.

Note: report_r3_t05_broker_offices was answered `fix` although the package recommended `investigate`; session 27 inferred (without querying) that the 3 broker-office clients have no policies or claims. The rework session should confirm that from the data before changing the metric view.
