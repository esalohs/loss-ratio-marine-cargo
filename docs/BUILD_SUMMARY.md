# Build summary: loss_ratio_marine_cargo

Domain `marine_cargo_loss_ratio`, bundle target `dev`, branch `genie-build-development-v4`. Written by session G3F (wave a3) on 2026-12-26.

* Build run id: 1050989213997742 (job 748118729338354). Earlier runs of this build: see [sessions/INDEX.md](sessions/INDEX.md).
* SDK: genie_ontology_modeled_knowledge_sdk 0.1.16 (released wheel); CLI `wtw-agentic-de 0.1.16`.
* genie-build-waves: v0.2.2.
* Outcome: Gate 1, Gate 2 and Gate 3 approved; no open change requests (`wtw-agentic-de open-requests --gate acceptance`: 0). Nothing was published: all Pages are DRAFT; publishing is done by `wtw-agentic-de promote`.

## Deployed assets (dev)

### Pipeline

| Asset | Id | Details |
| --- | --- | --- |
| [`[dev ethan_lee] loss_ratio_marine_cargo_pipeline`](/pipelines/c9accbcb-a566-4fe4-918c-c98d98c2b3b5) | c9accbcb-a566-4fe4-918c-c98d98c2b3b5 | bundle `data-pipelines`, resource `de_pipeline`; run notes [data-pipelines/RUN_NOTES.md](../data-pipelines/RUN_NOTES.md), design [design/pipeline_design.md](design/pipeline_design.md) |

### Transform tables (`crb_we_marine_uat.dev_ethan_lee_marine_cargo_transform`)

* [t_fx_rate](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_transform/t_fx_rate)
* [t_policy](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_transform/t_policy)
* [t_policy_quarantine](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_transform/t_policy_quarantine)
* [t_claim](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_transform/t_claim)
* [t_claim_quarantine](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_transform/t_claim_quarantine)
* [t_claim_financial](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_transform/t_claim_financial)
* [t_claim_financial_quarantine](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_transform/t_claim_financial_quarantine)

### Published tables (`crb_we_marine_uat.dev_ethan_lee_marine_cargo_published`)

* [policy_loss_ratio](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_published/policy_loss_ratio)
* [loss_ratio_by_year_class](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_published/loss_ratio_by_year_class)
* [claim_financials](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_published/claim_financials)
* [excluded_records](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_published/excluded_records) (0 rows on development data: every rule passes)

Profiles: [data_profiles/published/](data_profiles/published/). Reconciliation: [reconciliation/results.md](reconciliation/results.md).

### Metric views (`crb_we_marine_uat.dev_ethan_lee_marine_cargo_published`)

Bundle `ontology-metric-views`, registered by the `[dev ethan_lee] register_metric_views` job ([job 482453547967950](/jobs/482453547967950)); results [registration/registration_results.md](registration/registration_results.md), target [registration/resolved_target.json](registration/resolved_target.json).

* [mv_marine_cargo_loss_ratio_policy](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_published/mv_marine_cargo_loss_ratio_policy)
* [mv_marine_cargo_loss_ratio_claim_financials](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_published/mv_marine_cargo_loss_ratio_claim_financials)
* [mv_marine_cargo_loss_ratio_excluded_records](/explore/data/crb_we_marine_uat/dev_ethan_lee_marine_cargo_published/mv_marine_cargo_loss_ratio_excluded_records)

### Genie Agent

| Agent | Space id | Details |
| --- | --- | --- |
| [`[dev ethan_lee] Marine Cargo Loss Ratio Agent`](/genie/rooms/01f20090667317c8ba2ac16cadf5937e) | 01f20090667317c8ba2ac16cadf5937e | bundle `ontology-genie-agents`, resource `marine_cargo_loss_ratio_agent`; [deployment/deployment_results.md](deployment/deployment_results.md), tuning [tuning/tuning_summary.md](tuning/tuning_summary.md), report simulation [evaluation/report_simulation_results.md](evaluation/report_simulation_results.md) (32 of 32) |

### UC Pages (DRAFT, domain `domains/2f580409-90c9-411e-a608-cec1651846a2`)

All 27 Pages are DRAFT; details in [pages/pages_results.md](pages/pages_results.md). Shared terms in `docs/glossary/shared/` are build context only and have no Pages.

| Term | Page id |
| --- | --- |
| Allocated Claims Expenses | f489267e-9a39-43b9-8e5e-f0a24c4ce26c |
| Claim Count | 05313ae2-14b4-4dc3-ab09-2d677fbc1a09 |
| Claim Status | ceaf74cc-ba10-4426-ab07-83867ee8f28c |
| Class of Business | e354b627-d290-469c-9be9-9bdeb79f14b8 |
| Declaration | fa0221db-0b06-4871-8464-0aa17501d088 |
| Deposit Premium | 5e13eb74-bb89-4d6f-9be9-45a4682cc596 |
| Earned Premium | 99e4d660-4490-489f-a907-85312a346f0d |
| General Average | 6a7a922a-1738-4254-b980-2328f56e1576 |
| Gross Incurred Loss Ratio | cc0f79b8-18b1-427f-8463-fa0e6289cb64 |
| Gross Written Premium | 219e419b-0cd9-4743-b6e4-67001b2031b5 |
| Hull and Machinery | d1bb3895-de41-4d86-a99c-f7c847a7cd13 |
| IBNR | 6251b240-a8f3-4364-a172-2063446670df |
| Immature Underwriting Year | 62a2aa72-2758-4d7e-918f-b0abb550fdc7 |
| Incurred Losses | d0ddfc00-3ed1-417c-aff5-f5c34991b6e0 |
| Marine Cargo Insurance | d3dabfd8-c268-4535-b83e-f11f12ae2bc4 |
| Marine Liability | 694a8257-f764-4927-9d32-b5fc2b74d398 |
| Open Cover | 09edea0d-2da5-4930-8e35-47be913be495 |
| Paid Loss Ratio | 8a39a3e0-2e6b-4d4b-bda0-7315a2bbf9a8 |
| Paid Losses | 13c6b900-85f8-4e5b-bfa4-171cfb8a2a98 |
| Particular Average | bcd6edd1-ab82-46c7-993b-b52053832666 |
| Recoveries | 6a8c1209-e8c9-4909-b66c-29c7b5ffe0bf |
| Reporting Currency | 3cadbaf1-ece1-4066-9076-c458a14b0232 |
| Salvage | 7f4cad3c-ef4a-4525-bd1e-fb5efb3706a4 |
| Single Voyage Policy | 422bbb91-52fb-4a6f-8fad-251f379e4241 |
| Subrogation | 478e1410-501b-48cf-8b1b-ad3043dcf4c2 |
| Underwriting Year | 51478331-634e-417e-9817-d16dfeac5027 |
| Data Quality Exceptions (Excluded and Flagged Records) | f6e4899f-f511-4d1f-95ce-24c5b2e893fb (added in tuning iteration 3) |

