# Profile: crb_we_di_dev.published.claim_policy

* Rows: 219 | Size: n/a (materialized view: DESCRIBE DETAIL not supported) | Files: n/a | Figures: exact
* Grain: one row per claim-side policy | Primary key: claim_policy_id (verified by pattern C: 0 duplicate keys, 0 null key rows) | Role: bridge
* Update cadence: materialized view; DESCRIBE HISTORY not supported (EXPECT_TABLE_NOT_VIEW). Last refresh 2026-12-20 (information_schema.tables.last_altered); `etl_updated_date` is single-valued, consistent with one refresh

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| claim_policy_id | bigint | 0.0 | 219 | 1.0 | key |  |
| claim_policy_key | string | 0.0 | 219 | 1.0 | key (alternate) | sensitive (values withheld) |
| pas_policy_id | bigint | 0.0 | 219 | 1.0 | fk |  |
| policy_number | string | 0.0 | 219 | 1.0 | fk |  |
| placement_id | string | 0.0 | 44 | 0.2009 | fk |  |
| policy_effective_date | date | 0.0 | 6 | 0.0274 | date |  |
| policy_expiration_date | date | 0.0 | 6 | 0.0274 | date |  |
| etl_updated_date | timestamp | 0.0 | 1 | 0.0046 | date | single value |

## Value distributions

* `policy_effective_date`: min 2021-01-01, max 2026-01-01
* `policy_expiration_date`: min 2021-12-31, max 2026-12-31
* `etl_updated_date`: min 2026-12-20 14:43:43.678474, max 2026-12-20 14:43:43.678474

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| claim_policy_id | published.loss_claims.claim_policy_id (loss_claims_to_claim_policy, to right) | 0.0457 (unreferenced) | many_to_one |
| pas_policy_id | raw.pas_policy.policy_id (claim_policy_to_pas_policy, from left) | 0.0 (orphan) | one_to_one |
| policy_number | raw.pas_policy.policy_number (claim_policy_to_pas_policy_by_number, from left) | 0.0 (orphan) | one_to_one |

## Coded values

Every non-sensitive column with fewer than 20 distinct short values (this covers the columns named under `## Values from EDA` in docs/semantics/). Meanings: not confirmed unless stated.

* none

## Lineage

upstream_tables: 1, downstream_tables: 1, entity_types: 3, last_seen: 2026-12-22 (system.access.table_lineage, last 90 days, counts only)

## Usage

queries_30d: 86, users_30d: 2 (system.query.history, word-boundary rlike). Common join/filter columns: `claim_policy_id`, `pas_policy_id`

## Declared constraints

none (information_schema.table_constraints returned 0 rows)

## Data quality flags

* 10 policies have no claim (unreferenced by `loss_claims`): premium for them is lost if premium is read through claims.

## Materialization signals

`multi_join`.
