# Build summary: loss_ratio_marine_cargo

Domain `marine_cargo_loss_ratio`, line of business `marine_cargo`. Written by session G3F (wave a3), build run 481997796110193 (job 785333219492821), branch `genie-build-development`, 2026-12-23.

* SDK: `genie_ontology_modeled_knowledge_sdk` 0.1.14 (releases volume `/Volumes/crb_we_wtw_agentic_de_dev/ontology_sdk/sdk_wheels/releases/0.1.14/`)
* genie-build-waves: v0.2.2
* Earlier build runs of this project: 805753520535037, 221044510330591, 860954589205547, 674546126780559 (see `docs/sessions/`)

## Deployed assets

| Asset | Identifier | Details |
| --- | --- | --- |
| Pipeline | `[dev ethan_lee] loss_ratio_marine_cargo_pipeline`, id `7a224609-2a92-4f26-9501-038b9ccfdb59` | Bundle `data-pipelines/`, target dev; final converge update `603c2cdf-3d18-4f73-a80c-bf389742d660` COMPLETED ([RUN_NOTES](../data-pipelines/RUN_NOTES.md)) |
| Transform tables | `crb_we_marine_uat.dev_ethan_lee_transform_v2`: `t_claim`, `t_claim_financials`, `t_claim_interest`, `t_policy`, `t_fx_rate`, `t_client`, plus 6 `t_*_quarantine` tables | Row counts in [RUN_NOTES](../data-pipelines/RUN_NOTES.md) |
| Published tables | `crb_we_marine_uat.dev_ethan_lee_published_v2`: `claim_loss`, `policy_loss_ratio`, `claim_loss_by_client_year_currency`, `dim_client`, `dim_policy` | Reconciled at Gate 2 ([data profiles](data_profiles/)) |
| Metric views | `crb_we_marine_uat.dev_ethan_lee_published_v2`: `mv_marine_cargo_loss_ratio_claims`, `mv_marine_cargo_loss_ratio_client_statement`, `mv_marine_cargo_loss_ratio_policy_loss_ratio` | Registered by job `[dev ethan_lee] register_metric_views` (id 295321043614339); last rework re-registration run 323294247755741 SUCCESS ([registration results](registration/registration_results.md)) |
| Pages | 23 glossary Pages, status DRAFT, in domain `domains/2f580409-90c9-411e-a608-cec1651846a2` | Page ids in [pages results](pages/pages_results.md); domain linking dry run in [domain links](pages/domain_links.md) |
| Genie Agent | `[dev ethan_lee] Marine Cargo Loss Ratio Agent`, space id `01f1fe8c7eff112eaa2e7537beb90e49` | Bundle `ontology-genie-agents/`, target dev ([deployment results](deployment/deployment_results.md)) |

## Review rounds

| Gate | Round | Sheet | Outcome | Answered by / on |
| --- | --- | --- | --- | --- |
| Gate 1 (design) | 1 | [questions.yaml](../reviews/gate1-design/round-1/questions.yaml) | Approved (recommended answers; conveyance left out, written premium as denominator) | ethan.lee@databricks.com, 2026-12-22 |
| Gate 2 (data) | 1 | [questions.yaml](../reviews/gate2-data/round-1/questions.yaml) | Approved | ethan.lee@databricks.com, 2026-12-22 |
| Gate 3 (acceptance) | 1 | [questions.yaml](../reviews/gate3-acceptance/round-1/questions.yaml) | Approved with 7 change requests (reworked in waves r1/r2) | ethan.lee@databricks.com, 2026-12-23 |
| Gate 3 (acceptance) | 2 (confirm round) | [questions.yaml](../reviews/gate3-acceptance/round-2/questions.yaml) | Approved; all 9 findings answered `accept`, no new change requests | ethan.lee@databricks.com, 2026-12-23 |

All answers are recorded in the ledger [reviews/decisions.yaml](../reviews/decisions.yaml) (39 entries; round 2 added 9, all `status: current`). `wtw-agentic-de open-requests --gate acceptance` reports 0 open requests.

## Gate 3 change requests and resolutions

From the ledger and [rework round 1 results](rework/round-1/results.md); requests listed in [rework round 1 requests](rework/round-1/requests.md).

