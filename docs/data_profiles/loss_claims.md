# Profile: crb_we_di_dev.published.loss_claims

* Rows: 223 | Size: not available (DESCRIBE DETAIL: EXPECT_TABLE_NOT_VIEW, materialized view) | Files: not available | Figures: exact
* Grain: one row per claim | Primary key: `claim_id` (verified by pattern C: 0 duplicate groups; `loss_id`, `claim_key`, `carrier_claim_number`, `broker_claim_number` are also unique) | Role: fact (claim count, claim attributes)
* Update cadence: pipeline materialized view; DESCRIBE HISTORY not available (EXPECT_TABLE_NOT_VIEW). information_schema `last_altered` 2026-12-20 14:43 UTC; `etl_updated_date` has one value (2026-12-20 14:43).
* System: Claims and policy sources. No declared constraints.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role | comment |
|---|---|---|---|---|---|---|
| claim_id | bigint | 0.0 | 223 | 1.0 | key | referenced by loss_claims_financial_detail.claim_id |
| claim_key | string | 0.0 | 223 | 1.0 | key (alternate) | sensitive (values withheld): free-text rule (unique, avg length 25) |
| lob_id | bigint | 0.0 | 1 | 0.004 | dimension | constant 1 |
| loss_id | bigint | 0.0 | 223 | 1.0 | key (alternate) | |
| claim_policy_id | bigint | 0.0 | 209 | 0.937 | fk | to claim_policy.claim_policy_id |
| risk_location_id | bigint | 0.0 | 2 | 0.009 | fk | no location table in scope |
| client_party_id | bigint | 0.0 | 43 | 0.193 | fk | to client_party.party_id (control key client_id) |
| data_source_instance_id | int | 0.0 | 1 | 0.004 | dimension | constant 50000 |
| claim_scope_code | string | 0.0 | 1 | 0.004 | dimension | |
| carrier_claim_number | string | 0.0 | 223 | 1.0 | key (alternate) | sensitive (values withheld): free-text rule (unique, avg length 24.5) |
| broker_claim_number | string | 0.0 | 223 | 1.0 | key (alternate) | avg length 16 |
| claim_status_code | string | 0.0 | 2 | 0.009 | dimension | |
| cause_of_loss_code | string | 0.0 | 1 | 0.004 | dimension | |
| claimant_name | string | 1.0 | 0 | 0.0 | text | sensitive (values withheld); all null |
| coverage_type | string | 0.0 | 1 | 0.004 | dimension | class of business |
| description | string | 0.0 | 2 | 0.009 | text | sensitive (values withheld); avg length 32 |
| litigation_description | string | 1.0 | 0 | 0.0 | text | sensitive (values withheld); all null |
| error_details | string | 1.0 | 0 | 0.0 | text | all null |
| consistency_grade | string | 0.0 | 1 | 0.004 | dimension | |
| is_inconsistent | boolean | 0.0 | 1 | 0.004 | dimension | exclusion flag |
| is_litigation | boolean | 0.0 | 1 | 0.004 | dimension | |
| accident_date | date | 0.0 | 5 | 0.022 | date | loss date |
| close_date | date | 0.0090 | 6 | 0.027 | date | null for open claims |
| etl_updated_date | timestamp | 0.0 | 1 | 0.004 | date | load timestamp |

## Value distributions
* accident_date: 2021-02-15 43, 2022-02-15 43, 2023-02-15 45, 2024-02-15 46, 2025-02-15 46. Range 2021-02-15..2025-02-15.
* close_date: 2021-05-15 43, 2022-05-15 43, 2023-05-15 45, 2024-05-15 44, 2025-05-15 45, 2026-01-15 1, null 2. Range 2021-05-15..2026-01-15.
* risk_location_id: 2 values (112 and 111 rows).
* client_party_id: 43 values, min 1, max 2039.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| claim_policy_id | crb_we_di_dev.published.claim_policy.claim_policy_id | 0.0 | many_to_one (max 4 claims per policy) |
| client_party_id | crb_we_di_dev.raw.client_party.party_id | 0.0 | many_to_one (max 16 claims per client) |
| claim_id | referenced by crb_we_di_dev.published.loss_claims_financial_detail.claim_id | 0.0 (all 223 referenced) | many_to_one (from financial detail) |

## Coded values
* coverage_type: `Marine Cargo` 223. meaning: not confirmed (class of business; no hull or liability values).
* claim_status_code: `Closed` 221, `Open` 2. meaning: not confirmed (the claim_status term lists Eclipse ClaimStatus with the same two values).
* claim_scope_code: `MARINE_CARGO` 223. cause_of_loss_code: `CARGO_DAMAGE` 223. consistency_grade: `High` 223.
* is_inconsistent: false 223. is_litigation: false 223.

## Lineage
upstream_tables 4, downstream_tables 5, entity_types 3, last_seen 2026-12-25.

## Usage
queries_30d 100, users_30d 2 (96 distinct query shapes). Common join columns: claim_id, claim_policy_id, client_party_id, broker_claim_number, risk_location_id. Common filter columns: none.

## Data quality flags
* 3 columns are all null (claimant_name, litigation_description, error_details).
* No claim is flagged inconsistent, so the is_inconsistent exclusion removes nothing today.
* Only one class of business (Marine Cargo).

## Materialization signals
* hot_table (queries_30d 100, top 2 of 6).
* fan_out: read from claim_policy or pas_policy, claims multiply premium (up to 4 claims per policy); aggregate to policy before joining.
* multi_join.
