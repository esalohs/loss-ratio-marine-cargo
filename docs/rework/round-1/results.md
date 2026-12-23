# Gate 3 rework, round 1 - results (wave r1, session 29, run 860954589205547)

One row per open `requested` entry of `reviews/decisions.yaml` (gate acceptance, round 1). Each entry now carries `resolution` (round 1, wave r1). `wtw-agentic-de open-requests --gate acceptance` exits 0 (0 open requests). Nothing was deployed; the metric view changes take effect when wave r2 redeploys the views and the agent.

| id | kind | outcome | files changed | evidence |
| --- | --- | --- | --- | --- |
| benchmark_a_050 | benchmark | done | docs/tuning/benchmark/group_a.yml | a-050 expected SQL counts distinct claims with all three interest sections (question unchanged). Read-only run 2026-12-23: 221, equal to the claim_loss cross-check (claims with 3 distinct interests = 221). |
| benchmark_b_112 | benchmark | done | docs/tuning/benchmark/group_b.yml | b-112 expected SQL returns Client ID with Client Name, ordered by premium DESC then Client ID, LIMIT 10 (as x-009). Read-only run: 10 rows. |
| benchmark_b_121 | benchmark | done | docs/tuning/benchmark/group_b.yml | b-121 expected SQL returns the valuation date only (Policy Count removed). Read-only run: 1 row, 2026-12-20. |
| benchmark_x_035 | benchmark | done | docs/tuning/benchmark/cross_view.yml | x-035 reworded, as the request allows, to the number of client, year and currency keys off by more than one unit; tag edge:may_be_empty replaced by edge:zero_count. Read-only run: 1 row, 0. |
| report_r3_t05_broker_offices | metric_view | deferred | ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy_loss_ratio.yml (comments only) | Read-only SQL confirmed the 3 broker-office clients of dim_client have 0 policies and 0 claims, so no loss ratio view can count them. Done in scope: the Is Broker Office comment and the view comment say the loss ratio views only hold clients with policies (or claims). Deferred: a client count over all clients needs a new metric view sourced from dim_client (new YAML, manifest entry, agent data source), outside this request's target. Owner to decide in a later round (add the client view, or accept). |
| report_r3_t06_clients_no_claims | metric_view | done | ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy_loss_ratio.yml | Has Claims comment says the flag is per policy. New measure Clients Without Claims = COUNT(DISTINCT client_party_id) - COUNT(DISTINCT client_party_id) FILTER (WHERE claim_count > 0); the same expression on published policy_loss_ratio returns 1 (expected 1; the per-policy flag gave 3). |
| report_r4_t02_fx_rates | metric_view | done | ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claims.yml | New dimension FX Rate to USD (source.fx_rate_to_usd, already published, so no pipeline change), comment naming rate type ECLIPSE and the rate date (FX Rate Date, latest rate on or before the valuation date). Published values: EUR 1.09, GBP 1.27, USD 1.00, all ECLIPSE at 2026-11-30; paid x rate = paid_usd on every row. |

Checks: `python -m genie_ontology_modeled_knowledge_sdk.mv_yaml validate ontology-metric-views/metric_views` = 3 files, 0 errors, 0 warnings. `manifest build` output equals the committed manifest.json (no change). decisions.yaml validates against decisions.schema.json (0 errors). The three benchmark files parse with unique ids (73, 48, 50).

---

## Re-evaluation (wave r2, session 30, run 860954589205547)

Metric views redeployed and re-registered (run 556241789739483 SUCCESS). Agent redeployed, probed 2/2 SUCCEEDED. Benchmark evaluation run `01f1fee9aad21e5cade10a37a154339a` started 2026-12-23T15:58:17Z. Report simulation rerun via 4 new conversations.

### Benchmark comparison (iteration 6 → rework round 1)

| Split | Before | After | Δ |
| --- | --- | --- | --- |
| Tuning | 123/128 (96.1%) | 123/128 (96.1%) | 0.0 pp |
| Holdout | 33/43 (76.7%) | 34/43 (79.1%) | +2.3 pp |

