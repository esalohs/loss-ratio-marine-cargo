# Profile: crb_we_di_dev.raw.pas_policy

* Rows: 219 | Size: 4123 bytes | Files: 1 | Figures: exact
* Grain: one row per policy | Primary key: policy_id (verified by pattern C: 0 duplicate keys, 0 null key rows) | Role: dimension
* Update cadence: static batch load (data commits CREATE OR REPLACE TABLE, WRITE; 2 data commits, all on 2026-12-20), last data write 2026-12-20 (DESCRIBE HISTORY)

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| policy_id | int | 0.0 | 219 | 1.0 | key |  |
| policy_number | string | 0.0 | 219 | 1.0 | fk |  |
| inception | date | 0.0 | 6 | 0.0274 | date |  |
| expiration | date | 0.0 | 6 | 0.0274 | date |  |
| insured_name | string | 0.0 | 44 | 0.2009 | text | sensitive (values withheld) |
| client_name | string | 0.0 | 4 | 0.0183 | dimension | name column (values withheld) |
| risk_covered | string | 0.0 | 1 | 0.0046 | dimension | single value |
| hereto_share_pct | decimal(9,4) | 0.0 | 1 | 0.0046 | measure | single value |
| gross_premium | decimal(19,4) | 0.0 | 3 | 0.0137 | measure |  |
| currency_code | string | 0.0 | 1 | 0.0046 | dimension | single value |

## Value distributions

* `inception`: min 2021-01-01, max 2026-01-01
* `expiration`: min 2021-12-31, max 2026-12-31
* `hereto_share_pct`: min 100.0000, max 100.0000, avg 100.00
* `gross_premium`: min 500000.0000, max 25000000.0000, avg 621004.57

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | published.claim_policy.pas_policy_id (claim_policy_to_pas_policy, to right) | 0.0 (unreferenced) | one_to_one |
| policy_number | published.claim_policy.policy_number (claim_policy_to_pas_policy_by_number, to right) | 0.0 (unreferenced) | one_to_one |
| policy_id | transform.stg__eclipse_loss.PASPolicyId (stg_to_pas_policy, to right) | 0.0457 (unreferenced) | many_to_one |
| policy_number | transform.stg__eclipse_loss.PolicyNumber (stg_to_pas_policy_by_number, to right) | 0.0457 (unreferenced) | many_to_one |

## Coded values

Every non-sensitive column with fewer than 20 distinct short values (this covers the columns named under `## Values from EDA` in docs/semantics/). Meanings: not confirmed unless stated.

* `risk_covered`: CARGO INTERNATIONAL (219) - meaning: not confirmed
* `currency_code`: USD (219) - meaning: not confirmed

## Lineage

upstream_tables: 0, downstream_tables: 6, entity_types: 3, last_seen: 2026-12-22 (system.access.table_lineage, last 90 days, counts only)

## Usage

queries_30d: 98, users_30d: 2 (system.query.history, word-boundary rlike). Common join/filter columns: `policy_id`, `currency_code`

## Declared constraints

none (information_schema.table_constraints returned 0 rows)

## Data quality flags

* `gross_premium` has 3 distinct values and all premium is USD (`currency_code` single-valued); `hereto_share_pct` is 100 on every row.
* `client_name` has 4 distinct values against 43 claim clients: not a usable client key for claims.
* No underwriting year column: derive it from `inception` (open question 4 in docs/scope/proposed_scope.md).

## Materialization signals

`hot_table` (98 queries in 30 days, top 2 of 8); `fan_out` when premium is read from the claim side; `multi_join`; `filter_columns`: `currency_code`.