| Request | Kind | Resolution | Confirmed in round 2 |
| --- | --- | --- | --- |
| `benchmark_a_050` | benchmark | done: expected SQL counts distinct claims with all three interest sections | `confirm_benchmark_a_050`: accept |
| `benchmark_b_112` | benchmark | done: expected SQL returns Client ID with Client Name | `confirm_benchmark_b_112`: accept |
| `benchmark_b_121` | benchmark | done: expected SQL returns the valuation date only | `confirm_benchmark_b_121`: accept |
| `benchmark_x_035` | benchmark | done: question reworded so the expected result is not empty | `confirm_benchmark_x_035`: accept |
| `report_r3_t06_clients_no_claims` | metric_view | done: Has Claims comment states per-policy grain; new Clients Without Claims measure | `confirm_report_r3_t06_clients_no_claims`: accept |
| `report_r4_t02_fx_rates` | metric_view | done: new FX Rate to USD dimension with rate type and rate date comment | `confirm_report_r4_t02_fx_rates`: accept |
| `report_r3_t05_broker_offices` | metric_view | deferred: needs a new client metric view over dim_client | `confirm_deferred`: accept (stays out of scope) |

Round 2 also accepted the regressions (`confirm_regressions`: tuning 96.1% to 93.8% judged run variability, 0 report regressions) and the overall assessment (`confirm_overall_assessment`). Scores after rework: tuning 120/128 (93.8%), holdout 35/43 (81.4%), report simulation 96.9% ([report simulation results](evaluation/report_simulation_results.md), [accuracy history](tuning/accuracy_history.json)).

## Lessons

[LESSONS.md](LESSONS.md): 8 lessons; `wtw-agentic-de publish-lessons --dry-run` passes. Not published.

## Entity-relationship diagram

Generated from joins.json. Interactive version with measures and SQL: [erd.html](erd/erd.html).
```mermaid
erDiagram
  STG__ECLIPSE_LOSS {
    key LossId PK
  }
  INT__ECLIPSE_CLAIMS_REBUILT {
    key BrokerClaimNumber PK
    key CurrencyCode PK
    key interest PK
  }
  LOSS_CLAIMS {
    key claim_id PK
  }
  LOSS_CLAIMS_FINANCIAL_DETAIL {
    key loss_claims_financial_detail_id PK
  }
  CLAIM_POLICY {
    key claim_policy_id PK
  }
  PAS_POLICY {
    key policy_id PK
  }
  FX_RATES {
    key currency_code PK
    key rate_type PK
    key effective_date PK
  }
  CLIENT_PARTY {
    key party_id PK
  }
  STG__ECLIPSE_LOSS }o--|| LOSS_CLAIMS : "BrokerClaimNumber = broker_claim_number"
  INT__ECLIPSE_CLAIMS_REBUILT }o--|| LOSS_CLAIMS : "BrokerClaimNumber = broker_claim_number"
  STG__ECLIPSE_LOSS }o--|| INT__ECLIPSE_CLAIMS_REBUILT : "BrokerClaimNumber = BrokerClaimNumber, CurrencyCode = CurrencyCode, interest = interest"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| LOSS_CLAIMS : "claim_id = claim_id"
  LOSS_CLAIMS }o--|| CLAIM_POLICY : "claim_policy_id = claim_policy_id"
  CLAIM_POLICY ||--|| PAS_POLICY : "pas_policy_id = policy_id"
  CLAIM_POLICY ||--|| PAS_POLICY : "policy_number = policy_number"
  STG__ECLIPSE_LOSS }o--|| PAS_POLICY : "PASPolicyId = policy_id"
  STG__ECLIPSE_LOSS }o--|| PAS_POLICY : "PolicyNumber = policy_number"
  LOSS_CLAIMS }o--|| CLIENT_PARTY : "client_party_id = party_id"
  LOSS_CLAIMS }o..|| CLIENT_PARTY : "FAILED: client_party_id = global_party_id"
  STG__ECLIPSE_LOSS }o..o{ CLIENT_PARTY : "FAILED: GlobalClientId = global_party_id"
  STG__ECLIPSE_LOSS }o..|| CLIENT_PARTY : "FAILED: GlobalClientId = party_id"
  STG__ECLIPSE_LOSS }o--|| FX_RATES : "CurrencyCode = currency_code"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| FX_RATES : "currency_code = currency_code"
  %% lineage (derived): STG__ECLIPSE_LOSS -> INT__ECLIPSE_CLAIMS_REBUILT
```

## Next steps

```
next steps after the build (nothing is published automatically; review each dry run first):
  wtw-agentic-de publish-lessons --dry-run                         # checks docs/LESSONS.md; changes nothing
  wtw-agentic-de publish-lessons                                   # copies it to /Volumes/crb_we_wtw_agentic_de_dev/ontology_sdk/lessons/loss_ratio_marine_cargo/LESSONS.md
  # Gate 3 publish_pages is not answered: no Pages are published
```