Every created object is recorded for removal in [resources/created.json](resources/created.json).

## Review rounds

| Gate | Round | Outcome | Signed off | Ledger |
| --- | --- | --- | --- | --- |
| Gate 1 design | [round 1](../reviews/gate1-design/round-1/README.md) | Approved; one change requested (`valuation_date`: use the claims valuation date) | ethan.lee@databricks.com, 2026-12-25 | 18 entries, design round 1 |
| Gate 1 design | [round 2](../reviews/gate1-design/round-2/README.md) | Approved; no change requests (`valuation_date_rule` = latest claims valuation; table scope 6 included) | ethan.lee@databricks.com, 2026-12-25 | 2 entries, design round 2 |
| Gate 2 data | [round 1](../reviews/gate2-data/round-1/README.md) | Approved; no questions (all control keys matched, 0 expectation failures) | ethan.lee@databricks.com, recorded date 2026-12-15 (earlier than the round; left as written) | no entries (comment line) |
| Gate 3 acceptance | [round 1](../reviews/gate3-acceptance/round-1/README.md) | Approved; no change requests (`publish_pages` yes, `tuning_curve_acceptance` accept current curve, `a035_top_claim_grain` claim grain, 17 benchmark findings accepted) | ethan.lee@databricks.com, 2026-12-26 | 20 entries, acceptance round 1 |

Wave r2 wrote no confirm round (no request was done), so Gate 3 round 1 is the final round. Full ledger: [reviews/decisions.yaml](../reviews/decisions.yaml) (40 entries).

## Change requests

| Id | Gate / round | Kind | Change | Resolution |
| --- | --- | --- | --- | --- |
| valuation_date | Gate 1 / round 1 | pipeline (target `t_policy`) | Use the claims valuation date as the valuation date | done (wave d3, round 2): `t_policy.valuation_date` = latest current `valued_as_of` of the claims financial detail, see [design/pipeline_design.md](design/pipeline_design.md); confirmed by `valuation_date_rule` in round 2 |

Gate 2 and Gate 3 had no change requests: [rework/round-1/requests.md](rework/round-1/requests.md) and [rework/round-1/results.md](rework/round-1/results.md) (nothing changed, nothing redeployed).

## Tuning and evaluation

* Benchmark: 147 questions (112 tuning, 35 holdout). Six tuning plans applied; the stop rule ended `exhausted` (tuning 58.0%, holdout 65.7% at iteration 6). The owner accepted the curve at Gate 3 (`tuning_curve_acceptance`) and [tuning/owner_acceptance.md](tuning/owner_acceptance.md).
* Independent report simulation: 4 reports x 8 turns, 32 of 32 correct.
* Lessons for later builds: [LESSONS.md](LESSONS.md) (checked with `wtw-agentic-de publish-lessons --dry-run`, not published).

## Entity-relationship diagram

Generated from joins.json. Interactive version with measures and SQL: [erd.html](erd/erd.html).
```mermaid
erDiagram
  PAS_POLICY {
    key policy_id PK
  }
  CLAIM_POLICY {
    key claim_policy_id PK
  }
  LOSS_CLAIMS {
    key claim_id PK
  }
  LOSS_CLAIMS_FINANCIAL_DETAIL {
    key loss_claims_financial_detail_id PK
  }
  CLIENT_PARTY {
    key party_id PK
  }
  FX_RATES {
    key currency_code PK
    key rate_type PK
    key effective_date PK
  }
  LOSS_CLAIMS }o--|| CLAIM_POLICY : "claim_policy_id = claim_policy_id"
  CLAIM_POLICY ||--|| PAS_POLICY : "pas_policy_id = policy_id"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| LOSS_CLAIMS : "claim_id = claim_id"
  LOSS_CLAIMS }o--|| CLIENT_PARTY : "client_party_id = party_id"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| FX_RATES : "currency_code = currency_code"
  PAS_POLICY }o--|| FX_RATES : "currency_code = currency_code"
```

## Next steps

```
next steps after the build (nothing is published automatically; review each dry run first):
  wtw-agentic-de publish-lessons --dry-run                         # checks docs/LESSONS.md; changes nothing
  wtw-agentic-de publish-lessons                                   # copies it to /Volumes/crb_we_wtw_agentic_de_dev/wtw_agentic_de/lessons/loss_ratio_marine_cargo/LESSONS.md
  wtw-agentic-de publish-pages --dry-run                           # each Page with its Definition and Business context
  # the Pages and Decisions: loss_ratio_marine_cargo are published by wtw-agentic-de promote, not by the build (0.1.16)
```
