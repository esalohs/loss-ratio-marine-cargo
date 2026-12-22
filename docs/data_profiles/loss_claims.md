# Profile: crb_we_di_dev.published.loss_claims

* Rows: 223 | Size: n/a (materialized view: DESCRIBE DETAIL not supported) | Files: n/a | Figures: exact
* Grain: one row per claim | Primary key: claim_id (verified by pattern C: 0 duplicate keys, 0 null key rows) | Role: dimension
* Update cadence: materialized view; DESCRIBE HISTORY not supported (EXPECT_TABLE_NOT_VIEW). Last refresh 2026-12-20 (information_schema.tables.last_altered); `etl_updated_date` is single-valued, consistent with one refresh

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| claim_id | bigint | 0.0 | 223 | 1.0 | key |  |
| claim_key | string | 0.0 | 223 | 1.0 | key (alternate) | sensitive (values withheld) |
| lob_id | bigint | 0.0 | 1 | 0.0045 | fk | single value |
| loss_id | bigint | 0.0 | 223 | 1.0 | fk |  |
| claim_policy_id | bigint | 0.0 | 209 | 0.9372 | fk |  |
| risk_location_id | bigint | 0.0 | 2 | 0.009 | fk |  |
| client_party_id | bigint | 0.0 | 43 | 0.1928 | fk |  |
| data_source_instance_id | int | 0.0 | 1 | 0.0045 | fk | single value |
| claim_scope_code | string | 0.0 | 1 | 0.0045 | dimension | single value |
| carrier_claim_number | string | 0.0 | 223 | 1.0 | fk | sensitive (values withheld) |
| broker_claim_number | string | 0.0 | 223 | 1.0 | fk |  |
| claim_status_code | string | 0.0 | 2 | 0.009 | dimension |  |
| cause_of_loss_code | string | 0.0 | 1 | 0.0045 | dimension | single value |
| claimant_name | string | 1.0 | 0 | 0.0 | dimension | name column (values withheld); always null |
| coverage_type | string | 0.0 | 1 | 0.0045 | dimension | single value |
| description | string | 0.0 | 2 | 0.009 | text | sensitive (values withheld) |
| litigation_description | string | 1.0 | 0 | 0.0 | dimension | always null |
| error_details | string | 1.0 | 0 | 0.0 | dimension | always null |
| consistency_grade | string | 0.0 | 1 | 0.0045 | dimension | single value |
| is_inconsistent | boolean | 0.0 | 1 | 0.0045 | dimension | single value |
| is_litigation | boolean | 0.0 | 1 | 0.0045 | dimension | single value |
| accident_date | date | 0.0 | 5 | 0.0224 | date |  |
| close_date | date | 0.009 | 6 | 0.0269 | date |  |
| etl_updated_date | timestamp | 0.0 | 1 | 0.0045 | date | single value |

## Value distributions

* `accident_date`: min 2021-02-15, max 2025-02-15
* `close_date`: min 2021-05-15, max 2026-01-15
* `etl_updated_date`: min 2026-12-20 14:43:50.534437, max 2026-12-20 14:43:50.534437

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| broker_claim_number | transform.stg__eclipse_loss.BrokerClaimNumber (stg_to_loss_claims, to right) | 0.0 (unreferenced) | many_to_one |
| broker_claim_number | transform.int__eclipse_claims_rebuilt.BrokerClaimNumber (claims_rebuilt_to_loss_claims, to right) | 0.0 (unreferenced) | many_to_one |
| claim_id | published.loss_claims_financial_detail.claim_id (financial_detail_to_loss_claims, to right) | 0.0 (unreferenced) | many_to_one |
| claim_policy_id | published.claim_policy.claim_policy_id (loss_claims_to_claim_policy, from left) | 0.0 (orphan) | many_to_one |
| client_party_id | raw.client_party.party_id (loss_claims_to_client_party, from left) | 0.0 (orphan) | many_to_one |
| client_party_id | raw.client_party.global_party_id (loss_claims_to_client_party_global, from left, failed) | 0.1031 (orphan) | many_to_one |

## Coded values

Every non-sensitive column with fewer than 20 distinct short values (this covers the columns named under `## Values from EDA` in docs/semantics/). Meanings: not confirmed unless stated.

* `lob_id`: 1 (223) - meaning: not confirmed
* `risk_location_id`: 2 distinct ids (112 and 111 rows) - meaning: not confirmed
* `data_source_instance_id`: 50000 (223) - meaning: not confirmed
* `claim_scope_code`: MARINE_CARGO (223) - meaning: not confirmed
* `claim_status_code`: Closed (221), Open (2) - meaning: not confirmed
* `cause_of_loss_code`: CARGO_DAMAGE (223) - meaning: not confirmed
* `coverage_type`: Marine Cargo (223) - meaning: not confirmed
* `consistency_grade`: High (223) - meaning: not confirmed
* `is_inconsistent`: False (223) - meaning: not confirmed
* `is_litigation`: False (223) - meaning: not confirmed

## Lineage

upstream_tables: 4, downstream_tables: 3, entity_types: 3, last_seen: 2026-12-22 (system.access.table_lineage, last 90 days, counts only)

## Usage

queries_30d: 95, users_30d: 2 (system.query.history, word-boundary rlike). Common join/filter columns: `claim_id`, `claim_policy_id`, `risk_location_id`, `client_party_id`, `broker_claim_number`, `claim_status_code`

## Declared constraints

none (information_schema.table_constraints returned 0 rows)

## Data quality flags

* `claimant_name`, `litigation_description`, `error_details` always null.
* `close_date` null on 0.9% of rows (open claims).
* All rows are `claim_scope_code` MARINE_CARGO; `cause_of_loss_code`, `coverage_type`, `lob_id` single-valued.

## Materialization signals

`hot_table` (95 queries in 30 days, top 2 of 8); `multi_join` (loss ratio needs claims, financial detail, claim_policy and pas_policy).
