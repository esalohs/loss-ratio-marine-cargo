# Data Model Summary — marine_cargo_loss_ratio

Session 04 (wave d2), run 38903460339659. Source system: Claims and policy sources (8 tables marked include in docs/scope/proposed_scope.md). All figures exact (largest table 30,312 rows). Read-only SQL on serverless.

## Tables
| table | rows | grain | primary_key | role | profile |
|---|---|---|---|---|---|
| crb_we_di_dev.transform.stg__eclipse_loss | 4471 | one row per claim participation movement and interest (LossId) | LossId | fact | [stg__eclipse_loss](stg__eclipse_loss.md) |
| crb_we_di_dev.transform.int__eclipse_claims_rebuilt | 670 | one row per broker claim, currency and interest | BrokerClaimNumber, CurrencyCode, interest | fact | [int__eclipse_claims_rebuilt](int__eclipse_claims_rebuilt.md) |
| crb_we_di_dev.published.loss_claims | 223 | one row per claim | claim_id | dimension | [loss_claims](loss_claims.md) |
| crb_we_di_dev.published.loss_claims_financial_detail | 447 | one row per claim party role relationship (claim participation), current as of the valuation date | loss_claims_financial_detail_id | fact | [loss_claims_financial_detail](loss_claims_financial_detail.md) |
| crb_we_di_dev.published.claim_policy | 219 | one row per claim-side policy | claim_policy_id | bridge | [claim_policy](claim_policy.md) |
| crb_we_di_dev.raw.pas_policy | 219 | one row per policy | policy_id | dimension | [pas_policy](pas_policy.md) |
| crb_we_di_dev.raw.fx_rates | 30312 | one row per currency, rate type and effective date | currency_code, rate_type, effective_date | reference | [fx_rates](fx_rates.md) |
| crb_we_di_dev.raw.client_party | 48 | one row per party | party_id | dimension | [client_party](client_party.md) |

## Entity-relationship diagram

Generated from the proven joins in `joins.json` (failed joins omitted).

```mermaid
erDiagram
    stg__eclipse_loss }o--|| loss_claims : "stg_to_loss_claims"
    int__eclipse_claims_rebuilt }o--|| loss_claims : "claims_rebuilt_to_loss_claims"
    stg__eclipse_loss }o--|| int__eclipse_claims_rebuilt : "stg_to_claims_rebuilt"
    loss_claims_financial_detail }o--|| loss_claims : "financial_detail_to_loss_claims"
    loss_claims }o--|| claim_policy : "loss_claims_to_claim_policy"
    claim_policy ||--|| pas_policy : "claim_policy_to_pas_policy"
    claim_policy ||--|| pas_policy : "claim_policy_to_pas_policy_by_number"
    stg__eclipse_loss }o--|| pas_policy : "stg_to_pas_policy"
    stg__eclipse_loss }o--|| pas_policy : "stg_to_pas_policy_by_number"
    loss_claims }o--|| client_party : "loss_claims_to_client_party"
    stg__eclipse_loss }o--|| fx_rates : "stg_movement_fx_eclipse"
    loss_claims_financial_detail }o--|| fx_rates : "financial_detail_valuation_fx_eclipse"
```

## Joins
| left | right | keys | verified_cardinality | orphan_rate | query_used |
|---|---|---|---|---|---|
| crb_we_di_dev.transform.stg__eclipse_loss | crb_we_di_dev.published.loss_claims | BrokerClaimNumber = broker_claim_number | many_to_one | 0.0 | joins.json `stg_to_loss_claims` |
| crb_we_di_dev.transform.int__eclipse_claims_rebuilt | crb_we_di_dev.published.loss_claims | BrokerClaimNumber = broker_claim_number | many_to_one | 0.0 | joins.json `claims_rebuilt_to_loss_claims` |
| crb_we_di_dev.transform.stg__eclipse_loss | crb_we_di_dev.transform.int__eclipse_claims_rebuilt | BrokerClaimNumber = BrokerClaimNumber, CurrencyCode = CurrencyCode, interest = interest | many_to_one | 0.0 | joins.json `stg_to_claims_rebuilt` |
| crb_we_di_dev.published.loss_claims_financial_detail | crb_we_di_dev.published.loss_claims | claim_id = claim_id | many_to_one | 0.0 | joins.json `financial_detail_to_loss_claims` |
| crb_we_di_dev.published.loss_claims | crb_we_di_dev.published.claim_policy | claim_policy_id = claim_policy_id | many_to_one | 0.0 | joins.json `loss_claims_to_claim_policy` |
| crb_we_di_dev.published.claim_policy | crb_we_di_dev.raw.pas_policy | pas_policy_id = policy_id | one_to_one | 0.0 | joins.json `claim_policy_to_pas_policy` |
| crb_we_di_dev.published.claim_policy | crb_we_di_dev.raw.pas_policy | policy_number = policy_number | one_to_one | 0.0 | joins.json `claim_policy_to_pas_policy_by_number` |
| crb_we_di_dev.transform.stg__eclipse_loss | crb_we_di_dev.raw.pas_policy | PASPolicyId = policy_id | many_to_one | 0.0 | joins.json `stg_to_pas_policy` |
| crb_we_di_dev.transform.stg__eclipse_loss | crb_we_di_dev.raw.pas_policy | PolicyNumber = policy_number | many_to_one | 0.0 | joins.json `stg_to_pas_policy_by_number` |
| crb_we_di_dev.published.loss_claims | crb_we_di_dev.raw.client_party | client_party_id = party_id | many_to_one | 0.0 | joins.json `loss_claims_to_client_party` |
| crb_we_di_dev.published.loss_claims | crb_we_di_dev.raw.client_party | client_party_id = global_party_id (status failed: do not use) | many_to_one | 0.1031 | joins.json `loss_claims_to_client_party_global` |
| crb_we_di_dev.transform.stg__eclipse_loss | crb_we_di_dev.raw.client_party | GlobalClientId = global_party_id (status failed: do not use) | many_to_many | 0.0 | joins.json `stg_to_client_party_global` |
| crb_we_di_dev.transform.stg__eclipse_loss | crb_we_di_dev.raw.client_party | GlobalClientId = party_id (status failed: do not use) | many_to_one | 0.1053 | joins.json `stg_to_client_party` |
| crb_we_di_dev.transform.stg__eclipse_loss | crb_we_di_dev.raw.fx_rates | CurrencyCode = currency_code AND latest effective_date <= MovementDate (rate_type = 'ECLIPSE') | many_to_one | 0.0 | joins.json `stg_movement_fx_eclipse` |
| crb_we_di_dev.published.loss_claims_financial_detail | crb_we_di_dev.raw.fx_rates | currency_code = currency_code AND latest effective_date <= valued_as_of (rate_type = 'ECLIPSE') | many_to_one | 0.0 | joins.json `financial_detail_valuation_fx_eclipse` |

