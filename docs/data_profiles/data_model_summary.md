# Data model summary: loss ratio, marine cargo

Session 04 (wave d2, run 909590391155733). Scope: the 6 include tables in docs/scope/proposed_scope.md, all in system "Claims and policy sources" (catalog crb_we_di_dev). All figures are exact. Machine-readable twin: docs/data_profiles/joins.json (loads with `genie_ontology_modeled_knowledge_sdk.joins.load`). Within-system joins only; cross-system joins belong to session 22 (docs/joins/).

No ER diagram is drawn here: the diagram is generated from joins.json by `wtw-agentic-de erd`.

## Tables
| table | role | grain | primary key | rows | profile |
|---|---|---|---|---|---|
| crb_we_di_dev.raw.pas_policy | fact | one row per PAS policy (premium record) | policy_id | 219 | [pas_policy.md](pas_policy.md) |
| crb_we_di_dev.published.claim_policy | bridge | one row per claim-side policy, linked to one PAS policy | claim_policy_id | 219 | [claim_policy.md](claim_policy.md) |
| crb_we_di_dev.published.loss_claims | fact | one row per claim | claim_id | 223 | [loss_claims.md](loss_claims.md) |
| crb_we_di_dev.published.loss_claims_financial_detail | fact | one row per claim participation financial position, valued 2026-12-20 | loss_claims_financial_detail_id | 447 | [loss_claims_financial_detail.md](loss_claims_financial_detail.md) |
| crb_we_di_dev.raw.client_party | dimension | one row per client party | party_id | 48 | [client_party.md](client_party.md) |
| crb_we_di_dev.raw.fx_rates | reference | one row per currency, rate type and effective date | currency_code, rate_type, effective_date | 30312 | [fx_rates.md](fx_rates.md) |

## Joins
| id | left | right | keys | verified_cardinality | orphan_rate | query_used |
|---|---|---|---|---|---|---|
| lc_claim_policy | published.loss_claims | published.claim_policy | claim_policy_id = claim_policy_id | many_to_one | 0.0 | pattern G/D on keys; full SQL in joins.json |
| claim_policy_pas_policy | published.claim_policy | raw.pas_policy | pas_policy_id = policy_id | one_to_one | 0.0 | pattern G/D on keys; full SQL in joins.json |
| lcfd_loss_claims | published.loss_claims_financial_detail | published.loss_claims | claim_id = claim_id | many_to_one | 0.0 | pattern G/D on keys; full SQL in joins.json |
| lc_client_party | published.loss_claims | raw.client_party | client_party_id = party_id | many_to_one | 0.0 | pattern G/D on keys; full SQL in joins.json |
| lcfd_fx_rates | published.loss_claims_financial_detail | raw.fx_rates | currency_code, as of valued_as_of >= effective_date, rate_type = 'ECLIPSE' | many_to_one | 0.0 | as-of pick of latest effective_date; full SQL in joins.json |
| pas_policy_fx_rates | raw.pas_policy | raw.fx_rates | currency_code, as of inception >= effective_date, rate_type = 'ECLIPSE' | many_to_one | 0.0 | as-of pick of latest effective_date; full SQL in joins.json |

Unreferenced right keys: claim_policy 10 of 219 (nil-claim policies), client_party 5 of 48, fx_rates currencies for pas_policy 2 of 3 (all premium is USD). The FX rate type (ECLIPSE) follows claims_stats_policy_summary and is an open Gate 1 question.

## Materialization candidates
| candidate | tables | signals | note |
|---|---|---|---|
| claim financials at policy grain | loss_claims_financial_detail, loss_claims, claim_policy, fx_rates | multi_join, fan_out, filter_columns (is_current) | aggregate paid, outstanding, recovered and incurred to claim_policy_id in USD before joining premium, so premium is not repeated per claim row |
| policy premium with claims by underwriting year | pas_policy, claim_policy, the candidate above | multi_join, hot_table (pas_policy, loss_claims) | keep the 10 nil-claim policies; grouping year is an open question (inception year assumed) |

## Data quality flags
* One class of business only (cargo: `CARGO INTERNATIONAL`, `Marine Cargo`); no hull and machinery or marine liability rows.
* Premium is written (pas_policy.gross_premium), not earned; 214 of 219 policies have 500000; one policy has 25000000.
* hereto_share_pct is 100 on every policy.
* Recoveries and medical amounts are 0 on every financial row.
* Outstanding is non-zero on 4 of 447 financial rows; 2 claims are Open.
* is_inconsistent is false and is_current is true everywhere, so those exclusions remove nothing today.
* Claim amounts are in USD, GBP and EUR; premium is USD only. fx_rates ends 2026-11-30, before the 2026-12-20 valuation date, and has one constant rate per currency and rate type.
* 2 policies incept in 2026 and have no claims.
* loss_claims claimant_name, litigation_description and error_details are all null.

## Not available
* DESCRIBE DETAIL and DESCRIBE HISTORY on the 3 published materialized views (EXPECT_TABLE_NOT_VIEW): size, file count and commit history are missing; update cadence comes from information_schema last_altered and etl_updated_date.
* No declared primary or foreign key constraints on any table; keys were verified by data.