Tuning-split accuracy unchanged. Holdout improved by one question.

The 4 benchmark-fixed questions (a-050, b-112, b-121, x-035) still fail: the expectations are now correct, but the agent still generates different answers. These are genuine failures, no longer benchmark defects.

| Question | Before (iter 6) | After (rework) | Note |
| --- | --- | --- | --- |
| a-023 | pass | **fail** | Regression: agent returned FX Rate Date grouped by currency instead of a single rate date. Caused by the new FX Rate to USD dimension. |
| x-020 | fail (run variability) | **pass** | Fixed by chance (run variability). |
| a-050 | fail (benchmark defect) | fail | Still fails; expectation now correct (intersection count). |
| b-112 | fail (benchmark defect) | fail | Still fails; expectation now correct (Client ID + Client Name). |
| b-121 | fail (benchmark defect) | fail | Still fails; expectation now correct (valuation date only). |
| x-035 | fail (benchmark defect) | fail (needs_review) | Still fails; expectation now correct (count=0); grader marks needs_review on the empty-vs-zero comparison. |

Benchmark regressions: 1 (a-023). Benchmark fixes: 1 (x-020). Net tuning: unchanged.

### Report simulation comparison (round 1 → rework round 1)

| Report | Before | After | Δ |
| --- | --- | --- | --- |
| R1 Portfolio Underwriting Manager | 8/8 (100.0%) | 8/8 (100.0%) | — |
| R2 Claims Manager | 8/8 (100.0%) | 8/8 (100.0%) | — |
| R3 Client Account Executive | 6/8 (75.0%) | 7/8 (87.5%) | +12.5% |
| R4 Finance and Reconciliation Analyst | 7/8 (87.5%) | 8/8 (100.0%) | +12.5% |
| **Overall** | **29/32 (90.6%)** | **31/32 (96.9%)** | **+6.3%** |

Fixed turns: r3_t06 (Clients Without Claims measure, returns 1), r4_t02 (FX Rate to USD dimension, returns EUR 1.09 / GBP 1.27). Still failing: r3_t05 (broker offices, deferred). Report regressions: 0. Newly failing report answers: 0.

### Summary

6 done requests: 4 benchmark fixes (expectations corrected; questions still fail but are genuine failures), 2 metric view additions (both fix their report turns). 1 deferred (broker offices, needs a new metric view). The report simulation improved 90.6% → 96.9%. The benchmark tuning accuracy is unchanged (96.1%); holdout improved 76.7% → 79.1%. One benchmark regression (a-023, caused by the new FX Rate to USD dimension) offsets x-020 passing by chance.

`needs_full_round(before=96.09, after=96.09, newly_failing_reports=0, threshold=2.0)` = **false**: short confirm round.

---

## Re-evaluation round 2 (wave r2, session 30, run 674546126780559)

Same code as rework round 1. Metric views redeployed and re-registered (run 323294247755741 SUCCESS). Agent redeployed, probed 2/2 SUCCEEDED. Benchmark evaluation run `01f1fefd0ca01336a6a7c52e1f5ead3a`. Report simulation rerun via 4 new conversations.

### Benchmark comparison (rework round 1 → round 2)

| Split | Round 1 | Round 2 | Δ |
| --- | --- | --- | --- |
| Tuning | 123/128 (96.1%) | 120/128 (93.8%) | -2.3 pp |
| Holdout | 34/43 (79.1%) | 35/43 (81.4%) | +2.3 pp |

The tuning score drop is run variability on identical code. SE at 93.8% of 128 = 2.1 pp; drop of 2.3 pp = 1.1 SE.

3 new tuning failures: a-065 (client_statement view, unrelated), x-028 (cross-view FX, possibly related), x-043 (cross-view, unrelated). No code change accounts for them.

### Report simulation: unchanged at 96.9%

`needs_full_round(before=96.09, after=93.75, newly_failing_reports=0, threshold=2.0)` = **true**: full Gate 3 round written.