Unreferenced right keys (pattern D2), per join: `stg_to_loss_claims` 0/223 (0.0); `claims_rebuilt_to_loss_claims` 0/223 (0.0); `stg_to_claims_rebuilt` 0/670 (0.0); `financial_detail_to_loss_claims` 0/223 (0.0); `loss_claims_to_claim_policy` 10/219 (0.0457); `claim_policy_to_pas_policy` 0/219 (0.0); `claim_policy_to_pas_policy_by_number` 0/219 (0.0); `stg_to_pas_policy` 10/219 (0.0457); `stg_to_pas_policy_by_number` 10/219 (0.0457); `loss_claims_to_client_party` 5/48 (0.1042); `loss_claims_to_client_party_global` 7/47 (0.1489); `stg_to_client_party_global` 4/47 (0.0851); `stg_to_client_party` 8/48 (0.1667); `stg_movement_fx_eclipse` 7517/7578 (0.992); `financial_detail_valuation_fx_eclipse` 7575/7578 (0.9996).

`query_used` names the join in `joins.json`, whose `query` field holds the exact measurement SQL (pattern D, all figures exact). Join ids, status, notes and failure reasons are in `joins.json`. Recommended paths: claim -> policy via `claim_policy_id` then `pas_policy_id`; claim -> client via `client_party_id = party_id`; movement or financial row -> USD via the as-of ECLIPSE rate (rate type to confirm at Gate 1).

## Materialization candidates
| table_or_join | signals | suggested dimensions | note |
|---|---|---|---|
| loss_claims + loss_claims_financial_detail + claim_policy + pas_policy | multi_join, hot_table | underwriting year (policy inception year), client_party_id, currency_code | Loss ratio needs claims and premium at policy grain; aggregate claims to policy before joining premium to avoid fan-out |
| stg__eclipse_loss -> pas_policy | fan_out | interest, CurrencyCode | Premium must not be summed through movement rows |
| stg__eclipse_loss -> fx_rates (as-of) | filter_columns | rate_type, currency_code | USD conversion at movement date |

## Data quality flags
| table | column | issue | impact on metric views |
|---|---|---|---|
| stg__eclipse_loss | Recovery* | all 0 | net = gross in this data; net loss ratio equals gross until a recoveries source exists |
| loss_claims_financial_detail | recovered_* | all 0 | same as above |
| stg__eclipse_loss | PaidIndemnity, TotalIncurred | movement rows with reversals; IsActive on 455 of 4,471 rows | a plain SUM is wrong; measures need the movement/IsActive rule from the design |
| int__eclipse_claims_rebuilt | paid_indemnity | not reproducible from a plain sum of staging (224 of 670 keys differ on IsActive rows) | confirm the rebuild rule before using it for the general average split |
| loss_claims_financial_detail | claim_id, currency_code | not unique (participation grain) | count claims with COUNT(DISTINCT claim_id) |
| client_party | global_party_id | not unique | never join on it; use party_id |
| stg__eclipse_loss | GlobalClientId | not party_id (10.53% orphans) | take client from loss_claims.client_party_id |
| pas_policy | currency_code, gross_premium | all USD, 3 distinct premium values | original-currency loss ratio needs a conversion rule for GBP and EUR claims |
| fx_rates | effective_date | ends 2026-11-30, valuation 2026-12-20 | as-of lookup uses a 20-day-old rate at valuation date |
| raw.eclipse_loss (excluded) | LossId | 82 rows not in staging, all from 4 claims absent from staging | staging filters whole claims; confirm the filter at Gate 1 |

Conveyance: no conveyance or transport mode column in any profiled table (see open question 1 in docs/scope/proposed_scope.md).

## Not available

* `DESCRIBE DETAIL` and `DESCRIBE HISTORY` on the 5 materialized views (EXPECT_TABLE_NOT_VIEW): size, files and history not reported; refresh time from `information_schema.tables.last_altered`.
* Declared constraints: none on any table (information_schema.table_constraints returned 0 rows).
